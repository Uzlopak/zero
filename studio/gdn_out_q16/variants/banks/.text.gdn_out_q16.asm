L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r41.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    4:w
(W)     mov (1|M0)               r42.0<1>:d    r41.6<0;1,0>:d                   {I@4}
(W)     shl (1|M0)               r2.0<1>:d     r41.1<0;1,0>:d    4:w               {Compacted}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x22108500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r42.1<1>:d    r41.8<0;1,0>:ub   r2.0<0;1,0>:d    {I@1}
(W)     mov (1|M0)               r42.2<1>:d    r4.0<0;1,0>:d                    {$1.dst}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r42.0<0;1,0>:ud   r42.2<0;1,0>:ud  {I@1}
(W&f1.1) cmp (8|M0)   (lt)f1.1   null<1>:ud    r42.1<0;1,0>:ud   r2.2<0;1,0>:ud
(~f1.1) goto (8|M0)                          L6440                  L6440
L264:
(W)     mul (1|M0)               acc0.0<1>:d   r42.0<0;1,0>:d    r2.4<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r42.0<0;1,0>:d    r2.2<0;1,0>:d    {Compacted}
(W)     mov (8|M0)               r43.0<1>:w    0x76543210:v
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r42.1<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     5:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.2<1>:ud    r2.5<0;1,0>:d                    {A@1}
        or (8|M0)                acc0.0<1>:d   r4.0<0;1,0>:d     r43.0<1;1,0>:uw  {Compacted,I@2}
