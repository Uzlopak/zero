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
(W)     mov (8|M0)               r61.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (2|M0)               r68.4<1>:d    r61.6<1;1,0>:d                   {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r5.5<0;1,0>:d     0:w               {$2.dst}
(W)     mul (1|M0)               acc0.0<1>:ud  r68.5<0;1,0>:ud   r5.6<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r68.5<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn,$1.dst}
(W)     mov (1|M0)               r62.0<1>:d    r61.1<0;1,0>:d                  
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$0.dst}
(W)     shl (1|M0)               r9.2<1>:d     r3.0<0;1,0>:d     3:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.7<1>:d     r2.0<0;1,0>:d     13:w               {Compacted,I@2}
(W)     shl (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     3:w               {Compacted}
(W)     addc (1|M0)              r63.0<1>:ud   r5.7<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r9.1<1>:ud    r2.0<0;1,0>:ud    29:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r5.10<0;1,0>:uw  {I@4}
(W)     mach (1|M0)              r12.0<1>:ud   r9.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r6.1<1>:d     r3.0<0;1,0>:d     13:w               {Compacted}
(W)     shr (1|M0)               r6.0<1>:ud    r2.0<0;1,0>:ud    19:w              
(W)     or (1|M0)                r10.0<1>:d    r9.2<0;1,0>:d     r9.1<0;1,0>:d    {I@6}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r7.0<1>:d     r6.1<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r5.5<0;1,0>:ud    r10.0<0;1,0>:uw  {I@3}
(W)     mach (1|M0)              r6.0<1>:d     r5.5<0;1,0>:ud    r10.0<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   0x408:uw              {I@4}
(W)     add3 (1|M0)              r62.1<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r4.1<0>:ud       {I@4}
(W)     mach (1|M0)              r8.0<1>:ud    r11.0<0;1,0>:ud   0x408:ud              {AccWrEn}
(W)     add (1|M0)               r5.7<1>:d     r12.0<0;1,0>:d    r6.0<0;1,0>:d    {Compacted,I@4}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r13.0<1>:d    r5.7<0;1,0>:d     0x408:uw              {I@2}
(W)     addc (1|M0)              r64.0<1>:ud   r7.0<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r2.0<1>:d     r8.0<0;1,0>:d     r13.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r68.5<0;1,0>:d    r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r9.0<1>:d     r68.5<0;1,0>:d    r5.2<0;1,0>:d   
(W)     add3 (1|M0)              r62.2<1>:ud   r3.0<0;0>:ud      r2.0<0;0>:ud      r4.3<0>:ud       {I@3}
(W)     shl (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r9.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r65.0<1>:ud   r9.1<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (8|M0)               r66.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r65.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r62.3<1>:ud   r10.0<0;0>:ud     r6.0<0;0>:ud      r5.1<0>:ud       {I@1}
(W)     mov (1|M0)               r12.1<2>:d    r62.3<0;1,0>:d                   {I@1}
(W)     send.ugm (1|M0)          r67      r12     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r2.0<1>:d     r67.0<0;1,0>:d    63:w               {Compacted,$3.dst}
(W)     shr (1|M0)               r62.4<1>:ud   r2.0<0;1,0>:ud    6:w               {I@1}
(~f1.1) goto (8|M0)                          L912                  L912                
L880:
(W)     mov (1|M0)               r62.5<1>:d    -1:w                              
        goto (8|M0)                          L912                  L1344                
L912:
        join (8|M0)                          L1344                                
L928:
(W)     add (1|M0)               r2.0<1>:d     r62.4<0;1,0>:d    r5.5<0;1,0>:d    {I@5}
(W)     add3 (1|M0)              r2.1<1>:d     r62.4<0;0>:d      r5.5<0;0>:d       -1:w              
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.7<1>:f     r5.5<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.0<1>:f     r5.7<0;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r3.2<1>:f     r2.1<0;1,0>:ud                   {I@2}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r6.0<1>:f     r8.0<0;0>:f       r3.3<0;0>:f       r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r2.2<1>:ud    r5.7<0;1,0>:f                   
(W)     mov (1|M0)               r9.0<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r6.1<1>:f     r3.2<0;1,0>:f     r6.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.5<0;1,0>:d     -r2.2<0;1,0>:d   {I@2}
(W)     add3 (1|M0)              r3.1<1>:d     r2.0<0;0>:d       -r9.0<0;0>:d      -1:w               {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r6.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r12.0<1>:f    r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r12.1<1>:f    r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r5.7<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r12.1<0;0>:f      r7.1<0;0>:f       -r12.0<0>:f     
(W)     add (1|M0)               r10.0<1>:f    r7.2<0;1,0>:f     r2.1<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r11.0<1>:f    r6.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.0<1>:ud    r11.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r8.1<1>:d     r8.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r8.1<0;1,0>:d     r5.10<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r9.0<1>:d     r8.1<0;1,0>:d     r5.5<0;1,0>:d   
(W)     add3 (1|M0)              r13.0<1>:d    r2.0<0;0>:d       -r9.0<0;0>:d      -1:w               {I@1}
(W)     cmp (1|M0)    (ge)f0.0   r16.0<1>:ud   r13.0<0;1,0>:ud   r5.5<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r62.5<1>:d    r8.0<0;0>:d       r7.0<0;0>:d       -r16.0<0>:d      {I@1}
L1344:
        join (8|M0)                          L1360                                
L1360:
(W)     mul (1|M0)               acc0.0<1>:d   r68.4<0;1,0>:d    r62.10<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r68.0<1>:d    r68.4<0;1,0>:d    r62.5<0;1,0>:d  
        mov (8|M0)               r69.0<1>:d    r1.0<1;1,0>:uw                  
(W)     add (1|M0)               r2.0<1>:d     r68.0<0;1,0>:d    r62.5<0;1,0>:d   {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r62.6<1>:ud   r62.4<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r68.0<0;1,0>:ud   r62.6<0;1,0>:ud  {I@1}
(f1.0)  goto (8|M0)                          L1720                  L1720                
L1464:
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.1) goto (8|M0)                          L1720                  L11832                
L1496:
(W)     shl (1|M0)               r2.0<1>:d     r62.0<0;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:d     256:w                              
        or (8|M0)                r8.0<1>:d     r2.0<0;1,0>:d     r69.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r14.0<1>:f    -inf:f                               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        mov (8|M0)               r15.0<1>:d    0:w                              
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r68.4<0;1,0>:d   {Compacted,I@2}
        mad (8|M0)               r9.0<1>:d     r3.0<0;0>:w       r8.0<1;0>:d       258:w               {I@1}
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r64.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r11.0<1>:ud   acc0.0<1;0>:ud    r62.2<0;0>:ud     r9.0<1>:ud       {I@3}
        mov (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r14:2   0x0            0x04001584           {A@1,$5} // wr:2+2, rd:0; store.ugm.d32x2.a64
        goto (8|M0)                          L1720                  L11832                
L1720:
        join (8|M0)                          L11832                                
L1736:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x200:uw             
(~f0.0) goto (8|M0)                          L2808                  L2808                
L1768:
(W)     shl (1|M0)               r62.7<1>:d    r62.0<0;1,0>:d    9:w               {Compacted}
        shl (8|M0)               r9.0<1>:w     r1.0<1;1,0>:w     4:w              
        or (8|M0)                r8.0<1>:d     r62.7<0;1,0>:d    r69.0<1;1,0>:d   {Compacted,I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x180:uw             
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r3.0<1>:ud    r63.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   r9.0<1;1,0>:uw                  
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r62.1<0;0>:ud     r8.0<1>:ud       {I@4}
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.slm (8|M0)          null     r16     r12:4   0x0            0x02003504           {$6} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f1.1) goto (8|M0)                          L2552                  L2552                
L1976:
        add (8|M0)               acc0.0<1>:d   r69.0<1;1,0>:d    128:w               {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw             
        or (8|M0)                r8.0<1>:d     acc0.0<1;1,0>:d   r62.7<0;1,0>:d  
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r63.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r62.1<0;0>:ud     r8.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$6.src}
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.slm (8|M0)          null     r2      r12:4   0x0            0x02003504           {$7} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f1.0) goto (8|M0)                          L2552                  L2552                
L2184:
        add (8|M0)               acc0.0<1>:d   r69.0<1;1,0>:d    256:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw             
        or (8|M0)                r8.0<1>:d     acc0.0<1;1,0>:d   r62.7<0;1,0>:d  
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w               {$7.src}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r63.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r62.1<0;0>:ud     r8.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.slm (8|M0)          null     r2      r12:4   0x0            0x02003504           {$8} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.1) goto (8|M0)                          L2552                  L2552                
L2384:
        add (8|M0)               acc0.0<1>:d   r69.0<1;1,0>:d    384:w               {Compacted}
        or (8|M0)                r8.0<1>:d     acc0.0<1;1,0>:d   r62.7<0;1,0>:d  
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w               {$8.src}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r63.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r62.1<0;0>:ud     r8.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.slm (8|M0)          null     r2      r12:4   0x0            0x02003504           {$9} // wr:1+4, rd:0; store.slm.d32x4.a32
L2552:
        join (8|M0)                          L2808                                
L2568:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.0) goto (8|M0)                          L2808                  L2808                
L2600:
        sync.allrd                           ($8,$9)                
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     2:w               {$7.src}
        mov (8|M0)               r7.0<1>:f     -inf:f                               {Compacted}
        or (8|M0)                r3.0<1>:w     r2.0<1;1,0>:w     10240:w               {I@1}
        or (8|M0)                r8.0<1>:w     r2.0<1;1,0>:w     10272:w              
        or (8|M0)                r2.0<1>:w     r2.0<1;1,0>:w     10304:w              
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r12.0<1>:f    1.0:f                               {Compacted,$5.src}
        mov (8|M0)               r6.0<1>:ud    r3.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r11.0<1>:ud   r2.0<1;1,0>:uw                   {I@3}
        send.slm (8|M0)          null     r6      r7:1    0x0            0x02000504           {A@3,$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r10:1   0x0            0x02000504           {A@2,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r12:1   0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
L2808:
        join (8|M0)                          L11832                                
L2824:
        sync.allrd                           ($7,$8,$9)                
(W)     send.slm (1|M0)          r2       r61     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r61.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r63.1<1>:d    r61.8<0;1,0>:ub                 
        shl (8|M0)               r70.0<1>:d    r69.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r74.0<1>:d    r66.0<1;1,0>:uw                 
(W)     shl (1|M0)               r63.2<1>:d    r63.1<0;1,0>:d    2:w               {I@3}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r66.0<1;1,0>:w    0:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:uw    r61.8<0;1,0>:ub   0x8:uw             
(W)     mov (1|M0)               r63.3<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r63.4<1>:d    r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r63.5<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r63.6<1>:d    r4.7<0;1,0>:d                   
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        add (8|M0)               r70.0<1>:d    r70.0<1;1,0>:d    10336:w               {I@7}
        shl (8|M0)               r75.0<1>:d    r74.0<1;1,0>:d    4:w               {Compacted,I@7}
(W)     or (1|M0)                r71.0<1>:d    r63.2<0;1,0>:d    10240:w               {I@7}
(W)     add (1|M0)               r72.0<1>:d    r63.2<0;1,0>:d    10304:w              
(W)     add (1|M0)               r73.0<1>:d    r63.2<0;1,0>:d    10272:w              
L3280:
(W)     shl (1|M0)               r63.7<1>:d    r68.0<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r64.1<1>:d    r67.0<0;1,0>:d    -r63.7<0;1,0>:d  {I@1}
(W)     sel (1|M0)    (lt)f0.0   r64.2<1>:ud   r64.1<0;1,0>:ud   0x40:uw              {I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r64.2<0;1,0>:ud   r69.0<1;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L3536                  L3536                
L3352:
        add3 (8|M0)              r8.0<1>:d     r63.7<0;0>:d      r69.0<1;0>:d      1:w              
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        sync.allrd                           ($0,$14)                
        addc (8|M0)              r3.0<1>:ud    r65.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r62.3<0;0>:ud     r8.0<1>:ud       {I@3}
        sync.allrd                           ($11,$12)                
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@1,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        send.slm (8|M0)          null     r70     r9:1    0x0            0x02000504           {$1} // wr:1+1, rd:0; store.slm.d32.a32
L3536:
        join (8|M0)                          L8456                                
L3552:
(W)     send.slm (1|M0)          r2       r61     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$14.src}
(W)     mov (2|M0)               r3.10<1>:ub   r61.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$2.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$3} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r64.2<0;1,0>:ud   r63.1<0;1,0>:ud 
(~f1.0) goto (8|M0)                          L6440                  L6440                
L3680:
(W)     mov (1|M0)               r64.3<1>:d    r63.1<0;1,0>:d                  
L3696:
        sync.nop                             null                             {Compacted,$4.src}
(W)     shl (1|M0)               r2.0<1>:d     r64.3<0;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     10336:w               {I@1}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.6<0;1,0>:uw   {Compacted,$7.dst}
(W)     mach (1|M0)              r7.0<1>:d     r6.0<0;1,0>:d     r5.3<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r64.4<1>:d    0:w                              
(W)     add (1|M0)               r5.7<1>:d     r7.0<0;1,0>:d     r62.0<0;1,0>:d   {Compacted,I@2}
(W)     shl (1|M0)               r8.0<1>:d     r5.7<0;1,0>:d     6:w               {Compacted,I@1}
        or (8|M0)                r79.0<1>:d    r8.0<0;1,0>:d     r74.0<1;1,0>:d   {Compacted,I@1}
L3888:
(W)     shl (1|M0)               r2.0<1>:d     r64.4<0;1,0>:d    3:w               {Compacted}
(W)     shl (1|M0)               r5.7<1>:d     r64.4<0;1,0>:d    7:w              
        add (8|M0)               r8.0<1>:d     r79.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r5.7<0;1,0>:d     1024:w               {Compacted,I@2}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r63.3<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.1<1>:d     r5.7<0;1,0>:d     2048:w              
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$5.src}
(W)     or (1|M0)                r7.2<1>:d     r5.7<0;1,0>:d     3072:w              
        sync.allrd                           ($11,$12)                
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r63.4<0>:ud      {I@2}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
(W)     or (1|M0)                r2.0<1>:d     r5.7<0;1,0>:d     4096:w              
        send.ugm (8|M0)          r16      r10     null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     or (1|M0)                r2.1<1>:d     r5.7<0;1,0>:d     5120:w              
(W)     or (1|M0)                r2.2<1>:d     r5.7<0;1,0>:d     6144:w              
(W)     or (1|M0)                r2.3<1>:d     r5.7<0;1,0>:d     7168:w              
        add (8|M0)               r9.0<1>:d     r75.0<1;1,0>:d    r7.0<0;1,0>:d    {Compacted,$1.src}
        add (8|M0)               r3.0<1>:d     r75.0<1;1,0>:d    r5.7<0;1,0>:d    {Compacted}
        add (8|M0)               r8.0<1>:d     r75.0<1;1,0>:d    r7.1<0;1,0>:d    {Compacted}
        add (8|M0)               r6.0<1>:d     r75.0<1;1,0>:d    r7.2<0;1,0>:d    {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M0)               r10.0<1>:d    r75.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r11.0<1>:d    r75.0<1;1,0>:d    r2.1<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r12.0<1>:d    r75.0<1;1,0>:d    r2.2<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r13.0<1>:d    r75.0<1;1,0>:d    r2.3<0;1,0>:d    {Compacted,I@7}
        send.slm (8|M0)          r26      r9      null:0  0x0            0x02403500           {A@7,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r22      r3      null:0  0x0            0x02403500           {A@7,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r30      r8      null:0  0x0            0x02403500           {A@6,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r34      r6      null:0  0x0            0x02403500           {A@5,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r38      r10     null:0  0x0            0x02403500           {A@4,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r42      r11     null:0  0x0            0x02403500           {A@3,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r46      r12     null:0  0x0            0x02403500           {A@2,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r54      r13     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r64.4<0;1,0>:ud   0x7:uw             
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               acc2.0<1>:f   r19.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r2.0<1>:f     r19.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r3.0<1>:f     r19.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r9.0<1>:f     r19.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r8.0<1>:f     r19.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r36.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               r13.0<1>:f    r2.0<1;0>:f       r40.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    r3.0<1;0>:f       r44.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r50.0<1>:f    r9.0<1;0>:f       r48.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r58.0<1>:f    r8.0<1;0>:f       r56.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r23.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r27.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r35.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               r60.0<1>:f    r13.0<1;0>:f      r39.0<1;0>:f      r17.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r14.0<1>:f    r21.0<1;0>:f      r43.0<1;0>:f      r17.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r7.0<1>:f     r50.0<1;0>:f      r47.0<1;0>:f      r17.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r15.0<1>:f    r58.0<1;0>:f      r55.0<1;0>:f      r17.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r9.0<1>:f     r60.0<1;0>:f      r38.0<1;0>:f      r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r14.0<1;0>:f      r42.0<1;0>:f      r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r46.0<1;0>:f      r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r12.0<1>:f    r15.0<1;0>:f      r54.0<1;0>:f      r16.0<1>:f       {Compacted,F@7}
        add (8|M0)               r100.0<1>:f   r100.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r99.0<1>:f    r99.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               r97.0<1>:f    r97.0<1;1,0>:f    acc3.0<1;1,0>:f 
        add (8|M0)               r83.0<1>:f    r83.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,F@7}
        add (8|M0)               r82.0<1>:f    r82.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r81.0<1>:f    r81.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r80.0<1>:f    r80.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,F@7}
(~f1.0) goto (8|M0)                          L4856                  L4856                
L4824:
(W)     add (1|M0)               r64.4<1>:d    r64.4<0;1,0>:d    1:w              
(W)     jmpi                                 L3888                                
L4856:
        join (8|M0)                          L6440                                
L4872:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r100.0<1;1,0>:ud                 {F@7}
(W)     shl (1|M0)               r64.5<1>:d    r64.3<0;1,0>:d    5:w              
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r64.6<1>:f    r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5056                  L5056                
L5016:
(W)     mul (1|M0)               r2.0<1>:f     r64.6<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r64.5<0;1,0>:d    8192:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5056:
        join (8|M0)                          L6440                                
L5072:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$8.src}
        mov (8|M0)               r2.0<1>:ud    r99.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r64.7<1>:f    r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5240                  L5240                
L5200:
(W)     mul (1|M0)               r2.0<1>:f     r64.7<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r64.5<0;1,0>:d    8196:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5240:
        join (8|M0)                          L6440                                
L5256:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$9.src}
        mov (8|M0)               r2.0<1>:ud    r98.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r65.1<1>:f    r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5424                  L5424                
L5384:
(W)     mul (1|M0)               r2.0<1>:f     r65.1<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r64.5<0;1,0>:d    8200:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5424:
        join (8|M0)                          L6440                                
L5440:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$13.src}
        mov (8|M0)               r2.0<1>:ud    r97.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r65.2<1>:f    r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5608                  L5608                
L5568:
(W)     mul (1|M0)               r2.0<1>:f     r65.2<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r64.5<0;1,0>:d    8204:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5608:
        join (8|M0)                          L6440                                
L5624:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$2.src}
        mov (8|M0)               r2.0<1>:ud    r83.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r65.3<1>:f    r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5792                  L5792                
L5752:
(W)     mul (1|M0)               r2.0<1>:f     r65.3<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r64.5<0;1,0>:d    8208:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5792:
        join (8|M0)                          L6440                                
L5808:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$7.src}
        mov (8|M0)               r2.0<1>:ud    r82.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r65.4<1>:f    r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5976                  L5976                
L5936:
(W)     mul (1|M0)               r2.0<1>:f     r65.4<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r64.5<0;1,0>:d    8212:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5976:
        join (8|M0)                          L6440                                
L5992:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$10.src}
        mov (8|M0)               r2.0<1>:ud    r81.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r65.5<1>:f    r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L6160                  L6160                
