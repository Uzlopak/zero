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
(W)     mov (8|M0)               r25.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        mov (8|M0)               r26.0<1>:d    r1.0<1;1,0>:uw                   {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.7<0;1,0>:ud    r26.0<1;1,0>:ud  {I@1}
(f0.0)  goto (8|M0)                          L392                  L392
L360:
        mov (8|M0)               r27.0<1>:d    0:w
        goto (8|M0)                          L392                  L488
L392:
        join (8|M0)                          L488
L408:
        shl (8|M0)               r2.0<1>:d     r26.0<1;1,0>:d    2:w               {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
        addc (8|M0)              r3.0<1>:ud    r4.2<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r8.1<2>:ud    r7.0<1;1,0>:ud    r4.3<0;1,0>:ud   {I@1}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d
        send.ugm (8|M0)          r27      r8      null:0  0x0            0x04100580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64
L488:
        join (8|M0)                          L504
L504:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.5<0;1,0>:ud    r26.0<1;1,0>:ud
        shl (8|M0)               r28.0<1>:d    r26.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r2.0<1>:d     0:w
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:d     r6.0<0;1,0>:d     0:w
        send.slm (8|M0)          null     r28     r2:1    0x0            0x02000504           {A@2,$4} // wr:1+1, rd:0; store.slm.d32.a32
(f1.0)  goto (8|M0)                          L624                  L624
L592:
        mov (8|M0)               r29.0<1>:d    0:w
        goto (8|M0)                          L624                  L712
L624:
        join (8|M0)                          L712
L640:
        addc (8|M0)              r2.0<1>:ud    r4.0<0;1,0>:ud    r28.0<1;1,0>:ud  {AccWrEn,Compacted,$4.src}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$3.src}
        add (8|M0)               r7.1<2>:ud    r3.0<1;1,0>:ud    r4.1<0;1,0>:ud   {I@1}
        mov (8|M0)               r7.0<2>:d     r2.0<1;1,0>:d
        send.ugm (8|M0)          r29      r7      null:0  0x0            0x04100580           {A@1,$5} // wr:2+0, rd:1; load.ugm.d32.a64
L712:
        join (8|M0)                          L728
L728:
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     0:w
        add (8|M0)               r30.0<1>:d    r28.0<1;1,0>:d    268436480:d
        add (8|M0)               r2.0<1>:d     r28.0<1;1,0>:d    3072:w               {$4.src}
        mov (8|M0)               r3.0<1>:d     0:w                               {$1.dst}
        send.slm (8|M0)          null     r30     r29:1   0x0            0x02000504           {A@3,$5} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r2      r3:1    0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
(W)     mov (1|M0)               r39.1<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(~f1.0) goto (8|M0)                          L896                  L896
L848:
// The miss count and the sum of the counts both start at zero.
(W)     mov (1|M0)               r2.0<1>:f     0x10001400:f                               {$6.src}
(W)     mov (2|M0)               r3.0<1>:d     0:w
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02009504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x2t.a32
L896:
        join (8|M0)                          L912
L912:
        sync.allrd                           ($6,$7)
(W)     send.slm (1|M0)          r2       r25     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r25.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
// Disabled slots have an all-ones owner. Exclude them from the victim mask
// in f0.0 and clear their owner before indexing the reverse map.
        sync.nop                             null                             {$3.dst}
(f0.0)  cmp (8|M0)    (ne)f0.0   null<1>:d     r27.0<1;1,0>:d    -1:w
(~f0.0) mov (8|M0)               r27.0<1>:d    0:w
        cmp (8|M0)    (eq)f1.0   null<1>:d     r27.0<1;1,0>:d    0:w               {I@1}
(f1.0)  goto (8|M0)                          L1088                  L1088
L1048:
        shl (8|M0)               r3.0<1>:d     r27.0<1;1,0>:d    2:w               {Compacted,$9.src}
        add (8|M0)               r2.0<1>:d     r26.0<1;1,0>:d    1:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     -4:w               {Compacted,I@2}
        send.slm (8|M0)          null     r3      r2:1    0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
L1088:
        join (8|M0)                          L1104
L1104:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r5.6<0;1,0>:ud    r26.0<1;1,0>:ud
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(~f1.1) cmp (8|M0)    (eq)f1.1   null<1>:d     r6.0<0;1,0>:d     0:w
(f1.1)  goto (8|M0)                          L2648                  L2648
L1160:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r6.0<0;1,0>:ud    0x4:uw
(W)     and (1|M0)               r31.0<1>:d    r6.0<0;1,0>:d     3:w               {Compacted}
(~f1.1) goto (8|M0)                          L1232                  L1232
L1200:
(W)     mov (1|M0)               r46.4<1>:d    0:w
        goto (8|M0)                          L1232                  L2280
L1232:
        join (8|M0)                          L2280
L1248:
(W)     and (1|M0)               r31.1<1>:d    r6.0<0;1,0>:d     -4:w               {Compacted}
(W)     mov (1|M0)               r31.2<1>:d    r4.0<0;1,0>:d
(W)     mov (1|M0)               r31.3<1>:d    r4.1<0;1,0>:d
(W)     mov (2|M0)               r46.4<1>:d    0:w
L1304:
(W)     shl (1|M0)               r31.4<1>:d    r46.4<0;1,0>:d    1:w               {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r31.4<0;1,0>:d    r5.12<0;1,0>:uw  {I@1}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mach (1|M0)              r2.0<1>:d     r31.4<0;1,0>:d    r5.6<0;1,0>:d    {$10.src}
        add (8|M0)               r8.0<1>:d     r2.0<0;1,0>:d     r26.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r31.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r31.3<0>:ud      {I@1}
        mov (8|M0)               r15.0<2>:d    r10.0<1;1,0>:d
        send.ugm (8|M0)          r32      r15     null:0  0x0            0x04100580           {A@1,$12} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r32.0<1;1,0>:ud   r5.5<0;1,0>:ud   {$12.dst}
(~f0.1) goto (8|M0)                          L1528                  L1528
L1488:
        shl (8|M0)               r2.0<1>:d     r32.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268436480:d               {I@1}
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$13} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L1528:
        join (8|M0)                          L2232
L1544:
(W)     or (1|M0)                r2.0<1>:d     r31.4<0;1,0>:d    2:w               {Compacted,$13.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,$9.src}
        add (8|M0)               r8.0<1>:d     r3.0<0;1,0>:d     r26.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r31.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r31.3<0>:ud      {I@1}
        mov (8|M0)               r15.0<2>:d    r10.0<1;1,0>:d
        send.ugm (8|M0)          r33      r15     null:0  0x0            0x04100580           {A@1,$14} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r33.0<1;1,0>:ud   r5.5<0;1,0>:ud   {$14.dst}
(~f1.1) goto (8|M0)                          L1736                  L1736
L1696:
        shl (8|M0)               r2.0<1>:d     r33.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268436480:d               {I@1}
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$15} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L1736:
        join (8|M0)                          L2232
