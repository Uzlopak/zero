L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r18.0<1>:ud   r0.0<1;1,0>:ud
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r20.0<1>:d    r18.1<0;1,0>:d                   {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r20.2<1>:d    r20.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               r20.1<1>:d    r18.6<0;1,0>:d
(W)     mov (1|M0)               r2.0<1>:ud    r20.2<0;1,0>:d                   {I@2}
(W)     shl (1|M0)               r20.4<1>:d    r20.1<0;1,0>:d    3:w               {I@2}
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r20.3<1>:d    r4.0<0;1,0>:d                    {$1.dst}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r20.4<0;1,0>:ud   r20.3<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L6760                  L6760
L272:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.4<0;1,0>:d     0:w
        mov (8|M0)               r4.0<1>:w     0x76543210:v
        mov (8|M0)               r21.0<1>:d    r4.0<1;1,0>:w                    {I@1}
(~f1.0) goto (8|M0)                          L368                  L368
L336:
        mov (8|M0)               r22.0<1>:d    -1:w
        goto (8|M0)                          L368                  L832
L368:
        join (8|M0)                          L832
L384:
        add (8|M0)               r4.0<1>:d     r20.4<0;1,0>:d    r21.0<1;1,0>:d   {Compacted,I@5}
(W)     add (1|M0)               r2.1<1>:d     r20.3<0;1,0>:d    -1:w
(W)     mul (1|M0)               acc0.0<1>:d   r20.0<0;1,0>:d    r2.6<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r20.0<0;1,0>:d    r2.3<0;1,0>:d    {Compacted}
        sel (8|M0)    (lt)f0.0   r5.0<1>:ud    r4.0<1;1,0>:ud    r2.1<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.0<1;1,0>:d    {I@2}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w
        send.ugm (8|M0)          r6       r5      null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r3.2<1>:f     r2.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r7.1<1>:f     r3.2<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r8.0<1>:f     r6.0<1;1,0>:ud                   {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r4.0<1>:f     r7.1<0;0>:f       r10.0<0;0>:f      r7.1<0>:f        {F@2}
(W)     mov (1|M0)               r3.3<1>:ud    r3.2<0;1,0>:f
        mov (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r9.0<1>:f     r8.0<1;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r2.4<0;1,0>:d     -r3.3<0;1,0>:d   {I@2}
        add (8|M0)               r11.0<1>:d    r6.0<1;1,0>:d     -r11.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   r9.0<1;1,0>:f                    {F@1}
(W)     mov (1|M0)               r2.0<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r5.0<1>:f     r11.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r8.0<1;0>:f       r13.0<1;0>:f      -r3.2<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r5.0<1;0>:f       r13.0<1;0>:f      -r2.0<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mul (8|M0)               r17.0<1>:f    r4.0<0;1,0>:f     acc0.0<1;1,0>:f
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r19.0<1>:ud   r17.0<1;1,0>:f                   {A@1}
        add (8|M0)               r10.0<1>:d    r19.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    r2.8<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r10.0<1>:d    r10.0<1;1,0>:d    r2.4<0;1,0>:d    {Compacted}
        add (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     -r10.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f1.0   r7.0<1>:ud    r10.0<1;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
        add3 (8|M0)              r22.0<1>:d    r19.0<1;0>:d      r12.0<1;0>:d      -r7.0<1>:d       {I@1}
L832:
        join (8|M0)                          L6760
L848:
(W)     shr (1|M0)               r20.5<1>:ud   r2.2<0;1,0>:ud    5:w
(W)     mov (1|M0)               r20.6<1>:d    r18.8<0;1,0>:ub
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r20.5<0;1,0>:ud   r20.6<0;1,0>:ud  {I@1}
(~f0.1) goto (8|M0)                          L6760                  L6760
L912:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    r20.2<0;1,0>:d
        shr (8|M0)               r12.0<1>:ud   r22.0<1;1,0>:ud   3:w
        shl (8|M0)               r9.0<1>:d     r22.0<1;1,0>:d    3:w               {Compacted}
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@3,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     56:w               {Compacted,I@1}
        shr (8|M0)               r23.0<1>:ud   r21.0<1;1,0>:ud   1:w
        shl (8|M0)               r25.0<1>:d    r21.0<1;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r20.5<0;1,0>:d    9:w               {Compacted,$4.src}
        and (8|M0)    (eq)f0.1   null<1>:d     r21.0<1;1,0>:d    1:w
        add (8|M0)               r24.0<1>:d    r23.0<1;1,0>:d    4:w               {Compacted,I@4}
        or (8|M0)                r25.0<1>:d    r2.0<0;1,0>:d     r25.0<1;1,0>:d   {Compacted,I@3}
(W)     shr (1|M0)               r3.2<1>:ud    r4.0<0;1,0>:ud    3:w               {$4.dst}
(W)     add (1|M0)               r5.0<1>:d     r3.2<0;1,0>:d     r20.1<0;1,0>:d   {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r20.10<0;1,0>:uw {Compacted,I@1}
(W)     mach (1|M0)              r6.0<1>:d     r5.0<0;1,0>:d     r20.5<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r20.10<0;1,0>:uw
(W)     mach (1|M0)              r7.0<1>:d     r2.3<0;1,0>:d     r20.5<0;1,0>:d
(W)     mul (8|M0)               acc0.0<1>:d   r12.0<1;1,0>:d    r20.10<0;1,0>:uw {Compacted}
        mach (8|M0)              r12.0<1>:d    r12.0<1;1,0>:d    r20.5<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               r20.7<1>:d    r6.0<0;1,0>:d     544:w               {Compacted,I@5}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    7:w               {Compacted,I@2}
        add3 (8|M0)              r4.0<1>:d     r7.0<0;0>:d       r12.0<1;0>:d      r9.0<1>:d        {I@1}
(W)     shl (4|M0)               r26.4<1>:d    r4.0<1;1,0>:d     2:w               {I@1}
(W)     shl (4|M0)               r47.4<1>:d    r4.4<1;1,0>:d     2:w
L1216:
(W)     shl (1|M0)               r26.0<1>:d    r20.6<0;1,0>:d    9:w               {Compacted}
(W)     mov (1|M0)               a0.4<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:d     r26.0<0;1,0>:d    r26.4<0;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r4.0<1>:uw    r23.0<2;1,0>:uw   0x2:uw              {Compacted,$7.src}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
(W)     send.ugm (1|M0)          r27      r2      null:0  a0.4        0x2210C500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.4]
(W)     mov (1|M0)               a0.4<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r2.0<1>:d     r26.0<0;0>:d      r26.4<0;0>:d      256:w               {$8.src}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0x360:uw              {A@1}
        shl (8|M0)               r6.0<1>:uw    r24.0<2;1,0>:uw   0x2:uw              {Compacted,$6.src}
(W)     send.ugm (1|M0)          r36      r2      null:0  a0.4        0x2210C500           {ExBSO,A@3,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.4]
(W)     mov (1|M0)               a0.4<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:d     r26.0<0;1,0>:d    r26.5<0;1,0>:d   {Compacted,$9.src}
(W)     mul (1|M0)               acc0.0<1>:d   r20.6<0;1,0>:d    r2.6<0;1,0>:uw
(W)     shl (1|M0)               r3.2<1>:d     r20.6<0;1,0>:d    5:w
(W)     send.ugm (1|M0)          r45      r2      null:0  a0.4        0x2210C500           {ExBSO,A@3,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.4]
(W)     mov (1|M0)               a0.4<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r2.0<1>:d     r26.0<0;0>:d      r26.5<0;0>:d      256:w               {$10.src}
(W)     send.ugm (1|M0)          r46      r2      null:0  a0.4        0x2210C500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.4]
(W)     mov (1|M0)               a0.4<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:d     r26.0<0;1,0>:d    r26.6<0;1,0>:d   {Compacted,$11.src}
(W)     send.ugm (1|M0)          r59      r2      null:0  a0.4        0x2210C500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.4]
(W)     mov (1|M0)               a0.4<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r2.0<1>:d     r26.0<0;0>:d      r26.6<0;0>:d      256:w               {$12.src}
(W)     send.ugm (1|M0)          r60      r2      null:0  a0.4        0x2210C500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.4]
(W)     mov (1|M0)               a0.4<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:d     r26.0<0;1,0>:d    r26.7<0;1,0>:d   {Compacted,$13.src}
(W)     send.ugm (1|M0)          r61      r2      null:0  a0.4        0x2210C500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.4]
(W)     mov (1|M0)               a0.4<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r2.0<1>:d     r26.0<0;0>:d      r26.7<0;0>:d      256:w               {$14.src}
(W)     send.ugm (1|M0)          r62      r2      null:0  a0.4        0x2210C500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.4]
(W)     mov (1|M0)               a0.4<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:d     r26.0<0;1,0>:d    r47.4<0;1,0>:d   {Compacted,$15.src}
(W)     send.ugm (1|M0)          r75      r2      null:0  a0.4        0x2210C500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.4]
(W)     mov (1|M0)               a0.4<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r2.0<1>:d     r26.0<0;0>:d      r47.4<0;0>:d      256:w               {$0.src}
(W)     send.ugm (1|M0)          r76      r2      null:0  a0.4        0x2210C500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.4]
(W)     mov (1|M0)               a0.4<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:d     r26.0<0;1,0>:d    r47.5<0;1,0>:d   {Compacted,$1.src}
        mov (8|M0)               r5.0<1>:d     r[a0.0]<1,0>:d                   {$8.dst}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r6.0<1;1,0>:uw    0x360:uw              {A@1}
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r8.0<1>:w     r5.2<4;1,0>:b                    {I@3}
        mov (8|M0)               r10.0<1>:w    r5.3<4;1,0>:b