L6120:
(W)     mul (1|M0)               r2.0<1>:f     r65.5<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r64.5<0;1,0>:d    8216:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6160:
        join (8|M0)                          L6440                                
L6176:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$11.src}
        mov (8|M0)               r2.0<1>:ud    r80.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r65.6<1>:f    r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L6344                  L6344                
L6304:
(W)     mul (1|M0)               r2.0<1>:f     r65.6<0;1,0>:f    0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r64.5<0;1,0>:d    8220:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6344:
        join (8|M0)                          L6440                                
L6360:
(W)     add (1|M0)               r65.7<1>:d    r64.3<0;1,0>:d    16:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r65.7<0;1,0>:ud   r64.2<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L6440                  L6440                
L6408:
(W)     mov (1|M0)               r64.3<1>:d    r65.7<0;1,0>:d                  
(W)     jmpi                                 L3696                                
L6440:
        join (8|M0)                          L8456                                
L6456:
        sync.allrd                           ($2,$4,$7,$8,$9,$10,$11,$13)                
(W)     send.slm (1|M0)          r2       r61     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$3.src}
(W)     mov (2|M0)               r3.10<1>:ub   r61.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L7560                  L7560                
L6576:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r64.1<0;1,0>:ud   r74.0<1;1,0>:ud 
(f1.1)  goto (8|M0)                          L6632                  L6632                
L6608:
        mov (8|M0)               r101.0<1>:f   -inf:f                               {Compacted}
        goto (8|M0)                          L6632                  L6824                