L1752:
(W)     or (1|M0)                r2.0<1>:d     r31.4<0;1,0>:d    4:w               {Compacted,$15.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        add (8|M0)               r8.0<1>:d     r3.0<0;1,0>:d     r26.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r31.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r31.3<0>:ud      {I@1}
        mov (8|M0)               r15.0<2>:d    r10.0<1;1,0>:d
        send.ugm (8|M0)          r34      r15     null:0  0x0            0x04100580           {A@1,$0} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r34.0<1;1,0>:ud   r5.5<0;1,0>:ud   {$0.dst}
(~f0.1) goto (8|M0)                          L1944                  L1944
L1904:
        shl (8|M0)               r2.0<1>:d     r34.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268436480:d               {I@1}
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$1} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L1944:
        join (8|M0)                          L2232
L1960:
(W)     or (1|M0)                r2.0<1>:d     r31.4<0;1,0>:d    6:w               {Compacted,$1.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        add (8|M0)               r8.0<1>:d     r3.0<0;1,0>:d     r26.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r31.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r31.3<0>:ud      {I@1}
        mov (8|M0)               r15.0<2>:d    r10.0<1;1,0>:d
        send.ugm (8|M0)          r35      r15     null:0  0x0            0x04100580           {A@1,$2} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r35.0<1;1,0>:ud   r5.5<0;1,0>:ud   {$2.dst}
(~f1.1) goto (8|M0)                          L2152                  L2152
L2112:
        shl (8|M0)               r2.0<1>:d     r35.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268436480:d               {I@1}
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$11} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L2152:
        join (8|M0)                          L2232
L2168:
(W)     add (1|M0)               r46.5<1>:d    r46.5<0;1,0>:d    4:w
(W)     add (1|M0)               r46.4<1>:d    r46.4<0;1,0>:d    4:w
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r46.5<0;1,0>:d    r31.1<0;1,0>:d   {I@2}
(~f0.1) goto.b (8|M0)                        L2232                  L1304
L2232:
        join (8|M0)                          L2280
L2248:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r31.0<0;1,0>:d    0:w
(f1.1)  goto (8|M0)                          L2280                  L2648
L2280:
        join (8|M0)                          L2648
L2296:
(W)     mov (1|M0)               r31.5<1>:d    r4.0<0;1,0>:d
(W)     mov (1|M0)               r31.6<1>:d    r4.1<0;1,0>:d
(W)     mov (1|M0)               r31.7<1>:d    0:w
L2344:
        sync.allrd                           ($1,$3,$10,$11,$13,$15)
(W)     shl (1|M0)               r2.0<1>:d     r46.4<0;1,0>:d    1:w               {Compacted,I@7}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,$9.src}
        add (8|M0)               r8.0<1>:d     r3.0<0;1,0>:d     r26.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r31.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r31.6<0>:ud      {I@1}
        mov (8|M0)               r15.0<2>:d    r10.0<1;1,0>:d
        send.ugm (8|M0)          r36      r15     null:0  0x0            0x04100580           {A@1,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r36.0<1;1,0>:ud   r5.5<0;1,0>:ud   {$4.dst}
(~f0.1) goto (8|M0)                          L2552                  L2552
L2512:
        shl (8|M0)               r2.0<1>:d     r36.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268436480:d               {I@1}
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$3} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L2552:
        join (8|M0)                          L2648
