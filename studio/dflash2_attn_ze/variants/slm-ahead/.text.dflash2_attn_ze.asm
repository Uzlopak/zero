L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r98.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.7<0;1,0>:d     0:w               {A@1}
(W)     mov (1|M0)               r99.3<1>:d    r98.1<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r99.2<1>:d    r98.6<0;1,0>:d                  
(W)     mov (1|M0)               r99.24<2>:b   r98.8<0;1,0>:b                  
(W)     mov (8|M0)               r115.0<1>:w   0x76543210:v                              
(W)     shl (1|M0)               r99.0<1>:d    r5.7<0;1,0>:d     7:w               {Compacted}
(~f0.1) goto (8|M0)                          L440                  L440                
L408:
(W)     mov (1|M0)               r99.1<1>:d    -1:w                              
        goto (8|M0)                          L440                  L816                
L440:
        join (8|M0)                          L816                                
L456:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.0<1>:f     r5.7<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted,$1.dst}
(W)     math.inv (1|M0)          r8.1<1>:f     r8.0<0;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r3.2<1>:f     r5.6<0;1,0>:ud                  
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r6.4<1>:f     r8.1<0;0>:f       r3.3<0;0>:f       r8.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r8.0<0;1,0>:f                    {$0.dst}
(W)     mov (1|M0)               r6.6<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r6.5<1>:f     r3.2<0;1,0>:f     r6.4<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.7<0;1,0>:d     -r2.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:d     r5.6<0;1,0>:d     -r6.6<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r6.5<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r9.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r9.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.0<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r9.1<0;0>:f       r7.1<0;0>:f       -r9.0<0>:f      
(W)     add (1|M0)               r10.0<1>:f    r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r11.0<1>:f    r6.4<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r12.0<1>:ud   r11.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r12.1<1>:d    r12.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r12.1<0;1,0>:d    r5.14<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r13.0<1>:d    r12.1<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r14.0<1>:d    r5.6<0;1,0>:d     -r13.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.1   r16.0<1>:ud   r14.0<0;1,0>:ud   r5.7<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r99.1<1>:d    r12.0<0;0>:d      r7.0<0;0>:d       -r16.0<0>:d      {I@1}
L816:
        join (8|M0)                          L832                                
L832:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r99.1<0;1,0>:d    0:w               {I@2}
(~f0.0) goto (8|M0)                          L896                  L896                
L864:
(W)     mov (1|M0)               r5.7<1>:d     -128:w                              
        goto (8|M0)                          L896                  L1280                
L896:
        join (8|M0)                          L1280                                
L912:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.0<1>:f     r99.1<0;1,0>:ud                  {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted,$1.dst}
(W)     math.inv (1|M0)          r8.1<1>:f     r8.0<0;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r3.2<1>:f     r99.3<0;1,0>:ud                 
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r6.4<1>:f     r8.1<0;0>:f       r3.3<0;0>:f       r8.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r8.0<0;1,0>:f                    {$0.dst}
(W)     mov (1|M0)               r6.6<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r6.5<1>:f     r3.2<0;1,0>:f     r6.4<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r99.1<0;1,0>:d    -r2.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:d     r99.3<0;1,0>:d    -r6.6<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r6.5<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r9.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r9.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.0<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r9.1<0;0>:f       r7.1<0;0>:f       -r9.0<0>:f      
(W)     add (1|M0)               r10.0<1>:f    r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r11.0<1>:f    r6.4<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r12.0<1>:ud   r11.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r12.1<1>:d    r12.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r12.1<0;1,0>:d    r99.2<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r13.0<1>:d    r12.1<0;1,0>:d    r99.1<0;1,0>:d  
(W)     add (1|M0)               r14.0<1>:d    r99.3<0;1,0>:d    -r13.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.0   r16.0<1>:ud   r14.0<0;1,0>:ud   r99.1<0;1,0>:ud  {I@1}
(W)     add3 (1|M0)              r15.0<1>:d    r12.0<0;0>:d      r7.0<0;0>:d       -r16.0<0>:d      {I@1}
(W)     shl (1|M0)               r5.7<1>:d     r15.0<0;1,0>:d    7:w               {Compacted,I@1}
L1280:
        join (8|M0)                          L1296                                
L1296:
(W)     mul (1|M0)               acc0.0<1>:ud  r99.2<0;1,0>:ud   r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:ud    r99.2<0;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn,$1.dst}
(W)     mov (2|M0)               r9.0<1>:ud    r5.4<1;1,0>:ud                  
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$0.dst}
        mov (8|M0)               r101.0<1>:d   r1.0<1;1,0>:uw                  
(W)     addc (1|M0)              r7.0<1>:ud    r2.0<0;1,0>:ud    r99.3<0;1,0>:ud  {AccWrEn,I@2}
(W)     send.ugm (1|M0)          r12      r9      null:0  0x0            0x02108580           {$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        shl (8|M0)               r100.0<1>:d   r101.0<1;1,0>:d   2:w               {Compacted,I@3}
(W)     add (1|M0)               r7.1<1>:ud    r8.0<0;1,0>:ud    r3.0<0;1,0>:ud   {Compacted,I@2}
(W)     shr (1|M0)               r6.4<1>:ud    r7.0<0;1,0>:ud    23:w              
(W)     shl (2|M0)               r107.0<1>:d   r7.0<1;1,0>:d     9:w               {Compacted,I@2}
        shr (8|M0)               r102.0<1>:ud  r101.0<1;1,0>:ud  30:w              
(W)     addc (1|M0)              r10.0<1>:ud   r107.0<0;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r99.5<1>:d    r107.1<0;1,0>:d   r6.4<0;1,0>:d   
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r10.0<0;1,0>:ud   r100.0<1;1,0>:ud {AccWrEn,Compacted,I@3}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     add3 (1|M0)              r12.1<1>:ud   r11.0<0;0>:ud     r99.5<0;0>:ud     r4.1<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r120.0<1>:d   r1.0<1;1,0>:uw                  
        add3 (8|M0)              r3.0<1>:ud    acc0.0<1;0>:ud    r12.1<0;0>:ud     r102.0<1>:ud     {I@3}
        shl (8|M0)               r9.0<1>:d     r120.0<1;1,0>:d   2:w               {Compacted,I@2}
        mov (8|M0)               r14.1<2>:ud   r3.0<1;1,0>:ud                   {I@2}
        mov (8|M0)               r14.0<2>:d    r13.0<1;1,0>:d                  
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     268443680:d               {I@3}
        send.ugm (8|M0)          r7       r14     null:0  0x0            0x04180580           {A@2,$6} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     add (1|M0)               r13.0<1>:d    r99.2<0;1,0>:d    1:w               {Compacted}
(W)     add (1|M0)               r18.0<1>:d    r12.0<0;1,0>:d    r99.2<0;1,0>:d   {Compacted}
(W)     add3 (1|M0)              r8.0<1>:d     r12.0<0;0>:d      r99.2<0;0>:d      1:w              
(W)     add3 (1|M0)              r6.4<1>:d     r18.0<0;0>:d      -r6.0<0;0>:d      1:w               {I@2}
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r6.4<0;1,0>:ud    r8.0<0;1,0>:ud   {I@1}
(W&~f0.0) sel (1|M0)             r99.3<1>:d    r6.4<0;1,0>:d     0:w              
(W)     cmp (1|M0)    (eq)f0.0   r2.1<1>:d     r6.2<0;1,0>:d     0:w              
(W)     add (1|M0)               r2.0<1>:d     r12.0<0;1,0>:d    -r99.3<0;1,0>:d  {Compacted,I@2}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    r12.0<0;1,0>:ud  {I@1}
(W)     bfn.0xD8 (1|M0)          r99.4<1>:ud   r2.1<0;0>:ud      r6.3<0;0>:ud      r13.0<0>:ud      // s0&s1|~s0&s2
(W&~f0.1) sel (1|M0)             r5.4<1>:d     r2.0<0;1,0>:d     0:w              
(W)     add (1|M0)               r99.1<1>:d    r5.4<0;1,0>:d     r99.4<0;1,0>:d   {I@1}
        send.slm (8|M0)          null     r9      r7:1    0x0            0x02000504           {$6} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r3       r98     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r8.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r8.10<1>:ub   r98.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$7.dst}
(W)     send.gtwy (1|M0)         null     r8      null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r6.1<0;1,0>:d     0:w              
(~f0.1) goto (8|M0)                          L1992                  L1992                
L1960:
        mov (8|M0)               r121.0<1>:d   -1:w                              
        goto (8|M0)                          L1992                  L2408                
L1992:
        join (8|M0)                          L2408                                
