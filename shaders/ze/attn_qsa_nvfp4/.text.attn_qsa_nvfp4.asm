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
(W)     mov (8|M0)               r78.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (2|M0)               r79.0<1>:d    r78.6<1;1,0>:d                   {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.5<0;1,0>:d     0:w               {$2.dst}
(W)     mul (1|M0)               acc0.0<1>:ud  r79.1<0;1,0>:ud   r5.6<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r79.1<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn,$1.dst}
(W)     mov (1|M0)               r79.2<1>:d    r78.1<0;1,0>:d                  
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$0.dst}
(W)     shl (1|M0)               r9.2<1>:d     r3.0<0;1,0>:d     3:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.7<1>:d     r2.0<0;1,0>:d     13:w               {Compacted,I@2}
(W)     shl (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     3:w               {Compacted}
(W)     addc (1|M0)              r18.0<1>:ud   r5.7<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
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
(W)     add3 (1|M0)              r79.7<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r4.1<0>:ud       {I@4}
(W)     mach (1|M0)              r8.0<1>:ud    r11.0<0;1,0>:ud   0x408:ud              {AccWrEn}
(W)     add (1|M0)               r5.7<1>:d     r12.0<0;1,0>:d    r6.0<0;1,0>:d    {Compacted,I@4}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r13.0<1>:d    r5.7<0;1,0>:d     0x408:uw              {I@2}
(W)     addc (1|M0)              r80.0<1>:ud   r7.0<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r2.0<1>:d     r8.0<0;1,0>:d     r13.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r79.1<0;1,0>:d    r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r9.0<1>:d     r79.1<0;1,0>:d    r5.2<0;1,0>:d   
(W)     add3 (1|M0)              r79.3<1>:ud   r3.0<0;0>:ud      r2.0<0;0>:ud      r4.3<0>:ud       {I@3}
(W)     shl (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r9.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r81.0<1>:ud   r9.1<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r81.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r79.5<1>:ud   r10.0<0;0>:ud     r6.0<0;0>:ud      r5.1<0>:ud       {I@1}
(W)     mov (1|M0)               r12.1<2>:d    r79.5<0;1,0>:d                   {I@1}
(W)     send.ugm (1|M0)          r85      r12     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r5.7<1>:d     r85.0<0;1,0>:d    63:w               {Compacted,$3.dst}
(W)     shr (1|M0)               r18.1<1>:ud   r5.7<0;1,0>:ud    6:w               {I@1}
(~f1.0) goto (8|M0)                          L896                  L896                
L864:
(W)     mov (1|M0)               r79.4<1>:d    -1:w                              
        goto (8|M0)                          L896                  L1328                
L896:
        join (8|M0)                          L1328                                
L912:
(W)     add (1|M0)               r2.0<1>:d     r18.1<0;1,0>:d    r5.5<0;1,0>:d    {I@5}
(W)     add3 (1|M0)              r2.1<1>:d     r18.1<0;0>:d      r5.5<0;0>:d       -1:w              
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
(W)     cmp (1|M0)    (ge)f1.0   r16.0<1>:ud   r13.0<0;1,0>:ud   r5.5<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r79.4<1>:d    r8.0<0;0>:d       r7.0<0;0>:d       -r16.0<0>:d      {I@1}
L1328:
        join (8|M0)                          L1344                                
L1344:
(W)     mul (1|M0)               acc0.0<1>:d   r79.0<0;1,0>:d    r79.8<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r83.0<1>:d    r79.0<0;1,0>:d    r79.4<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               r3.0<1>:d     r79.2<0;1,0>:d    144:w               {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r83.0<0;1,0>:d    r79.4<0;1,0>:d   {Compacted,I@2}
(W)     addc (1|M0)              r82.0<1>:ud   r4.4<0;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     sel (1|M0)    (lt)f0.0   r79.4<1>:ud   r18.1<0;1,0>:ud   r2.0<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r86.0<1>:ud   r4.6<0;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r83.0<0;1,0>:ud   r79.4<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r84.0<1>:d    r1.0<1;1,0>:uw                  
(W)     add (1|M0)               r79.6<1>:ud   r6.0<0;1,0>:ud    r4.5<0;1,0>:ud   {I@5}
(W)     add (1|M0)               r4.4<1>:ud    r7.0<0;1,0>:ud    r4.7<0;1,0>:ud   {I@3}
(f0.1)  goto (8|M0)                          L1776                  L1776                
L1520:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.0) goto (8|M0)                          L1776                  L22176                
L1552:
(W)     shl (1|M0)               r2.0<1>:d     r79.2<0;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:d     256:w                              
        or (8|M0)                r8.0<1>:d     r2.0<0;1,0>:d     r84.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r14.0<1>:f    -inf:f                               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        mov (8|M0)               r15.0<1>:d    0:w                              
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r79.0<0;1,0>:d   {Compacted,I@2}
        mad (8|M0)               r9.0<1>:d     r3.0<0;0>:w       r8.0<1;0>:d       258:w               {I@1}
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r80.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r11.0<1>:ud   acc0.0<1;0>:ud    r79.3<0;0>:ud     r9.0<1>:ud       {I@3}
        mov (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r14:2   0x0            0x04001584           {A@1,$5} // wr:2+2, rd:0; store.ugm.d32x2.a64
        goto (8|M0)                          L1776                  L22176                
L1776:
        join (8|M0)                          L22176                                
L1792:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x200:uw             
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(~f1.1) goto (8|M0)                          L2400                  L2400                
L1840:
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     3:w              
        shr (8|M0)               r3.0<1>:ud    r84.0<1;1,0>:ud   3:w              
        and (8|M0)               r2.0<1>:w     r2.0<1;1,0>:w     56:w               {I@2}
        mov (8|M0)               r118.0<1>:f   r84.0<1;1,0>:f                   {Compacted}
        and (8|M0)               r122.0<1>:d   r3.0<1;1,0>:d     7:w               {Compacted,I@2}
        mov (8|M0)               r124.0<1>:d   r2.0<1;1,0>:uw                   {I@2}
L1920:
(W)     shl (1|M0)               r2.0<1>:d     r79.2<0;1,0>:d    9:w               {Compacted}
        and (8|M0)               r16.0<1>:d    r118.0<1;1,0>:d   448:w               {Compacted,F@1}
        or (8|M0)                r8.0<1>:d     r2.0<0;1,0>:d     r118.0<1;1,0>:d  {Compacted,I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r118.0<1;1,0>:ud  0x180:uw             
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r18.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        bfn.0xFE (8|M0)          r17.0<1>:ud   r16.0<1;0>:ud     r124.0<1;0>:ud    r122.0<1>:ud     {$6.src} // s0|s1|s2
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    4:w               {Compacted,I@2}
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r79.7<0;0>:ud     r8.0<1>:ud      
        mov (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$7.dst}
        send.slm (8|M0)          null     r17     r12:4   0x0            0x02003504           {$6} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f1.0) goto (8|M0)                          L2160                  L2160                
L2136:
        add (8|M0)               r118.0<1>:d   r118.0<1;1,0>:d   128:w               {Compacted}
(W)     jmpi                                 L1920                                
L2160:
        join (8|M0)                          L2400                                
L2176:
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.1) goto (8|M0)                          L2400                  L2400                
L2208:
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     2:w              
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
        send.slm (8|M0)          null     r6      r7:1    0x0            0x02000504           {A@3,$8} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r10:1   0x0            0x02000504           {A@2,$9} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r12:1   0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
L2400:
        join (8|M0)                          L22176                                
L2416:
(W)     mov (1|M0)               r79.28<2>:b   r78.8<0;1,0>:b                  
(W)     mul (1|M0)               r80.1<1>:d    r5.3<0;1,0>:d     144:w              
(W)     send.slm (1|M0)          r2       r78     null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                             
(W)     mov (2|M0)               r3.10<1>:ub   r78.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$11.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r4.7<1>:d     r79.28<0;1,0>:ub                
        mov (8|M0)               r103.0<1>:d   r4.0<1;1,0>:uw                  
        mov (8|M0)               r102.0<1>:ud  0x0:ud                             
        mov (8|M0)               r101.0<1>:ud  0x0:ud                             
        mov (8|M0)               r100.0<1>:ud  0x0:ud                             
        mov (8|M0)               r99.0<1>:ud   0x0:ud                             
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
L2736:
(W)     shl (1|M0)               r5.0<1>:d     r83.0<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r80.3<1>:d    r85.0<0;1,0>:d    -r5.0<0;1,0>:d   {Compacted,I@1}
(W)     sel (1|M0)    (lt)f0.0   r4.6<1>:ud    r80.3<0;1,0>:ud   0x40:uw              {I@1}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r4.6<0;1,0>:ud    r84.0<1;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L3016                  L3016                
L2800:
        add3 (8|M0)              r8.0<1>:d     r5.0<0;0>:d       r84.0<1;0>:d      1:w              
        sync.allrd                           ($6,$10)                
        shl (8|M0)               r12.0<1>:d    r84.0<1;1,0>:d    2:w               {Compacted,$5.src}
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        sync.allrd                           ($12,$13)                
        addc (8|M0)              r3.0<1>:ud    r81.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    10336:w              
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r79.5<0;0>:ud     r8.0<1>:ud       {I@4}
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@1,$14} // wr:2+0, rd:1; load.ugm.d32.a64
        send.slm (8|M0)          null     r12     r9:1    0x0            0x02000504           {$14} // wr:1+1, rd:0; store.slm.d32.a32
L3016:
        join (8|M0)                          L18368                                
L3032:
(W)     send.slm (1|M0)          r2       r78     null:0  0x0            0x0210001F           {$15} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$12.src}
(W)     mov (2|M0)               r3.10<1>:ub   r78.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$15.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$0} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r4.6<0;1,0>:ud    r4.7<0;1,0>:ud  
(W)     mov (1|M0)               r4.5<1>:f     -0.0:f                               {Compacted}
(~f0.1) goto (8|M0)                          L15696                  L15696                
L3168:
(W)     mov (1|M0)               r80.2<1>:d    r4.7<0;1,0>:d                   
L3184:
        sync.nop                             null                             {Compacted,$1.src}
