L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x60:ud              {I@2}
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
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$2.src}
(W)     send.dc0 (8|M0)          r7       r127    null:0  0x0            0x021842FD           {A@1,$3} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r21.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$3.dst}
// Mode 1 indexes compact misses. Modes 0 and 2 gather verification rows.
(W)     cmp (8|M0)    (ne)f0.1   null<1>:d     r7.2<0;1,0>:d     1:w               {A@1}
(W)     mov (1|M0)               r24.0<1>:d    r21.6<0;1,0>:d                   {I@3}
(f0.1)  goto (8|M0)                          L616                  L616                
L384:
(W)     mov (1|M0)               r24.1<1>:d    r6.4<0;1,0>:d                    {$2.dst}
(W)     mov (1|M0)               r24.2<1>:d    r6.5<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$0.dst}
(W)     addc (1|M0)              r2.0<1>:ud    r24.1<0;1,0>:ud   0xC00:ud              {AccWrEn,I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.dst}
(W)     mov (1|M0)               r8.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r3.0<0;1,0>:ud    r24.2<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r24.0<0;1,0>:ud   r9.0<0;1,0>:ud   {$4.dst}
(~f1.0) goto (8|M0)                          L616                  L2992                
L520:
(W)     add (1|M0)               r2.0<1>:d     r24.0<0;1,0>:d    512:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r9.0<1>:ud    r3.0<0;1,0>:ud    r24.1<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r24.2<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r24      r12     null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
L616:
        join (8|M0)                          L2992                                
L632:
        sync.nop                             null                             {Compacted,$5.dst}