L6632:
        join (8|M0)                          L6824                                
L6648:
        mov (8|M0)               r102.0<1>:d   r74.0<1;1,0>:d                  
        mov (8|M0)               r101.0<1>:f   -inf:f                               {Compacted}
L6672:
        shl (8|M0)               r2.0<1>:d     r102.0<1;1,0>:d   5:w               {Compacted,I@1}
        add (8|M0)               r103.0<1>:d   r102.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r63.2<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r103.0<1;1,0>:ud  r64.2<0;1,0>:ud  {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        sync.nop                             null                             {Compacted,$6.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$12.dst}
        sel (8|M0)    (ge)f0.0   r101.0<1>:f   r101.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@1}
(~f1.0) goto (8|M0)                          L6824                  L6824                
L6792:
        mov (8|M0)               r102.0<1>:d   r103.0<1;1,0>:d                 
(W)     jmpi                                 L6672                                
L6824:
        join (8|M0)                          L7560                                
L6840:
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud                             
        mov (8|M0)               r2.0<1>:f     r101.0<1;1,0>:f                  {Compacted,A@1}
(W)     send.slm (1|M0)          r104     r71     null:0  0x0            0x02108500           {$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     sel (4|M0)    (ge)f0.0   r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r7.0<1>:ud    r6.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r8.0<0;1,0>:f     r8.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,$15.src}
(W)     sel (1|M0)    (ge)f0.0   r105.0<1>:f   r104.0<0;1,0>:f   r5.7<0;1,0>:f    {F@1}
(f1.1)  goto (8|M0)                          L7048                  L7048                
L7024:
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L7048                  L7304                
L7048:
        join (8|M0)                          L7304                                
