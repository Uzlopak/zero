L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r95.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw              {A@1}
(W)     mov (1|M0)               r12.4<1>:d    r95.1<0;1,0>:d                   {I@4}
(~f0.1) goto (8|M0)                          L928                  L928                
L368:
        and (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     15:w              
(W)     mov (1|M0)               r2.4<1>:f     5.310016e-16:f                              
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r2.0<1;1,0>:uw    0xC:uw              {I@1}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r2.0<1;1,0>:uw    0x8:uw             
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r2.0<1;1,0>:uw    0x4:uw             
        shl (8|M0)               r12.0<1>:w    r1.0<1;1,0>:w     3:w              
        shr (8|M0)               r3.0<1>:uw    r1.0<1;1,0>:uw    1:w               {$1.dst}
(W)     mov (1|M0)               r3.8<1>:hf    0x18:hf                             
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0xC0:uw             
(f0.1)  sel (8|M0)               r6.0<1>:d     r2.4<0;1,0>:d     1901675829:d               {F@2}
(f0.0)  mov (8|M0)               r6.0<1>:f     0xF6EADDCF:f                               {I@1}
(f1.1)  mov (8|M0)               r6.0<1>:f     0xBFAD9881:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw              {F@2}
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw              {F@1}
        bfn.0x78 (8|M0)          r7.0<1>:uw    r12.0<1;0>:uw     r3.8<0;0>:w       24:w               // (~s0|~s1)^~s2
        bfn.0x78 (8|M0)          r9.0<1>:uw    r3.0<1;0>:uw      r3.8<0;0>:w       24:w               // (~s0|~s1)^~s2
(f1.0)  sel (8|M0)               r8.0<1>:d     r2.4<0;1,0>:d     1901675829:d              
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     r7.0<1;1,0>:uw   {I@3}
(f0.0)  mov (8|M0)               r8.0<1>:f     0xF6EADDCF:f                               {I@2}
        mov (8|M0)               r127.0<1>:d   r9.0<1;1,0>:uw                   {$2.src}
(f1.1)  mov (8|M0)               r8.0<1>:f     0xBFAD9881:f                              
        asr (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@2}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r127.0<1;1,0>:d  {Compacted,A@1}
        mov (8|M0)               r123.0<1>:f   r6.0<1;1,0>:d                    {Compacted,I@2}
        asr (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@1}
        mov (8|M0)               r11.0<1>:f    r124.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r2.0<1>:ud    r12.0<1;1,0>:uw                 
        mov (8|M0)               r10.0<1>:f    r123.0<1;1,0>:f                  {Compacted,F@2}
        mov (8|M0)               r11.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@2}
        send.slm (8|M0)          null     r2      r10:2   0x0            0x02001504           {A@1,$3} // wr:1+2, rd:0; store.slm.d32x2.a32
(~f0.0) goto (8|M0)                          L928                  L928                
L808:
(W)     mov (1|M0)               r2.0<1>:f     5.310016e-16:f                               {$3.src}
        or (8|M0)                r6.0<1>:w     r12.0<1;1,0>:w    1024:w              
(f1.1)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     1901675829:d               {F@1}
        mov (8|M0)               r7.0<1>:ud    r6.0<1;1,0>:uw                   {I@2}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   r127.0<1;1,0>:d 
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    24:w               {I@1}
        mov (8|M0)               r124.0<1>:f   r3.0<1;1,0>:ud                   {Compacted,I@1}
        send.slm (8|M0)          null     r7      r123:2  0x0            0x02001504           {A@1,$4} // wr:1+2, rd:0; store.slm.d32x2.a32
L928:
        join (8|M0)                          L944                                
L944:
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.slm (1|M0)          r2       r95     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r95.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     shl (1|M0)               r5.6<1>:d     r12.4<0;1,0>:d    7:w               {$2.dst}
(W)     shl (1|M0)               r5.7<1>:d     r95.8<0;1,0>:ub   3:w              
(W)     add (1|M0)               r115.1<1>:d   r5.6<0;1,0>:d     r5.7<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r115.1<0;1,0>:ud  r5.3<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L11616                  L11616                
L1120:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.4<0;1,0>:d     0:w              
(W)     mov (1|M0)               r114.5<1>:d   r95.6<0;1,0>:d                  
(W)     mov (8|M0)               r118.0<1>:w   0x76543210:v                              
(~f0.0) goto (8|M0)                          L1216                  L1216                
L1184:
(W)     mov (2|M0)               r118.4<1>:d   -1:w                              
        goto (8|M0)                          L1216                  L1648                
L1216:
        join (8|M0)                          L1648                                
L1232:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.0<1>:f     r5.4<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted,$6.src}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.0<0;1,0>:f                    {@2,$7}
(W)     mov (1|M0)               r3.2<1>:f     r114.5<0;1,0>:ud                 {I@7}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mad (1|M0)               r5.6<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:f                   
(W)     mov (1|M0)               r6.0<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.7<1>:f     r3.2<0;1,0>:f     r5.6<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.4<0;1,0>:d     -r2.1<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r114.5<0;1,0>:d   -r6.0<0;1,0>:d   {I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r7.0<1>:ud    r5.7<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r7.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r7.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r2.0<0>:f       {F@1}
(W)     mad (1|M0)               r8.0<1>:f     r7.5<0;0>:f       r7.1<0;0>:f       -r7.4<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r7.2<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.6<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r5.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r6.0<1>:d     r11.1<0;1,0>:d    r5.4<0;1,0>:d   
(W)     add (1|M0)               r6.1<1>:d     r114.5<0;1,0>:d   -r6.0<0;1,0>:d   {I@1}
(W)     cmp (1|M0)    (ge)f1.0   r12.0<1>:ud   r6.1<0;1,0>:ud    r5.4<0;1,0>:ud   {I@1}
(W)     and (1|M0)               r2.0<1>:d     r5.4<0;1,0>:d     r12.0<0;1,0>:d   {Compacted,I@1}
(W)     add3 (1|M0)              r118.5<1>:d   r11.0<0;0>:d      r7.0<0;0>:d       -r12.0<0>:d     
(W)     add3 (1|M0)              r118.4<1>:d   r114.5<0;0>:d     -r6.0<0;0>:d      -r2.0<0>:d       {I@2}
L1648:
        join (8|M0)                          L11616                                
L1664:
(W)     shl (1|M0)               r2.0<1>:d     r118.5<0;1,0>:d   1:w               {Compacted,I@3}
(W)     mov (1|M0)               r15.2<1>:d    r4.6<0;1,0>:d                   
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.4<0;1,0>:d    {Compacted,$6.src}
(W)     mov (1|M0)               r15.1<1>:d    r4.7<0;1,0>:d                   
(W)     add (1|M0)               r5.6<1>:d     r3.0<0;1,0>:d     r118.4<0;1,0>:d  {I@2}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r5.5<0;1,0>:d     0:w              
(W)     shl (1|M0)               r5.7<1>:d     r5.6<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r5.6<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$4.src}
(W)     addc (1|M0)              r7.0<1>:ud    r5.7<0;1,0>:ud    r15.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r96.2<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r6.0<0;0>:ud      r15.1<0>:ud      {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r118.5<0;1,0>:ud  r5.4<0;1,0>:uw  
(W)     send.ugm (1|M0)          r15      r10     null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mach (1|M0)              r12.0<1>:ud   r118.5<0;1,0>:ud  r5.2<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r122.0<1>:d   r118.0<1;1,0>:uw                
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r4.7<1>:d     r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r114.6<1>:d   r12.0<0;1,0>:d                   {I@4}
(W)     mov (1|M0)               r114.7<1>:ud  r11.0<0;1,0>:ud                  {I@3}
(f1.1)  goto (8|M0)                          L3328                  L3328                
L1992:
(W)     mov (2|M0)               r115.4<1>:ud  r4.0<1;1,0>:ud                  
(W)     mov (1|M0)               r96.0<1>:d    0:w                              
(W)     mov (2|M0)               r115.2<1>:ud  r4.0<1;1,0>:ud                  
(W)     mov (1|M0)               r96.1<1>:d    0:w                              
(W)     mov (2|M0)               r96.6<1>:ud   r4.0<1;1,0>:ud                  
(W)     mov (2|M0)               r96.4<1>:d    0:w                              
(W)     mov (1|M0)               r4.6<1>:d     1:w                              
(W)     mov (1|M0)               r15.18<2>:b   0:w                               {$8.dst}
L2120:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r96.5<0;1,0>:d    r118.5<0;1,0>:d  {I@3}
(~f1.0) goto (8|M0)                          L2184                  L2184                
L2152:
(W)     mov (1|M0)               r15.16<2>:b   r15.18<0;1,0>:b                  {I@3}
        goto (8|M0)                          L2184                  L3152                
L2184:
        join (8|M0)                          L3152                                
L2200:
(W)     shl (1|M0)               r2.0<1>:d     r96.5<0;1,0>:d    1:w               {Compacted}
        mov (8|M0)               r119.0<1>:f   r122.0<1;1,0>:f                  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@1}
        mov (8|M0)               r120.0<1>:d   -1:w                              