L2568:
(W)     add (1|M0)               r31.7<1>:d    r31.7<0;1,0>:d    1:w
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r31.7<0;1,0>:d    r31.0<0;1,0>:d   {I@1}
(f1.1)  goto (8|M0)                          L2648                  L2648
L2616:
(W)     add (1|M0)               r46.4<1>:d    r46.4<0;1,0>:d    1:w
(W)     jmpi                                 L2344
L2648:
        join (8|M0)                          L2664
L2664:
        sync.allrd                           ($1,$3,$10,$11,$13,$15)
(W)     send.slm (1|M0)          r2       r25     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$9.src}
(W)     mov (2|M0)               r3.10<1>:ub   r25.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        send.slm (8|M0)          r38      r28     null:0  0x0            0x02100500           {$8} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r37      r30     null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (ne)f0.1   null<1>:d     r38.0<1;1,0>:d    0:w               {$8.dst}
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r37.0<1;1,0>:d    0:w               {$9.dst}
(f0.1)  goto (8|M0)                          L2960                  L2960
L2848:
(W)     mov (1|M0)               f1.1<1>:uw    0x0:uw
        cmp (8|M0)    (eq)f1.1   null<1>:uw    r39.0<0;1,0>:uw   r39.0<0;1,0>:uw
(W)     mov (1|M0)               r3.0<1>:f     0x10001400:f                               {$7.src}
(W)     mov (1|M0)               r2.0<1>:f     0x10001400:f                               {I@6}
(W)     cbit (1|M0)              r6.1<1>:ud    f1.1<0;1,0>:uw
(W)     mov (1|M0)               r7.0<1>:d     r6.1<0;1,0>:ud                   {I@1}
(W)     send.slm (1|M0)          null     r3      r7:1    0x0            0x0200050C           {A@1,$10} // wr:1+1, rd:0; atomic_iadd.slm.d32.a32
L2960:
        join (8|M0)                          L2976
L2976:
// Sum the counts, for a prompt piece's shares (see the score update).
        mov (8|M0)               r56.0<1>:ud   0x10001404:ud                      {A@1}
        send.slm (8|M0)          null     r56     r37:1   0x0            0x0200050C           {A@1,$2} // wr:1+1, rd:0; atomic_iadd.slm.d32.a32
(f0.0)  goto (8|M0)                          L3024                  L3024
L2992:
        mov (8|M0)               r40.0<1>:d    -1:w
        goto (8|M0)                          L3024                  L3304
L3024:
        join (8|M0)                          L3304
L3040:
(f1.0)  goto (8|M0)                          L3176                  L3176
L3056:
        shl (8|M0)               r2.0<1>:d     r27.0<1;1,0>:d    2:w               {Compacted,F@1}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268436476:d               {I@1}
        sync.allrd                           ($7,$10)
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (eq)f1.0   null<1>:d     r3.0<1;1,0>:d     0:w               {$11.dst}
(f1.0)  goto (8|M0)                          L3176                  L3176
L3144:
        mov (8|M0)               r40.0<1>:d    -1:w
        goto (8|M0)                          L3176                  L3304
L3176:
        join (8|M0)                          L3304
L3192:
// The key is the owner's score, at state[256 + owner - 1].
        shl (8|M0)               r50.0<1>:d    r27.0<1;1,0>:d    2:w              {A@1}
(W)     addc (1|M0)              r2.0<1>:ud    r4.2<0;1,0>:ud    0x3FC:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
        addc (8|M0)              r7.0<1>:ud    r2.0<0;1,0>:ud    r50.0<1;1,0>:ud  {AccWrEn,A@1}
(W)     add (1|M0)               r6.1<1>:ud    r3.0<0;1,0>:ud    r4.3<0;1,0>:ud   {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r9.1<2>:ud    r8.0<1;1,0>:ud    r6.1<0;1,0>:ud   {I@1}
        mov (8|M0)               r9.0<2>:d     r7.0<1;1,0>:d
        send.ugm (8|M0)          r40      r9      null:0  0x0            0x04100580           {A@1,$12} // wr:2+0, rd:1; load.ugm.d32.a64
// An empty slot's key is 0, the lowest, so empty slots are used in index order and
// a retry after a failed read does not skip unbacked pages.
        cmp (8|M0)    (eq)f1.0   null<1>:d     r27.0<1;1,0>:d    0:w
(f1.0)  mov (8|M0)               r40.0<1>:d    0:w                              {$12.dst}
L3304:
        join (8|M0)                          L3320
L3320:
        add (8|M0)               r41.0<1>:d    r28.0<1;1,0>:d    2048:w
        send.slm (8|M0)          null     r41     r40:1   0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
// rk for the search: the count if this expert is a miss, else 0. mapped[] (4096 on) is free until after it.
(~f0.1) sel (8|M0)               r98.0<1>:d    r37.0<1;1,0>:d    0:w              {A@1}
        add (8|M0)               r99.0<1>:d    r28.0<1;1,0>:d    4096:w
        send.slm (8|M0)          null     r99     r98:1   0x0            0x02000504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r2       r25     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$7.src}