(W)     shl (1|M0)               r2.0<1>:d     r80.2<0;1,0>:d    2:w               {Compacted,I@1}
        shl (8|M0)               r10.0<1>:w    r4.0<1;1,0>:w     4:w               {$9.src}
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     10336:w               {I@2}
        sync.nop                             null                             {Compacted,$10.src}
        mov (8|M0)               r11.0<1>:d    r10.0<1;1,0>:uw                  {I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
        mov (8|M0)               r20.0<1>:d    r4.0<1;1,0>:uw                  
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r80.2<0;1,0>:uw  {Compacted,$2.dst}
(W)     mach (1|M0)              r7.0<1>:d     r6.0<0;1,0>:d     r80.1<0;1,0>:d   {Compacted}
        shl (8|M0)               r6.0<1>:d     r20.0<1;1,0>:d    1:w               {Compacted,I@3}
(W)     addc (1|M0)              r8.0<1>:ud    r82.0<0;1,0>:ud   r7.0<0;1,0>:ud   {AccWrEn,I@2}
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   31:w              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$14.src}
        sync.allrd                           ($5,$6)                
        addc (8|M0)              r12.0<1>:ud   r8.0<0;1,0>:ud    r11.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r5.7<1>:ud    r9.0<0;1,0>:ud    r79.6<0;1,0>:ud  {I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r2.0<1>:ud    r8.0<0;1,0>:ud    0x80:ud              {AccWrEn}
        add (8|M0)               r14.1<2>:ud   r13.0<1;1,0>:ud   r5.7<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r2.0<0;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r2.1<1>:ud    r3.0<0;1,0>:ud    r5.7<0;1,0>:ud   {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r2.1<0;0>:ud      r20.0<1>:ud      {I@3}
        send.ugm (8|M0)          r16      r14     null:0  0x0            0x04403580           {A@2,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r22.1<2>:ud   r10.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r22.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          r11      r22     null:0  0x0            0x04100B80           {A@1,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
        shl (8|M0)               r15.0<1>:d    r16.0<1;1,0>:d    28:w               {Compacted,$3.dst}
        shl (8|M0)               r26.0<1>:d    r17.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r34.0<1>:d    r18.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r6.0<1>:ud    r11.0<2;1,0>:uw   8:w               {$4.dst}
        cmp (8|M0)    (gt)f0.1   null<1>:uw    r11.0<2;1,0>:uw   0x7FF:uw             
        shl (8|M0)               r9.0<1>:d     r6.0<1;1,0>:d     20:w               {Compacted,I@2}
        and (8|M0)               r8.0<1>:d     r11.0<2;1,0>:uw   255:w              
        mov (8|M0)               r7.0<1>:f     r6.0<1;1,0>:ud                   {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r6.0<1;1,0>:d     127:w               {Compacted}
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1006632960:d               {I@3}
        shl (8|M0)               r12.0<1>:d    r8.0<1;1,0>:d     20:w               {Compacted,I@3}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0x7:uw             
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.953125e-03:f               {Compacted,F@1}
(f0.1)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                    {I@3}
        mov (8|M0)               r3.0<1>:f     r8.0<1;1,0>:ud                   {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r8.0<1;1,0>:d     127:w              
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    1006632960:d               {I@3}
(~f0.0) sel (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     qnan(0x3FFFFF):f               {F@2}
        and (8|M0)    (eq)f0.0   r14.0<1>:d    r16.0<1;1,0>:d    7:w               {Compacted,F@1}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.953125e-03:f               {Compacted}
(f1.1)  mov (8|M0)               r3.0<1>:f     r12.0<1;1,0>:f                   {I@2}
        shr (8|M0)               r11.0<1>:ud   r16.0<1;1,0>:ud   4:w              
(~f1.0) sel (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     qnan(0x3FFFFF):f               {F@1}
        cmp (8|M0)    (gt)f1.0   r8.0<1>:ud    r14.0<1;1,0>:ud   0x1:uw              {A@1}
        and (8|M0)    (eq)f1.1   r22.0<1>:d    r11.0<1;1,0>:d    7:w               {I@2}
        shr (8|M0)               r7.0<1>:ud    r16.0<1;1,0>:ud   8:w              
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    28:w               {Compacted}
        add3 (8|M0)              acc2.0<1>:d   r14.0<1;0>:d      -r8.0<1;0>:d      0:w               {I@4}
        cmp (8|M0)    (gt)f0.1   r9.0<1>:ud    r22.0<1;1,0>:ud   0x1:uw              {I@4}
        shl (8|M0)               r12.0<1>:d    acc2.0<1;1,0>:d   22:w              
        and (8|M0)    (eq)f1.0   r14.0<1>:d    r7.0<1;1,0>:d     7:w               {I@5}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    1052770304:d               {I@2}
(f0.0)  mov (8|M0)               r12.0<1>:d    0:w                              
        add3 (8|M0)              acc2.0<1>:d   r22.0<1;0>:d      -r9.0<1;0>:d      0:w              
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r15.0<1;0>:ud     r4.5<0;0>:ud      r12.0<1>:ud      {I@2} // s0&s1|s2
        shr (8|M0)               r15.0<1>:ud   r16.0<1;1,0>:ud   12:w              
        shl (8|M0)               r13.0<1>:d    acc2.0<1;1,0>:d   22:w              
        and (8|M0)    (eq)f0.1   r22.0<1>:d    r15.0<1;1,0>:d    7:w               {I@2}
        cmp (8|M0)    (gt)f0.0   r8.0<1>:ud    r14.0<1;1,0>:ud   0x1:uw             
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1052770304:d               {I@3}
(f1.1)  mov (8|M0)               r13.0<1>:d    0:w                              
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r11.0<1;0>:ud     r4.5<0;0>:ud      r13.0<1>:ud      {I@2} // s0&s1|s2
        cmp (8|M0)    (gt)f1.1   r13.0<1>:ud   r22.0<1;1,0>:ud   0x1:uw             
        add3 (8|M0)              acc2.0<1>:d   r14.0<1;0>:d      -r8.0<1;0>:d      0:w              
        shr (8|M0)               r14.0<1>:ud   r16.0<1;1,0>:ud   16:w              
        shl (8|M0)               r12.0<1>:d    acc2.0<1;1,0>:d   22:w              
        add3 (8|M0)              acc2.0<1>:d   r22.0<1;0>:d      -r13.0<1;0>:d     0:w               {I@4}
        and (8|M0)    (eq)f0.0   r23.0<1>:d    r14.0<1;1,0>:d    7:w               {Compacted,I@3}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    1052770304:d               {I@3}
        shl (8|M0)               r20.0<1>:d    acc2.0<1;1,0>:d   22:w              
(f1.0)  mov (8|M0)               r12.0<1>:d    0:w                              
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r21.0<1>:f    acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        add (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    1052770304:d               {I@3}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r7.0<1;0>:ud      r4.5<0;0>:ud      r12.0<1>:ud      {I@3} // s0&s1|s2
        shr (8|M0)               r6.0<1>:ud    r16.0<1;1,0>:ud   20:w               {F@1}
(f0.1)  mov (8|M0)               r20.0<1>:d    0:w                              
        cmp (8|M0)    (gt)f1.0   r12.0<1>:ud   r23.0<1;1,0>:ud   0x1:uw             
        bfn.0xF8 (8|M0)          r20.0<1>:ud   r15.0<1;0>:ud     r4.5<0;0>:ud      r20.0<1>:ud      {I@2} // s0&s1|s2
        and (8|M0)    (eq)f1.1   r15.0<1>:d    r6.0<1;1,0>:d     7:w              
        shr (8|M0)               r22.0<1>:ud   r16.0<1;1,0>:ud   24:w              
        add3 (8|M0)              r13.0<1>:d    r23.0<1;0>:d      -r12.0<1;0>:d     0:w               {I@4}
        mul (8|M0)               r7.0<1>:f     acc1.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        and (8|M0)    (eq)f1.0   r23.0<1>:d    r22.0<1;1,0>:d    7:w               {I@2}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    22:w               {Compacted,I@2}
        cmp (8|M0)    (gt)f0.1   r9.0<1>:ud    r15.0<1;1,0>:ud   0x1:uw              {F@1}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    28:w               {Compacted}
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1052770304:d               {I@3}
(f0.0)  mov (8|M0)               r13.0<1>:d    0:w                              
        mul (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc1.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r14.0<1;0>:ud     r4.5<0;0>:ud      r13.0<1>:ud      {A@1} // s0&s1|s2
        add3 (8|M0)              r20.0<1>:d    r15.0<1;0>:d      -r9.0<1;0>:d      0:w               {F@1}
        cmp (8|M0)    (gt)f0.0   r13.0<1>:ud   r23.0<1;1,0>:ud   0x1:uw             
        shr (8|M0)               r14.0<1>:ud   r16.0<1;1,0>:ud   28:w              
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    22:w               {Compacted,I@3}
        and (8|M0)    (eq)f0.1   r14.0<1>:d    r14.0<1;1,0>:d    7:w               {I@2}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     28:w               {Compacted}
        add (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    1052770304:d               {I@3}
        add3 (8|M0)              r24.0<1>:d    r23.0<1;0>:d      -r13.0<1;0>:d     0:w              
(f1.1)  mov (8|M0)               r20.0<1>:d    0:w                              
        and (8|M0)    (eq)f0.0   r23.0<1>:d    r17.0<1;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    22:w               {Compacted,I@3}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r6.0<1;0>:ud      r4.5<0;0>:ud      r20.0<1>:ud      {I@3} // s0&s1|s2
        cmp (8|M0)    (gt)f1.1   r20.0<1>:ud   r14.0<1;1,0>:ud   0x1:uw             
        mul (8|M0)               r13.0<1>:f    acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted}
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    1052770304:d               {I@3}
        shr (8|M0)               r3.0<1>:ud    r17.0<1;1,0>:ud   4:w               {F@1}
(f1.0)  mov (8|M0)               r24.0<1>:d    0:w                              
        cmp (8|M0)    (gt)f1.0   r28.0<1>:ud   r23.0<1;1,0>:ud   0x1:uw             
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    28:w               {Compacted}
        add3 (8|M0)              r6.0<1>:d     r14.0<1;0>:d      -r20.0<1;0>:d     0:w               {I@6}
        and (8|M0)    (eq)f1.1   r27.0<1>:d    r3.0<1;1,0>:d     7:w               {I@5}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r22.0<1;0>:ud     r4.5<0;0>:ud      r24.0<1>:ud      {I@3} // s0&s1|s2
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     22:w               {Compacted,I@3}
        add3 (8|M0)              r20.0<1>:d    r23.0<1;0>:d      -r28.0<1;0>:d     0:w              
        mul (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,I@3}
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     1052770304:d               {I@2}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    22:w               {Compacted,I@2}
(f0.1)  mov (8|M0)               r6.0<1>:d     0:w                              
        cmp (8|M0)    (gt)f0.1   r9.0<1>:ud    r27.0<1;1,0>:ud   0x1:uw              {F@1}
        add (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    1052770304:d               {I@3}
(f0.0)  mov (8|M0)               r20.0<1>:d    0:w                              
        mul (8|M0)               r25.0<1>:f    acc1.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r26.0<1;0>:ud     r4.5<0;0>:ud      r20.0<1>:ud      {I@1} // s0&s1|s2
        add3 (8|M0)              r12.0<1>:d    r27.0<1;0>:d      -r9.0<1;0>:d      0:w               {F@1}
        shr (8|M0)               r26.0<1>:ud   r17.0<1;1,0>:ud   12:w              
        shr (8|M0)               r23.0<1>:ud   r17.0<1;1,0>:ud   8:w              
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted,I@3}
        and (8|M0)    (eq)f0.1   r27.0<1>:d    r26.0<1;1,0>:d    7:w               {I@3}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r16.0<1;0>:ud     r4.5<0;0>:ud      r6.0<1>:ud       // s0&s1|s2
        and (8|M0)    (eq)f1.0   r30.0<1>:d    r23.0<1;1,0>:d    7:w               {I@5}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    1052770304:d               {I@5}
(f1.1)  mov (8|M0)               r12.0<1>:d    0:w                              
        mul (8|M0)               acc2.0<1>:f   acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,I@4}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r3.0<1;0>:ud      r4.5<0;0>:ud      r12.0<1>:ud      {A@1} // s0&s1|s2
        cmp (8|M0)    (gt)f1.1   r12.0<1>:ud   r27.0<1;1,0>:ud   0x1:uw             
        cmp (8|M0)    (gt)f0.0   r20.0<1>:ud   r30.0<1;1,0>:ud   0x1:uw             
        shl (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r29.0<1>:f    acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,I@4}
        add3 (8|M0)              r28.0<1>:d    r27.0<1;0>:d      -r12.0<1;0>:d     0:w               {I@3}
        add3 (8|M0)              r24.0<1>:d    r30.0<1;0>:d      -r20.0<1;0>:d     0:w               {I@3}
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted,I@2}
        shr (8|M0)               r6.0<1>:ud    r17.0<1;1,0>:ud   20:w               {F@1}
        shr (8|M0)               r30.0<1>:ud   r17.0<1;1,0>:ud   16:w              
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    22:w               {Compacted,I@4}
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    1052770304:d               {I@4}
(f0.1)  mov (8|M0)               r28.0<1>:d    0:w                              
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    28:w               {Compacted}
        and (8|M0)    (eq)f0.0   r31.0<1>:d    r30.0<1;1,0>:d    7:w               {Compacted,I@5}
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    1052770304:d               {I@5}
        bfn.0xF8 (8|M0)          r28.0<1>:ud   r26.0<1;0>:ud     r4.5<0;0>:ud      r28.0<1>:ud      {I@4} // s0&s1|s2
(f1.0)  mov (8|M0)               r24.0<1>:d    0:w                              
        and (8|M0)    (eq)f1.1   r26.0<1>:d    r6.0<1;1,0>:d     7:w              
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r23.0<1;0>:ud     r4.5<0;0>:ud      r24.0<1>:ud      {I@2} // s0&s1|s2
        cmp (8|M0)    (gt)f1.0   r12.0<1>:ud   r31.0<1;1,0>:ud   0x1:uw             
        mul (8|M0)               r3.0<1>:f     acc1.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,I@2}
        cmp (8|M0)    (gt)f0.1   r9.0<1>:ud    r26.0<1;1,0>:ud   0x1:uw              {F@1}
        shr (8|M0)               r27.0<1>:ud   r17.0<1;1,0>:ud   24:w              
        mul (8|M0)               r23.0<1>:f    acc1.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r24.0<1>:d    r31.0<1;0>:d      -r12.0<1;0>:d     0:w               {I@3}
        add3 (8|M0)              r28.0<1>:d    r26.0<1;0>:d      -r9.0<1;0>:d      0:w               {A@1}
        shr (8|M0)               r26.0<1>:ud   r17.0<1;1,0>:ud   28:w              
        and (8|M0)    (eq)f1.0   r31.0<1>:d    r27.0<1;1,0>:d    7:w               {I@4}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    22:w               {Compacted,I@4}
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted,I@4}
        and (8|M0)    (eq)f0.1   r26.0<1>:d    r26.0<1;1,0>:d    7:w               {I@4}
        shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     28:w               {Compacted}
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    1052770304:d               {I@5}
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    1052770304:d               {I@5}
(f0.0)  mov (8|M0)               r24.0<1>:d    0:w                              
(f1.1)  mov (8|M0)               r28.0<1>:d    0:w                              
        mul (8|M0)               r20.0<1>:f    acc1.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r30.0<1;0>:ud     r4.5<0;0>:ud      r24.0<1>:ud      {A@1} // s0&s1|s2
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r6.0<1;0>:ud      r4.5<0;0>:ud      r28.0<1>:ud      {I@2} // s0&s1|s2
        cmp (8|M0)    (gt)f0.0   r24.0<1>:ud   r31.0<1;1,0>:ud   0x1:uw             
        cmp (8|M0)    (gt)f1.1   r28.0<1>:ud   r26.0<1;1,0>:ud   0x1:uw             
        shl (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r33.0<1>:f    acc1.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,I@4}
        add3 (8|M0)              r32.0<1>:d    r31.0<1;0>:d      -r24.0<1;0>:d     0:w               {I@3}
        add3 (8|M0)              r6.0<1>:d     r26.0<1;0>:d      -r28.0<1;0>:d     0:w               {I@3}
        and (8|M0)    (eq)f0.0   r31.0<1>:d    r18.0<1;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    22:w               {Compacted,I@3}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     22:w               {Compacted,I@3}
        mul (8|M0)               r24.0<1>:f    acc1.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        add (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    1052770304:d               {I@2}
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     1052770304:d               {I@2}
        shr (8|M0)               r14.0<1>:ud   r18.0<1;1,0>:ud   4:w               {F@1}
(f1.0)  mov (8|M0)               r32.0<1>:d    0:w                              
(f0.1)  mov (8|M0)               r6.0<1>:d     0:w                              
        cmp (8|M0)    (gt)f1.0   r36.0<1>:ud   r31.0<1;1,0>:ud   0x1:uw             
        and (8|M0)    (eq)f1.1   r35.0<1>:d    r14.0<1;1,0>:d    7:w               {I@4}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r17.0<1;0>:ud     r4.5<0;0>:ud      r6.0<1>:ud       {I@3} // s0&s1|s2
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r27.0<1;0>:ud     r4.5<0;0>:ud      r32.0<1>:ud      // s0&s1|s2
        mul (8|M0)               r27.0<1>:f    acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,A@1}
        add3 (8|M0)              r28.0<1>:d    r31.0<1;0>:d      -r36.0<1;0>:d     0:w              
        shr (8|M0)               r6.0<1>:ud    r18.0<1;1,0>:ud   8:w               {F@1}
        mul (8|M0)               r30.0<1>:f    acc1.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted,I@2}
        cmp (8|M0)    (gt)f0.1   r9.0<1>:ud    r35.0<1;1,0>:ud   0x1:uw              {F@1}
        and (8|M0)    (eq)f1.0   r31.0<1>:d    r6.0<1;1,0>:d     7:w               {I@3}
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    1052770304:d               {I@3}
(f0.0)  mov (8|M0)               r28.0<1>:d    0:w                              
        add3 (8|M0)              r12.0<1>:d    r35.0<1;0>:d      -r9.0<1;0>:d      0:w               {I@4}
        bfn.0xF8 (8|M0)          r26.0<1>:ud   r34.0<1;0>:ud     r4.5<0;0>:ud      r28.0<1>:ud      {I@2} // s0&s1|s2
        cmp (8|M0)    (gt)f0.0   r36.0<1>:ud   r31.0<1;1,0>:ud   0x1:uw             
        shr (8|M0)               r34.0<1>:ud   r18.0<1;1,0>:ud   12:w              
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted,I@4}
        and (8|M0)    (eq)f0.1   r35.0<1>:d    r34.0<1;1,0>:d    7:w               {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    28:w               {Compacted}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    1052770304:d               {I@3}
        add3 (8|M0)              r28.0<1>:d    r31.0<1;0>:d      -r36.0<1;0>:d     0:w              
(f1.1)  mov (8|M0)               r12.0<1>:d    0:w                              
        shr (8|M0)               r31.0<1>:ud   r18.0<1;1,0>:ud   16:w              
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r14.0<1;0>:ud     r4.5<0;0>:ud      r12.0<1>:ud      {I@2} // s0&s1|s2
        cmp (8|M0)    (gt)f1.1   r12.0<1>:ud   r35.0<1;1,0>:ud   0x1:uw             
        and (8|M0)    (eq)f0.0   r38.0<1>:d    r31.0<1;1,0>:d    7:w               {Compacted,I@3}
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     28:w               {Compacted}
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    1052770304:d               {I@2}
        add3 (8|M0)              r32.0<1>:d    r35.0<1;0>:d      -r12.0<1;0>:d     0:w              
(f1.0)  mov (8|M0)               r28.0<1>:d    0:w                              
        cmp (8|M0)    (gt)f1.0   r12.0<1>:ud   r38.0<1;1,0>:ud   0x1:uw             
        shr (8|M0)               r35.0<1>:ud   r18.0<1;1,0>:ud   24:w              
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r6.0<1;0>:ud      r4.5<0;0>:ud      r28.0<1>:ud      {I@3} // s0&s1|s2
        shl (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    28:w               {Compacted}
        add3 (8|M0)              r28.0<1>:d    r38.0<1;0>:d      -r12.0<1;0>:d     0:w               {I@4}
        and (8|M0)    (eq)f1.0   r38.0<1>:d    r35.0<1;1,0>:d    7:w               {I@4}
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted,I@2}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    22:w               {Compacted}
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    1052770304:d               {I@2}
(f0.0)  mov (8|M0)               r28.0<1>:d    0:w                              
        shl (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r36.0<1>:f    acc0.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r37.0<1>:f    acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        add (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    1052770304:d               {I@4}
        bfn.0xF8 (8|M0)          r26.0<1>:ud   r31.0<1;0>:ud     r4.5<0;0>:ud      r28.0<1>:ud      {A@2} // s0&s1|s2
        shr (8|M0)               r2.0<1>:ud    r18.0<1;1,0>:ud   20:w               {F@1}
(f0.1)  mov (8|M0)               r32.0<1>:d    0:w                              
        cmp (8|M0)    (gt)f0.0   r28.0<1>:ud   r38.0<1;1,0>:ud   0x1:uw             
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r34.0<1;0>:ud     r4.5<0;0>:ud      r32.0<1>:ud      {I@2} // s0&s1|s2
        and (8|M0)    (eq)f1.1   r34.0<1>:d    r2.0<1;1,0>:d     7:w              
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        add3 (8|M0)              r40.0<1>:d    r38.0<1;0>:d      -r28.0<1;0>:d     0:w               {I@3}
        shl (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    28:w               {Compacted}
        cmp (8|M0)    (gt)f0.1   r9.0<1>:ud    r34.0<1;1,0>:ud   0x1:uw              {A@1}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    22:w               {Compacted,I@3}
        shr (8|M0)               r31.0<1>:ud   r18.0<1;1,0>:ud   28:w              
        add (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    1052770304:d               {I@2}
(f1.0)  mov (8|M0)               r40.0<1>:d    0:w                              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted}
        and (8|M0)    (eq)f0.1   r31.0<1>:d    r31.0<1;1,0>:d    7:w               {I@3}
        add3 (8|M0)              r32.0<1>:d    r34.0<1;0>:d      -r9.0<1;0>:d      0:w               {F@1}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r35.0<1;0>:ud     r4.5<0;0>:ud      r40.0<1>:ud      {I@3} // s0&s1|s2
        and (8|M0)    (eq)f0.0   r35.0<1>:d    r19.0<1;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    22:w               {Compacted,I@3}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     28:w               {Compacted}
        add (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    1052770304:d               {I@2}
(f1.1)  mov (8|M0)               r32.0<1>:d    0:w                              
        cmp (8|M0)    (gt)f1.0   r40.0<1>:ud   r35.0<1;1,0>:ud   0x1:uw             
        cmp (8|M0)    (gt)f1.1   r41.0<1>:ud   r31.0<1;1,0>:ud   0x1:uw             
        mul (8|M0)               r28.0<1>:f    acc0.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        shr (8|M0)               r26.0<1>:ud   r19.0<1;1,0>:ud   4:w               {F@1}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r2.0<1;0>:ud      r4.5<0;0>:ud      r32.0<1>:ud      {I@4} // s0&s1|s2
        add3 (8|M0)              r32.0<1>:d    r31.0<1;0>:d      -r41.0<1;0>:d     0:w               {I@3}
        and (8|M0)    (eq)f1.1   r39.0<1>:d    r26.0<1;1,0>:d    7:w               {I@3}
        add3 (8|M0)              r41.0<1>:d    r35.0<1;0>:d      -r40.0<1;0>:d     0:w              
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    22:w               {Compacted,I@3}
        shl (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    22:w               {Compacted,I@2}
        shl (8|M0)               r38.0<1>:d    r19.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r44.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
        add (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    1052770304:d               {I@3}
        add (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    1052770304:d               {I@3}
(f0.1)  mov (8|M0)               r32.0<1>:d    0:w                              
(f0.0)  mov (8|M0)               r41.0<1>:d    0:w                              
        cmp (8|M0)    (gt)f0.1   r12.0<1>:ud   r39.0<1;1,0>:ud   0x1:uw              {F@1}
        bfn.0xF8 (8|M0)          r31.0<1>:ud   r38.0<1;0>:ud     r4.5<0;0>:ud      r41.0<1>:ud      {I@2} // s0&s1|s2
        shr (8|M0)               r38.0<1>:ud   r19.0<1;1,0>:ud   12:w              
        mul (8|M0)               r2.0<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        shr (8|M0)               r35.0<1>:ud   r19.0<1;1,0>:ud   8:w              
        add3 (8|M0)              r9.0<1>:d     r39.0<1;0>:d      -r12.0<1;0>:d     0:w               {A@1}
        and (8|M0)    (eq)f0.1   r39.0<1>:d    r38.0<1;1,0>:d    7:w               {I@3}
        and (8|M0)    (eq)f1.0   r42.0<1>:d    r35.0<1;1,0>:d    7:w               {I@3}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     22:w               {Compacted,I@3}
        shl (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    28:w               {Compacted}
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1052770304:d               {I@2}
(f1.1)  mov (8|M0)               r9.0<1>:d     0:w                              
        cmp (8|M0)    (gt)f1.1   r48.0<1>:ud   r39.0<1;1,0>:ud   0x1:uw             
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r18.0<1;0>:ud     r4.5<0;0>:ud      r32.0<1>:ud      // s0&s1|s2
        cmp (8|M0)    (gt)f0.0   r45.0<1>:ud   r42.0<1;1,0>:ud   0x1:uw             
        mul (8|M0)               r34.0<1>:f    acc0.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted,I@2}
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r26.0<1;0>:ud     r4.5<0;0>:ud      r9.0<1>:ud       {F@1} // s0&s1|s2
        add3 (8|M0)              r9.0<1>:d     r39.0<1;0>:d      -r48.0<1;0>:d     0:w              
        add3 (8|M0)              r40.0<1>:d    r42.0<1;0>:d      -r45.0<1;0>:d     0:w               {I@3}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     22:w               {Compacted,I@2}
        shr (8|M0)               r42.0<1>:ud   r19.0<1;1,0>:ud   16:w              
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    28:w               {Compacted}
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1052770304:d               {I@3}
        and (8|M0)    (eq)f0.0   r43.0<1>:d    r42.0<1;1,0>:d    7:w               {Compacted,I@3}
(f0.1)  mov (8|M0)               r9.0<1>:d     0:w                              
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    22:w               {Compacted}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r38.0<1;0>:ud     r4.5<0;0>:ud      r9.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               r38.0<1>:ud   r19.0<1;1,0>:ud   20:w              
        shl (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    28:w               {Compacted}
        add (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    1052770304:d               {I@4}
        and (8|M0)    (eq)f1.1   r39.0<1>:d    r38.0<1;1,0>:d    7:w               {I@3}
(f1.0)  mov (8|M0)               r40.0<1>:d    0:w                              
        cmp (8|M0)    (gt)f1.0   r48.0<1>:ud   r43.0<1;1,0>:ud   0x1:uw             
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r35.0<1;0>:ud     r4.5<0;0>:ud      r40.0<1>:ud      {I@2} // s0&s1|s2
        shl (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r26.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,I@2}
        add3 (8|M0)              r40.0<1>:d    r43.0<1;0>:d      -r48.0<1;0>:d     0:w              
        cmp (8|M0)    (gt)f0.1   r12.0<1>:ud   r39.0<1;1,0>:ud   0x1:uw              {F@1}
        shr (8|M0)               r43.0<1>:ud   r19.0<1;1,0>:ud   24:w              
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    22:w               {Compacted,I@3}
        and (8|M0)    (eq)f1.0   r46.0<1>:d    r43.0<1;1,0>:d    7:w               {I@2}
        mul (8|M0)               r35.0<1>:f    acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        add (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    1052770304:d               {I@2}
        add3 (8|M0)              r9.0<1>:d     r39.0<1;0>:d      -r12.0<1;0>:d     0:w               {F@1}
(f0.0)  mov (8|M0)               r40.0<1>:d    0:w                              
        shr (8|M0)               r39.0<1>:ud   r19.0<1;1,0>:ud   28:w              
        mul (8|M0)               r41.0<1>:f    acc0.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted}
        bfn.0xF8 (8|M0)          r31.0<1>:ud   r42.0<1;0>:ud     r4.5<0;0>:ud      r40.0<1>:ud      {A@1} // s0&s1|s2
        and (8|M0)    (eq)f0.1   r39.0<1>:d    r39.0<1;1,0>:d    7:w               {I@2}
        cmp (8|M0)    (gt)f0.0   r40.0<1>:ud   r46.0<1;1,0>:ud   0x1:uw             
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     22:w               {Compacted}
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    28:w               {Compacted}
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1052770304:d               {I@2}
(f1.1)  mov (8|M0)               r9.0<1>:d     0:w                              
        add3 (8|M0)              r48.0<1>:d    r46.0<1;0>:d      -r40.0<1;0>:d     0:w              
        cmp (8|M0)    (gt)f1.1   r49.0<1>:ud   r39.0<1;1,0>:ud   0x1:uw             
        shl (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    22:w               {Compacted,I@2}
        mul (8|M0)               r45.0<1>:f    acc0.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r43.0<1>:d    r43.0<1;1,0>:d    28:w               {Compacted}
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r38.0<1;0>:ud     r4.5<0;0>:ud      r9.0<1>:ud       {F@1} // s0&s1|s2
        add (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    1052770304:d               {I@3}
        add3 (8|M0)              r9.0<1>:d     r39.0<1;0>:d      -r49.0<1;0>:d     0:w              
(f1.0)  mov (8|M0)               r48.0<1>:d    0:w                              
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     22:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r43.0<1;0>:ud     r4.5<0;0>:ud      r48.0<1>:ud      {I@2} // s0&s1|s2
        shl (8|M0)               r43.0<1>:d    r103.0<1;1,0>:d   4:w               {Compacted}
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1052770304:d               {I@3}
        send.slm (8|M0)          r58      r43     null:0  0x0            0x02403500           {A@2,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
(f0.1)  mov (8|M0)               r9.0<1>:d     0:w                              
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    1024:w               {Compacted}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r19.0<1;0>:ud     r4.5<0;0>:ud      r9.0<1>:ud       {I@2} // s0&s1|s2
        add (8|M0)               r19.0<1>:d    r43.0<1;1,0>:d    2048:w              
        send.slm (8|M0)          r62      r16     null:0  0x0            0x02403500           {A@3,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r66      r19     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r46.0<1>:f    acc3.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    3072:w               {$11.src}
        mad (8|M0)               r39.0<1>:f    r46.0<1;0>:f      r7.0<1;0>:f       r60.0<1>:f       {Compacted,F@1}
        mul (8|M0)               r38.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r47.0<1>:f    r39.0<1;0>:f      r21.0<1;0>:f      r59.0<1>:f       {Compacted,F@2}
        mul (8|M0)               r17.0<1>:f    acc3.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r39.0<1>:f    acc3.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               r48.0<1>:f    r47.0<1;0>:f      r8.0<1;0>:f       r58.0<1>:f       {Compacted,F@3}
        send.slm (8|M0)          r58      r16     null:0  0x0            0x02403500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r12.0<1>:f    r17.0<1;0>:f      r7.0<1;0>:f       r64.0<1>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r39.0<1;0>:f      r7.0<1;0>:f       r68.0<1>:f       {Compacted}
        mul (8|M0)               r42.0<1>:f    acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        add (8|M0)               r19.0<1>:d    r43.0<1;1,0>:d    4096:w              
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    5120:w               {$2.src}
        mad (8|M0)               r9.0<1>:f     r12.0<1;0>:f      r21.0<1;0>:f      r63.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r47.0<1>:f    r46.0<1;0>:f      r21.0<1;0>:f      r67.0<1>:f       {Compacted,F@3}
        mul (8|M0)               r40.0<1>:f    acc0.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r31.0<1>:f    r47.0<1;0>:f      r8.0<1;0>:f       r66.0<1>:f       {Compacted,F@3}
        send.slm (8|M0)          r66      r16     null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r10.0<1>:f    r9.0<1;0>:f       r8.0<1;0>:f       r62.0<1>:f       {Compacted}
        send.slm (8|M0)          r62      r19     null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r12.0<1>:f    acc3.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               r9.0<1>:f     r12.0<1;0>:f      r7.0<1;0>:f       r60.0<1>:f       {Compacted,F@2}
        add (8|M0)               r19.0<1>:d    r43.0<1;1,0>:d    6144:w               {$4.src}
        mad (8|M0)               r10.0<1>:f    r9.0<1;0>:f       r21.0<1;0>:f      r59.0<1>:f       {Compacted,F@1}
        mul (8|M0)               r9.0<1>:f     acc3.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r39.0<1>:f    acc3.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               r17.0<1>:f    r10.0<1;0>:f      r8.0<1;0>:f       r58.0<1>:f       {Compacted,F@3}
        send.slm (8|M0)          r58      r19     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r46.0<1>:f    r39.0<1;0>:f      r7.0<1;0>:f       r64.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r9.0<1;0>:f       r7.0<1;0>:f       r68.0<1>:f       {Compacted}
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    7168:w              
        add (8|M0)               r19.0<1>:d    r43.0<1;1,0>:d    128:w               {Compacted,$7.src}
        mad (8|M0)               r47.0<1>:f    r46.0<1;0>:f      r21.0<1;0>:f      r63.0<1>:f       {Compacted,F@2}
        mad (8|M0)               r12.0<1>:f    r10.0<1;0>:f      r21.0<1;0>:f      r67.0<1>:f       {Compacted,F@2}
        add (8|M0)               r49.0<1>:f    r48.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r32.0<1>:f    r31.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r48.0<1>:f    r17.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               r31.0<1>:f    r47.0<1;0>:f      r8.0<1;0>:f       r62.0<1>:f       {Compacted,F@5}
        send.slm (8|M0)          r62      r16     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r17.0<1>:f    r12.0<1;0>:f      r8.0<1;0>:f       r66.0<1>:f       {Compacted}
        send.slm (8|M0)          r66      r19     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r39.0<1>:f    acc3.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r50.0<1>:f    r31.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               r46.0<1>:f    r39.0<1;0>:f      r7.0<1;0>:f       r60.0<1>:f       {Compacted,F@2}
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    2176:w               {$11.src}
        mad (8|M0)               r31.0<1>:f    r46.0<1;0>:f      r21.0<1;0>:f      r59.0<1>:f       {Compacted,F@1}
        mul (8|M0)               r9.0<1>:f     acc3.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r39.0<1>:f    acc2.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    1152:w               {Compacted}
        mad (8|M0)               acc3.0<1>:f   r31.0<1;0>:f      r8.0<1;0>:f       r58.0<1>:f       {Compacted,F@3}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r70      r11     null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r46.0<1>:f    r39.0<1;0>:f      r15.0<1;0>:f      r68.0<1>:f       {Compacted,F@2}
        add (8|M0)               r53.0<1>:f    acc3.0<1;1,0>:f   0.0:f               {Compacted}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    3200:w               {$2.src}
        mad (8|M0)               acc3.0<1>:f   r46.0<1;0>:f      r25.0<1;0>:f      r67.0<1>:f       {Compacted,F@2}
        mad (8|M0)               r10.0<1>:f    r9.0<1;0>:f       r7.0<1;0>:f       r64.0<1>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    acc3.0<1;0>:f     r13.0<1;0>:f      r66.0<1>:f      
        send.slm (8|M0)          r66      r11     null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r21.0<1;0>:f      r63.0<1>:f       {Compacted}
        mul (8|M0)               r9.0<1>:f     acc2.0<1;1,0>:f   r73.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r51.0<1>:f    r17.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               r17.0<1>:f    acc3.0<1;0>:f     r8.0<1;0>:f       r62.0<1>:f      
        send.slm (8|M0)          r62      r16     null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r15.0<1;0>:f      r72.0<1>:f       {Compacted}
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    4224:w               {$4.src}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r25.0<1;0>:f      r71.0<1>:f      
        mul (8|M0)               r8.0<1>:f     acc2.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r13.0<1;0>:f      r70.0<1>:f      
        send.slm (8|M0)          r70      r16     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r9.0<1>:f     r8.0<1;0>:f       r15.0<1;0>:f      r68.0<1>:f       {Compacted}
        add (8|M0)               r12.0<1>:f    r18.0<1;1,0>:f    acc3.0<1;1,0>:f 
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    6272:w               {$7.src}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r25.0<1;0>:f      r67.0<1>:f       {Compacted,F@2}
        add (8|M0)               r54.0<1>:f    r17.0<1;1,0>:f    0.0:f               {Compacted}
        mul (8|M0)               r17.0<1>:f    acc2.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               r10.0<1>:f    acc3.0<1;0>:f     r13.0<1;0>:f      r66.0<1>:f      
        send.slm (8|M0)          r66      r16     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   r17.0<1;0>:f      r15.0<1;0>:f      r64.0<1>:f       {Compacted}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    5248:w              
        mul (8|M0)               r17.0<1>:f    acc2.0<1;1,0>:f   r73.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r25.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               r55.0<1>:f    r49.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r19.0<1>:f    r17.0<1;0>:f      r15.0<1;0>:f      r72.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r31.0<1>:f    acc3.0<1;0>:f     r13.0<1;0>:f      r62.0<1>:f      
        send.slm (8|M0)          r62      r11     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    256:w               {Compacted,$11.src}
        mul (8|M0)               acc3.0<1>:f   acc2.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               r21.0<1>:f    r19.0<1;0>:f      r25.0<1;0>:f      r71.0<1>:f       {Compacted}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    7296:w               {$15.src}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r58      r16     null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r39.0<1>:f    r32.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               r31.0<1>:f    r21.0<1;0>:f      r13.0<1;0>:f      r70.0<1>:f       {Compacted,F@3}
        send.slm (8|M0)          r70      r11     null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r25.0<1;0>:f      r67.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    1280:w               {Compacted,$3.src}
        mul (8|M0)               r8.0<1>:f     acc2.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               r32.0<1>:f    r50.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r31.0<1>:f    acc3.0<1;0>:f     r13.0<1;0>:f      r66.0<1>:f      
        send.slm (8|M0)          r66      r11     null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   r8.0<1;0>:f       r15.0<1;0>:f      r64.0<1>:f       {Compacted}
        mul (8|M0)               r17.0<1>:f    r23.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r8.0<1>:f     acc2.0<1;1,0>:f   r73.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r25.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               r18.0<1>:f    r48.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   r17.0<1;0>:f      r3.0<1;0>:f       r60.0<1>:f       {Compacted,F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r13.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               r9.0<1>:f     r8.0<1;0>:f       r15.0<1;0>:f      r72.0<1>:f       {Compacted,F@5}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    3328:w               {$4.src}
        mad (8|M0)               r21.0<1>:f    acc2.0<1;0>:f     r29.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               r46.0<1>:f    r51.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mul (8|M0)               acc3.0<1>:f   r23.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               r15.0<1>:d    r43.0<1;1,0>:d    2304:w               {F@4}
        mad (8|M0)               acc2.0<1>:f   r9.0<1;0>:f       r25.0<1;0>:f      r71.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r74      r15     null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r47.0<1>:f    r53.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r3.0<1;0>:f       r68.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r13.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               r31.0<1>:f    r21.0<1;0>:f      r20.0<1;0>:f      r58.0<1>:f       {Compacted,F@7}
        send.slm (8|M0)          r58      r11     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r15.0<1>:d    r43.0<1;1,0>:d    4352:w               {$7.src}
        add (8|M0)               r48.0<1>:f    r54.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r67.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r23.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               r10.0<1>:f    acc3.0<1;0>:f     r20.0<1;0>:f      r66.0<1>:f      
        send.slm (8|M0)          r66      r15     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r23.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r3.0<1;0>:f       r76.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r3.0<1;0>:f       r60.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    5376:w              
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r59.0<1>:f      
        mul (8|M0)               r16.0<1>:f    r23.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               r13.0<1>:f    r12.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
        send.slm (8|M0)          r74      r11     null:0  0x0            0x02403500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r10.0<1>:f    acc3.0<1;0>:f     r20.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   r16.0<1;0>:f      r3.0<1;0>:f       r68.0<1>:f       {Compacted}
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    6400:w              
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    7424:w               {$2.src}
        send.slm (8|M0)          r58      r9      null:0  0x0            0x02403500           {A@2,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r67.0<1>:f      
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    384:w               {Compacted,$3.src}
        add (8|M0)               r49.0<1>:f    r55.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r54      r9      null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r22.0<1>:f    r39.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               r21.0<1>:f    acc3.0<1;0>:f     r20.0<1;0>:f      r66.0<1>:f      
        send.slm (8|M0)          r66      r11     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc2.0<1>:f   r23.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r12.0<1>:f    r18.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r3.0<1;0>:f       r76.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r23.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r25.0<1>:f    r32.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r3.0<1;0>:f       r60.0<1>:f      
        mul (8|M0)               r21.0<1>:f    r23.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r10.0<1>:f    r27.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               r18.0<1>:f    r21.0<1;0>:f      r3.0<1;0>:f       r68.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r15.0<1>:f    r10.0<1;0>:f      r30.0<1;0>:f      r56.0<1>:f       {Compacted,F@4}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    1408:w               {Compacted}
        add (8|M0)               r8.0<1>:f     r46.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r18.0<1;0>:f      r29.0<1;0>:f      r67.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r16.0<1>:f    r15.0<1;0>:f      r33.0<1;0>:f      r55.0<1>:f       {Compacted,F@4}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r62      r11     null:0  0x0            0x02403500           {$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r19.0<1>:f    r47.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r66.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    3456:w               {$11.src}
        mad (8|M0)               acc3.0<1>:f   r16.0<1;0>:f      r24.0<1;0>:f      r54.0<1>:f       {Compacted,F@3}
        add (8|M0)               r32.0<1>:f    r48.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               r39.0<1>:f    r49.0<1;1,0>:f    acc3.0<1;1,0>:f 
        send.slm (8|M0)          r46      r11     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    2432:w              
        mul (8|M0)               acc3.0<1>:f   r27.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r70      r9      null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    4480:w               {$2.src}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r64.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r54      r9      null:0  0x0            0x02403500           {$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r63.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r48.0<1>:f      
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    6528:w               {$3.src}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r24.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r47.0<1>:f      
        mul (8|M0)               r10.0<1>:f    r27.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r21.0<1>:f    r13.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r24.0<1;0>:f      r46.0<1>:f      
        send.slm (8|M0)          r46      r9      null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    5504:w              
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r30.0<1;0>:f      r72.0<1>:f       {Compacted}
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r62      r11     null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r56.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    7552:w               {$7.src}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r24.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r55.0<1>:f      
        mul (8|M0)               r10.0<1>:f    r27.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               r23.0<1>:f    r22.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r54.0<1>:f      
        send.slm (8|M0)          r54      r11     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r30.0<1;0>:f      r48.0<1>:f       {Compacted}
        mul (8|M0)               r3.0<1>:f     r27.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r22.0<1>:f    r25.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    1536:w               {Compacted,$11.src}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r47.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r3.0<1;0>:f       r30.0<1;0>:f      r64.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r15.0<1>:f    acc3.0<1;0>:f     r24.0<1;0>:f      r46.0<1>:f      
        send.slm (8|M0)          r46      r11     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r20.0<1>:f    r12.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r27.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    512:w               {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r62.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r58      r9      null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r18.0<1>:f    r8.0<1;1,0>:f     acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r55.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   acc1.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    2560:w               {$2.src}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r24.0<1;0>:f      r54.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    3584:w              
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r48.0<1>:f      
        add (8|M0)               r13.0<1>:f    r32.0<1;1,0>:f    acc3.0<1;1,0>:f 
        send.slm (8|M0)          r30      r9      null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r54      r11     null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r37.0<1;0>:f      r47.0<1>:f      
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    4608:w               {$3.src}
        mul (8|M0)               acc3.0<1>:f   acc1.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r12.0<1>:f    acc2.0<1;0>:f     r36.0<1;0>:f      r46.0<1>:f      
        send.slm (8|M0)          r46      r9      null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r6.0<1;0>:f       r60.0<1>:f      
        add (8|M0)               r25.0<1>:f    r19.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    acc1.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r37.0<1;0>:f      r59.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   acc1.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               r17.0<1>:f    acc3.0<1;0>:f     r36.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r6.0<1;0>:f       r32.0<1>:f       {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r56.0<1>:f      
        mul (8|M0)               r10.0<1>:f    acc1.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r37.0<1;0>:f      r31.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    5632:w              
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    6656:w              
        add (8|M0)               r19.0<1>:f    r39.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r37.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r36.0<1;0>:f      r30.0<1>:f      
        mad (8|M0)               r16.0<1>:f    r10.0<1;0>:f      r6.0<1;0>:f       r48.0<1>:f       {Compacted,F@5}
        send.slm (8|M0)          r30      r11     null:0  0x0            0x02403500           {A@2,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r24.0<1>:f    r21.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        add (8|M0)               r27.0<1>:f    r23.0<1;1,0>:f    acc3.0<1;1,0>:f 
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    7680:w               {$11.src}
        mad (8|M0)               r12.0<1>:f    acc2.0<1;0>:f     r36.0<1;0>:f      r54.0<1>:f      
        send.slm (8|M0)          r54      r9      null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   r16.0<1;0>:f      r37.0<1;0>:f      r47.0<1>:f       {Compacted}
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    640:w               {Compacted,$15.src}
        mad (8|M0)               r15.0<1>:f    acc3.0<1;0>:f     r36.0<1;0>:f      r46.0<1>:f      
        send.slm (8|M0)          r46      r11     null:0  0x0            0x02403500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r58      r9      null:0  0x0            0x02403500           {$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    2688:w               {$3.src}
        mul (8|M0)               acc2.0<1>:f   acc1.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               acc3.0<1>:f   acc1.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r66      r9      null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r32.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r6.0<1;0>:f       r56.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r23.0<1>:f    r22.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    1664:w               {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r37.0<1;0>:f      r31.0<1>:f      
        mul (8|M0)               r10.0<1>:f    r34.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r37.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r6.0<1;0>:f       r48.0<1>:f      
        add (8|M0)               r21.0<1>:f    r20.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r17.0<1>:f    acc3.0<1;0>:f     r36.0<1;0>:f      r54.0<1>:f      
        send.slm (8|M0)          r54      r11     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r36.0<1;0>:f      r30.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r2.0<1;0>:f       r60.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r37.0<1;0>:f      r47.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    3712:w               {$7.src}
        add (8|M0)               r20.0<1>:f    r18.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r34.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r44.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r36.0<1;0>:f      r46.0<1>:f      
        add (8|M0)               r22.0<1>:f    r25.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        add (8|M0)               r18.0<1>:f    r13.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               r17.0<1>:f    acc3.0<1;0>:f     r28.0<1;0>:f      r58.0<1>:f      
        send.slm (8|M0)          r58      r11     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r2.0<1;0>:f       r68.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    5760:w               {$11.src}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r67.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r34.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               r15.0<1>:f    acc2.0<1;0>:f     r28.0<1;0>:f      r66.0<1>:f      
        send.slm (8|M0)          r66      r11     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r2.0<1;0>:f       r56.0<1>:f      
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    4736:w              
        mul (8|M0)               acc2.0<1>:f   r34.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r44.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r2.0<1;0>:f       r60.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r54.0<1>:f      
        send.slm (8|M0)          r54      r9      null:0  0x0            0x02403500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    6784:w               {$2.src}
        mul (8|M0)               acc3.0<1>:f   r34.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               r12.0<1>:f    r24.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r58.0<1>:f      
        send.slm (8|M0)          r58      r9      null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r2.0<1;0>:f       r68.0<1>:f      
        add (8|M0)               r25.0<1>:f    r19.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    768:w               {Compacted,$3.src}
        add (8|M0)               r17.0<1>:f    r21.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r44.0<1;0>:f      r67.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r34.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r3.0<1>:f     acc3.0<1;0>:f     r28.0<1;0>:f      r66.0<1>:f      
        send.slm (8|M0)          r66      r9      null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r2.0<1;0>:f       r56.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    7808:w              
        mul (8|M0)               acc1.0<1>:f   r34.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r55.0<1>:f      
        add (8|M0)               r16.0<1>:f    r27.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r2.0<1;0>:f       r60.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r54.0<1>:f      
        send.slm (8|M0)          r54      r11     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r44.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    1792:w               {Compacted,$7.src}
        add (8|M0)               r19.0<1>:f    r23.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r26.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r58.0<1>:f      
        send.slm (8|M0)          r58      r11     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:f      r67.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    3840:w               {$11.src}
        mul (8|M0)               acc2.0<1>:f   r34.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r23.0<1>:f    r22.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               r15.0<1>:f    acc3.0<1;0>:f     r41.0<1;0>:f      r66.0<1>:f      
        send.slm (8|M0)          r66      r11     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r2.0<1;0>:f       r56.0<1>:f      
        add (8|M0)               r21.0<1>:f    r20.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc1.0<1>:f   r35.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r55.0<1>:f      
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    2816:w              
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r60.0<1>:f      
        send.slm (8|M0)          r54      r9      null:0  0x0            0x02403500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r45.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    4864:w               {$2.src}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r26.0<1;0>:f      r68.0<1>:f      
        send.slm (8|M0)          r58      r9      null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r20.0<1>:f    r18.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    6912:w               {$3.src}
        add (8|M0)               r8.0<1>:f     r12.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:f      r67.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r35.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r2.0<1>:f     acc3.0<1;0>:f     r41.0<1;0>:f      r66.0<1>:f      
        send.slm (8|M0)          r66      r9      null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r56.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r35.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    5888:w              
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r45.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r60.0<1>:f      
        add (8|M0)               r22.0<1>:f    r25.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r54.0<1>:f      
        send.slm (8|M0)          r54      r11     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r45.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    7936:w               {$7.src}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r26.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r41.0<1;0>:f      r58.0<1>:f      
        send.slm (8|M0)          r58      r11     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:f      r67.0<1>:f      
        add (8|M0)               r18.0<1>:f    r16.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r15.0<1>:f    r19.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r41.0<1;0>:f      r66.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r35.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    896:w               {Compacted}
        add (8|M0)               r19.0<1>:f    r23.0<1;1,0>:f    acc3.0<1;1,0>:f 
        add (8|M0)               r23.0<1>:d    r43.0<1;1,0>:d    1920:w               {Compacted,F@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r56.0<1>:f      
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r30      r9      null:0  0x0            0x02403500           {$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$11.dst}
        send.slm (8|M0)          r34      r23     null:0  0x0            0x02403500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r3.0<1>:f     r17.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r45.0<1;0>:f      r55.0<1>:f      
        cmp (8|M0)    (eq)f1.1   null<1>:w     r4.0<1;1,0>:w     0:w              
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r41.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r26.0<1;0>:f      r60.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r42.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               r17.0<1>:f    r21.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r42.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r41.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r32.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r36.0<1>:f      
        add (8|M0)               r21.0<1>:f    r20.0<1;1,0>:f    acc3.0<1;1,0>:f 
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    2944:w              
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r31.0<1>:f      
        send.slm (8|M0)          r26      r16     null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r35.0<1>:f      
        add (8|M0)               r20.0<1>:d    r43.0<1;1,0>:d    3968:w               {F@3}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    4992:w              
        mad (8|M0)               r14.0<1>:f    acc1.0<1;0>:f     r40.0<1;0>:f      r30.0<1>:f      
        send.slm (8|M0)          r30      r20     null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r34.0<1>:f      
        send.slm (8|M0)          r34      r11     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r42.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    6016:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r38.0<1;0>:f      r28.0<1>:f      
        add (8|M0)               r115.0<1>:f   r8.0<1;1,0>:f     acc2.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r42.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r27.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r42.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r32.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r36.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r40.0<1;0>:f      r26.0<1>:f      
        send.slm (8|M0)          r26      r16     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r31.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r35.0<1>:f      
        add (8|M0)               r114.0<1>:f   r18.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r30.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r34.0<1>:f      
        add (8|M0)               r113.0<1>:f   r3.0<1;1,0>:f     acc2.0<1;1,0>:f 
        add (8|M0)               r116.0<1>:f   r15.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r8.0<1>:d     r43.0<1;1,0>:d    7040:w              
        add (8|M0)               r13.0<1>:d    r43.0<1;1,0>:d    8064:w              
        send.slm (8|M0)          r30      r8      null:0  0x0            0x02403500           {A@2,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r34      r13     null:0  0x0            0x02403500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc1.0<1>:f   r42.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r28.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r27.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r42.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r26.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r42.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$2.dst}
(W)     mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted}
        add (8|M0)               r3.0<1>:f     r22.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r32.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r38.0<1;0>:f      r36.0<1>:f      
(W)     mov (4|M0)               r8.0<1>:ud    r3.4<1;1,0>:ud                   {F@3}
        add (8|M0)               r112.0<1>:f   r17.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r31.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r35.0<1>:f      
(W)     add (4|M0)               r9.0<1>:f     r3.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r30.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r34.0<1>:f      
(W)     add (1|M0)               r9.4<1>:f     r9.0<0;1,0>:f     r9.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r9.5<1>:f     r9.1<0;1,0>:f     r9.3<0;1,0>:f   
        add (8|M0)               r111.0<1>:f   r19.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r110.0<1>:f   r21.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     add (1|M0)               r5.0<1>:f     r9.4<0;1,0>:f     r9.5<0;1,0>:f    {F@3}
(~f1.1) goto (8|M0)                          L14208                  L14208                
L14152:
(W)     shl (1|M0)               r2.1<1>:d     r80.2<0;1,0>:d    5:w              
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8192:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
L14208:
        join (8|M0)                          L15696                                
L14224:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$3.src}
        mov (8|M0)               r2.0<1>:ud    r115.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14408                  L14408                
L14352:
(W)     shl (1|M0)               r2.1<1>:d     r80.2<0;1,0>:d    5:w              
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8196:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L14408:
        join (8|M0)                          L15696                                
L14424:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$4.src}
        mov (8|M0)               r2.0<1>:ud    r114.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14608                  L14608                
L14552:
(W)     shl (1|M0)               r2.1<1>:d     r80.2<0;1,0>:d    5:w              
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8200:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L14608:
        join (8|M0)                          L15696                                
L14624:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$7.src}
        mov (8|M0)               r2.0<1>:ud    r113.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14808                  L14808                
L14752:
(W)     shl (1|M0)               r2.1<1>:d     r80.2<0;1,0>:d    5:w              
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8204:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L14808:
        join (8|M0)                          L15696                                
L14824:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$11.src}
        mov (8|M0)               r2.0<1>:ud    r116.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15008                  L15008                
L14952:
(W)     shl (1|M0)               r2.1<1>:d     r80.2<0;1,0>:d    5:w              
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8208:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
L15008:
        join (8|M0)                          L15696                                
L15024:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$15.src}
        mov (8|M0)               r2.0<1>:ud    r112.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15208                  L15208                
L15152:
(W)     shl (1|M0)               r2.1<1>:d     r80.2<0;1,0>:d    5:w              
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8212:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L15208:
        join (8|M0)                          L15696                                
L15224:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$2.src}
        mov (8|M0)               r2.0<1>:ud    r111.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15408                  L15408                
L15352:
(W)     shl (1|M0)               r2.1<1>:d     r80.2<0;1,0>:d    5:w              
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8216:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L15408:
        join (8|M0)                          L15696                                
L15424:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$5.src}
        mov (8|M0)               r2.0<1>:ud    r110.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15608                  L15608                
L15552:
(W)     shl (1|M0)               r2.1<1>:d     r80.2<0;1,0>:d    5:w              
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8220:w               {I@1}
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
L15608:
        join (8|M0)                          L15696                                
L15624:
(W)     add (1|M0)               r5.0<1>:d     r80.2<0;1,0>:d    16:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L15696                  L15696                
L15664:
(W)     mov (1|M0)               r80.2<1>:d    r5.0<0;1,0>:d                   
(W)     jmpi                                 L3184                                
L15696:
        join (8|M0)                          L18368                                
L15712:
        sync.allrd                           ($1,$2,$3,$4,$5,$7,$11,$15)                
(W)     send.slm (1|M0)          r2       r78     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$0.src}
(W)     mov (2|M0)               r3.10<1>:ub   r78.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (lt)f1.0   null<1>:uw    r79.28<0;1,0>:ub  0x8:uw             
(~f1.0) goto (8|M0)                          L16944                  L16944                
L15848:
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r80.3<0;1,0>:ud   r103.0<1;1,0>:ud
(f0.0)  goto (8|M0)                          L15904                  L15904                
L15880:
        mov (8|M0)               r109.0<1>:f   -inf:f                               {Compacted}
        goto (8|M0)                          L15904                  L16096                
L15904:
        join (8|M0)                          L16096                                
L15920:
        mov (8|M0)               r104.0<1>:d   r103.0<1;1,0>:d                 
        mov (8|M0)               r109.0<1>:f   -inf:f                               {Compacted}
L15944:
        shl (8|M0)               r2.0<1>:d     r104.0<1;1,0>:d   5:w               {Compacted,I@1}
(W)     shl (1|M0)               r3.0<1>:d     r4.7<0;1,0>:d     2:w               {Compacted,$8.src}
        add (8|M0)               r106.0<1>:d   r104.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r3.0<0;1,0>:d    {I@2}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r106.0<1;1,0>:ud  r4.6<0;1,0>:ud   {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        send.slm (8|M0)          r6       r2      null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$9.dst}
        sel (8|M0)    (ge)f0.0   r109.0<1>:f   r109.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@1}
(~f0.1) goto (8|M0)                          L16096                  L16096                
L16064:
        mov (8|M0)               r104.0<1>:d   r106.0<1;1,0>:d                 
(W)     jmpi                                 L15944                                
L16096:
        join (8|M0)                          L16944                                
L16112:
(W)     shl (1|M0)               r2.0<2>:b     r78.8<0;1,0>:b    2:w              
(W)     mov (8|M0)               r3.0<1>:f     -inf:f                               {Compacted,$8.src}
        mov (8|M0)               r3.0<1>:f     r109.0<1;1,0>:f                  {Compacted,F@2}
(W)     mov (1|M0)               r80.2<1>:d    r2.0<0;1,0>:ub                   {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
        sync.allrd                           ($5,$6,$10,$14)                
(W)     or (1|M0)                r12.0<1>:d    r80.2<0;1,0>:d    10240:w               {I@2}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r3.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r11      r12     null:0  0x0            0x02108500           {$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.0<1>:f     r11.0<0;1,0>:f    r5.7<0;1,0>:f    {F@1}
(f0.0)  goto (8|M0)                          L16368                  L16368                
L16344:
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L16368                  L16632                
L16368:
        join (8|M0)                          L16632                                
L16384:
        mov (8|M0)               r105.0<1>:d   r103.0<1;1,0>:d                 
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
L16408:
        sync.nop                             null                             {Compacted,$12.src}
        shl (8|M0)               r2.0<1>:d     r105.0<1;1,0>:d   5:w               {Compacted,I@1}
(W)     shl (1|M0)               r3.0<1>:d     r4.7<0;1,0>:d     2:w               {Compacted}
        add (8|M0)               r107.0<1>:d   r105.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r3.0<0;1,0>:d    {I@2}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r107.0<1;1,0>:ud  r4.6<0;1,0>:ud   {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        send.slm (8|M0)          r6       r2      null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$14.dst}
        add (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     -r5.0<0;1,0>:f   {Compacted,F@3}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r7.0<1>:f     r6.0<1;1,0>:f                    {@1,$0}
        sync.nop                             null                             {Compacted,$0.dst}
        send.slm (8|M0)          null     r2      r7:1    0x0            0x02000504           {$12} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r108.0<1>:f   r108.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(~f0.0) goto (8|M0)                          L16632                  L16632                
L16600:
        mov (8|M0)               r105.0<1>:d   r107.0<1;1,0>:d                 
(W)     jmpi                                 L16408                                
L16632:
        join (8|M0)                          L16944                                
L16648:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$12.src}
        mov (8|M0)               r2.0<1>:ud    r108.0<1;1,0>:ud                 {F@1}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.1<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L16944                  L16944                
L16792:
(W)     add (1|M0)               r2.0<1>:f     r11.0<0;1,0>:f    -r5.0<0;1,0>:f   {Compacted}
(W)     or (1|M0)                r7.0<1>:d     r80.2<0;1,0>:d    10304:w              
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     or (1|M0)                r8.0<1>:d     r80.2<0;1,0>:d    10272:w              
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r6.0<1>:f     r3.0<0;1,0>:f                    {$3}
(W)     send.slm (1|M0)          null     r7      r6:1    0x0            0x02008504           {A@2,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          r9       r8      null:0  0x0            0x02108500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mad (1|M0)               r10.0<1>:f    r5.1<0;0>:f       r6.0<0;0>:f       r9.0<0>:f        {Compacted,$4.dst}
(W)     send.slm (1|M0)          null     r8      r10:1   0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r12     r5:1    0x0            0x02008504           {$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L16944:
        join (8|M0)                          L18368                                
L16960:
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.slm (1|M0)          r2       r78     null:0  0x0            0x0210001F           {$15} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                              {$8.src}
(W)     mov (2|M0)               r3.10<1>:ub   r78.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$15.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$2} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r6.0<1>:ud    0x2840:uw                              {$3.src}
(W)     mov (1|M0)               r80.2<1>:d    0:w                              
(W)     send.slm (1|M0)          r7       r6      null:0  0x0            0x0210C500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mul (8|M0)               r102.0<1>:f   r102.0<1;1,0>:f   r7.0<0;1,0>:f    {Compacted,$5.dst}
        mul (8|M0)               r101.0<1>:f   r101.0<1;1,0>:f   r7.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r100.0<1>:f   r100.0<1;1,0>:f   r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r99.0<1>:f    r99.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r97.0<1>:f    r97.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r96.0<1>:f    r96.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r95.0<1>:f    r95.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r94.0<1>:f    r94.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r93.0<1>:f    r93.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r7.7<0;1,0>:f    {Compacted}
        mul (8|M0)               r87.0<1>:f    r87.0<1;1,0>:f    r7.7<0;1,0>:f    {Compacted}
L17240:
(W)     shl (1|M0)               r2.0<1>:d     r80.2<0;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r117.0<1>:d   r1.0<1;1,0>:uw                  
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     10336:w               {I@2}
        sync.nop                             null                             {Compacted,$6.src}
        shr (8|M0)               r14.0<1>:ud   r84.0<1;1,0>:ud   3:w               {$5.src}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r80.2<0;1,0>:uw  {Compacted,$1.dst}
(W)     mach (1|M0)              r7.0<1>:d     r6.0<0;1,0>:d     r80.1<0;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
(W)     addc (1|M0)              r8.0<1>:ud    r86.0<0;1,0>:ud   r7.0<0;1,0>:ud   {AccWrEn,I@1}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$9.src}
        addc (8|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    r117.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r5.7<1>:ud    r9.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$10.src}
        addc (8|M0)              r3.0<1>:ud    r8.0<0;1,0>:ud    r14.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud   r5.7<0;1,0>:ud   {I@2}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud  r5.7<0;1,0>:ud  
        send.ugm (8|M0)          r2       r12     null:0  0x0            0x04100980           {A@2,$9} // wr:2+0, rd:1; load.ugm.d8u32.a64
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,A@1}
(W)     mov (1|M0)               r8.0<1>:hf    -qnan(0x1FF):hf                             
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.7<1>:d     r80.2<0;1,0>:d    5:w              
        add (8|M0)               r16.1<2>:ud   r15.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d                   
(W)     add (1|M0)               r6.0<1>:d     r5.7<0;1,0>:d     8192:w               {I@3}
        send.ugm (8|M0)          r9       r16     null:0  0x0            0x04100980           {A@2,$14} // wr:2+0, rd:1; load.ugm.d8u32.a64
(W)     add (1|M0)               r80.2<1>:d    r80.2<0;1,0>:d    1:w              
        mov (8|M0)               r18.0<1>:d    r2.0<4;1,0>:ub                   {$9.dst}
        and (8|M0)               r11.0<2>:b    r2.0<4;1,0>:b     7:w              
        shr (8|M0)               r19.0<1>:ud   r18.0<1;1,0>:ud   4:w               {I@2}
        cmp (8|M0)    (gt)f1.0   null<1>:uw    r11.0<2;1,0>:ub   0x1:uw              {I@2}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r19.0<1;1,0>:d    7:w               {Compacted,I@2}
        mov (8|M0)    (eq)f0.1   r14.0<1>:d    r11.0<2;1,0>:ub                 
        shl (8|M0)               r7.0<1>:d     r18.0<1;1,0>:d    28:w               {Compacted}
(f1.0)  sel (8|M0)               r20.0<1>:d    r8.0<0;1,0>:w     0:w               {F@1}
        cmp (8|M0)    (gt)f1.1   r12.0<1>:ud   r10.0<1;1,0>:ud   0x1:uw              {I@4}
        mov (8|M0)               r3.0<1>:d     r9.0<4;1,0>:ub                   {$14.dst}
        add3 (8|M0)              acc0.0<1>:d   r14.0<1;0>:d      -r20.0<1;0>:d     0:w               {I@3}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r9.0<4;1,0>:b     127:w              
        add3 (8|M0)              acc2.0<1>:d   r10.0<1;0>:d      -r12.0<1;0>:d     0:w               {I@4}
        cmp (8|M0)    (gt)f1.1   null<1>:uw    r9.0<4;1,0>:ub    0x7:uw             
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     20:w               {Compacted,I@5}
        shl (8|M0)               r13.0<1>:d    acc0.0<1;1,0>:d   22:w              
        shl (8|M0)               r21.0<1>:d    acc2.0<1;1,0>:d   22:w              
(W)     send.slm (1|M0)          r8       r6      null:0  0x0            0x0210C500           {$0} // wr:1+0, rd:1; load.slm.d32x8t.a32
        shl (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    28:w               {Compacted}
        mov (8|M0)               r2.0<1>:f     r9.0<4;1,0>:ub                   {Compacted}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1006632960:d               {I@4}
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1052770304:d               {I@4}
        add (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    1052770304:d               {I@4}
(f0.1)  mov (8|M0)               r13.0<1>:d    0:w                              
(f0.0)  mov (8|M0)               r21.0<1>:d    0:w                              
        mul (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     1.953125e-03:f               {Compacted,F@1}
        bfn.0xF8 (8|M0)          r10.0<1>:ud   r7.0<1;0>:ud      r4.5<0;0>:ud      r13.0<1>:ud      {I@2} // s0&s1|s2
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r80.2<0;1,0>:ud   r4.6<0;1,0>:ud  
(f1.1)  mov (8|M0)               r2.0<1>:f     r3.0<1;1,0>:f                   
        bfn.0xF8 (8|M0)          r21.0<1>:ud   r19.0<1;0>:ud     r4.5<0;0>:ud      r21.0<1>:ud      {I@3} // s0&s1|s2
(f1.0)  mov (8|M0)               r2.0<1>:f     qnan(0x3FFFFF):f                              
        mul (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        mul (8|M0)               acc1.0<1>:f   r2.0<1;1,0>:f     r21.0<1;1,0>:f   {Compacted,I@1}
        mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     acc0.0<1;0>:f     r8.0<0>:f        {Compacted,$0.dst}
        mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     acc0.0<1;0>:f     r8.1<0>:f        {Compacted}
        mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      acc0.0<1;0>:f     r8.2<0>:f        {Compacted}
        mad (8|M0)               r96.0<1>:f    r96.0<1;0>:f      acc0.0<1;0>:f     r8.3<0>:f        {Compacted}
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      acc0.0<1;0>:f     r8.4<0>:f        {Compacted}
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      acc0.0<1;0>:f     r8.5<0>:f        {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r8.6<0>:f        {Compacted}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      acc0.0<1;0>:f     r8.7<0>:f        {Compacted}
        mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     acc1.0<1;0>:f     r8.0<0>:f        {Compacted}
        mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      acc1.0<1;0>:f     r8.1<0>:f        {Compacted}
        mad (8|M0)               r97.0<1>:f    r97.0<1;0>:f      acc1.0<1;0>:f     r8.2<0>:f        {Compacted}
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      acc1.0<1;0>:f     r8.3<0>:f        {Compacted}
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      acc1.0<1;0>:f     r8.4<0>:f        {Compacted}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc1.0<1;0>:f     r8.5<0>:f        {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc1.0<1;0>:f     r8.6<0>:f        {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      acc1.0<1;0>:f     r8.7<0>:f        {Compacted}
(f0.0)  goto.b (8|M0)                        L18224                  L17240                
L18224:
        join (8|M0)                          L18368                                
L18240:
(W)     send.slm (1|M0)          r2       r78     null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r78.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$12.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$13} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r83.0<1>:d    r83.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r83.0<0;1,0>:ud   r79.4<0;1,0>:ud  {I@1}
(f1.0)  goto.b (8|M0)                        L18368                  L2736                
L18368:
        join (8|M0)                          L22176                                
L18384:
(W)     shl (1|M0)               r79.2<1>:d    r79.2<0;1,0>:d    3:w              
        shl (8|M0)               r120.0<1>:d   r117.0<1;1,0>:d   3:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r79.2<0;1,0>:d    r5.10<0;1,0>:uw  {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mach (1|M0)              r6.0<1>:d     r79.2<0;1,0>:d    r5.5<0;1,0>:d    {$8.src}
        shr (8|M0)               r119.0<1>:ud  r117.0<1;1,0>:ud  29:w              
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r5.7<1>:d     r6.0<0;1,0>:d     r79.0<0;1,0>:d   {Compacted,I@2}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
(W)     mul (1|M0)               r79.4<1>:d    r5.7<0;1,0>:d     258:w               {I@2}
        sync.allrd                           ($1,$2,$5,$7,$12,$15)                
        mov (8|M0)               r2.0<1>:f     r102.0<1;1,0>:f                  {Compacted,$4.src}
(W)     shl (1|M0)               r7.0<1>:d     r79.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r79.4<0;1,0>:ud   30:w              
        sync.allrd                           ($9,$14)                
(W)     addc (1|M0)              r9.0<1>:ud    r80.0<0;1,0>:ud   r7.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r3.0<1>:f     r101.0<1;1,0>:f                  {Compacted,$0.src}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r120.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r9.1<1>:ud    r10.0<0;0>:ud     r79.3<0;0>:ud     r8.0<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r9.1<0;0>:ud      r119.0<1>:ud     {I@2}
        mov (8|M0)               r16.1<2>:ud   r12.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r16     r2:2    0x0            0x04001584           {A@1,$3} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.1) goto (8|M0)                          L18928                  L18928                
L18752:
(W)     mov (1|M0)               r3.0<1>:ud    0x2820:uw                              {$3.src}
(W)     add (1|M0)               r2.0<1>:d     r79.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2800:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$4.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r79.3<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L18928:
        join (8|M0)                          L22176                                
L18944:
(W)     add (1|M0)               r5.7<1>:d     r79.2<0;1,0>:d    1:w              
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:d     r5.7<0;1,0>:d     r5.5<0;1,0>:d   
        mov (8|M0)               r2.0<1>:f     r100.0<1;1,0>:f                  {Compacted,$3.src}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r79.0<0;1,0>:d   {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r99.0<1;1,0>:f                   {Compacted}
(W)     mul (1|M0)               r79.4<1>:d    r7.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     shl (1|M0)               r8.0<1>:d     r79.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r79.4<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$6.src}
(W)     addc (1|M0)              r9.0<1>:ud    r80.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r120.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r9.1<1>:ud    r10.0<0;0>:ud     r79.3<0;0>:ud     r8.1<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r9.1<0;0>:ud      r119.0<1>:ud     {I@2}
        mov (8|M0)               r16.1<2>:ud   r12.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r16     r2:2    0x0            0x04001584           {A@1,$7} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.0) goto (8|M0)                          L19392                  L19392                
L19216:
(W)     mov (1|M0)               r3.0<1>:ud    0x2824:uw                              {$7.src}
(W)     add (1|M0)               r2.0<1>:d     r79.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2804:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$8.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r79.3<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L19392:
        join (8|M0)                          L22176                                
L19408:
(W)     add (1|M0)               r5.7<1>:d     r79.2<0;1,0>:d    2:w              
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:d     r5.7<0;1,0>:d     r5.5<0;1,0>:d   
        mov (8|M0)               r2.0<1>:f     r98.0<1;1,0>:f                   {Compacted,$7.src}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r79.0<0;1,0>:d   {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r97.0<1;1,0>:f                   {Compacted}
(W)     mul (1|M0)               r79.4<1>:d    r7.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     shl (1|M0)               r8.0<1>:d     r79.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r79.4<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$10.src}
(W)     addc (1|M0)              r9.0<1>:ud    r80.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r120.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r9.1<1>:ud    r10.0<0;0>:ud     r79.3<0;0>:ud     r8.1<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r9.1<0;0>:ud      r119.0<1>:ud     {I@2}
        mov (8|M0)               r16.1<2>:ud   r12.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r16     r2:2    0x0            0x04001584           {A@1,$11} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.1) goto (8|M0)                          L19856                  L19856                
L19680:
(W)     mov (1|M0)               r3.0<1>:ud    0x2828:uw                              {$11.src}
(W)     add (1|M0)               r2.0<1>:d     r79.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2808:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$12.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r79.3<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L19856:
        join (8|M0)                          L22176                                
L19872:
(W)     add (1|M0)               r5.7<1>:d     r79.2<0;1,0>:d    3:w              
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     3:w              
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:d     r5.7<0;1,0>:d     r5.5<0;1,0>:d   
        mov (8|M0)               r2.0<1>:f     r96.0<1;1,0>:f                   {Compacted,$11.src}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r79.0<0;1,0>:d   {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r95.0<1;1,0>:f                   {Compacted}
(W)     mul (1|M0)               r79.4<1>:d    r7.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     shl (1|M0)               r8.0<1>:d     r79.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r79.4<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$14.src}
(W)     addc (1|M0)              r9.0<1>:ud    r80.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r120.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r9.1<1>:ud    r10.0<0;0>:ud     r79.3<0;0>:ud     r8.1<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r9.1<0;0>:ud      r119.0<1>:ud     {I@2}
        mov (8|M0)               r16.1<2>:ud   r12.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r16     r2:2    0x0            0x04001584           {A@1,$15} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.0) goto (8|M0)                          L20320                  L20320                
L20144:
(W)     mov (1|M0)               r3.0<1>:ud    0x282C:uw                              {$15.src}
(W)     add (1|M0)               r2.0<1>:d     r79.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x280C:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$0.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r79.3<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L20320:
        join (8|M0)                          L22176                                
L20336:
(W)     add (1|M0)               r5.7<1>:d     r79.2<0;1,0>:d    4:w              
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     4:w              
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:d     r5.7<0;1,0>:d     r5.5<0;1,0>:d   
        mov (8|M0)               r2.0<1>:f     r94.0<1;1,0>:f                   {Compacted,$15.src}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r79.0<0;1,0>:d   {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r93.0<1;1,0>:f                   {Compacted}
(W)     mul (1|M0)               r79.4<1>:d    r7.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     shl (1|M0)               r8.0<1>:d     r79.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r79.4<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$2.src}
(W)     addc (1|M0)              r9.0<1>:ud    r80.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r120.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r9.1<1>:ud    r10.0<0;0>:ud     r79.3<0;0>:ud     r8.1<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r9.1<0;0>:ud      r119.0<1>:ud     {I@2}
        mov (8|M0)               r16.1<2>:ud   r12.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r16     r2:2    0x0            0x04001584           {A@1,$3} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.1) goto (8|M0)                          L20784                  L20784                
L20608:
(W)     mov (1|M0)               r3.0<1>:ud    0x2830:uw                              {$3.src}
(W)     add (1|M0)               r2.0<1>:d     r79.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2810:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$4.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r79.3<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L20784:
        join (8|M0)                          L22176                                
L20800:
(W)     add (1|M0)               r5.7<1>:d     r79.2<0;1,0>:d    5:w              
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     5:w              
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:d     r5.7<0;1,0>:d     r5.5<0;1,0>:d   
        mov (8|M0)               r2.0<1>:f     r92.0<1;1,0>:f                   {Compacted,$3.src}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r79.0<0;1,0>:d   {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r91.0<1;1,0>:f                   {Compacted}
(W)     mul (1|M0)               r79.4<1>:d    r7.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     shl (1|M0)               r8.0<1>:d     r79.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r79.4<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$6.src}
(W)     addc (1|M0)              r9.0<1>:ud    r80.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r120.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r9.1<1>:ud    r10.0<0;0>:ud     r79.3<0;0>:ud     r8.1<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r9.1<0;0>:ud      r119.0<1>:ud     {I@2}
        mov (8|M0)               r16.1<2>:ud   r12.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r16     r2:2    0x0            0x04001584           {A@1,$7} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.0) goto (8|M0)                          L21248                  L21248                
L21072:
(W)     mov (1|M0)               r3.0<1>:ud    0x2834:uw                              {$7.src}
(W)     add (1|M0)               r2.0<1>:d     r79.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2814:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$8.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r79.3<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L21248:
        join (8|M0)                          L22176                                
L21264:
(W)     add (1|M0)               r5.7<1>:d     r79.2<0;1,0>:d    6:w              
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     6:w              
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:d     r5.7<0;1,0>:d     r5.5<0;1,0>:d   
        mov (8|M0)               r2.0<1>:f     r90.0<1;1,0>:f                   {Compacted,$7.src}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r79.0<0;1,0>:d   {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r89.0<1;1,0>:f                   {Compacted}
(W)     mul (1|M0)               r79.4<1>:d    r7.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     shl (1|M0)               r8.0<1>:d     r79.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r79.4<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$10.src}
(W)     addc (1|M0)              r9.0<1>:ud    r80.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r120.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r9.1<1>:ud    r10.0<0;0>:ud     r79.3<0;0>:ud     r8.1<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r9.1<0;0>:ud      r119.0<1>:ud     {I@2}
        mov (8|M0)               r16.1<2>:ud   r12.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r16     r2:2    0x0            0x04001584           {A@1,$11} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.1) goto (8|M0)                          L21712                  L21712                
L21536:
(W)     mov (1|M0)               r3.0<1>:ud    0x2838:uw                              {$11.src}
(W)     add (1|M0)               r2.0<1>:d     r79.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2818:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$12.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r79.3<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L21712:
        join (8|M0)                          L22176                                
L21728:
(W)     add (1|M0)               r5.7<1>:d     r79.2<0;1,0>:d    7:w              
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     7:w              
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:d     r5.7<0;1,0>:d     r5.5<0;1,0>:d   
        mov (8|M0)               r2.0<1>:f     r88.0<1;1,0>:f                   {Compacted,$11.src}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r79.0<0;1,0>:d   {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r87.0<1;1,0>:f                   {Compacted}
(W)     mul (1|M0)               r79.0<1>:d    r7.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     shl (1|M0)               r8.0<1>:d     r79.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r79.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$14.src}
(W)     addc (1|M0)              r9.0<1>:ud    r80.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r120.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r9.1<1>:ud    r10.0<0;0>:ud     r79.3<0;0>:ud     r8.1<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r9.1<0;0>:ud      r119.0<1>:ud     {I@2}
        mov (8|M0)               r16.1<2>:ud   r12.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r16     r2:2    0x0            0x04001584           {A@1,$15} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.0) goto (8|M0)                          L22176                  L22176                
L22000:
(W)     mov (1|M0)               r3.0<1>:ud    0x283C:uw                              {$15.src}
(W)     add (1|M0)               r2.0<1>:d     r79.0<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x281C:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$0.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r79.3<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L22176:
        join (8|M0)                          L22192                                
L22192:
(W)     mov (8|M0)               r127.0<1>:f   r78.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L22216:
(W)     mov (16|M0)              null<1>:ud    0xDF102CE1:ud                             
(W)     mov (16|M0)              null<1>:ud    0x7562E9A9:ud                             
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