(W)     mov (1|M0)               r3.0<1>:ud    8:w
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   4:w
        add (8|M0)               acc2.0<1>:d   acc0.0<1;1,0>:d   8:w
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22403500           {ExBSO,A@2,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shl (8|M0)               r11.0<1>:d    acc2.0<1;1,0>:d   4:w
        add (8|M0)               acc2.0<1>:d   acc0.0<1;1,0>:d   16:w
        send.ugm (8|M0)          r44      r11     null:0  a0.0        0x22403500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shl (8|M0)               r12.0<1>:d    acc2.0<1;1,0>:d   4:w
        add (8|M0)               acc0.0<1>:d   acc0.0<1;1,0>:d   24:w
        send.ugm (8|M0)          r56      r12     null:0  a0.0        0x22403500           {ExBSO,A@2,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shl (8|M0)               r13.0<1>:d    acc0.0<1;1,0>:d   4:w
        send.ugm (8|M0)          r14      r6      null:0  a0.2        0x22403500           {ExBSO,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        send.ugm (8|M0)          r68      r13     null:0  a0.0        0x22403500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        shl (8|M0)               r18.0<1>:d    r43.0<1;1,0>:uw   4:w
        send.ugm (8|M0)          r29      r11     null:0  a0.2        0x22403500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        send.ugm (8|M0)          r33      r12     null:0  a0.2        0x22403500           {ExBSO,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x22108500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r37      r13     null:0  a0.2        0x22403500           {ExBSO,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
(W)     shl (1|M0)               r42.4<1>:d    r42.1<0;1,0>:d    2:w
        send.ugm (8|M0)          r19      r18     null:0  a0.0        0x22403500           {ExBSO,A@3,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,$2.dst}
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r10.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        add (8|M0)               r23.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        add (8|M0)               r24.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r44.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               acc3.0<1>:f   r45.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r46.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r47.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        add (8|M0)               r26.0<1>:f    r23.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   acc3.0<1;1,0>:f  {$5.src}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(W)     add (1|M0)               r2.0<1>:f     r26.0<0;1,0>:f    r26.1<0;1,0>:f   {Compacted,F@3}
(W)     add (1|M0)               r2.1<1>:f     r26.2<0;1,0>:f    r26.3<0;1,0>:f
        mul (8|M0)               r25.0<1>:f    r58.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc3.0<1>:f   r56.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r57.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r4.2<1>:f     r26.4<0;1,0>:f    r26.5<0;1,0>:f   {$9.dst}
(W)     add (1|M0)               r4.3<1>:f     r26.6<0;1,0>:f    r26.7<0;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r59.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted}
        add (8|M0)               r5.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@7}
(W)     add (1|M0)               r4.1<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {F@7}
        add (8|M0)               r23.0<1>:f    acc3.0<1;1,0>:f   acc2.0<1;1,0>:f
(W)     add (1|M0)               r28.1<1>:f    r4.2<0;1,0>:f     r4.3<0;1,0>:f    {F@5}
        add (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    acc1.0<1;1,0>:f
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r11.0<1>:f    r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@5}
(W)     add (1|M0)               r11.1<1>:f    r5.2<0;1,0>:f     r5.3<0;1,0>:f
(W)     add (1|M0)               r28.0<1>:f    r4.1<0;1,0>:f     0.0:f               {Compacted,F@6}
        mul (8|M0)               acc2.0<1>:f   r69.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               acc3.0<1>:f   r70.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r71.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r68.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r2.3<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f
(W)     add (1|M0)               r2.4<1>:f     r5.6<0;1,0>:f     r5.7<0;1,0>:f    {I@2}
        add (8|M0)               r3.0<1>:f     r23.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r2.1<1>:f     r11.0<0;1,0>:f    r11.1<0;1,0>:f   {F@7}
(W)     add (1|M0)               r2.0<1>:f     r28.0<0;1,0>:f    r28.1<0;1,0>:f   {Compacted,F@7}
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   acc0.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f
(W)     add (1|M0)               r4.2<1>:f     r2.3<0;1,0>:f     r2.4<0;1,0>:f    {F@6}
(W)     add (1|M0)               r4.3<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {F@6}
(W)     add (1|M0)               r4.4<1>:f     r3.2<0;1,0>:f     r3.3<0;1,0>:f
(W)     add (1|M0)               r4.1<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {F@6}
(W)     add (1|M0)               r5.2<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f
(W)     add (1|M0)               r5.3<1>:f     r3.6<0;1,0>:f     r3.7<0;1,0>:f
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f
(W)     add (1|M0)               r5.1<1>:f     r4.3<0;1,0>:f     r4.4<0;1,0>:f    {F@5}
(W)     add (1|M0)               r5.0<1>:f     r4.1<0;1,0>:f     r4.2<0;1,0>:f    {F@5}
(W)     add (1|M0)               r23.1<1>:f    r5.2<0;1,0>:f     r5.3<0;1,0>:f    {F@4}
(W)     add (1|M0)               r2.0<1>:f     r11.0<0;1,0>:f    r11.1<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r2.1<1>:f     r11.2<0;1,0>:f    r11.3<0;1,0>:f
(W)     add (1|M0)               r23.0<1>:f    r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@4}
(W)     add (1|M0)               r12.1<1>:f    r11.4<0;1,0>:f    r11.5<0;1,0>:f   {$8.src}
(W)     add (1|M0)               r12.2<1>:f    r11.6<0;1,0>:f    r11.7<0;1,0>:f
(W)     add (1|M0)               r12.0<1>:f    r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@4}
(W)     add (1|M0)               r2.3<1>:f     r23.0<0;1,0>:f    r23.1<0;1,0>:f   {F@4}
(W)     add (1|M0)               r4.2<1>:f     r12.1<0;1,0>:f    r12.2<0;1,0>:f   {F@3}
(W)     add (1|M0)               r4.1<1>:f     r2.3<0;1,0>:f     r12.0<0;1,0>:f   {F@2}
        mul (8|M0)               r24.0<1>:f    r17.0<1;1,0>:f    -1.442695e+00:f               {$5.dst}
(W)     mov (1|M0)               r3.1<1>:f     0.0078125:f                               {Compacted}
        mul (8|M0)               r6.0<1>:f     r14.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r13.0<1>:f    r16.0<1;1,0>:f    -1.442695e+00:f               {$10.src}
        mul (8|M0)               r5.0<1>:f     r15.0<1;1,0>:f    -1.442695e+00:f
(W)     add (1|M0)               r3.0<1>:f     r4.1<0;1,0>:f     r4.2<0;1,0>:f    {F@6}
        math.exp (8|M0)          r27.0<1>:f    r24.0<1;1,0>:f                   {@6,$12}
        math.exp (8|M0)          r25.0<1>:f    r6.0<1;1,0>:f                    {@4,$13}
(W)     mad (1|M0)               r23.0<1>:f    r4.0<0;0>:f       r3.1<0;0>:f       r3.0<0>:f        {Compacted,F@1}
        math.exp (8|M0)          r11.0<1>:f    r13.0<1;1,0>:f                   {$14}
        add (8|M0)               r27.0<1>:f    r27.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        math.exp (8|M0)          r26.0<1>:f    r5.0<1;1,0>:f                    {$15}
        add (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
// r97, not r42.3: r42 shares its bank with r10, which the fourth product below reads.
(W)     math.rsqt (1|M0)         r97.0<1>:f   r23.0<0;1,0>:f                   {@3,$0}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$14.dst}
        add (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        math.inv (8|M0)          r15.0<1>:f    r27.0<1;1,0>:f                   {@4,$1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     r97.0<0;1,0>:f   {Compacted,$0.dst}
        math.inv (8|M0)          r5.0<1>:f     r25.0<1;1,0>:f                   {@4,$2}
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     r97.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     r97.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r10.0<1;1,0>:f    r97.0<0;1,0>:f   {Compacted}
        math.inv (8|M0)          r13.0<1>:f    r11.0<1;1,0>:f                   {@6,$3}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted,$11.dst}
        math.inv (8|M0)          r6.0<1>:f     r26.0<1;1,0>:f                   {@6,$4}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r81.0<1>:f    acc0.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$2.dst}
        mul (8|M0)               r82.0<1>:f    acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               r83.0<1>:f    acc2.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r84.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,$1.dst}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r81.0<1;1,0>:f  (abs)r82.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r83.0<1;1,0>:f  (abs)r84.0<1;1,0>:f {Compacted,F@2}
