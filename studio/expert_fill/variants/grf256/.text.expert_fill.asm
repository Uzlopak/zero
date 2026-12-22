// As ocloc compiled it with 256 GRF per thread, SIMD8. Not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x60:ud              {I@2}
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r255.2<1>:ud  r255.2<0;0>:ud    r255.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r255    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r255    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$2.src}
(W)     send.dc0 (8|M0)          r7       r255    null:0  0x0            0x021842FD           {A@1,$3} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     cmp (8|M0)    (ne)f0.0   null<1>:d     r7.2<0;1,0>:d     1:w               {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r3.0<1>:d     r2.6<0;1,0>:d                    {I@3}
(f0.0)  goto (8|M0)                          L624                  L624                
L392:
(W)     mov (1|M0)               r3.1<1>:d     r6.4<0;1,0>:d                    {$2.dst}
(W)     mov (1|M0)               r3.2<1>:d     r6.5<0;1,0>:d                   
(W)     addc (1|M0)              r8.0<1>:ud    r3.1<0;1,0>:ud    0xC00:ud              {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r10.1<2>:ud   r9.0<0;1,0>:ud    r3.2<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r11      r10     null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    r11.0<0;1,0>:ud  {$4.dst}
(~f1.1) goto (8|M0)                          L624                  L3232                
L520:
(W)     add (1|M0)               r3.3<1>:d     r3.0<0;1,0>:d     512:w               {Compacted}
(W)     shl (1|M0)               r3.4<1>:d     r3.3<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r3.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r12.0<1>:ud   r3.4<0;1,0>:ud    r3.1<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r12.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r16.1<2>:ud   r14.0<0;0>:ud     r8.1<0;0>:ud      r3.2<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r3       r16     null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
L624:
        join (8|M0)                          L3232                                
L640:
(W)     shl (1|M0)               r3.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,$5.dst}
(W)     add (1|M0)               r3.6<1>:d     r3.0<0;1,0>:d     256:w               {Compacted}
(W)     shr (1|M0)               r8.2<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$2.dst}
(W)     addc (1|M0)              r13.0<1>:ud   r3.5<0;1,0>:ud    r6.4<0;1,0>:ud   {AccWrEn,I@3}
(W)     shl (1|M0)               r3.7<1>:d     r3.6<0;1,0>:d     2:w               {I@3}
(W)     shr (1|M0)               r8.3<1>:ud    r3.6<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r19.0<1>:ud   r3.7<0;1,0>:ud    r6.4<0;1,0>:ud   {AccWrEn,I@3}
(W)     mov (1|M0)               r18.0<2>:f    r13.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r18.1<2>:ud   r15.0<0;0>:ud     r8.2<0;0>:ud      r6.5<0>:ud       {I@2}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r20.0<2>:f    r19.0<0;1,0>:f                   {Compacted,I@3}
(W)     send.ugm (1|M0)          r17      r18     null:0  0x0            0x02108580           {A@2,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add3 (1|M0)              r20.1<2>:ud   r22.0<0;0>:ud     r8.3<0;0>:ud      r6.5<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r21      r20     null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$7.dst}
(W)     or (1|M0)                r7.6<1>:d     r17.0<0;1,0>:d    r21.0<0;1,0>:d   {Compacted,$6.dst}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r7.6<0;1,0>:d     0:w               {I@1}
(f1.0)  goto (8|M0)                          L3232                  L3232                
L888:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r21.0<0;1,0>:d    0:w              
(W)     mov (1|M0)               r7.7<1>:d     r2.1<0;1,0>:d                   
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r17.0<0;1,0>:d    0:w              
(f1.1)  goto (8|M0)                          L1256                  L1256                
L952:
(W)     mul (1|M0)               acc0.0<1>:ud  r4.3<0;1,0>:ud    r7.14<0;1,0>:uw  {I@3}
        mov (8|M0)               r25.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mach (1|M0)              r24.0<1>:ud   r4.3<0;1,0>:ud    r7.7<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r23.0<0;1,0>:ud   r25.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        or (8|M0)     (eq)f1.0   null<1>:d     r26.0<1;1,0>:d    r4.0<0;1,0>:d    {I@1}
        add (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud  r24.0<0;1,0>:ud 
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:d     r27.0<1;1,0>:d    0:w               {I@1}
(~f1.0) goto (8|M0)                          L1192                  L1192                
L1080:
(W)     add (1|M0)               r8.4<1>:d     r17.0<0;1,0>:d    -1:w               {Compacted}
(W)     add (1|M0)               r28.0<1>:d    r3.0<0;1,0>:d     1:w               {Compacted}
(W)     shl (1|M0)               r8.5<1>:d     r8.4<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r10.2<1>:ud   r8.4<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r29.0<1>:ud   r8.5<0;1,0>:ud    r6.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r30.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r32.0<2>:f    r29.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r32.1<2>:ud   r30.0<0;0>:ud     r10.2<0;0>:ud     r6.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r32     r28:1   0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L1192:
        join (8|M0)                          L1256                                
L1208:
(W)     cmp (1|M0)    (eq)f0.1   null<1>:d     r7.2<0;1,0>:d     2:w              
(W&~f0.1) sel (1|M0)             r8.6<1>:d     r21.0<0;1,0>:d    0:w              
        goto (8|M0)                          L1256                  L1344                
L1256:
        join (8|M0)                          L1344                                
L1272:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r17.0<0;1,0>:d    0:w              
(W&f0.1) cmp (8|M0)   (eq)f0.1   null<1>:d     r7.2<0;1,0>:d     2:w              
(f0.1)  goto (8|M0)                          L1344                  L3232                
L1320:
(W)     cmp (1|M0)    (eq)f0.0   null<1>:d     r7.2<0;1,0>:d     2:w               {Compacted}
(W&~f0.0) sel (1|M0)             r8.6<1>:d     r21.0<0;1,0>:d    0:w              
L1344:
        join (8|M0)                          L3232                                
L1360:
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r7.14<0;1,0>:uw 
(W)     mach (1|M0)              r33.0<1>:d    r4.3<0;1,0>:d     r7.7<0;1,0>:d   
        add3 (8|M0)              r31.0<1>:d    r33.0<0;0>:d      r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r31.0<1;1,0>:ud   r7.1<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L3232                  L3232                
L1440:
(W)     shl (1|M0)               r9.2<1>:d     r7.0<0;1,0>:d     1:w               {Compacted}
(W)     add (1|M0)               r8.7<1>:d     r17.0<0;1,0>:d    -1:w               {Compacted}
(W)     add (1|M0)               r9.1<1>:d     r8.6<0;1,0>:d     -1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r8.6<0;1,0>:d     0:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r17.0<0;1,0>:d    0:w              
(W)     add (1|M0)               r9.3<1>:d     r9.2<0;1,0>:d     r7.1<0;1,0>:d    {I@5}
(W)     mul (2|M0)               acc0.0<1>:d   r8.7<0;1,0>:d     r7.0<2;1,0>:uw   {Compacted,I@5}
(W)     mov (1|M0)               r9.4<1>:d     r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r10.3<1>:d    r4.7<0;1,0>:d                   
(W)     mach (2|M0)              r105.0<1>:d   r8.7<0;1,0>:d     r7.0<1;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r9.1<0;1,0>:d     r9.6<0;1,0>:uw   {I@5}
(W)     mov (1|M0)               r9.5<1>:d     r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r10.4<1>:d    r5.1<0;1,0>:d                   
(W)     mach (1|M0)              r34.0<1>:d    r9.1<0;1,0>:d     r9.3<0;1,0>:d   
(W)     mul (2|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r7.0<2;1,0>:uw   {Compacted}
(W)     mov (1|M0)               r9.6<1>:d     r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r10.5<1>:d    r5.3<0;1,0>:d                   
(W)     mov (1|M0)               r9.7<1>:d     r5.6<0;1,0>:d                   
(W)     mov (1|M0)               r10.6<1>:d    r5.7<0;1,0>:d                   
(W)     mov (1|M0)               r10.7<1>:d    r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r11.1<1>:f    r6.1<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r11.2<1>:d    r5.4<0;1,0>:d                   
(W)     mov (1|M0)               r11.3<1>:d    r5.5<0;1,0>:d                   
(W)     mov (1|M0)               r11.4<1>:d    r6.2<0;1,0>:d                   
(W)     mov (1|M0)               r11.5<1>:d    r6.3<0;1,0>:d                   
(W&~f0.1) cmp (8|M0)  (eq)f0.1   null<1>:d     r17.0<0;1,0>:d    0:w              
(W&~f0.0) cmp (8|M0)  (ne)f0.0   null<1>:d     r7.2<0;1,0>:d     1:w              
(W)     mach (2|M0)              r110.0<1>:d   r3.0<0;1,0>:d     r7.0<1;1,0>:d    {Compacted}
L1832:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r31.0<1;1,0>:ud   r7.0<0;1,0>:ud  
        add (8|M0)               r35.0<1>:d    r105.1<0;1,0>:d   r31.0<1;1,0>:d   {Compacted}
        add (8|M0)               r36.0<1>:d    r34.0<0;1,0>:d    r31.0<1;1,0>:d   {Compacted}
(~f1.0) goto (8|M0)                          L2640                  L2640                
L1880:
        shl (8|M0)               r38.0<1>:d    r36.0<1;1,0>:d    4:w               {Compacted,I@2}
        add (8|M0)               r37.0<1>:d    r105.0<0;1,0>:d   r31.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r44.0<1>:ud   r36.0<1;1,0>:ud   28:w              
        add (8|M0)               r56.0<1>:d    r36.0<1;1,0>:d    r7.0<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.1   r47.0<1>:d    r8.6<0;1,0>:d     0:w              
        addc (8|M0)              r39.0<1>:ud   r38.0<1;1,0>:ud   r9.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        shl (8|M0)               r41.0<1>:d    r37.0<1;1,0>:d    4:w               {Compacted,I@5}
        shr (8|M0)               acc2.0<1>:ud  r37.0<1;1,0>:ud   28:w              
        shl (8|M0)               r43.0<1>:d    r56.0<1;1,0>:d    4:w               {Compacted,I@5}
        shr (8|M0)               acc4.0<1>:ud  r56.0<1;1,0>:ud   28:w              
        add3 (8|M0)              r40.0<1>:ud   acc0.0<1;0>:ud    r44.0<1;0>:ud     r10.3<0>:ud     
        addc (8|M0)              r42.0<1>:ud   r41.0<1;1,0>:ud   r9.5<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        cmp (8|M0)    (eq)f1.0   r50.0<1>:d    r8.6<0;1,0>:d     0:w              
        cmp (8|M0)    (eq)f1.1   r62.0<1>:d    r8.6<0;1,0>:d     0:w              
        cmp (8|M0)    (eq)f1.0   r66.0<1>:d    r8.6<0;1,0>:d     0:w              
        mov (8|M0)               r113.0<1>:f   r39.0<1;1,0>:f                   {Compacted}
        add3 (8|M0)              r46.0<1>:ud   acc0.0<1;0>:ud    acc2.0<1;0>:ud    r10.4<0>:ud     
        addc (8|M0)              r55.0<1>:ud   r43.0<1;1,0>:ud   r9.4<0;1,0>:ud   {AccWrEn,Compacted,I@7}
        bfn.0xD8 (8|M0)          r111.0<1>:ud  r47.0<1;0>:ud     r42.0<1;0>:ud     r113.0<1>:ud     {A@1} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r114.0<1>:ud  r50.0<1;0>:ud     r46.0<1;0>:ud     r40.0<1>:ud      {I@3} // s0&s1|~s0&s2
        add3 (8|M0)              r57.0<1>:ud   acc0.0<1;0>:ud    acc4.0<1;0>:ud    r10.3<0>:ud     
        addc (8|M0)              r58.0<1>:ud   r41.0<1;1,0>:ud   r9.6<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r116.0<1>:f   r55.0<1;1,0>:f                   {Compacted,I@5}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r48.0<2>:ud   r111.0<1;1,0>:ud                 {I@4}
        mov (8|M0)               r48.1<2>:ud   r114.0<1;1,0>:ud                 {I@4}
        add3 (8|M0)              r60.0<1>:ud   acc0.0<1;0>:ud    acc2.0<1;0>:ud    r10.5<0>:ud     
        bfn.0xD8 (8|M0)          r115.0<1>:ud  r62.0<1;0>:ud     r58.0<1;0>:ud     r116.0<1>:ud     {A@1} // s0&s1|~s0&s2
        send.ugm (8|M0)          r51      r48     null:0  0x0            0x04403580           {A@3,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        bfn.0xD8 (8|M0)          r117.0<1>:ud  r66.0<1;0>:ud     r60.0<1;0>:ud     r57.0<1>:ud      {I@2} // s0&s1|~s0&s2
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r63.0<2>:ud   r115.0<1;1,0>:ud                 {I@2}
        mov (8|M0)               r63.1<2>:ud   r117.0<1;1,0>:ud                 {I@2}
        send.ugm (8|M0)          r67      r63     null:0  0x0            0x04403580           {A@1,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
(f0.1)  goto (8|M0)                          L2432                  L2432                
L2336:
        mov (8|M0)               r71.0<2>:d    r42.0<1;1,0>:d                   {$11.src}
        mov (8|M0)               r73.0<2>:d    r58.0<1;1,0>:d                   {$12.src}
        mov (8|M0)               r71.1<2>:d    r46.0<1;1,0>:d                  
        mov (8|M0)               r73.1<2>:d    r60.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r71     r51:4   0x0            0x04003584           {A@2,$11} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          null     r73     r67:4   0x0            0x04003584           {A@1,$12} // wr:2+4, rd:0; store.ugm.d32x4.a64
L2432:
        join (8|M0)                          L2640                                
L2448:
(~f0.0) goto (8|M0)                          L2640                  L2640                
L2464:
        add (8|M0)               r61.0<1>:d    r110.0<0;1,0>:d   r31.0<1;1,0>:d   {Compacted}
        shl (8|M0)               r59.0<1>:d    r61.0<1;1,0>:d    4:w               {Compacted,I@1}
        shr (8|M0)               r61.0<1>:ud   r61.0<1;1,0>:ud   28:w              
        addc (8|M0)              r65.0<1>:ud   r59.0<1;1,0>:ud   r9.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r75.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r78.0<1>:ud   r59.0<1;1,0>:ud   r10.7<0;1,0>:ud  {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r76.1<2>:ud   r75.0<1;0>:ud     r61.0<1;0>:ud     r10.6<0>:ud      {I@2}
        mov (8|M0)               r79.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r76.0<2>:d    r65.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r80.1<2>:ud   r79.0<1;0>:ud     r61.0<1;0>:ud     r11.1<0>:ud      {I@2}
        mov (8|M0)               r80.0<2>:d    r78.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r76     r51:4   0x0            0x04003584           {A@3,$11} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          null     r80     r67:4   0x0            0x04003584           {A@1,$12} // wr:2+4, rd:0; store.ugm.d32x4.a64
L2640:
        join (8|M0)                          L3232                                
L2656:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r8.6<0;1,0>:d     0:w              
(f1.1)  goto (8|M0)                          L2928                  L2928                
L2688:
        add (8|M0)               r84.0<1>:d    r36.0<1;1,0>:d    r9.2<0;1,0>:d    {Compacted}
        shl (8|M0)               r82.0<1>:d    r84.0<1;1,0>:d    4:w               {Compacted,I@1}
        shr (8|M0)               r84.0<1>:ud   r84.0<1;1,0>:ud   28:w              
        addc (8|M0)              r83.0<1>:ud   r82.0<1;1,0>:ud   r9.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r88.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r85.1<2>:ud   r88.0<1;0>:ud     r84.0<1;0>:ud     r10.3<0>:ud      {I@1}
        mov (8|M0)               r85.0<2>:d    r83.0<1;1,0>:d                  
        send.ugm (8|M0)          r89      r85     null:0  0x0            0x04403580           {A@1,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
(f0.1)  goto (8|M0)                          L2928                  L3040                
L2808:
        shl (8|M0)               r87.0<1>:d    r35.0<1;1,0>:d    4:w               {Compacted}
        shr (8|M0)               r93.0<1>:ud   r35.0<1;1,0>:ud   28:w              
        addc (8|M0)              r94.0<1>:ud   r87.0<1;1,0>:ud   r11.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r98.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r95.1<2>:ud   r98.0<1;0>:ud     r93.0<1;0>:ud     r11.3<0>:ud      {I@1}
        mov (8|M0)               r95.0<2>:d    r94.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (8|M0)          null     r95     r89:4   0x0            0x04003584           {A@1,$9} // wr:2+4, rd:0; store.ugm.d32x4.a64
        goto (8|M0)                          L2928                  L3040                
L2928:
        join (8|M0)                          L3040                                
L2944:
        shl (8|M0)               r97.0<1>:d    r35.0<1;1,0>:d    4:w               {Compacted}
        shr (8|M0)               r100.0<1>:ud  r35.0<1;1,0>:ud   28:w              
        addc (8|M0)              r99.0<1>:ud   r97.0<1;1,0>:ud   r11.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r106.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r101.1<2>:ud  r106.0<1;0>:ud    r100.0<1;0>:ud    r11.3<0>:ud      {I@1}
        mov (8|M0)               r101.0<2>:d   r99.0<1;1,0>:d                  
        send.ugm (8|M0)          r89      r101    null:0  0x0            0x04403580           {A@1,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
L3040:
        join (8|M0)                          L3232                                
L3056:
(~f0.0) goto (8|M0)                          L3176                  L3176                
L3072:
        add (8|M0)               r112.0<1>:d   r110.1<0;1,0>:d   r31.0<1;1,0>:d   {Compacted}
        shl (8|M0)               r103.0<1>:d   r112.0<1;1,0>:d   4:w               {Compacted,I@1}
        shr (8|M0)               r112.0<1>:ud  r112.0<1;1,0>:ud  28:w              
        addc (8|M0)              r104.0<1>:ud  r103.0<1;1,0>:ud  r11.4<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r107.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r108.1<2>:ud  r107.0<1;0>:ud    r112.0<1;0>:ud    r11.5<0>:ud      {I@1}
        mov (8|M0)               r108.0<2>:d   r104.0<1;1,0>:d                 
        send.ugm (8|M0)          null     r108    r89:4   0x0            0x04003584           {A@1,$10} // wr:2+4, rd:0; store.ugm.d32x4.a64
L3176:
        join (8|M0)                          L3232                                
L3192:
        add (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    r7.3<0;1,0>:d    {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r31.0<1;1,0>:ud   r7.1<0;1,0>:ud   {I@1}
(f1.0)  goto.b (8|M0)                        L3232                  L1832                
L3232:
        join (8|M0)                          L3248                                
L3248:
(W)     mov (8|M0)               r255.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3272:
(W)     mov (16|M0)              null<1>:ud    0x3F44F474:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC891A242:ud                             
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