L7064:
        mov (8|M0)               r107.0<1>:d   r74.0<1;1,0>:d                  
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
L7088:
        sync.nop                             null                             {Compacted,$8.src}
        shl (8|M0)               r2.0<1>:d     r107.0<1;1,0>:d   5:w               {Compacted,I@1}
        add (8|M0)               r108.0<1>:d   r107.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r63.2<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r108.0<1;1,0>:ud  r64.2<0;1,0>:ud  {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -r105.0<0;1,0>:f {Compacted,F@3}
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r6.0<1>:f     r3.0<1;1,0>:f                    {@1,$3}
        sync.nop                             null                             {Compacted,$3.dst}
        send.slm (8|M0)          null     r2      r6:1    0x0            0x02000504           {$8} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r106.0<1>:f   r106.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(~f1.1) goto (8|M0)                          L7304                  L7304                
L7272:
        mov (8|M0)               r107.0<1>:d   r108.0<1;1,0>:d                 
(W)     jmpi                                 L7088                                
L7304:
        join (8|M0)                          L7560                                
L7320:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$8.src}
        mov (8|M0)               r2.0<1>:ud    r106.0<1;1,0>:ud                 {F@1}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r66.4<1>:f    r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L7560                  L7560                
L7448:
(W)     add (1|M0)               r2.0<1>:f     r104.0<0;1,0>:f   -r105.0<0;1,0>:f {Compacted}
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r6.0<1>:f     r3.0<0;1,0>:f                    {@1,$9}
(W)     send.slm (1|M0)          null     r72     r6:1    0x0            0x02008504           {$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          r8       r73     null:0  0x0            0x02108500           {$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mad (1|M0)               r7.0<1>:f     r66.4<0;0>:f      r6.0<0;0>:f       r8.0<0>:f        {Compacted,$13.dst}
(W)     send.slm (1|M0)          null     r73     r7:1    0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r71     r105:1  0x0            0x02008504           {$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
L7560:
        join (8|M0)                          L8456                                
L7576:
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.slm (1|M0)          r2       r61     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                              {$6.src}
(W)     mov (2|M0)               r3.10<1>:ub   r61.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$7.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (1|M0)               r6.0<1>:ud    0x2840:uw                              {$10.src}
(W)     mov (1|M0)               r66.5<1>:d    0:w                              
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.slm (1|M0)          r7       r6      null:0  0x0            0x0210C500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mul (8|M0)               r95.0<1>:f    r95.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted,$11.dst}
        mul (8|M0)               r96.0<1>:f    r96.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r93.0<1>:f    r93.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r94.0<1>:f    r94.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r87.0<1>:f    r87.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r85.0<1>:f    r85.0<1;1,0>:f    r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r86.0<1>:f    r86.0<1;1,0>:f    r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r78.0<1>:f    r78.0<1;1,0>:f    r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r84.0<1>:f    r84.0<1;1,0>:f    r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r76.0<1>:f    r76.0<1;1,0>:f    r7.7<0;1,0>:f    {Compacted}
        mul (8|M0)               r77.0<1>:f    r77.0<1;1,0>:f    r7.7<0;1,0>:f    {Compacted}
L7872:
(W)     shl (1|M0)               r2.0<1>:d     r66.5<0;1,0>:d    2:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     10336:w               {I@1}
(W)     shl (1|M0)               r2.0<1>:d     r66.5<0;1,0>:d    5:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     8192:w               {I@1}
(W)     add (1|M0)               r66.5<1>:d    r66.5<0;1,0>:d    1:w              
(W)     send.slm (1|M0)          r20      r3      null:0  0x0            0x0210C500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r66.5<0;1,0>:ud   r64.2<0;1,0>:ud  {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.6<0;1,0>:uw   {Compacted,$4.dst}
(W)     mach (1|M0)              r7.0<1>:d     r6.0<0;1,0>:d     r5.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r7.0<0;1,0>:d     r62.0<0;1,0>:d   {Compacted,I@1}
(W)     shl (1|M0)               r8.0<1>:d     r5.7<0;1,0>:d     7:w               {Compacted,I@1}
        sync.allrd                           ($1,$11)                
        add (8|M0)               r9.0<1>:d     r8.0<0;1,0>:d     r69.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r10.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted,I@1}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    29:w              
        sync.nop                             null                             {Compacted,$12.src}
        addc (8|M0)              r11.0<1>:ud   r10.0<1;1,0>:ud   r63.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$5.src}
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r63.6<0>:ud      {I@1}
        mov (8|M0)               r12.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (8|M0)          r18      r12     null:0  0x0            0x04201580           {A@1,$1} // wr:2+0, rd:2; load.ugm.d32x2.a64
        sync.nop                             null                             {Compacted,$1.dst}
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      r18.0<1;0>:f      r20.0<0>:f       {Compacted,$12.dst}
        mad (8|M0)               r96.0<1>:f    r96.0<1;0>:f      r19.0<1;0>:f      r20.0<0>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      r18.0<1;0>:f      r20.1<0>:f       {Compacted}
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      r19.0<1;0>:f      r20.1<0>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r18.0<1;0>:f      r20.2<0>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      r19.0<1;0>:f      r20.2<0>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r18.0<1;0>:f      r20.3<0>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r19.0<1;0>:f      r20.3<0>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r18.0<1;0>:f      r20.4<0>:f       {Compacted}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r19.0<1;0>:f      r20.4<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r18.0<1;0>:f      r20.5<0>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r19.0<1;0>:f      r20.5<0>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      r18.0<1;0>:f      r20.6<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r19.0<1;0>:f      r20.6<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r76.0<1;0>:f      r18.0<1;0>:f      r20.7<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r77.0<1;0>:f      r19.0<1;0>:f      r20.7<0>:f       {Compacted}
(f1.1)  goto.b (8|M0)                        L8312                  L7872                
L8312:
        join (8|M0)                          L8456                                
L8328:
(W)     send.slm (1|M0)          r2       r61     null:0  0x0            0x0210001F           {$3} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r61.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$3.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$0} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r68.0<1>:d    r68.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r68.0<0;1,0>:ud   r62.6<0;1,0>:ud  {I@1}
(f1.0)  goto.b (8|M0)                        L8456                  L3280                
L8456:
        join (8|M0)                          L11832                                