(W)     mov (8|M0)               r9.0<1>:f     -inf:f                               {Compacted}
        mul (8|M0)               r6.0<1>:f     r31.0<1;1,0>:f    -1.442695e+00:f               {$7.dst}
        mul (8|M0)               r4.0<1>:f     r33.0<1;1,0>:f    -1.442695e+00:f               {$8.dst}
        sel (8|M0)    (ge)f0.0   r9.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mul (8|M0)               r7.0<1>:f     r37.0<1;1,0>:f    -1.442695e+00:f               {$10.dst}
        math.exp (8|M0)          r20.0<1>:f    r6.0<1;1,0>:f                    {@4,$5}
        math.exp (8|M0)          r22.0<1>:f    r4.0<1;1,0>:f                    {@3,$6}
        add (8|M0)               r6.0<1>:d     r18.0<1;1,0>:d    256:w               {Compacted,$5.src}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r26.0<1>:f    r7.0<1;1,0>:f                    {$7}
        add (8|M0)               r4.0<1>:d     r18.0<1;1,0>:d    128:w               {Compacted,$6.src}
        add (8|M0)               r7.0<1>:d     r18.0<1;1,0>:d    384:w               {Compacted,$7.src}
        send.ugm (8|M0)          r60      r6      null:0  a0.0        0x22403500           {ExBSO,A@3,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r48      r4      null:0  a0.0        0x22403500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r72      r7      null:0  a0.0        0x22403500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (4|M0)               r10.0<1>:ud   r9.4<1;1,0>:ud
        mul (8|M0)               r16.0<1>:f    r29.0<1;1,0>:f    -1.442695e+00:f
(W)     sel (4|M0)    (ge)f0.0   r11.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {I@1}
        mul (8|M0)               r5.0<1>:f     r30.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r12.0<1>:f    r34.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r14.0<1>:f    r36.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r3.0<1>:f     r32.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r13.0<1>:f    r35.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r8.0<1>:f     r38.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r9.0<1>:f     r39.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r10.0<1>:f    r40.0<1;1,0>:f    -1.442695e+00:f
(W)     mov (2|M0)               r2.0<1>:ud    r11.2<1;1,0>:ud                  {F@7}
        math.exp (8|M0)          r17.0<1>:f    r16.0<1;1,0>:f                   {$11}
        math.exp (8|M0)          r19.0<1>:f    r5.0<1;1,0>:f                    {@7,$12}
        math.exp (8|M0)          r23.0<1>:f    r12.0<1;1,0>:f                   {@7,$13}
        math.exp (8|M0)          r25.0<1>:f    r14.0<1;1,0>:f                   {@6,$14}
        math.exp (8|M0)          r21.0<1>:f    r3.0<1;1,0>:f                    {@5,$15}
        math.exp (8|M0)          r24.0<1>:f    r13.0<1;1,0>:f                   {@4,$0}
(W)     sel (2|M0)    (ge)f0.0   r15.0<1>:f    r11.0<1;1,0>:f    r2.0<1;1,0>:f    {I@1}
        math.exp (8|M0)          r27.0<1>:f    r8.0<1;1,0>:f                    {@4,$1}
(W)     sel (1|M0)    (ge)f0.0   r42.6<1>:f    r15.0<0;1,0>:f    r15.1<0;1,0>:f   {F@1}
        math.exp (8|M0)          r28.0<1>:f    r9.0<1;1,0>:f                    {$2}
(W)     shl (1|M0)               r15.2<1>:d    r2.2<0;1,0>:d     2:w
        math.exp (8|M0)          r11.0<1>:f    r10.0<1;1,0>:f                   {$3}
        add (8|M0)               r20.0<1>:f    r20.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        add (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        add (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        add (8|M0)               r17.0<1>:f    r17.0<1;1,0>:f    1.0:f               {Compacted,$11.dst}
        add (8|M0)               r19.0<1>:f    r19.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        add (8|M0)               r23.0<1>:f    r23.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        add (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    1.0:f               {Compacted,$14.dst}
        add (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        add (8|M0)               r24.0<1>:f    r24.0<1;1,0>:f    1.0:f               {Compacted,$0.dst}
        add (8|M0)               r27.0<1>:f    r27.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        add (8|M0)               r28.0<1>:f    r28.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
(W)     shl (1|M0)               r5.0<1>:d     r42.0<0;1,0>:d    3:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r42.6<0;1,0>:f    0.0:f
(W)     shr (1|M0)               r3.0<1>:ud    r42.0<0;1,0>:ud   3:w
(W)     mul (1|M0)               acc0.0<1>:d   r42.2<0;1,0>:d    r15.4<0;1,0>:uw  {I@3}
        math.inv (8|M0)          r54.0<1>:f    r20.0<1;1,0>:f                   {$4}
        math.inv (8|M0)          r64.0<1>:f    r22.0<1;1,0>:f                   {$5}
        math.inv (8|M0)          r76.0<1>:f    r26.0<1;1,0>:f                   {@7,$6}
        math.inv (8|M0)          r52.0<1>:f    r17.0<1;1,0>:f                   {@7,$7}
        math.inv (8|M0)          r53.0<1>:f    r19.0<1;1,0>:f                   {@7,$11}
        math.inv (8|M0)          r65.0<1>:f    r23.0<1;1,0>:f                   {@7,$12}
        math.inv (8|M0)          r67.0<1>:f    r25.0<1;1,0>:f                   {@7,$13}
        math.inv (8|M0)          r55.0<1>:f    r21.0<1;1,0>:f                   {@6,$14}
        math.inv (8|M0)          r66.0<1>:f    r24.0<1;1,0>:f                   {@5,$15}
        math.inv (8|M0)          r77.0<1>:f    r27.0<1;1,0>:f                   {@4,$0}
(W)     and (1|M0)               r2.1<1>:d     r5.0<0;1,0>:d     56:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,F@3}
        math.inv (8|M0)          r78.0<1>:f    r28.0<1;1,0>:f                   {$1}
(W)     mach (1|M0)              r2.0<1>:d     r42.2<0;1,0>:d    r15.2<0;1,0>:d
        sync.nop                             null                             {Compacted,F@2}
        math.inv (8|M0)          r79.0<1>:f    r11.0<1;1,0>:f                   {$2}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r15.4<0;1,0>:uw  {Compacted,I@4}
(W)     add (1|M0)               r42.5<1>:d    r2.0<0;1,0>:d     r2.1<0;1,0>:d    {I@2}
(W)     mach (1|M0)              r80.0<1>:d    r3.0<0;1,0>:d     r15.2<0;1,0>:d   {Compacted}
(~f0.0) goto (8|M0)                          L2912                  L2912
L2856:
        sync.nop                             null                             {Compacted,I@3}
(W)     math.inv (1|M0)          r2.0<1>:f     r42.6<0;1,0>:f                   {$3}
(W)     mul (1|M0)               r42.7<1>:f    r2.0<0;1,0>:f     32767.0:f               {$3.dst}
        goto (8|M0)                          L2912                  L2936
L2912:
        join (8|M0)                          L2936
L2928:
(W)     mov (1|M0)               r42.7<1>:f    0.0:f                               {Compacted}
L2936:
        join (8|M0)                          L6440
L2952:
        cmp (8|M0)    (eq)f1.1   null<1>:w     r43.0<1;1,0>:w    0:w
(~f1.1) goto (8|M0)                          L3096                  L3096
L2984:
(W)     mul (1|M0)               acc0.0<1>:d   r42.4<0;1,0>:d    r42.4<0;1,0>:uw
(W)     mach (1|M0)              r3.0<1>:d     r42.4<0;1,0>:d    r42.2<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.1<1>:d     r3.0<0;1,0>:d     r42.0<0;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               r2.0<1>:f     r42.6<0;1,0>:f    3.051851e-05:f
        sync.nop                             null                             {Compacted,$9.src}
(W)     shl (1|M0)               r4.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@1}
(W)     send.ugm (1|M0)          null     r4      r2:1    a0.0        0x22008504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L3096:
        join (8|M0)                          L6440
L3112:
        mul (8|M0)               acc0.0<1>:f   r83.0<1;1,0>:f    r42.7<0;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r84.0<1;1,0>:f    r42.7<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r81.0<1;1,0>:f    r42.7<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r82.0<1;1,0>:f    r42.7<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r80.0<0;1,0>:d    r42.4<0;1,0>:d   {Compacted,$3.src}
        rnde (8|M0)              r11.0<1>:f    acc0.0<1;1,0>:f                  {Compacted,$2.src}
        rnde (8|M0)              r13.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r7.0<1>:f     acc2.0<1;1,0>:f                  {Compacted,$10.src}
        rnde (8|M0)              r9.0<1>:f     acc3.0<1;1,0>:f                  {Compacted}
(W)     shl (1|M0)               r15.0<1>:d    r2.0<0;1,0>:d     7:w               {Compacted,I@1}
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted,F@2}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted,F@1}
(W)     add (1|M0)               r16.0<1>:d    r15.0<0;1,0>:d    r42.5<0;1,0>:d   {Compacted,I@5}
        sync.nop                             null                             {Compacted,$9.src}
        shr (8|M0)               r4.0<1>:ud    r12.0<1;1,0>:ud   8:w               {I@5}
        shr (8|M0)               r9.0<1>:ud    r14.0<1;1,0>:ud   8:w               {I@5}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        shr (8|M0)               r3.0<1>:ud    r8.0<1;1,0>:ud    8:w               {I@6}
        shr (8|M0)               r7.0<1>:ud    r10.0<1;1,0>:ud   8:w               {I@6}
        sync.nop                             null                             {Compacted,$7.src}
(W)     shl (1|M0)               r17.0<1>:d    r16.0<0;1,0>:d    2:w               {Compacted,I@6}
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r6.0<4>:b     r4.0<1;1,0>:d                    {I@6}
        mov (8|M0)               r11.0<4>:b    r9.0<1;1,0>:d                    {I@6}
        mov (8|M0)               r5.0<4>:b     r3.0<1;1,0>:d                    {I@5}
(W)     mov (1|M0)               r2.0<1>:f     r17.0<0;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r5.1<4>:b     r7.0<1;1,0>:d
        mov (8|M0)               r5.2<4>:b     r6.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r5.3<4>:b     r11.0<4;1,0>:b                   {I@4}
        mul (8|M0)               acc0.0<1>:f   r46.0<1;1,0>:f    r97.0<0;1,0>:f   {Compacted}
(W)     send.ugm (1|M0)          null     r2      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
        mul (8|M0)               acc1.0<1>:f   r45.0<1;1,0>:f    r97.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r44.0<1;1,0>:f    r97.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r47.0<1;1,0>:f    r97.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r50.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r51.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r4.0<4>:b     r14.0<1;1,0>:d
        mov (8|M0)               r3.0<4>:b     r12.0<1;1,0>:d
        mul (8|M0)               r87.0<1>:f    acc0.0<1;1,0>:f   r54.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r86.0<1>:f    acc1.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r85.0<1>:f    acc2.0<1;1,0>:f   r52.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r88.0<1>:f    acc3.0<1;1,0>:f   r55.0<1;1,0>:f   {Compacted,$14.dst}
        mov (8|M0)               r15.0<4>:b    r8.0<1;1,0>:d
        mov (8|M0)               r15.1<4>:b    r10.0<1;1,0>:d
        mov (8|M0)               r15.2<4>:b    r3.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r15.3<4>:b    r4.0<4;1,0>:b
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r85.0<1;1,0>:f  (abs)r86.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r87.0<1;1,0>:f  (abs)r88.0<1;1,0>:f {Compacted,F@2}
(W)     mov (8|M0)               r8.0<1>:f     -inf:f                               {Compacted,I@4}
        sel (8|M0)    (ge)f0.0   r8.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(W)     add (1|M0)               r13.0<1>:d    r17.0<0;1,0>:d    256:w               {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (4|M0)               r2.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     send.ugm (1|M0)          null     r13     r15:1   a0.0        0x2200B704           {ExBSO,A@2,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     sel (4|M0)    (ge)f0.0   r10.0<1>:f    r8.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r43.4<1>:d    r42.4<0;1,0>:d    1:w
(W)     mov (2|M0)               r99.0<1>:ud   r10.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r12.0<1>:f    r10.0<1;1,0>:f    r99.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r43.5<1>:f    r12.0<0;1,0>:f    r12.1<0;1,0>:f   {F@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r43.5<0;1,0>:f    0.0:f               {F@1}
(~f1.0) goto (8|M0)                          L3904                  L3904
L3856:
(W)     math.inv (1|M0)          r2.0<1>:f     r43.5<0;1,0>:f                   {$4}
(W)     mul (1|M0)               r43.6<1>:f    r2.0<0;1,0>:f     32767.0:f               {$4.dst}
        goto (8|M0)                          L3904                  L3928
L3904:
        join (8|M0)                          L3928
L3920:
(W)     mov (1|M0)               r43.6<1>:f    0.0:f                               {Compacted}
L3928:
        join (8|M0)                          L6440
L3944:
(~f1.1) goto (8|M0)                          L4064                  L4064
L3960:
(W)     mul (1|M0)               acc0.0<1>:d   r43.4<0;1,0>:d    r42.4<0;1,0>:uw
(W)     mach (1|M0)              r3.0<1>:d     r43.4<0;1,0>:d    r42.2<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.1<1>:d     r3.0<0;1,0>:d     r42.0<0;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               r2.0<1>:f     r43.5<0;1,0>:f    3.051851e-05:f
(W)     shl (1|M0)               r4.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@1}
(W)     send.ugm (1|M0)          null     r4      r2:1    a0.0        0x22008504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L4064:
        join (8|M0)                          L6440
L4080:
        mul (8|M0)               acc0.0<1>:f   r87.0<1;1,0>:f    r43.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r88.0<1;1,0>:f    r43.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r85.0<1;1,0>:f    r43.6<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r86.0<1;1,0>:f    r43.6<0;1,0>:f   {Compacted}
(W)     add3 (1|M0)              r2.0<1>:d     r80.0<0;0>:d      r42.4<0;0>:d      1:w               {$7.src}
        rnde (8|M0)              r11.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc1.0<1;1,0>:f                  {Compacted,$3.src}
        rnde (8|M0)              r7.0<1>:f     acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r9.0<1>:f     acc3.0<1;1,0>:f                  {Compacted}
(W)     shl (1|M0)               r15.0<1>:d    r2.0<0;1,0>:d     7:w               {Compacted,I@1}
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted,F@2}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted,F@1}
(W)     add (1|M0)               r16.0<1>:d    r15.0<0;1,0>:d    r42.5<0;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r4.0<1>:ud    r12.0<1;1,0>:ud   8:w               {I@5}
        shr (8|M0)               r9.0<1>:ud    r14.0<1;1,0>:ud   8:w               {I@5}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        shr (8|M0)               r3.0<1>:ud    r8.0<1;1,0>:ud    8:w               {I@6}
        shr (8|M0)               r7.0<1>:ud    r10.0<1;1,0>:ud   8:w               {I@6}
(W)     shl (1|M0)               r17.0<1>:d    r16.0<0;1,0>:d    2:w               {Compacted,I@6}
        mov (8|M0)               r6.0<4>:b     r4.0<1;1,0>:d                    {I@6}
        mov (8|M0)               r11.0<4>:b    r9.0<1;1,0>:d                    {I@6}
        mov (8|M0)               r5.0<4>:b     r3.0<1;1,0>:d                    {I@5}
(W)     mov (1|M0)               r2.0<1>:f     r17.0<0;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r5.1<4>:b     r7.0<1;1,0>:d
        mov (8|M0)               r5.2<4>:b     r6.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r5.3<4>:b     r11.0<4;1,0>:b                   {I@4}
        mul (8|M0)               acc0.0<1>:f   r58.0<1;1,0>:f    r97.0<0;1,0>:f   {Compacted}
(W)     send.ugm (1|M0)          null     r2      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
        mul (8|M0)               acc1.0<1>:f   r57.0<1;1,0>:f    r97.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r56.0<1;1,0>:f    r97.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r59.0<1;1,0>:f    r97.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r62.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r60.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r63.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r4.0<4>:b     r14.0<1;1,0>:d
        mov (8|M0)               r3.0<4>:b     r12.0<1;1,0>:d
        mul (8|M0)               r91.0<1>:f    acc0.0<1;1,0>:f   r66.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r90.0<1>:f    acc1.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r89.0<1>:f    acc2.0<1;1,0>:f   r64.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r92.0<1>:f    acc3.0<1;1,0>:f   r67.0<1;1,0>:f   {Compacted,$13.dst}
        mov (8|M0)               r15.0<4>:b    r8.0<1;1,0>:d
        mov (8|M0)               r15.1<4>:b    r10.0<1;1,0>:d
        mov (8|M0)               r15.2<4>:b    r3.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r15.3<4>:b    r4.0<4;1,0>:b
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r89.0<1;1,0>:f  (abs)r90.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r91.0<1;1,0>:f  (abs)r92.0<1;1,0>:f {Compacted,F@2}
(W)     mov (8|M0)               r8.0<1>:f     -inf:f                               {Compacted,I@4}
        sel (8|M0)    (ge)f0.0   r8.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(W)     add (1|M0)               r13.0<1>:d    r17.0<0;1,0>:d    256:w               {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (4|M0)               r2.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     send.ugm (1|M0)          null     r13     r15:1   a0.0        0x2200B704           {ExBSO,A@2,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     sel (4|M0)    (ge)f0.0   r10.0<1>:f    r8.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r43.7<1>:d    r42.4<0;1,0>:d    2:w
(W)     mov (2|M0)               r99.0<1>:ud   r10.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r12.0<1>:f    r10.0<1;1,0>:f    r99.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r80.1<1>:f    r12.0<0;1,0>:f    r12.1<0;1,0>:f   {F@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r80.1<0;1,0>:f    0.0:f               {F@1}
(~f0.1) goto (8|M0)                          L4856                  L4856
L4808:
(W)     math.inv (1|M0)          r2.0<1>:f     r80.1<0;1,0>:f                   {$12}
(W)     mul (1|M0)               r80.2<1>:f    r2.0<0;1,0>:f     32767.0:f               {$12.dst}
        goto (8|M0)                          L4856                  L4880
L4856:
        join (8|M0)                          L4880
L4872:
(W)     mov (1|M0)               r80.2<1>:f    0.0:f                               {Compacted}
L4880:
        join (8|M0)                          L6440
L4896:
(~f1.1) goto (8|M0)                          L5016                  L5016
L4912:
(W)     mul (1|M0)               acc0.0<1>:d   r43.7<0;1,0>:d    r42.4<0;1,0>:uw
(W)     mach (1|M0)              r3.0<1>:d     r43.7<0;1,0>:d    r42.2<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.1<1>:d     r3.0<0;1,0>:d     r42.0<0;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               r2.0<1>:f     r80.1<0;1,0>:f    3.051851e-05:f
(W)     shl (1|M0)               r4.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@1}
(W)     send.ugm (1|M0)          null     r4      r2:1    a0.0        0x22008504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L5016:
        join (8|M0)                          L6440
L5032:
        mul (8|M0)               acc0.0<1>:f   r91.0<1;1,0>:f    r80.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r92.0<1;1,0>:f    r80.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r89.0<1;1,0>:f    r80.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r90.0<1;1,0>:f    r80.2<0;1,0>:f   {Compacted}
(W)     add3 (1|M0)              r2.0<1>:d     r80.0<0;0>:d      r42.4<0;0>:d      2:w               {$13.src}
        rnde (8|M0)              r11.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc1.0<1;1,0>:f                  {Compacted,$11.src}
        rnde (8|M0)              r7.0<1>:f     acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r9.0<1>:f     acc3.0<1;1,0>:f                  {Compacted}
(W)     shl (1|M0)               r15.0<1>:d    r2.0<0;1,0>:d     7:w               {Compacted,I@1}
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted,F@2}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted,F@1}
(W)     add (1|M0)               r16.0<1>:d    r15.0<0;1,0>:d    r42.5<0;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r4.0<1>:ud    r12.0<1;1,0>:ud   8:w               {I@5}
        shr (8|M0)               r9.0<1>:ud    r14.0<1;1,0>:ud   8:w               {I@5}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        shr (8|M0)               r3.0<1>:ud    r8.0<1;1,0>:ud    8:w               {I@6}
        shr (8|M0)               r7.0<1>:ud    r10.0<1;1,0>:ud   8:w               {I@6}
(W)     shl (1|M0)               r17.0<1>:d    r16.0<0;1,0>:d    2:w               {Compacted,I@6}
        mov (8|M0)               r6.0<4>:b     r4.0<1;1,0>:d                    {I@6}
        mov (8|M0)               r11.0<4>:b    r9.0<1;1,0>:d                    {I@6}
        mov (8|M0)               r5.0<4>:b     r3.0<1;1,0>:d                    {I@5}
(W)     mov (1|M0)               r2.0<1>:f     r17.0<0;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r5.1<4>:b     r7.0<1;1,0>:d
        mov (8|M0)               r5.2<4>:b     r6.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r5.3<4>:b     r11.0<4;1,0>:b                   {I@4}
        mul (8|M0)               acc0.0<1>:f   r70.0<1;1,0>:f    r97.0<0;1,0>:f   {Compacted}
(W)     send.ugm (1|M0)          null     r2      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
        mul (8|M0)               acc1.0<1>:f   r69.0<1;1,0>:f    r97.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r68.0<1;1,0>:f    r97.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r71.0<1;1,0>:f    r97.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r74.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r73.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r72.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r75.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r4.0<4>:b     r14.0<1;1,0>:d
        mov (8|M0)               r3.0<4>:b     r12.0<1;1,0>:d
        mul (8|M0)               r95.0<1>:f    acc0.0<1;1,0>:f   r78.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r94.0<1>:f    acc1.0<1;1,0>:f   r77.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r93.0<1>:f    acc2.0<1;1,0>:f   r76.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r96.0<1>:f    acc3.0<1;1,0>:f   r79.0<1;1,0>:f   {Compacted,$2.dst}
        mov (8|M0)               r15.0<4>:b    r8.0<1;1,0>:d
        mov (8|M0)               r15.1<4>:b    r10.0<1;1,0>:d
        mov (8|M0)               r15.2<4>:b    r3.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r15.3<4>:b    r4.0<4;1,0>:b
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r93.0<1;1,0>:f  (abs)r94.0<1;1,0>:f {Compacted,F@2}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r95.0<1;1,0>:f  (abs)r96.0<1;1,0>:f {Compacted,F@2}
(W)     mov (8|M0)               r8.0<1>:f     -inf:f                               {Compacted,I@4}
        sel (8|M0)    (ge)f0.0   r8.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(W)     add (1|M0)               r13.0<1>:d    r17.0<0;1,0>:d    256:w               {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (4|M0)               r2.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     send.ugm (1|M0)          null     r13     r15:1   a0.0        0x2200B704           {ExBSO,A@2,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     sel (4|M0)    (ge)f0.0   r10.0<1>:f    r8.0<1;1,0>:f     r2.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r80.3<1>:d    r42.4<0;1,0>:d    3:w
(W)     mov (2|M0)               r99.0<1>:ud   r10.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r12.0<1>:f    r10.0<1;1,0>:f    r99.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r80.4<1>:f    r12.0<0;1,0>:f    r12.1<0;1,0>:f   {F@1}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r80.4<0;1,0>:f    0.0:f               {F@1}
(~f0.0) goto (8|M0)                          L5808                  L5808
L5760:
(W)     math.inv (1|M0)          r2.0<1>:f     r80.4<0;1,0>:f                   {$0}
(W)     mul (1|M0)               r80.5<1>:f    r2.0<0;1,0>:f     32767.0:f               {$0.dst}
        goto (8|M0)                          L5808                  L5832
L5808:
        join (8|M0)                          L5832
L5824:
(W)     mov (1|M0)               r80.5<1>:f    0.0:f                               {Compacted}
L5832:
        join (8|M0)                          L6440
L5848:
(~f1.1) goto (8|M0)                          L5968                  L5968
L5864:
(W)     mul (1|M0)               acc0.0<1>:d   r80.3<0;1,0>:d    r42.4<0;1,0>:uw
(W)     mach (1|M0)              r3.0<1>:d     r80.3<0;1,0>:d    r42.2<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.1<1>:d     r3.0<0;1,0>:d     r42.0<0;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               r2.0<1>:f     r80.4<0;1,0>:f    3.051851e-05:f
(W)     shl (1|M0)               r4.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@1}
(W)     send.ugm (1|M0)          null     r4      r2:1    a0.0        0x22008504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L5968:
        join (8|M0)                          L6440
L5984:
        mul (8|M0)               acc0.0<1>:f   r93.0<1;1,0>:f    r80.5<0;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r95.0<1;1,0>:f    r80.5<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r96.0<1;1,0>:f    r80.5<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r94.0<1;1,0>:f    r80.5<0;1,0>:f   {Compacted}
(W)     add3 (1|M0)              r2.0<1>:d     r80.0<0;0>:d      r42.4<0;0>:d      3:w               {$1.src}
        rnde (8|M0)              r7.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r11.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r13.0<1>:f    acc2.0<1;1,0>:f                  {Compacted,$15.src}
        rnde (8|M0)              r9.0<1>:f     acc3.0<1;1,0>:f                  {Compacted}
(W)     shl (1|M0)               r15.0<1>:d    r2.0<0;1,0>:d     7:w               {Compacted,I@1}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted,F@4}
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted,F@1}
(W)     add (1|M0)               r16.0<1>:d    r15.0<0;1,0>:d    r42.5<0;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r3.0<1>:ud    r8.0<1;1,0>:ud    8:w               {I@5}
        shr (8|M0)               r4.0<1>:ud    r12.0<1;1,0>:ud   8:w               {I@5}
        shr (8|M0)               r9.0<1>:ud    r14.0<1;1,0>:ud   8:w               {I@5}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        shr (8|M0)               r7.0<1>:ud    r10.0<1;1,0>:ud   8:w               {I@6}