(f0.1)  sel (8|M0)               r12.0<4>:b    r5.0<4;1,0>:b     r8.0<1;1,0>:w    {I@2}
        mov (8|M0)               r7.0<1>:d     r[a0.0]<1,0>:d
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0x480:uw              {A@1}
        mov (8|M0)               r9.0<1>:w     r7.2<4;1,0>:b                    {I@3}
        mov (8|M0)               r11.0<1>:w    r7.3<4;1,0>:b
(f0.1)  sel (8|M0)               r12.1<4>:b    r7.0<4;1,0>:b     r9.0<1;1,0>:w    {I@2}
        mov (8|M0)               r13.0<1>:d    r[a0.0]<1,0>:d                   {$9.dst}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r6.0<1;1,0>:uw    0x480:uw              {A@1}
(f0.1)  sel (8|M0)               r12.2<4>:b    r5.1<4;1,0>:b     r10.0<1;1,0>:w
(f0.1)  sel (8|M0)               r12.3<4>:b    r7.1<4;1,0>:b     r11.0<1;1,0>:w   {I@6}
        mov (8|M0)               r9.0<1>:w     r13.2<4;1,0>:b                   {I@5}
        mov (8|M0)               r8.0<1>:d     r[a0.0]<1,0>:d
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0x5A0:uw              {A@1}
        mov (8|M0)               r28.0<1>:f    r12.0<1;1,0>:f                   {Compacted,A@5}
