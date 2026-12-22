// stateful32: the same gdn.cl compiled with empty options (ze-options), 32-bit stateful surface addressing: every buffer is under 4 GB. No hand edits.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r4       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r27.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r4.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    4:w                               {$0.dst}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r30.0<1>:f    r3.0<0;1,0>:f                    {Compacted,$2.dst}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r30.0<0;1,0>:d    0:w               {F@1}
(f0.1)  goto (8|M0)                          L4104                  L4104                
L232:
(W)     shl (1|M0)               r30.3<1>:d    r3.3<0;1,0>:d     8:w               {Compacted}
(W)     shl (1|M0)               r30.4<1>:d    r3.2<0;1,0>:d     7:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r3.3<0;1,0>:d     0:w              
(W)     shl (1|M0)               r2.0<1>:d     r27.1<0;1,0>:d    4:w               {Compacted}
(W)     add (1|M0)               r30.5<1>:d    r30.3<0;1,0>:d    r30.4<0;1,0>:d   {I@3}
(W)     mov (1|M0)               r30.1<1>:d    r27.6<0;1,0>:d                  
(W)     mov (8|M0)               r31.0<1>:w    0x76543210:v                              
(W)     add (1|M0)               r30.2<1>:d    r27.8<0;1,0>:ub   r2.0<0;1,0>:d    {I@4}
(W)     shr (1|M0)               r30.6<1>:ud   r30.5<0;1,0>:ud   2:w               {I@4}
(~f0.0) goto (8|M0)                          L408                  L408                
L376:
(W)     mov (1|M0)               r30.7<1>:d    -32:w                              
        goto (8|M0)                          L408                  L800                
L408:
        join (8|M0)                          L800                                
