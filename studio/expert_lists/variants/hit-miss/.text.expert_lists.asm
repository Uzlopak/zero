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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
        mov (8|M0)               r3.0<1>:d     r1.0<1;1,0>:uw                   {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
// f0.0: the slots are a pool's (r5.13, argument 6). A cached list then stays at its expert's number, and its
// length carries the slot's distance from that number in the upper half, which the expert kernels add.
(W)     cmp (8|M0)    (ne)f0.0   null<1>:d     r5.5<0;1,0>:d     0:w              {A@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r3.0<1;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L472                  L472
L360:
        add (8|M0)               r8.0<1>:d     r5.0<0;1,0>:d     r3.0<1;1,0>:d    {Compacted}
        mov (8|M0)               r11.0<1>:d    0:w
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r9.1<2>:ud    r14.0<1;0>:ud     r8.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r9.0<2>:d     r7.0<1;1,0>:d
        send.ugm (8|M0)          null     r9      r11:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
// The cached lengths again, by whether the weights are in place: counts[2n+x] for those that are, counts[3n+x]
// for those being loaded. Zero both. r63 = 4n, the bytes between the arrays.
        shl (8|M0)               r63.0<1>:ud   r5.0<0;1,0>:ud    2:w               {A@1}
        add (8|M0)               r64.0<1>:ud   r6.0<1;1,0>:ud    r63.0<1;1,0>:ud   {A@1}
        addc (8|M0)              r65.0<1>:ud   r64.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,A@1}
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {A@1}
        add (8|M0)               r67.1<2>:ud   r66.0<1;1,0>:ud   r4.3<0;1,0>:ud   {A@1}
        mov (8|M0)               r67.0<2>:ud   r65.0<1;1,0>:ud                 {A@1}
        send.ugm (8|M0)          null     r67     r11:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
// The addresses of that store are r67 and r68 (lanes 4-7): wait until it has read them before r68 is reused.
        sync.nop                             null                             {$13.src}
        add (8|M0)               r68.0<1>:ud   r64.0<1;1,0>:ud   r63.0<1;1,0>:ud   {A@1}
        addc (8|M0)              r69.0<1>:ud   r68.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,A@1}
        mov (8|M0)               r70.0<1>:ud   acc0.0<1;1,0>:ud                 {A@1}
        add (8|M0)               r71.1<2>:ud   r70.0<1;1,0>:ud   r4.3<0;1,0>:ud   {A@1}
        mov (8|M0)               r71.0<2>:ud   r69.0<1;1,0>:ud                 {A@1}
        send.ugm (8|M0)          null     r71     r11:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
L472:
        join (8|M0)                          L488