(f0.1)  sel (8|M0)               r11.0<4>:b    r13.0<4;1,0>:b    r9.0<1;1,0>:w    {I@4}
        mov (8|M0)               r7.0<1>:w     r13.3<4;1,0>:b
        sync.nop                             null                             {Compacted,$10.dst}
        mov (8|M0)               r12.0<1>:d    r[a0.0]<1,0>:d                   {F@1}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r6.0<1;1,0>:uw    0x5A0:uw              {A@1}
        mov (8|M0)               r5.0<1>:w     r8.2<4;1,0>:b                    {I@7}
        mov (8|M0)               r10.0<1>:w    r8.3<4;1,0>:b
(f0.1)  sel (8|M0)               r11.1<4>:b    r8.0<4;1,0>:b     r5.0<1;1,0>:w    {I@2}
        mov (8|M0)               r9.0<1>:d     r[a0.0]<1,0>:d
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0x5C0:uw              {A@1}
(f0.1)  sel (8|M0)               r11.2<4>:b    r13.1<4;1,0>:b    r7.0<1;1,0>:w
        mov (8|M0)               r5.0<1>:w     r12.2<4;1,0>:b
(f0.1)  sel (8|M0)               r11.3<4>:b    r8.1<4;1,0>:b     r10.0<1;1,0>:w   {I@7}
        mov (8|M0)               r13.0<1>:d    r[a0.0]<1,0>:d                   {$11.dst}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r6.0<1;1,0>:uw    0x5C0:uw              {A@1}
        shl (8|M0)               r4.0<1>:uw    r23.0<2;1,0>:uw   0x2:uw              {Compacted}
        mov (8|M0)               r37.0<1>:f    r11.0<1;1,0>:f                   {Compacted,A@5}
(f0.1)  sel (8|M0)               r11.0<4>:b    r12.0<4;1,0>:b    r5.0<1;1,0>:w    {F@1}
        mov (8|M0)               r5.0<1>:d     r[a0.0]<1,0>:d
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0x760:uw              {A@1}
        mov (8|M0)               r7.0<1>:w     r9.2<4;1,0>:b
        mov (8|M0)               r8.0<1>:w     r12.3<4;1,0>:b
(f0.1)  sel (8|M0)               r11.1<4>:b    r9.0<4;1,0>:b     r7.0<1;1,0>:w    {I@2}
        mov (8|M0)               r6.0<1>:d     r[a0.0]<1,0>:d                   {$12.dst}
        shl (8|M0)               r7.0<1>:uw    r24.0<2;1,0>:uw   0x2:uw              {Compacted}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r7.0<1;1,0>:uw    0x760:uw              {A@1}
(f0.1)  sel (8|M0)               r11.2<4>:b    r12.1<4;1,0>:b    r8.0<1;1,0>:w
        mov (8|M0)               r47.0<1>:b    r13.0<4;1,0>:b
        mov (8|M0)               r48.0<1>:b    r13.1<4;1,0>:b
        mov (8|M0)               r8.0<1>:d     r[a0.0]<1,0>:d
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0x780:uw              {A@1}
        mov (8|M0)               r49.0<1>:b    r13.2<4;1,0>:b
        mov (8|M0)               r50.0<1>:b    r13.3<4;1,0>:b
        mov (8|M0)               r51.0<1>:b    r5.0<4;1,0>:b
        mov (8|M0)               r52.0<1>:b    r5.1<4;1,0>:b
        mov (8|M0)               r53.0<1>:b    r5.2<4;1,0>:b
        mov (8|M0)               r54.0<1>:b    r5.3<4;1,0>:b
        mov (8|M0)               r13.0<1>:d    r[a0.0]<1,0>:d                   {$13.dst}
        mov (8|M0)               r10.0<1>:w    r9.3<4;1,0>:b