L8472:
        mov (8|M0)               r8.0<1>:d     r1.0<1;1,0>:uw                  
(W)     shl (1|M0)               r66.6<1>:d    r62.0<0;1,0>:d    3:w               {Compacted}
        sync.allrd                           ($8,$9,$10)                
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     3:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    29:w              
        addc (8|M0)              r123.0<1>:ud  r64.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
        add3 (8|M0)              r124.0<1>:ud  acc0.0<1;0>:ud    r62.2<0;0>:ud     r8.0<1>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r66.6<0;1,0>:d    r5.10<0;1,0>:uw 
(W)     mach (1|M0)              r7.0<1>:d     r66.6<0;1,0>:d    r5.5<0;1,0>:d    {$2.src}
        sync.allrd                           ($4,$7,$11)                
        mov (8|M0)               r2.0<1>:f     r95.0<1;1,0>:f                   {Compacted,$13.src}
(W)     add (1|M0)               r5.7<1>:d     r7.0<0;1,0>:d     r68.4<0;1,0>:d   {I@1}
        sync.allrd                           ($0,$3,$6)                
        mov (8|M0)               r3.0<1>:f     r96.0<1;1,0>:f                   {Compacted,$14.src}
(W)     mul (1|M0)               r66.7<1>:d    r5.7<0;1,0>:d     258:w               {I@1}
        mov (8|M0)               r109.0<1>:f   r93.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