L424:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.4<1>:f     r3.3<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r6.0<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.6<1>:f     r4.4<0;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r4.5<1>:f     r30.1<0;1,0>:ud                  {I@7}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.6<0;0>:f       r6.0<0;0>:f       r4.6<0>:f        {F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r4.4<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r4.5<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r4.5<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r3.3<0;1,0>:d     -r2.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:d     r30.1<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.0<1>:f     r4.5<0;0>:f       r7.1<0;0>:f       -r4.4<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.0<1>:d    r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.0<0;1,0>:d    r3.6<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r14.0<1>:d    r11.0<0;1,0>:d    r3.3<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r12.0<1>:d    r30.1<0;1,0>:d    -r14.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (lt)f1.1   null<1>:ud    r12.0<0;1,0>:ud   r3.3<0;1,0>:ud   {I@1}
(W&~f1.1) sel (1|M0)             r13.0<1>:d    r3.3<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r3.0<1>:d     r30.1<0;0>:d      -r14.0<0;0>:d     -r13.0<0>:d      {I@1}
(W)     shl (1|M0)               r30.7<1>:d    r3.0<0;1,0>:d     5:w               {Compacted,I@1}
L800:
        join (8|M0)                          L4104                                
L816:
(W)     shl (1|M0)               r2.0<1>:d     r30.1<0;1,0>:d    12:w               {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r30.2<0;1,0>:d    5:w              
(W)     mov (1|M0)               a0.0<1>:ud    r4.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r2.1<0;1,0>:d    {Compacted,I@2}
(W)     shl (1|M0)               r4.4<1>:d     r30.1<0;1,0>:d    2:w              
        or (8|M0)                acc0.0<1>:d   r3.0<0;1,0>:d     r31.0<1;1,0>:uw  {Compacted,I@2}
(W)     mov (1|M0)               r9.0<1>:ud    r4.4<0;1,0>:d                    {I@2}
        add (8|M0)               acc2.0<1>:d   acc0.0<1;1,0>:d   8:w              
        add (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   16:w              
        add (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   24:w              
        shl (8|M0)               r35.0<1>:d    acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r36.0<1>:d    acc2.0<1;1,0>:d   4:w              
        shl (8|M0)               r40.0<1>:d    r7.0<1;1,0>:d     4:w               {Compacted,I@4}
        shl (8|M0)               r41.0<1>:d    r8.0<1;1,0>:d     4:w               {Compacted,I@4}
        send.ugm (8|M0)          r10      r35     null:0  a0.0        0x22403500           {ExBSO,A@4,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r14      r36     null:0  a0.0        0x22403500           {ExBSO,A@3,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r18      r40     null:0  a0.0        0x22403500           {ExBSO,A@2,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r22      r41     null:0  a0.0        0x22403500           {ExBSO,A@1,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.7<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.1<1>:d     r30.1<0;1,0>:d    7:w               {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r31.0<1;1,0>:w    0:w              
(W)     add (1|M0)               r2.6<1>:d     r30.3<0;1,0>:d    r2.1<0;1,0>:d    {I@2}
(W)     send.ugm (1|M0)          r2       r9      null:0  a0.0        0x22108500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.6<0;1,0>:d                    {A@1}
(W)     addc (1|M0)              r5.0<1>:ud    r2.6<0;1,0>:ud    r30.2<0;1,0>:ud  {AccWrEn,$8.dst}
        or (8|M0)                r32.0<1>:d    r30.7<0;1,0>:d    r31.0<1;1,0>:uw 
(W)     shl (1|M0)               r3.1<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          r3       r9      null:0  a0.0        0x22108500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r34.0<1>:ud   r3.1<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,$9.dst}
(W)     shr (1|M0)               r4.5<1>:ud    r5.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r4.4<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r4.6<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@5}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r53.0<1>:ud   r4.4<0;1,0>:ud    r2.4<0;1,0>:ud   {AccWrEn}
(W)     and (1|M0)               r34.3<1>:d    r3.4<0;1,0>:d     2:w              
(W)     shr (1|M0)               r7.1<1>:ud    r30.1<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r2.6<1>:d     r3.3<0;1,0>:d     5:w              
(W)     or (1|M0)                r2.7<1>:d     r4.6<0;1,0>:d     r4.5<0;1,0>:d    {I@6}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r34.4<1>:d    r30.5<0;1,0>:d    2:w              
(W)     shr (1|M0)               r34.5<1>:ud   r30.5<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r34.6<1>:d    r3.2<0;1,0>:d     2:w              
(W)     shr (1|M0)               r34.7<1>:ud   r3.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r44.0<1>:d    0:w                              
(W)     add (1|M0)               r31.4<1>:d    r2.1<0;1,0>:d     r30.2<0;1,0>:d  
(W)     mov (1|M0)               r53.1<1>:ud   r8.0<0;1,0>:ud                  
(f1.1)  cmp (8|M0)    (ne)f1.1   null<1>:d     r34.3<0;1,0>:d    0:w              
(W)     add3 (1|M0)              r31.6<1>:ud   r26.0<0;0>:ud     r7.1<0;0>:ud      r2.3<0>:ud      
        add (8|M0)               r33.0<1>:d    r32.0<1;1,0>:d    r2.6<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r31.5<1>:ud   r7.0<0;0>:ud      r2.7<0;0>:ud      r1.1<0>:ud      
(W)     add3 (1|M0)              r31.7<1>:ud   r9.0<0;0>:ud      r7.1<0;0>:ud      r2.5<0>:ud      
        mov (8|M0)               r38.0<1>:f    r10.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (8|M0)               r39.0<1>:f    r11.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r42.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r43.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r46.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$5.dst}
        mov (8|M0)               r47.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r50.0<1>:f    r16.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r37.0<1>:f    r17.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r51.0<1>:f    r18.0<1;1,0>:f                   {Compacted,$6.dst}
        mov (8|M0)               r54.0<1>:f    r19.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r55.0<1>:f    r20.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r58.0<1>:f    r21.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r59.0<1>:f    r22.0<1;1,0>:f                   {Compacted,$7.dst}
        mov (8|M0)               r62.0<1>:f    r23.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r63.0<1>:f    r24.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r66.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r34.1<1>:f    r2.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r34.2<1>:f    r3.0<0;1,0>:f                    {Compacted}
L1704:
(W)     mov (1|M0)               r2.0<2>:d     r53.1<0;1,0>:d                   {A@2}
(W)     mov (1|M0)               r2.1<2>:d     r31.6<0;1,0>:d                   {I@5}
        shl (8|M0)               r5.0<1>:d     r33.0<1;1,0>:d    4:w               {Compacted,I@5}
(W)     send.ugm (1|M0)          r3       r2      null:0  0x0            0x02108580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        shl (8|M0)               r6.0<1>:d     r32.0<1;1,0>:d    4:w               {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r8.0<2>:f     r34.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r8.1<2>:d     r31.5<0;1,0>:d                  
(W)     mov (1|M0)               r10.0<2>:f    r53.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r10.1<2>:d    r31.7<0;1,0>:d                  
        add (8|M0)               r7.0<1>:d     r5.0<1;1,0>:d     128:w               {Compacted,I@5}
        add (8|M0)               r9.0<1>:d     r5.0<1;1,0>:d     256:w               {Compacted}
        add (8|M0)               r11.0<1>:d    r5.0<1;1,0>:d     384:w               {Compacted}
        add (8|M0)               r12.0<1>:d    r6.0<1;1,0>:d     128:w               {Compacted,I@7}
        add (8|M0)               r13.0<1>:d    r6.0<1;1,0>:d     256:w               {Compacted}
        add (8|M0)               r14.0<1>:d    r6.0<1;1,0>:d     384:w               {Compacted}
(W)     send.ugm (1|M0)          r45      r8      null:0  0x0            0x02108580           {A@2,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        send.ugm (8|M0)          r84      r5      null:0  a0.0        0x22403500           {ExBSO,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r100     r6      null:0  a0.0        0x22403500           {ExBSO,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r48      r10     null:0  0x0            0x02108580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        send.ugm (8|M0)          r92      r7      null:0  a0.0        0x22403500           {ExBSO,A@6,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r96      r9      null:0  a0.0        0x22403500           {ExBSO,A@5,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r67      r11     null:0  a0.0        0x22403500           {ExBSO,A@4,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r88      r12     null:0  a0.0        0x22403500           {ExBSO,A@3,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r71      r13     null:0  a0.0        0x22403500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r76      r14     null:0  a0.0        0x22403500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     add (1|M0)               r44.1<1>:f    r3.0<0;1,0>:f     r34.2<0;1,0>:f  
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r44.1<0;1,0>:f    20.0:f               {F@1}
(f1.0)  goto (8|M0)                          L2176                  L2176                
L2096:
(W)     mul (1|M0)               r2.0<1>:f     r44.1<0;1,0>:f    1.442695e+00:f              
(W)     math.exp (1|M0)          r3.0<1>:f     r2.0<0;1,0>:f                    {@1,$5}
(W)     add (1|M0)               r4.4<1>:f     r3.0<0;1,0>:f     1.0:f               {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$12.src}
(W)     math.log (1|M0)          r5.0<1>:f     r4.4<0;1,0>:f                    {@1,$6}
(W)     mul (1|M0)               r44.1<1>:f    r5.0<0;1,0>:f     6.931472e-01:f               {$6.dst}
L2176:
        join (8|M0)                          L3792                                
L2192:
        mul (8|M0)               acc0.0<1>:f   r37.0<1;1,0>:f    r95.0<1;1,0>:f   {Compacted,$15.dst}
(W)     mul (1|M0)               r4.4<1>:f     r48.0<0;1,0>:f    -1.442695e+00:f               {$14.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:f      r50.0<1>:f      
(W)     mul (1|M0)               r2.0<1>:f     r44.1<0;1,0>:f    1.442695e+00:f               {F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r93.0<1;0>:f      r47.0<1>:f      
(W)     math.exp (1|M0)          r7.0<1>:f     r4.4<0;1,0>:f                    {@4,$7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r46.0<1>:f      
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r34.1<0;1,0>:f   {Compacted,F@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r87.0<1;0>:f      r43.0<1>:f       {$12.dst}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     add (1|M0)               r9.0<1>:f     r7.0<0;1,0>:f     1.0:f               {Compacted,$0.src}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r42.0<1>:f      
(W)     math.exp (1|M0)          r75.0<1>:f    r3.0<0;1,0>:f                    {@4,$8}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r85.0<1;0>:f      r39.0<1>:f      
(W)     math.inv (1|M0)          r10.0<1>:f    r9.0<0;1,0>:f                    {@3,$9}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r38.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r99.0<1;0>:f      r58.0<1>:f       {$0.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r97.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r96.0<1;0>:f      r51.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r66.0<1>:f       {$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r69.0<1;0>:f      r63.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               r6.0<1>:f     acc0.0<1;0>:f     r67.0<1;0>:f      r59.0<1>:f       {$13.src}
(W)     add (1|M0)               r10.1<1>:f    r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r10.2<1>:f    r6.2<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f   
(W)     add (1|M0)               r5.1<1>:f     r6.6<0;1,0>:f     r6.7<0;1,0>:f   
        sync.nop                             null                             {Compacted,$9.dst}
(W)     add (1|M0)               r11.0<1>:f    r10.1<0;1,0>:f    r10.2<0;1,0>:f   {F@3}
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r8.0<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@1}
        sync.allwr                           ($8,$11)                
(W)     mad (1|M0)               r2.0<1>:f     r45.0<0;0>:f      r12.0<0;0>:f      -r75.0<0>:f      {Compacted,F@1}
(W)     mul (1|M0)               r75.1<1>:f    r2.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
(~f1.1) goto (8|M0)                          L2768                  L2768                
L2712:
(W)     mov (1|M0)               a0.0<1>:ud    r4.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:ud    r31.4<0;1,0>:d    2:w               {F@1}
(W)     mov (1|M0)               r3.0<1>:f     r75.1<0;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          null     r2      r3:1    a0.0        0x22008504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L2768:
        join (8|M0)                          L3792                                
L2784:
        mul (8|M0)               acc0.0<1>:f   r38.0<1;1,0>:f    r75.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r37.0<1;1,0>:f    r75.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r39.0<1;1,0>:f    r75.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r50.0<1;1,0>:f    r75.0<0;1,0>:f   {Compacted}
        mad (8|M0)               r38.0<1>:f    acc0.0<1;0>:f     r84.0<1;0>:f      r75.1<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    acc1.0<1;0>:f     r95.0<1;0>:f      r75.1<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r75.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r42.0<1;1,0>:f    r75.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r16.0<1>:f    r47.0<1;1,0>:f    r75.0<0;1,0>:f   {Compacted}
        mad (8|M0)               r39.0<1>:f    acc2.0<1;0>:f     r85.0<1;0>:f      r75.1<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    acc3.0<1;0>:f     r94.0<1;0>:f      r75.1<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    acc0.0<1;0>:f     r96.0<1;0>:f      r75.1<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    r75.0<0;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc2.0<1>:f   r37.0<1;1,0>:f    r91.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc3.0<1>:f   r43.0<1;1,0>:f    r75.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r46.0<1;1,0>:f    r75.0<0;1,0>:f   {Compacted}
        mad (8|M0)               r42.0<1>:f    r9.0<1;0>:f       r86.0<1;0>:f      r75.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r47.0<1>:f    r16.0<1;0>:f      r93.0<1;0>:f      r75.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r54.0<1>:f    acc0.0<1;0>:f     r97.0<1;0>:f      r75.1<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    r75.0<0;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r90.0<1;0>:f      r50.0<1>:f       {F@7}
        mad (8|M0)               r43.0<1>:f    acc3.0<1;0>:f     r87.0<1;0>:f      r75.1<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    acc1.0<1;0>:f     r92.0<1;0>:f      r75.1<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    acc0.0<1;0>:f     r98.0<1;0>:f      r75.1<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r58.0<1;1,0>:f    r75.0<0;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r89.0<1;0>:f      r47.0<1>:f       {F@7}
        mad (8|M0)               r58.0<1>:f    acc0.0<1;0>:f     r99.0<1;0>:f      r75.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r88.0<1;0>:f      r46.0<1>:f       {F@5}
        mul (8|M0)               acc1.0<1>:f   r59.0<1;1,0>:f    r75.0<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r103.0<1;0>:f     r43.0<1>:f       {$13.dst}
        mul (8|M0)               acc2.0<1>:f   r62.0<1;1,0>:f    r75.0<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:f     r42.0<1>:f      
        mad (8|M0)               r59.0<1>:f    acc1.0<1;0>:f     r67.0<1;0>:f      r75.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r101.0<1;0>:f     r39.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r63.0<1;1,0>:f    r75.0<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:f     r38.0<1>:f      
        mad (8|M0)               r62.0<1>:f    acc2.0<1;0>:f     r68.0<1;0>:f      r75.1<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r58.0<1>:f       {F@7}
        mul (8|M0)               acc2.0<1>:f   r66.0<1;1,0>:f    r75.0<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r73.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               r63.0<1>:f    acc1.0<1;0>:f     r69.0<1;0>:f      r75.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               r66.0<1>:f    acc2.0<1;0>:f     r70.0<1;0>:f      r75.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r51.0<1>:f      
        cmp (8|M0)    (eq)f1.0   null<1>:w     r31.0<1;1,0>:w    0:w              
        sync.nop                             null                             {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r79.0<1;0>:f      r66.0<1>:f       {F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r63.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r77.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               r6.0<1>:f     acc0.0<1;0>:f     r76.0<1;0>:f      r59.0<1>:f      
(W)     mov (4|M0)               r52.0<1>:ud   r6.0<1;1,0>:ud                   {F@1}
(W)     mov (4|M0)               r44.4<1>:ud   r6.4<1;1,0>:ud                  
(~f1.0) goto (8|M0)                          L3536                  L3536                
L3376:
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r2.0<1>:f     r52.0<0;1,0>:f    r52.1<0;1,0>:f   {Compacted,I@3}
(W)     add (1|M0)               r2.1<1>:f     r52.2<0;1,0>:f    r52.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r44.4<0;1,0>:f    r44.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r4.4<1>:f     r44.6<0;1,0>:f    r44.7<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r5.0<1>:f     r3.1<0;1,0>:f     r4.4<0;1,0>:f    {F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r4.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r8.0<1>:ud    r31.4<0;1,0>:d    2:w              
(W)     mul (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     0x3DB504F3:f               {F@1}
(W)     send.ugm (1|M0)          null     r8      r7:1    a0.0        0x22008504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L3536:
        join (8|M0)                          L3792                                
L3552:
(W)     addc (1|M0)              r49.0<1>:ud   r34.0<0;1,0>:ud   r34.4<0;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r44.0<1>:d    r44.0<0;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r2.0<1>:ud    r53.1<0;1,0>:ud   r34.6<0;1,0>:ud  {AccWrEn,$10.src}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r44.0<0;1,0>:ud   r30.0<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$5.src}
(W)     addc (1|M0)              r56.0<1>:ud   r53.0<0;1,0>:ud   r34.6<0;1,0>:ud  {AccWrEn}
(W)     add3 (1|M0)              r31.5<1>:ud   r5.0<0;0>:ud      r31.5<0;0>:ud     r34.5<0>:ud      {I@5}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r56.1<1>:ud   r2.0<0;1,0>:ud                   {I@6}
(W)     add3 (1|M0)              r31.6<1>:ud   r8.0<0;0>:ud      r31.6<0;0>:ud     r34.7<0>:ud      {I@5}
(W)     add3 (1|M0)              r31.7<1>:ud   r9.0<0;0>:ud      r31.7<0;0>:ud     r34.7<0>:ud      {I@3}
(~f0.1) goto (8|M0)                          L3792                  L3792                
L3728:
        add (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    r30.6<0;1,0>:d   {Compacted}
        add (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    r30.6<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r31.4<1>:d    r31.4<0;1,0>:d    r30.4<0;1,0>:d  
(W)     mov (2|M0)               r53.0<1>:f    r56.0<1;1,0>:f                   {Compacted,I@7}
(W)     mov (1|M0)               r34.0<1>:f    r49.0<0;1,0>:f                   {Compacted}
(W)     jmpi                                 L1704                                
L3792:
        join (8|M0)                          L4104                                
L3808:
(W)     cmp (8|M0)    (ne)f0.0   null<1>:d     r34.3<0;1,0>:d    0:w              
(f0.0)  goto (8|M0)                          L4104                  L4104                
L3840:
(W)     mov (1|M0)               a0.0<1>:ud    r4.1<0;1,0>:d                    {A@1}
        mov (8|M0)               r5.0<1>:ud    r59.0<1;1,0>:ud                  {$12.src}
        mov (8|M0)               r6.0<1>:ud    r62.0<1;1,0>:ud                  {$13.src}
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r7.0<1>:ud    r63.0<1;1,0>:ud                  {$15.src}
        mov (8|M0)               r8.0<1>:ud    r66.0<1;1,0>:ud                  {$11.src}
        mov (8|M0)               r9.0<1>:ud    r51.0<1;1,0>:ud                  {$0.src}
        mov (8|M0)               r10.0<1>:f    r54.0<1;1,0>:f                   {Compacted,$14.src}
        mov (8|M0)               r11.0<1>:f    r55.0<1;1,0>:f                   {Compacted,$1.src}
        mov (8|M0)               r12.0<1>:f    r58.0<1;1,0>:f                   {Compacted,$2.src}
        mov (8|M0)               r13.0<1>:f    r46.0<1;1,0>:f                   {Compacted,$3.src}
        mov (8|M0)               r14.0<1>:f    r47.0<1;1,0>:f                   {Compacted,$4.src}
        mov (8|M0)               r15.0<1>:f    r50.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r16.0<1>:f    r37.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r17.0<1>:f    r38.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r18.0<1>:f    r39.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r19.0<1>:f    r42.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r20.0<1>:f    r43.0<1;1,0>:f                   {Compacted}
        send.ugm (8|M0)          null     r35     r17:4   a0.0        0x22003504           {ExBSO,A@1,$6} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          null     r36     r13:4   a0.0        0x22003504           {ExBSO,$7} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          null     r40     r9:4    a0.0        0x22003504           {ExBSO,$8} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          null     r41     r5:4    a0.0        0x22003504           {ExBSO,$9} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
L4104:
        join (8|M0)                          L4120                                
L4120:
(W)     mov (8|M0)               r127.0<1>:f   r27.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4144:
(W)     mov (16|M0)              null<1>:ud    0x74221608:ud                             
(W)     mov (16|M0)              null<1>:ud    0x961455F2:ud                             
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