(~f0.1) mov (8|M0)               r55.0<1>:b    r49.0<1;1,0>:b                   {I@7}
(~f0.1) mov (8|M0)               r56.0<1>:b    r50.0<1;1,0>:b                   {I@7}
(~f0.1) mov (8|M0)               r57.0<1>:b    r53.0<1;1,0>:b                   {I@6}
(~f0.1) mov (8|M0)               r58.0<1>:b    r54.0<1;1,0>:b                   {I@6}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
(f0.1)  mov (8|M0)               r55.0<1>:b    r47.0<1;1,0>:b
(f0.1)  mov (8|M0)               r56.0<1>:b    r48.0<1;1,0>:b
(f0.1)  mov (8|M0)               r57.0<1>:b    r51.0<1;1,0>:b
(f0.1)  mov (8|M0)               r58.0<1>:b    r52.0<1;1,0>:b
        add (8|M0)               a0.0<1>:uw    r7.0<1;1,0>:uw    0x780:uw              {A@1}
(f0.1)  sel (8|M0)               r11.3<4>:b    r9.1<4;1,0>:b     r10.0<1;1,0>:w   {I@7}
        mov (8|M0)               r5.0<4>:b     r55.0<1;1,0>:b                   {I@6}
        mov (8|M0)               r9.0<1>:w     r6.2<4;1,0>:b
        mov (8|M0)               r5.1<4>:b     r57.0<1;1,0>:b                   {I@6}
        mov (8|M0)               r5.2<4>:b     r56.0<1;1,0>:b
        mov (8|M0)               r5.3<4>:b     r58.0<1;1,0>:b                   {I@7}
(W)     send.ugm (1|M0)          r77      r2      null:0  a0.4        0x2210C500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.4]
        mov (8|M0)               r38.0<1>:f    r5.0<1;1,0>:f                    {Compacted,A@1}
(f0.1)  sel (8|M0)               r5.0<4>:b     r6.0<4;1,0>:b     r9.0<1;1,0>:w    {F@1}
        mov (8|M0)               r9.0<1>:d     r[a0.0]<1,0>:d
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0x7A0:uw              {A@1}
        mov (8|M0)               r12.0<1>:w    r8.3<4;1,0>:b
        mov (8|M0)               r10.0<1>:w    r8.2<4;1,0>:b
        mov (8|M0)               r29.0<1>:f    r11.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r11.0<1>:w    r6.3<4;1,0>:b                    {F@1}
(f0.1)  sel (8|M0)               r5.1<4>:b     r8.0<4;1,0>:b     r10.0<1;1,0>:w   {I@2}
(f0.1)  sel (8|M0)               r5.2<4>:b     r6.1<4;1,0>:b     r11.0<1;1,0>:w   {I@2}
(f0.1)  sel (8|M0)               r5.3<4>:b     r8.1<4;1,0>:b     r12.0<1;1,0>:w
        mov (8|M0)               r12.0<1>:d    r[a0.0]<1,0>:d                   {$14.dst}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r7.0<1;1,0>:uw    0x7A0:uw              {A@1}
        mov (8|M0)               r10.0<1>:w    r13.2<4;1,0>:b
(W)     mov (1|M0)               a0.4<1>:ud    r2.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r30.0<1>:f    r5.0<1;1,0>:f                    {Compacted,I@6}
(f0.1)  sel (8|M0)               r5.0<4>:b     r13.0<4;1,0>:b    r10.0<1;1,0>:w   {A@1}
        mov (8|M0)               r10.0<1>:d    r[a0.0]<1,0>:d
(W)     add3 (1|M0)              r2.0<1>:d     r26.0<0;0>:d      r47.5<0;0>:d      256:w               {$2.src}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0x7C0:uw              {A@1}
(W)     send.ugm (1|M0)          r78      r2      null:0  a0.4        0x2210C500           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.4]
        mov (8|M0)               r6.0<1>:w     r9.2<4;1,0>:b
        mov (8|M0)               r8.0<1>:w     r13.3<4;1,0>:b
(f0.1)  sel (8|M0)               r5.1<4>:b     r9.0<4;1,0>:b     r6.0<1;1,0>:w    {I@2}
(f0.1)  sel (8|M0)               r5.2<4>:b     r13.1<4;1,0>:b    r8.0<1;1,0>:w    {I@2}
        mov (8|M0)               r13.0<1>:d    r[a0.0]<1,0>:d                   {$15.dst}
        mov (8|M0)               r11.0<1>:w    r9.3<4;1,0>:b
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r7.0<1;1,0>:uw    0x7C0:uw              {A@1}
        mov (8|M0)               r6.0<1>:w     r12.2<4;1,0>:b