(W)     mach (1|M0)              r115.0<1>:d   r2.0<0;1,0>:d     r5.4<0;1,0>:d    {Compacted}
L2248:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r119.0<1;1,0>:ud  r5.4<0;1,0>:ud   {F@1}
(~f0.1) goto (8|M0)                          L2408                  L2408                
L2280:
        add (8|M0)               r2.0<1>:d     r115.0<0;1,0>:d   r119.0<1;1,0>:d  {Compacted,I@3}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r15.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r2.0<1;0>:ud      r15.1<0>:ud      {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04100580           {A@1,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (eq)f0.1   r11.0<1>:d    r10.0<1;1,0>:d    r15.0<0;1,0>:d   {$9.dst}
        bfn.0xD8 (8|M0)          r120.0<1>:ud  r11.0<1;0>:ud     r119.0<1;0>:ud    r120.0<1>:ud     {I@1} // s0&s1|~s0&s2
L2408:
        join (8|M0)                          L2512                                
L2424:
        add3 (8|M0)              r2.0<1>:d     r119.0<1;0>:d     -r122.0<1;0>:d    8:w              
        add (8|M0)               r121.0<1>:d   r119.0<1;1,0>:d   8:w               {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r2.0<1;1,0>:ud    r5.4<0;1,0>:ud   {I@2}
(~f0.0) goto (8|M0)                          L2512                  L2512                
L2480:
        mov (8|M0)               r119.0<1>:d   r121.0<1;1,0>:d                  {I@3}
(W)     jmpi                                 L2248                                
L2512:
        join (8|M0)                          L3152                                
L2528:
(W)     mov (8|M0)               r2.0<1>:f     -qnan(0x3FFFFF):f                               {I@5}
        mov (8|M0)               r2.0<1>:f     r120.0<1;1,0>:f                  {Compacted}
(W)     sel (4|M0)    (lt)f0.0   r3.0<1>:ud    r2.0<1;1,0>:ud    r2.4<1;1,0>:ud   {F@1}
(W)     sel (2|M0)    (lt)f0.0   r5.6<1>:ud    r3.0<1;1,0>:ud    r3.2<1;1,0>:ud   {I@1}
(W)     sel (1|M0)    (lt)f0.0   r15.3<1>:d    r5.6<0;1,0>:ud    r5.7<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r15.3<0;1,0>:d    -1:w               {I@1}
(~f1.1) goto (8|M0)                          L2664                  L2664                
L2632:
(W)     mov (1|M0)               r15.16<2>:b   r15.18<0;1,0>:b                 
        goto (8|M0)                          L2664                  L3152                
L2664:
        join (8|M0)                          L3152                                
L2680:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r96.5<0;1,0>:ud   r118.5<0;1,0>:ud
(~f1.0) goto (8|M0)                          L2744                  L2744                
L2712:
(W)     mov (1|M0)               r15.16<2>:b   1:w                              
        goto (8|M0)                          L2744                  L3152                
L2744:
        join (8|M0)                          L3152                                
L2760:
(W)     mul (1|M0)               acc0.0<1>:d   r96.5<0;1,0>:d    r5.8<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r96.5<0;1,0>:d    r5.4<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:ud  r96.5<0;1,0>:ud   r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r7.0<1>:ud    r96.5<0;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.6<0;1,0>:d     1:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.3<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r3.1<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.2<1>:ud    r6.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r8.0<1>:ud    r3.1<0;1,0>:ud    r96.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.6<0;1,0>:d     2:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r4.6<0;1,0>:d     3:w              
(W)     or (1|M0)                r5.6<1>:d     r3.3<0;1,0>:d     r3.2<0;1,0>:d    {I@4}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r15.3<0;1,0>:d   {Compacted}
(W)     add3 (1|M0)              r8.1<1>:ud    r9.0<0;0>:ud      r5.6<0;0>:ud      r4.7<0>:ud       {I@2}
(W)     mov (1|M0)               r15.16<2>:b   r15.18<0;1,0>:b                 
(W&f0.0) mov (1|M0)              r96.6<2>:d    r8.0<0;1,0>:d                   
(W)     add (1|M0)               r4.6<1>:d     r4.6<0;1,0>:d     1:w              
(W&f1.1) mov (1|M0)              r115.2<2>:d   r8.0<0;1,0>:d                   
(W&f1.0) mov (1|M0)              r115.4<2>:d   r8.0<0;1,0>:d                   
(W&f0.0) mov (1|M0)              r96.4<1>:d    r3.0<0;1,0>:d                    {I@7}
(W&f1.1) mov (1|M0)              r96.1<1>:d    r3.0<0;1,0>:d                   
(W&f1.0) mov (1|M0)              r96.0<1>:f    r3.0<0;1,0>:f                   
(W&f0.0) mov (1|M0)              r96.7<2>:d    r8.1<0;1,0>:d                    {I@7}
(W&f1.1) mov (1|M0)              r115.3<2>:d   r8.1<0;1,0>:d                   
(W&f1.0) mov (1|M0)              r115.5<2>:d   r8.1<0;1,0>:d                   
L3152:
        join (8|M0)                          L3264                                
L3168:
(W)     add (1|M0)               r96.5<1>:d    r96.5<0;1,0>:d    1:w              
(W)     mov (1|M0)               r15.18<2>:b   r15.16<0;1,0>:b                 
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r96.5<0;1,0>:ud   r5.5<0;1,0>:ud   {A@1}
(~f1.0) goto (8|M0)                          L3264                  L3264                
L3232:
(W)     mov (1|M0)               r15.18<2>:b   r15.16<0;1,0>:b                 
(W)     jmpi                                 L2120                                
L3264:
        join (8|M0)                          L3328                                
L3280:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:w     r15.18<0;1,0>:b   0:w               {I@3}
(~f0.1) goto (8|M0)                          L3328                  L11616                
L3312:
        goto (8|M0)                          L3328                  L3440                
L3328:
        join (8|M0)                          L3440                                
L3344:
(W)     mov (1|M0)               r4.6<1>:d     1:w                              
(W)     mov (2|M0)               r96.0<1>:d    0:w                              
(W)     mov (1|M0)               r96.4<1>:d    0:w                              
(W)     mov (2|M0)               r115.4<1>:ud  r4.0<1;1,0>:ud                  
(W)     mov (2|M0)               r115.2<1>:ud  r4.0<1;1,0>:ud                  
(W)     mov (2|M0)               r96.6<1>:ud   r4.0<1;1,0>:ud                  
L3440:
        join (8|M0)                          L11616                                
L3456:
(W)     mul (1|M0)               acc0.0<1>:ud  r15.0<0;1,0>:ud   r5.6<0;1,0>:uw   {$8.dst}
(W)     mach (1|M0)              r3.0<1>:ud    r15.0<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r114.4<1>:ud  r5.2<0;1,0>:ud    8:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r114.4<0;1,0>:d   0:w               {I@2}
(W)     addc (1|M0)              r6.0<1>:ud    r2.0<0;1,0>:ud    r115.1<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r8.0<1>:ud    r6.0<0;1,0>:ud    3:w               {I@2}
(W)     add (1|M0)               r5.6<1>:ud    r7.0<0;1,0>:ud    r3.0<0;1,0>:ud   {Compacted,I@2}
(W)     shl (1|M0)               r6.1<1>:d     r5.6<0;1,0>:d     29:w               {I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r5.6<0;1,0>:ud    3:w              
(W)     or (1|M0)                r9.0<1>:d     r8.0<0;1,0>:d     r6.1<0;1,0>:d    {Compacted,I@2}
// Strip base in groups of eight. The low two bits select a group inside each K block.
(W)     and (1|M0) r8.0<1>:ud r9.0<0;1,0>:ud 3:uw {I@1}
(W)     and (1|M0) r9.0<1>:ud r9.0<0;1,0>:ud 0xfffffffc:ud
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r114.8<0;1,0>:uw {I@1}
(W)     mach (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r114.4<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0) r1.7<1>:ud r8.0<0;1,0>:ud 6:w
(W)     mul (1|M0) r1.6<1>:ud r8.0<0;1,0>:ud 192:uw
(W)     add (1|M0) r1.6<1>:ud r1.6<0;1,0>:ud 256:uw {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r114.4<0;1,0>:ud  r5.14<0;1,0>:uw 
(W)     mach (1|M0)              r12.0<1>:d    r114.4<0;1,0>:ud  r5.7<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:ud  r10.0<0;1,0>:ud   0x440:uw              {I@3}
(W)     mach (1|M0)              r3.0<1>:ud    r10.0<0;1,0>:ud   0x440:ud              {AccWrEn}
(W)     add (1|M0)               r13.0<1>:d    r11.0<0;1,0>:d    r12.0<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud r1.7<0;1,0>:ud {I@1}
(W)     mul (1|M0)               r7.0<1>:d     r13.0<0;1,0>:d    0x440:uw              {I@2}
(W)     addc (1|M0)              r6.0<1>:ud    r2.0<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r14.0<1>:d    r3.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r2.0<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r7.1<1>:ud    r6.0<0;1,0>:ud                   {I@4}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r114.2<1>:ud  r8.0<0;0>:ud      r14.0<0;0>:ud     r4.3<0>:ud       {I@4}
(W)     add3 (1|M0)              r114.1<1>:ud  r9.0<0;0>:ud      r14.0<0;0>:ud     r4.5<0>:ud       {I@2}
(~f0.0) goto (8|M0)                          L3984                  L3984                
L3872:
        mov (8|M0)               r113.0<1>:ud  0x0:ud                             
        mov (8|M0)               r112.0<1>:ud  0x0:ud                             
        mov (8|M0)               r111.0<1>:ud  0x0:ud                             
        mov (8|M0)               r110.0<1>:ud  0x0:ud                             
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r107.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L3984                  L10432                
L3984:
        join (8|M0)                          L10432                                
L4000:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.6<0;1,0>:d     0:w              
        shr (8|M0)               r105.0<1>:ud  r122.0<1;1,0>:ud  1:w              
        shl (8|M0)               r2.0<1>:d     r122.0<1;1,0>:d   4:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r4.6<0;1,0>:ud    0x1:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r4.6<0;1,0>:ud    0x2:uw             
(W)     mov (1|M0)               r98.7<1>:d    r96.6<0;1,0>:d                  
(W)     mov (1|M0)               r98.6<1>:d    r96.7<0;1,0>:d                  
(W)     mov (1|M0)               r98.5<1>:d    r115.2<0;1,0>:d                 
(W)     mov (1|M0)               r98.4<1>:d    r115.3<0;1,0>:d                 
(W)     mov (1|M0)               r98.3<1>:d    r115.4<0;1,0>:d                 
(W)     mov (1|M0)               r98.1<1>:d    r115.5<0;1,0>:d                 
        mov (8|M0)               r113.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r107.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r97.7<1>:d    0:w                              
(W)     mov (2|M0)               r97.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
        add (8|M0)               r104.0<1>:d   r105.0<1;1,0>:d   4:w               {Compacted,I@7}
        and (8|M0)               r103.0<1>:d   r2.0<1;1,0>:d     16:w               {Compacted,I@7}
(W)     mov (1|M0)               r114.6<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r4.6<0;1,0>:ud    0x3:uw             
L4296:
(W)     mov (1|M0)               r2.0<2>:d     r97.1<0;1,0>:d                   {F@1}
(W)     mov (1|M0)               r2.1<2>:d     r114.2<0;1,0>:d                 
(W)     mov (1|M0)               r2.2<2>:d     r97.0<0;1,0>:d                  
(W)     mov (2|M0)               r6.0<1>:f     r2.0<1;1,0>:f                    {Compacted,A@2}
(W)     mov (1|M0)               r2.3<2>:d     r114.1<0;1,0>:d                 
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r93      r6      null:0  0x0            0x0220D580           {$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r7.0<1>:ud    r2.2<1;1,0>:ud                   {I@1}
        shl (8|M0)               r3.0<1>:uw    r105.0<2;1,0>:uw  0x2:uw              {Compacted}
(W)     send.ugm (1|M0)          r91      r7      null:0  0x0            0x0220D580           {A@2,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r3.0<1;1,0>:uw    0xBA0:uw              {A@1}
        shl (8|M0)               r9.0<1>:uw    r104.0<2;1,0>:uw  0x2:uw              {Compacted,$10.src}
(W)     addc (1|M0)              r115.0<1>:ud  r97.1<0;1,0>:ud   r1.6<0;1,0>:ud              {AccWrEn}
(W)     shl (1|M0)               r97.4<1>:d    r97.7<0;1,0>:d    8:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$12.src}
(W)     addc (1|M0)              r114.0<1>:ud  r97.0<0;1,0>:ud   r1.6<0;1,0>:ud              {AccWrEn}
(W)     mov (1|M0)               r97.2<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r98.0<1>:ud   r114.7<0;1,0>:ud  r97.4<0;1,0>:ud  {AccWrEn,I@4}
(W)     mov (1|M0)               r96.7<1>:d    15:w                              
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r96.6<1>:d    0:w                              
(W)     add (1|M0)               r97.6<1>:ud   r6.0<0;1,0>:ud    r114.2<0;1,0>:ud {I@7}
(W)     add (1|M0)               r97.5<1>:ud   r13.0<0;1,0>:ud   r114.1<0;1,0>:ud {I@6}
(W)     add (1|M0)               r97.3<1>:ud   r16.0<0;1,0>:ud   r114.6<0;1,0>:ud {I@4}
        mov (8|M0)               r8.0<1>:d     r[a0.0]<1,0>:d                   {$12.dst}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xBA0:uw              {A@1}
        sync.nop                             null                             {Compacted,$13.src}
        shr (8|M0)               r7.0<1>:ud    r8.0<1;1,0>:ud    r103.0<1;1,0>:d  {I@3}
        mov (8|M0)               r10.0<1>:d    r[a0.0]<1,0>:d                   {$11.src}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r3.0<1;1,0>:uw    0xB60:uw              {A@1}
        mov (8|M0)               r3.0<1>:w     r7.0<2;1,0>:w                    {I@4}
        mov (8|M0)               r102.0<1>:f   r3.0<1;1,0>:hf                   {I@1}
        mov (8|M0)               r11.0<1>:d    r[a0.0]<1,0>:d                   {$13.dst}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xB60:uw              {A@1}
        shr (8|M0)               r12.0<1>:ud   r11.0<1;1,0>:ud   r103.0<1;1,0>:d  {I@3}
        shr (8|M0)               r9.0<1>:ud    r10.0<1;1,0>:ud   r103.0<1;1,0>:d 
        mov (8|M0)               r14.0<1>:w    r12.0<2;1,0>:w                   {I@2}
        mov (8|M0)               r2.0<1>:d     r[a0.0]<1,0>:d                  
        shr (8|M0)               r15.0<1>:ud   r2.0<1;1,0>:ud    r103.0<1;1,0>:d  {I@1}
        and (8|M0)               r100.0<1>:d   r9.0<1;1,0>:d     0xFFFF:uw             
        mov (8|M0)               r101.0<1>:f   r14.0<1;1,0>:hf                 
        and (8|M0)               r99.0<1>:d    r15.0<1;1,0>:d    0xFFFF:uw              {I@2}
L4976:
(W)     and (1|M0) r2.0<1>:ud r96.6<0;1,0>:ud 6:uw {A@1}
(W)     and (1|M0) r1.5<1>:ud r96.6<0;1,0>:ud 1:uw
(W)     shl (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 9:w {I@2}
(W)     shl (1|M0) r1.5<1>:ud r1.5<0;1,0>:ud 7:w {I@2}
(W)     or (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud r1.5<0;1,0>:ud {I@1}
(W)     mov (1|M0)               f1.1<1>:uw    r114.6<0;1,0>:uw                
(W)     addc (1|M0)              r3.0<1>:ud    r115.0<0;1,0>:ud  r2.0<0;1,0>:ud   {AccWrEn,A@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r114.0<0;1,0>:ud  r2.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.2<2>:d     r3.0<0;1,0>:d                    {I@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r3.3<2>:ud    r6.0<0;1,0>:ud    r97.6<0;1,0>:ud  {I@4}
(W)     mov (1|M0)               r5.6<2>:d     r7.0<0;1,0>:d                    {I@4}
(W)     add (1|M0)               r5.7<2>:ud    r8.0<0;1,0>:ud    r97.5<0;1,0>:ud  {I@3}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r9.0<1>:ud    r3.2<1;1,0>:ud                   {I@3}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (2|M0)               r10.0<1>:ud   r5.6<1;1,0>:ud                   {I@2}
(W)     send.ugm (1|M0)          r23      r9      null:0  0x0            0x0240E580           {A@2,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r19      r10     null:0  0x0            0x0240E580           {A@1,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(f1.1)  goto (8|M0)                          L10168                  L10168                
L5208:
(W)     shl (1|M0)               r96.3<1>:d    r96.6<0;1,0>:d    5:w              
        shl (8|M0)               r7.0<1>:d     r23.0<1;1,0>:d    3:w               {Compacted,$10.dst}
(W)     addc (1|M0)              r2.0<1>:ud    r98.0<0;1,0>:ud   r96.3<0;1,0>:ud  {AccWrEn,I@2}
        shl (8|M0)               r8.0<1>:d     r19.0<1;1,0>:d    3:w               {Compacted,$11.dst}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     2040:w               {Compacted,I@4}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2040:w               {Compacted,I@3}
(W)     add (1|M0)               r2.1<1>:ud    r3.0<0;1,0>:ud    r97.3<0;1,0>:ud  {I@3}
        shr (8|M0)               r3.0<1>:ud    r23.0<1;1,0>:ud   5:w              
        send.slm (8|M0)          r89      r7      null:0  0x0            0x02201500           {A@4,$14} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r55      r8      null:0  0x0            0x02201500           {A@3,$15} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r9.0<1>:ud    r19.0<1;1,0>:ud   5:w              
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2040:w               {Compacted,I@2}
        shr (8|M0)               r7.0<1>:ud    r23.0<1;1,0>:ud   21:w               {$14.src}
        shr (8|M0)               r8.0<1>:ud    r19.0<1;1,0>:ud   21:w               {$15.src}
        send.slm (8|M0)          r87      r3      null:0  0x0            0x02201500           {A@3,$0} // wr:1+0, rd:2; load.slm.d32x2.a32
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     2040:w               {Compacted}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     2040:w               {Compacted,I@3}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2040:w               {Compacted,I@3}
        shl (8|M0)               r3.0<1>:d     r24.0<1;1,0>:d    3:w               {Compacted,$0.src}
        send.slm (8|M0)          r53      r9      null:0  0x0            0x02201500           {A@4,$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r83      r7      null:0  0x0            0x02201500           {A@3,$2} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r49      r8      null:0  0x0            0x02201500           {A@2,$3} // wr:1+0, rd:2; load.slm.d32x2.a32
(W)     shl (1|M0)               r2.2<1>:d     r2.0<0;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r20.0<1;1,0>:d    3:w               {Compacted,$1.src}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2040:w               {Compacted,I@3}
        shr (8|M0)               r7.0<1>:ud    r24.0<1;1,0>:ud   13:w               {$2.src}
        shr (8|M0)               r8.0<1>:ud    r20.0<1;1,0>:ud   13:w               {$3.src}
        send.slm (8|M0)          r77      r3      null:0  0x0            0x02201500           {A@3,$4} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r10.0<1>:ud   r19.0<1;1,0>:ud   13:w              
(W)     shr (1|M0)               r5.6<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r5.7<1>:d     r2.1<0;1,0>:d     2:w              
(W)     addc (1|M0)              r6.0<1>:ud    r2.2<0;1,0>:ud    r96.2<0;1,0>:ud  {AccWrEn}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     2040:w               {Compacted}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     2040:w               {Compacted,I@7}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2040:w               {Compacted,I@7}
        shr (8|M0)               r3.0<1>:ud    r24.0<1;1,0>:ud   21:w               {$4.src}
        shr (8|M0)               r2.0<1>:ud    r23.0<1;1,0>:ud   13:w              
        send.slm (8|M0)          r47      r9      null:0  0x0            0x02201500           {A@5,$5} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r73      r7      null:0  0x0            0x02201500           {A@4,$6} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r43      r8      null:0  0x0            0x02201500           {A@3,$7} // wr:1+0, rd:2; load.slm.d32x2.a32
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    2040:w               {Compacted}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2040:w               {Compacted,I@3}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2040:w               {Compacted,I@3}
        shr (8|M0)               r9.0<1>:ud    r20.0<1;1,0>:ud   21:w               {$5.src}
        shr (8|M0)               r7.0<1>:ud    r25.0<1;1,0>:ud   5:w               {$6.src}
        shr (8|M0)               r8.0<1>:ud    r21.0<1;1,0>:ud   5:w               {$7.src}
        send.slm (8|M0)          r51      r10     null:0  0x0            0x02201500           {A@6,$8} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r71      r3      null:0  0x0            0x02201500           {A@5,$9} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r85      r2      null:0  0x0            0x02201500           {A@4,$12} // wr:1+0, rd:2; load.slm.d32x2.a32
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     2040:w               {Compacted,I@3}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     2040:w               {Compacted,I@3}
        shr (8|M0)               r10.0<1>:ud   r20.0<1;1,0>:ud   5:w               {$8.src}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2040:w               {Compacted,I@4}
        shr (8|M0)               r3.0<1>:ud    r25.0<1;1,0>:ud   13:w               {$9.src}
        shr (8|M0)               r2.0<1>:ud    r24.0<1;1,0>:ud   5:w               {$12.src}
        send.slm (8|M0)          r41      r9      null:0  0x0            0x02201500           {A@6,$13} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r67      r7      null:0  0x0            0x02201500           {A@5,$10} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r37      r8      null:0  0x0            0x02201500           {A@3,$11} // wr:1+0, rd:2; load.slm.d32x2.a32
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    2040:w               {Compacted}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2040:w               {Compacted,I@3}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2040:w               {Compacted,I@3}
        shr (8|M0)               r9.0<1>:ud    r21.0<1;1,0>:ud   13:w               {$13.src}
        shl (8|M0)               r7.0<1>:d     r26.0<1;1,0>:d    3:w               {Compacted,$10.src}
        shl (8|M0)               r8.0<1>:d     r22.0<1;1,0>:d    3:w               {Compacted,$11.src}
        send.slm (8|M0)          r45      r10     null:0  0x0            0x02201500           {A@6,$14} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r65      r3      null:0  0x0            0x02201500           {A@5,$15} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r75      r2      null:0  0x0            0x02201500           {A@4,$0} // wr:1+0, rd:2; load.slm.d32x2.a32
(W)     or (1|M0)                r6.1<1>:d     r5.7<0;1,0>:d     r5.6<0;1,0>:d   
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     2040:w               {Compacted,I@4}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     2040:w               {Compacted,I@4}
        shl (8|M0)               r10.0<1>:d    r21.0<1;1,0>:d    3:w               {Compacted,$14.src}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2040:w               {Compacted,I@5}
        shr (8|M0)               r3.0<1>:ud    r26.0<1;1,0>:ud   5:w               {$15.src}
        shl (8|M0)               r2.0<1>:d     r25.0<1;1,0>:d    3:w               {Compacted,$0.src}
(W)     shl (1|M0)               r5.6<1>:d     r96.6<0;1,0>:d    1:w              
        send.slm (8|M0)          r35      r9      null:0  0x0            0x02201500           {A@7,$1} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r61      r7      null:0  0x0            0x02201500           {A@6,$2} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r31      r8      null:0  0x0            0x02201500           {A@4,$3} // wr:1+0, rd:2; load.slm.d32x2.a32
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    2040:w               {Compacted}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2040:w               {Compacted,I@4}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2040:w               {Compacted,I@4}
        shr (8|M0)               r9.0<1>:ud    r22.0<1;1,0>:ud   5:w               {$1.src}
        sync.nop                             null                             {Compacted,$2.src}
        shr (8|M0)               r7.0<1>:ud    r100.0<1;1,0>:ud  r5.6<0;1,0>:d    {I@5}
        shr (8|M0)               r8.0<1>:ud    r99.0<1;1,0>:ud   r5.6<0;1,0>:d    {$3.src}
        send.slm (8|M0)          r39      r10     null:0  0x0            0x02201500           {A@6,$4} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r59      r3      null:0  0x0            0x02201500           {A@5,$5} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r69      r2      null:0  0x0            0x02201500           {A@4,$6} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r11.0<1>:ud   r26.0<1;1,0>:ud   21:w              
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     2040:w               {Compacted,I@4}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     4:w               {Compacted,I@4}
        shr (8|M0)               r10.0<1>:ud   r21.0<1;1,0>:ud   21:w               {$4.src}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@5}
(W)     shl (1|M0)               r3.0<1>:d     r96.6<0;1,0>:d    2:w               {Compacted,$5.src}
        shr (8|M0)               r2.0<1>:ud    r25.0<1;1,0>:ud   21:w               {$6.src}
        send.slm (8|M0)          r29      r9      null:0  0x0            0x02201500           {A@6,$7} // wr:1+0, rd:2; load.slm.d32x2.a32
        shr (8|M0)               r12.0<1>:ud   r22.0<1;1,0>:ud   21:w              
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    2040:w               {Compacted}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     48:w               {Compacted,I@7}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    2040:w               {Compacted,I@7}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@7}
        shr (8|M0)               r13.0<1>:ud   r92.0<1;1,0>:ud   r3.0<0;1,0>:d    {I@7}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2040:w               {Compacted,I@7}
        shr (8|M0)               acc2.0<1>:ud  r94.0<1;1,0>:ud   r3.0<0;1,0>:d   
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r14.0<1>:ud   r6.0<0;1,0>:ud    0x20:ud              {AccWrEn,F@1}
        send.slm (8|M0)          r81      r11     null:0  0x0            0x02201500           {A@7,$8} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r33      r10     null:0  0x0            0x02201500           {A@7,$9} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r63      r2      null:0  0x0            0x02201500           {A@4,$12} // wr:1+0, rd:2; load.slm.d32x2.a32
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    2040:w               {Compacted}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    r13.0<1;0>:ud     r96.7<0;0>:ud     r8.0<1>:ud       // s0&s1|s2
        bfn.0xF8 (8|M0)          r7.0<1>:ud    acc2.0<1;0>:ud    r96.7<0;0>:ud     r7.0<1>:ud       // s0&s1|s2
(W)     add3 (1|M0)              r5.6<1>:ud    r3.0<0;0>:ud      r6.1<0;0>:ud      r4.7<0>:ud       {I@5}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$8.src}
        shr (8|M0)               r10.0<1>:ud   r22.0<1;1,0>:ud   13:w               {$9.src}
        shr (8|M0)               r2.0<1>:ud    r26.0<1;1,0>:ud   13:w               {$12.src}
(W)     addc (1|M0)              r9.0<1>:ud    r6.0<0;1,0>:ud    0x40:ud              {AccWrEn,$7.src}
        send.slm (8|M0)          r79      r12     null:0  0x0            0x02201500           {A@7,$13} // wr:1+0, rd:2; load.slm.d32x2.a32
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     -32:w               {Compacted,I@7}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     -32:w               {Compacted,I@7}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    2040:w               {Compacted,I@5}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2040:w               {Compacted,I@5}
(W)     mov (1|M0)               r12.0<2>:f    r6.0<0;1,0>:f                    {Compacted,$13.src}
(W)     mov (1|M0)               r12.1<2>:d    r5.6<0;1,0>:d                   
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        send.slm (8|M0)          r27      r10     null:0  0x0            0x02201500           {A@4,$10} // wr:1+0, rd:2; load.slm.d32x2.a32
        send.slm (8|M0)          r57      r2      null:0  0x0            0x02201500           {A@3,$11} // wr:1+0, rd:2; load.slm.d32x2.a32
        mov (8|M0)               r10.0<1>:f    r8.0<1;1,0>:d                    {Compacted,$10.src}
        mov (8|M0)               r2.0<1>:f     r7.0<1;1,0>:d                    {Compacted,$11.src}
(W)     send.ugm (1|M0)          r7       r12     null:0  0x0            0x0210C580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     add (1|M0)               r8.1<2>:ud    r13.0<0;1,0>:ud   r5.6<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r8.0<2>:f     r9.0<0;1,0>:f                    {Compacted}
        mul (8|M0)               r117.0<1>:f   r102.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
(W)     send.ugm (1|M0)          r2       r8      null:0  0x0            0x0210C580           {A@1,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mul (8|M0)               r116.0<1>:f   r101.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     addc (1|M0)              r10.0<1>:ud   r6.0<0;1,0>:ud    0x60:ud              {AccWrEn,F@1}
(W)     mov (1|M0)               r16.0<2>:f    r14.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r16.1<2>:ud   r11.0<0;1,0>:ud   r5.6<0;1,0>:ud  
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r15      r16     null:0  0x0            0x0210C580           {A@1,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r18.0<2>:f    r10.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r18.1<2>:ud   r3.0<0;1,0>:ud    r5.6<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r17      r18     null:0  0x0            0x0210C580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Paired bytes return (x0,x1) then (x16,x17). Read the middle registers in reverse
// order to preserve the original x0,x16,x1,x17 FMA sequence.
        mad (8|M0)               acc0.0<1>:f   r97.2<0;0>:f      r89.0<1;0>:f      r7.0<0>:f        {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   r97.2<0;0>:f      r55.0<1;0>:f      r7.0<0>:f        {Compacted,$15.dst}
        sync.nop null {$15.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r87.0<1;0>:f      r2.0<0>:f        {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r2.0<0>:f        {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r7.1<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r56.0<1;0>:f      r7.1<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r2.1<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r2.1<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r85.0<1;0>:f      r7.2<0>:f        {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r51.0<1;0>:f      r7.2<0>:f        {Compacted,$8.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r83.0<1;0>:f      r2.2<0>:f        {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r49.0<1;0>:f      r2.2<0>:f        {Compacted,$3.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r7.3<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r7.3<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r2.3<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r2.3<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r77.0<1;0>:f      r7.4<0>:f        {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r7.4<0>:f        {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:f      r2.4<0>:f        {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r45.0<1;0>:f      r2.4<0>:f        {Compacted,$14.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r7.5<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r48.0<1;0>:f      r7.5<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r2.5<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r2.5<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r73.0<1;0>:f      r7.6<0>:f        {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r7.6<0>:f        {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r2.6<0>:f        {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r2.6<0>:f        {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r7.7<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r44.0<1;0>:f      r7.7<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r2.7<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r2.7<0>:f        {Compacted}
        sync.nop                             null                             {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r69.0<1;0>:f      r15.0<0>:f       {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r15.0<0>:f       {Compacted,$4.dst}
        sync.nop null {$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r67.0<1;0>:f      r17.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r37.0<1;0>:f      r17.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r15.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r15.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.0<1;0>:f      r15.2<0>:f       {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r35.0<1;0>:f      r15.2<0>:f       {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r17.2<0>:f       {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r33.0<1;0>:f      r17.2<0>:f       {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r15.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r36.0<1;0>:f      r15.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r17.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r34.0<1;0>:f      r17.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r61.0<1;0>:f      r15.4<0>:f       {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r31.0<1;0>:f      r15.4<0>:f       {Compacted,$3.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r17.4<0>:f       {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r29.0<1;0>:f      r17.4<0>:f       {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r15.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r15.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r17.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r17.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r57.0<1;0>:f      r15.6<0>:f       {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r27.0<1;0>:f      r15.6<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r81.0<1;0>:f      r17.6<0>:f       {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r79.0<1;0>:f      r17.6<0>:f       {Compacted,$13.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r15.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r15.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r17.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r80.0<1;0>:f      r17.7<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     acc0.0<1;0>:f     r117.0<1>:f      {Compacted}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     acc1.0<1;0>:f     r116.0<1>:f      {Compacted}
(~f1.0) goto (8|M0)                          L10168                  L10168                
L7568:
(W)     addc (1|M0)              r2.0<1>:ud    r97.4<0;1,0>:ud   r96.3<0;1,0>:ud  {AccWrEn,A@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r98.2<1>:d    r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.1<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r5.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     addc (1|M0)              r6.0<1>:ud    r98.2<0;1,0>:ud   r98.7<0;1,0>:ud  {AccWrEn,I@3}
(W)     or (1|M0)                r5.2<1>:d     r5.6<0;1,0>:d     r3.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    0x20:ud              {AccWrEn,I@3}
(W)     add3 (1|M0)              r6.1<1>:ud    r7.0<0;0>:ud      r5.2<0;0>:ud      r98.6<0>:ud      {I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r10.0<1>:ud   r6.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r12.0<2>:d    r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r12.1<2>:d    r6.1<0;1,0>:d                    {I@4}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r2       r12     null:0  0x0            0x0210C580           {A@2,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r14.0<2>:d    r10.0<0;1,0>:d                  
(W)     add (1|M0)               r14.1<2>:ud   r11.0<0;1,0>:ud   r6.1<0;1,0>:ud   {I@2}
(W)     addc (1|M0)              r13.0<1>:ud   r6.0<0;1,0>:ud    0x60:ud              {AccWrEn}
(W)     send.ugm (1|M0)          r3       r14     null:0  0x0            0x0210C580           {A@2,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r16.0<2>:d    r8.0<0;1,0>:d                   
(W)     add (1|M0)               r16.1<2>:ud   r9.0<0;1,0>:ud    r6.1<0;1,0>:ud  
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r15      r16     null:0  0x0            0x0210C580           {A@2,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r18.0<2>:d    r13.0<0;1,0>:d                  
(W)     add (1|M0)               r18.1<2>:ud   r7.0<0;1,0>:ud    r6.1<0;1,0>:ud   {I@2}
(W)     send.ugm (1|M0)          r17      r18     null:0  0x0            0x0210C580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mad (8|M0)               acc0.0<1>:f   r97.2<0;0>:f      r89.0<1;0>:f      r2.0<0>:f        {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   r97.2<0;0>:f      r55.0<1;0>:f      r2.0<0>:f        {Compacted}
        sync.nop null {$15.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r87.0<1;0>:f      r3.0<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r3.0<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r2.1<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r56.0<1;0>:f      r2.1<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r3.1<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r3.1<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r85.0<1;0>:f      r2.2<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r51.0<1;0>:f      r2.2<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r83.0<1;0>:f      r3.2<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r49.0<1;0>:f      r3.2<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r2.3<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r2.3<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r3.3<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r3.3<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r77.0<1;0>:f      r2.4<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r2.4<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:f      r3.4<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r45.0<1;0>:f      r3.4<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r2.5<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r48.0<1;0>:f      r2.5<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r3.5<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r3.5<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r73.0<1;0>:f      r2.6<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r2.6<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r3.6<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r3.6<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r2.7<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r44.0<1;0>:f      r2.7<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r3.7<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r3.7<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r69.0<1;0>:f      r15.0<0>:f       {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r15.0<0>:f       {Compacted}
        sync.nop null {$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r67.0<1;0>:f      r17.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r37.0<1;0>:f      r17.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r15.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r15.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.0<1;0>:f      r15.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r35.0<1;0>:f      r15.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r33.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r15.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r36.0<1;0>:f      r15.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r17.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r34.0<1;0>:f      r17.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r61.0<1;0>:f      r15.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r31.0<1;0>:f      r15.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r17.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r29.0<1;0>:f      r17.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r15.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r15.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r17.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r17.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r57.0<1;0>:f      r15.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r27.0<1;0>:f      r15.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r81.0<1;0>:f      r17.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r79.0<1;0>:f      r17.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r15.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r15.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r17.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r80.0<1;0>:f      r17.7<0>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     acc0.0<1;0>:f     r117.0<1>:f      {Compacted}
        mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     acc1.0<1;0>:f     r116.0<1>:f      {Compacted}
(~f0.1) goto (8|M0)                          L10168                  L10168                
L8488:
(W)     addc (1|M0)              r2.0<1>:ud    r98.2<0;1,0>:ud   r98.5<0;1,0>:ud  {AccWrEn,A@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r2.0<0;1,0>:ud    0x20:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r2.1<1>:ud    r3.0<0;0>:ud      r5.2<0;0>:ud      r98.4<0>:ud      {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r2.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r10.0<2>:d    r2.0<0;1,0>:d                   
(W)     mov (1|M0)               r10.1<2>:d    r2.1<0;1,0>:d                    {I@4}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r11      r10     null:0  0x0            0x0210C580           {A@2,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r12.0<2>:d    r8.0<0;1,0>:d                   
(W)     add (1|M0)               r12.1<2>:ud   r9.0<0;1,0>:ud    r2.1<0;1,0>:ud   {I@2}
(W)     addc (1|M0)              r14.0<1>:ud   r2.0<0;1,0>:ud    0x60:ud              {AccWrEn}
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x0210C580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r16.0<2>:d    r6.0<0;1,0>:d                   
(W)     add (1|M0)               r16.1<2>:ud   r7.0<0;1,0>:ud    r2.1<0;1,0>:ud  
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r15      r16     null:0  0x0            0x0210C580           {A@2,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r18.0<2>:d    r14.0<0;1,0>:d                  
(W)     add (1|M0)               r18.1<2>:ud   r3.0<0;1,0>:ud    r2.1<0;1,0>:ud   {I@2}
(W)     send.ugm (1|M0)          r17      r18     null:0  0x0            0x0210C580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mad (8|M0)               acc0.0<1>:f   r97.2<0;0>:f      r89.0<1;0>:f      r11.0<0>:f       {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   r97.2<0;0>:f      r55.0<1;0>:f      r11.0<0>:f       {Compacted}
        sync.nop null {$3.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r87.0<1;0>:f      r13.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r13.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r11.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r56.0<1;0>:f      r11.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r85.0<1;0>:f      r11.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r51.0<1;0>:f      r11.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r83.0<1;0>:f      r13.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r49.0<1;0>:f      r13.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r11.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r11.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r13.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r13.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r77.0<1;0>:f      r11.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r11.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:f      r13.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r45.0<1;0>:f      r13.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r11.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r48.0<1;0>:f      r11.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r13.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r13.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r73.0<1;0>:f      r11.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r11.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r13.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r13.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r11.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r44.0<1;0>:f      r11.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r13.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r13.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r69.0<1;0>:f      r15.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r15.0<0>:f       {Compacted}
        sync.nop null {$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r67.0<1;0>:f      r17.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r37.0<1;0>:f      r17.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r15.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r15.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.0<1;0>:f      r15.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r35.0<1;0>:f      r15.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r33.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r15.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r36.0<1;0>:f      r15.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r17.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r34.0<1;0>:f      r17.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r61.0<1;0>:f      r15.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r31.0<1;0>:f      r15.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r17.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r29.0<1;0>:f      r17.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r15.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r15.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r17.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r17.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r57.0<1;0>:f      r15.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r27.0<1;0>:f      r15.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r81.0<1;0>:f      r17.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r79.0<1;0>:f      r17.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r15.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r15.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r17.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r80.0<1;0>:f      r17.7<0>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc0.0<1;0>:f     r117.0<1>:f      {Compacted}
        mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     acc1.0<1;0>:f     r116.0<1>:f      {Compacted}
(~f0.0) goto (8|M0)                          L10168                  L10168                
L9336:
(W)     addc (1|M0)              r2.0<1>:ud    r98.2<0;1,0>:ud   r98.3<0;1,0>:ud  {AccWrEn,A@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r2.0<0;1,0>:ud    0x20:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r2.1<1>:ud    r3.0<0;0>:ud      r5.2<0;0>:ud      r98.1<0>:ud      {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r2.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r10.0<2>:d    r2.0<0;1,0>:d                   
(W)     mov (1|M0)               r10.1<2>:d    r2.1<0;1,0>:d                    {I@4}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r11      r10     null:0  0x0            0x0210C580           {A@2,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r12.0<2>:d    r8.0<0;1,0>:d                   
(W)     add (1|M0)               r12.1<2>:ud   r9.0<0;1,0>:ud    r2.1<0;1,0>:ud   {I@2}
(W)     addc (1|M0)              r14.0<1>:ud   r2.0<0;1,0>:ud    0x60:ud              {AccWrEn}
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x0210C580           {A@2,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r16.0<2>:d    r6.0<0;1,0>:d                   
(W)     add (1|M0)               r16.1<2>:ud   r7.0<0;1,0>:ud    r2.1<0;1,0>:ud  
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r15      r16     null:0  0x0            0x0210C580           {A@2,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r18.0<2>:d    r14.0<0;1,0>:d                  
(W)     add (1|M0)               r18.1<2>:ud   r3.0<0;1,0>:ud    r2.1<0;1,0>:ud   {I@2}
(W)     send.ugm (1|M0)          r17      r18     null:0  0x0            0x0210C580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mad (8|M0)               acc0.0<1>:f   r97.2<0;0>:f      r89.0<1;0>:f      r11.0<0>:f       {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   r97.2<0;0>:f      r55.0<1;0>:f      r11.0<0>:f       {Compacted}
        sync.nop null {$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r87.0<1;0>:f      r13.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r13.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r11.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r56.0<1;0>:f      r11.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r85.0<1;0>:f      r11.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r51.0<1;0>:f      r11.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r83.0<1;0>:f      r13.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r49.0<1;0>:f      r13.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r11.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r11.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r13.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r13.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r77.0<1;0>:f      r11.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r11.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:f      r13.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r45.0<1;0>:f      r13.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r11.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r48.0<1;0>:f      r11.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r13.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r13.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r73.0<1;0>:f      r11.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r11.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r13.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r13.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r11.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r44.0<1;0>:f      r11.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r13.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r13.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r69.0<1;0>:f      r15.0<0>:f       {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r15.0<0>:f       {Compacted}
        sync.nop null {$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r67.0<1;0>:f      r17.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r37.0<1;0>:f      r17.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r15.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r15.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r65.0<1;0>:f      r15.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r35.0<1;0>:f      r15.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r33.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r15.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r36.0<1;0>:f      r15.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r17.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r34.0<1;0>:f      r17.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r61.0<1;0>:f      r15.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r31.0<1;0>:f      r15.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r17.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r29.0<1;0>:f      r17.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r15.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r32.0<1;0>:f      r15.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r17.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r17.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r57.0<1;0>:f      r15.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r27.0<1;0>:f      r15.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r81.0<1;0>:f      r17.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r79.0<1;0>:f      r17.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r15.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r15.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r17.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r80.0<1;0>:f      r17.7<0>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc0.0<1;0>:f     r117.0<1>:f      {Compacted}
        mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     acc1.0<1;0>:f     r116.0<1>:f      {Compacted}
L10168:
        join (8|M0)                          L10248                                
L10184:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r96.6<0;1,0>:ud   0x7:uw             
(~f1.1) goto (8|M0)                          L10248                  L10248                
L10216:
(W)     add (1|M0)               r96.6<1>:d    r96.6<0;1,0>:d    1:w              
(W)     jmpi                                 L4976                                
L10248:
        join (8|M0)                          L10432                                
L10264:
(W)     add (1|M0)               r97.7<1>:d    r97.7<0;1,0>:d    1:w              
(W)     addc (1|M0)              r6.0<1>:ud    r97.1<0;1,0>:ud   0x1100:ud              {AccWrEn,A@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r97.7<0;1,0>:ud   r114.4<0;1,0>:ud {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r115.0<1>:ud  r97.0<0;1,0>:ud   0x1100:ud              {AccWrEn}
(W)     add (1|M0)               r114.2<1>:ud  r2.0<0;1,0>:ud    r114.2<0;1,0>:ud {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r114.1<1>:ud  r3.0<0;1,0>:ud    r114.1<0;1,0>:ud {I@1}
(~f1.1) goto (8|M0)                          L10432                  L10432                
L10392:
(W)     mov (1|M0)               r97.0<1>:f    r115.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r97.1<1>:d    r6.0<0;1,0>:d                   
(W)     jmpi                                 L4296                                
L10432:
        join (8|M0)                          L11616                                
L10448:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r4.6<0;1,0>:d     0:w              
(f0.0)  goto (8|M0)                          L11616                  L11616                
L10480:
        mov (8|M0)               r2.0<1>:d     r118.0<1;1,0>:uw                
        mul (8|M0)               r8.0<1>:f     r106.0<1;1,0>:f   -1.442695e+00:f              
        addc (8|M0)              r3.0<1>:ud    r115.1<0;1,0>:ud  r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        sync.nop                             null                             {Compacted,F@1}
        sync.nop                             null                             {Compacted,$10.src}
        math.exp (8|M0)          r9.0<1>:f     r8.0<1;1,0>:f                    {$12}
        shl (8|M0)               r6.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@1}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r126.0<1>:ud  r6.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r7.0<1>:d     r7.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$12.dst}
        add3 (8|M0)              r125.0<1>:ud  acc0.0<1;0>:ud    r7.0<1;0>:ud      r5.1<0>:ud       {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r114.5<0;1,0>:ud  r5.6<0;1,0>:uw  
(W)     mach (1|M0)              r11.0<1>:ud   r114.5<0;1,0>:ud  r5.3<0;1,0>:ud   {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r9.0<1;1,0>:f                    {$13}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$11.src}
(W)     shl (1|M0)               r3.2<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r3.0<1>:d     r10.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.1<1>:ud    r10.0<0;1,0>:ud   30:w              
        addc (8|M0)              r6.0<1>:ud    r126.0<1;1,0>:ud  r3.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r4.6<0;1,0>:d     1:w              
        mul (8|M0)               acc2.0<1>:f   r106.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$13.dst}
(W)     or (1|M0)                r5.6<1>:d     r3.2<0;1,0>:d     r3.1<0;1,0>:d    {I@3}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r2.0<1>:f     acc2.0<1;1,0>:f   r110.0<1;1,0>:f  {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r7.0<1;0>:ud      r125.0<1;0>:ud    r5.6<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r2:1    0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L11616                  L11616                
L10856:
        mul (8|M0)               r2.0<1>:f     r107.0<1;1,0>:f   -1.442695e+00:f               {$14.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r96.4<0;1,0>:ud   r5.6<0;1,0>:uw  
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {$15}
(W)     mach (1|M0)              r8.0<1>:ud    r96.4<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$15.dst}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {$0}
(W)     shl (1|M0)               r5.6<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r5.7<1>:ud    r7.0<0;1,0>:ud    30:w              
        addc (8|M0)              r2.0<1>:ud    r126.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r4.6<0;1,0>:ud    0x2:uw             
        mul (8|M0)               acc2.0<1>:f   r107.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$0.dst}
(W)     or (1|M0)                r10.0<1>:d    r9.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   r111.0<1;1,0>:f  {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r11.0<1;0>:ud     r125.0<1;0>:ud    r10.0<0>:ud      {I@1}
        mov (8|M0)               r12.0<2>:d    r2.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r6:1    0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L11616                  L11616                
L11120:
        mul (8|M0)               r2.0<1>:f     r108.0<1;1,0>:f   -1.442695e+00:f              
(W)     mul (1|M0)               acc0.0<1>:ud  r96.1<0;1,0>:ud   r5.6<0;1,0>:uw  
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {$2}
(W)     mach (1|M0)              r8.0<1>:ud    r96.1<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$2.dst}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {$3}
(W)     shl (1|M0)               r5.6<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r5.7<1>:ud    r7.0<0;1,0>:ud    30:w              
        addc (8|M0)              r2.0<1>:ud    r126.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r4.6<0;1,0>:d     3:w              
        mul (8|M0)               acc2.0<1>:f   r108.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$3.dst}
(W)     or (1|M0)                r10.0<1>:d    r9.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   r112.0<1;1,0>:f  {Compacted,$1.src}
        add3 (8|M0)              r12.1<2>:ud   r11.0<1;0>:ud     r125.0<1;0>:ud    r10.0<0>:ud      {I@1}
        mov (8|M0)               r12.0<2>:d    r2.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r6:1    0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L11616                  L11616                
L11384:
        mul (8|M0)               r2.0<1>:f     r109.0<1;1,0>:f   -1.442695e+00:f              
(W)     mul (1|M0)               acc0.0<1>:ud  r96.0<0;1,0>:ud   r5.6<0;1,0>:uw  
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {$5}
(W)     mach (1|M0)              r8.0<1>:ud    r96.0<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$5.dst}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {$6}
(W)     shl (1|M0)               r5.6<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r5.7<1>:ud    r7.0<0;1,0>:ud    30:w              
        addc (8|M0)              r2.0<1>:ud    r126.0<1;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        mul (8|M0)               acc2.0<1>:f   r109.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$6.dst}
(W)     or (1|M0)                r10.0<1>:d    r9.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   r113.0<1;1,0>:f  {Compacted,$4.src}
        add3 (8|M0)              r12.1<2>:ud   r11.0<1;0>:ud     r125.0<1;0>:ud    r10.0<0>:ud      {I@1}
        mov (8|M0)               r12.0<2>:d    r2.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r6:1    0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
L11616:
        join (8|M0)                          L11632                                
L11632:
(W)     mov (8|M0)               r127.0<1>:f   r95.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L11656:
(W)     mov (16|M0)              null<1>:ud    0xE7692CFA:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDF5EED40:ud                             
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