(W)     mov (2|M0)               r3.10<1>:ub   r25.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        sync.nop                             null                             {$2.dst}
(W)     mov (1|M0)               r7.0<1>:f     0x10001400:f
(W)     send.slm (1|M0)          r8       r7      null:0  0x0            0x02108500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r8.0<0;1,0>:d     0:w               {$15.dst}
(~f0.0) goto (8|M0)                          L3544                  L3544
L3512:
        mov (8|M0)               r42.0<1>:d    0:w
        goto (8|M0)                          L3544                  L4480
L3544:
        join (8|M0)                          L4480
L3560:
(f0.1)  goto (8|M0)                          L3608                  L3608
L3576:
        send.slm (8|M0)          r43      r41     null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        goto (8|M0)                          L3608                  L3704
L3608:
        join (8|M0)                          L3704
L3624:
        send.slm (8|M0)          r43      r41     null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        cmp (8|M0)    (eq)f1.1   null<1>:d     r43.0<1;1,0>:d    -1:w               {$0.dst}
(~f1.1) goto (8|M0)                          L3704                  L3704
L3672:
        mov (8|M0)               r42.0<1>:d    0:w
        goto (8|M0)                          L3704                  L4480
L3704:
        join (8|M0)                          L4480
// The search. rank (r42) counts the experts whose rk is above this lane's count, and oldest (r45) the
// slots whose key is below this lane's key, ties going to the lower index. rk[i], at 4096 + 4i, is expert
// i's count if it is a miss and else 0; key[i] is at 2048 + 4i, ~0 for no slot. Lanes hold x = 8k .. 8k+7:
// eight values fill a register and one message loads 32. Below block k every i is lower than x, above it
// none is, so the threshold moves by one there; ties inside block k are added first, lane by lane.
        mov (8|M0)               r42.0<1>:d    0:w                                {A@1}
        mov (8|M0)               r45.0<1>:d    0:w
        and (8|M0)               r82.0<1>:ud   r26.0<1;1,0>:ud   7:ud             {A@1}
(f0.1)  goto (8|M0)                          RANK_DONE              RANK_DONE
(W)     shr (1|M0)               r81.0<1>:ud   r26.0<0;1,0>:ud   3:ud             {A@1}
// r81: .0 = k - 4c, .1 = chunks of 32, .2 = chunk c
(W)     add (1|M0)               r81.1<1>:ud   r5.5<0;1,0>:ud    31:ud
(W)     shr (1|M0)               r81.1<1>:ud   r81.1<0;1,0>:ud   5:ud             {I@1}
(W)     mov (1|M0)               r81.2<1>:ud   0:ud
(W)     shl (1|M0)               r85.0<1>:ud   r81.0<0;1,0>:ud   5:ud             {I@4}
(W)     add (1|M0)               r85.0<1>:ud   r85.0<0;1,0>:ud   4096:ud          {I@1}
        add (8|M0)               r83.0<1>:d    r37.0<1;1,0>:d    -1:w             {A@1}
        mov (8|M0)               r84.0<1>:d    0:w