(f0.1)  sel (8|M0)               r5.3<4>:b     r9.1<4;1,0>:b     r11.0<1;1,0>:w   {I@4}
        shl (8|M0)               r4.0<1>:uw    r23.0<2;1,0>:uw   0x2:uw              {Compacted}
(W)     mov (1|M0)               a0.4<1>:ud    r2.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r39.0<1>:f    r5.0<1;1,0>:f                    {Compacted,I@3}
(f0.1)  sel (8|M0)               r5.0<4>:b     r12.0<4;1,0>:b    r6.0<1;1,0>:w    {F@1}
        mov (8|M0)               r6.0<1>:d     r[a0.0]<1,0>:d
(W)     add (1|M0)               r2.0<1>:d     r26.0<0;1,0>:d    r47.6<0;1,0>:d   {Compacted,$3.src}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0x960:uw              {A@1}
(W)     send.ugm (1|M0)          r91      r2      null:0  a0.4        0x2210C500           {ExBSO,A@3,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.4]
        shl (8|M0)               r7.0<1>:uw    r24.0<2;1,0>:uw   0x2:uw              {Compacted}
        mov (8|M0)               r67.0<1>:b    r6.0<4;1,0>:b
        mov (8|M0)               r68.0<1>:b    r6.1<4;1,0>:b
        mov (8|M0)               r69.0<1>:b    r6.2<4;1,0>:b
        mov (8|M0)               r70.0<1>:b    r6.3<4;1,0>:b
        mov (8|M0)               r6.0<1>:d     r[a0.0]<1,0>:d                   {$0.dst}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r7.0<1;1,0>:uw    0x960:uw              {A@1}
        mov (8|M0)               r8.0<1>:w     r10.2<4;1,0>:b
(W)     mov (1|M0)               a0.4<1>:ud    r2.5<0;1,0>:d                    {A@1}
(f0.1)  sel (8|M0)               r5.1<4>:b     r10.0<4;1,0>:b    r8.0<1;1,0>:w    {I@2}
        mov (8|M0)               r8.0<1>:d     r[a0.0]<1,0>:d
(W)     add3 (1|M0)              r2.0<1>:d     r26.0<0;0>:d      r47.6<0;0>:d      256:w               {$4.src}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0x980:uw              {A@1}
(W)     send.ugm (1|M0)          r92      r2      null:0  a0.4        0x2210C500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.4]
        mov (8|M0)               r63.0<1>:b    r13.0<4;1,0>:b
        mov (8|M0)               r64.0<1>:b    r13.1<4;1,0>:b
        mov (8|M0)               r65.0<1>:b    r13.2<4;1,0>:b
        mov (8|M0)               r66.0<1>:b    r13.3<4;1,0>:b
        mov (8|M0)               r9.0<1>:w     r12.3<4;1,0>:b
        mov (8|M0)               r11.0<1>:w    r10.3<4;1,0>:b
        mov (8|M0)               r13.0<1>:d    r[a0.0]<1,0>:d                   {$1.dst}
(~f0.1) mov (8|M0)               r73.0<1>:b    r69.0<1;1,0>:b
(~f0.1) mov (8|M0)               r74.0<1>:b    r70.0<1;1,0>:b
(~f0.1) mov (8|M0)               r71.0<1>:b    r65.0<1;1,0>:b                   {I@7}
(~f0.1) mov (8|M0)               r72.0<1>:b    r66.0<1;1,0>:b                   {I@7}
(f0.1)  sel (8|M0)               r5.2<4>:b     r12.1<4;1,0>:b    r9.0<1;1,0>:w    {I@7}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
(f0.1)  mov (8|M0)               r73.0<1>:b    r67.0<1;1,0>:b
(f0.1)  mov (8|M0)               r74.0<1>:b    r68.0<1;1,0>:b
(f0.1)  mov (8|M0)               r71.0<1>:b    r63.0<1;1,0>:b
(f0.1)  mov (8|M0)               r72.0<1>:b    r64.0<1;1,0>:b
(f0.1)  sel (8|M0)               r5.3<4>:b     r10.1<4;1,0>:b    r11.0<1;1,0>:w
        add (8|M0)               a0.0<1>:uw    r7.0<1;1,0>:uw    0x980:uw              {A@1}
        mov (8|M0)               r9.0<1>:w     r6.2<4;1,0>:b
        mov (8|M0)               r31.0<1>:f    r5.0<1;1,0>:f                    {Compacted,A@3}
        mov (8|M0)               r5.0<4>:b     r71.0<1;1,0>:b                   {F@1}
        mov (8|M0)               r5.1<4>:b     r73.0<1;1,0>:b
        mov (8|M0)               r5.2<4>:b     r72.0<1;1,0>:b
        mov (8|M0)               r5.3<4>:b     r74.0<1;1,0>:b
