// Variant stateless: the shipped attn_qsa.cl compiled with -cl-intel-greater-than-4GB-buffer-required (64-bit stateless addressing, was stateful 32-bit); not hand-edited.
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
(W)     mov (8|M0)               r82.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r82.6<0;1,0>:d    r5.6<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r18.0<1>:d    r82.6<0;1,0>:d    r5.3<0;1,0>:d   
(W)     mov (1|M0)               r75.3<1>:d    r5.0<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r18.0<0;1,0>:d    3:w               {Compacted,I@2}
(W)     mov (1|M0)               r75.5<1>:d    r5.1<0;1,0>:d                   
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r75.0<1>:d    r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r82.6<0;1,0>:d    r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r20.0<1>:d    r82.6<0;1,0>:d    r5.2<0;1,0>:d   
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.6<0;1,0>:d     0:w              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r20.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.7<1>:ud    r20.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    r75.3<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r75.2<1>:d    r82.1<0;1,0>:d                  
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r5.7<0;0>:ud      r75.5<0>:ud      {I@1}
(W)     mov (1|M0)               r75.1<1>:d    r82.7<0;1,0>:d                  
(W)     send.ugm (1|M0)          r77      r8      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (8|M0)               r19.0<1>:w    0x76543210:v                              
(W)     add (1|M0)               r2.0<1>:d     r77.0<0;1,0>:d    63:w               {Compacted,$3.dst}
(W)     shr (1|M0)               r19.5<1>:ud   r2.0<0;1,0>:ud    6:w               {I@1}
(~f1.0) goto (8|M0)                          L664                  L664                
L632:
(W)     mov (1|M0)               r19.4<1>:d    -1:w                              
        goto (8|M0)                          L664                  L1096                
L664:
        join (8|M0)                          L1096                                
L680:
(W)     add (1|M0)               r2.0<1>:d     r19.5<0;1,0>:d    r5.6<0;1,0>:d    {I@5}
(W)     add3 (1|M0)              r2.1<1>:d     r19.5<0;0>:d      r5.6<0;0>:d       -1:w              
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.7<1>:f     r5.6<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.0<1>:f     r5.7<0;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r3.2<1>:f     r2.1<0;1,0>:ud                   {I@2}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r6.0<1>:f     r8.0<0;0>:f       r3.3<0;0>:f       r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r2.2<1>:ud    r5.7<0;1,0>:f                   
(W)     mov (1|M0)               r9.0<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r6.1<1>:f     r3.2<0;1,0>:f     r6.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.6<0;1,0>:d     -r2.2<0;1,0>:d   {I@2}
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
(W)     mul (1|M0)               acc0.0<1>:d   r8.1<0;1,0>:d     r5.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r9.0<1>:d     r8.1<0;1,0>:d     r5.6<0;1,0>:d   
(W)     add3 (1|M0)              r13.0<1>:d    r2.0<0;0>:d       -r9.0<0;0>:d      -1:w               {I@1}
(W)     cmp (1|M0)    (ge)f0.0   r16.0<1>:ud   r13.0<0;1,0>:ud   r5.6<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r19.4<1>:d    r8.0<0;0>:d       r7.0<0;0>:d       -r16.0<0>:d      {I@1}
L1096:
        join (8|M0)                          L1112                                
L1112:
(W)     mul (1|M0)               acc0.0<1>:d   r75.1<0;1,0>:d    r19.8<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r76.0<1>:d    r75.1<0;1,0>:d    r19.4<0;1,0>:d  
        mov (8|M0)               r83.0<1>:d    r1.0<1;1,0>:uw                  
(W)     add (1|M0)               r2.0<1>:d     r76.0<0;1,0>:d    r19.4<0;1,0>:d   {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r75.4<1>:ud   r19.5<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r76.0<0;1,0>:ud   r75.4<0;1,0>:ud  {I@1}
(f0.1)  goto (8|M0)                          L1456                  L1456                
L1216:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.0) goto (8|M0)                          L1456                  L13656                
L1248:
(W)     shl (1|M0)               r2.0<1>:d     r75.2<0;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:d     256:w                              
        or (8|M0)                r8.0<1>:d     r2.0<0;1,0>:d     r83.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:f    -inf:f                               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        mov (8|M0)               r17.0<1>:d    0:w                              
        add3 (8|M0)              r9.0<1>:d     r75.0<0;0>:d      r8.0<1;0>:d       r75.1<0>:d       {I@2}
        mad (8|M0)               r12.0<1>:d    r3.0<0;0>:w       r9.0<1;0>:d       258:w               {I@1}
        shl (8|M0)               r6.0<1>:d     r12.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r10.0<1;0>:ud     r12.0<1;0>:ud     r4.3<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r14     r16:2   0x0            0x04001584           {A@1,$5} // wr:2+2, rd:0; store.ugm.d32x2.a64
        goto (8|M0)                          L1456                  L13656                
L1456:
        join (8|M0)                          L13656                                