(W)     send.slm (1|M0)          r92      r85     null:0  0x0            0x0210C500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r85.0<1>:ud   4096:ud                            {$4.src}
        sync.nop                             null                             {Compacted,$4.dst}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.0<0;1,0>:ud   r37.0<1;1,0>:ud  {A@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   0:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.1<0;1,0>:ud   r37.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   1:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.2<0;1,0>:ud   r37.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   2:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.3<0;1,0>:ud   r37.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   3:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.4<0;1,0>:ud   r37.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   4:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.5<0;1,0>:ud   r37.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   5:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.6<0;1,0>:ud   r37.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   6:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
RANK:
(W)     send.slm (1|M0)          r86      r85     null:0  0x0            0x0240E500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x32t.a32
        cmp (8|M0)    (eq)f1.1   null<1>:d     r81.0<0;1,0>:d    0:w              {A@1}
(f1.1)  add (8|M0)               r83.0<1>:d    r83.0<1;1,0>:d    1:w
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r86.0<0;1,0>:ud   r83.0<1;1,0>:ud  {I@1}
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r86.1<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r86.2<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r86.3<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r86.4<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r86.5<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r86.6<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r86.7<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r81.0<0;1,0>:d    1:w
(f1.1)  add (8|M0)               r83.0<1>:d    r83.0<1;1,0>:d    1:w
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r87.0<0;1,0>:ud   r83.0<1;1,0>:ud  {I@1}
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r87.1<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r87.2<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r87.3<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r87.4<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r87.5<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r87.6<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r87.7<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r81.0<0;1,0>:d    2:w
(f1.1)  add (8|M0)               r83.0<1>:d    r83.0<1;1,0>:d    1:w
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r88.0<0;1,0>:ud   r83.0<1;1,0>:ud  {I@1}
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r88.1<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r88.2<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r88.3<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r88.4<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r88.5<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r88.6<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r88.7<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r81.0<0;1,0>:d    3:w
(f1.1)  add (8|M0)               r83.0<1>:d    r83.0<1;1,0>:d    1:w
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r89.0<0;1,0>:ud   r83.0<1;1,0>:ud  {I@1}
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r89.1<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r89.2<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r89.3<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r89.4<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r89.5<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (gt)f1.0   r90.0<1>:d    r89.6<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.0   r91.0<1>:d    r89.7<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
(W)     add (1|M0)               r81.0<1>:d    r81.0<0;1,0>:d    -4:w
(W)     add (1|M0)               r81.2<1>:ud   r81.2<0;1,0>:ud   1:w
(W)     add (1|M0)               r85.0<1>:ud   r85.0<0;1,0>:ud   128:uw
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r81.2<0;1,0>:ud   r81.1<0;1,0>:ud  {I@2}
(f1.0)  goto.b (8|M0)                        RANK_END               RANK
RANK_END:
        join (8|M0)                          RANK_DONE
        mov (8|M0)               r42.0<1>:d    -r84.0<1;1,0>:d                    {A@1}
RANK_DONE:
        join (8|M0)                          L4480
// The slots, the same way over key[], up to the capacity.
        sync.nop                             null                             {Compacted,$0.dst}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r43.0<1;1,0>:d    -1:w             {A@1}
(f1.0)  goto (8|M0)                          OLD_DONE               OLD_DONE
(W)     shr (1|M0)               r81.0<1>:ud   r26.0<0;1,0>:ud   3:ud             {A@1}
(W)     add (1|M0)               r81.1<1>:ud   r5.7<0;1,0>:ud    31:ud
(W)     shr (1|M0)               r81.1<1>:ud   r81.1<0;1,0>:ud   5:ud             {I@1}
(W)     mov (1|M0)               r81.2<1>:ud   0:ud
(W)     shl (1|M0)               r85.0<1>:ud   r81.0<0;1,0>:ud   5:ud             {I@4}
(W)     add (1|M0)               r85.0<1>:ud   r85.0<0;1,0>:ud   2048:ud          {I@1}
        add (8|M0)               r83.0<1>:d    r43.0<1;1,0>:d    1:w              {A@1}
        mov (8|M0)               r84.0<1>:d    0:w
(W)     send.slm (1|M0)          r92      r85     null:0  0x0            0x0210C500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r85.0<1>:ud   2048:ud                            {$4.src}
        sync.nop                             null                             {Compacted,$4.dst}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.0<0;1,0>:ud   r43.0<1;1,0>:ud  {A@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   0:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.1<0;1,0>:ud   r43.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   1:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.2<0;1,0>:ud   r43.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   2:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.3<0;1,0>:ud   r43.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   3:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.4<0;1,0>:ud   r43.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   4:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.5<0;1,0>:ud   r43.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   5:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.0   r90.0<1>:d    r92.6<0;1,0>:ud   r43.0<1;1,0>:ud
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.0<1;1,0>:ud   6:ud
(f1.1)  add (8|M0)               r84.0<1>:d    r84.0<1;1,0>:d    r90.0<1;1,0>:d   {I@2}
OLD:
(W)     send.slm (1|M0)          r86      r85     null:0  0x0            0x0240E500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x32t.a32
        cmp (8|M0)    (eq)f1.1   null<1>:d     r81.0<0;1,0>:d    0:w              {A@1}
(f1.1)  add (8|M0)               r83.0<1>:d    r83.0<1;1,0>:d    -1:w
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f1.0   r90.0<1>:d    r86.0<0;1,0>:ud   r83.0<1;1,0>:ud  {I@1}
        cmp (8|M0)    (lt)f1.0   r91.0<1>:d    r86.1<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (lt)f1.0   r90.0<1>:d    r86.2<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (lt)f1.0   r91.0<1>:d    r86.3<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (lt)f1.0   r90.0<1>:d    r86.4<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (lt)f1.0   r91.0<1>:d    r86.5<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (lt)f1.0   r90.0<1>:d    r86.6<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (lt)f1.0   r91.0<1>:d    r86.7<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r81.0<0;1,0>:d    1:w
(f1.1)  add (8|M0)               r83.0<1>:d    r83.0<1;1,0>:d    -1:w
        cmp (8|M0)    (lt)f1.0   r90.0<1>:d    r87.0<0;1,0>:ud   r83.0<1;1,0>:ud  {I@1}
        cmp (8|M0)    (lt)f1.0   r91.0<1>:d    r87.1<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (lt)f1.0   r90.0<1>:d    r87.2<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (lt)f1.0   r91.0<1>:d    r87.3<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (lt)f1.0   r90.0<1>:d    r87.4<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (lt)f1.0   r91.0<1>:d    r87.5<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (lt)f1.0   r90.0<1>:d    r87.6<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (lt)f1.0   r91.0<1>:d    r87.7<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r81.0<0;1,0>:d    2:w
(f1.1)  add (8|M0)               r83.0<1>:d    r83.0<1;1,0>:d    -1:w
        cmp (8|M0)    (lt)f1.0   r90.0<1>:d    r88.0<0;1,0>:ud   r83.0<1;1,0>:ud  {I@1}
        cmp (8|M0)    (lt)f1.0   r91.0<1>:d    r88.1<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (lt)f1.0   r90.0<1>:d    r88.2<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (lt)f1.0   r91.0<1>:d    r88.3<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (lt)f1.0   r90.0<1>:d    r88.4<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (lt)f1.0   r91.0<1>:d    r88.5<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (lt)f1.0   r90.0<1>:d    r88.6<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (lt)f1.0   r91.0<1>:d    r88.7<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r81.0<0;1,0>:d    3:w
(f1.1)  add (8|M0)               r83.0<1>:d    r83.0<1;1,0>:d    -1:w
        cmp (8|M0)    (lt)f1.0   r90.0<1>:d    r89.0<0;1,0>:ud   r83.0<1;1,0>:ud  {I@1}
        cmp (8|M0)    (lt)f1.0   r91.0<1>:d    r89.1<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (lt)f1.0   r90.0<1>:d    r89.2<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (lt)f1.0   r91.0<1>:d    r89.3<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (lt)f1.0   r90.0<1>:d    r89.4<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (lt)f1.0   r91.0<1>:d    r89.5<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
        cmp (8|M0)    (lt)f1.0   r90.0<1>:d    r89.6<0;1,0>:ud   r83.0<1;1,0>:ud
        cmp (8|M0)    (lt)f1.0   r91.0<1>:d    r89.7<0;1,0>:ud   r83.0<1;1,0>:ud
        add3 (8|M0)              r84.0<1>:d    r84.0<1;0>:d      r90.0<1;0>:d      r91.0<1>:d       {I@1}
(W)     add (1|M0)               r81.0<1>:d    r81.0<0;1,0>:d    -4:w
(W)     add (1|M0)               r81.2<1>:ud   r81.2<0;1,0>:ud   1:w
(W)     add (1|M0)               r85.0<1>:ud   r85.0<0;1,0>:ud   128:uw
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r81.2<0;1,0>:ud   r81.1<0;1,0>:ud  {I@2}
(f1.0)  goto.b (8|M0)                        OLD_END                OLD
OLD_END:
        join (8|M0)                          OLD_DONE
        mov (8|M0)               r45.0<1>:d    -r84.0<1;1,0>:d                    {A@1}
OLD_DONE:
        join (8|M0)                          L4480
L4392:
        shl (8|M0)               r2.0<1>:d     r45.0<1;1,0>:d    2:w               {Compacted,A@1}
        add (8|M0)               r44.0<1>:d    r2.0<1;1,0>:d     3072:w               {I@1}
L4432:
        cmp (8|M0)    (eq)f0.0   null<1>:d     r43.0<1;1,0>:d    -1:w               {Compacted,$0.dst}
(f0.0)  goto (8|M0)                          L4480                  L4480
L4456:
        add (8|M0)               r2.0<1>:d     r26.0<1;1,0>:d    1:w               {Compacted}
        send.slm (8|M0)          null     r44     r2:1    0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
L4480:
        join (8|M0)                          L4496
L4496:
        sync.nop                             null                             {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.slm (1|M0)          r2       r25     null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$14.src}
(W)     mov (2|M0)               r3.10<1>:ub   r25.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$0.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(f0.1)  goto (8|M0)                          L4848                  L4848
L4616:
        add (8|M0)               r8.0<1>:d     r42.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r17.0<1>:d    r42.0<1;1,0>:d    512:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    2:w               {Compacted,I@2}
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (8|M0)               r2.0<1>:d     r42.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        shr (8|M0)               r17.0<1>:ud   r17.0<1;1,0>:ud   30:w
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     3072:w               {I@6}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r5.3<0>:ud       {I@4}
        add3 (8|M0)              r23.1<2>:ud   r22.0<1;0>:ud     r17.0<1;0>:ud     r4.5<0>:ud       {I@3}
        mov (8|M0)               r15.0<2>:d    r10.0<1;1,0>:d
        mov (8|M0)               r23.0<2>:d    r19.0<1;1,0>:d
        send.slm (8|M0)          r38      r2      null:0  0x0            0x02100500           {A@5,$7} // wr:1+0, rd:1; load.slm.d32.a32
// Pack the one-based destination slot above the expert ID for host paging.
// The second store still writes the unmodified ID to the device fill plan.
        shl (8|M0)               r52.0<1>:ud   r38.0<1;1,0>:ud   16:w              {$7.dst}
        or (8|M0)                r52.0<1>:ud   r52.0<1;1,0>:ud   r26.0<1;1,0>:ud   {I@1}
        send.ugm (8|M0)          null     r15     r52:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r23     r26:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
L4848:
        join (8|M0)                          L4864
L4864:
(W)     mov (1|M0)               r39.3<1>:d    r4.4<0;1,0>:d
        cmp (8|M0)    (eq)f1.1   null<1>:d     r37.0<1;1,0>:d    0:w
        sync.nop                             null                             {Compacted,$2.src}
        addc (8|M0)              r7.0<1>:ud    r39.3<0;1,0>:ud   r28.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r39.4<1>:d    r4.5<0;1,0>:d
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r12.0<1>:ud   r39.3<0;1,0>:ud   0x400:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$7.dst}
(~f1.1) sel (8|M0)               r3.0<1>:d     r38.0<1;1,0>:d    0:w               {$6.src}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        addc (8|M0)              r15.0<1>:ud   r12.0<0;1,0>:ud   r28.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     mov (1|M0)               f1.1<1>:uw    r39.1<0;1,0>:uw
(W)     add (1|M0)               r14.0<1>:ud   r13.0<0;1,0>:ud   r39.4<0;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r2.0<1>:d     r28.0<1;1,0>:d    4096:w
        add (8|M0)               r11.0<1>:d    r42.0<1;1,0>:d    1:w               {Compacted}
        add (8|M0)               r9.1<2>:ud    r8.0<1;1,0>:ud    r39.4<0;1,0>:ud
        add (8|M0)               r17.1<2>:ud   r16.0<1;1,0>:ud   r14.0<0;1,0>:ud  {Compacted,I@4}
(f0.1)  mov (8|M0)               r11.0<1>:d    0:w
        mov (8|M0)               r9.0<2>:d     r7.0<1;1,0>:d
        mov (8|M0)               r17.0<2>:d    r15.0<1;1,0>:d
        send.slm (8|M0)          null     r2      r38:1   0x0            0x02000504           {A@7,$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.ugm (8|M0)          null     r9      r3:1    0x0            0x04000584           {A@2,$11} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r17     r11:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L5616                  L5616
L5192:
(W)     mov (1|M0)               r2.0<1>:f     0x10001400:f                               {$10.src}
(W)     addc (1|M0)              r3.0<1>:ud    r39.3<0;1,0>:ud   0xC00:ud              {AccWrEn,$11.src}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.slm (1|M0)          r49      r2      null:0  0x0            0x02108500           {$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (2|M0)               r11.0<1>:f    r5.0<1;1,0>:f                    {Compacted,$13.src}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r7.0<0;1,0>:ud    r39.4<0;1,0>:ud  {I@1}
(W)     cmp (1|M0)    (eq)f1.0   r9.0<1>:d     r49.0<0;1,0>:d    0:w               {$14.dst}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r49.0<0;1,0>:d    0:w
(W)     send.ugm (1|M0)          null     r8      r49:1   0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(W)     mov (1|M0)               r10.0<1>:d    -r9.0<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r11     r10:1   0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(f0.0)  goto (8|M0)                          L5456                  L5456
L5384:
(W)     mov (1|M0)               r2.0<1>:d     r5.4<0;1,0>:d
(W)     mov (1|M0)               r2.1<1>:d     r49.0<0;1,0>:d
(W)     mov (2|M0)               r3.0<1>:ud    r5.2<1;1,0>:ud
(W)     mov (2|M0)               r7.0<1>:f     r2.0<1;1,0>:f                    {Compacted,A@2}
(W)     send.ugm (1|M0)          null     r3      r7:1    0x0            0x02009584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L5456:
        join (8|M0)                          L5616
L5472:
L5616:
        join (8|M0)                          L5632
L5632:
        sync.allwr                           ($0,$2)
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.slm (1|M0)          r2       r25     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$7.dst}
        sync.allrd                           ($3,$11)
(W)     send.ugm (1|M0)          r3       r25     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.ugm.none.group
(W)     mov (1|M0)               r7.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r7.10<1>:ub   r25.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r7      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
// Every score decays by 2^(-1/16) on each call, so it halves in 16 calls, and an expert the call uses
// adds its weight: 1 for routes (rows set), and for counts the share of the piece's rows that picked it,
// count * used / sum of the counts, at most 1. state[256 + e] holds expert e's score.
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r5.5<0;1,0>:ud    r26.0<1;1,0>:ud  {A@1}
(~f0.1) goto (8|M0)                          L6024                  L6024
L5840:
        sync.allrd                           ($10,$15)
(W)     send.slm (1|M0)          r57      r56     null:0  0x0            0x02108500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {$0.dst}
(W)     mov (1|M0)               r58.0<1>:f    r57.0<0;1,0>:ud                    {A@1}
        sync.nop                             null                             {A@1}
(W)     math.inv (1|M0)          r59.0<1>:f    r58.0<0;1,0>:f                     {$4}
// A float instruction reads from the lane positions it writes, so used moves to element 0 first.
(W)     mov (1|M0)               r60.0<1>:ud   r5.6<0;1,0>:ud                     {A@1}
(W)     mov (1|M0)               r60.0<1>:f    r60.0<0;1,0>:ud                    {A@1}
        sync.nop                             null                             {$4.dst}
(W)     mul (1|M0)               r60.0<1>:f    r60.0<0;1,0>:f    r59.0<0;1,0>:f   {A@1}
        mov (8|M0)               r61.0<1>:ud   r60.0<0;1,0>:ud                    {A@1}
        cmp (8|M0)    (ne)f1.0   null<1>:d     r6.0<0;1,0>:d     0:w              {A@1}
(f1.0)  mov (8|M0)               r61.0<1>:f    0x3F800000:f                       {A@1}
        mov (8|M0)               r55.0<1>:f    r37.0<1;1,0>:ud                    {A@1}
        mul (8|M0)               r55.0<1>:f    r55.0<1;1,0>:f    r61.0<1;1,0>:f   {A@1}
        sel (8|M0)    (lt)f1.0   r55.0<1>:f    r55.0<1;1,0>:f    0x3F800000:f     {A@1}
// &state[256 + x]
(W)     addc (1|M0)              r2.0<1>:ud    r4.2<0;1,0>:ud    0x400:ud         {AccWrEn,A@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                   {A@1}
(W)     add (1|M0)               r50.0<1>:ud   r3.0<0;1,0>:ud    r4.3<0;1,0>:ud   {A@1}
        addc (8|M0)              r7.0<1>:ud    r2.0<0;1,0>:ud    r28.0<1;1,0>:ud  {AccWrEn,A@1}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                   {A@1}
        add (8|M0)               r19.1<2>:ud   r8.0<1;1,0>:ud    r50.0<0;1,0>:ud  {A@1}
        mov (8|M0)               r19.0<2>:d    r7.0<1;1,0>:d                      {A@1}
        send.ugm (8|M0)          r53      r19     null:0  0x0            0x04100580           {A@1,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {$1.dst}
        mul (8|M0)               r54.0<1>:f    r53.0<1;1,0>:f    0x3F75257D:f     {A@1}
        cmp (8|M0)    (ne)f1.0   null<1>:d     r37.0<1;1,0>:d    0:w              {A@1}
(f1.0)  add (8|M0)               r54.0<1>:f    r54.0<1;1,0>:f    r55.0<1;1,0>:f   {A@1}
        send.ugm (8|M0)          null     r19     r54:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
L6024:
        join (8|M0)                          L6040
L6040:
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.6<0;1,0>:ud    r26.0<1;1,0>:ud
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:d     r6.0<0;1,0>:d     1:w
(~f0.0) goto (8|M0)                          L6288                  L6288
L6088:
        addc (8|M0)              r2.0<1>:ud    r4.0<0;1,0>:ud    r28.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        addc (8|M0)              r11.0<1>:ud   r4.6<0;1,0>:ud    r28.0<1;1,0>:ud  {AccWrEn,Compacted,$13.src}
        sync.allrd                           ($6,$10,$15)
        add (8|M0)               r7.1<2>:ud    r3.0<1;1,0>:ud    r4.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r7.0<2>:d     r2.0<1;1,0>:d
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r9       r7      null:0  0x0            0x04100580           {A@2,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r13.1<2>:ud   r12.0<1;1,0>:ud   r4.7<0;1,0>:ud   {I@1}
        mov (8|M0)               r13.0<2>:d    r11.0<1;1,0>:d
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,$4.dst}
// where[e] (at e*4) is zero only for an expert being loaded. r64 on are used nowhere above.
        send.slm (8|M0)          r64      r9      null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r65.0<1>:d    r9.0<1;1,0>:d     4096:w               {A@1}
        send.slm (8|M0)          r10      r65     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    -1:w               {Compacted,$7.dst}
        send.ugm (8|M0)          null     r13     r10:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
// slots[16 + x] lists the cached routes, slots[32 + x] the loaded ones; ~0 is "not in this list".
        cmp (8|M0)    (ne)f0.0   null<1>:d     r64.0<1;1,0>:d    0:w               {$5.dst}
(f0.0)  sel (8|M0)               r66.0<1>:d    r10.0<1;1,0>:d    -1:w               {A@1}
(~f0.0) sel (8|M0)               r67.0<1>:d    r10.0<1;1,0>:d    -1:w               {A@1}
        add (8|M0)               r68.0<1>:d    r28.0<1;1,0>:d    64:w               {A@1}
        addc (8|M0)              r69.0<1>:ud   r4.6<0;1,0>:ud    r68.0<1;1,0>:ud    {AccWrEn,A@1}
        mov (8|M0)               r70.0<1>:ud   acc0.0<1;1,0>:ud
        add (8|M0)               r72.1<2>:ud   r70.0<1;1,0>:ud   r4.7<0;1,0>:ud     {A@1}
        mov (8|M0)               r72.0<2>:d    r69.0<1;1,0>:d                       {A@1}
        send.ugm (8|M0)          null     r72     r66:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
// A 64-bit address fills two registers (r72, r73), which the send above may still be reading.
        add (8|M0)               r76.0<1>:d    r28.0<1;1,0>:d    128:w              {A@1}
        addc (8|M0)              r77.0<1>:ud   r4.6<0;1,0>:ud    r76.0<1;1,0>:ud    {AccWrEn,A@1}
        mov (8|M0)               r78.0<1>:ud   acc0.0<1;1,0>:ud
        add (8|M0)               r80.1<2>:ud   r78.0<1;1,0>:ud   r4.7<0;1,0>:ud     {A@1}
        mov (8|M0)               r80.0<2>:d    r77.0<1;1,0>:d                       {A@1}
        send.ugm (8|M0)          null     r80     r67:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
L6288:
        join (8|M0)                          L6304
L6304:
(W)     mov (8|M0)               r127.0<1>:f   r25.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6328:
(W)     mov (16|M0)              null<1>:ud    0x97804177:ud
(W)     mov (16|M0)              null<1>:ud    0xEB052FFB:ud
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