(W)     mov (1|M0)               a0.4<1>:ud    r2.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r40.0<1>:f    r5.0<1;1,0>:f                    {Compacted,A@2}
(f0.1)  sel (8|M0)               r5.0<4>:b     r6.0<4;1,0>:b     r9.0<1;1,0>:w    {F@1}
        mov (8|M0)               r9.0<1>:d     r[a0.0]<1,0>:d
(W)     add (1|M0)               r2.0<1>:d     r26.0<0;1,0>:d    r47.7<0;1,0>:d   {Compacted,$8.src}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0x9A0:uw              {A@1}
(W)     send.ugm (1|M0)          r93      r2      null:0  a0.4        0x2210C500           {ExBSO,A@3,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.4]
        mov (8|M0)               r12.0<1>:w    r8.3<4;1,0>:b
        mov (8|M0)               r10.0<1>:w    r8.2<4;1,0>:b
        mov (8|M0)               r11.0<1>:w    r6.3<4;1,0>:b
(f0.1)  sel (8|M0)               r5.1<4>:b     r8.0<4;1,0>:b     r10.0<1;1,0>:w   {I@2}
(f0.1)  sel (8|M0)               r5.2<4>:b     r6.1<4;1,0>:b     r11.0<1;1,0>:w   {I@2}
(f0.1)  sel (8|M0)               r5.3<4>:b     r8.1<4;1,0>:b     r12.0<1;1,0>:w
        mov (8|M0)               r12.0<1>:d    r[a0.0]<1,0>:d                   {$2.dst}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r7.0<1;1,0>:uw    0x9A0:uw              {A@1}
        mov (8|M0)               r10.0<1>:w    r13.2<4;1,0>:b
(W)     mov (1|M0)               a0.4<1>:ud    r2.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r32.0<1>:f    r5.0<1;1,0>:f                    {Compacted,I@6}
(f0.1)  sel (8|M0)               r5.0<4>:b     r13.0<4;1,0>:b    r10.0<1;1,0>:w   {A@1}
        mov (8|M0)               r10.0<1>:d    r[a0.0]<1,0>:d
(W)     add3 (1|M0)              r2.0<1>:d     r26.0<0;0>:d      r47.7<0;0>:d      256:w               {$9.src}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0x9C0:uw              {A@1}
(W)     send.ugm (1|M0)          r94      r2      null:0  a0.4        0x2210C500           {ExBSO,A@3,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.4]
        mov (8|M0)               r6.0<1>:w     r9.2<4;1,0>:b
        mov (8|M0)               r8.0<1>:w     r13.3<4;1,0>:b
(f0.1)  sel (8|M0)               r5.1<4>:b     r9.0<4;1,0>:b     r6.0<1;1,0>:w    {I@2}
(f0.1)  sel (8|M0)               r5.2<4>:b     r13.1<4;1,0>:b    r8.0<1;1,0>:w    {I@2}
        mov (8|M0)               r13.0<1>:d    r[a0.0]<1,0>:d                   {$3.dst}
        mov (8|M0)               r11.0<1>:w    r9.3<4;1,0>:b
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r7.0<1;1,0>:uw    0x9C0:uw              {A@1}
        mov (8|M0)               r6.0<1>:w     r12.2<4;1,0>:b
(f0.1)  sel (8|M0)               r5.3<4>:b     r9.1<4;1,0>:b     r11.0<1;1,0>:w   {I@4}
        shl (8|M0)               r4.0<1>:uw    r23.0<2;1,0>:uw   0x2:uw              {Compacted}
        mov (8|M0)               r41.0<1>:f    r5.0<1;1,0>:f                    {Compacted,I@2}
(f0.1)  sel (8|M0)               r5.0<4>:b     r12.0<4;1,0>:b    r6.0<1;1,0>:w    {F@1}
        mov (8|M0)               r6.0<1>:d     r[a0.0]<1,0>:d
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xB60:uw              {A@1}
        shl (8|M0)               r7.0<1>:uw    r24.0<2;1,0>:uw   0x2:uw              {Compacted}
        mov (8|M0)               r83.0<1>:b    r6.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r84.0<1>:b    r6.1<4;1,0>:b
        mov (8|M0)               r85.0<1>:b    r6.2<4;1,0>:b
        mov (8|M0)               r86.0<1>:b    r6.3<4;1,0>:b
        mov (8|M0)               r6.0<1>:d     r[a0.0]<1,0>:d                   {$4.dst}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r7.0<1;1,0>:uw    0xB60:uw              {A@1}
        mov (8|M0)               r8.0<1>:w     r10.2<4;1,0>:b
        mov (8|M0)               r79.0<1>:b    r13.0<4;1,0>:b