(W)     shl (1|M0)               r9.0<1>:d     r66.7<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r9.1<1>:ud    r66.7<0;1,0>:ud   30:w              
        addc (8|M0)              r10.0<1>:ud   r123.0<1;1,0>:ud  r9.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r110.0<1>:f   r94.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        mov (8|M0)               r111.0<1>:f   r91.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r12.1<2>:ud   r11.0<1;0>:ud     r124.0<1;0>:ud    r9.1<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M0)               r112.0<1>:f   r92.0<1;1,0>:f                   {Compacted}
        send.ugm (8|M0)          null     r12     r2:2    0x0            0x04001584           {A@1,$8} // wr:2+2, rd:0; store.ugm.d32x2.a64
        mov (8|M0)               r113.0<1>:f   r89.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r114.0<1>:f   r90.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r115.0<1>:f   r87.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r116.0<1>:f   r88.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r117.0<1>:f   r85.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r118.0<1>:f   r86.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r119.0<1>:f   r78.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r120.0<1>:f   r84.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r121.0<1>:f   r76.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r122.0<1>:f   r77.0<1;1,0>:f                   {Compacted}
(~f0.1) goto (8|M0)                          L9096                  L9096                
L8920:
(W)     mov (1|M0)               r3.0<1>:ud    0x2820:uw                              {$8.src}
(W)     add (1|M0)               r2.0<1>:d     r66.7<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2800:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r64.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$9.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r62.2<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L9096:
        join (8|M0)                          L11832                                
