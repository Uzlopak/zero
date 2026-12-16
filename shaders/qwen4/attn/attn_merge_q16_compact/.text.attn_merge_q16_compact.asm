L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r40.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    8:w
(W)     mov (1|M0)               r27.1<1>:d    r40.6<0;1,0>:d                   {I@4}
(W)     mov (1|M0)               r27.2<1>:d    r40.1<0;1,0>:d
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x22108500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mul (1|M0)               acc0.0<1>:d   r27.1<0;1,0>:d    r2.2<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r5.0<1>:d     r27.1<0;1,0>:d    r2.1<0;1,0>:d
(W)     mov (8|M0)               r41.0<1>:w    0x76543210:v
(W)     add (1|M0)               r6.0<1>:d     r5.0<0;1,0>:d     r27.2<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r2.6<1>:d     1024:w
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.src}
        add (8|M0)               r3.0<1>:d     r41.0<1;1,0>:uw   8:w               {I@4}
        add (8|M0)               r9.0<1>:d     r41.0<1;1,0>:uw   16:w
        add (8|M0)               r10.0<1>:d    r41.0<1;1,0>:uw   24:w
(W)     mov (1|M0)               r27.0<1>:d    r40.8<0;1,0>:ub
(W)     cmp (1|M0)    (eq)f0.1   null<1>:d     r4.0<0;1,0>:d     0:w               {$1.dst}
(W&~f0.1) sel (1|M0)             r5.1<1>:d     r4.0<0;1,0>:d     32:w
(W)     add (1|M0)               r6.1<1>:d     r5.1<0;1,0>:d     -1:w               {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.2<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r7.0<1>:d     r6.0<0;1,0>:d     r5.1<0;1,0>:d    {Compacted}
        sel (8|M0)    (lt)f0.0   r8.0<1>:ud    r41.0<1;1,0>:uw   r6.1<0;1,0>:ud   {I@3}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.1<0;1,0>:ud    r41.0<1;1,0>:uw
        add (8|M0)               r8.0<1>:d     r7.0<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@2}
        sel (8|M0)    (lt)f0.0   r4.0<1>:ud    r3.0<1;1,0>:ud    r6.1<0;1,0>:ud   {Compacted}
        mad (8|M0)               r11.0<1>:d    r2.12<0;0>:w      r8.0<1;0>:d       1032:w               {I@2}
        sel (8|M0)    (lt)f0.0   r12.0<1>:ud   r9.0<1;1,0>:ud    r6.1<0;1,0>:ud   {Compacted}
        send.ugm (8|M0)          r83      r11     null:0  a0.0        0x22201500           {ExBSO,A@2,$2} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        sel (8|M0)    (lt)f0.0   r13.0<1>:ud   r10.0<1;1,0>:ud   r6.1<0;1,0>:ud   {Compacted}
(W)     mov (1|M0)               r27.8<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
        add (8|M0)               r4.0<1>:d     r7.0<0;1,0>:d     r4.0<1;1,0>:d    {Compacted}
        add (8|M0)               r12.0<1>:d    r7.0<0;1,0>:d     r12.0<1;1,0>:d   {Compacted,I@4}
        add (8|M0)               r13.0<1>:d    r7.0<0;1,0>:d     r13.0<1;1,0>:d   {Compacted,I@4}
(W)     mov (1|M0)               f1.1<1>:uw    r27.8<0;1,0>:uw                  {I@4}
        mad (8|M0)               r14.0<1>:d    r2.12<0;0>:w      r4.0<1;0>:d       1032:w               {I@4}
        mad (8|M0)               r15.0<1>:d    r2.12<0;0>:w      r12.0<1;0>:d      1032:w               {I@4}
        mad (8|M0)               r16.0<1>:d    r2.12<0;0>:w      r13.0<1;0>:d      1032:w               {I@4}
        send.ugm (8|M0)          r17      r14     null:0  a0.0        0x22201500           {ExBSO,A@3,$3} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r19      r15     null:0  a0.0        0x22201500           {ExBSO,A@2,$4} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r21      r16     null:0  a0.0        0x22201500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.0<1;1,0>:ud   r5.1<0;1,0>:ud
        shl (8|M0)               r10.0<1>:d    r41.0<1;1,0>:uw   2:w
(W)     mov (8|M0)               r8.0<1>:ud    0x0:uw
(W)     shl (1|M0)               r12.5<1>:d    r6.0<0;1,0>:d     11:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    r5.1<0;1,0>:ud
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r9.0<1;1,0>:ud    r5.1<0;1,0>:ud
(W)     mov (8|M0)               r5.0<1>:f     -inf:f                               {Compacted,I@1}
(W)     mul (1|M0)               r27.3<1>:d    r7.0<0;1,0>:d     1032:w               {Compacted}
(f1.1)  sel (8|M0)               r80.0<1>:f    r83.0<1;1,0>:f    -inf:f               {$2.dst}
        cmp (8|M0)    (ne)f1.1   r4.0<1>:f     r80.0<1;1,0>:f    -inf:f               {F@1}