(f0.1)  sel (8|M0)               r5.1<4>:b     r10.0<4;1,0>:b    r8.0<1;1,0>:w    {I@2}
        mov (8|M0)               r8.0<1>:d     r[a0.0]<1,0>:d
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xB80:uw              {A@1}
        mov (8|M0)               r80.0<1>:b    r13.1<4;1,0>:b
        mov (8|M0)               r81.0<1>:b    r13.2<4;1,0>:b
        mov (8|M0)               r82.0<1>:b    r13.3<4;1,0>:b
        mov (8|M0)               r9.0<1>:w     r12.3<4;1,0>:b
        mov (8|M0)               r11.0<1>:w    r10.3<4;1,0>:b
        mov (8|M0)               r13.0<1>:d    r[a0.0]<1,0>:d                   {$8.dst}
(~f0.1) mov (8|M0)               r89.0<1>:b    r85.0<1;1,0>:b
(~f0.1) mov (8|M0)               r90.0<1>:b    r86.0<1;1,0>:b
(~f0.1) mov (8|M0)               r87.0<1>:b    r81.0<1;1,0>:b                   {I@7}
(~f0.1) mov (8|M0)               r88.0<1>:b    r82.0<1;1,0>:b                   {I@7}
(f0.1)  sel (8|M0)               r5.2<4>:b     r12.1<4;1,0>:b    r9.0<1;1,0>:w    {I@7}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
(f0.1)  mov (8|M0)               r89.0<1>:b    r83.0<1;1,0>:b
(f0.1)  mov (8|M0)               r90.0<1>:b    r84.0<1;1,0>:b
(f0.1)  mov (8|M0)               r87.0<1>:b    r79.0<1;1,0>:b
(f0.1)  mov (8|M0)               r88.0<1>:b    r80.0<1;1,0>:b
(f0.1)  sel (8|M0)               r5.3<4>:b     r10.1<4;1,0>:b    r11.0<1;1,0>:w
        add (8|M0)               a0.0<1>:uw    r7.0<1;1,0>:uw    0xB80:uw              {A@1}
        mov (8|M0)               r9.0<1>:w     r6.2<4;1,0>:b
        mov (8|M0)               r33.0<1>:f    r5.0<1;1,0>:f                    {Compacted,A@3}
        mov (8|M0)               r5.0<4>:b     r87.0<1;1,0>:b                   {F@1}
        mov (8|M0)               r5.1<4>:b     r89.0<1;1,0>:b
        mov (8|M0)               r5.2<4>:b     r88.0<1;1,0>:b
        mov (8|M0)               r5.3<4>:b     r90.0<1;1,0>:b
        mov (8|M0)               r12.0<1>:w    r8.3<4;1,0>:b
        mov (8|M0)               r42.0<1>:f    r5.0<1;1,0>:f                    {Compacted,A@2}
(f0.1)  sel (8|M0)               r5.0<4>:b     r6.0<4;1,0>:b     r9.0<1;1,0>:w    {F@1}
        mov (8|M0)               r9.0<1>:d     r[a0.0]<1,0>:d
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xBA0:uw              {A@1}
        mov (8|M0)               r10.0<1>:w    r8.2<4;1,0>:b
        mov (8|M0)               r11.0<1>:w    r6.3<4;1,0>:b
(f0.1)  sel (8|M0)               r5.1<4>:b     r8.0<4;1,0>:b     r10.0<1;1,0>:w   {I@2}
(f0.1)  sel (8|M0)               r5.2<4>:b     r6.1<4;1,0>:b     r11.0<1;1,0>:w   {I@2}
(f0.1)  sel (8|M0)               r5.3<4>:b     r8.1<4;1,0>:b     r12.0<1;1,0>:w
        mov (8|M0)               r12.0<1>:d    r[a0.0]<1,0>:d                   {$9.dst}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r7.0<1;1,0>:uw    0xBA0:uw              {A@1}
        mov (8|M0)               r10.0<1>:w    r13.2<4;1,0>:b
        mov (8|M0)               r34.0<1>:f    r5.0<1;1,0>:f                    {Compacted,I@5}
(f0.1)  sel (8|M0)               r5.0<4>:b     r13.0<4;1,0>:b    r10.0<1;1,0>:w   {A@1}
        mov (8|M0)               r10.0<1>:d    r[a0.0]<1,0>:d
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xBC0:uw              {A@1}
        mov (8|M0)               r6.0<1>:w     r9.2<4;1,0>:b
        mov (8|M0)               r8.0<1>:w     r13.3<4;1,0>:b
(f0.1)  sel (8|M0)               r5.1<4>:b     r9.0<4;1,0>:b     r6.0<1;1,0>:w    {I@2}
(f0.1)  sel (8|M0)               r5.2<4>:b     r13.1<4;1,0>:b    r8.0<1;1,0>:w    {I@2}
        mov (8|M0)               r13.0<1>:d    r[a0.0]<1,0>:d                   {$10.dst}
        mov (8|M0)               r11.0<1>:w    r9.3<4;1,0>:b
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r7.0<1;1,0>:uw    0xBC0:uw              {A@1}
        mov (8|M0)               r6.0<1>:w     r12.2<4;1,0>:b
        mov (8|M0)               r8.0<1>:w     r10.2<4;1,0>:b