L488:
(W)     send.ugm (1|M0)          r12      r2      null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.ugm.none.group
(W)     mov (1|M0)               r13.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r13.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r12.0<1;1,0>:ud                  {$4.dst}
(W)     send.gtwy (1|M0)         null     r13     null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(~f1.0) goto (8|M0)                          L1392                  L1392
L592:
        shl (8|M0)               r15.0<1>:d    r3.0<1;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r16.0<1>:ud   r4.0<0;1,0>:ud    r15.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r18.1<2>:ud   r17.0<1;1,0>:ud   r4.1<0;1,0>:ud   {I@1}
        mov (8|M0)               r18.0<2>:d    r16.0<1;1,0>:d
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04100580           {A@1,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (eq)f0.1   null<1>:d     r20.0<1;1,0>:d    0:w               {$6.dst}
(f0.1)  goto (8|M0)                          L1392                  L1392
L696:
// plan[256+x] is set for an expert being loaded.
        addc (8|M0)              r72.0<1>:ud   r16.0<1;1,0>:ud   0x400:ud          {AccWrEn,A@1}
        mov (8|M0)               r73.0<1>:ud   acc0.0<1;1,0>:ud                 {A@1}
        add3 (8|M0)              r74.1<2>:ud   r73.0<1;0>:ud     r17.0<1;0>:ud     r4.1<0>:ud       {A@1}
        mov (8|M0)               r74.0<2>:ud   r72.0<1;1,0>:ud                 {A@1}
        send.ugm (8|M0)          r75      r74     null:0  0x0            0x04100580           {A@1,$12} // wr:2+0, rd:1; load.ugm.d32.a64
        addc (8|M0)              r22.0<1>:ud   r4.2<0;1,0>:ud    r15.0<1;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r21.0<1>:d    r5.0<0;0>:d       r20.0<1;0>:d      -1:w
(f0.0)  add (8|M0)               r21.0<1>:d    r3.0<1;1,0>:d     r5.0<0;1,0>:d     {I@1}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r27.0<1>:ud   r4.4<0;1,0>:ud    r15.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r24.1<2>:ud   r23.0<1;1,0>:ud   r4.3<0;1,0>:ud   {I@2}
        mov (8|M0)               r24.0<2>:d    r22.0<1;1,0>:d
        shl (8|M0)               r31.0<1>:d    r21.0<1;1,0>:d    2:w               {Compacted}
        send.ugm (8|M0)          r26      r24     null:0  0x0            0x04100580           {A@2,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r32.0<1>:ud   r31.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (8|M0)               r34.0<1>:ud   r21.0<1;1,0>:ud   30:w
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r33.0<1>:d    0:w
        add3 (8|M0)              r37.1<2>:ud   r36.0<1;0>:ud     r34.0<1;0>:ud     r4.3<0>:ud       {I@2}
        mov (8|M0)               r37.0<2>:d    r32.0<1;1,0>:d
        add (8|M0)               r29.1<2>:ud   r28.0<1;1,0>:ud   r4.5<0;1,0>:ud
        mov (8|M0)               r29.0<2>:d    r27.0<1;1,0>:d
        addc (8|M0)              r39.0<1>:ud   r31.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r41.1<2>:ud   r40.0<1;0>:ud     r34.0<1;0>:ud     r4.5<0>:ud       {I@1}
        mov (8|M0)               r41.0<2>:d    r39.0<1;1,0>:d
        mov (8|M0)               r60.0<1>:d    r26.0<1;1,0>:d                    {$7.dst}
(f0.0)  add3 (8|M0)              r61.0<1>:d    r20.0<1;0>:d      -r3.0<1;0>:d      -1:w
(f0.0)  shl (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    16:w              {I@1}
(f0.0)  or (8|M0)                r60.0<1>:d    r60.0<1;1,0>:d    r61.0<1;1,0>:d    {I@1}
        send.ugm (8|M0)          null     r37     r60:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
// The same value at counts[dst+n], or at counts[dst+2n] while the expert is being loaded.
        cmp (8|M0)    (ne)f0.1   null<1>:d     r75.0<1;1,0>:d    0:w               {$12.dst}
        add (8|M0)               r76.0<1>:ud   r31.0<1;1,0>:ud   r63.0<1;1,0>:ud   {A@1}
(f0.1)  add (8|M0)               r76.0<1>:ud   r76.0<1;1,0>:ud   r63.0<1;1,0>:ud   {A@1}
        addc (8|M0)              r77.0<1>:ud   r76.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,A@1}
        mov (8|M0)               r78.0<1>:ud   acc0.0<1;1,0>:ud                 {A@1}
        add (8|M0)               r79.1<2>:ud   r78.0<1;1,0>:ud   r4.3<0;1,0>:ud   {A@1}
        mov (8|M0)               r79.0<2>:ud   r77.0<1;1,0>:ud                 {A@1}
        send.ugm (8|M0)          null     r79     r60:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
        send.ugm (8|M0)          null     r24     r33:1   0x0            0x04000584           {$8} // wr:2+1, rd:0; store.ugm.d32.a64
        cmp (8|M0)    (eq)f1.1   null<1>:d     r26.0<1;1,0>:d    0:w
        send.ugm (8|M0)          r35      r29     null:0  0x0            0x04100580           {$9} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          null     r41     r35:1   0x0            0x04000584           {A@2,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L1392                  L1392
L1056:
(W)     mul (8|M0)               acc0.0<1>:d   r5.1<0;1,0>:d     r3.0<2;1,0>:uw   {Compacted}
        mach (8|M0)              r43.0<1>:d    r5.1<0;1,0>:d     r3.0<1;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r21.0<1;1,0>:d    r5.2<0;1,0>:uw   {Compacted}
(W)     mov (1|M0)               r5.2<1>:d     r4.6<0;1,0>:d
(W)     mov (1|M0)               r5.3<1>:d     r4.7<0;1,0>:d
(W)     mov (1|M0)               r5.4<1>:d     0:w
        mach (8|M0)              r44.0<1>:d    r21.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted}
L1136:
        add (8|M0)               r45.0<1>:d    r43.0<1;1,0>:d    r5.4<0;1,0>:d    {Compacted,I@2}
        add (8|M0)               r52.0<1>:d    r44.0<1;1,0>:d    r5.4<0;1,0>:d    {Compacted,I@2}
        shl (8|M0)               r46.0<1>:d    r45.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r45.0<1>:ud   r45.0<1;1,0>:ud   30:w
        addc (8|M0)              r47.0<1>:ud   r46.0<1;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (8|M0)               r53.0<1>:d    r52.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r5.4<1>:d     r5.4<0;1,0>:d     1:w
        add3 (8|M0)              r48.1<2>:ud   r50.0<1;0>:ud     r45.0<1;0>:ud     r5.3<0>:ud       {I@2}
        mov (8|M0)               r48.0<2>:d    r47.0<1;1,0>:d
        addc (8|M0)              r54.0<1>:ud   r53.0<1;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (8|M0)          r51      r48     null:0  0x0            0x04100580           {A@2,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        shr (8|M0)               r52.0<1>:ud   r52.0<1;1,0>:ud   30:w
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.4<0;1,0>:ud    r26.0<1;1,0>:ud
        mov (8|M0)               r58.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r55.1<2>:ud   r58.0<1;0>:ud     r52.0<1;0>:ud     r5.3<0>:ud       {I@1}
        mov (8|M0)               r55.0<2>:d    r54.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$11.dst}
        send.ugm (8|M0)          null     r55     r51:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto.b (8|M0)                        L1392                  L1136
L1392:
        join (8|M0)                          L1408
L1408:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1432:
(W)     mov (16|M0)              null<1>:ud    0x2F823586:ud
(W)     mov (16|M0)              null<1>:ud    0xF92816FD:ud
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