(W)     mov (1|M0)               r2.12<1>:uw   f1.1<0;1,0>:uw
(W)     shl (1|M0)               r2.6<1>:d     r27.0<0;1,0>:d    5:w               {Compacted}
        mov (8|M0)               r8.0<1>:d     -r4.0<1;1,0>:d                   {F@1}
        add (8|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r10.0<1;1,0>:d   {I@2}
(W)     sel (4|M0)    (ge)f0.0   r6.1<1>:ud    r8.0<1;1,0>:ud    r8.4<1;1,0>:ud   {I@2}
        shl (8|M0)               r50.0<1>:d    acc0.0<1;1,0>:d   2:w
(f1.0)  sel (8|M0)               r100.0<1>:f   r17.0<1;1,0>:f    -inf:f               {$3.dst}
        add3 (8|M0)              r8.0<1>:d     r12.5<0;0>:d      r50.0<1;0>:d      1024:w               {I@1}
(f0.1)  sel (8|M0)               r68.0<1>:f    r19.0<1;1,0>:f    -inf:f               {$4.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r23      r8      null:0  a0.0        0x22403500           {ExBSO,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(f0.0)  sel (8|M0)               r42.0<1>:f    r21.0<1;1,0>:f    -inf:f               {$5.dst}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r80.0<1;1,0>:f    r100.0<1;1,0>:f  {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   r68.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,F@2}
(W)     sel (2|M0)    (ge)f0.0   r7.1<1>:ud    r6.1<1;1,0>:ud    r6.3<1;1,0>:ud
        sel (8|M0)    (ge)f0.0   r5.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(W)     sel (1|M0)    (ge)f0.0   r12.4<1>:d    r7.1<0;1,0>:ud    r7.2<0;1,0>:ud   {I@1}
(W)     mov (4|M0)               r11.0<1>:ud   r5.4<1;1,0>:ud                   {F@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r12.4<0;1,0>:d    0:w               {I@2}
(W)     sel (4|M0)    (ge)f0.0   r12.0<1>:f    r5.0<1;1,0>:f     r11.0<1;1,0>:f   {I@2}
(f1.0)  sel (8|M0)               r102.0<1>:f   r18.0<1;1,0>:f    0.0:f
(W)     mov (2|M0)               r4.0<1>:ud    r12.2<1;1,0>:ud                  {F@2}
(f0.1)  sel (8|M0)               r70.0<1>:f    r20.0<1;1,0>:f    0.0:f
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r12.0<1;1,0>:f    r4.0<1;1,0>:f    {I@1}
(f0.0)  sel (8|M0)               r51.0<1>:f    r22.0<1;1,0>:f    0.0:f
(W)     mov (1|M0)               r3.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     sel (1|M0)    (ge)f0.0   r27.5<1>:f    r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@2}
(f1.1)  goto (8|M0)                          L3232                  L3232
L1208:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:f     r80.0<0;1,0>:f    -inf:f
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   r80.0<1;1,0>:f    -r27.5<0;1,0>:f  {Compacted,F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r27.8<0;1,0>:uw
(~f0.0) sel (8|M0)               acc2.0<1>:d   r50.0<1;1,0>:d    0:w
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f               {I@5}
        add (8|M0)               r4.0<1>:d     r27.3<0;1,0>:d    acc2.0<1;1,0>:d
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r36.0<1>:f    r3.0<1;1,0>:f                    {$7}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22403500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               r2.4<1>:ud    0x0:ud
(f1.1)  sel (8|M0)               r82.0<1>:f    r84.0<1;1,0>:f    0.0:f
(W)     mov (1|M0)               r27.4<1>:f    r36.1<0;1,0>:f                   {$7.dst}
(W)     mad (1|M0)               r2.6<1>:f     r2.4<0;0>:f       r36.0<0;0>:f      r82.0<0>:f       {A@1}
(W)     mad (1|M0)               r27.6<1>:f    r2.6<0;0>:f       r27.4<0;0>:f      r82.1<0>:f       {F@1}
(~f0.0) sel (8|M0)               acc0.0<1>:f   r5.0<1;1,0>:f     0.0:f               {$8.dst}
(~f0.0) sel (8|M0)               acc1.0<1>:f   r6.0<1;1,0>:f     0.0:f
(~f0.0) sel (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     0.0:f
(~f0.0) sel (8|M0)               acc3.0<1>:f   r8.0<1;1,0>:f     0.0:f
(W)     cmp (8|M0)    (eq)f0.0   null<1>:f     r80.1<0;1,0>:f    -inf:f
        mad (8|M0)               r83.0<1>:f    r2.4<0;0>:f       acc0.0<1;0>:f     r36.0<0>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r2.4<0;0>:f       acc1.0<1;0>:f     r36.0<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r2.4<0;0>:f       acc2.0<1;0>:f     r36.0<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    r2.4<0;0>:f       acc3.0<1;0>:f     r36.0<0>:f       {Compacted}
(f0.0)  goto (8|M0)                          L1640                  L1640
L1560:
        add (8|M0)               r3.0<1>:d     r50.0<1;1,0>:d    1032:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(f0.0)  mov (8|M0)               r3.0<1>:d     0:w
        add (8|M0)               r3.0<1>:d     r27.3<0;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r64      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L1640                  L1704
L1640:
        join (8|M0)                          L1704
L1656:
        mov (8|M0)               r64.0<1>:ud   0x0:ud                              {$9.dst}
        mov (8|M0)               r65.0<1>:ud   0x0:ud
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
L1704:
        join (8|M0)                          L3232
L1720:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     r80.2<0;1,0>:f    -inf:f
        add (8|M0)               r7.0<1>:d     r50.0<1;1,0>:d    2064:w               {F@7}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.dst}
        mad (8|M0)               r3.0<1>:f     r83.0<1;0>:f      r64.0<1;0>:f      r27.4<0>:f       {Compacted,A@5}
(f1.1)  mov (8|M0)               r7.0<1>:d     0:w
        mad (8|M0)               r4.0<1>:f     r58.0<1;0>:f      r65.0<1;0>:f      r27.4<0>:f       {Compacted,A@5}
        add (8|M0)               r7.0<1>:d     r27.3<0;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               r5.0<1>:f     r56.0<1;0>:f      r66.0<1;0>:f      r27.4<0>:f       {Compacted,F@5}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r8       r7      null:0  a0.0        0x22403500           {ExBSO,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mad (8|M0)               r6.0<1>:f     r55.0<1;0>:f      r67.0<1;0>:f      r27.4<0>:f       {Compacted,F@5}
(W)     mad (1|M0)               r2.4<1>:f     r27.6<0;0>:f      r36.2<0;0>:f      r82.2<0>:f
(W)     mov (1|M0)               r27.4<1>:f    r36.3<0;1,0>:f
(W)     mad (1|M0)               r27.6<1>:f    r2.4<0;0>:f       r27.4<0;0>:f      r82.3<0>:f       {F@1}
(~f1.1) sel (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0.0:f               {$10.dst}
(~f1.1) sel (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     0.0:f
(~f1.1) sel (8|M0)               acc2.0<1>:f   r10.0<1;1,0>:f    0.0:f
(~f1.1) sel (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    0.0:f
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     r80.3<0;1,0>:f    -inf:f
        mad (8|M0)               r114.0<1>:f   r3.0<1;0>:f       acc0.0<1;0>:f     r36.2<0>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r4.0<1;0>:f       acc1.0<1;0>:f     r36.2<0>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r5.0<1;0>:f       acc2.0<1;0>:f     r36.2<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r6.0<1;0>:f       acc3.0<1;0>:f     r36.2<0>:f       {Compacted}
(f1.1)  goto (8|M0)                          L2120                  L2120
L2032:
        add (8|M0)               r3.0<1>:d     r50.0<1;1,0>:d    3096:w               {F@4}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(f1.1)  mov (8|M0)               r3.0<1>:d     0:w
        add (8|M0)               r3.0<1>:d     r27.3<0;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r76      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L2120                  L2184
L2120:
        join (8|M0)                          L2184
L2136:
        mov (8|M0)               r76.0<1>:ud   0x0:ud                              {$11.dst}
        mov (8|M0)               r77.0<1>:ud   0x0:ud
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
L2184:
        join (8|M0)                          L3232
L2200:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r80.4<0;1,0>:f    -inf:f
        add (8|M0)               r7.0<1>:d     r50.0<1;1,0>:d    4128:w
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        mad (8|M0)               r3.0<1>:f     r114.0<1;0>:f     r76.0<1;0>:f      r27.4<0>:f       {Compacted,I@5}
(f1.0)  mov (8|M0)               r7.0<1>:d     0:w
        mad (8|M0)               r4.0<1>:f     r91.0<1;0>:f      r77.0<1;0>:f      r27.4<0>:f       {Compacted,A@5}
        add (8|M0)               r7.0<1>:d     r27.3<0;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               r5.0<1>:f     r81.0<1;0>:f      r78.0<1;0>:f      r27.4<0>:f       {Compacted,F@5}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r8       r7      null:0  a0.0        0x22403500           {ExBSO,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mad (8|M0)               r6.0<1>:f     r54.0<1;0>:f      r79.0<1;0>:f      r27.4<0>:f       {Compacted,F@5}
(W)     mad (1|M0)               r2.4<1>:f     r27.6<0;0>:f      r36.4<0;0>:f      r82.4<0>:f
(W)     mov (1|M0)               r27.4<1>:f    r36.5<0;1,0>:f
(W)     mad (1|M0)               r2.4<1>:f     r2.4<0;0>:f       r27.4<0;0>:f      r82.5<0>:f       {F@1}
(~f1.0) sel (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0.0:f               {$12.dst}
(~f1.0) sel (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     0.0:f
(~f1.0) sel (8|M0)               acc2.0<1>:f   r10.0<1;1,0>:f    0.0:f
(~f1.0) sel (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    0.0:f
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r80.5<0;1,0>:f    -inf:f
        mad (8|M0)               r111.0<1>:f   r3.0<1;0>:f       acc0.0<1;0>:f     r36.4<0>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r4.0<1;0>:f       acc1.0<1;0>:f     r36.4<0>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r5.0<1;0>:f       acc2.0<1;0>:f     r36.4<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r6.0<1;0>:f       acc3.0<1;0>:f     r36.4<0>:f       {Compacted}
(f1.0)  goto (8|M0)                          L2600                  L2600
L2512:
        add (8|M0)               r3.0<1>:d     r50.0<1;1,0>:d    5160:w               {F@4}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(f1.0)  mov (8|M0)               r3.0<1>:d     0:w
        add (8|M0)               r3.0<1>:d     r27.3<0;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r72      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L2600                  L2664
L2600:
        join (8|M0)                          L2664
L2616:
        mov (8|M0)               r72.0<1>:ud   0x0:ud                              {$13.dst}
        mov (8|M0)               r73.0<1>:ud   0x0:ud
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
L2664:
        join (8|M0)                          L3232
L2680:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:f     r80.6<0;1,0>:f    -inf:f
        add (8|M0)               r4.0<1>:d     r50.0<1;1,0>:d    6192:w               {F@6}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        mad (8|M0)               r3.0<1>:f     r111.0<1;0>:f     r72.0<1;0>:f      r27.4<0>:f       {Compacted,I@5}
(f0.1)  mov (8|M0)               r4.0<1>:d     0:w
        mad (8|M0)               r6.0<1>:f     r90.0<1;0>:f      r73.0<1;0>:f      r27.4<0>:f       {Compacted,I@5}
        add (8|M0)               r4.0<1>:d     r27.3<0;1,0>:d    r4.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               r7.0<1>:f     r78.0<1;0>:f      r74.0<1;0>:f      r27.4<0>:f       {Compacted,F@5}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r11      r4      null:0  a0.0        0x22403500           {ExBSO,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mad (8|M0)               r10.0<1>:f    r77.0<1;0>:f      r75.0<1;0>:f      r27.4<0>:f       {Compacted,F@5}
(W)     mad (1|M0)               r5.0<1>:f     r2.4<0;0>:f       r36.6<0;0>:f      r82.6<0>:f
(W)     mov (1|M0)               r2.4<1>:f     r36.7<0;1,0>:f
(W)     mad (1|M0)               r2.6<1>:f     r5.0<0;0>:f       r2.4<0;0>:f       r82.7<0>:f       {F@1}
(~f0.1) sel (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    0.0:f               {$14.dst}
(~f0.1) sel (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0.0:f
(~f0.1) sel (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:f    0.0:f
(~f0.1) sel (8|M0)               acc3.0<1>:f   r14.0<1;1,0>:f    0.0:f
(W)     cmp (8|M0)    (eq)f0.1   null<1>:f     r80.7<0;1,0>:f    -inf:f
        mad (8|M0)               r110.0<1>:f   r3.0<1;0>:f       acc0.0<1;0>:f     r36.6<0>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r6.0<1;0>:f       acc1.0<1;0>:f     r36.6<0>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r7.0<1;0>:f       acc2.0<1;0>:f     r36.6<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r10.0<1;0>:f      acc3.0<1;0>:f     r36.6<0>:f       {Compacted}
(f0.1)  goto (8|M0)                          L3080                  L3080
L2992:
        add (8|M0)               r3.0<1>:d     r50.0<1;1,0>:d    7224:w               {F@4}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(f0.1)  mov (8|M0)               r3.0<1>:d     0:w
        add (8|M0)               r3.0<1>:d     r27.3<0;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r96      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L3080                  L3144
L3080:
        join (8|M0)                          L3144
L3096:
        mov (8|M0)               r96.0<1>:ud   0x0:ud                              {$15.dst}
        mov (8|M0)               r97.0<1>:ud   0x0:ud
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
L3144:
        join (8|M0)                          L3232
L3160:
        sync.nop                             null                             {Compacted,$15.dst}
        mad (8|M0)               r92.0<1>:f    r110.0<1;0>:f     r96.0<1;0>:f      r2.4<0>:f        {Compacted,I@3}
        mad (8|M0)               r93.0<1>:f    r107.0<1;0>:f     r97.0<1;0>:f      r2.4<0>:f        {Compacted,A@2}
        mad (8|M0)               r94.0<1>:f    r87.0<1;0>:f      r98.0<1;0>:f      r2.4<0>:f        {Compacted,F@4}
        mad (8|M0)               r103.0<1>:f   r76.0<1;0>:f      r99.0<1;0>:f      r2.4<0>:f        {Compacted,F@4}
(W)     mov (1|M0)               r27.4<1>:f    r2.6<0;1,0>:f
        goto (8|M0)                          L3232                  L3304
L3232:
        join (8|M0)                          L3304
L3248:
(W)     mov (1|M0)               r27.4<1>:ud   0x0:ud                              {F@1}
        mov (8|M0)               r92.0<1>:ud   0x0:ud
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
L3304:
        join (8|M0)                          L3320
L3320:
        sync.allrd                           ($11,$13,$15)
        cmp (8|M0)    (ne)f0.0   r3.0<1>:f     r100.0<1;1,0>:f   -inf:f               {$9.src}
(W)     mov (8|M0)               r4.0<1>:ud    0x0:uw
        mov (8|M0)               r4.0<1>:d     -r3.0<1;1,0>:d                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r5.0<1>:ud    r4.0<1;1,0>:ud    r4.4<1;1,0>:ud   {I@1}
(W)     sel (2|M0)    (ge)f0.0   r2.6<1>:ud    r5.0<1;1,0>:ud    r5.2<1;1,0>:ud   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r6.0<1>:d     r2.6<0;1,0>:ud    r2.7<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r6.0<0;1,0>:d     0:w               {I@1}
(f0.0)  goto (8|M0)                          L5424                  L5424
L3464:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:f     r100.0<0;1,0>:f   -inf:f               {A@1}
        add (8|M0)               r4.0<1>:d     r50.0<1;1,0>:d    8256:w
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   r100.0<1;1,0>:f   -r27.5<0;1,0>:f  {Compacted}
(f0.0)  mov (8|M0)               r4.0<1>:d     0:w
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f
        add (8|M0)               r4.0<1>:d     r27.3<0;1,0>:d    r4.0<1;1,0>:d    {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r65.0<1>:f    r3.0<1;1,0>:f                    {$9}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22403500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mad (1|M0)               r2.4<1>:f     r27.4<0;0>:f      r65.0<0;0>:f      r102.0<0>:f      {$9.dst}
(W)     mov (1|M0)               r27.6<1>:f    r65.1<0;1,0>:f
(W)     mad (1|M0)               r27.7<1>:f    r2.4<0;0>:f       r27.6<0;0>:f      r102.1<0>:f      {F@1}
(~f0.0) sel (8|M0)               acc0.0<1>:f   r5.0<1;1,0>:f     0.0:f               {$0.dst}
(~f0.0) sel (8|M0)               acc1.0<1>:f   r6.0<1;1,0>:f     0.0:f
(~f0.0) sel (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     0.0:f
(~f0.0) sel (8|M0)               acc3.0<1>:f   r8.0<1;1,0>:f     0.0:f
(W)     cmp (8|M0)    (eq)f0.0   null<1>:f     r100.1<0;1,0>:f   -inf:f
        mad (8|M0)               r106.0<1>:f   r92.0<1;0>:f      acc0.0<1;0>:f     r65.0<0>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    r93.0<1;0>:f      acc1.0<1;0>:f     r65.0<0>:f       {Compacted,$13.dst}
        mad (8|M0)               r53.0<1>:f    r94.0<1;0>:f      acc2.0<1;0>:f     r65.0<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r103.0<1;0>:f     acc3.0<1;0>:f     r65.0<0>:f       {Compacted}
(f0.0)  goto (8|M0)                          L3864                  L3864
L3776:
        add (8|M0)               r3.0<1>:d     r50.0<1;1,0>:d    9288:w
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(f0.0)  mov (8|M0)               r3.0<1>:d     0:w
        add (8|M0)               r3.0<1>:d     r27.3<0;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r36      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L3864                  L3928
L3864:
        join (8|M0)                          L3928
L3880:
        mov (8|M0)               r36.0<1>:ud   0x0:ud                              {$1.dst}
        mov (8|M0)               r37.0<1>:ud   0x0:ud
        mov (8|M0)               r38.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
L3928:
        join (8|M0)                          L5424
L3944:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     r100.2<0;1,0>:f   -inf:f
        add (8|M0)               r7.0<1>:d     r50.0<1;1,0>:d    10320:w               {F@7}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
        mad (8|M0)               r3.0<1>:f     r106.0<1;0>:f     r36.0<1;0>:f      r27.6<0>:f       {Compacted,A@5}
(f1.1)  mov (8|M0)               r7.0<1>:d     0:w
        mad (8|M0)               r4.0<1>:f     r75.0<1;0>:f      r37.0<1;0>:f      r27.6<0>:f       {Compacted,A@5}
        add (8|M0)               r7.0<1>:d     r27.3<0;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               r5.0<1>:f     r53.0<1;0>:f      r38.0<1;0>:f      r27.6<0>:f       {Compacted,F@5}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r8       r7      null:0  a0.0        0x22403500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mad (8|M0)               r6.0<1>:f     r43.0<1;0>:f      r39.0<1;0>:f      r27.6<0>:f       {Compacted,F@5}
(W)     mad (1|M0)               r2.4<1>:f     r27.7<0;0>:f      r65.2<0;0>:f      r102.2<0>:f
(W)     mov (1|M0)               r27.6<1>:f    r65.3<0;1,0>:f
(W)     mad (1|M0)               r27.7<1>:f    r2.4<0;0>:f       r27.6<0;0>:f      r102.3<0>:f      {F@1}
(~f1.1) sel (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0.0:f               {$2.dst}
(~f1.1) sel (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     0.0:f
(~f1.1) sel (8|M0)               acc2.0<1>:f   r10.0<1;1,0>:f    0.0:f
(~f1.1) sel (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    0.0:f
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     r100.3<0;1,0>:f   -inf:f
        mad (8|M0)               r103.0<1>:f   r3.0<1;0>:f       acc0.0<1;0>:f     r65.2<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r4.0<1;0>:f       acc1.0<1;0>:f     r65.2<0>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    r5.0<1;0>:f       acc2.0<1;0>:f     r65.2<0>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r6.0<1;0>:f       acc3.0<1;0>:f     r65.2<0>:f       {Compacted}
(f1.1)  goto (8|M0)                          L4344                  L4344
L4256:
        add (8|M0)               r3.0<1>:d     r50.0<1;1,0>:d    11352:w               {F@4}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(f1.1)  mov (8|M0)               r3.0<1>:d     0:w
        add (8|M0)               r3.0<1>:d     r27.3<0;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r32      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L4344                  L4408
L4344:
        join (8|M0)                          L4408
L4360:
        mov (8|M0)               r32.0<1>:ud   0x0:ud                              {$3.dst}
        mov (8|M0)               r33.0<1>:ud   0x0:ud
        mov (8|M0)               r34.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r35.0<1>:f    0.0:f                               {Compacted}
L4408:
        join (8|M0)                          L5424
L4424:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r100.4<0;1,0>:f   -inf:f
        add (8|M0)               r7.0<1>:d     r50.0<1;1,0>:d    12384:w
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.dst}
        mad (8|M0)               r3.0<1>:f     r103.0<1;0>:f     r32.0<1;0>:f      r27.6<0>:f       {Compacted,I@5}
(f1.0)  mov (8|M0)               r7.0<1>:d     0:w
        mad (8|M0)               r4.0<1>:f     r74.0<1;0>:f      r33.0<1;0>:f      r27.6<0>:f       {Compacted,A@5}
        add (8|M0)               r7.0<1>:d     r27.3<0;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               r5.0<1>:f     r52.0<1;0>:f      r34.0<1;0>:f      r27.6<0>:f       {Compacted,F@5}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r8       r7      null:0  a0.0        0x22403500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mad (8|M0)               r6.0<1>:f     r36.0<1;0>:f      r35.0<1;0>:f      r27.6<0>:f       {Compacted,F@5}
(W)     mad (1|M0)               r2.4<1>:f     r27.7<0;0>:f      r65.4<0;0>:f      r102.4<0>:f
(W)     mov (1|M0)               r27.6<1>:f    r65.5<0;1,0>:f
(W)     mad (1|M0)               r2.4<1>:f     r2.4<0;0>:f       r27.6<0;0>:f      r102.5<0>:f      {F@1}
(~f1.0) sel (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0.0:f               {$4.dst}
(~f1.0) sel (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     0.0:f
(~f1.0) sel (8|M0)               acc2.0<1>:f   r10.0<1;1,0>:f    0.0:f
(~f1.0) sel (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    0.0:f
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r100.5<0;1,0>:f   -inf:f
        mad (8|M0)               r98.0<1>:f    r3.0<1;0>:f       acc0.0<1;0>:f     r65.4<0>:f       {Compacted,$15.dst}
        mad (8|M0)               r71.0<1>:f    r4.0<1;0>:f       acc1.0<1;0>:f     r65.4<0>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r5.0<1;0>:f       acc2.0<1;0>:f     r65.4<0>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r6.0<1;0>:f       acc3.0<1;0>:f     r65.4<0>:f       {Compacted}
(f1.0)  goto (8|M0)                          L4824                  L4824
L4736:
        add (8|M0)               r3.0<1>:d     r50.0<1;1,0>:d    13416:w               {F@4}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(f1.0)  mov (8|M0)               r3.0<1>:d     0:w
        add (8|M0)               r3.0<1>:d     r27.3<0;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r28      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L4824                  L4888
L4824:
        join (8|M0)                          L4888
L4840:
        mov (8|M0)               r28.0<1>:ud   0x0:ud                              {$5.dst}
        mov (8|M0)               r29.0<1>:ud   0x0:ud
        mov (8|M0)               r30.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
L4888:
        join (8|M0)                          L5424
L4904:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:f     r100.6<0;1,0>:f   -inf:f
        add (8|M0)               r4.0<1>:d     r50.0<1;1,0>:d    14448:w               {F@6}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.dst}
        mad (8|M0)               r3.0<1>:f     r98.0<1;0>:f      r28.0<1;0>:f      r27.6<0>:f       {Compacted,I@5}
(f0.1)  mov (8|M0)               r4.0<1>:d     0:w
        mad (8|M0)               r6.0<1>:f     r71.0<1;0>:f      r29.0<1;0>:f      r27.6<0>:f       {Compacted,I@5}
        add (8|M0)               r4.0<1>:d     r27.3<0;1,0>:d    r4.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               r7.0<1>:f     r49.0<1;0>:f      r30.0<1;0>:f      r27.6<0>:f       {Compacted,F@5}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r11      r4      null:0  a0.0        0x22403500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mad (8|M0)               r10.0<1>:f    r48.0<1;0>:f      r31.0<1;0>:f      r27.6<0>:f       {Compacted,F@5}
(W)     mad (1|M0)               r5.0<1>:f     r2.4<0;0>:f       r65.6<0;0>:f      r102.6<0>:f
(W)     mov (1|M0)               r2.4<1>:f     r65.7<0;1,0>:f
(W)     mad (1|M0)               r27.4<1>:f    r5.0<0;0>:f       r2.4<0;0>:f       r102.7<0>:f      {F@1}
(~f0.1) sel (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    0.0:f               {$7.dst}
(~f0.1) sel (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0.0:f
(~f0.1) sel (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:f    0.0:f
(~f0.1) sel (8|M0)               acc3.0<1>:f   r14.0<1;1,0>:f    0.0:f
(W)     cmp (8|M0)    (eq)f0.1   null<1>:f     r100.7<0;1,0>:f   -inf:f
        mad (8|M0)               r86.0<1>:f    r3.0<1;0>:f       acc0.0<1;0>:f     r65.6<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r6.0<1;0>:f       acc1.0<1;0>:f     r65.6<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r7.0<1;0>:f       acc2.0<1;0>:f     r65.6<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r10.0<1;0>:f      acc3.0<1;0>:f     r65.6<0>:f       {Compacted}
(f0.1)  goto (8|M0)                          L5304                  L5304
L5216:
        add (8|M0)               r3.0<1>:d     r50.0<1;1,0>:d    15480:w               {F@4}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(f0.1)  mov (8|M0)               r3.0<1>:d     0:w
        add (8|M0)               r3.0<1>:d     r27.3<0;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r76      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L5304                  L5368
L5304:
        join (8|M0)                          L5368
L5320:
        mov (8|M0)               r76.0<1>:ud   0x0:ud                              {$11.dst}
        mov (8|M0)               r77.0<1>:ud   0x0:ud
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
L5368:
        join (8|M0)                          L5424
L5384:
        sync.nop                             null                             {Compacted,$11.dst}
        mad (8|M0)               r92.0<1>:f    r86.0<1;0>:f      r76.0<1;0>:f      r2.4<0>:f        {Compacted,I@3}
        mad (8|M0)               r93.0<1>:f    r67.0<1;0>:f      r77.0<1;0>:f      r2.4<0>:f        {Compacted,A@2}
        mad (8|M0)               r94.0<1>:f    r47.0<1;0>:f      r78.0<1;0>:f      r2.4<0>:f        {Compacted,F@4}
        mad (8|M0)               r103.0<1>:f   r35.0<1;0>:f      r79.0<1;0>:f      r2.4<0>:f        {Compacted,F@4}
L5424:
        join (8|M0)                          L5440
L5440:
        sync.allrd                           ($3,$5,$11)
        cmp (8|M0)    (ne)f1.1   r3.0<1>:f     r68.0<1;1,0>:f    -inf:f               {$1.src}
(W)     mov (8|M0)               r4.0<1>:ud    0x0:uw
        mov (8|M0)               r4.0<1>:d     -r3.0<1;1,0>:d                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r5.0<1>:ud    r4.0<1;1,0>:ud    r4.4<1;1,0>:ud   {I@1}
(W)     sel (2|M0)    (ge)f0.0   r2.6<1>:ud    r5.0<1;1,0>:ud    r5.2<1;1,0>:ud   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r6.0<1>:d     r2.6<0;1,0>:ud    r2.7<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r6.0<0;1,0>:d     0:w               {I@1}
(f1.1)  goto (8|M0)                          L7560                  L7560
L5584:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:f     r68.0<0;1,0>:f    -inf:f
        add (8|M0)               r4.0<1>:d     r50.0<1;1,0>:d    16512:w
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   r68.0<1;1,0>:f    -r27.5<0;1,0>:f  {Compacted}
(f0.0)  mov (8|M0)               r4.0<1>:d     0:w
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f
        add (8|M0)               r4.0<1>:d     r27.3<0;1,0>:d    r4.0<1;1,0>:d    {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@1}
        sync.nop                             null                             {Compacted,$9.dst}
        math.exp (8|M0)          r64.0<1>:f    r3.0<1;1,0>:f                    {$8}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22403500           {ExBSO,A@1,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mad (1|M0)               r2.4<1>:f     r27.4<0;0>:f      r64.0<0;0>:f      r70.0<0>:f       {$8.dst}
(W)     mov (1|M0)               r27.6<1>:f    r64.1<0;1,0>:f
(W)     mad (1|M0)               r27.7<1>:f    r2.4<0;0>:f       r27.6<0;0>:f      r70.1<0>:f       {F@1}
(~f0.0) sel (8|M0)               acc0.0<1>:f   r5.0<1;1,0>:f     0.0:f               {$9.dst}
(~f0.0) sel (8|M0)               acc1.0<1>:f   r6.0<1;1,0>:f     0.0:f
(~f0.0) sel (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     0.0:f
(~f0.0) sel (8|M0)               acc3.0<1>:f   r8.0<1;1,0>:f     0.0:f
(W)     cmp (8|M0)    (eq)f0.0   null<1>:f     r68.1<0;1,0>:f    -inf:f
        mad (8|M0)               r66.0<1>:f    r92.0<1;0>:f      acc0.0<1;0>:f     r64.0<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r93.0<1;0>:f      acc1.0<1;0>:f     r64.0<0>:f       {Compacted,$3.dst}
        mad (8|M0)               r16.0<1>:f    r94.0<1;0>:f      acc2.0<1;0>:f     r64.0<0>:f       {Compacted}
        mad (8|M0)               r126.0<1>:f   r103.0<1;0>:f     acc3.0<1;0>:f     r64.0<0>:f       {Compacted}
(f0.0)  goto (8|M0)                          L5992                  L5992
L5904:
        add (8|M0)               r3.0<1>:d     r50.0<1;1,0>:d    17544:w
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(f0.0)  mov (8|M0)               r3.0<1>:d     0:w
        add (8|M0)               r3.0<1>:d     r27.3<0;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r60      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L5992                  L6056
L5992:
        join (8|M0)                          L6056
L6008:
        mov (8|M0)               r60.0<1>:ud   0x0:ud                              {$10.dst}
        mov (8|M0)               r61.0<1>:ud   0x0:ud
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
L6056:
        join (8|M0)                          L7560
L6072:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     r68.2<0;1,0>:f    -inf:f
        add (8|M0)               r7.0<1>:d     r50.0<1;1,0>:d    18576:w               {F@7}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.dst}
        mad (8|M0)               r3.0<1>:f     r66.0<1;0>:f      r60.0<1;0>:f      r27.6<0>:f       {Compacted,A@5}
(f1.1)  mov (8|M0)               r7.0<1>:d     0:w
        mad (8|M0)               r4.0<1>:f     r34.0<1;0>:f      r61.0<1;0>:f      r27.6<0>:f       {Compacted,A@5}
        add (8|M0)               r7.0<1>:d     r27.3<0;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               r5.0<1>:f     r16.0<1;0>:f      r62.0<1;0>:f      r27.6<0>:f       {Compacted,F@5}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r8       r7      null:0  a0.0        0x22403500           {ExBSO,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mad (8|M0)               r6.0<1>:f     r126.0<1;0>:f     r63.0<1;0>:f      r27.6<0>:f       {Compacted,F@5}
(W)     mad (1|M0)               r2.4<1>:f     r27.7<0;0>:f      r64.2<0;0>:f      r70.2<0>:f
(W)     mov (1|M0)               r27.6<1>:f    r64.3<0;1,0>:f
(W)     mad (1|M0)               r27.7<1>:f    r2.4<0;0>:f       r27.6<0;0>:f      r70.3<0>:f       {F@1}
(~f1.1) sel (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0.0:f               {$11.dst}
(~f1.1) sel (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     0.0:f
(~f1.1) sel (8|M0)               acc2.0<1>:f   r10.0<1;1,0>:f    0.0:f
(~f1.1) sel (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    0.0:f
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     r68.3<0;1,0>:f    -inf:f
        mad (8|M0)               r62.0<1>:f    r3.0<1;0>:f       acc0.0<1;0>:f     r64.2<0>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r4.0<1;0>:f       acc1.0<1;0>:f     r64.2<0>:f       {Compacted,$5.dst}
        mad (8|M0)               r125.0<1>:f   r6.0<1;0>:f       acc3.0<1;0>:f     r64.2<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r5.0<1;0>:f       acc2.0<1;0>:f     r64.2<0>:f       {Compacted}
(f1.1)  goto (8|M0)                          L6472                  L6472
L6384:
        add (8|M0)               r3.0<1>:d     r50.0<1;1,0>:d    19608:w               {F@4}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(f1.1)  mov (8|M0)               r3.0<1>:d     0:w
        add (8|M0)               r3.0<1>:d     r27.3<0;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r56      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L6472                  L6536
L6472:
        join (8|M0)                          L6536
L6488:
        mov (8|M0)               r56.0<1>:ud   0x0:ud                              {$12.dst}
        mov (8|M0)               r57.0<1>:ud   0x0:ud
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
L6536:
        join (8|M0)                          L7560
L6552:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r68.4<0;1,0>:f    -inf:f
        add (8|M0)               r7.0<1>:d     r50.0<1;1,0>:d    20640:w
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.dst}
        mad (8|M0)               r5.0<1>:f     r14.0<1;0>:f      r58.0<1;0>:f      r27.6<0>:f       {Compacted,F@3}
(f1.0)  mov (8|M0)               r7.0<1>:d     0:w
        mad (8|M0)               r3.0<1>:f     r62.0<1;0>:f      r56.0<1;0>:f      r27.6<0>:f       {Compacted,I@6}
        add (8|M0)               r7.0<1>:d     r27.3<0;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               r4.0<1>:f     r31.0<1;0>:f      r57.0<1;0>:f      r27.6<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r8       r7      null:0  a0.0        0x22403500           {ExBSO,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mad (8|M0)               r6.0<1>:f     r125.0<1;0>:f     r59.0<1;0>:f      r27.6<0>:f       {Compacted,F@5}
(W)     mad (1|M0)               r2.4<1>:f     r27.7<0;0>:f      r64.4<0;0>:f      r70.4<0>:f
(W)     mov (1|M0)               r27.6<1>:f    r64.5<0;1,0>:f
(W)     mad (1|M0)               r2.4<1>:f     r2.4<0;0>:f       r27.6<0;0>:f      r70.5<0>:f       {F@1}
(~f1.0) sel (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0.0:f               {$14.dst}
(~f1.0) sel (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     0.0:f
(~f1.0) sel (8|M0)               acc2.0<1>:f   r10.0<1;1,0>:f    0.0:f
(~f1.0) sel (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    0.0:f
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r68.5<0;1,0>:f    -inf:f
        mad (8|M0)               r59.0<1>:f    r3.0<1;0>:f       acc0.0<1;0>:f     r64.4<0>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r4.0<1;0>:f       acc1.0<1;0>:f     r64.4<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r5.0<1;0>:f       acc2.0<1;0>:f     r64.4<0>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r6.0<1;0>:f       acc3.0<1;0>:f     r64.4<0>:f       {Compacted}
(f1.0)  goto (8|M0)                          L6952                  L6952
L6864:
        add (8|M0)               r3.0<1>:d     r50.0<1;1,0>:d    21672:w               {F@4}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(f1.0)  mov (8|M0)               r3.0<1>:d     0:w
        add (8|M0)               r3.0<1>:d     r27.3<0;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r52      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L6952                  L7016
L6952:
        join (8|M0)                          L7016
L6968:
        mov (8|M0)               r52.0<1>:ud   0x0:ud                              {$0.dst}
        mov (8|M0)               r53.0<1>:ud   0x0:ud
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
L7016:
        join (8|M0)                          L7560
L7032:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:f     r68.6<0;1,0>:f    -inf:f
        add (8|M0)               r4.0<1>:d     r50.0<1;1,0>:d    22704:w               {F@6}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        mad (8|M0)               r7.0<1>:f     r13.0<1;0>:f      r54.0<1;0>:f      r27.6<0>:f       {Compacted,F@3}
(f0.1)  mov (8|M0)               r4.0<1>:d     0:w
        mad (8|M0)               r10.0<1>:f    r12.0<1;0>:f      r55.0<1;0>:f      r27.6<0>:f       {Compacted,F@3}
        add (8|M0)               r4.0<1>:d     r27.3<0;1,0>:d    r4.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               r3.0<1>:f     r59.0<1;0>:f      r52.0<1;0>:f      r27.6<0>:f       {Compacted}
        send.ugm (8|M0)          r11      r4      null:0  a0.0        0x22403500           {ExBSO,A@1,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mad (8|M0)               r6.0<1>:f     r30.0<1;0>:f      r53.0<1;0>:f      r27.6<0>:f       {Compacted}
(W)     mad (1|M0)               r5.0<1>:f     r2.4<0;0>:f       r64.6<0;0>:f      r70.6<0>:f
(W)     mov (1|M0)               r2.4<1>:f     r64.7<0;1,0>:f
(W)     mad (1|M0)               r27.4<1>:f    r5.0<0;0>:f       r2.4<0;0>:f       r70.7<0>:f       {F@1}
(~f0.1) sel (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    0.0:f               {$1.dst}
(~f0.1) sel (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0.0:f
(~f0.1) sel (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:f    0.0:f
(~f0.1) sel (8|M0)               acc3.0<1>:f   r14.0<1;1,0>:f    0.0:f
(W)     cmp (8|M0)    (eq)f0.1   null<1>:f     r68.7<0;1,0>:f    -inf:f
        mad (8|M0)               r46.0<1>:f    r3.0<1;0>:f       acc0.0<1;0>:f     r64.6<0>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r6.0<1;0>:f       acc1.0<1;0>:f     r64.6<0>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       acc2.0<1;0>:f     r64.6<0>:f       {Compacted}
        mad (8|M0)               r124.0<1>:f   r10.0<1;0>:f      acc3.0<1;0>:f     r64.6<0>:f       {Compacted}
(f0.1)  goto (8|M0)                          L7432                  L7432
L7336:
        add (8|M0)               r3.0<1>:d     r50.0<1;1,0>:d    23736:w               {F@4}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(f0.1)  mov (8|M0)               r3.0<1>:d     0:w
        add (8|M0)               r3.0<1>:d     r27.3<0;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@1}
        sync.nop                             null                             {Compacted,$13.dst}
        send.ugm (8|M0)          r72      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L7432                  L7504
L7432:
        join (8|M0)                          L7504
L7448:
        sync.nop                             null                             {Compacted,$2.dst}
        mov (8|M0)               r72.0<1>:ud   0x0:ud                              {$13.dst}
        mov (8|M0)               r73.0<1>:ud   0x0:ud
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
L7504:
        join (8|M0)                          L7560
L7520:
        sync.nop                             null                             {Compacted,$2.dst}
        mad (8|M0)               r92.0<1>:f    r46.0<1;0>:f      r72.0<1;0>:f      r2.4<0>:f        {Compacted,I@3}
        mad (8|M0)               r93.0<1>:f    r18.0<1;0>:f      r73.0<1;0>:f      r2.4<0>:f        {Compacted,A@2}
        mad (8|M0)               r94.0<1>:f    r11.0<1;0>:f      r74.0<1;0>:f      r2.4<0>:f        {Compacted,F@4}
        mad (8|M0)               r103.0<1>:f   r124.0<1;0>:f     r75.0<1;0>:f      r2.4<0>:f        {Compacted,F@4}
L7560:
        join (8|M0)                          L7576
L7576:
        sync.allrd                           ($0,$2,$12)
        cmp (8|M0)    (ne)f1.0   r3.0<1>:f     r42.0<1;1,0>:f    -inf:f               {$10.src}
(W)     mov (8|M0)               r4.0<1>:ud    0x0:uw
        mov (8|M0)               r4.0<1>:d     -r3.0<1;1,0>:d                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r5.0<1>:ud    r4.0<1;1,0>:ud    r4.4<1;1,0>:ud   {I@1}
(W)     sel (2|M0)    (ge)f0.0   r2.6<1>:ud    r5.0<1;1,0>:ud    r5.2<1;1,0>:ud   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r6.0<1>:d     r2.6<0;1,0>:ud    r2.7<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r6.0<0;1,0>:d     0:w               {I@1}
(f1.0)  goto (8|M0)                          L9672                  L9672
L7720:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:f     r42.0<0;1,0>:f    -inf:f
        add (8|M0)               r4.0<1>:d     r50.0<1;1,0>:d    24768:w
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   r42.0<1;1,0>:f    -r27.5<0;1,0>:f  {Compacted}
(f0.0)  mov (8|M0)               r4.0<1>:d     0:w
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f
        add (8|M0)               r4.0<1>:d     r27.3<0;1,0>:d    r4.0<1;1,0>:d    {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@1}
        math.exp (8|M0)          r32.0<1>:f    r3.0<1;1,0>:f                    {$3}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22403500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mad (1|M0)               r2.4<1>:f     r27.4<0;0>:f      r32.0<0;0>:f      r51.0<0>:f       {$3.dst}
(W)     mov (1|M0)               r27.5<1>:f    r32.1<0;1,0>:f
(W)     mad (1|M0)               r27.6<1>:f    r2.4<0;0>:f       r27.5<0;0>:f      r51.1<0>:f       {F@1}
(~f0.0) sel (8|M0)               acc0.0<1>:f   r5.0<1;1,0>:f     0.0:f               {$4.dst}
(~f0.0) sel (8|M0)               acc1.0<1>:f   r6.0<1;1,0>:f     0.0:f
(~f0.0) sel (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     0.0:f
(~f0.0) sel (8|M0)               acc3.0<1>:f   r8.0<1;1,0>:f     0.0:f
(W)     cmp (8|M0)    (eq)f0.0   null<1>:f     r42.1<0;1,0>:f    -inf:f
        mad (8|M0)               r10.0<1>:f    r92.0<1;0>:f      acc0.0<1;0>:f     r32.0<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r93.0<1;0>:f      acc1.0<1;0>:f     r32.0<0>:f       {Compacted}
        mad (8|M0)               r98.0<1>:f    r94.0<1;0>:f      acc2.0<1;0>:f     r32.0<0>:f       {Compacted,$15.dst}
        mad (8|M0)               r91.0<1>:f    r103.0<1;0>:f     acc3.0<1;0>:f     r32.0<0>:f       {Compacted}
(f0.0)  goto (8|M0)                          L8120                  L8120
L8032:
        add (8|M0)               r3.0<1>:d     r50.0<1;1,0>:d    25800:w
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(f0.0)  mov (8|M0)               r3.0<1>:d     0:w
        add (8|M0)               r3.0<1>:d     r27.3<0;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r84      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L8120                  L8184
L8120:
        join (8|M0)                          L8184
L8136:
        mov (8|M0)               r84.0<1>:ud   0x0:ud                              {$5.dst}
        mov (8|M0)               r85.0<1>:ud   0x0:ud
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
L8184:
        join (8|M0)                          L9672
L8200:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     r42.2<0;1,0>:f    -inf:f
        add (8|M0)               r7.0<1>:d     r50.0<1;1,0>:d    26832:w               {F@7}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.dst}
        mad (8|M0)               r3.0<1>:f     r10.0<1;0>:f      r84.0<1;0>:f      r27.5<0>:f       {Compacted,A@5}
(f1.1)  mov (8|M0)               r7.0<1>:d     0:w
        mad (8|M0)               r4.0<1>:f     r122.0<1;0>:f     r85.0<1;0>:f      r27.5<0>:f       {Compacted,A@5}
        add (8|M0)               r7.0<1>:d     r27.3<0;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               r5.0<1>:f     r98.0<1;0>:f      r86.0<1;0>:f      r27.5<0>:f       {Compacted,F@5}
        send.ugm (8|M0)          r8       r7      null:0  a0.0        0x22403500           {ExBSO,A@1,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mad (8|M0)               r6.0<1>:f     r91.0<1;0>:f      r87.0<1;0>:f      r27.5<0>:f       {Compacted}
(W)     mad (1|M0)               r2.4<1>:f     r27.6<0;0>:f      r32.2<0;0>:f      r51.2<0>:f
(W)     mov (1|M0)               r27.5<1>:f    r32.3<0;1,0>:f
(W)     mad (1|M0)               r27.6<1>:f    r2.4<0;0>:f       r27.5<0;0>:f      r51.3<0>:f       {F@1}
(~f1.1) sel (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0.0:f               {$7.dst}
(~f1.1) sel (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     0.0:f
(~f1.1) sel (8|M0)               acc2.0<1>:f   r10.0<1;1,0>:f    0.0:f
(~f1.1) sel (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    0.0:f
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     r42.3<0;1,0>:f    -inf:f
        mad (8|M0)               r7.0<1>:f     r3.0<1;0>:f       acc0.0<1;0>:f     r32.2<0>:f       {Compacted}
        mad (8|M0)               r118.0<1>:f   r4.0<1;0>:f       acc1.0<1;0>:f     r32.2<0>:f       {Compacted}
        mad (8|M0)               r97.0<1>:f    r5.0<1;0>:f       acc2.0<1;0>:f     r32.2<0>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r6.0<1;0>:f       acc3.0<1;0>:f     r32.2<0>:f       {Compacted}
(f1.1)  goto (8|M0)                          L8592                  L8592
L8504:
        add (8|M0)               r3.0<1>:d     r50.0<1;1,0>:d    27864:w               {F@4}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(f1.1)  mov (8|M0)               r3.0<1>:d     0:w
        add (8|M0)               r3.0<1>:d     r27.3<0;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r80      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L8592                  L8656
L8592:
        join (8|M0)                          L8656
L8608:
        mov (8|M0)               r80.0<1>:ud   0x0:ud                              {$8.dst}
        mov (8|M0)               r81.0<1>:ud   0x0:ud
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
L8656:
        join (8|M0)                          L9672
L8672:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r42.4<0;1,0>:f    -inf:f
        sync.nop                             null                             {Compacted,$8.dst}
        mad (8|M0)               r3.0<1>:f     r7.0<1;0>:f       r80.0<1;0>:f      r27.5<0>:f       {Compacted,I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        add (8|M0)               r7.0<1>:d     r50.0<1;1,0>:d    28896:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:d     0:w
        mad (8|M0)               r4.0<1>:f     r118.0<1;0>:f     r81.0<1;0>:f      r27.5<0>:f       {Compacted,I@5}
        add (8|M0)               r7.0<1>:d     r27.3<0;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               r5.0<1>:f     r97.0<1;0>:f      r82.0<1;0>:f      r27.5<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r8       r7      null:0  a0.0        0x22403500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mad (8|M0)               r6.0<1>:f     r90.0<1;0>:f      r83.0<1;0>:f      r27.5<0>:f       {Compacted}
(W)     mad (1|M0)               r2.4<1>:f     r27.6<0;0>:f      r32.4<0;0>:f      r51.4<0>:f
(W)     mov (1|M0)               r27.5<1>:ud   r32.5<0;1,0>:ud                  {F@2}
(W)     mad (1|M0)               r2.4<1>:f     r2.4<0;0>:f       r27.5<0;0>:f      r51.5<0>:f       {A@1}
(~f1.0) sel (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0.0:f               {$9.dst}
(~f1.0) sel (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     0.0:f
(~f1.0) sel (8|M0)               acc2.0<1>:f   r10.0<1;1,0>:f    0.0:f
(~f1.0) sel (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:f    0.0:f
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r42.5<0;1,0>:f    -inf:f
        mad (8|M0)               r127.0<1>:f   r3.0<1;0>:f       acc0.0<1;0>:f     r32.4<0>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r4.0<1;0>:f       acc1.0<1;0>:f     r32.4<0>:f       {Compacted}
        mad (8|M0)               r96.0<1>:f    r5.0<1;0>:f       acc2.0<1;0>:f     r32.4<0>:f       {Compacted}
        mad (8|M0)               r95.0<1>:f    r6.0<1;0>:f       acc3.0<1;0>:f     r32.4<0>:f       {Compacted}
(f1.0)  goto (8|M0)                          L9072                  L9072
L8984:
        add (8|M0)               r3.0<1>:d     r50.0<1;1,0>:d    29928:w               {F@4}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(f1.0)  mov (8|M0)               r3.0<1>:d     0:w
        add (8|M0)               r3.0<1>:d     r27.3<0;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r88      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L9072                  L9136
L9072:
        join (8|M0)                          L9136
L9088:
        mov (8|M0)               r88.0<1>:ud   0x0:ud                              {$10.dst}
        mov (8|M0)               r89.0<1>:ud   0x0:ud
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
L9136:
        join (8|M0)                          L9672
L9152:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:f     r42.6<0;1,0>:f    -inf:f
        add (8|M0)               r4.0<1>:d     r50.0<1;1,0>:d    30960:w               {F@6}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.dst}
        mad (8|M0)               r3.0<1>:f     r127.0<1;0>:f     r88.0<1;0>:f      r27.5<0>:f       {Compacted,I@5}
(f0.1)  mov (8|M0)               r4.0<1>:d     0:w
        mad (8|M0)               r6.0<1>:f     r107.0<1;0>:f     r89.0<1;0>:f      r27.5<0>:f       {Compacted,I@5}
        add (8|M0)               r4.0<1>:d     r27.3<0;1,0>:d    r4.0<1;1,0>:d    {Compacted,I@1}
        mad (8|M0)               r7.0<1>:f     r96.0<1;0>:f      r90.0<1;0>:f      r27.5<0>:f       {Compacted,F@5}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r11      r4      null:0  a0.0        0x22403500           {ExBSO,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mad (8|M0)               r10.0<1>:f    r95.0<1;0>:f      r91.0<1;0>:f      r27.5<0>:f       {Compacted,F@5}
(W)     mad (1|M0)               r5.0<1>:f     r2.4<0;0>:f       r32.6<0;0>:f      r51.6<0>:f
(W)     mov (1|M0)               r2.4<1>:f     r32.7<0;1,0>:f
(W)     mad (1|M0)               r27.4<1>:f    r5.0<0;0>:f       r2.4<0;0>:f       r51.7<0>:f       {F@1}
(~f0.1) sel (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    0.0:f               {$11.dst}
(~f0.1) sel (8|M0)               acc1.0<1>:f   r12.0<1;1,0>:f    0.0:f
(~f0.1) sel (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:f    0.0:f
(~f0.1) sel (8|M0)               acc3.0<1>:f   r14.0<1;1,0>:f    0.0:f
(W)     cmp (8|M0)    (eq)f0.1   null<1>:f     r42.7<0;1,0>:f    -inf:f
        mad (8|M0)               r123.0<1>:f   r3.0<1;0>:f       acc0.0<1;0>:f     r32.6<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r6.0<1;0>:f       acc1.0<1;0>:f     r32.6<0>:f       {Compacted}
        mad (8|M0)               r94.0<1>:f    r7.0<1;0>:f       acc2.0<1;0>:f     r32.6<0>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r10.0<1;0>:f      acc3.0<1;0>:f     r32.6<0>:f       {Compacted}
(f0.1)  goto (8|M0)                          L9552                  L9552
L9464:
        add (8|M0)               r3.0<1>:d     r50.0<1;1,0>:d    31992:w               {F@4}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(f0.1)  mov (8|M0)               r3.0<1>:d     0:w
        add (8|M0)               r3.0<1>:d     r27.3<0;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          r68      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        goto (8|M0)                          L9552                  L9616
L9552:
        join (8|M0)                          L9616
L9568:
        mov (8|M0)               r68.0<1>:ud   0x0:ud                              {$12.dst}
        mov (8|M0)               r69.0<1>:ud   0x0:ud
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
L9616:
        join (8|M0)                          L9672
L9632:
        sync.nop                             null                             {Compacted,$12.dst}
        mad (8|M0)               r92.0<1>:f    r123.0<1;0>:f     r68.0<1;0>:f      r2.4<0>:f        {Compacted,I@3}
        mad (8|M0)               r93.0<1>:f    r106.0<1;0>:f     r69.0<1;0>:f      r2.4<0>:f        {Compacted,A@2}
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      r70.0<1;0>:f      r2.4<0>:f        {Compacted,F@4}
        mad (8|M0)               r103.0<1>:f   r89.0<1;0>:f      r71.0<1;0>:f      r2.4<0>:f        {Compacted,F@4}
L9672:
        join (8|M0)                          L9688
L9688:
        mul (8|M0)               r7.0<1>:f     r23.0<1;1,0>:f    -1.442695e+00:f               {$6.dst}
        mul (8|M0)               r8.0<1>:f     r24.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r9.0<1>:f     r25.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r10.0<1>:f    r26.0<1;1,0>:f    -1.442695e+00:f
        math.exp (8|M0)          r11.0<1>:f    r7.0<1;1,0>:f                    {@4,$13}
        math.exp (8|M0)          r12.0<1>:f    r8.0<1;1,0>:f                    {@3,$14}
(W)     shl (1|M0)               r27.7<1>:d    r27.2<0;1,0>:d    3:w
        math.exp (8|M0)          r13.0<1>:f    r9.0<1;1,0>:f                    {@2,$15}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        math.exp (8|M0)          r14.0<1>:f    r10.0<1;1,0>:f                   {@2,$0}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.0:f               {Compacted,$14.dst}
(W)     shl (1|M0)               r27.2<1>:d    r2.1<0;1,0>:d     3:w
        add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.0:f               {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,I@1}
(W)     math.inv (1|M0)          r2.1<1>:f     r27.4<0;1,0>:f                   {$1}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@4,$2}
        math.inv (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                   {@3,$3}
        mul (8|M0)               acc0.0<1>:f   r92.0<1;1,0>:f    r2.1<0;1,0>:f    {Compacted,$1.dst}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@3,$4}
        mul (8|M0)               acc1.0<1>:f   r93.0<1;1,0>:f    r2.1<0;1,0>:f    {Compacted}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$6}
        mul (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:f    r2.1<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r103.0<1;1,0>:f   r2.1<0;1,0>:f    {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               r88.0<1>:f    acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               r87.0<1>:f    acc1.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r86.0<1>:f    acc2.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r85.0<1>:f    acc3.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$6.dst}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r88.0<1;1,0>:f  (abs)r87.0<1;1,0>:f {Compacted,F@3}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r86.0<1;1,0>:f  (abs)r85.0<1;1,0>:f {Compacted,F@2}
(W)     mov (8|M0)               r9.0<1>:f     -inf:f                               {Compacted}
        sel (8|M0)    (ge)f0.0   r9.0<1>:f     acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
(W)     add (1|M0)               r27.5<1>:d    r2.2<0;1,0>:d     r27.1<0;1,0>:d
(W)     mov (4|M0)               r10.0<1>:ud   r9.4<1;1,0>:ud                   {F@1}
(W)     add (1|M0)               r27.6<1>:d    r27.7<0;1,0>:d    r27.0<0;1,0>:d
(W)     sel (4|M0)    (ge)f0.0   r15.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {I@2}
(W)     mov (2|M0)               r16.0<1>:ud   r15.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r17.0<1>:f    r15.0<1;1,0>:f    r16.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r27.3<1>:f    r17.0<0;1,0>:f    r17.1<0;1,0>:f   {F@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:f     r27.3<0;1,0>:f    0.0:f               {F@1}
(~f0.1) goto (8|M0)                          L10280                  L10280
L10232:
(W)     math.inv (1|M0)          r2.1<1>:f     r27.3<0;1,0>:f                   {$7}
(W)     mul (1|M0)               r27.1<1>:f    r2.1<0;1,0>:f     32767.0:f               {$7.dst}
        goto (8|M0)                          L10280                  L10304
L10280:
        join (8|M0)                          L10304
L10296:
(W)     mov (1|M0)               r27.1<1>:f    0.0:f                               {Compacted}
L10304:
        join (8|M0)                          L10320
L10320:
        cmp (8|M0)    (eq)f0.0   null<1>:w     r41.0<1;1,0>:w    0:w
(~f0.0) goto (8|M0)                          L10464                  L10464
L10352:
(W)     mul (1|M0)               acc0.0<1>:d   r27.6<0;1,0>:d    r2.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r4.0<1>:d     r27.6<0;1,0>:d    r2.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.1<1>:d     r4.0<0;1,0>:d     r27.5<0;1,0>:d   {A@2}
        sync.allrd                           ($8,$10,$12)
(W)     mul (1|M0)               r3.0<1>:f     r27.3<0;1,0>:f    3.051851e-05:f               {$5.src}
(W)     shl (1|M0)               r5.0<1>:ud    r2.1<0;1,0>:d     2:w               {I@1}
(W)     send.ugm (1|M0)          null     r5      r3:1    a0.0        0x22008504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L10464:
        join (8|M0)                          L10480
L10480:
(W)     shr (1|M0)               r15.1<1>:ud   r27.5<0;1,0>:ud   3:w
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r27.4<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r15.0<1>:d    r2.0<0;1,0>:d     r27.2<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r15.1<0;1,0>:d    r27.4<0;1,0>:uw  {I@3}
        mul (8|M0)               acc2.0<1>:f   r88.0<1;1,0>:f    r27.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r87.0<1;1,0>:f    r27.1<0;1,0>:f   {Compacted}
        mul (8|M0)               r5.0<1>:f     r86.0<1;1,0>:f    r27.1<0;1,0>:f   {Compacted,$9.src}
        mul (8|M0)               r6.0<1>:f     r85.0<1;1,0>:f    r27.1<0;1,0>:f   {Compacted}
(W)     mach (1|M0)              r16.0<1>:d    r15.1<0;1,0>:d    r27.2<0;1,0>:d
        rnde (8|M0)              r7.0<1>:f     acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r9.0<1>:f     acc3.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r11.0<1>:f    r5.0<1;1,0>:f                    {Compacted,F@4}
        rnde (8|M0)              r13.0<1>:f    r6.0<1;1,0>:f                    {Compacted,F@4}
        sync.allrd                           ($5,$8,$10,$12)
(W)     add3 (1|M0)              r3.0<1>:d     r16.0<0;0>:d      r27.7<0;0>:d      r27.0<0>:d       {I@1}
(W)     shl (1|M0)               r4.0<1>:d     r27.5<0;1,0>:d    3:w               {Compacted}
        mov (8|M0)               r8.0<1>:d     r7.0<1;1,0>:f                    {Compacted,F@4}
        mov (8|M0)               r12.0<1>:d    r11.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r14.0<1>:d    r13.0<1;1,0>:f                   {Compacted,F@1}
(W)     shl (1|M0)               r7.0<1>:d     r3.0<0;1,0>:d     7:w               {Compacted,I@5}
(W)     and (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     56:w               {Compacted,I@5}
        mov (8|M0)               r10.0<1>:d    r9.0<1;1,0>:f                    {Compacted}
        shr (8|M0)               r17.0<1>:ud   r12.0<1;1,0>:ud   8:w               {I@5}
        shr (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   8:w               {I@5}
(W)     add3 (1|M0)              r9.0<1>:d     r15.0<0;0>:d      r7.0<0;0>:d       r5.0<0>:d        {I@4}
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        shr (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:ud    8:w
        shr (8|M0)               r13.0<1>:ud   r10.0<1;1,0>:ud   8:w               {I@6}
        mov (8|M0)               r16.0<4>:b    r17.0<1;1,0>:d                   {I@6}
        mov (8|M0)               r3.0<4>:b     r18.0<1;1,0>:d                   {I@6}
        mov (8|M0)               r7.0<4>:b     r12.0<1;1,0>:d
(W)     shl (1|M0)               r6.0<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@7}
        mov (8|M0)               r9.0<4>:b     r14.0<1;1,0>:d
(W)     mov (8|M0)               r127.0<1>:f   r40.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r5.0<4>:b     r8.0<1;1,0>:d
        mov (8|M0)               r19.0<4>:b    r11.0<1;1,0>:d                   {I@7}
(W)     mov (1|M0)               r2.0<1>:f     r6.0<0;1,0>:f                    {Compacted,I@4}
(W)     add (1|M0)               r4.0<1>:d     r6.0<0;1,0>:d     256:w               {Compacted}
        mov (8|M0)               r5.1<4>:b     r10.0<1;1,0>:d
        mov (8|M0)               r19.1<4>:b    r13.0<1;1,0>:d
        mov (8|M0)               r5.2<4>:b     r7.0<4;1,0>:b
        mov (8|M0)               r19.2<4>:b    r16.0<4;1,0>:b
        mov (8|M0)               r5.3<4>:b     r9.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r19.3<4>:b    r3.0<4;1,0>:b
(W)     send.ugm (1|M0)          null     r2      r19:1   a0.0        0x2200B704           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r4      r5:1    a0.0        0x2200B704           {ExBSO,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L11064:
(W)     mov (16|M0)              null<1>:ud    0xA5A0347:ud
(W)     mov (16|M0)              null<1>:ud    0xDB1232F7:ud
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
