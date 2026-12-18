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
(W)     mov (8|M0)               r21.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               r6.4<1>:f     r4.4<0;1,0>:f                    {A@1}
(W)     mov (1|M0)               r6.5<1>:f     r4.5<0;1,0>:f
        sync.nop                             null                             {Compacted,$0.dst}
(W)     addc (1|M0)              r2.0<1>:ud    r6.4<0;1,0>:ud    0x14:ud              {AccWrEn,F@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.dst}
(W)     mov (1|M0)               r8.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r3.0<0;1,0>:ud    r6.5<0;1,0>:ud   {A@1}
(W)     send.ugm (1|M0)          r7       r8      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r7.0<0;1,0>:d     0:w               {$3.dst}
(f1.1)  goto (8|M0)                          L5608                  L5608
L440:
(W)     mov (2|M0)               r2.0<1>:ud    r4.6<1;1,0>:ud
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r6.0<0;1,0>:d     0:w
(W)     send.ugm (1|M0)          r22      r2      null:0  0x0            0x0210B780           {A@2,$4} // wr:1+0, rd:1; load.ugm.d64x4t.a64
(W)     shl (1|M0)               r3.0<1>:d     r21.1<0;1,0>:d    7:w               {Compacted}
        add3 (8|M0)              r26.0<1>:d    r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
(W)     mov (1|M0)               r6.6<1>:d     r22.0<0;1,0>:d                   {$4.dst}
(W)     mov (1|M0)               r6.7<1>:d     r22.1<0;1,0>:d
(W)     mov (1|M0)               r23.0<1>:d    r22.2<0;1,0>:d
(W)     mov (1|M0)               r23.1<1>:d    r22.3<0;1,0>:d
(W)     mov (1|M0)               r23.2<1>:d    r22.6<0;1,0>:d
(f1.0)  goto (8|M0)                          L2304                  L2304
L608:
(W)     addc (1|M0)              r2.0<1>:ud    r6.4<0;1,0>:ud    0x1C:ud              {AccWrEn}
(W)     not (1|M0)               r4.3<1>:d     r21.6<0;1,0>:d
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r8.1<2>:ud    r3.0<0;1,0>:ud    r6.5<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r23.3<1>:d    r23.2<0;0>:d      -r5.7<0;0>:d      -r4.3<0>:d
(W)     send.ugm (1|M0)          r24      r8      null:0  0x0            0x02109580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x2t.a64
        sync.nop                             null                             {Compacted,$5.dst}