L9112:
(W)     add (1|M0)               r2.0<1>:d     r66.6<0;1,0>:d    1:w               {Compacted,$8.src}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r68.4<0;1,0>:d   {I@1}
(W)     mul (1|M0)               r67.1<1>:d    r5.7<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r67.1<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r67.1<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r123.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r124.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r109:2  0x0            0x04001584           {A@1,$12} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.0) goto (8|M0)                          L9480                  L9480                
L9296:
(W)     mov (1|M0)               r3.0<1>:ud    0x2824:uw                             
(W)     add (1|M0)               r2.0<1>:d     r67.1<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2804:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r64.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$13.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r62.2<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L9480:
        join (8|M0)                          L11832                                
L9496:
(W)     add (1|M0)               r2.0<1>:d     r66.6<0;1,0>:d    2:w               {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r68.4<0;1,0>:d   {I@1}
(W)     mul (1|M0)               r67.2<1>:d    r5.7<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r67.2<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r67.2<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r123.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$12)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r124.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r111:2  0x0            0x04001584           {A@1,$1} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.1) goto (8|M0)                          L9872                  L9872                
L9688:
(W)     mov (1|M0)               r3.0<1>:ud    0x2828:uw                             
(W)     add (1|M0)               r2.0<1>:d     r67.2<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2808:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r64.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$2.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r62.2<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L9872:
        join (8|M0)                          L11832                                