(W)     shl (1|M0)               r2.0<1>:d     r24.0<0;1,0>:d    2:w               {Compacted,$0.dst}
(W)     add (1|M0)               r3.0<1>:d     r24.0<0;1,0>:d    256:w               {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     addc (1|M0)              r8.0<1>:ud    r2.0<0;1,0>:ud    r6.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r9.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r6.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r12.0<1>:ud   r24.0<0;1,0>:ud   30:w              
(W)     shr (1|M0)               r13.0<1>:ud   r3.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r8.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r18.0<2>:f    r11.0<0;1,0>:f                   {Compacted,I@4}
(W)     add3 (1|M0)              r16.1<2>:ud   r10.0<0;0>:ud     r12.0<0;0>:ud     r6.5<0>:ud       {I@3}
(W)     add3 (1|M0)              r18.1<2>:ud   r14.0<0;0>:ud     r13.0<0;0>:ud     r6.5<0>:ud       {I@2}
(W)     send.ugm (1|M0)          r25      r16     null:0  0x0            0x02108580           {A@2,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r38      r18     null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$7.dst}
(W)     or (1|M0)                r19.0<1>:d    r25.0<0;1,0>:d    r38.0<0;1,0>:d   {Compacted,$6.dst}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r19.0<0;1,0>:d    0:w               {I@1}
(f0.0)  goto (8|M0)                          L2992                  L2992                
L880:
// For compact miss lists f0.1 starts clear. Write logical scratch only for
// overflow (slot r25.0 == 0). Verify starts with f0.1 set and keeps all rows.
(W&~f0.1) cmp (8|M0)  (eq)f0.1   null<1>:d     r25.0<0;1,0>:d    0:w
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r38.0<0;1,0>:d    0:w              
(W)     mov (1|M0)               r24.3<1>:d    r21.1<0;1,0>:d                  
(W&~f0.0) cmp (8|M0)  (eq)f0.0   null<1>:d     r25.0<0;1,0>:d    0:w              
(f0.0)  goto (8|M0)                          L1176                  L1176                
L944:
(W)     mul (1|M0)               acc0.0<1>:ud  r4.3<0;1,0>:ud    r24.6<0;1,0>:uw  {I@3}
(W)     mach (1|M0)              r3.0<1>:ud    r4.3<0;1,0>:ud    r24.3<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r8.0<1>:d     r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r2.0<0;1,0>:ud    r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        or (8|M0)     (eq)f1.1   null<1>:d     r9.0<1;1,0>:d     r4.0<0;1,0>:d    {I@1}
        add (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud  r3.0<0;1,0>:ud  
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@1}
(~f1.1) goto (8|M0)                          L1176                  L1176                
L1072:
(W)     add (1|M0)               r3.0<1>:d     r25.0<0;1,0>:d    -1:w               {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r24.0<0;1,0>:d    1:w               {Compacted}
(W)     shl (1|M0)               r7.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r11.0<1>:ud   r7.6<0;1,0>:ud    r6.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r14.0<2>:f    r11.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r14.1<2>:ud   r12.0<0;0>:ud     r10.0<0;0>:ud     r6.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r14     r2:1    0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L1176:
        join (8|M0)                          L2992                                
L1192:
// Direct verification: the slot already contains the new row. Skip overflow
// (already in logical scratch), and treat each remaining source as a hit.
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r7.2<0;1,0>:d    2:w
(W&f1.1) mov (1|M0)              r38.0<1>:d    0:w
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r38.0<0;1,0>:d   0:w               {I@1}
(W&~f0.0) cmp (8|M0)  (eq)f0.0   null<1>:d     r25.0<0;1,0>:d   0:w
(W&f1.1) cmp (8|M0)   (eq)f1.1   null<1>:d     r25.0<0;1,0>:d   0:w
(f1.1)  goto (8|M0)                          L2992                  L2992
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r24.6<0;1,0>:uw 
(W)     mach (1|M0)              r8.0<1>:d     r4.3<0;1,0>:d     r24.3<0;1,0>:d  
        add3 (8|M0)              r39.0<1>:d    r8.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r39.0<1;1,0>:ud   r7.1<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L2992                  L2992                
L1272:
(W)     shl (1|M0)               r24.4<1>:d    r7.0<0;1,0>:d     1:w               {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r25.0<0;1,0>:d    -1:w               {Compacted,$8.src}
(W)     add (1|M0)               r3.0<1>:d     r38.0<0;1,0>:d    -1:w               {Compacted}
(W)     add (1|M0)               r7.6<1>:d     r24.4<0;1,0>:d    r7.1<0;1,0>:d    {I@3}
(W)     mul (2|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r7.0<2;1,0>:uw   {Compacted,I@3}
(W)     mach (2|M0)              r59.0<1>:d    r2.0<0;1,0>:d     r7.0<1;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r7.12<0;1,0>:uw  {Compacted,I@3}
(W)     mach (1|M0)              r40.0<1>:d    r3.0<0;1,0>:d     r7.6<0;1,0>:d    {Compacted}
(W)     mul (2|M0)               acc0.0<1>:d   r24.0<0;1,0>:d    r7.0<2;1,0>:uw   {Compacted}
(W)     mov (1|M0)               r24.5<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r38.1<1>:d    r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r24.6<1>:d    r5.0<0;1,0>:d                   
(W)     mov (1|M0)               r38.2<1>:d    r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r24.7<1>:d    r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r38.3<1>:f    r5.3<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r25.1<1>:d    r5.6<0;1,0>:d                   
(W)     mov (1|M0)               r25.2<1>:d    r5.7<0;1,0>:d                   
(W)     mov (1|M0)               r25.3<1>:d    r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r25.4<1>:d    r6.1<0;1,0>:d                   
(W)     mov (1|M0)               r25.5<1>:d    r5.4<0;1,0>:d                   
(W)     mov (1|M0)               r25.6<1>:d    r5.5<0;1,0>:d                   
(W)     mov (1|M0)               r25.7<1>:d    r6.2<0;1,0>:d                   
(W)     mov (1|M0)               r38.4<1>:d    r6.3<0;1,0>:d                   
(W)     mach (2|M0)              r60.0<1>:d    r24.0<0;1,0>:d    r7.0<1;1,0>:d    {Compacted}
L1576:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r39.0<1;1,0>:ud   r7.0<0;1,0>:ud  
        add (8|M0)               r41.0<1>:d    r59.1<0;1,0>:d    r39.0<1;1,0>:d   {Compacted}
        add (8|M0)               r42.0<1>:d    r40.0<0;1,0>:d    r39.0<1;1,0>:d   {Compacted}
(~f1.0) goto (8|M0)                          L2384                  L2384                
L1624:
        add (8|M0)               r2.0<1>:d     r59.0<0;1,0>:d    r39.0<1;1,0>:d   {Compacted,$11.src}
        shl (8|M0)               r3.0<1>:d     r42.0<1;1,0>:d    4:w               {Compacted,I@3}
        shr (8|M0)               r8.0<1>:ud    r42.0<1;1,0>:ud   28:w               {$12.src}
        add (8|M0)               r12.0<1>:d    r42.0<1;1,0>:d    r7.0<0;1,0>:d    {Compacted}
        shl (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     4:w               {Compacted,I@4}
        addc (8|M0)              r9.0<1>:ud    r3.0<1;1,0>:ud    r24.5<0;1,0>:ud  {AccWrEn,Compacted,I@4}
        shr (8|M0)               acc2.0<1>:ud  r2.0<1;1,0>:ud    28:w              
        shl (8|M0)               r17.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@4}
        add3 (8|M0)              r13.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r38.1<0>:ud      {$10.src}
        addc (8|M0)              r43.0<1>:ud   r10.0<1;1,0>:ud   r24.6<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   28:w              
        add3 (8|M0)              r48.0<1>:ud   acc0.0<1;0>:ud    acc2.0<1;0>:ud    r38.2<0>:ud     
        addc (8|M0)              r18.0<1>:ud   r17.0<1;1,0>:ud   r24.5<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        cmp (8|M0)    (eq)f1.0   r22.0<1>:d    r38.0<0;1,0>:d    0:w              
        cmp (8|M0)    (eq)f1.1   r23.0<1>:d    r38.0<0;1,0>:d    0:w              
        add3 (8|M0)              r20.0<1>:ud   acc0.0<1;0>:ud    r12.0<1;0>:ud     r38.1<0>:ud      {I@5}
        cmp (8|M0)    (eq)f1.0   r26.0<1>:d    r38.0<0;1,0>:d    0:w              
        cmp (8|M0)    (eq)f1.1   r27.0<1>:d    r38.0<0;1,0>:d    0:w              
        addc (8|M0)              r49.0<1>:ud   r10.0<1;1,0>:ud   r24.7<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r28.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r29.0<1>:f    r18.0<1;1,0>:f                   {Compacted,I@7}
        add3 (8|M0)              r50.0<1>:ud   acc0.0<1;0>:ud    acc2.0<1;0>:ud    r38.3<0>:ud      {F@3}
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r23.0<1;0>:ud     r48.0<1;0>:ud     r13.0<1>:ud      {I@6} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r30.0<1>:ud   r22.0<1;0>:ud     r43.0<1;0>:ud     r28.0<1>:ud      {F@2} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r32.0<1>:ud   r26.0<1;0>:ud     r49.0<1;0>:ud     r29.0<1>:ud      {A@1} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r33.0<1>:ud   r27.0<1;0>:ud     r50.0<1;0>:ud     r20.0<1>:ud      {I@4} // s0&s1|~s0&s2
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r34.0<2>:ud   r30.0<1;1,0>:ud                  {I@3}
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r36.0<2>:ud   r32.0<1;1,0>:ud                  {I@3}
        mov (8|M0)               r34.1<2>:ud   r31.0<1;1,0>:ud                 
        mov (8|M0)               r36.1<2>:ud   r33.0<1;1,0>:ud                  {I@4}
        send.ugm (8|M0)          r44      r34     null:0  0x0            0x04403580           {A@2,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r51      r36     null:0  0x0            0x04403580           {A@1,$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
(f0.0)  goto (8|M0)                          L2176                  L2176                
L2080:
        mov (8|M0)               r2.0<2>:d     r43.0<1;1,0>:d                  
        mov (8|M0)               r8.0<2>:d     r49.0<1;1,0>:d                  
        mov (8|M0)               r2.1<2>:d     r48.0<1;1,0>:d                  
        mov (8|M0)               r8.1<2>:d     r50.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r2      r44:4   0x0            0x04003584           {A@2,$11} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          null     r8      r51:4   0x0            0x04003584           {A@1,$12} // wr:2+4, rd:0; store.ugm.d32x4.a64
L2176:
        join (8|M0)                          L2384                                
L2192:
(~f0.1) goto (8|M0)                          L2384                  L2384                
L2208:
        add (8|M0)               r8.0<1>:d     r60.0<0;1,0>:d    r39.0<1;1,0>:d   {Compacted,$12.src}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r25.1<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r9.0<1;1,0>:ud    r25.3<0;1,0>:ud  {AccWrEn,Compacted}
        sync.allrd                           ($9,$10,$11)                
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r25.2<0>:ud      {I@2}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r15.0<2>:d    r10.0<1;1,0>:d                  
        add3 (8|M0)              r19.1<2>:ud   r18.0<1;0>:ud     r8.0<1;0>:ud      r25.4<0>:ud      {I@2}
        mov (8|M0)               r19.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r15     r44:4   0x0            0x04003584           {A@3,$11} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          null     r19     r51:4   0x0            0x04003584           {A@1,$12} // wr:2+4, rd:0; store.ugm.d32x4.a64
L2384:
        join (8|M0)                          L2992                                
L2400:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r38.0<0;1,0>:d    0:w              
(f1.1)  goto (8|M0)                          L2672                  L2672                
L2432:
        add (8|M0)               r8.0<1>:d     r42.0<1;1,0>:d    r24.4<0;1,0>:d   {Compacted,$12.src}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r24.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r8.0<1;0>:ud      r38.1<0>:ud      {I@1}
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d                  
        send.ugm (8|M0)          r55      r13     null:0  0x0            0x04403580           {A@1,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
(f0.0)  goto (8|M0)                          L2672                  L2792                
L2552:
        shl (8|M0)               r2.0<1>:d     r41.0<1;1,0>:d    4:w               {Compacted,$11.src}
        shr (8|M0)               r8.0<1>:ud    r41.0<1;1,0>:ud   28:w              
        addc (8|M0)              r9.0<1>:ud    r2.0<1;1,0>:ud    r25.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$10.src}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r25.6<0>:ud      {I@1}
        mov (8|M0)               r15.0<2>:d    r9.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (8|M0)          null     r15     r55:4   0x0            0x04003584           {A@1,$9} // wr:2+4, rd:0; store.ugm.d32x4.a64
        goto (8|M0)                          L2672                  L2792                
L2672:
        join (8|M0)                          L2792                                
L2688:
        shl (8|M0)               r2.0<1>:d     r41.0<1;1,0>:d    4:w               {Compacted,$11.src}
        shr (8|M0)               r8.0<1>:ud    r41.0<1;1,0>:ud   28:w               {$12.src}
        addc (8|M0)              r9.0<1>:ud    r2.0<1;1,0>:ud    r25.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$10.src}
        sync.allrd                           ($9,$10)                
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r25.6<0>:ud      {I@1}
        mov (8|M0)               r15.0<2>:d    r9.0<1;1,0>:d                   
        send.ugm (8|M0)          r55      r15     null:0  0x0            0x04403580           {A@1,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
L2792:
        join (8|M0)                          L2992                                
L2808:
(~f0.1) goto (8|M0)                          L2936                  L2936                
L2824:
        add (8|M0)               r8.0<1>:d     r60.1<0;1,0>:d    r39.0<1;1,0>:d   {Compacted,$12.src}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r25.7<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$10.src}
        sync.allrd                           ($9,$10,$11)                
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r38.4<0>:ud      {I@1}
        mov (8|M0)               r15.0<2>:d    r10.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r15     r55:4   0x0            0x04003584           {A@1,$10} // wr:2+4, rd:0; store.ugm.d32x4.a64
L2936:
        join (8|M0)                          L2992                                
L2952:
        add (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    r7.3<0;1,0>:d    {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r39.0<1;1,0>:ud   r7.1<0;1,0>:ud   {I@1}
(f1.0)  goto.b (8|M0)                        L2992                  L1576                
L2992:
        join (8|M0)                          L3008                                
L3008:
(W)     mov (8|M0)               r127.0<1>:f   r21.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3032:
(W)     mov (16|M0)              null<1>:ud    0x9EA9F555:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9DEC6B2A:ud                             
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