L1472:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x200:uw             
(~f1.1) goto (8|M0)                          L2472                  L2472                
L1504:
(W)     add (1|M0)               r2.0<1>:d     r18.0<0;1,0>:d    r75.2<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d                   
(W)     shl (1|M0)               r5.2<1>:d     r2.0<0;1,0>:d     9:w               {Compacted,I@2}
(W)     mov (1|M0)               r5.0<1>:d     r4.1<0;1,0>:d                   
        or (8|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r83.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r7.0<1>:w     r1.0<1;1,0>:w     4:w              
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r5.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x180:uw             
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$5.src}
        mov (8|M0)               r2.0<1>:ud    r7.0<1;1,0>:uw                  
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r5.0<0>:ud       {I@2}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          r15      r10     null:0  0x0            0x04403580           {A@1,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.slm (8|M0)          null     r2      r15:4   0x0            0x02003504           {$6} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f1.0) goto (8|M0)                          L2224                  L2224                
L1728:
        add (8|M0)               acc0.0<1>:d   r83.0<1;1,0>:d    128:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw             
        or (8|M0)                r8.0<1>:d     acc0.0<1;1,0>:d   r5.2<0;1,0>:d   
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w               {$6.src}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r5.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r5.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          r15      r10     null:0  0x0            0x04403580           {A@1,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.slm (8|M0)          null     r2      r15:4   0x0            0x02003504           {$7} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.1) goto (8|M0)                          L2224                  L2224                
L1904:
        add (8|M0)               acc0.0<1>:d   r83.0<1;1,0>:d    256:w               {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw             
        or (8|M0)                r8.0<1>:d     acc0.0<1;1,0>:d   r5.2<0;1,0>:d   
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w               {$7.src}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r5.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r5.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          r15      r10     null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.slm (8|M0)          null     r2      r15:4   0x0            0x02003504           {$8} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.0) goto (8|M0)                          L2224                  L2224                
L2080:
        add (8|M0)               acc0.0<1>:d   r83.0<1;1,0>:d    384:w               {Compacted}
        or (8|M0)                r8.0<1>:d     acc0.0<1;1,0>:d   r5.2<0;1,0>:d   
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w               {$8.src}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r5.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r5.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          r15      r10     null:0  0x0            0x04403580           {A@1,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.slm (8|M0)          null     r2      r15:4   0x0            0x02003504           {$9} // wr:1+4, rd:0; store.slm.d32x4.a32
L2224:
        join (8|M0)                          L2472                                
L2240:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f1.1) goto (8|M0)                          L2472                  L2472                
L2272:
        sync.allrd                           ($7,$8,$9)                
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     2:w               {$6.src}
        mov (8|M0)               r7.0<1>:f     -inf:f                               {Compacted}
        or (8|M0)                r3.0<1>:w     r2.0<1;1,0>:w     10240:w               {I@1}
        or (8|M0)                r8.0<1>:w     r2.0<1;1,0>:w     10272:w              
        or (8|M0)                r2.0<1>:w     r2.0<1;1,0>:w     10304:w              
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:f    1.0:f                               {Compacted}
        mov (8|M0)               r6.0<1>:ud    r3.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r11.0<1>:ud   r2.0<1;1,0>:uw                   {I@3}
        send.slm (8|M0)          null     r6      r7:1    0x0            0x02000504           {A@3,$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r10:1   0x0            0x02000504           {A@2,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r12:1   0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
L2472:
        join (8|M0)                          L13656                                
L2488:
        sync.allrd                           ($6,$7,$8,$9)                
(W)     send.slm (1|M0)          r2       r82     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r82.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r76.3<1>:d    r82.8<0;1,0>:ub                 
        shl (8|M0)               r86.0<1>:d    r83.0<1;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r5.7<1>:d     r75.2<0;1,0>:d    7:w              
        mov (8|M0)               r84.0<1>:d    r19.0<1;1,0>:uw                 
(W)     shl (1|M0)               r76.2<1>:d    r76.3<0;1,0>:d    2:w               {I@4}
(W)     shl (1|M0)               r6.0<1>:d     r76.3<0;1,0>:d    3:w               {Compacted,$10.src}
        add (8|M0)               r88.0<1>:d    r20.0<0;1,0>:d    r83.0<1;1,0>:d   {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r19.0<1;1,0>:w    0:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:uw    r82.8<0;1,0>:ub   0x8:uw             
(W)     shl (1|M0)               r75.7<1>:d    r5.3<0;1,0>:d     7:w              
(W)     mov (1|M0)               r75.6<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r76.5<1>:f    r4.5<0;1,0>:f                   
(W)     mov (1|M0)               r76.4<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r4.1<1>:d     r4.7<0;1,0>:d                   
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        add (8|M0)               r86.0<1>:d    r86.0<1;1,0>:d    10336:w              
        shl (8|M0)               r89.0<1>:d    r84.0<1;1,0>:d    4:w               {Compacted,I@7}
(W)     or (1|M0)                r85.0<1>:d    r76.2<0;1,0>:d    10240:w               {I@7}
(W)     add (1|M0)               r79.0<1>:d    r76.2<0;1,0>:d    10304:w              
(W)     add (1|M0)               r78.0<1>:d    r76.2<0;1,0>:d    10272:w              
(W)     add (1|M0)               r76.1<1>:d    r5.7<0;1,0>:d     r6.0<0;1,0>:d   
L3008:
(W)     shl (1|M0)               r4.5<1>:d     r76.0<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r4.4<1>:d     r77.0<0;1,0>:d    -r4.5<0;1,0>:d   {I@1}
(W)     sel (1|M0)    (lt)f0.0   r4.0<1>:ud    r4.4<0;1,0>:ud    0x40:uw              {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r4.0<0;1,0>:ud    r83.0<1;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L3232                  L3232                
L3080:
        add3 (8|M0)              r8.0<1>:d     r4.5<0;0>:d       r88.0<1;0>:d      1:w              
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        sync.allrd                           ($14,$15)                
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r75.3<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($11,$12)                
        add3 (8|M0)              r10.1<2>:ud   r6.0<1;0>:ud      r8.0<1;0>:ud      r75.5<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (8|M0)          r7       r10     null:0  0x0            0x04100580           {A@1,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        send.slm (8|M0)          null     r86     r7:1    0x0            0x02000504           {$1} // wr:1+1, rd:0; store.slm.d32.a32
L3232:
        join (8|M0)                          L10272                                
L3248:
(W)     send.slm (1|M0)          r2       r82     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$14.src}
(W)     mov (2|M0)               r3.10<1>:ub   r82.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$2.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$3} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.0<0;1,0>:ud    r76.3<0;1,0>:ud 
(~f1.1) goto (8|M0)                          L6136                  L6136                
L3376:
(W)     mov (1|M0)               r4.6<1>:d     r76.3<0;1,0>:d                  
L3392:
        sync.nop                             null                             {Compacted,$4.src}
(W)     shl (1|M0)               r2.0<1>:d     r4.6<0;1,0>:d     2:w               {Compacted,I@1}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     10336:w               {I@1}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.6<0;1,0>:uw   {Compacted,$6.dst}
(W)     mach (1|M0)              r7.0<1>:d     r6.0<0;1,0>:d     r5.3<0;1,0>:d    {Compacted,$1.src}
(W)     mov (1|M0)               r4.5<1>:d     0:w                              
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r5.7<1>:d     r7.0<0;1,0>:d     r75.2<0;1,0>:d   {I@2}
(W)     shl (1|M0)               r8.0<1>:d     r5.7<0;1,0>:d     6:w               {Compacted,I@1}
        or (8|M0)                r98.0<1>:d    r8.0<0;1,0>:d     r84.0<1;1,0>:d   {Compacted,I@1}
L3592:
(W)     shl (1|M0)               r2.0<1>:d     r4.5<0;1,0>:d     3:w               {Compacted}
(W)     shl (1|M0)               r5.7<1>:d     r4.5<0;1,0>:d     7:w              
        add (8|M0)               r8.0<1>:d     r98.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r5.7<0;1,0>:d     1024:w               {Compacted,I@2}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r75.6<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.1<1>:d     r5.7<0;1,0>:d     2048:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$5.src}
(W)     or (1|M0)                r7.2<1>:d     r5.7<0;1,0>:d     3072:w              
        sync.allrd                           ($11,$12)                
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r76.5<0>:ud      {I@2}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
(W)     or (1|M0)                r2.0<1>:d     r5.7<0;1,0>:d     4096:w              
        send.ugm (8|M0)          r16      r10     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     or (1|M0)                r2.1<1>:d     r5.7<0;1,0>:d     5120:w              
(W)     or (1|M0)                r2.2<1>:d     r5.7<0;1,0>:d     6144:w              
(W)     or (1|M0)                r2.3<1>:d     r5.7<0;1,0>:d     7168:w              
        add (8|M0)               r9.0<1>:d     r89.0<1;1,0>:d    r7.0<0;1,0>:d    {Compacted}
        add (8|M0)               r3.0<1>:d     r89.0<1;1,0>:d    r5.7<0;1,0>:d    {Compacted}
        add (8|M0)               r8.0<1>:d     r89.0<1;1,0>:d    r7.1<0;1,0>:d    {Compacted}
        add (8|M0)               r6.0<1>:d     r89.0<1;1,0>:d    r7.2<0;1,0>:d    {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add (8|M0)               r10.0<1>:d    r89.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r11.0<1>:d    r89.0<1;1,0>:d    r2.1<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r12.0<1>:d    r89.0<1;1,0>:d    r2.2<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r13.0<1>:d    r89.0<1;1,0>:d    r2.3<0;1,0>:d    {Compacted,I@7}
        send.slm (8|M0)          r26      r9      null:0  0x0            0x02403500           {A@7,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r22      r3      null:0  0x0            0x02403500           {A@7,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r30      r8      null:0  0x0            0x02403500           {A@6,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r34      r6      null:0  0x0            0x02403500           {A@5,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r38      r10     null:0  0x0            0x02403500           {A@4,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r42      r11     null:0  0x0            0x02403500           {A@3,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r46      r12     null:0  0x0            0x02403500           {A@2,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r54      r13     null:0  0x0            0x02403500           {A@1,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r4.5<0;1,0>:ud    0x7:uw             
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               acc2.0<1>:f   r19.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r2.0<1>:f     r19.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r3.0<1>:f     r19.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r9.0<1>:f     r19.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r8.0<1>:f     r19.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$5.dst}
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
        add (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    acc0.0<1;1,0>:f 
        add (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               r93.0<1>:f    r93.0<1;1,0>:f    acc3.0<1;1,0>:f 
        add (8|M0)               r94.0<1>:f    r94.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,F@7}
        add (8|M0)               r95.0<1>:f    r95.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r96.0<1>:f    r96.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r97.0<1>:f    r97.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,F@7}
(~f1.1) goto (8|M0)                          L4552                  L4552                
L4520:
(W)     add (1|M0)               r4.5<1>:d     r4.5<0;1,0>:d     1:w              
(W)     jmpi                                 L3592                                
L4552:
        join (8|M0)                          L6136                                
L4568:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r90.0<1;1,0>:ud                  {F@7}
(W)     shl (1|M0)               r4.5<1>:d     r4.6<0;1,0>:d     5:w              
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r4.7<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L4752                  L4752                
L4712:
(W)     mul (1|M0)               r2.0<1>:f     r4.7<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r4.5<0;1,0>:d     8192:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4752:
        join (8|M0)                          L6136                                
L4768:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$7.src}
        mov (8|M0)               r2.0<1>:ud    r91.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r4.7<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L4936                  L4936                
L4896:
(W)     mul (1|M0)               r2.0<1>:f     r4.7<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r4.5<0;1,0>:d     8196:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4936:
        join (8|M0)                          L6136                                
L4952:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$8.src}
        mov (8|M0)               r2.0<1>:ud    r92.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r4.7<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5120                  L5120                
L5080:
(W)     mul (1|M0)               r2.0<1>:f     r4.7<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r4.5<0;1,0>:d     8200:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5120:
        join (8|M0)                          L6136                                
L5136:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$9.src}
        mov (8|M0)               r2.0<1>:ud    r93.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r4.7<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5304                  L5304                
L5264:
(W)     mul (1|M0)               r2.0<1>:f     r4.7<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r4.5<0;1,0>:d     8204:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5304:
        join (8|M0)                          L6136                                
L5320:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$10.src}
        mov (8|M0)               r2.0<1>:ud    r94.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r4.7<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5488                  L5488                
L5448:
(W)     mul (1|M0)               r2.0<1>:f     r4.7<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r4.5<0;1,0>:d     8208:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5488:
        join (8|M0)                          L6136                                
L5504:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$13.src}
        mov (8|M0)               r2.0<1>:ud    r95.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r4.7<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5672                  L5672                
L5632:
(W)     mul (1|M0)               r2.0<1>:f     r4.7<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r4.5<0;1,0>:d     8212:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5672:
        join (8|M0)                          L6136                                
L5688:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$2.src}
        mov (8|M0)               r2.0<1>:ud    r96.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r4.7<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5856                  L5856                
L5816:
(W)     mul (1|M0)               r2.0<1>:f     r4.7<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r4.5<0;1,0>:d     8216:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5856:
        join (8|M0)                          L6136                                
L5872:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$6.src}
        mov (8|M0)               r2.0<1>:ud    r97.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r4.7<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L6040                  L6040                
L6000:
(W)     mul (1|M0)               r2.0<1>:f     r4.7<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r4.5<0;1,0>:d     8220:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6040:
        join (8|M0)                          L6136                                
L6056:
(W)     add (1|M0)               r4.5<1>:d     r4.6<0;1,0>:d     16:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.5<0;1,0>:ud    r4.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L6136                  L6136                
L6104:
(W)     mov (1|M0)               r4.6<1>:d     r4.5<0;1,0>:d                   
(W)     jmpi                                 L3392                                
L6136:
        join (8|M0)                          L10272                                
L6152:
        sync.allrd                           ($2,$4,$6,$7,$8,$9,$10,$13)                
(W)     send.slm (1|M0)          r2       r82     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$3.src}
(W)     mov (2|M0)               r3.10<1>:ub   r82.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L7256                  L7256                
L6272:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r4.4<0;1,0>:ud    r84.0<1;1,0>:ud 
(f1.0)  goto (8|M0)                          L6328                  L6328                
L6304:
        mov (8|M0)               r104.0<1>:f   -inf:f                               {Compacted}
        goto (8|M0)                          L6328                  L6520                
L6328:
        join (8|M0)                          L6520                                
L6344:
        mov (8|M0)               r99.0<1>:d    r84.0<1;1,0>:d                  
        mov (8|M0)               r104.0<1>:f   -inf:f                               {Compacted}
L6368:
        shl (8|M0)               r2.0<1>:d     r99.0<1;1,0>:d    5:w               {Compacted,I@1}
        add (8|M0)               r101.0<1>:d   r99.0<1;1,0>:d    8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r76.2<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r101.0<1;1,0>:ud  r4.0<0;1,0>:ud   {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        sync.nop                             null                             {Compacted,$11.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$12.dst}
        sel (8|M0)    (ge)f0.0   r104.0<1>:f   r104.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@1}
(~f1.1) goto (8|M0)                          L6520                  L6520                
L6488:
        mov (8|M0)               r99.0<1>:d    r101.0<1;1,0>:d                 
(W)     jmpi                                 L6368                                
L6520:
        join (8|M0)                          L7256                                
L6536:
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud                             
        mov (8|M0)               r2.0<1>:f     r104.0<1;1,0>:f                  {Compacted,A@1}
        sync.nop                             null                             {Compacted,$11.src}
(W)     send.slm (1|M0)          r9       r85     null:0  0x0            0x02108500           {$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r7.0<1>:ud    r6.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@1}
        sync.nop                             null                             {Compacted,$0.src}
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r8.0<0;1,0>:f     r8.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.0<1>:f     r9.0<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(f1.0)  goto (8|M0)                          L6744                  L6744                
L6720:
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L6744                  L7000                
L6744:
        join (8|M0)                          L7000                                
L6760:
        mov (8|M0)               r100.0<1>:d   r84.0<1;1,0>:d                  
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
L6784:
        sync.nop                             null                             {Compacted,$7.src}
        shl (8|M0)               r2.0<1>:d     r100.0<1;1,0>:d   5:w               {Compacted,I@1}
        add (8|M0)               r102.0<1>:d   r100.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r76.2<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r102.0<1;1,0>:ud  r4.0<0;1,0>:ud   {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -r5.0<0;1,0>:f   {Compacted,F@3}
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r6.0<1>:f     r3.0<1;1,0>:f                    {@1,$3}
        sync.nop                             null                             {Compacted,$3.dst}
        send.slm (8|M0)          null     r2      r6:1    0x0            0x02000504           {$7} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r103.0<1>:f   r103.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(~f1.0) goto (8|M0)                          L7000                  L7000                
L6968:
        mov (8|M0)               r100.0<1>:d   r102.0<1;1,0>:d                 
(W)     jmpi                                 L6784                                
L7000:
        join (8|M0)                          L7256                                
L7016:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$7.src}
        mov (8|M0)               r2.0<1>:ud    r103.0<1;1,0>:ud                 {F@1}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r4.5<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L7256                  L7256                
L7144:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     -r5.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r6.0<1>:f     r3.0<0;1,0>:f                    {@1,$8}
(W)     send.slm (1|M0)          null     r79     r6:1    0x0            0x02008504           {$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          r8       r78     null:0  0x0            0x02108500           {$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mad (1|M0)               r7.0<1>:f     r4.5<0;0>:f       r6.0<0;0>:f       r8.0<0>:f        {Compacted,$9.dst}
(W)     send.slm (1|M0)          null     r78     r7:1    0x0            0x02008504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r85     r5:1    0x0            0x02008504           {$0} // wr:1+1, rd:0; store.slm.d32x1t.a32
L7256:
        join (8|M0)                          L10272                                
L7272:
        sync.nop                             null                             {Compacted,$7.src}
(W)     send.slm (1|M0)          r2       r82     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                              {$11.src}
(W)     mov (2|M0)               r3.10<1>:ub   r82.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$2} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r6.0<1>:ud    0x2840:uw                              {$8.src}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r4.4<0;1,0>:ud    0x4:uw             
        sync.allrd                           ($1,$10)                
(W)     send.slm (1|M0)          r7       r6      null:0  0x0            0x0210C500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mul (8|M0)               r119.0<1>:f   r61.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted,$6.dst}
        mul (8|M0)               r118.0<1>:f   r62.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r117.0<1>:f   r63.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r116.0<1>:f   r64.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r106.0<1>:f   r65.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r105.0<1>:f   r66.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r110.0<1>:f   r67.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r109.0<1>:f   r68.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r108.0<1>:f   r69.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r107.0<1>:f   r70.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r125.0<1>:f   r71.0<1;1,0>:f    r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r124.0<1>:f   r72.0<1;1,0>:f    r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r123.0<1>:f   r73.0<1;1,0>:f    r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r122.0<1>:f   r74.0<1;1,0>:f    r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r121.0<1>:f   r80.0<1;1,0>:f    r7.7<0;1,0>:f    {Compacted}
        mul (8|M0)               r120.0<1>:f   r81.0<1;1,0>:f    r7.7<0;1,0>:f    {Compacted}
(f1.1)  goto (8|M0)                          L9424                  L9424                
L7584:
(W)     mov (1|M0)               r4.5<1>:d     4:w                              
(W)     mov (1|M0)               r4.6<1>:d     0:w                              
L7616:
(W)     shl (1|M0)               r2.0<1>:d     r4.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r4.7<1>:d     r4.5<0;1,0>:d     4:w              
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     10336:w               {I@2}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.7<0;1,0>:ud    r4.0<0;1,0>:ud   {I@2}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x0210B500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     mov (1|M0)               r4.4<1>:d     r4.5<0;1,0>:d                   
(W)     mul (4|M0)               acc0.0<1>:d   r6.0<1;1,0>:d     r75.14<0;1,0>:uw {$15.dst}
(W)     mach (4|M0)              r7.0<1>:d     r6.0<1;1,0>:d     r75.7<0;1,0>:d   {A@7}
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r5.7<1>:d     r7.0<0;1,0>:d     r76.1<0;1,0>:d   {I@1}
(W)     add (1|M0)               r7.5<1>:d     r7.1<0;1,0>:d     r76.1<0;1,0>:d   {F@5}
(W)     shl (1|M0)               r7.4<1>:d     r5.7<0;1,0>:d     3:w               {I@2}
(W)     add (1|M0)               r8.2<1>:d     r7.2<0;1,0>:d     r76.1<0;1,0>:d  
(W)     shl (1|M0)               r8.1<1>:d     r7.5<0;1,0>:d     3:w               {I@3}
(W)     addc (1|M0)              r8.0<1>:ud    r7.4<0;1,0>:ud    r76.4<0;1,0>:ud  {AccWrEn,I@3}
(W)     add (1|M0)               r2.2<1>:d     r7.3<0;1,0>:d     r76.1<0;1,0>:d  
(W)     shr (1|M0)               r8.3<1>:ud    r5.7<0;1,0>:ud    29:w              
(W)     shl (1|M0)               r2.1<1>:d     r8.2<0;1,0>:d     3:w               {I@5}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$11.src}
(W)     addc (1|M0)              r2.0<1>:ud    r8.1<0;1,0>:ud    r76.4<0;1,0>:ud  {AccWrEn,I@6}
(W)     shr (1|M0)               r9.0<1>:ud    r7.5<0;1,0>:ud    29:w              
(W)     mov (1|M0)               r2.4<2>:d     r8.0<0;1,0>:d                    {I@7}
(W)     shl (1|M0)               r3.1<1>:d     r2.2<0;1,0>:d     3:w               {I@7}
(W)     add3 (1|M0)              r2.5<2>:ud    r10.0<0;0>:ud     r8.3<0;0>:ud      r4.1<0>:ud       {I@5}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r2.1<0;1,0>:ud    r76.4<0;1,0>:ud  {AccWrEn}
(W)     shr (1|M0)               r5.7<1>:ud    r8.2<0;1,0>:ud    29:w              
(W)     mov (1|M0)               r6.2<2>:d     r2.0<0;1,0>:d                    {I@7}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r11.0<1>:ud   r2.4<1;1,0>:ud                   {I@5}
(W)     add3 (1|M0)              r6.3<2>:ud    r3.0<0;0>:ud      r9.0<0;0>:ud      r4.1<0>:ud       {I@5}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$5.src}
(W)     addc (1|M0)              r12.0<1>:ud   r3.1<0;1,0>:ud    r76.4<0;1,0>:ud  {AccWrEn}
(W)     send.ugm (1|M0)          r18      r11     null:0  0x0            0x0220D580           {A@4,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     shr (1|M0)               r12.1<1>:ud   r2.2<0;1,0>:ud    29:w              
(W)     mov (1|M0)               r7.0<2>:d     r6.0<0;1,0>:d                   
(W)     mov (2|M0)               r10.0<1>:ud   r6.2<1;1,0>:ud                   {I@5}
(W)     add3 (1|M0)              r7.1<2>:ud    r14.0<0;0>:ud     r5.7<0;0>:ud      r4.1<0>:ud       {I@5}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r22      r10     null:0  0x0            0x0220D580           {A@3,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r9.2<2>:d     r12.0<0;1,0>:d                  
(W)     mov (2|M0)               r9.0<1>:ud    r7.0<1;1,0>:ud                   {I@3}
(W)     add3 (1|M0)              r9.3<2>:ud    r15.0<0;0>:ud     r12.1<0;0>:ud     r4.1<0>:ud       {I@3}
(W)     send.ugm (1|M0)          r26      r9      null:0  0x0            0x0220D580           {A@1,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r3.0<1>:ud    r9.2<1;1,0>:ud                  
(W)     shl (1|M0)               r8.0<1>:d     r4.6<0;1,0>:d     5:w               {Compacted}
(W)     send.ugm (1|M0)          r30      r3      null:0  0x0            0x0220D580           {A@2,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r11.0<1>:d    r8.0<0;1,0>:d     8192:w               {I@1}
(W)     add (1|M0)               r6.0<1>:d     r8.0<0;1,0>:d     8208:w              
(W)     add (1|M0)               r2.0<1>:d     r8.0<0;1,0>:d     8216:w              
(W)     add (1|M0)               r13.0<1>:d    r8.0<0;1,0>:d     8220:w              
(W)     send.slm (1|M0)          r16      r11     null:0  0x0            0x0210B500           {A@4,$7} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     send.slm (1|M0)          r17      r6      null:0  0x0            0x02109500           {A@3,$5} // wr:1+0, rd:1; load.slm.d32x2t.a32
(W)     send.slm (1|M0)          r24      r2      null:0  0x0            0x0210C500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r12      r13     null:0  0x0            0x02108500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r7.0<1>:d     r8.0<0;1,0>:d     8248:w              
(W)     add (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     8252:w               {$1.src}
(W)     send.slm (1|M0)          r28      r7      null:0  0x0            0x0210C500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r20      r9      null:0  0x0            0x02108500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     add (1|M0)               r3.0<1>:d     r8.0<0;1,0>:d     8280:w               {$3.src}
(W)     add (1|M0)               r10.0<1>:d    r8.0<0;1,0>:d     8284:w               {$12.src}
(W)     send.slm (1|M0)          r21      r3      null:0  0x0            0x0210C500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r32      r10     null:0  0x0            0x0210C500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r14.0<1>:d    r8.0<0;1,0>:d     8316:w              
(W)     send.slm (1|M0)          r37      r14     null:0  0x0            0x02108500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$7.dst}
        mad (8|M0)               r11.0<1>:f    r119.0<1;0>:f     r18.0<1;0>:f      r16.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               r6.0<1>:f     r118.0<1;0>:f     r19.0<1;0>:f      r16.0<0>:f       {Compacted,$5.src}
        mad (8|M0)               r2.0<1>:f     r117.0<1;0>:f     r18.0<1;0>:f      r16.1<0>:f       {Compacted,$11.src}
        mad (8|M0)               acc3.0<1>:f   r116.0<1;0>:f     r19.0<1;0>:f      r16.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r106.0<1;0>:f     r18.0<1;0>:f      r16.2<0>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r105.0<1;0>:f     r19.0<1;0>:f      r16.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r110.0<1;0>:f     r18.0<1;0>:f      r16.3<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r109.0<1;0>:f     r19.0<1;0>:f      r16.3<0>:f       {Compacted,$9.src}
        mad (8|M0)               r29.0<1>:f    r108.0<1;0>:f     r18.0<1;0>:f      r17.0<0>:f       {Compacted,$5.dst}
        mad (8|M0)               r33.0<1>:f    r107.0<1;0>:f     r19.0<1;0>:f      r17.0<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r125.0<1;0>:f     r18.0<1;0>:f      r17.1<0>:f       {Compacted,$10.src}
        mad (8|M0)               acc2.0<1>:f   r124.0<1;0>:f     r19.0<1;0>:f      r17.1<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        mad (8|M0)               r10.0<1>:f    r123.0<1;0>:f     r18.0<1;0>:f      r24.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               r34.0<1>:f    r122.0<1;0>:f     r19.0<1;0>:f      r24.0<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r121.0<1;0>:f     r18.0<1;0>:f      r12.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               r36.0<1>:f    r120.0<1;0>:f     r19.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r11.0<1;0>:f      r22.0<1;0>:f      r24.2<0>:f       {Compacted,$12.dst}
        mad (8|M0)               r39.0<1>:f    r2.0<1;0>:f       r22.0<1;0>:f      r24.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r23.0<1;0>:f      r24.3<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    acc1.0<1;0>:f     r22.0<1;0>:f      r24.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r6.0<1;0>:f       r23.0<1;0>:f      r24.2<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    acc0.0<1;0>:f     r22.0<1;0>:f      r24.5<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r9.0<1;0>:f       r23.0<1;0>:f      r24.5<0>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r29.0<1;0>:f      r22.0<1;0>:f      r24.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r25.0<1;0>:f      r23.0<1;0>:f      r24.4<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    acc2.0<1;0>:f     r23.0<1;0>:f      r24.7<0>:f       {Compacted,$13.src}
        mad (8|M0)               r18.0<1>:f    r3.0<1;0>:f       r22.0<1;0>:f      r24.7<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r33.0<1;0>:f      r23.0<1;0>:f      r24.6<0>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r10.0<1;0>:f      r22.0<1;0>:f      r28.0<0>:f       {Compacted,$8.dst}
        mad (8|M0)               r2.0<1>:f     r35.0<1;0>:f      r22.0<1;0>:f      r20.0<0>:f       {Compacted,$9.dst}
        mad (8|M0)               r13.0<1>:f    r36.0<1;0>:f      r23.0<1;0>:f      r20.0<0>:f       {Compacted}
        mad (8|M0)               r6.0<1>:f     r34.0<1;0>:f      r23.0<1;0>:f      r28.0<0>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r38.0<1;0>:f      r26.0<1;0>:f      r28.2<0>:f       {Compacted,$1.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r27.0<1;0>:f      r28.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r27.0<1;0>:f      r28.2<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r39.0<1;0>:f      r26.0<1;0>:f      r28.3<0>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r41.0<1;0>:f      r26.0<1;0>:f      r28.4<0>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r42.0<1;0>:f      r26.0<1;0>:f      r28.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r27.0<1;0>:f      r28.4<0>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r44.0<1;0>:f      r26.0<1;0>:f      r28.6<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r43.0<1;0>:f      r27.0<1;0>:f      r28.5<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r28.6<0>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r14.0<1;0>:f      r27.0<1;0>:f      r28.7<0>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r18.0<1;0>:f      r26.0<1;0>:f      r28.7<0>:f       {Compacted}
        mad (8|M0)               r23.0<1>:f    r11.0<1;0>:f      r26.0<1;0>:f      r21.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               r34.0<1>:f    r2.0<1;0>:f       r26.0<1;0>:f      r32.0<0>:f       {Compacted,$0.dst}
        mad (8|M0)               r35.0<1>:f    r13.0<1;0>:f      r27.0<1;0>:f      r32.0<0>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r6.0<1;0>:f       r27.0<1;0>:f      r21.0<0>:f       {Compacted}
        mad (8|M0)               r119.0<1>:f   r15.0<1;0>:f      r30.0<1;0>:f      r21.2<0>:f       {Compacted,$3.dst}
        mad (8|M0)               r116.0<1>:f   acc3.0<1;0>:f     r31.0<1;0>:f      r21.3<0>:f       {Compacted}
        mad (8|M0)               r118.0<1>:f   acc1.0<1;0>:f     r31.0<1;0>:f      r21.2<0>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   r9.0<1;0>:f       r30.0<1;0>:f      r21.3<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r25.0<1;0>:f      r30.0<1;0>:f      r21.4<0>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   r8.0<1;0>:f       r30.0<1;0>:f      r21.5<0>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   acc0.0<1;0>:f     r31.0<1;0>:f      r21.4<0>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r24.0<1;0>:f      r30.0<1;0>:f      r21.6<0>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r10.0<1;0>:f      r31.0<1;0>:f      r21.5<0>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r21.6<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r22.0<1;0>:f      r31.0<1;0>:f      r21.7<0>:f       {Compacted}
        mad (8|M0)               r125.0<1>:f   r20.0<1;0>:f      r30.0<1;0>:f      r21.7<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r23.0<1;0>:f      r30.0<1;0>:f      r32.7<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r34.0<1;0>:f      r30.0<1;0>:f      r37.0<0>:f       {Compacted,$13.dst}
        mad (8|M0)               r120.0<1>:f   r35.0<1;0>:f      r31.0<1;0>:f      r37.0<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r16.0<1;0>:f      r31.0<1;0>:f      r32.7<0>:f       {Compacted}
(f1.1)  goto (8|M0)                          L9200                  L9200                
L9152:
(W)     mov (1|M0)               r4.6<1>:d     r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r4.5<1>:d     r4.7<0;1,0>:d                   
(W)     jmpi                                 L7616                                
L9200:
        join (8|M0)                          L9424                                
L9216:
        mov (8|M0)               r61.0<1>:ud   r119.0<1;1,0>:ud                
        mov (8|M0)               r62.0<1>:ud   r118.0<1;1,0>:ud                
        mov (8|M0)               r63.0<1>:ud   r117.0<1;1,0>:ud                
        mov (8|M0)               r64.0<1>:ud   r116.0<1;1,0>:ud                
        mov (8|M0)               r65.0<1>:ud   r106.0<1;1,0>:ud                
        mov (8|M0)               r66.0<1>:ud   r105.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r67.0<1>:ud   r110.0<1;1,0>:ud                
        mov (8|M0)               r68.0<1>:ud   r109.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r69.0<1>:f    r108.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r70.0<1>:f    r107.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r71.0<1>:f    r125.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r72.0<1>:f    r124.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r73.0<1>:f    r123.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r74.0<1>:f    r122.0<1;1,0>:f                  {Compacted,F@6}
        mov (8|M0)               r80.0<1>:f    r121.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r81.0<1>:f    r120.0<1;1,0>:f                  {Compacted}
        goto (8|M0)                          L9424                  L9640                
L9424:
        join (8|M0)                          L9640                                
L9440:
        mov (8|M0)               r61.0<1>:ud   r119.0<1;1,0>:ud                
        mov (8|M0)               r62.0<1>:ud   r118.0<1;1,0>:ud                
        mov (8|M0)               r63.0<1>:ud   r117.0<1;1,0>:ud                
        mov (8|M0)               r64.0<1>:ud   r116.0<1;1,0>:ud                
        mov (8|M0)               r65.0<1>:ud   r106.0<1;1,0>:ud                
        mov (8|M0)               r66.0<1>:ud   r105.0<1;1,0>:ud                
        mov (8|M0)               r67.0<1>:ud   r110.0<1;1,0>:ud                
        mov (8|M0)               r68.0<1>:f    r109.0<1;1,0>:f                  {Compacted,I@7}
        mov (8|M0)               r69.0<1>:f    r108.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r70.0<1>:f    r107.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r71.0<1>:f    r125.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r72.0<1>:f    r124.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r73.0<1>:f    r123.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r74.0<1>:f    r122.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r80.0<1>:f    r121.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r81.0<1>:f    r120.0<1;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.4<1>:d     0:w                              
L9640:
        join (8|M0)                          L10272                                
L9656:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r4.4<0;1,0>:ud    r4.0<0;1,0>:ud   {I@2}
(~f1.1) goto (8|M0)                          L10128                  L10128                
L9688:
(W)     shl (1|M0)               r2.0<1>:d     r4.4<0;1,0>:d     2:w               {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     10336:w               {I@1}
(W)     shl (1|M0)               r2.0<1>:d     r4.4<0;1,0>:d     5:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     8192:w               {I@1}
(W)     add (1|M0)               r4.4<1>:d     r4.4<0;1,0>:d     1:w              
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r16      r3      null:0  0x0            0x0210C500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r4.4<0;1,0>:ud    r4.0<0;1,0>:ud   {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r75.14<0;1,0>:uw {Compacted,$4.dst}
(W)     mach (1|M0)              r7.0<1>:d     r6.0<0;1,0>:d     r75.7<0;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r5.7<1>:d     r7.0<0;1,0>:d     r76.1<0;1,0>:d   {I@1}
(W)     shl (1|M0)               r8.0<1>:d     r5.7<0;1,0>:d     3:w               {Compacted,I@1}
(W)     shr (1|M0)               r9.1<1>:ud    r5.7<0;1,0>:ud    29:w               {$11.src}
(W)     addc (1|M0)              r9.0<1>:ud    r8.0<0;1,0>:ud    r76.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (1|M0)               r11.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r11.1<2>:ud   r10.0<0;0>:ud     r9.1<0;0>:ud      r4.1<0>:ud       {I@1}
(W)     mov (2|M0)               r12.0<1>:ud   r11.0<1;1,0>:ud                  {A@1}
(W)     send.ugm (1|M0)          r14      r12     null:0  0x0            0x0220D580           {A@1,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,$1.dst}
        mad (8|M0)               r61.0<1>:f    r61.0<1;0>:f      r14.0<1;0>:f      r16.0<0>:f       {Compacted,$12.dst}
        mad (8|M0)               r62.0<1>:f    r62.0<1;0>:f      r15.0<1;0>:f      r16.0<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    r63.0<1;0>:f      r14.0<1;0>:f      r16.1<0>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    r64.0<1;0>:f      r15.0<1;0>:f      r16.1<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r65.0<1;0>:f      r14.0<1;0>:f      r16.2<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f      r15.0<1;0>:f      r16.2<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r14.0<1;0>:f      r16.3<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r68.0<1;0>:f      r15.0<1;0>:f      r16.3<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r69.0<1;0>:f      r14.0<1;0>:f      r16.4<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r70.0<1;0>:f      r15.0<1;0>:f      r16.4<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    r71.0<1;0>:f      r14.0<1;0>:f      r16.5<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r72.0<1;0>:f      r15.0<1;0>:f      r16.5<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r73.0<1;0>:f      r14.0<1;0>:f      r16.6<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      r15.0<1;0>:f      r16.6<0>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      r14.0<1;0>:f      r16.7<0>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      r15.0<1;0>:f      r16.7<0>:f       {Compacted}
(f1.0)  goto.b (8|M0)                        L10128                  L9688                
L10128:
        join (8|M0)                          L10272                                
L10144:
(W)     send.slm (1|M0)          r2       r82     null:0  0x0            0x0210001F           {$3} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$2.src}
(W)     mov (2|M0)               r3.10<1>:ub   r82.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$3.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r76.0<1>:d    r76.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r76.0<0;1,0>:ud   r75.4<0;1,0>:ud  {I@1}
(f1.0)  goto.b (8|M0)                        L10272                  L3008                
L10272:
        join (8|M0)                          L13656                                
L10288:
(W)     shl (1|M0)               r4.1<1>:d     r75.2<0;1,0>:d    3:w              
(W)     shl (1|M0)               r4.4<1>:d     r76.3<0;1,0>:d    4:w              
(W)     mul (1|M0)               acc0.0<1>:d   r4.1<0;1,0>:d     r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r8.0<1>:d     r4.1<0;1,0>:d     r5.6<0;1,0>:d   
(W)     mov (1|M0)               r4.0<1>:d     r4.2<0;1,0>:d                   
        sync.allrd                           ($2,$4,$6,$7,$8,$9,$10,$13)                
(W)     add3 (1|M0)              r2.0<1>:d     r8.0<0;0>:d       r75.1<0;0>:d      r75.0<0>:d       {I@2}
(W)     mov (1|M0)               r75.2<1>:d    r4.3<0;1,0>:d                   
(W)     mul (1|M0)               r4.5<1>:d     r2.0<0;1,0>:d     258:w               {Compacted,I@2}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
        sync.allrd                           ($3,$11,$14,$15)                
(W)     add (1|M0)               r3.0<1>:d     r4.5<0;1,0>:d     r4.4<0;1,0>:d    {I@2}
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r3.0<0;1,0>:ud    30:w               {$0.src}
(W)     addc (1|M0)              r6.0<1>:ud    r3.1<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.src}
(W)     mov (1|M0)               r6.2<2>:d     r6.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r6.3<2>:ud    r7.0<0;0>:ud      r5.7<0;0>:ud      r75.2<0>:ud      {I@2}
(W)     mov (2|M0)               r9.0<1>:ud    r6.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r61:2   0x0            0x0200C784           {A@1,$6} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(~f0.1) goto (8|M0)                          L10792                  L10792                
L10600:
(W)     mov (1|M0)               r3.0<1>:ud    0x2820:uw                             
(W)     add (1|M0)               r2.0<1>:d     r4.5<0;1,0>:d     256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2800:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r2.1<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$7.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r5.7<0;0>:ud      r75.2<0>:ud      {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L10792:
        join (8|M0)                          L13656                                
L10808:
(W)     add (1|M0)               r2.0<1>:d     r4.1<0;1,0>:d     1:w               {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r8.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r3.0<1>:d     r8.0<0;0>:d       r75.1<0;0>:d      r75.0<0>:d       {I@1}
(W)     mul (1|M0)               r4.2<1>:d     r3.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     add (1|M0)               r5.7<1>:d     r4.2<0;1,0>:d     r4.4<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r5.7<0;1,0>:d     2:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     shr (1|M0)               r9.0<1>:ud    r5.7<0;1,0>:ud    30:w               {$6.src}
(W)     addc (1|M0)              r7.0<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r7.3<2>:ud    r10.0<0;0>:ud     r9.0<0;0>:ud      r75.2<0>:ud      {I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r11.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r11     r63:2   0x0            0x0200C784           {A@1,$10} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(~f0.0) goto (8|M0)                          L11208                  L11208                
L11032:
(W)     mov (1|M0)               r3.0<1>:ud    0x2824:uw                             
(W)     add (1|M0)               r2.0<1>:d     r4.2<0;1,0>:d     256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2804:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r2.1<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$11.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r5.7<0;0>:ud      r75.2<0>:ud      {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L11208:
        join (8|M0)                          L13656                                
L11224:
(W)     add (1|M0)               r2.0<1>:d     r4.1<0;1,0>:d     2:w               {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r8.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r3.0<1>:d     r8.0<0;0>:d       r75.1<0;0>:d      r75.0<0>:d       {I@1}
(W)     mul (1|M0)               r4.2<1>:d     r3.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     add (1|M0)               r5.7<1>:d     r4.2<0;1,0>:d     r4.4<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r5.7<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r9.0<1>:ud    r5.7<0;1,0>:ud    30:w               {$14.src}
(W)     addc (1|M0)              r7.0<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r7.3<2>:ud    r10.0<0;0>:ud     r9.0<0;0>:ud      r75.2<0>:ud      {I@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r11.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r11     r65:2   0x0            0x0200C784           {A@1,$15} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(~f1.1) goto (8|M0)                          L11616                  L11616                
L11440:
(W)     mov (1|M0)               r3.0<1>:ud    0x2828:uw                             
(W)     add (1|M0)               r2.0<1>:d     r4.2<0;1,0>:d     256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2808:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r2.1<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$0.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r5.7<0;0>:ud      r75.2<0>:ud      {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L11616:
        join (8|M0)                          L13656                                
L11632:
(W)     add (1|M0)               r2.0<1>:d     r4.1<0;1,0>:d     3:w               {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     3:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r8.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r3.0<1>:d     r8.0<0;0>:d       r75.1<0;0>:d      r75.0<0>:d       {I@1}
(W)     mul (1|M0)               r4.2<1>:d     r3.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     add (1|M0)               r5.7<1>:d     r4.2<0;1,0>:d     r4.4<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r5.7<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r9.0<1>:ud    r5.7<0;1,0>:ud    30:w               {$2.src}
(W)     addc (1|M0)              r7.0<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r7.3<2>:ud    r10.0<0;0>:ud     r9.0<0;0>:ud      r75.2<0>:ud      {I@2}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (2|M0)               r11.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r11     r67:2   0x0            0x0200C784           {A@1,$3} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(~f1.0) goto (8|M0)                          L12024                  L12024                
L11848:
(W)     mov (1|M0)               r3.0<1>:ud    0x282C:uw                             
(W)     add (1|M0)               r2.0<1>:d     r4.2<0;1,0>:d     256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x280C:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r2.1<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$4.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r5.7<0;0>:ud      r75.2<0>:ud      {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L12024:
        join (8|M0)                          L13656                                
L12040:
(W)     add (1|M0)               r2.0<1>:d     r4.1<0;1,0>:d     4:w               {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     4:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r8.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r3.0<1>:d     r8.0<0;0>:d       r75.1<0;0>:d      r75.0<0>:d       {I@1}
(W)     mul (1|M0)               r4.2<1>:d     r3.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     add (1|M0)               r5.7<1>:d     r4.2<0;1,0>:d     r4.4<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r5.7<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r9.0<1>:ud    r5.7<0;1,0>:ud    30:w               {$7.src}
(W)     addc (1|M0)              r7.0<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r7.3<2>:ud    r10.0<0;0>:ud     r9.0<0;0>:ud      r75.2<0>:ud      {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r11.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r11     r69:2   0x0            0x0200C784           {A@1,$8} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(~f0.1) goto (8|M0)                          L12432                  L12432                
L12256:
(W)     mov (1|M0)               r3.0<1>:ud    0x2830:uw                             
(W)     add (1|M0)               r2.0<1>:d     r4.2<0;1,0>:d     256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2810:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r2.1<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$9.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r5.7<0;0>:ud      r75.2<0>:ud      {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L12432:
        join (8|M0)                          L13656                                
L12448:
(W)     add (1|M0)               r2.0<1>:d     r4.1<0;1,0>:d     5:w               {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     5:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r8.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r3.0<1>:d     r8.0<0;0>:d       r75.1<0;0>:d      r75.0<0>:d       {I@1}
(W)     mul (1|M0)               r4.2<1>:d     r3.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     add (1|M0)               r5.7<1>:d     r4.2<0;1,0>:d     r4.4<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r5.7<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r9.0<1>:ud    r5.7<0;1,0>:ud    30:w               {$11.src}
(W)     addc (1|M0)              r7.0<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r7.3<2>:ud    r10.0<0;0>:ud     r9.0<0;0>:ud      r75.2<0>:ud      {I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (2|M0)               r11.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r11     r71:2   0x0            0x0200C784           {A@1,$12} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(~f0.0) goto (8|M0)                          L12840                  L12840                
L12664:
(W)     mov (1|M0)               r3.0<1>:ud    0x2834:uw                             
(W)     add (1|M0)               r2.0<1>:d     r4.2<0;1,0>:d     256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2814:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r2.1<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$13.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r5.7<0;0>:ud      r75.2<0>:ud      {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L12840:
        join (8|M0)                          L13656                                
L12856:
(W)     add (1|M0)               r2.0<1>:d     r4.1<0;1,0>:d     6:w               {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     6:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r8.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r3.0<1>:d     r8.0<0;0>:d       r75.1<0;0>:d      r75.0<0>:d       {I@1}
(W)     mul (1|M0)               r4.2<1>:d     r3.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     add (1|M0)               r5.7<1>:d     r4.2<0;1,0>:d     r4.4<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r5.7<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r9.0<1>:ud    r5.7<0;1,0>:ud    30:w               {$15.src}
(W)     addc (1|M0)              r7.0<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r7.3<2>:ud    r10.0<0;0>:ud     r9.0<0;0>:ud      r75.2<0>:ud      {I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r11.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r11     r73:2   0x0            0x0200C784           {A@1,$0} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(~f1.1) goto (8|M0)                          L13248                  L13248                
L13072:
(W)     mov (1|M0)               r3.0<1>:ud    0x2838:uw                             
(W)     add (1|M0)               r2.0<1>:d     r4.2<0;1,0>:d     256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2818:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r2.1<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$1.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r5.7<0;0>:ud      r75.2<0>:ud      {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L13248:
        join (8|M0)                          L13656                                
L13264:
(W)     add (1|M0)               r2.0<1>:d     r4.1<0;1,0>:d     7:w               {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     7:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r8.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r3.0<1>:d     r8.0<0;0>:d       r75.1<0;0>:d      r75.0<0>:d       {I@1}
(W)     mul (1|M0)               r4.1<1>:d     r3.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     add (1|M0)               r5.7<1>:d     r4.1<0;1,0>:d     r4.4<0;1,0>:d    {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r5.7<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r9.0<1>:ud    r5.7<0;1,0>:ud    30:w               {$3.src}
(W)     addc (1|M0)              r7.0<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r7.3<2>:ud    r10.0<0;0>:ud     r9.0<0;0>:ud      r75.2<0>:ud      {I@2}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (2|M0)               r11.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r11     r80:2   0x0            0x0200C784           {A@1,$4} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(~f1.0) goto (8|M0)                          L13656                  L13656                
L13480:
(W)     mov (1|M0)               r3.0<1>:ud    0x283C:uw                             
(W)     add (1|M0)               r2.0<1>:d     r4.1<0;1,0>:d     256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x281C:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r2.1<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$6.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r5.7<0;0>:ud      r75.2<0>:ud      {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L13656:
        join (8|M0)                          L13672                                
L13672:
(W)     mov (8|M0)               r127.0<1>:f   r82.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L13696:
(W)     mov (16|M0)              null<1>:ud    0x124B0F5C:ud                             
(W)     mov (16|M0)              null<1>:ud    0x81797F1E:ud                             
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