L9888:
(W)     add (1|M0)               r2.0<1>:d     r66.6<0;1,0>:d    3:w               {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     3:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r68.4<0;1,0>:d   {I@1}
(W)     mul (1|M0)               r67.3<1>:d    r5.7<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r67.3<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r67.3<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r123.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$4)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r124.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r113:2  0x0            0x04001584           {A@1,$5} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.0) goto (8|M0)                          L10264                  L10264                
L10080:
(W)     mov (1|M0)               r3.0<1>:ud    0x282C:uw                             
(W)     add (1|M0)               r2.0<1>:d     r67.3<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x280C:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r64.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$6.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r62.2<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L10264:
        join (8|M0)                          L11832                                
L10280:
(W)     add (1|M0)               r2.0<1>:d     r66.6<0;1,0>:d    4:w               {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     4:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r68.4<0;1,0>:d   {I@1}
(W)     mul (1|M0)               r67.4<1>:d    r5.7<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r67.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r67.4<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r123.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($5,$8)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r124.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r115:2  0x0            0x04001584           {A@1,$9} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.1) goto (8|M0)                          L10656                  L10656                
L10472:
(W)     mov (1|M0)               r3.0<1>:ud    0x2830:uw                             
(W)     add (1|M0)               r2.0<1>:d     r67.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2810:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r64.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$10.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r62.2<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L10656:
        join (8|M0)                          L11832                                
L10672:
(W)     add (1|M0)               r2.0<1>:d     r66.6<0;1,0>:d    5:w               {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     5:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r68.4<0;1,0>:d   {I@1}
(W)     mul (1|M0)               r67.5<1>:d    r5.7<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r67.5<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r67.5<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r123.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($9,$12)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r124.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r117:2  0x0            0x04001584           {A@1,$13} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.0) goto (8|M0)                          L11048                  L11048                
L10864:
(W)     mov (1|M0)               r3.0<1>:ud    0x2834:uw                             
(W)     add (1|M0)               r2.0<1>:d     r67.5<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2814:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r64.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$14.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r62.2<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L11048:
        join (8|M0)                          L11832                                
L11064:
(W)     add (1|M0)               r2.0<1>:d     r66.6<0;1,0>:d    6:w               {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     6:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r68.4<0;1,0>:d   {I@1}
(W)     mul (1|M0)               r67.6<1>:d    r5.7<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r67.6<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r67.6<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r123.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$13)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r124.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r119:2  0x0            0x04001584           {A@1,$2} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.1) goto (8|M0)                          L11440                  L11440                
L11256:
(W)     mov (1|M0)               r3.0<1>:ud    0x2838:uw                             
(W)     add (1|M0)               r2.0<1>:d     r67.6<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2818:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r64.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$3.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r62.2<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L11440:
        join (8|M0)                          L11832                                
L11456:
(W)     add (1|M0)               r2.0<1>:d     r66.6<0;1,0>:d    7:w               {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     7:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r68.4<0;1,0>:d   {I@1}
(W)     mul (1|M0)               r67.7<1>:d    r5.7<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r67.7<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r67.7<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r123.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($2,$5)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r124.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r121:2  0x0            0x04001584           {A@1,$6} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.0) goto (8|M0)                          L11832                  L11832                
L11648:
(W)     mov (1|M0)               r3.0<1>:ud    0x283C:uw                             
(W)     add (1|M0)               r2.0<1>:d     r67.7<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x281C:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r64.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$7.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r62.2<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L11832:
        join (8|M0)                          L11848                                
L11848:
(W)     mov (8|M0)               r127.0<1>:f   r61.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L11872:
(W)     mov (16|M0)              null<1>:ud    0x4A683467:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA6A13C47:ud                             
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