(W)     sel (1|M0)    (lt)f0.0   r24.2<1>:ud   r23.3<0;1,0>:ud   r24.1<0;1,0>:ud  {I@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r24.2<0;1,0>:ud   r24.0<0;1,0>:ud  {I@1}
(~f0.1) goto (8|M0)                          L2304                  L5608
L760:
// r4.3 is this row's start in the shared history. A breaker byte is
// zero for no match, otherwise one plus its latest start, capped at 8.
// The host keeps window + rows - 1 IDs, so every row starts at 0..7.
// Ignore earlier breakers at the continuation and both suffix positions.
(W)     add (1|M0)               r4.3<1>:d     r23.3<0;1,0>:d    -r24.2<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:ud  r21.6<0;1,0>:ud   r5.12<0;1,0>:uw
        add3 (8|M0)              r28.0<1>:d    r4.3<0;0>:d       r24.0<0;0>:d      r26.0<1>:d       {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r21.6<0;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r28.0<1;1,0>:ud   r23.3<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r23.6<1>:d    r5.4<0;1,0>:d
(W)     mov (1|M0)               r23.7<1>:d    r5.5<0;1,0>:d
(W)     mov (1|M0)               r23.5<1>:d    r3.0<0;1,0>:d                    {I@5}
(W)     mov (1|M0)               r23.4<1>:ud   r2.0<0;1,0>:ud                   {I@4}
(~f0.0) goto (8|M0)                          L2304                  L5608
L928:
(W)     addc (1|M0)              r2.0<1>:ud    r6.4<0;1,0>:ud    0x30:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r30.0<2>:f    r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r30.1<2>:ud   r3.0<0;1,0>:ud    r6.5<0;1,0>:ud   {I@1}
L976:
        shl (8|M0)               r2.0<1>:d     r28.0<1;1,0>:d    2:w               {Compacted,F@1}
        shr (8|M0)               r8.0<1>:ud    r28.0<1;1,0>:ud   30:w
        addc (8|M0)              r3.0<1>:ud    r6.6<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r6.7<0;0>:ud      r8.0<1>:ud       {I@3}
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d
        send.ugm (8|M0)          r25      r10     null:0  0x0            0x04100580           {A@1,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r25.0<1;1,0>:ud   r5.6<0;1,0>:ud   {$7.dst}
(~f1.1) goto (8|M0)                          L2216                  L2216
L1128:
        addc (8|M0)              r2.0<1>:ud    r23.0<0;1,0>:ud   r28.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r8.1<2>:ud    r3.0<1;1,0>:ud    r23.1<0;1,0>:ud  {I@1}
        mov (8|M0)               r8.0<2>:d     r2.0<1;1,0>:d
        send.ugm (8|M0)          r7       r8      null:0  0x0            0x04100980           {A@1,$8} // wr:2+0, rd:1; load.ugm.d8u32.a64
        cmp (8|M0)    (le)f1.0   null<1>:uw    r7.0<4;1,0>:ub    r4.6<0;1,0>:uw   {$8.dst}
(~f1.0) goto (8|M0)                          L2216                  L2216
L1224:
(W)     send.ugm (1|M0)          r3       r30     null:0  0x0            0x02108580           {$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        add3 (8|M0)              r2.0<1>:d     r28.0<1;0>:d      -r23.3<0;0>:d     r24.2<0>:d
        sync.nop                             null                             {Compacted,$9.dst}
        sel (8|M0)    (lt)f0.0   r27.0<1>:ud   r2.0<1;1,0>:ud    r3.0<0;1,0>:ud   {Compacted,I@1}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r27.0<1;1,0>:d    0:w               {I@1}
(f0.1)  goto (8|M0)                          L2008                  L2008
L1304:
        mov (8|M0)               r31.0<1>:d    0:w
L1320:
        not (8|M0)               r29.0<1>:d    r31.0<1;1,0>:d                   {I@1}
        add (8|M0)               r32.0<1>:d    r28.0<1;1,0>:d    r29.0<1;1,0>:d   {Compacted,I@1}
        addc (8|M0)              r2.0<1>:ud    r23.0<0;1,0>:ud   r32.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r8.1<2>:ud    r3.0<1;1,0>:ud    r23.1<0;1,0>:ud  {I@1}
        mov (8|M0)               r8.0<2>:d     r2.0<1;1,0>:d
        send.ugm (8|M0)          r7       r8      null:0  0x0            0x04100980           {A@1,$10} // wr:2+0, rd:1; load.ugm.d8u32.a64
        cmp (8|M0)    (le)f0.0   null<1>:uw    r7.0<4;1,0>:ub    r4.6<0;1,0>:uw   {$10.dst}
(f0.0)  goto (8|M0)                          L1472                  L1472
L1440:
        mov (8|M0)               r33.0<1>:d    0:w
        goto (8|M0)                          L1472                  L1912
L1472:
        join (8|M0)                          L1912
L1488:
        add (8|M0)               r34.0<1>:d    r23.3<0;1,0>:d    r29.0<1;1,0>:d   {Compacted}
        addc (8|M0)              r2.0<1>:ud    r23.0<0;1,0>:ud   r34.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r8.1<2>:ud    r3.0<1;1,0>:ud    r23.1<0;1,0>:ud  {I@1}
        mov (8|M0)               r8.0<2>:d     r2.0<1;1,0>:d
        send.ugm (8|M0)          r7       r8      null:0  0x0            0x04100980           {A@1,$11} // wr:2+0, rd:1; load.ugm.d8u32.a64
        cmp (8|M0)    (le)f1.1   null<1>:uw    r7.0<4;1,0>:ub    r4.6<0;1,0>:uw   {$11.dst}
(f1.1)  goto (8|M0)                          L1624                  L1624
L1592:
        mov (8|M0)               r33.0<1>:d    0:w
        goto (8|M0)                          L1624                  L1912
L1624:
        join (8|M0)                          L1912
L1640:
        shl (8|M0)               r2.0<1>:d     r32.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r7.0<1>:d     r34.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r3.0<1>:ud    r6.6<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (8|M0)               r9.0<1>:ud    r32.0<1;1,0>:ud   30:w
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r6.6<0;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@4}
        shr (8|M0)               r12.0<1>:ud   r34.0<1;1,0>:ud   30:w
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud
        add3 (8|M0)              r13.0<1>:ud   r10.0<1;0>:ud     r6.7<0;0>:ud      r9.0<1>:ud       {I@4}
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r6.7<0;0>:ud      r12.0<1>:ud      {I@3}
        mov (8|M0)               r16.1<2>:ud   r13.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r16.0<2>:d    r3.0<1;1,0>:d
        mov (8|M0)               r18.1<2>:ud   r14.0<1;1,0>:ud                  {I@3}
        mov (8|M0)               r18.0<2>:d    r8.0<1;1,0>:d
        send.ugm (8|M0)          r2       r16     null:0  0x0            0x04100580           {A@3,$12} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r15      r18     null:0  0x0            0x04100580           {A@1,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$13.dst}
        cmp (8|M0)    (eq)f1.0   r20.0<1>:d    r2.0<1;1,0>:d     r15.0<1;1,0>:d   {$12.dst}
        cmp (8|M0)    (eq)f0.1   r33.0<1>:d    r2.0<1;1,0>:d     r15.0<1;1,0>:d
        add3 (8|M0)              r31.0<1>:d    r31.0<1;0>:d      -r20.0<1;0>:d     0:w               {I@2}
L1912:
        join (8|M0)                          L1976
L1928:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r31.0<1;1,0>:ud   r27.0<1;1,0>:ud  {I@2}
(f0.0)  cmp (8|M0)    (ne)f0.0   null<1>:d     r33.0<1;1,0>:d    0:w
(f0.0)  goto.b (8|M0)                        L1976                  L1320
L1976:
        join (8|M0)                          L2008
L1992:
        goto (8|M0)                          L2008                  L2040
L2008:
        join (8|M0)                          L2040
L2024:
        mov (8|M0)               r31.0<1>:d    0:w
L2040:
        join (8|M0)                          L2216
L2056:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r31.0<1;1,0>:ud   r24.0<0;1,0>:ud  {I@2}
(f1.0)  goto (8|M0)                          L2216                  L2216
L2088:
        addc (8|M0)              r2.0<1>:ud    r23.4<0;1,0>:ud   r25.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r23.5<0;1,0>:ud
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    30:w
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@3}
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    r23.6<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r23.7<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d
        send.ugm (8|M0)          null     r10     r31:1   0x0            0x04000591           {A@1,$6} // wr:2+1, rd:0; atomic_umax.ugm.d32.a64
L2216:
        join (8|M0)                          L2272
L2232:
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    r6.1<0;1,0>:d    {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r28.0<1;1,0>:ud   r23.3<0;1,0>:ud  {I@1}
(f0.1)  goto.b (8|M0)                        L2272                  L976
L2272:
        join (8|M0)                          L2304
L2288:
        goto (8|M0)                          L2304                  L5608
L2304:
        join (8|M0)                          L5608
L2320:
(W)     mul (1|M0)               acc0.0<1>:ud  r5.7<0;1,0>:ud    r5.12<0;1,0>:uw
(W)     mach (1|M0)              r3.0<1>:ud    r5.7<0;1,0>:ud    r5.6<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r24.3<1>:d    r22.4<0;1,0>:d
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r24.6<1>:d    r3.0<0;1,0>:d                    {I@3}
(W)     mov (1|M0)               r24.5<1>:ud   r2.0<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r24.4<1>:d    r22.5<0;1,0>:d
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r24.5<0;1,0>:ud   r26.0<1;1,0>:ud  {I@2}
(W)     mov (1|M0)               r36.0<2>:d    r24.3<0;1,0>:d
(W)     mov (1|M0)               r36.1<2>:d    r24.4<0;1,0>:d                   {I@3}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:d     r24.6<0;1,0>:d    0:w
(~f1.1) cmp (8|M0)    (gt)f1.1   null<1>:ud    r24.6<0;1,0>:ud   0x0:uw
(~f1.1) goto (8|M0)                          L2824                  L2824
L2520:
(W)     mov (1|M0)               r24.7<1>:d    r5.4<0;1,0>:d
(W)     mov (1|M0)               r30.2<1>:d    r5.5<0;1,0>:d
        mov (8|M0)               r35.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r37.0<1>:d    0:w
L2576:
        shl (8|M0)               r2.0<1>:d     r35.0<1;1,0>:d    2:w               {Compacted,F@1}
        shl (8|M0)               r8.0<1>:d     r37.0<1;1,0>:d    2:w               {Compacted,I@2}
        addc (8|M0)              r7.0<1>:ud    r2.0<1;1,0>:ud    r24.7<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        shr (8|M0)               r3.0<1>:ud    r35.0<1;1,0>:ud   30:w
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r38.0<1>:ud   r35.0<1;1,0>:ud   r6.1<0;1,0>:ud   {AccWrEn,Compacted}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@3}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r38.0<1;1,0>:ud   r24.5<0;1,0>:ud  {I@2}
        add (8|M0)               r37.0<1>:ud   acc0.0<1;1,0>:ud  r37.0<1;1,0>:ud
        mov (8|M0)               r9.0<1>:d     0:w                               {$14.src}
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r30.2<0>:ud      {I@4}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:d     r37.0<1;1,0>:d    r24.6<0;1,0>:d   {I@3}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d
        send.ugm (8|M0)          null     r10     r9:1    0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) cmp (8|M0)    (lt)f1.1   null<1>:ud    r37.0<1;1,0>:ud   r24.6<0;1,0>:ud
(~f1.1) goto (8|M0)                          L2824                  L2824
L2792:
        mov (8|M0)               r35.0<1>:d    r38.0<1;1,0>:d
(W)     jmpi                                 L2576
L2824:
        join (8|M0)                          L5608
L2840:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r26.0<1;1,0>:ud   r23.2<0;1,0>:ud
(~f0.0) goto (8|M0)                          L5608                  L5608
L2872:
(W)     mov (1|M0)               r30.3<1>:d    r5.0<0;1,0>:d
(W)     mov (1|M0)               r30.4<1>:d    r5.1<0;1,0>:d
(W)     mov (1|M0)               r30.5<1>:d    r5.2<0;1,0>:d
(W)     mov (1|M0)               r30.6<1>:d    r5.3<0;1,0>:d
(W)     mov (1|M0)               r30.7<1>:d    1:w
        mov (8|M0)               r39.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
L2960:
        shl (8|M0)               r2.0<1>:d     r39.0<1;1,0>:d    2:w               {Compacted,F@1}
        mov (8|M0)               r51.0<1>:ud   0:uw
        shr (8|M0)               r8.0<1>:ud    r39.0<1;1,0>:ud   30:w               {$2.src}
        addc (8|M0)              r3.0<1>:ud    r6.6<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r6.7<0;0>:ud      r8.0<1>:ud       {I@3}
        sync.allrd                           ($1,$6,$15)
        mov (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d
        send.ugm (8|M0)          r40      r10     null:0  0x0            0x04100580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r40.0<1;1,0>:ud   r5.6<0;1,0>:ud   {$3.dst}
(f1.1)  goto (8|M0)                          L3160                  L3160
L3128:
        mov (8|M0)               r41.0<1>:d    0:w                               {$15.dst}
        goto (8|M0)                          L3160                  L3280
L3160:
        join (8|M0)                          L3280
L3176:
        mad (8|M0)               r8.0<1>:d     r30.14<0;0>:w     r40.0<1;0>:d      3:w
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r30.3<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r30.4<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d
        send.ugm (8|M0)          r41      r10     null:0  0x0            0x04100580           {A@1,$15} // wr:2+0, rd:1; load.ugm.d32.a64
L3280:
        join (8|M0)                          L5608
L3296:
(W)     send.ugm (1|M0)          r42      r36     null:0  0x0            0x02108580           {$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r40.0<1;1,0>:ud   r5.6<0;1,0>:ud
(~f0.0) cmp (8|M0)    (eq)f0.0   null<1>:d     r42.0<0;1,0>:d    0:w               {$4.dst}
(f0.0)  goto (8|M0)                          L5392                  L5392
L3360:
        cmp (8|M0)    (eq)f0.1   null<1>:d     r41.0<1;1,0>:d    0:w               {$15.dst}
(W)     mov (1|M0)               r36.2<1>:d    0:w
(W)     mov (1|M0)               r42.1<1>:d    1:w
L3408:
(W)     shl (1|M0)               r2.0<1>:d     r42.1<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r4.3<1>:ud    r42.1<0;1,0>:ud   30:w
(W)     addc (1|M0)              r3.0<1>:ud    r24.3<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r36.3<1>:d    r42.1<0;1,0>:d    1:w
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r24.4<0;0>:ud     r4.3<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r44      r8      null:0  0x0            0x02108580           {A@1,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f0.1) goto (8|M0)                          L3576                  L3576
L3528:
(W)     mov (1|M0)               r2.0<2>:b     0:w
        mov (8|M0)               r43.0<1>:b    r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L3576                  L5280
L3576:
        join (8|M0)                          L5280
L3592:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r44.0<0;1,0>:d    0:w               {$0.dst}
(W)     mov (1|M0)               r36.4<1>:d    1:w
L3624:
(f0.0)  goto (8|M0)                          L5136                  L5136
L3640:
(W)     mov (1|M0)               r36.5<1>:d    r44.0<0;1,0>:d
        mov (8|M0)               r46.0<1>:d    r36.4<0;1,0>:d                   {I@3}
        mov (8|M0)               r45.0<1>:f    r39.0<1;1,0>:f                   {Compacted}
L3680:
        cmp (8|M0)    (eq)f1.0   null<1>:d     r46.0<1;1,0>:d    0:w               {I@1}
(~f1.0) goto (8|M0)                          L4216                  L4216
L3712:
        mov (8|M0)               r26.0<1>:d    r45.0<1;1,0>:d                   {F@1}
L3728:
        cmp (8|M0)    (eq)f1.1   null<1>:d     r26.0<1;1,0>:d    0:w               {I@1}
(f1.1)  goto (8|M0)                          L4184                  L4992
L3760:
        add (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    -1:w               {Compacted}
        shl (8|M0)               r2.0<1>:d     r26.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r26.0<1;1,0>:ud   30:w
        addc (8|M0)              r3.0<1>:ud    r6.6<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r6.7<0;0>:ud      r8.0<1>:ud       {I@3}
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d
        send.ugm (8|M0)          r48      r10     null:0  0x0            0x04100580           {A@1,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r48.0<1;1,0>:ud   r5.6<0;1,0>:ud   {$1.dst}
(f1.0)  goto (8|M0)                          L3968                  L3968
L3920:
        mov (8|M0)               r46.0<1>:d    0:w
        mov (8|M0)               r47.0<1>:d    0:w
        goto (8|M0)                          L3968                  L4104
L3968:
        join (8|M0)                          L4104
L3984:
        mad (8|M0)               r8.0<1>:d     r30.14<0;0>:w     r48.0<1;0>:d      3:w
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r30.3<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r30.4<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d
        send.ugm (8|M0)          r46      r10     null:0  0x0            0x04100580           {A@1,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f1.0   r47.0<1>:d    r46.0<1;1,0>:d    0:w               {$5.dst}
L4104:
        join (8|M0)                          L4184
L4120:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r47.0<1;1,0>:d    0:w               {I@2}
(~f1.1) goto (8|M0)                          L4184                  L4992
L4152:
        cmp (8|M0)    (eq)f1.0   null<1>:d     r46.0<1;1,0>:d    0:w
(f1.0)  goto.b (8|M0)                        L4184                  L3728
L4184:
        join (8|M0)                          L4216
L4200:
        goto (8|M0)                          L4216                  L4360
L4216:
        join (8|M0)                          L4360
L4232:
        shl (8|M0)               r2.0<1>:d     r45.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r45.0<1;1,0>:ud   30:w
        addc (8|M0)              r3.0<1>:ud    r6.6<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r26.0<1>:f    r45.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r6.7<0;0>:ud      r8.0<1>:ud       {I@3}
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d
        send.ugm (8|M0)          r48      r10     null:0  0x0            0x04100580           {A@1,$1} // wr:2+0, rd:1; load.ugm.d32.a64
L4360:
        join (8|M0)                          L4992
L4376:
        mul (8|M0)               r8.0<1>:d     r48.0<1;1,0>:d    3:w               {Compacted,$1.dst}
(W)     add (1|M0)               r36.6<1>:d    r36.5<0;1,0>:d    -1:w
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r30.3<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (8|M0)               r49.0<1>:d    r46.0<1;1,0>:d    -1:w               {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r30.4<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@1,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r9.0<1>:d     r9.0<1;0>:d       r46.0<1;0>:d      -1:w               {$6.dst}
        addc (8|M0)              r7.0<1>:ud    r30.5<0;1,0>:ud   r9.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r36.3<0;1,0>:ud   r36.6<0;1,0>:ud  {AccWrEn}
        add (8|M0)               r18.1<2>:ud   r12.0<1;1,0>:ud   r30.6<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r2.2<1>:ud    r13.0<0;1,0>:ud   30:w               {I@3}
(W)     mov (1|M0)               r13.1<1>:ud   r15.0<0;1,0>:ud                  {I@2}
        mov (8|M0)               r18.0<2>:d    r7.0<1;1,0>:d
(W)     shl (2|M0)               r2.0<1>:d     r13.0<1;1,0>:d    2:w               {Compacted,I@2}
        send.ugm (8|M0)          r8       r18     null:0  0x0            0x04100980           {A@2,$7} // wr:2+0, rd:1; load.ugm.d8u32.a64
(W)     addc (1|M0)              r16.0<1>:ud   r2.0<0;1,0>:ud    r24.3<0;1,0>:ud  {AccWrEn,I@1}
(W)     or (1|M0)                r4.3<1>:d     r2.1<0;1,0>:d     r2.2<0;1,0>:d
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r16.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r3.0<0;0>:ud      r4.3<0;0>:ud      r24.4<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r9       r10     null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        mov (8|M0)               r11.0<1>:uw   r8.0<4;1,0>:ub                   {$7.dst}
        sync.nop                             null                             {Compacted,$8.dst}
        cmp (8|M0)    (ne)f1.0   null<1>:d     r9.0<0;1,0>:d     r11.0<1;1,0>:uw  {I@1}
(~f1.0) goto (8|M0)                          L4824                  L4824
L4776:
(W)     mov (1|M0)               r2.0<2>:b     0:w
        mov (8|M0)               r43.0<1>:b    r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L4824                  L5072
L4824:
        join (8|M0)                          L4992
L4840:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r36.6<0;1,0>:d    0:w
(~f1.1) goto (8|M0)                          L4920                  L4920
L4872:
// r26 is the start token of the complete byte match ending in r39.
// Keep checking offsets and patterns if a later start could cover more
// rows. A match within one token or visible to all rows is final.
        add (8|M0)               r52.0<1>:ud   r26.0<1;1,0>:ud   1:uw
        sel (8|M0)    (ge)f0.0   r51.0<1>:ud   r51.0<1;1,0>:ud   r52.0<1;1,0>:ud  {I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r52.0<1;1,0>:ud   r5.7<0;1,0>:ud
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r26.0<1;1,0>:ud   r39.0<1;1,0>:ud
(~f1.0) sel (8|M0)               r53.0<1>:d    r30.7<0;1,0>:d    0:w
        mov (8|M0)               r43.0<1>:b    r53.0<4;1,0>:b                   {I@1}
        goto (8|M0)                          L4920                  L5072
L4920:
        join (8|M0)                          L4992
L4936:
(W)     mov (1|M0)               r36.5<1>:d    r36.6<0;1,0>:d
        mov (8|M0)               r46.0<1>:f    r49.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r45.0<1>:d    r26.0<1;1,0>:d
(W)     jmpi                                 L3680
L4992:
        join (8|M0)                          L5072
L5008:
(W)     mov (1|M0)               r2.0<2>:b     0:w
        mov (8|M0)               r50.0<1>:d    -1:w
        mov (8|M0)               r43.0<1>:b    r2.0<0;1,0>:b                    {I@2}
        goto (8|M0)                          L5072                  L5200
L5072:
        join (8|M0)                          L5136
L5088:
(W)     mov (1|M0)               r2.0<1>:hf    -qnan(0x1FF):hf                              {I@3}
(f1.0)  sel (8|M0)               r50.0<1>:d    r2.0<0;1,0>:w     0:w               {F@1}
        goto (8|M0)                          L5136                  L5200
L5136:
        join (8|M0)                          L5200
L5152:
(W)     mov (1|M0)               r2.0<2>:b     1:w
        mov (8|M0)               r50.0<1>:d    0:w
        mov (8|M0)               r43.0<1>:b    r2.0<0;1,0>:b                    {I@2}
L5200:
        join (8|M0)                          L5280
L5216:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r50.0<1;1,0>:d    0:w               {I@3}
(W)     add (1|M0)               r36.4<1>:d    r36.4<0;1,0>:d    1:w
(f1.1)  cmp (8|M0)    (le)f1.1   null<1>:ud    r36.4<0;1,0>:ud   r41.0<1;1,0>:ud  {I@1}
(f1.1)  goto.b (8|M0)                        L5280                  L3624
L5280:
        join (8|M0)                          L5392
L5296:
        cmp (8|M0)    (eq)f1.0   null<1>:uw    r43.0<1;1,0>:ub   0:uw
(W)     add (1|M0)               r36.2<1>:d    r36.2<0;1,0>:d    1:w
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r36.2<0;1,0>:ud   r42.0<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L5392                  L5432
L5360:
(W)     add3 (1|M0)              r42.1<1>:d    r42.1<0;0>:d      r44.0<0;0>:d      1:w               {$0.dst}
(W)     jmpi                                 L3408
L5392:
        join (8|M0)                          L5432
L5408:
// An invalid token must stop every row, even with no configured breakers.
        cmp (8|M0)    (ge)f0.0   r51.0<1>:ud   r40.0<1;1,0>:ud   r5.6<0;1,0>:ud
L5432:
        join (8|M0)                          L5608
L5448:
        addc (8|M0)              r2.0<1>:ud    r23.0<0;1,0>:ud   r39.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r26.0<1>:d    r39.0<1;1,0>:d    r6.1<0;1,0>:d    {Compacted}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r26.0<1;1,0>:ud   r23.2<0;1,0>:ud  {I@2}
        sel (8|M0)    (lt)f0.0   r7.0<1>:ud    r51.0<1;1,0>:ud   8:uw
        sync.nop                             null                             {Compacted,$0.src}
        add (8|M0)               r8.1<2>:ud    r3.0<1;1,0>:ud    r23.1<0;1,0>:ud  {I@3}
        mov (8|M0)               r8.0<2>:d     r2.0<1;1,0>:d
        send.ugm (8|M0)          null     r8      r7:1    0x0            0x04000984           {A@1,$2} // wr:2+1, rd:0; store.ugm.d8u32.a64
(~f1.0) goto (8|M0)                          L5608                  L5608
L5576:
        mov (8|M0)               r39.0<1>:d    r26.0<1;1,0>:d
(W)     jmpi                                 L2960
L5608:
        join (8|M0)                          L5624
L5624:
(W)     mov (8|M0)               r127.0<1>:f   r21.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5648:
(W)     mov (16|M0)              null<1>:ud    0x5BAD4A0E:ud
(W)     mov (16|M0)              null<1>:ud    0x62920758:ud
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
