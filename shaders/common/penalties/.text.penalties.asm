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
(W)     shl (1|M0)               r2.0<1>:d     r25.1<0;1,0>:d    7:w               {Compacted,A@1}
        mov (8|M0)               r7.0<1>:d     r1.0<1;1,0>:uw
(W)     shr (1|M0)               r3.0<1>:ud    r25.1<0;1,0>:ud   25:w               {$1.dst}
        addc (8|M0)              r8.0<1>:ud    r2.0<0;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.7<0;1,0>:d     1:w               {$2.dst}
        add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r3.0<0;1,0>:ud   {I@3}
        addc (8|M0)              r27.0<1>:ud   r8.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        add (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud  r9.0<1;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r25.6<0;1,0>:ud   r5.12<0;1,0>:uw
(W)     mach (1|M0)              r11.0<1>:ud   r25.6<0;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r28.1<1>:d    r11.0<0;1,0>:d                   {I@2}
(W)     mov (1|M0)               r28.0<1>:f    r10.0<0;1,0>:f                   {Compacted,I@2}
(f0.1)  goto (8|M0)                          L3640                  L3640
L488:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r27.0<1;1,0>:ud   r5.6<0;1,0>:ud
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:d     r30.0<1;1,0>:d    0:w
(~f1.0) goto (8|M0)                          L3640                  L4536
L536:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r5.7<0;1,0>:d     0:w
        addc (8|M0)              r29.0<1>:ud   r28.0<0;1,0>:ud   r27.0<1;1,0>:ud  {AccWrEn,Compacted,F@1}
        add3 (8|M0)              r31.0<1>:ud   acc0.0<1;0>:ud    r28.1<0;0>:ud     r30.0<1>:ud      {I@7}
(f0.0)  goto (8|M0)                          L3488                  L3488
// Mode 2 preserves the target projection in original before adjusting finite seen IDs.
L592:
        shl (8|M0)               r2.0<1>:d     r29.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r9.0<1>:ud    r29.0<1;1,0>:ud   30:w
        shl (8|M0)               r10.0<1>:d    r31.0<1;1,0>:d    2:w               {Compacted,I@4}
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r16.0<1>:d    r10.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r2.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r32.1<2>:ud   r7.0<1;0>:ud      r16.0<1;0>:ud     r5.3<0>:ud       {I@2}
        mov (8|M0)               r32.0<2>:d    r3.0<1;1,0>:d
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r44      r32     null:0  0x0            0x04100580           {A@2,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        addc (8|M0)              r12.0<1>:ud   r2.0<1;1,0>:ud    r5.4<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r23.1<2>:ud   r11.0<1;0>:ud     r16.0<1;0>:ud     r5.1<0>:ud       {I@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r23.0<2>:d    r8.0<1;1,0>:d
        add3 (8|M0)              r21.1<2>:ud   r20.0<1;0>:ud     r16.0<1;0>:ud     r5.5<0>:ud       {I@2}
        mov (8|M0)               r21.0<2>:d    r12.0<1;1,0>:d
        send.ugm (8|M0)          null     r21     r44:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
        cmp (8|M0)    (eq)f0.1   null<1>:f     (abs)r44.0<1;1,0>:f  inf:f
(~f0.1) cmp (8|M0)    (ne)f0.1   null<1>:f     (abs)r44.0<1;1,0>:f  (abs)r44.0<1;1,0>:f
        send.ugm (8|M0)          r34      r23     null:0  0x0            0x04100580           {$4} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$4.dst}
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r34.0<1;1,0>:d    0:w               {F@1}
(f0.1)  goto (8|M0)                          L3488                  L4536
L896:
(W)     addc (1|M0)              r2.0<1>:ud    r4.6<0;1,0>:ud    0x8:ud              {AccWrEn}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r44.0<1;1,0>:f    0.0:f
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r3.0<0;1,0>:ud    r4.7<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x0210A580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x3t.a64
(W)     mov (2|M0)               r41.4<1>:ud   r9.1<1;1,0>:ud                   {$5.dst}
(W)     mov (1|M0)               r47.5<1>:f    r9.0<0;1,0>:f                    {Compacted}
(f1.1)  goto (8|M0)                          L1040                  L1040
L1016:
        mul (8|M0)               r35.0<1>:f    r44.0<1;1,0>:f    r47.5<0;1,0>:f   {Compacted,F@1}
        goto (8|M0)                          L1040                  L3352
L1040:
        join (8|M0)                          L3352
L1056:
(W)     shr (1|M0)               r2.0<1>:ud    r47.5<0;1,0>:ud   23:w
        shr (8|M0)               r36.0<1>:ud   r44.0<1;1,0>:ud   23:w
(W)     and (1|M0)               r28.2<1>:d    r2.0<0;1,0>:d     255:w               {Compacted,I@2}
        add (8|M0)               r3.0<1>:d     r36.0<1;1,0>:d    -191:w               {Compacted,I@2}
(W)     add (1|M0)               r4.3<1>:d     r28.2<0;1,0>:d    -191:w               {I@2}
(W)     mov (1|M0)               r28.3<1>:f    1.0:f                               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r4.3<0;1,0>:ud    0xFFFFFF81:ud              {I@1}
(~f0.1) cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<1;1,0>:ud    0xFFFFFF82:ud
(f0.1)  goto (8|M0)                          L1304                  L1304
L1176:
(W)     math.inv (1|M0)          r2.0<1>:f     r47.5<0;1,0>:f                   {$6}
        mul (8|M0)               acc0.0<1>:f   r2.0<0;1,0>:f     r44.0<1;1,0>:f   {Compacted,$6.dst}
(W)     mad (1|M0)               r9.0<1>:f     r28.3<0;0>:f      r2.0<0;0>:f       -r47.5<0>:f      {F@2}
        mad (8|M0)               acc1.0<1>:f   r44.0<1;0>:f      acc0.0<1;0>:f     -r47.5<0>:f
(W)     mad (1|M0)               r12.0<1>:f    r2.0<0;0>:f       r2.0<0;0>:f       r9.0<0>:f        {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r12.0<0>:f       {F@1}
        mad (8|M0)               acc1.0<1>:f   r44.0<1;0>:f      acc0.0<1;0>:f     -r47.5<0>:f
        mad (8|M0)               r35.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r12.0<0>:f
        goto (8|M0)                          L1304                  L3352
L1304:
        join (8|M0)                          L3352
L1320:
(W)     add (1|M0)               r3.0<1>:d     r28.2<0;1,0>:d    -255:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r36.0<1;1,0>:d    -255:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    0xFFFFFF02:ud              {I@2}
(W)     mov (1|M0)               r28.4<1>:f    -0.0:f                               {Compacted}
(~f0.0) cmp (8|M0)    (lt)f0.0   null<1>:ud    r2.0<1;1,0>:ud    0xFFFFFF02:ud              {I@2}
(f0.0)  goto (8|M0)                          L1456                  L1456
L1392:
(W)     mov (1|M0)               r2.0<1>:f     (abs)r47.5<0;1,0>:f              {Compacted,I@2}
        add (8|M0)               r38.0<1>:d    r36.0<1;1,0>:d    -r28.2<0;1,0>:d  {Compacted}
        add (8|M0)               r3.0<1>:d     r44.0<1;1,0>:d    -r2.0<0;1,0>:d   {Compacted,F@1}
        mov (8|M0)               r39.0<1>:d    r47.5<0;1,0>:d
        asr (8|M0)               r37.0<1>:d    r3.0<1;1,0>:d     23:w               {Compacted,I@2}
        goto (8|M0)                          L1456                  L2088
L1456:
        join (8|M0)                          L2088
L1472:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r44.0<1;1,0>:ud   0x7F800000:ud
(f1.0)  goto (8|M0)                          L2088                  L3328
L1504:
(W)     mov (1|M0)               r47.4<1>:f    (abs)r47.5<0;1,0>:f
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r47.4<0;1,0>:ud   0x7F800000:ud              {F@1}
(f0.1)  goto (8|M0)                          L2088                  L3264
L1552:
        cmp (8|M0)    (eq)f0.0   null<1>:d     r36.0<1;1,0>:d    255:w               {Compacted}
(f0.0)  goto (8|M0)                          L2088                  L3176
L1576:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r28.2<0;1,0>:d    255:w
(f1.1)  goto (8|M0)                          L2088                  L3120
L1608:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r47.4<0;1,0>:d    0:w
(f1.0)  goto (8|M0)                          L2088                  L3016
L1640:
        cmp (8|M0)    (eq)f0.1   null<1>:d     r44.0<1;1,0>:d    0:w
(f0.1)  goto (8|M0)                          L2088                  L2976
L1672:
        mul (8|M0)               r2.0<1>:f     r44.0<1;1,0>:f    0x4F800000:f               {Compacted}
(W)     and (1|M0)               r6.6<1>:d     r47.5<0;1,0>:d    2139095040:d
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r44.0<1;1,0>:ud   0x800000:ud
        shr (8|M0)               r3.0<1>:ud    r2.0<1;1,0>:ud    23:w               {F@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r6.6<0;1,0>:d     0:w               {I@3}
(W)     mov (1|M0)               r4.6<1>:hf    -qnan(0x1E0):hf
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     -32:w               {Compacted,I@2}
(f1.1)  mov (8|M0)               r44.0<1>:f    r2.0<1;1,0>:f                    {$3.src}
(f1.1)  sel (8|M0)               r45.0<1>:d    r4.6<0;1,0>:w     0:w               {F@2}
(f1.1)  sel (8|M0)               r40.0<1>:d    r3.0<1;1,0>:d     r36.0<1;1,0>:d   {I@2}
(f0.0)  goto (8|M0)                          L1880                  L1880
L1832:
(W)     mov (2|M0)               r43.4<1>:f    r47.4<1;1,0>:f
(W)     mov (1|M0)               r28.20<2>:b   0:w
        goto (8|M0)                          L1880                  L2000
L1880:
        join (8|M0)                          L2000
L1896:
(W)     mul (1|M0)               r2.0<1>:f     r47.5<0;1,0>:f    0x4F800000:f               {Compacted}
(W)     mov (1|M0)               r28.20<2>:b   32:w
(W)     shr (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    23:w               {F@1}
(W)     mov (1|M0)               r47.4<1>:f    (abs)r2.0<0;1,0>:f               {Compacted}
(W)     and (1|M0)               r4.3<1>:d     r3.0<0;1,0>:d     255:w               {Compacted,I@1}
(W)     mov (1|M0)               r43.5<1>:d    r2.0<0;1,0>:d
(W)     mov (1|M0)               r43.4<1>:f    r47.4<0;1,0>:f                   {F@1}
(W)     add (1|M0)               r28.2<1>:d    r4.3<0;1,0>:d     -32:w               {I@2}
L2000:
        join (8|M0)                          L2088
L2016:
        add (8|M0)               r8.0<1>:d     r44.0<1;1,0>:d    -r43.4<0;1,0>:d  {Compacted,F@1}
(W)     mov (1|M0)               r10.0<1>:d    r28.20<0;1,0>:ub
        asr (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     23:w               {Compacted,I@2}
        add (8|M0)               r38.0<1>:d    r40.0<1;1,0>:d    -r28.2<0;1,0>:d  {Compacted}
        mov (8|M0)               r39.0<1>:d    r43.5<0;1,0>:d
        add3 (8|M0)              r37.0<1>:d    r10.0<0;0>:d      r45.0<1;0>:d      r8.0<1>:d        {I@3}
L2088:
        join (8|M0)                          L2976
L2104:
(W)     mov (1|M0)               r2.0<1>:f     0x807FFFFF:f
(W)     mov (1|M0)               r8.0<1>:f     1.0:f                               {Compacted,I@2}
        add (8|M0)               acc0.0<1>:d   r37.0<1;1,0>:d    126:w               {Compacted}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r39.0<1;0>:ud     r2.0<0;0>:d       r8.0<0>:d        {A@1} // s0&s1|s2
        add (8|M0)               acc2.0<1>:d   -r37.0<1;1,0>:d   -152:w               {Compacted}
        sync.nop                             null                             {Compacted,I@2}
        math.inv (8|M0)          r18.0<1>:f    r12.0<1;1,0>:f                   {$7}
        bfn.0xF8 (8|M0)          r10.0<1>:ud   r44.0<1;0>:ud     r2.0<0;0>:d       r8.0<0>:d        // s0&s1|s2
        and (8|M0)               r22.0<1>:d    acc0.0<1;1,0>:d   acc2.0<1;1,0>:d  {$3.src}
        sync.nop                             null                             {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   r28.3<0;0>:f      r18.0<1;0>:f      -r12.0<1>:f      {I@1}
        mul (8|M0)               acc1.0<1>:f   r18.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:d     r22.0<1;1,0>:d    0:w
        mad (8|M0)               r42.0<1>:f    r18.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r10.0<1;0>:f      acc1.0<1;0>:f     -r12.0<1>:f
        mad (8|M0)               r48.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r42.0<1>:f       {F@2}
        mad (8|M0)               r49.0<1>:f    r10.0<1;0>:f      r48.0<1;0>:f      -r12.0<1>:f      {Compacted,F@1}
(f1.1)  goto (8|M0)                          L2512                  L2512
L2328:
        add (8|M0)               r3.0<1>:d     r38.0<1;1,0>:d    -253:w               {Compacted}
        asr (8|M0)               acc0.0<1>:d   r38.0<1;1,0>:d    31:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   r14.0<1>:ud   r3.0<1;1,0>:ud    0xFFFFFE85:ud              {I@2}
        add (8|M0)               acc2.0<1>:d   acc0.0<1;1,0>:d   248:w
        mad (8|M0)               r2.0<1>:f     r48.0<1;0>:f      r42.0<1;0>:f      r49.0<1>:f       {Compacted,F@1}
        xor (8|M0)               r8.0<1>:d     acc2.0<1;1,0>:d   acc0.0<1;1,0>:d
        bfn.0xD8 (8|M0)          r8.0<1>:ud    r14.0<1;0>:ud     r8.0<1;0>:ud      r38.0<1>:ud      {I@1} // s0&s1|~s0&s2
        asr (8|M0)               r15.0<1>:d    r8.0<1;1,0>:d     1:w               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     -r15.0<1;1,0>:d  {I@1}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    23:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   23:w
        add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,A@1}
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1065353216:d               {I@2}
        mul (8|M0)               r35.0<1>:f    r15.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L2512                  L3352
L2512:
        join (8|M0)                          L2976
L2528:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mad (8|M0)               r50.0<1>:f    r48.0<1;0>:f      r42.0<1;0>:f      r49.0<1>:f       {Compacted,A@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        cmp (8|M0)    (ne)f1.1   null<1>:f     r49.0<1;1,0>:f    0.0:f               {A@1}
        cmp (8|M0)    (ne)f1.0   r2.0<1>:f     r49.0<1;1,0>:f    0.0:f
(W)     mov (1|M0)               r43.0<1>:f    0x800000:f                               {Compacted}
(f1.1)  cmp (8|M0)    (gt)f1.1   null<1>:d     r37.0<1;1,0>:d    -128:w               {F@3}
        mov (8|M0)               r46.0<1>:d    -r2.0<1;1,0>:d                   {F@2}
(f1.1)  goto (8|M0)                          L2736                  L2736
L2656:
        shl (8|M0)               r2.0<1>:d     r37.0<1;1,0>:d    23:w               {Compacted}
        and (8|M0)               r8.0<1>:d     r50.0<1;1,0>:d    -2139095041:d
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2122317824:d               {I@2}
        bfn.0xFE (8|M0)          r9.0<1>:ud    r8.0<1;0>:ud      r46.0<1;0>:ud     r43.0<0>:ud      {A@1} // s0|s1|s2
        mul (8|M0)               r35.0<1>:f    r2.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L2736                  L3352
L2736:
        join (8|M0)                          L2976
L2752:
        and (8|M0)    (eq)f0.0   null<1>:d     r50.0<1;1,0>:d    4194304:d
        and (8|M0)               r8.0<1>:d     r50.0<1;1,0>:d    -2147483648:d
        shl (8|M0)               r9.0<1>:d     r50.0<1;1,0>:d    1:w               {Compacted,F@1}
(W)     mov (1|M0)               r10.0<1>:f    1.469368e-38:f                               {Compacted}
(W)     mov (1|M0)               r14.0<1>:f    0x7FFFFE:f
(f0.0)  sel (8|M0)               r11.0<1>:d    r10.0<0;1,0>:d    12582912:d               {F@2}
        bfn.0xF8 (8|M0)          acc0.0<1>:ud  r9.0<1;0>:ud      r14.0<0;0>:d      r8.0<1>:ud       {A@1} // s0&s1|s2
(W)     mov (1|M0)               r20.0<1>:f    0.25:f                               {Compacted}
        bfn.0xEA (8|M0)          r11.0<1>:ud   r11.0<1;0>:ud     r50.0<1;0>:ud     r28.4<0>:ud      {I@2} // s0|s1&s2
        bfn.0xFE (8|M0)          r18.0<1>:ud   acc0.0<1;0>:ud    r46.0<1;0>:ud     r43.0<0>:ud      // s0|s1|s2
        bfn.0xEA (8|M0)          r22.0<1>:ud   r43.0<0;0>:ud     r50.0<1;0>:ud     r28.4<0>:ud      // s0|s1&s2
        mad (8|M0)               acc0.0<1>:f   r11.0<1;0>:f      r18.0<1;0>:f      r20.0<0>:f       {Compacted,A@1}
(W)     mov (1|M0)               r26.0<1>:f    qnan(0x3FFFFE):f
        mul (8|M0)               r23.0<1>:f    r22.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,I@1}
        add (8|M0)               r21.0<1>:f    acc0.0<1;1,0>:f   -r22.0<1;1,0>:f  {Compacted}
        bfn.0xF8 (8|M0)          r35.0<1>:ud   r23.0<1;0>:ud     r26.0<0;0>:d      r21.0<1>:ud      {A@1} // s0&s1|s2
        goto (8|M0)                          L2976                  L3352
L2976:
        join (8|M0)                          L3016
L2992:
        mul (8|M0)               r35.0<1>:f    r44.0<1;1,0>:f    r47.5<0;1,0>:f   {Compacted,I@3}
        goto (8|M0)                          L3016                  L3352
L3016:
        join (8|M0)                          L3120
L3032:
(W)     mov (1|M0)               r2.0<1>:d     2139095040:d
        cmp (8|M0)    (eq)f1.0   null<1>:d     r44.0<1;1,0>:d    0:w
(W)     bfn.0xEA (1|M0)          r3.0<1>:ud    r2.0<0;0>:d       r47.5<0;0>:ud     r28.4<0>:ud      {I@2} // s0|s1&s2
        mul (8|M0)               acc0.0<1>:f   r3.0<0;1,0>:f     r44.0<1;1,0>:f   {Compacted,I@1}
(f1.0)  sel (8|M0)               r35.0<1>:f    acc0.0<1;1,0>:f   r3.0<0;1,0>:f
        goto (8|M0)                          L3120                  L3352
L3120:
        join (8|M0)                          L3176
L3136:
(W)     and (1|M0)               r2.0<1>:d     r47.5<0;1,0>:d    -2147483648:d
        mul (8|M0)               r35.0<1>:f    r44.0<1;1,0>:f    r2.0<0;1,0>:f    {Compacted,I@1}
        goto (8|M0)                          L3176                  L3352
L3176:
        join (8|M0)                          L3264
L3192:
(W)     and (1|M0)               r4.3<1>:d     r47.5<0;1,0>:d    -2147483648:d
(W)     mov (1|M0)               r6.6<1>:f     qnan(0x3FFFFF):f
        bfn.0xF8 (8|M0)          r7.0<1>:ud    r44.0<1;0>:ud     r6.6<0;0>:d       r4.3<0>:ud       {A@1} // s0&s1|s2
        add (8|M0)               r35.0<1>:f    r7.0<1;1,0>:f     -r47.5<0;1,0>:f  {Compacted,I@1}
        goto (8|M0)                          L3264                  L3352
L3264:
        join (8|M0)                          L3328
L3280:
(W)     add (1|M0)               r2.0<1>:f     r47.5<0;1,0>:f    r47.5<0;1,0>:f
        mov (8|M0)               r35.0<1>:ud   r2.0<0;1,0>:ud                   {F@1}
        goto (8|M0)                          L3328                  L3352
L3328:
        join (8|M0)                          L3352
L3344:
        add (8|M0)               r35.0<1>:f    r44.0<1;1,0>:f    r47.5<0;1,0>:f   {Compacted,I@3}
L3352:
        join (8|M0)                          L3488
// Keep presence, frequency multiplication and subtraction as three rounded FP32 operations.
L3368:
        mov (8|M0)               r3.0<1>:f     r34.0<1;1,0>:ud                  {Compacted}
        add (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    -r41.4<0;1,0>:f  {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r41.5<0;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@2}
        add (8|M0)               r2.0<1>:f     acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        cmp (8|M0)    (eq)f1.0   null<1>:f     (abs)r2.0<1;1,0>:f  inf:f             {F@1}
(~f1.0) cmp (8|M0)    (ne)f1.0   null<1>:f     (abs)r2.0<1;1,0>:f  (abs)r2.0<1;1,0>:f
(f1.0)  mov (8|M0)               r2.0<1>:ud    0x7F800000:ud                              {F@1}
        send.ugm (8|M0)          null     r32     r2:1    0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
        goto (8|M0)                          L3488                  L4536
L3488:
        join (8|M0)                          L3640
// Mode 0 clears the row histogram.
L3504:
        shl (8|M0)               r2.0<1>:d     r29.0<1;1,0>:d    2:w               {Compacted,$8.src}
        shr (8|M0)               r3.0<1>:ud    r29.0<1;1,0>:ud   30:w
        shl (8|M0)               r8.0<1>:d     r31.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r9.0<1>:ud    r2.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r17.0<1>:d    0:w
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r5.1<0>:ud       {I@2}
        mov (8|M0)               r15.0<2>:d    r9.0<1;1,0>:d
        send.ugm (8|M0)          null     r15     r17:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
        goto (8|M0)                          L3640                  L4536
L3640:
        join (8|M0)                          L4536
// Mode 1 sees history through the local verifier row, including its current input.
L3656:
(W)     mov (2|M0)               r2.0<1>:ud    r4.6<1;1,0>:ud                   {$8.src}
(W)     send.ugm (1|M0)          r41      r2      null:0  0x0            0x02108580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r41.0<0;1,0>:ud   r6.1<0;1,0>:ud   {$10.dst}
(f0.1)  goto (8|M0)                          L4536                  L4536
L3720:
(W)     add (1|M0)               r2.0<1>:d     r41.0<0;1,0>:d    -r6.1<0;1,0>:d   {Compacted}
(W)     addc (1|M0)              r47.0<1>:ud   r2.0<0;1,0>:ud    r25.6<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r47.0<0;1,0>:ud   0x1:ud              {AccWrEn,I@2}
(W)     mov (1|M0)               r28.6<1>:ud   r3.0<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r10.0<1>:ud   r4.6<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     add (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:ud    r28.6<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r12.1<2>:ud   r11.0<0;1,0>:ud   r4.7<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x02108580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     subb (1|M0)              r14.0<1>:ud   r7.0<0;1,0>:ud    r13.0<0;1,0>:ud  {AccWrEn,$11.dst}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$9.src}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r14.0<0;1,0>:ud   r7.0<0;1,0>:ud   {I@2}
(W)     add3 (1|M0)              r16.0<1>:ud   -r15.0<0;0>:ud    r9.0<0;0>:ud      0x0:uw              {I@2}
(W&f1.1) cmp (8|M0)   (eq)f1.1   null<1>:d     r16.0<0;1,0>:d    r9.0<0;1,0>:d    {I@1}
(W&~f1.1) cmp (8|M0)  (gt)f1.1   null<1>:ud    r16.0<0;1,0>:ud   r9.0<0;1,0>:ud
(W&~f1.1) sel (1|M0)             r17.0<1>:d    r14.0<0;1,0>:d    0:w
(W&~f1.1) sel (1|M0)             r20.0<1>:d    r16.0<0;1,0>:d    0:w
        addc (8|M0)              r51.0<1>:ud   r17.0<0;1,0>:ud   r27.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r51.0<1;1,0>:ud   r47.0<0;1,0>:ud  {I@1}
        add3 (8|M0)              r52.0<1>:ud   acc0.0<1;0>:ud    r20.0<0;0>:ud     r30.0<1>:ud
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:d     r52.0<1;1,0>:d    r28.6<0;1,0>:d   {I@1}
(~f0.0) cmp (8|M0)    (gt)f0.0   null<1>:ud    r52.0<1;1,0>:ud   r28.6<0;1,0>:ud
(f0.0)  goto (8|M0)                          L4536                  L4536
L4072:
(W)     mov (1|M0)               r28.7<1>:d    r5.0<0;1,0>:d
(W)     mov (1|M0)               r41.1<1>:f    r5.1<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r41.2<1>:d    r4.4<0;1,0>:d
(W)     mov (1|M0)               r41.3<1>:d    r4.5<0;1,0>:d
L4128:
        shl (8|M0)               r2.0<1>:d     r51.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r51.0<1;1,0>:ud   30:w
        shl (8|M0)               r8.0<1>:d     r52.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r9.0<1>:ud    r2.0<1;1,0>:ud    r41.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r41.3<0>:ud      {I@1}
        mov (8|M0)               r15.0<2>:d    r9.0<1;1,0>:d
        send.ugm (8|M0)          r53      r15     null:0  0x0            0x04100580           {A@1,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r53.0<1;1,0>:ud   r5.6<0;1,0>:ud   {$13.dst}
(~f0.0) goto (8|M0)                          L4400                  L4400
L4272:
        addc (8|M0)              r2.0<1>:ud    r28.0<0;1,0>:ud   r53.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r28.1<0;1,0>:ud
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    30:w
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@3}
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r28.7<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r41.1<0>:ud      {A@1}
        mov (8|M0)               r15.0<2>:d    r10.0<1;1,0>:d
        send.ugm (8|M0)          null     r15     null:0  0x0            0x04000588           {A@1,$12} // wr:2+0, rd:0; atomic_iinc.ugm.d32.a64
L4400:
        join (8|M0)                          L4536
L4416:
        addc (8|M0)              r54.0<1>:ud   r51.0<1;1,0>:ud   r6.3<0;1,0>:ud   {AccWrEn,Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r54.0<1;1,0>:ud   r47.0<0;1,0>:ud  {I@1}
        add (8|M0)               r52.0<1>:ud   acc0.0<1;1,0>:ud  r52.0<1;1,0>:ud
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:d     r52.0<1;1,0>:d    r28.6<0;1,0>:d   {I@1}
(~f1.0) cmp (8|M0)    (gt)f1.0   null<1>:ud    r52.0<1;1,0>:ud   r28.6<0;1,0>:ud
(f1.0)  goto (8|M0)                          L4536                  L4536
L4504:
        mov (8|M0)               r51.0<1>:d    r54.0<1;1,0>:d
(W)     jmpi                                 L4128
L4536:
        join (8|M0)                          L4552
L4552:
(W)     mov (8|M0)               r127.0<1>:f   r25.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4576:
(W)     mov (16|M0)              null<1>:ud    0xB690B6D2:ud
(W)     mov (16|M0)              null<1>:ud    0xD435AF9D:ud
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