L2008:
        add (8|M0)               r2.0<1>:d     r99.3<0;1,0>:d    r120.0<1;1,0>:d  {Compacted}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r8.0<1>:f     r6.1<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r6.5<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.1<1>:f     r8.0<0;1,0>:f                    {@2,$9}
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r7.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mad (1|M0)               r9.0<1>:f     r8.1<0;0>:f       r6.5<0;0>:f       r8.1<0>:f        {F@2}
(W)     mov (1|M0)               r3.0<1>:ud    r8.0<0;1,0>:f                   
        mov (8|M0)               r11.0<1>:ud   r7.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r10.0<1>:f    r7.0<1;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r6.4<1>:d     r6.1<0;1,0>:d     -r3.0<0;1,0>:d   {I@2}
        add3 (8|M0)              r11.0<1>:d    r99.3<0;0>:d      r120.0<1;0>:d     -r11.0<1>:d      {I@2}
        mov (8|M0)               r12.0<1>:ud   r10.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r9.1<1>:f     r6.4<0;1,0>:ud                   {I@3}
        mov (8|M0)               r13.0<1>:f    r11.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r18.0<1>:f    r12.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       r18.0<1;0>:f      -r8.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r13.0<1;0>:f      r18.0<1;0>:f      -r9.1<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r16.0<1>:f    r9.0<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r19.0<1>:ud   r16.0<1;1,0>:f                   {A@1}
        add (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r19.0<1;1,0>:d    r6.2<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r19.0<1>:d    r19.0<1;1,0>:d    r6.1<0;1,0>:d    {Compacted}
        add3 (8|M0)              r10.0<1>:d    r99.3<0;0>:d      r120.0<1;0>:d     -r19.0<1>:d      {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   r6.1<0;1,0>:ud   {I@1}
(~f1.1) sel (8|M0)               r24.0<1>:d    r6.1<0;1,0>:d     0:w              
        add3 (8|M0)              r121.0<1>:d   r2.0<1;0>:d       -r19.0<1;0>:d     -r24.0<1>:d      {I@1}
L2408:
        join (8|M0)                          L2424                                
L2424:
(~f0.1) goto (8|M0)                          L2472                  L2472                
L2440:
(W)     mov (1|M0)               r99.2<1>:d    -1:w                              
        goto (8|M0)                          L2472                  L2872                
L2472:
        join (8|M0)                          L2872                                
L2488:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r8.0<1>:f     r6.1<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.1<1>:f     r8.0<0;1,0>:f                    {@2,$10}
(W)     mov (1|M0)               r3.2<1>:f     0x80:uw                             
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mad (1|M0)               r6.4<1>:f     r8.1<0;0>:f       r3.3<0;0>:f       r8.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r8.0<0;1,0>:f                   
(W)     mov (1|M0)               r6.6<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r6.5<1>:f     r3.2<0;1,0>:f     r6.4<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r6.1<0;1,0>:d     -r2.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:d     -r6.6<0;1,0>:d    128:w               {I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r7.0<1>:ud    r6.5<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r9.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r9.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.0<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r9.1<0;0>:f       r7.1<0;0>:f       -r9.0<0>:f      
(W)     add (1|M0)               r10.0<1>:f    r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r11.0<1>:f    r6.4<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r12.0<1>:ud   r11.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r13.0<1>:d    r12.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r13.0<0;1,0>:d    r6.2<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r14.0<1>:d    r13.0<0;1,0>:d    r6.1<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r14.1<1>:d    -r14.0<0;1,0>:d   128:w               {Compacted,I@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:ud    r14.1<0;1,0>:ud   r6.1<0;1,0>:ud   {I@1}
(W&~f1.0) sel (1|M0)             r16.0<1>:d    r6.1<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r99.2<1>:d    128:w                -r14.0<0;0>:d     -r16.0<0>:d      {I@1}
L2872:
        join (8|M0)                          L2888                                
L2888:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r99.1<0;1,0>:ud   r120.0<1;1,0>:ud
(f1.0)  goto (8|M0)                          L2944                  L2944                
L2920:
        mov (8|M0)               r111.0<1>:f   -inf:f                               {Compacted}
        goto (8|M0)                          L2944                  L7200                
L2944:
        join (8|M0)                          L7200                                
L2960:
(W)     mov (1|M0)               r2.0<1>:f     0x10002020:f                              {A@1}
(W)     mov (1|M0)               r3.0<1>:f     0x10002040:f                              
(W)     mov (1|M0)               r7.0<1>:f     2.526849e-29:f                               {$6.src}
(W)     mov (1|M0)               r8.0<1>:f     0x10002080:f                               {$8.src}
(W)     mov (1|M0)               r9.0<1>:f     0x100020A0:f                              
(W)     mov (1|M0)               r10.0<1>:f    2.526878e-29:f                              
(W)     mov (1|M0)               r11.0<1>:f    0x100020E0:f                              
(W)     mov (1|M0)               r12.0<1>:f    2.526897e-29:f                              
(W)     mov (1|M0)               r13.0<1>:f    0x10002120:f                              
(W)     mov (1|M0)               r14.0<1>:f    0x10002140:f                               {I@6}
(W)     mov (1|M0)               r15.0<1>:f    2.526926e-29:f                              
(W)     mov (1|M0)               r16.0<1>:f    0x10002180:f                              
(W)     mov (1|M0)               r17.0<1>:f    0x100021A0:f                              
(W)     mov (1|M0)               r18.0<1>:f    2.526955e-29:f                              
(W)     mov (1|M0)               r19.0<1>:f    0x100021E0:f                              
(W)     mov (1|M0)               r20.0<1>:f    0x10002200:f                              
(W)     send.slm (1|M0)          r127     r2      null:0  0x0            0x0210C500           {$11} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r110     r3    null:0  0x0            0x0210C500           {$12} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r125     r7      null:0  0x0            0x0210C500           {$13} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r116     r8      null:0  0x0            0x0210C500           {$14} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r126     r9      null:0  0x0            0x0210C500           {$15} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r109     r10     null:0  0x0            0x0210C500           {A@7,$0} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r118     r11     null:0  0x0            0x0210C500           {A@7,$1} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r124     r12     null:0  0x0            0x0210C500           {A@7,$2} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r123     r13     null:0  0x0            0x0210C500           {A@7,$3} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r106     r14     null:0  0x0            0x0210C500           {A@7,$4} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r117     r15     null:0  0x0            0x0210C500           {A@6,$5} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r108     r16     null:0  0x0            0x0210C500           {A@5,$7} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r105     r17     null:0  0x0            0x0210C500           {A@4,$9} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r104     r18     null:0  0x0            0x0210C500           {A@3,$10} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r103     r19     null:0  0x0            0x0210C500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r122     r20     null:0  0x0            0x0210C500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r6.3<1>:d     r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r6.2<1>:d     r4.3<0;1,0>:d                   
(W)     mov (1|M0)               r6.0<1>:d     r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r4.1<1>:d     r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r4.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r114.0<1>:f   r120.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r111.0<1>:f   -inf:f                               {Compacted}
L3560:
// A context key (f0.0) is at ring row r121 from the ring's base, a block key at j - context from the block's: the same
// address arithmetic on either, so the index and the base are picked, not jumped to.
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r114.0<1;1,0>:ud  r5.4<0;1,0>:ud   {A@1}
        add (8|M0)               r32.0<1>:d    r114.0<1;1,0>:d   -r5.4<0;1,0>:d   {Compacted,$11.src}
(f0.0)  sel (8|M0)               r32.0<1>:ud   r121.0<1;1,0>:ud  r32.0<1;1,0>:ud   {I@1}
(f0.0)  sel (8|M0)               r33.0<1>:ud   r6.0<0;1,0>:ud    r6.3<0;1,0>:ud
(f0.0)  sel (8|M0)               r34.0<1>:ud   r4.1<0;1,0>:ud    r6.2<0;1,0>:ud
        mul (8|M0)               acc0.0<1>:ud  r32.0<1;1,0>:ud   r99.0<0;1,0>:uw  {I@3}
        mach (8|M0)              r8.0<1>:ud    r32.0<1;1,0>:ud   r99.0<0;1,0>:ud  {AccWrEn,Compacted,$14.src}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        sync.nop                             null                             {Compacted,$12.src}
        addc (8|M0)              r3.0<1>:ud    r7.0<1;1,0>:ud    r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r8.0<1;1,0>:ud   {$15.src}
        sync.nop                             null                             {Compacted,$0.src}
        shl (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@3}
        addc (8|M0)              r113.0<1>:ud  r10.0<1;1,0>:ud   r33.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r9.0<1>:d     r9.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r112.0<1>:ud  acc0.0<1;0>:ud    r9.0<1;0>:ud      r34.0<1>:ud      {I@1}
L3920:
        addc (8|M0)              r2.0<1>:ud    r113.0<1;1,0>:ud  0x10:ud              {AccWrEn,Compacted,$11.src}
        mov (8|M0)               r34.0<2>:d    r113.0<1;1,0>:d                 
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        addc (8|M0)              r7.0<1>:ud    r113.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted,$13.src}
        mov (8|M0)               r34.1<2>:d    r112.0<1;1,0>:d                  {I@5}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$14.src}
        addc (8|M0)              r9.0<1>:ud    r113.0<1;1,0>:ud  0x30:ud              {AccWrEn,Compacted,$15.src}
        send.ugm (8|M0)          r38      r34     null:0  0x0            0x04483580           {A@3,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$0.src}
        addc (8|M0)              r11.0<1>:ud   r113.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted,$1.src}
        add (8|M0)               r46.1<2>:ud   r8.0<1;1,0>:ud    r112.0<1;1,0>:ud {Compacted,I@4}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$2.src}
        addc (8|M0)              r13.0<1>:ud   r113.0<1;1,0>:ud  0x50:ud              {AccWrEn,Compacted,$3.src}
        mov (8|M0)               r46.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        addc (8|M0)              r15.0<1>:ud   r113.0<1;1,0>:ud  0x60:ud              {AccWrEn,Compacted,$5.src}
        send.ugm (8|M0)          r50      r46     null:0  0x0            0x04483580           {A@3,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$7.src}
        addc (8|M0)              r17.0<1>:ud   r113.0<1;1,0>:ud  0x70:ud              {AccWrEn,Compacted,$9.src}
        add (8|M0)               r36.1<2>:ud   r3.0<1;1,0>:ud    r112.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$10.src}
        addc (8|M0)              r19.0<1>:ud   r113.0<1;1,0>:ud  0x80:ud              {AccWrEn,Compacted,$6.src}
        add (8|M0)               r58.1<2>:ud   r12.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M0)              r21.0<1>:ud   r113.0<1;1,0>:ud  0x90:ud              {AccWrEn,Compacted}
        mov (8|M0)               r36.0<2>:d    r2.0<1;1,0>:d                   
        mov (8|M0)               r58.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r23.0<1>:ud   r113.0<1;1,0>:ud  0xA0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r42      r36     null:0  0x0            0x04483580           {A@4,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r62      r58     null:0  0x0            0x04483580           {A@3,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r48.1<2>:ud   r10.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        add (8|M0)               r2.1<2>:ud    r7.0<1;1,0>:ud    r112.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r48.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               r2.0<2>:d     r15.0<1;1,0>:d                  
        addc (8|M0)              r25.0<1>:ud   r113.0<1;1,0>:ud  0xB0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r54      r48     null:0  0x0            0x04483580           {A@3,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r70      r2      null:0  0x0            0x04483580           {A@2,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r60.1<2>:ud   r14.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        add (8|M0)               r8.1<2>:ud    r20.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r60.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r8.0<2>:d     r19.0<1;1,0>:d                  
        addc (8|M0)              r27.0<1>:ud   r113.0<1;1,0>:ud  0xC0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r66      r60     null:0  0x0            0x04483580           {A@3,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r46      r8      null:0  0x0            0x04483580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r34.1<2>:ud   r18.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted,$11.src}
        add (8|M0)               r12.1<2>:ud   r24.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r34.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r12.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (8|M0)          r74      r34     null:0  0x0            0x04483580           {A@2,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r58      r12     null:0  0x0            0x04483580           {A@1,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r10.1<2>:ud   r22.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        addc (8|M0)              r29.0<1>:ud   r113.0<1;1,0>:ud  0xD0:ud              {AccWrEn,Compacted}
        add (8|M0)               r2.1<2>:ud    r28.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted,$0.src}
        mov (8|M0)               r10.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r2.0<2>:d     r27.0<1;1,0>:d                  
        send.ugm (8|M0)          r78      r10     null:0  0x0            0x04483580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r18      r2      null:0  0x0            0x04483580           {A@1,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r26.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r25.0<1;1,0>:d                  
        addc (8|M0)              r31.0<1>:ud   r113.0<1;1,0>:ud  0xE0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r82      r14     null:0  0x0            0x04483580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r16.1<2>:ud   r30.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r16.0<2>:d    r29.0<1;1,0>:d                  
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r34      r16     null:0  0x0            0x04483580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$2.src}
        add (8|M0)               r8.1<2>:ud    r32.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted,I@1}
        mov (8|M0)               r8.0<2>:d     r31.0<1;1,0>:d                  
        mad (8|M0)               acc0.0<1>:f   r4.0<0;0>:f       r38.0<1;0>:f      r127.0<0>:f      {Compacted,$11.dst}
        send.ugm (8|M0)          r86      r8      null:0  0x0            0x04483580           {A@1,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mad (8|M0)               acc1.0<1>:f   r4.0<0;0>:f       r39.0<1;0>:f      r127.1<0>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r110.0<0>:f      {Compacted,$12.dst}
        mad (8|M0)               acc2.0<1>:f   r4.0<0;0>:f       r41.0<1;0>:f      r127.3<0>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r51.0<1;0>:f      r110.1<0>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r4.0<0;0>:f       r40.0<1;0>:f      r127.2<0>:f      {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        mad (8|M0)               r7.0<1>:f     r4.0<0;0>:f       r42.0<1;0>:f      r127.4<0>:f      {Compacted,$13.dst}
        mad (8|M0)               r13.0<1>:f    r4.0<0;0>:f       r43.0<1;0>:f      r127.5<0>:f      {Compacted}
        sync.nop                             null                             {Compacted,$14.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r125.0<0>:f      {Compacted,$13.dst}
        mad (8|M0)               r22.0<1>:f    acc2.0<1;0>:f     r53.0<1;0>:f      r110.3<0>:f      {Compacted,$9.src}
        mad (8|M0)               acc2.0<1>:f   r4.0<0;0>:f       r44.0<1;0>:f      r127.6<0>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r63.0<1;0>:f      r125.1<0>:f      {Compacted}
        mad (8|M0)               r3.0<1>:f     r4.0<0;0>:f       r45.0<1;0>:f      r127.7<0>:f      {Compacted,$7.src}
        mad (8|M0)               r11.0<1>:f    acc3.0<1;0>:f     r52.0<1;0>:f      r110.2<0>:f      {Compacted,$5.src}
        sync.nop                             null                             {Compacted,$15.dst}
        mad (8|M0)               r26.0<1>:f    r7.0<1;0>:f       r54.0<1;0>:f      r110.4<0>:f      {Compacted,F@7}
        sync.nop                             null                             {Compacted,$10.src}
        mad (8|M0)               r16.0<1>:f    r13.0<1;0>:f      r55.0<1;0>:f      r110.5<0>:f      {Compacted,F@7}
        mad (8|M0)               r27.0<1>:f    acc0.0<1;0>:f     r70.0<1;0>:f      r116.0<0>:f      {Compacted,$0.dst}
        mad (8|M0)               r14.0<1>:f    acc2.0<1;0>:f     r56.0<1;0>:f      r110.6<0>:f      {Compacted}
        mad (8|M0)               r25.0<1>:f    acc1.0<1;0>:f     r71.0<1;0>:f      r116.1<0>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r22.0<1;0>:f      r65.0<1;0>:f      r125.3<0>:f      {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r3.0<1;0>:f       r57.0<1;0>:f      r110.7<0>:f      {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r11.0<1;0>:f      r64.0<1;0>:f      r125.2<0>:f      {Compacted,F@7}
        sync.nop                             null                             {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   r26.0<1;0>:f      r66.0<1;0>:f      r125.4<0>:f      {Compacted,F@7}
        mad (8|M0)               r29.0<1>:f    r16.0<1;0>:f      r67.0<1;0>:f      r125.5<0>:f      {Compacted,F@7}
        sync.nop                             null                             {Compacted,$2.dst}
        mad (8|M0)               r23.0<1>:f    r27.0<1;0>:f      r46.0<1;0>:f      r126.0<0>:f      {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r73.0<1;0>:f      r116.3<0>:f      {Compacted}
        mad (8|M0)               r30.0<1>:f    r25.0<1;0>:f      r47.0<1;0>:f      r126.1<0>:f      {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r69.0<1;0>:f      r125.7<0>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r116.2<0>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.0<1;0>:f      r116.4<0>:f      {Compacted,$3.dst}
        mad (8|M0)               r40.0<1>:f    r29.0<1;0>:f      r75.0<1;0>:f      r116.5<0>:f      {Compacted,F@7}
        sync.allwr                           ($0,$4)                
        sync.nop                             null                             {Compacted,$6.src}
        mad (8|M0)               r25.0<1>:f    r23.0<1;0>:f      r58.0<1;0>:f      r109.0<0>:f      {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r49.0<1;0>:f      r126.3<0>:f      {Compacted}
        mad (8|M0)               r9.0<1>:f     r30.0<1;0>:f      r59.0<1;0>:f      r109.1<0>:f      {Compacted,F@7}
        mad (8|M0)               r3.0<1>:f     acc3.0<1;0>:f     r77.0<1;0>:f      r116.7<0>:f      {Compacted}
        mad (8|M0)               r11.0<1>:f    acc0.0<1;0>:f     r48.0<1;0>:f      r126.2<0>:f      {Compacted}
        mad (8|M0)               r28.0<1>:f    acc1.0<1;0>:f     r78.0<1;0>:f      r126.4<0>:f      {Compacted,$5.dst}
        mad (8|M0)               acc3.0<1>:f   r40.0<1;0>:f      r79.0<1;0>:f      r126.5<0>:f      {Compacted,F@7}
        sync.nop                             null                             {Compacted,$7.dst}
        mad (8|M0)               r31.0<1>:f    r25.0<1;0>:f      r18.0<1;0>:f      r118.0<0>:f      {Compacted,F@7}
        addc (8|M0)              r8.0<1>:ud    r113.0<1;1,0>:ud  0xF0:ud              {AccWrEn,Compacted,A@1}
        mad (8|M0)               r7.0<1>:f     acc2.0<1;0>:f     r61.0<1;0>:f      r109.3<0>:f      {Compacted}
        mad (8|M0)               r25.0<1>:f    r9.0<1;0>:f       r19.0<1;0>:f      r118.1<0>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r28.0<1;0>:f      r82.0<1;0>:f      r109.4<0>:f      {Compacted,$9.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r83.0<1;0>:f      r109.5<0>:f      {Compacted}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@3}
        addc (8|M0)              r15.0<1>:ud   r113.0<1;1,0>:ud  0x100:ud              {AccWrEn,Compacted}
        mad (8|M0)               r22.0<1>:f    r3.0<1;0>:f       r81.0<1;0>:f      r126.7<0>:f      {Compacted}
        mad (8|M0)               r33.0<1>:f    r11.0<1;0>:f      r60.0<1;0>:f      r109.2<0>:f      {Compacted}
        mad (8|M0)               r1.0<1>:f     acc2.0<1;0>:f     r34.0<1;0>:f      r118.4<0>:f      {Compacted,$10.dst}
        mad (8|M0)               r32.0<1>:f    acc3.0<1;0>:f     r35.0<1;0>:f      r118.5<0>:f      {Compacted}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r113.0<1;1,0>:ud  0x110:ud            {AccWrEn,Compacted}
        mad (8|M0)               acc3.0<1>:f   r14.0<1;0>:f      r68.0<1;0>:f      r125.6<0>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r22.0<1;0>:f      r85.0<1;0>:f      r109.7<0>:f      {Compacted,F@5}
        mad (8|M0)               r27.0<1>:f    r33.0<1;0>:f      r20.0<1;0>:f      r118.2<0>:f      {Compacted,F@5}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@2}
        addc (8|M0)              r23.0<1>:ud   r113.0<1;1,0>:ud  0x120:ud              {AccWrEn,Compacted,F@1}
        mad (8|M0)               r2.0<1>:f     r7.0<1;0>:f       r21.0<1;0>:f      r118.3<0>:f      {Compacted}
        mad (8|M0)               r12.0<1>:f    r31.0<1;0>:f      r86.0<1;0>:f      r124.0<0>:f      {Compacted,$6.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r76.0<1;0>:f      r116.6<0>:f      {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@2}
        addc (8|M0)              r7.0<1>:ud    r113.0<1;1,0>:ud  0x130:ud              {AccWrEn,Compacted}
        mad (8|M0)               r3.0<1>:f     acc2.0<1;0>:f     r37.0<1;0>:f      r118.7<0>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r80.0<1;0>:f      r126.6<0>:f      {Compacted}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r113.0<1;1,0>:ud  0x140:ud              {AccWrEn,Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r84.0<1;0>:f      r109.6<0>:f      {Compacted}
        mad (8|M0)               r14.0<1>:f    r2.0<1;0>:f       r89.0<1;0>:f      r124.3<0>:f      {Compacted}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M0)              r19.0<1>:ud   r113.0<1;1,0>:ud  0x150:ud              {AccWrEn,Compacted}
        mad (8|M0)               r0.0<1>:f     r25.0<1;0>:f      r87.0<1;0>:f      r124.1<0>:f      {Compacted}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r21.0<1>:ud   r113.0<1;1,0>:ud  0x160:ud              {AccWrEn,Compacted}
        add (8|M0)               r34.1<2>:ud   r9.0<1;1,0>:ud    r112.0<1;1,0>:ud {Compacted}
        mad (8|M0)               r119.0<1>:f   acc3.0<1;0>:f     r36.0<1;0>:f      r118.6<0>:f      {Compacted}
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@2}
        mov (8|M0)               r34.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r36.1<2>:ud   r26.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted,F@1}
        addc (8|M0)              r26.0<1>:ud   r113.0<1;1,0>:ud  0x170:ud              {AccWrEn,Compacted}
        mov (8|M0)               r36.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r42      r34     null:0  0x0            0x04483580           {A@4,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r54      r36     null:0  0x0            0x04483580           {A@1,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mad (8|M0)               r11.0<1>:f    r27.0<1;0>:f      r88.0<1;0>:f      r124.2<0>:f      {Compacted}
        add (8|M0)               r38.1<2>:ud   r22.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        add (8|M0)               r50.1<2>:ud   r24.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        mov (8|M0)               r38.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r50.0<2>:d    r23.0<1;1,0>:d                  
        addc (8|M0)              r28.0<1>:ud   r113.0<1;1,0>:ud  0x180:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r46      r38     null:0  0x0            0x04483580           {A@3,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r58      r50     null:0  0x0            0x04483580           {A@2,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r52.1<2>:ud   r2.0<1;1,0>:ud    r112.0<1;1,0>:ud {Compacted}
        add (8|M0)               r8.1<2>:ud    r10.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r52.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M0)               r8.0<2>:d     r7.0<1;1,0>:d                   
        addc (8|M0)              r33.0<1>:ud   r113.0<1;1,0>:ud  0x190:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r70      r52     null:0  0x0            0x04483580           {A@3,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r62      r8      null:0  0x0            0x04483580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r66.1<2>:ud   r20.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        add (8|M0)               r22.1<2>:ud   r25.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r66.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r22.0<2>:d    r21.0<1;1,0>:d                  
        addc (8|M0)              r41.0<1>:ud   r113.0<1;1,0>:ud  0x1A0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r74      r66     null:0  0x0            0x04483580           {A@3,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r78      r22     null:0  0x0            0x04483580           {A@2,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r36.1<2>:ud   r27.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted,$11.src}
        add (8|M0)               r8.1<2>:ud    r31.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted,$15.src}
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        mov (8|M0)               r36.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M0)               r8.0<2>:d     r28.0<1;1,0>:d                  
        addc (8|M0)              r16.0<1>:ud   r113.0<1;1,0>:ud  0x1B0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r82      r36     null:0  0x0            0x04483580           {A@3,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r50      r8      null:0  0x0            0x04483580           {A@2,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r18.1<2>:ud   r40.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        add (8|M0)               r20.1<2>:ud   r34.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r33.0<1;1,0>:d                  
        mov (8|M0)               r20.0<2>:d    r41.0<1;1,0>:d                  
        send.ugm (8|M0)          r66      r18     null:0  0x0            0x04483580           {A@2,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r86      r20     null:0  0x0            0x04483580           {A@1,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        addc (8|M0)              r17.0<1>:ud   r113.0<1;1,0>:ud  0x1C0:ud              {AccWrEn,Compacted}
        add (8|M0)               r24.1<2>:ud   r15.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        mov (8|M0)               r24.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r90      r24     null:0  0x0            0x04483580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$1.src}
        add (8|M0)               r22.1<2>:ud   r7.0<1;1,0>:ud    r112.0<1;1,0>:ud {Compacted,I@1}
        mov (8|M0)               r22.0<2>:d    r17.0<1;1,0>:d                  
        addc (8|M0)              r2.0<1>:ud    r113.0<1;1,0>:ud  0x1D0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r94      r22     null:0  0x0            0x04483580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mad (8|M0)               acc2.0<1>:f   r1.0<1;0>:f       r42.0<1;0>:f      r124.4<0>:f      {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$11.dst}
        mad (8|M0)               acc3.0<1>:f   r12.0<1;0>:f      r54.0<1;0>:f      r123.0<0>:f      {Compacted,$3.dst}
        mad (8|M0)               r8.0<1>:f     r32.0<1;0>:f      r43.0<1;0>:f      r124.5<0>:f      {Compacted,$3.src}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               r12.0<1>:f    r3.0<1;0>:f       r45.0<1;0>:f      r124.7<0>:f      {Compacted,$4.src}
        mad (8|M0)               r33.0<1>:f    r0.0<1;0>:f       r55.0<1;0>:f      r123.1<0>:f      {Compacted}
        add (8|M0)               r26.1<2>:ud   r10.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted,I@1}
        mov (8|M0)               r26.0<2>:d    r2.0<1;1,0>:d                   
        mad (8|M0)               r7.0<1>:f     acc2.0<1;0>:f     r46.0<1;0>:f      r123.4<0>:f      {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$13.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r58.0<1;0>:f      r106.0<0>:f      {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$5.src}
        mad (8|M0)               r20.0<1>:f    r8.0<1;0>:f       r47.0<1;0>:f      r123.5<0>:f      {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   r14.0<1;0>:f      r57.0<1;0>:f      r123.3<0>:f      {Compacted}
        mad (8|M0)               r18.0<1>:f    r119.0<1;0>:f     r44.0<1;0>:f      r124.6<0>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   r11.0<1;0>:f      r56.0<1;0>:f      r123.2<0>:f      {Compacted}
        mad (8|M0)               r29.0<1>:f    r12.0<1;0>:f      r49.0<1;0>:f      r123.7<0>:f      {Compacted,A@2}
        mad (8|M0)               acc2.0<1>:f   r33.0<1;0>:f      r59.0<1;0>:f      r106.1<0>:f      {Compacted,F@7}
        sync.nop                             null                             {Compacted,$14.dst}
        mad (8|M0)               r9.0<1>:f     acc3.0<1;0>:f     r70.0<1;0>:f      r117.0<0>:f      {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$15.dst}
        mad (8|M0)               acc3.0<1>:f   r7.0<1;0>:f       r62.0<1;0>:f      r106.4<0>:f      {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r61.0<1;0>:f      r106.3<0>:f      {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        mad (8|M0)               r14.0<1>:f    r20.0<1;0>:f      r63.0<1;0>:f      r106.5<0>:f      {Compacted,F@7}
        mad (8|M0)               r15.0<1>:f    r18.0<1;0>:f      r48.0<1;0>:f      r123.6<0>:f      {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r106.2<0>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r71.0<1;0>:f      r117.1<0>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r73.0<1;0>:f      r117.3<0>:f      {Compacted}
        mad (8|M0)               r31.0<1>:f    acc3.0<1;0>:f     r74.0<1;0>:f      r117.4<0>:f      {Compacted,$0.dst}
        sync.allwr                           ($1,$7)                
        mad (8|M0)               r20.0<1>:f    r9.0<1;0>:f       r78.0<1;0>:f      r108.0<0>:f      {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r29.0<1;0>:f      r65.0<1;0>:f      r106.7<0>:f      {Compacted}
        mad (8|M0)               r3.0<1>:f     acc0.0<1;0>:f     r72.0<1;0>:f      r117.2<0>:f      {Compacted}
        mad (8|M0)               r21.0<1>:f    r14.0<1;0>:f      r75.0<1;0>:f      r117.5<0>:f      {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r79.0<1;0>:f      r108.1<0>:f      {Compacted}
        mad (8|M0)               r2.0<1>:f     acc1.0<1;0>:f     r81.0<1;0>:f      r108.3<0>:f      {Compacted,I@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r77.0<1;0>:f      r117.7<0>:f      {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   r31.0<1;0>:f      r82.0<1;0>:f      r108.4<0>:f      {Compacted,F@7}
        sync.allwr                           ($3,$9)                
        mad (8|M0)               acc0.0<1>:f   r20.0<1;0>:f      r50.0<1;0>:f      r105.0<0>:f      {Compacted,F@7}
        mad (8|M0)               r23.0<1>:f    r15.0<1;0>:f      r64.0<1;0>:f      r106.6<0>:f      {Compacted}
        mad (8|M0)               r14.0<1>:f    r3.0<1;0>:f       r80.0<1;0>:f      r108.2<0>:f      {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r21.0<1;0>:f      r83.0<1;0>:f      r108.5<0>:f      {Compacted,F@7}
        mad (8|M0)               r24.0<1>:f    acc2.0<1;0>:f     r51.0<1;0>:f      r105.1<0>:f      {Compacted}
        mad (8|M0)               r10.0<1>:f    acc3.0<1;0>:f     r85.0<1;0>:f      r108.7<0>:f      {Compacted}
        mad (8|M0)               r21.0<1>:f    acc1.0<1;0>:f     r66.0<1;0>:f      r105.4<0>:f      {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$5.dst}
        mad (8|M0)               r8.0<1>:f     acc0.0<1;0>:f     r86.0<1;0>:f      r104.0<0>:f      {Compacted,$10.dst}
        addc (8|M0)              r17.0<1>:ud   r113.0<1;1,0>:ud  0x1E0:ud              {AccWrEn,Compacted,A@1}
        mad (8|M0)               r3.0<1>:f     r2.0<1;0>:f       r53.0<1;0>:f      r105.3<0>:f      {Compacted}
        mad (8|M0)               r15.0<1>:f    r23.0<1;0>:f      r76.0<1;0>:f      r117.6<0>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r14.0<1;0>:f      r52.0<1;0>:f      r105.2<0>:f      {Compacted}
        mad (8|M0)               r12.0<1>:f    r21.0<1;0>:f      r90.0<1;0>:f      r104.4<0>:f      {Compacted}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M0)              r2.0<1>:ud    r113.0<1;1,0>:ud  0x1F0:ud              {AccWrEn,Compacted}
        mad (8|M0)               acc2.0<1>:f   r16.0<1;0>:f      r67.0<1;0>:f      r105.5<0>:f      {Compacted}
        mad (8|M0)               r14.0<1>:f    r24.0<1;0>:f      r87.0<1;0>:f      r104.1<0>:f      {Compacted}
        mad (8|M0)               r11.0<1>:f    r10.0<1;0>:f      r69.0<1;0>:f      r105.7<0>:f      {Compacted}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   r15.0<1;0>:f      r84.0<1;0>:f      r108.6<0>:f      {Compacted,A@1}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r88.0<1;0>:f      r104.2<0>:f      {Compacted}
        mad (8|M0)               r23.0<1>:f    r8.0<1;0>:f       r94.0<1;0>:f      r103.0<0>:f      {Compacted,$6.dst}
        mad (8|M0)               r18.0<1>:f    acc2.0<1;0>:f     r91.0<1;0>:f      r104.5<0>:f      {Compacted}
        send.ugm (8|M0)          r30      r26     null:0  0x0            0x04483580           {A@4,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r24.1<2>:ud   r21.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted}
        mad (8|M0)               r20.0<1>:f    r14.0<1;0>:f      r95.0<1;0>:f      r103.1<0>:f      {Compacted}
        mov (8|M0)               r24.0<2>:d    r17.0<1;1,0>:d                  
        add (8|M0)               r8.1<2>:ud    r10.0<1;1,0>:ud   r112.0<1;1,0>:ud {Compacted,A@1}
        mov (8|M0)               r8.0<2>:d     r2.0<1;1,0>:d                   
        send.ugm (8|M0)          r34      r24     null:0  0x0            0x04483580           {A@3,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r38      r8      null:0  0x0            0x04483580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r105.6<0>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r3.0<1;0>:f       r89.0<1;0>:f      r104.3<0>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r104.6<0>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r11.0<1;0>:f      r93.0<1;0>:f      r104.7<0>:f      {Compacted}
        mad (8|M0)               r15.0<1>:f    acc1.0<1;0>:f     r96.0<1;0>:f      r103.2<0>:f      {Compacted}
        mad (8|M0)               r19.0<1>:f    acc3.0<1;0>:f     r97.0<1;0>:f      r103.3<0>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r12.0<1;0>:f      r30.0<1;0>:f      r103.4<0>:f      {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   r18.0<1;0>:f      r31.0<1;0>:f      r103.5<0>:f      {Compacted}
        mad (8|M0)               r11.0<1>:f    acc0.0<1;0>:f     r32.0<1;0>:f      r103.6<0>:f      {Compacted}
        mad (8|M0)               r29.0<1>:f    acc2.0<1;0>:f     r33.0<1;0>:f      r103.7<0>:f      {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
        mad (8|M0)               acc2.0<1>:f   r23.0<1;0>:f      r34.0<1;0>:f      r122.0<0>:f      {Compacted,$8.dst}
        mad (8|M0)               acc0.0<1>:f   r20.0<1;0>:f      r35.0<1;0>:f      r122.1<0>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r38.0<1;0>:f      r122.4<0>:f      {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r122.5<0>:f      {Compacted}
        mad (8|M0)               r17.0<1>:f    r15.0<1;0>:f      r36.0<1;0>:f      r122.2<0>:f      {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r11.0<1;0>:f      r40.0<1;0>:f      r122.6<0>:f      {Compacted,F@7}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   r19.0<1;0>:f      r37.0<1;0>:f      r122.3<0>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r29.0<1;0>:f      r41.0<1;0>:f      r122.7<0>:f      {Compacted,F@7}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               r7.0<1>:d     r114.0<1;1,0>:d   128:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f 
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r7.0<1;1,0>:ud    r99.1<0;1,0>:ud  {I@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        shl (8|M0)               r3.0<1>:d     r114.0<1;1,0>:d   2:w               {Compacted}
        mul (8|M0)               r2.0<1>:f     acc0.0<1;1,0>:f   0x3DB504F3:f              
        send.slm (8|M0)          null     r3      r2:1    0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
        sel (8|M0)    (ge)f0.0   r111.0<1>:f   r111.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
(~f1.1) goto (8|M0)                          L7200                  L7200                
L7112:
        sync.nop                             null                             {Compacted,$11.src}
        add (8|M0)               r2.0<1>:d     r121.0<1;1,0>:d   r99.2<0;1,0>:d   {Compacted,F@1}
        mov (8|M0)               r114.0<1>:f   r7.0<1;1,0>:f                    {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r2.0<1;1,0>:ud    r6.1<0;1,0>:ud   {I@1}
(~f1.1) sel (8|M0)               r8.0<1>:d     r6.1<0;1,0>:d     0:w              
        add3 (8|M0)              r121.0<1>:d   r121.0<1;0>:d     r99.2<0;0>:d      -r8.0<1>:d       {I@1}
(W)     jmpi                                 L3560                                
L7200:
        join (8|M0)                          L7216                                
L7216:
(W)     mov (8|M0)               r32.0<1>:ud   0xFF800000:ud                              {$11.src}
        mov (8|M0)               r32.0<1>:f    r111.0<1;1,0>:f                  {Compacted,A@1}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (4|M0)               r3.0<1>:ud    r32.4<1;1,0>:ud                  {F@1}
        sync.allrd                           ($6,$13)
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r32.0<1;1,0>:f    r3.0<1;1,0>:f    {I@1}
        sync.allrd                           ($8,$14)                
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
        sync.nop                             null                             {Compacted,$15.src}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.0<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
// Every lane of a thread is on here and lane 0 is the sub-group's first: no jump on the lane number.
(W)     shl (1|M0)               r2.0<1>:d     r99.24<0;1,0>:ub  2:w
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     8736:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x02008504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32x1t.a32
        sync.allwr                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$14,$15)                
(W)     send.slm (1|M0)          r2       r98     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r98.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r7.0<1>:ud    0x2220:uw                             
(W)     mov (1|M0)               r8.0<1>:ud    0x2240:uw                             
(W)     send.slm (1|M0)          r25      r7      null:0  0x0            0x0210C500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r24      r8      null:0  0x0            0x0210C500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x8t.a32
        sync.nop                             null                             {Compacted,$0.dst}
(W)     send.slm (1|M0)          r9       r98     null:0  0x0            0x0210001F           {$15} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r10.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r10.10<1>:ub  r98.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r9.0<1;1,0>:ud                   {$15.dst}
(W)     send.gtwy (1|M0)         null     r10     null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
L7784:
(W)     sel (1|M0)    (ge)f0.0   r2.0<1>:f     r25.0<0;1,0>:f    r25.1<0;1,0>:f  
(W)     mov (1|M0)               r4.1<1>:ud    0xB5BFBE8E:ud                             
        sync.nop                             null                             {Compacted,$14.src}
(W)     sel (1|M0)    (ge)f0.0   r3.0<1>:f     r2.0<0;1,0>:f     r25.2<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r4.0<1>:ud    0xBF317200:ud                             
(W)     sel (1|M0)    (ge)f0.0   r6.4<1>:f     r3.0<0;1,0>:f     r25.3<0;1,0>:f   {F@1}
        mov (8|M0)               r17.0<1>:ud   0x0:ud                              {$9.src}
(W)     sel (1|M0)    (ge)f0.0   r7.0<1>:f     r6.4<0;1,0>:f     r25.4<0;1,0>:f   {F@1}
(W)     sel (1|M0)    (ge)f0.0   r8.0<1>:f     r7.0<0;1,0>:f     r25.5<0;1,0>:f   {F@1}
(W)     sel (1|M0)    (ge)f0.0   r9.0<1>:f     r8.0<0;1,0>:f     r25.6<0;1,0>:f   {A@1}
        sync.nop                             null                             {Compacted,$1.src}
(W)     sel (1|M0)    (ge)f0.0   r10.0<1>:f    r9.0<0;1,0>:f     r25.7<0;1,0>:f   {F@1}
(W)     sel (1|M0)    (ge)f0.0   r11.0<1>:f    r10.0<0;1,0>:f    r24.0<0;1,0>:f   {F@1}
        sync.nop                             null                             {Compacted,$2.src}
(W)     sel (1|M0)    (ge)f0.0   r12.0<1>:f    r11.0<0;1,0>:f    r24.1<0;1,0>:f   {F@1}
        sync.nop                             null                             {Compacted,$3.src}
(W)     sel (1|M0)    (ge)f0.0   r13.0<1>:f    r12.0<0;1,0>:f    r24.2<0;1,0>:f   {F@1}
        sync.nop                             null                             {Compacted,$4.src}
(W)     sel (1|M0)    (ge)f0.0   r14.0<1>:f    r13.0<0;1,0>:f    r24.3<0;1,0>:f   {F@1}
        sync.nop                             null                             {Compacted,$5.src}
(W)     sel (1|M0)    (ge)f0.0   r15.0<1>:f    r14.0<0;1,0>:f    r24.4<0;1,0>:f   {F@1}
        sync.nop                             null                             {Compacted,$7.src}
(W)     sel (1|M0)    (ge)f0.0   r16.0<1>:f    r15.0<0;1,0>:f    r24.5<0;1,0>:f   {F@1}
(W)     sel (1|M0)    (ge)f0.0   r2.0<1>:f     r16.0<0;1,0>:f    r24.6<0;1,0>:f   {F@1}
(W)     sel (1|M0)    (ge)f0.0   r4.2<1>:f     r2.0<0;1,0>:f     r24.7<0;1,0>:f   {F@1}
// The turns are those of a pair of threads together (r99.7: the pair's first lane, then 128 on a turn), so no lane
// jumps: one past the last key (f0.0 off) stores into the spare dword at byte 8800 and adds nothing, and the slot it
// reads is inside local memory. A pair with no key takes no turn. (f0.1 still holds the ring's size test.)
(W)     and (1|M0)               r99.7<1>:ud   r120.0<0;1,0>:ud  0xFFF0:uw          {A@1}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r99.7<0;1,0>:ud   r99.1<0;1,0>:ud    {I@1}
(W&f1.0) jmpi                                LExpDone
// A turn's slots are loaded in the turn before (r8 their address), as soon as r44 has been read: no lane reads a slot
// that another turn writes. The last turn's load is of slots past the keys, still inside local memory, and unused;
// nothing touches r44 before the sync.allwr below.
        shl (8|M0)               r8.0<1>:d     r120.0<1;1,0>:d   2:w               {A@1}
        send.slm (8|M0)          r44      r8      null:0  0x0            0x02100500           {A@1,$3} // load.slm.d32.a32
L8128:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r120.0<1;1,0>:ud  r99.1<0;1,0>:ud   {A@1}
        sync.nop                             null                             {Compacted,$2.src}
        shl (8|M0)               r2.0<1>:d     r120.0<1;1,0>:d   2:w               {Compacted,F@1}
        add (8|M0)               r120.0<1>:d   r120.0<1;1,0>:d   128:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   r44.0<1;1,0>:f    -r4.2<0;1,0>:f   {Compacted,$3.dst}
        shl (8|M0)               r8.0<1>:d     r120.0<1;1,0>:d   2:w               {I@1}
        send.slm (8|M0)          r44      r8      null:0  0x0            0x02100500           {A@1,$3} // load.slm.d32.a32
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   1.442695e+00:f
        cmp (8|M0)    (lt)f1.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndz (8|M0)              r12.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r4.0<0>:f        {Compacted,F@2}
        math.exp (8|M0)          r11.0<1>:f    r12.0<1;1,0>:f                   {$4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r4.1<0>:f        {Compacted}
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@1,$5}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$4.dst}
(f1.0)  mov (8|M0)               r11.0<1>:f    0.0:f                              
(f1.1)  mov (8|M0)               r11.0<1>:f    inf:f
(~f0.0) mov (8|M0)               r2.0<1>:d     8800:w
        send.slm (8|M0)          null     r2      r11:1   0x0            0x02000504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32.a32
(f0.0)  add (8|M0)               r17.0<1>:f    r17.0<1;1,0>:f    r11.0<1;1,0>:f    {F@1}
(W)     add (1|M0)               r99.7<1>:ud   r99.7<0;1,0>:ud   128:uw
(W)     cmp (1|M0)    (lt)f1.0   null<1>:ud    r99.7<0;1,0>:ud   r99.1<0;1,0>:ud   {I@1}
(W&f1.0) jmpi                                L8128
LExpDone:
(W)     mov (8|M0)               r32.0<1>:ud   0x0:ud                              {$2.src}
        mov (8|M0)               r32.0<1>:ud   r17.0<1;1,0>:ud                  {F@1}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (4|M0)               r3.0<1>:ud    r32.4<1;1,0>:ud                  {I@1}
(W)     add (4|M0)               r7.0<1>:f     r32.0<1;1,0>:f    r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r4.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(W)     shl (1|M0)               r2.0<1>:d     r99.24<0;1,0>:ub  2:w
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     8736:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
        sync.allwr                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
(W)     send.slm (1|M0)          r2       r98     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                             
(W)     mov (2|M0)               r3.10<1>:ub   r98.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$9.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r7.0<1>:ud    0x2220:uw                             
(W)     mov (1|M0)               r2.0<1>:ud    0x2240:uw                             
(W)     send.slm (1|M0)          r8       r7      null:0  0x0            0x0210C500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r13      r2      null:0  0x0            0x0210C500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r6.4<1>:f     r8.0<0;1,0>:f     0.0:f               {Compacted,$13.dst}
(W)     add (1|M0)               r15.0<1>:f    r6.4<0;1,0>:f     r8.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r10.0<1>:f    r15.0<0;1,0>:f    r8.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f    r8.3<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r8.4<0;1,0>:f    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r2.1<1>:f     r12.0<0;1,0>:f    r8.5<0;1,0>:f    {F@1}
(W)     add (1|M0)               r14.0<1>:f    r2.1<0;1,0>:f     r8.6<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r3.0<1>:f     r14.0<0;1,0>:f    r8.7<0;1,0>:f    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     add (1|M0)               r15.0<1>:f    r3.0<0;1,0>:f     r13.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r16.0<1>:f    r15.0<0;1,0>:f    r13.1<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:f     r16.0<0;1,0>:f    r13.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r6.4<1>:f     r7.0<0;1,0>:f     r13.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r9.0<1>:f     r6.4<0;1,0>:f     r13.4<0;1,0>:f   {F@1}
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     r13.5<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f    r13.6<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r17.0<1>:f    r11.0<0;1,0>:f    r13.7<0;1,0>:f   {Compacted,F@1}
(W)     math.inv (1|M0)          r99.2<1>:f    r17.0<0;1,0>:f                   {@1,$15}
(~f0.1) goto (8|M0)                          L9048                  L9048                
L9016:
(W)     mov (1|M0)               r4.2<1>:d     -1:w                              
        goto (8|M0)                          L9048                  L9432                
L9048:
        join (8|M0)                          L9432                                
L9064:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.0<1>:f     r6.1<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.1<1>:f     r8.0<0;1,0>:f                    {@2,$0}
(W)     mov (1|M0)               r3.2<1>:f     r99.3<0;1,0>:ud                  {$15.dst}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mad (1|M0)               r6.4<1>:f     r8.1<0;0>:f       r3.3<0;0>:f       r8.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r8.0<0;1,0>:f                   
(W)     mov (1|M0)               r6.6<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r6.5<1>:f     r3.2<0;1,0>:f     r6.4<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r6.1<0;1,0>:d     -r2.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:d     r99.3<0;1,0>:d    -r6.6<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r6.5<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r9.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r9.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.0<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r9.1<0;0>:f       r7.1<0;0>:f       -r9.0<0>:f      
(W)     add (1|M0)               r10.0<1>:f    r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r11.0<1>:f    r6.4<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r12.0<1>:ud   r11.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r13.0<1>:d    r12.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r13.0<0;1,0>:d    r6.2<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r14.0<1>:d    r13.0<0;1,0>:d    r6.1<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r14.1<1>:d    r99.3<0;1,0>:d    -r14.0<0;1,0>:d  {I@1}
(W)     cmp (1|M0)    (lt)f1.1   null<1>:ud    r14.1<0;1,0>:ud   r6.1<0;1,0>:ud   {I@1}
(W&~f1.1) sel (1|M0)             r16.0<1>:d    r6.1<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r4.2<1>:d     r99.3<0;0>:d      -r14.0<0;0>:d     -r16.0<0>:d      {I@1}
L9432:
        join (8|M0)                          L9448                                
L9448:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.4<0;1,0>:ud    0x2:uw             
(~f1.0) goto (8|M0)                          L9528                  L9528                
L9480:
        mov (8|M0)               r120.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r123.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r4.1<1>:d     0:w                              
        goto (8|M0)                          L9528                  L10280                
L9528:
        join (8|M0)                          L10280                                
L9544:
        addc (8|M0)              r2.0<1>:ud    r5.7<0;1,0>:ud    r101.0<1;1,0>:ud {AccWrEn,Compacted}
(W)     mov (1|M0)               r4.3<1>:d     2:w                              
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        addc (8|M0)              r27.0<1>:ud   r3.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r4.7<1>:d     0:w
        mov (8|M0)               r123.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r120.0<1>:f   0.0:f                               {Compacted}
        add3 (8|M0)              r26.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r5.1<0>:ud       {I@2}
// Context values, 14 keys a turn: their loads and the 16 scores are all under way before the first mad. Taken while 14 keys
// remain (tested before the loop and at its end); else the tail behind it finishes. r26/r27 hold the address of ring
// row 0 here, per lane (lane d).
// In: r4.7 = keys done j (j+2 <= context), r4.2 = ring row of key j. Keys go to r120 and r123 in turns, in their order.
// r57.3 = a row's bytes (read as r57.6:uw).
(W)     shl (1|M0)               r57.3<1>:d    r99.0<0;1,0>:d    2:w               {A@1}
(W)     add (1|M0)               r59.0<1>:d    r4.7<0;1,0>:d     14:w              {A@1}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:ud    r59.0<0;1,0>:ud   r5.4<0;1,0>:ud   {I@1}
(W&f1.1) jmpi                                  L9672
LChunk:
        sync.nop                             null                             {$15.dst}
// The rows of keys j .. j+13 (r55 lane k for k < 8, r58 lane k-8), wrapped at the ring's end, then their bytes from row 0.
        add (8|M0)               r55.0<1>:d    r4.2<0;1,0>:d     r115.0<1;1,0>:w  {A@1}
        add (8|M0)               r58.0<1>:d    r55.0<1;1,0>:d    8:w               {I@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r55.0<1;1,0>:ud   r6.1<0;1,0>:ud   {I@2}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r58.0<1;1,0>:ud   r6.1<0;1,0>:ud   {I@2}
(f1.0)  add (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    -r6.1<0;1,0>:d   {I@3}
(f1.1)  add (8|M0)               r58.0<1>:d    r58.0<1;1,0>:d    -r6.1<0;1,0>:d   {I@3}
        mul (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    r57.6<0;1,0>:uw  {I@2}
        mul (8|M0)               r58.0<1>:d    r58.0<1;1,0>:d    r57.6<0;1,0>:uw  {I@2}
// Scores j .. j+15 in two registers (j+14 and j+15 are loaded but not used): the 16 are next to each other in SLM, so
// one block message from one address brings them.
(W)     shl (1|M0)               r50.0<1>:d    r4.7<0;1,0>:d     2:w               {A@1}
(W)     send.slm (1|M0)          r48      r50     null:0  0x0            0x0220D500           {A@1,$14} // load.slm.d32x16t.a32
// Key k's 8 values: address in r60+2k, values in r32+(k^1), so that a mad's sum and values differ in register parity.
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r55.0<0;1,0>:ud  {AccWrEn,A@1}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r60.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r60.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r33      r60     null:0  0x0            0x04180580           {A@1,$0} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r55.1<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r62.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r62.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r32      r62     null:0  0x0            0x04180580           {A@1,$1} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r55.2<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r64.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r64.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r35      r64     null:0  0x0            0x04180580           {A@1,$2} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r55.3<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r66.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r66.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r34      r66     null:0  0x0            0x04180580           {A@1,$3} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r55.4<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r68.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r68.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r37      r68     null:0  0x0            0x04180580           {A@1,$4} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r55.5<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r70.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r70.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r36      r70     null:0  0x0            0x04180580           {A@1,$5} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r55.6<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r72.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r72.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r39      r72     null:0  0x0            0x04180580           {A@1,$6} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r55.7<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r74.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r74.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r38      r74     null:0  0x0            0x04180580           {A@1,$7} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r58.0<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r76.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r76.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r41      r76     null:0  0x0            0x04180580           {A@1,$8} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r58.1<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r78.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r78.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r40      r78     null:0  0x0            0x04180580           {A@1,$9} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r58.2<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r80.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r80.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r43      r80     null:0  0x0            0x04180580           {A@1,$10} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r58.3<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r82.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r82.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r42      r82     null:0  0x0            0x04180580           {A@1,$11} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r58.4<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r84.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r84.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r45      r84     null:0  0x0            0x04180580           {A@1,$12} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r58.5<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r86.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r86.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r44      r86     null:0  0x0            0x04180580           {A@1,$13} // load.ugm.d32.a64
        sync.nop                             null                             {$14.dst}
        sync.nop                             null                             {$0.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r33.0<1;0>:f      r48.0<0>:f       {A@1}
        sync.nop                             null                             {$1.dst}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r32.0<1;0>:f      r48.1<0>:f       {A@1}
        sync.nop                             null                             {$2.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r35.0<1;0>:f      r48.2<0>:f       {F@2}
        sync.nop                             null                             {$3.dst}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r34.0<1;0>:f      r48.3<0>:f       {F@2}
        sync.nop                             null                             {$4.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r37.0<1;0>:f      r48.4<0>:f       {F@2}
// j and the row move on by 14, the row around the ring: scalar work, between the multiply-adds of which each waits for
// the one before it in its sum.
(W)     mov (1|M0)               r4.7<1>:d     r59.0<0;1,0>:d                     {A@1}
        sync.nop                             null                             {$5.dst}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r36.0<1;0>:f      r48.5<0>:f       {F@2}
(W)     add (1|M0)               r4.2<1>:d     r4.2<0;1,0>:d     14:w
        sync.nop                             null                             {$6.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r39.0<1;0>:f      r48.6<0>:f       {F@2}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r4.2<0;1,0>:ud    r6.1<0;1,0>:ud   {I@1}
        sync.nop                             null                             {$7.dst}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r38.0<1;0>:f      r48.7<0>:f       {F@2}
(W&f1.0) add (1|M0)              r4.2<1>:d     r4.2<0;1,0>:d     -r6.1<0;1,0>:d
        sync.nop                             null                             {$8.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r41.0<1;0>:f      r49.0<0>:f       {F@2}
(W)     add (1|M0)               r4.3<1>:d     r4.7<0;1,0>:d     2:w               {I@3}
        sync.nop                             null                             {$9.dst}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r40.0<1;0>:f      r49.1<0>:f       {F@2}
(W)     mov (1|M0)               r4.1<1>:d     r4.7<0;1,0>:d
        sync.nop                             null                             {$10.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r43.0<1;0>:f      r49.2<0>:f       {F@2}
(W)     add (1|M0)               r59.0<1>:d    r4.7<0;1,0>:d     14:w              {I@2}
        sync.nop                             null                             {$11.dst}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r42.0<1;0>:f      r49.3<0>:f       {F@2}
(W)     cmp (1|M0)    (le)f1.1   null<1>:ud    r59.0<0;1,0>:ud   r5.4<0;1,0>:ud   {I@1}
        sync.nop                             null                             {$12.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r45.0<1;0>:f      r49.4<0>:f       {F@2}
        sync.nop                             null                             {$13.dst}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r44.0<1;0>:f      r49.5<0>:f       {F@2}
// While 14 keys are left, take them; else the tail, if two keys or more are left.
(W&f1.1) jmpi                                  LChunk
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.3<0;1,0>:ud    r5.4<0;1,0>:ud
(f1.1)  goto (8|M0)                          L10280                  L10280
// The tail: the 2 to 13 context keys left after the 14-key loop, in one pass, all their loads under way before the first
// mad. Taken in pairs as before, keys j+2p and j+2p+1 to r120 and r123, leaving at the last whole pair; a single last key
// is taken behind. The rows, the loads and their registers are the 14-key loop's.
// In: r4.7 = keys done j (j+2 <= context), r4.2 = ring row of key j. Out: r4.1 = the next key, r4.2 = its ring row.
L9672:
        sync.nop                             null                             {$15.dst}
(W)     add (1|M0)               r59.1<1>:d    r5.4<0;1,0>:d     -r4.7<0;1,0>:d    {A@1}
        add (8|M0)               r55.0<1>:d    r4.2<0;1,0>:d     r115.0<1;1,0>:w  {A@1}
        add (8|M0)               r58.0<1>:d    r55.0<1;1,0>:d    8:w               {I@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r55.0<1;1,0>:ud   r6.1<0;1,0>:ud   {I@2}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r58.0<1;1,0>:ud   r6.1<0;1,0>:ud   {I@2}
(f1.0)  add (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    -r6.1<0;1,0>:d   {I@3}
(f1.1)  add (8|M0)               r58.0<1>:d    r58.0<1;1,0>:d    -r6.1<0;1,0>:d   {I@3}
        mul (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    r57.6<0;1,0>:uw  {I@2}
        mul (8|M0)               r58.0<1>:d    r58.0<1;1,0>:d    r57.6<0;1,0>:uw  {I@2}
(W)     shl (1|M0)               r50.0<1>:d    r4.7<0;1,0>:d     2:w               {A@1}
(W)     send.slm (1|M0)          r48      r50     null:0  0x0            0x0220D500           {A@1,$14} // load.slm.d32x16t.a32
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r55.0<0;1,0>:ud  {AccWrEn,A@1}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r60.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r60.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r33      r60     null:0  0x0            0x04180580           {A@1,$0} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r55.1<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r62.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r62.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r32      r62     null:0  0x0            0x04180580           {A@1,$1} // load.ugm.d32.a64
(W)     cmp (1|M0)    (lt)f1.0   null<1>:d     r59.1<0;1,0>:d    4:w
(W&f1.0) jmpi                                  LTailSums
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r55.2<0;1,0>:ud  {AccWrEn,A@1}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r64.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r64.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r35      r64     null:0  0x0            0x04180580           {A@1,$2} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r55.3<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r66.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r66.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r34      r66     null:0  0x0            0x04180580           {A@1,$3} // load.ugm.d32.a64
(W)     cmp (1|M0)    (lt)f1.0   null<1>:d     r59.1<0;1,0>:d    6:w
(W&f1.0) jmpi                                  LTailSums
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r55.4<0;1,0>:ud  {AccWrEn,A@1}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r68.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r68.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r37      r68     null:0  0x0            0x04180580           {A@1,$4} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r55.5<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r70.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r70.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r36      r70     null:0  0x0            0x04180580           {A@1,$5} // load.ugm.d32.a64
(W)     cmp (1|M0)    (lt)f1.0   null<1>:d     r59.1<0;1,0>:d    8:w
(W&f1.0) jmpi                                  LTailSums
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r55.6<0;1,0>:ud  {AccWrEn,A@1}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r72.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r72.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r39      r72     null:0  0x0            0x04180580           {A@1,$6} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r55.7<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r74.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r74.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r38      r74     null:0  0x0            0x04180580           {A@1,$7} // load.ugm.d32.a64
(W)     cmp (1|M0)    (lt)f1.0   null<1>:d     r59.1<0;1,0>:d    10:w
(W&f1.0) jmpi                                  LTailSums
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r58.0<0;1,0>:ud  {AccWrEn,A@1}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r76.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r76.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r41      r76     null:0  0x0            0x04180580           {A@1,$8} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r58.1<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r78.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r78.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r40      r78     null:0  0x0            0x04180580           {A@1,$9} // load.ugm.d32.a64
(W)     cmp (1|M0)    (lt)f1.0   null<1>:d     r59.1<0;1,0>:d    12:w
(W&f1.0) jmpi                                  LTailSums
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r58.2<0;1,0>:ud  {AccWrEn,A@1}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r80.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r80.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r43      r80     null:0  0x0            0x04180580           {A@1,$10} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r27.0<1;1,0>:ud   r58.3<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r82.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r82.1<2>:ud   r54.0<1;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r42      r82     null:0  0x0            0x04180580           {A@1,$11} // load.ugm.d32.a64
LTailSums:
        sync.nop                             null                             {$14.dst}
        sync.nop                             null                             {$0.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r33.0<1;0>:f      r48.0<0>:f       {A@1}
        sync.nop                             null                             {$1.dst}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r32.0<1;0>:f      r48.1<0>:f       {A@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:d     r59.1<0;1,0>:d    4:w
(W&f1.0) jmpi                                  LTailDone
        sync.nop                             null                             {$2.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r35.0<1;0>:f      r48.2<0>:f       {A@1}
        sync.nop                             null                             {$3.dst}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r34.0<1;0>:f      r48.3<0>:f       {A@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:d     r59.1<0;1,0>:d    6:w
(W&f1.0) jmpi                                  LTailDone
        sync.nop                             null                             {$4.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r37.0<1;0>:f      r48.4<0>:f       {A@1}
        sync.nop                             null                             {$5.dst}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r36.0<1;0>:f      r48.5<0>:f       {A@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:d     r59.1<0;1,0>:d    8:w
(W&f1.0) jmpi                                  LTailDone
        sync.nop                             null                             {$6.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r39.0<1;0>:f      r48.6<0>:f       {A@1}
        sync.nop                             null                             {$7.dst}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r38.0<1;0>:f      r48.7<0>:f       {A@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:d     r59.1<0;1,0>:d    10:w
(W&f1.0) jmpi                                  LTailDone
        sync.nop                             null                             {$8.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r41.0<1;0>:f      r49.0<0>:f       {A@1}
        sync.nop                             null                             {$9.dst}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r40.0<1;0>:f      r49.1<0>:f       {A@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:d     r59.1<0;1,0>:d    12:w
(W&f1.0) jmpi                                  LTailDone
        sync.nop                             null                             {$10.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r43.0<1;0>:f      r49.2<0>:f       {A@1}
        sync.nop                             null                             {$11.dst}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r42.0<1;0>:f      r49.3<0>:f       {A@1}
// The pairs taken: n without its last bit. The ring holds at least 128 rows, so one subtraction wraps the row.
LTailDone:
(W)     and (1|M0)               r59.1<1>:d    r59.1<0;1,0>:d    -2:w              {A@1}
(W)     add (1|M0)               r4.1<1>:d     r4.7<0;1,0>:d     r59.1<0;1,0>:d    {I@1}
(W)     add (1|M0)               r4.2<1>:d     r4.2<0;1,0>:d     r59.1<0;1,0>:d    {I@2}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r4.2<0;1,0>:ud    r6.1<0;1,0>:ud    {I@1}
(W&f1.0) add (1|M0)              r4.2<1>:d     r4.2<0;1,0>:d     -r6.1<0;1,0>:d    {I@1}
L10280:
        join (8|M0)                          L10296                                
L10296:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r4.1<0;1,0>:ud    r5.4<0;1,0>:ud   {A@1}
(f0.1)  goto (8|M0)                          L10360                  L10360                
L10328:
(W)     mov (1|M0)               r4.3<1>:d     r4.1<0;1,0>:d                   
        goto (8|M0)                          L10360                  L10648                
L10360:
        join (8|M0)                          L10648                                
L10376:
        sync.nop                             null                             {Compacted,$15.dst}
(W)     mul (1|M0)               acc0.0<1>:ud  r4.2<0;1,0>:ud    r99.0<0;1,0>:uw  {A@1}
(W)     mach (1|M0)              r3.0<1>:ud    r4.2<0;1,0>:ud    r99.0<0;1,0>:ud  {AccWrEn}
(W)     or (1|M0)                r4.3<1>:d     r4.1<0;1,0>:d     1:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r2.0<0;1,0>:ud    r5.7<0;1,0>:ud   {AccWrEn,A@1}
(W)     shl (1|M0)               r2.0<1>:d     r4.1<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r101.0<1;1,0>:ud {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r6.4<1>:ud    r8.0<0;1,0>:ud    r3.0<0;1,0>:ud   {Compacted,I@2}
        shl (8|M0)               r10.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,I@2}
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r6.4<0;1,0>:ud   {I@2}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        addc (8|M0)              r11.0<1>:ud   r10.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$10.src}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@2}
(W)     send.slm (1|M0)          r8       r2      null:0  0x0            0x02108500           {$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
        add3 (8|M0)              r14.1<2>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r5.1<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r11.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$6.src}
        send.ugm (8|M0)          r19      r14     null:0  0x0            0x04180580           {A@1,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$5.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r19.0<1;0>:f      r8.0<0>:f        {Compacted,$4.dst}
L10648:
        join (8|M0)                          L10664                                
L10664:
        addc (8|M0)              r2.0<1>:ud    r5.7<0;1,0>:ud    r101.0<1;1,0>:ud {AccWrEn,Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r99.4<0;1,0>:ud   0x2:uw              {$15.dst}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        addc (8|M0)              r25.0<1>:ud   r3.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r10.0<1>:d    r10.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r24.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r4.5<0>:ud       {I@1}
(f0.0)  goto (8|M0)                          L11312                  L11312                
L10776:
// The block's own keys, up to 8 a turn (the engine's block is 8 rows): the turn's loads are all under way before its
// first mad. Pairs, keys i+2p and i+2p+1 to r120 and r123, left at the last whole pair; a single last key is taken
// behind. r24/r25 = the address of own row 0 per lane (high, low), r4.3 = the context count, at whose place in SLM the
// own scores start. r4.2 = i, r4.5 = the score of key i, r59.2 = a row's bytes (read as r59.4:uw).
(W)     mov (1|M0)               r4.2<1>:d     0:w
(W)     mov (1|M0)               r4.5<1>:d     r4.3<0;1,0>:d
(W)     shl (1|M0)               r59.2<1>:d    r99.0<0;1,0>:d    2:w
// A turn's eight own scores are loaded at the end of the turn before, once its mads have read r48.
(W)     shl (1|M0)               r50.0<1>:d    r4.5<0;1,0>:d     2:w               {A@1}
(W)     send.slm (1|M0)          r48      r50     null:0  0x0            0x0210C500           {A@1,$14} // load.slm.d32x8t.a32
L10824:
(W)     add (1|M0)               r59.1<1>:d    r99.4<0;1,0>:d    -r4.2<0;1,0>:d    {A@1}
        add (8|M0)               r55.0<1>:d    r4.2<0;1,0>:d     r115.0<1;1,0>:w  {A@1}
        mul (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    r59.4<0;1,0>:uw  {I@1}
        addc (8|M0)              r56.0<1>:ud   r25.0<1;1,0>:ud   r55.0<0;1,0>:ud  {AccWrEn,A@1}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r60.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r60.1<2>:ud   r54.0<1;1,0>:ud   r24.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r33      r60     null:0  0x0            0x04180580           {A@1,$0} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r25.0<1;1,0>:ud   r55.1<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r62.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r62.1<2>:ud   r54.0<1;1,0>:ud   r24.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r32      r62     null:0  0x0            0x04180580           {A@1,$1} // load.ugm.d32.a64
(W)     cmp (1|M0)    (lt)f1.0   null<1>:d     r59.1<0;1,0>:d    4:w
(W&f1.0) jmpi                                  LOwnSums
        addc (8|M0)              r56.0<1>:ud   r25.0<1;1,0>:ud   r55.2<0;1,0>:ud  {AccWrEn,A@1}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r64.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r64.1<2>:ud   r54.0<1;1,0>:ud   r24.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r35      r64     null:0  0x0            0x04180580           {A@1,$2} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r25.0<1;1,0>:ud   r55.3<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r66.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r66.1<2>:ud   r54.0<1;1,0>:ud   r24.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r34      r66     null:0  0x0            0x04180580           {A@1,$3} // load.ugm.d32.a64
(W)     cmp (1|M0)    (lt)f1.0   null<1>:d     r59.1<0;1,0>:d    6:w
(W&f1.0) jmpi                                  LOwnSums
        addc (8|M0)              r56.0<1>:ud   r25.0<1;1,0>:ud   r55.4<0;1,0>:ud  {AccWrEn,A@1}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r68.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r68.1<2>:ud   r54.0<1;1,0>:ud   r24.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r37      r68     null:0  0x0            0x04180580           {A@1,$4} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r25.0<1;1,0>:ud   r55.5<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r70.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r70.1<2>:ud   r54.0<1;1,0>:ud   r24.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r36      r70     null:0  0x0            0x04180580           {A@1,$5} // load.ugm.d32.a64
(W)     cmp (1|M0)    (lt)f1.0   null<1>:d     r59.1<0;1,0>:d    8:w
(W&f1.0) jmpi                                  LOwnSums
        addc (8|M0)              r56.0<1>:ud   r25.0<1;1,0>:ud   r55.6<0;1,0>:ud  {AccWrEn,A@1}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r72.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r72.1<2>:ud   r54.0<1;1,0>:ud   r24.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r39      r72     null:0  0x0            0x04180580           {A@1,$6} // load.ugm.d32.a64
        addc (8|M0)              r56.0<1>:ud   r25.0<1;1,0>:ud   r55.7<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r74.0<2>:d    r56.0<1;1,0>:d                     {I@2}
        add (8|M0)               r74.1<2>:ud   r54.0<1;1,0>:ud   r24.0<1;1,0>:ud  {I@2}
        send.ugm (8|M0)          r38      r74     null:0  0x0            0x04180580           {A@1,$7} // load.ugm.d32.a64
LOwnSums:
        sync.nop                             null                             {$14.dst}
        sync.nop                             null                             {$0.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r33.0<1;0>:f      r48.0<0>:f       {A@1}
        sync.nop                             null                             {$1.dst}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r32.0<1;0>:f      r48.1<0>:f       {A@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:d     r59.1<0;1,0>:d    4:w
(W&f1.0) jmpi                                  LOwnDone
        sync.nop                             null                             {$2.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r35.0<1;0>:f      r48.2<0>:f       {A@1}
        sync.nop                             null                             {$3.dst}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r34.0<1;0>:f      r48.3<0>:f       {A@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:d     r59.1<0;1,0>:d    6:w
(W&f1.0) jmpi                                  LOwnDone
        sync.nop                             null                             {$4.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r37.0<1;0>:f      r48.4<0>:f       {A@1}
        sync.nop                             null                             {$5.dst}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r36.0<1;0>:f      r48.5<0>:f       {A@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:d     r59.1<0;1,0>:d    8:w
(W&f1.0) jmpi                                  LOwnDone
        sync.nop                             null                             {$6.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r39.0<1;0>:f      r48.6<0>:f       {A@1}
        sync.nop                             null                             {$7.dst}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r38.0<1;0>:f      r48.7<0>:f       {A@1}
// Another turn while 2 keys or more are left behind these 8.
LOwnDone:
(W)     add (1|M0)               r4.2<1>:d     r4.2<0;1,0>:d     8:w               {A@1}
(W)     add (1|M0)               r4.5<1>:d     r4.5<0;1,0>:d     8:w
(W)     cmp (1|M0)    (lt)f1.0   null<1>:d     r59.1<0;1,0>:d    10:w
(W&f1.0) jmpi                                  L11312
(W)     shl (1|M0)               r50.0<1>:d    r4.5<0;1,0>:d     2:w               {I@1}
(W)     send.slm (1|M0)          r48      r50     null:0  0x0            0x0210C500           {A@1,$14} // load.slm.d32x8t.a32
(W)     jmpi                                   L10824
L11312:
        join (8|M0)                          L11328
L11328:
(W)     and (1|M0)               r2.0<1>:d     r99.4<0;1,0>:d    1:w               {Compacted,F@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<0;1,0>:d     0:w               {I@1}
(f1.1)  goto (8|M0)                          L11584                  L11584                
L11368:
(W)     add (1|M0)               r2.0<1>:d     r99.4<0;1,0>:d    -1:w               {Compacted}
(W)     shl (1|M0)               r6.4<1>:d     r99.1<0;1,0>:d    2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    r99.0<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r8.0<1>:ud    r2.0<0;1,0>:ud    r99.0<0;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r2.0<1>:d     r6.4<0;1,0>:d     -4:w               {Compacted,I@3}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.2<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r3.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.1<1>:ud    r7.0<0;1,0>:ud    30:w              
        addc (8|M0)              r9.0<1>:ud    r25.0<1;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r12.0<1>:d    r3.2<0;1,0>:d     r3.1<0;1,0>:d    {I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     send.slm (1|M0)          r13      r2      null:0  0x0            0x02108500           {$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
        add3 (8|M0)              r14.1<2>:ud   r10.0<1;0>:ud     r24.0<1;0>:ud     r12.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r9.0<1;1,0>:d                   
        send.ugm (8|M0)          r11      r14     null:0  0x0            0x04180580           {A@1,$14} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$14.dst}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r11.0<1;0>:f      r13.0<0>:f       {Compacted,$13.dst}
L11584:
        join (8|M0)                          L11600                                
L11600:
(W)     addc (1|M0)              r7.0<1>:ud    r107.0<0;1,0>:ud  r5.2<0;1,0>:ud   {AccWrEn}
        add (8|M0)               acc2.0<1>:f   r120.0<1;1,0>:f   r123.0<1;1,0>:f  {Compacted,F@1}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r100.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r8.0<1>:ud    r10.0<0;0>:ud     r99.5<0;0>:ud     r5.3<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
(W)     mov (8|M0)               r127.0<1>:f   r98.0<1;1,0>:f                   {Compacted,$12.dst}
        add3 (8|M0)              r11.0<1>:ud   acc0.0<1;0>:ud    r8.0<0;0>:ud      r102.0<1>:ud     {I@2}
        mul (8|M0)               r3.0<1>:f     acc2.0<1;1,0>:f   r99.2<0;1,0>:f   {Compacted}
        mov (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r12.0<2>:d    r9.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r3:1    0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L11768:
(W)     mov (16|M0)              null<1>:ud    0x1B65FE93:ud                             
(W)     mov (16|M0)              null<1>:ud    0x2D95210E:ud                             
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