(W)     shl (1|M0)               r17.0<1>:d    r16.0<0;1,0>:d    2:w               {Compacted,I@6}
        mov (8|M0)               r5.0<4>:b     r3.0<1;1,0>:d                    {I@6}
        mov (8|M0)               r6.0<4>:b     r4.0<1;1,0>:d                    {I@6}
        mov (8|M0)               r11.0<4>:b    r9.0<1;1,0>:d                    {I@6}
        mov (8|M0)               r3.0<4>:b     r12.0<1;1,0>:d
        mov (8|M0)               r4.0<4>:b     r14.0<1;1,0>:d
        mov (8|M0)               r15.0<4>:b    r8.0<1;1,0>:d
        mov (8|M0)               r5.1<4>:b     r7.0<1;1,0>:d                    {I@7}
(W)     mov (1|M0)               r2.0<1>:f     r17.0<0;1,0>:f                   {Compacted,I@7}
(W)     add (1|M0)               r13.0<1>:d    r17.0<0;1,0>:d    256:w               {Compacted}
        mov (8|M0)               r15.1<4>:b    r10.0<1;1,0>:d
        mov (8|M0)               r5.2<4>:b     r6.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r15.2<4>:b    r3.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r5.3<4>:b     r11.0<4;1,0>:b
        mov (8|M0)               r15.3<4>:b    r4.0<4;1,0>:b                    {I@7}
(W)     send.ugm (1|M0)          null     r2      r5:1    a0.0        0x2200B704           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r13     r15:1   a0.0        0x2200B704           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L6440:
        join (8|M0)                          L6456
L6456:
(W)     mov (8|M0)               r127.0<1>:f   r41.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6480:
(W)     mov (16|M0)              null<1>:ud    0xE09EC0:ud
(W)     mov (16|M0)              null<1>:ud    0x17549230:ud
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