(f0.1)  sel (8|M0)               r5.3<4>:b     r9.1<4;1,0>:b     r11.0<1;1,0>:w   {I@5}
        mov (8|M0)               r9.0<1>:w     r12.3<4;1,0>:b
        mov (8|M0)               r11.0<1>:w    r10.3<4;1,0>:b
(W)     mach (1|M0)              r2.0<1>:d     r20.6<0;1,0>:d    r2.3<0;1,0>:d
        mov (8|M0)               r43.0<1>:f    r5.0<1;1,0>:f                    {Compacted,I@4}
(f0.1)  sel (8|M0)               r5.0<4>:b     r12.0<4;1,0>:b    r6.0<1;1,0>:w    {F@1}
(f0.1)  sel (8|M0)               r5.1<4>:b     r10.0<4;1,0>:b    r8.0<1;1,0>:w
        mov (8|M0)               r6.0<1>:d     r[a0.0]<1,0>:d
(f0.1)  sel (8|M0)               r5.2<4>:b     r12.1<4;1,0>:b    r9.0<1;1,0>:w    {I@6}
(f0.1)  sel (8|M0)               r5.3<4>:b     r10.1<4;1,0>:b    r11.0<1;1,0>:w   {I@6}
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r35.0<1>:f    r5.0<1;1,0>:f                    {Compacted,A@2}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r22.0<1;1,0>:d
        mov (8|M0)               r99.0<1>:b    r6.0<4;1,0>:b
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {F@1}
        mov (8|M0)               r100.0<1>:b   r6.1<4;1,0>:b
        mov (8|M0)               r101.0<1>:b   r6.2<4;1,0>:b
        mov (8|M0)               r102.0<1>:b   r6.3<4;1,0>:b
        send.ugm (8|M0)          r6       r5      null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               r95.0<1>:b    r13.0<4;1,0>:b
        mov (8|M0)               r96.0<1>:b    r13.1<4;1,0>:b
        mov (8|M0)               r97.0<1>:b    r13.2<4;1,0>:b
        mov (8|M0)               r98.0<1>:b    r13.3<4;1,0>:b
(W)     add (1|M0)               r20.6<1>:d    r20.6<0;1,0>:d    8:w
(~f0.1) mov (8|M0)               r105.0<1>:b   r101.0<1;1,0>:b
(~f0.1) mov (8|M0)               r106.0<1>:b   r102.0<1;1,0>:b
(~f0.1) mov (8|M0)               r103.0<1>:b   r97.0<1;1,0>:b                   {I@5}
(~f0.1) mov (8|M0)               r104.0<1>:b   r98.0<1;1,0>:b                   {I@5}
(f0.1)  mov (8|M0)               r105.0<1>:b   r99.0<1;1,0>:b
(f0.1)  mov (8|M0)               r106.0<1>:b   r100.0<1;1,0>:b
(f0.1)  mov (8|M0)               r103.0<1>:b   r95.0<1;1,0>:b
(f0.1)  mov (8|M0)               r104.0<1>:b   r96.0<1;1,0>:b
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r20.6<0;1,0>:ud   r20.5<0;1,0>:ud  {I@7}
        mov (8|M0)               r4.0<4>:b     r103.0<1;1,0>:b                  {I@4}
        mov (8|M0)               r4.1<4>:b     r105.0<1;1,0>:b
        mov (8|M0)               r4.2<4>:b     r104.0<1;1,0>:b                  {I@5}
        mov (8|M0)               r4.3<4>:b     r106.0<1;1,0>:b
        add3 (8|M0)              r7.0<1>:d     r3.2<0;0>:d       r25.0<1;0>:d      r20.7<0>:d
(W)     add (1|M0)               r8.0<1>:d     r20.7<0;1,0>:d    r26.0<0;1,0>:d   {Compacted}
        mov (8|M0)               r44.0<1>:f    r4.0<1;1,0>:f                    {Compacted,A@3}
(W)     add3 (1|M0)              r4.0<1>:d     r20.7<0;0>:d      r26.0<0;0>:d      256:w               {F@1}
        sync.nop                             null                             {Compacted,$11.dst}
        send.ugm (8|M0)          null     r7      r6:1    a0.0        0x22000504           {ExBSO,A@3,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r8      r28:8   a0.0        0x2200E704           {ExBSO,A@2,$5} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r4      r37:8   a0.0        0x2200E704           {ExBSO,A@1,$7} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
(f0.0)  goto.b (8|M0)                        L6760                  L1216
L6760:
        join (8|M0)                          L6776
L6776:
(W)     mov (8|M0)               r127.0<1>:f   r18.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6800:
(W)     mov (16|M0)              null<1>:ud    0x8D84E4C:ud
(W)     mov (16|M0)              null<1>:ud    0x4CCB1914:ud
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
