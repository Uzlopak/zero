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
(W)     mov (8|M0)               r18.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r19.1<1>:d    r4.2<0;1,0>:d                    {A@1}
(W)     mov (2|M0)               r2.0<1>:ud    r4.6<1;1,0>:ud                   {$0.dst}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r19.1<0;1,0>:ud   0x4:ud              {AccWrEn,I@2}
(W)     send.ugm (1|M0)          r25      r2      null:0  0x0            0x0210B580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (1|M0)               r19.2<1>:d    r4.3<0;1,0>:d
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$2.dst}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.1<2>:ud    r5.0<0;1,0>:ud    r19.2<0;1,0>:ud  {I@1}
(W)     mov (1|M0)               r19.0<1>:d    r18.1<0;1,0>:d
(W)     send.ugm (1|M0)          r27      r6      null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shl (1|M0)               r19.3<1>:d    r19.0<0;1,0>:d    12:w               {Compacted,I@1}
(W)     add (1|M0)               r7.0<1>:d     r19.3<0;1,0>:d    4096:w               {I@1}
(W)     sel (1|M0)    (lt)f0.0   r19.4<1>:ud   r7.0<0;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (ge)f0.0   null<1>:f     r25.1<0;1,0>:f    1.0:f               {$3.dst}
(~f0.0) goto (8|M0)                          L544                  L544
L512:
(W)     mov (1|M0)               r33.0<1>:d    2139095040:d
        goto (8|M0)                          L544                  L632
L544:
        join (8|M0)                          L632
L560:
(W)     addc (1|M0)              r2.0<1>:ud    r19.1<0;1,0>:ud   0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r6.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r3.0<0;1,0>:ud    r19.2<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          r33      r6      null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
L632:
        join (8|M0)                          L648
L648:
        add (8|M0)               r41.0<1>:d    r19.3<0;1,0>:d    r1.0<1;1,0>:uw
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r41.0<1;1,0>:ud   r19.4<0;1,0>:ud  {I@1}
(f1.0)  goto (8|M0)                          L736                  L736
L696:
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:d    0:w
        goto (8|M0)                          L736                  L2728
L736:
        join (8|M0)                          L2728
L752:
(W)     mov (1|M0)               r19.6<1>:f    r25.3<0;1,0>:f
(W)     mov (1|M0)               r19.5<1>:f    r25.0<0;1,0>:f                   {Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:f     r27.0<0;1,0>:f    0.0:f               {$4.dst}
(W)     mul (1|M0)               r19.7<1>:f    r27.0<0;1,0>:f    0.5:f               {Compacted}
(W)     mov (1|M0)               r25.5<1>:d    r4.0<0;1,0>:d
(W)     mov (1|M0)               r25.6<1>:d    r4.1<0;1,0>:d
(W)     mov (1|M0)               r25.7<1>:f    qnan(0x3FFFFF):f
(W)     mov (1|M0)               r33.1<1>:d    8388607:d                               {$5.dst}
(W)     mov (1|M0)               r27.1<1>:d    1056964608:d
        mov (8|M0)               r49.0<1>:d    0:w
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
(W)     add (1|M0)               r25.4<1>:d    r19.6<0;1,0>:d    1:w               {F@6}
L920:
        shl (8|M0)               r2.0<1>:d     r41.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r41.0<1;1,0>:ud   30:w
        addc (8|M0)              r9.0<1>:ud    r2.0<1;1,0>:ud    r25.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r25.6<0>:ud      {I@1}
        mov (8|M0)               r15.0<2>:d    r9.0<1;1,0>:d
        send.ugm (8|M0)          r51      r15     null:0  0x0            0x04100580           {A@1,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (eq)f0.1   null<1>:f     (abs)r51.0<1;1,0>:f  inf:f            {$6.dst}
(~f0.1) goto (8|M0)                          L1072                  L1072
L1040:
        mov (8|M0)               r52.0<1>:d    2139095040:d
        goto (8|M0)                          L1072                  L2472
L1072:
        join (8|M0)                          L2472
L1088:
        cmp (8|M0)    (eq)f1.1   null<1>:f     r51.0<1;1,0>:f    r27.0<0;1,0>:f
(~f1.1) goto (8|M0)                          L1152                  L1152
L1120:
        mov (8|M0)               r52.0<1>:d    0:w
        goto (8|M0)                          L1152                  L2472
L1152:
        join (8|M0)                          L2472
L1168:
        cmp (8|M0)    (lt)f1.1   null<1>:f     r51.0<1;1,0>:f    0.0:f               {I@4}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf
(f0.0)  sel (8|M0)               r5.6<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw
        and (8|M0)    (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r5.6<1;1,0>:uw   {I@1}
(~f1.1) goto (8|M0)                          L1304                  L1304
L1264:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r27.0<0;1,0>:f    -r51.0<1;1,0>:f  {Compacted}
        cmp (8|M0)    (ge)f1.0   null<1>:f     acc0.0<1;1,0>:f   1.7e+38:f
(f1.0)  goto (8|M0)                          L1304                  L1360
L1304:
        join (8|M0)                          L1360
L1320:
        add (8|M0)               r53.0<1>:f    r27.0<0;1,0>:f    -r51.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r54.0<1>:d    r19.6<0;1,0>:d
        goto (8|M0)                          L1360                  L1416
L1360:
        join (8|M0)                          L1416
L1376:
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    0.5:f               {Compacted}
        mov (8|M0)               r54.0<1>:d    r25.4<0;1,0>:d
        add (8|M0)               r53.0<1>:f    r19.7<0;1,0>:f    -acc0.0<1;1,0>:f
L1416:
        join (8|M0)                          L2472
L1432:
        mov (8|M0)               r2.0<1>:f     (abs)r53.0<1;1,0>:f              {Compacted,F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:f     (abs)r53.0<1;1,0>:f  inf:f            {I@7}
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     -2139095041:d               {F@2}
(~f1.0) cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    0x80FFFFFF:ud              {A@1}
(f1.0)  goto (8|M0)                          L1640                  L1640
L1504:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r53.0<1;0>:ud     r33.1<0;0>:ud     r27.1<0>:ud      // s0&s1|s2
        shr (8|M0)               r9.0<1>:ud    r53.0<1;1,0>:ud   23:w
        cmp (8|M0)    (ne)f0.1   null<1>:f     r2.0<1;1,0>:f     1.0:f               {I@2}
        and (8|M0)               r62.0<1>:d    r53.0<1;1,0>:d    -2147483648:d
        and (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     255:w               {Compacted,I@2}
(f0.1)  sel (8|M0)               r8.0<1>:f     r2.0<1;1,0>:f     0.5:f
        add (8|M0)               r55.0<1>:d    acc0.0<1;1,0>:d   -126:w
        bfn.0xF8 (8|M0)          r62.0<1>:ud   r8.0<1;0>:ud      r25.7<0;0>:ud     r62.0<1>:ud      {A@1} // s0&s1|s2
        goto (8|M0)                          L1640                  L1976
L1640:
        join (8|M0)                          L1976
L1656:
        cmp (8|M0)    (ne)f1.1   null<1>:f     (abs)r53.0<1;1,0>:f  inf:f
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     (abs)r53.0<1;1,0>:f  (abs)r53.0<1;1,0>:f
(f1.1)  cmp (8|M0)    (ne)f1.1   null<1>:f     r53.0<1;1,0>:f    0.0:f
(f1.1)  goto (8|M0)                          L1768                  L1768
L1720:
        sel (8|M0)    (ne)f0.0   r62.0<1>:f    r53.0<1;1,0>:f    0.0:f               {I@4}
        mov (8|M0)               r55.0<1>:d    0:w
        goto (8|M0)                          L1768                  L1976
L1768:
        join (8|M0)                          L1976
L1784:
        and (8|M0)               r2.0<1>:d     r53.0<1;1,0>:d    8388607:d
        shr (8|M0)               r14.0<1>:ud   r53.0<1;1,0>:ud   23:w
        lzd (8|M0)               r8.0<1>:ud    r2.0<1;1,0>:ud                   {I@2}
        and (8|M0)               r12.0<1>:d    r53.0<1;1,0>:d    -2147483648:d
        add (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     24:w               {Compacted,I@2}
        and (8|M0)               acc2.0<1>:d   r14.0<1;1,0>:d    255:w               {Compacted}
        and (8|M0)               acc0.0<1>:d   acc0.0<1;1,0>:d   31:w
        add3 (8|M0)              r55.0<1>:d    acc2.0<1;0>:d     -r8.0<1;0>:d      -117:w
        shl (8|M0)               r9.0<1>:d     r53.0<1;1,0>:d    acc0.0<1;1,0>:d
        bfn.0xF8 (8|M0)          r10.0<1>:ud   r9.0<1;0>:ud      r33.1<0;0>:ud     r27.1<0>:ud      {I@1} // s0&s1|s2
        cmp (8|M0)    (ne)f1.1   null<1>:f     r10.0<1;1,0>:f    1.0:f               {I@1}
(f1.1)  sel (8|M0)               r11.0<1>:f    r10.0<1;1,0>:f    0.5:f
        bfn.0xF8 (8|M0)          r62.0<1>:ud   r11.0<1;0>:ud     r25.7<0;0>:ud     r12.0<1>:ud      {F@1} // s0&s1|s2
L1976:
        join (8|M0)                          L2472
L1992:
        add (8|M0)               r56.0<1>:d    r55.0<1;1,0>:d    r54.0<1;1,0>:d   {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:d     r56.0<1;1,0>:d    10:w               {I@1}
(~f1.0) goto (8|M0)                          L2064                  L2064
L2032:
        mov (8|M0)               r52.0<1>:d    2139095040:d
        goto (8|M0)                          L2064                  L2472
L2064:
        join (8|M0)                          L2472
L2080:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r56.0<1;1,0>:d    -149:w
(~f0.1) goto (8|M0)                          L2144                  L2144
L2112:
        mov (8|M0)               r52.0<1>:d    0:w
        goto (8|M0)                          L2144                  L2472
L2144:
        join (8|M0)                          L2472
L2160:
        cmp (8|M0)    (lt)f0.1   null<1>:d     r56.0<1;1,0>:d    -124:w
(W)     mov (1|M0)               r7.0<1>:hf    7.390976e-06:hf
(W)     mov (1|M0)               r3.0<1>:f     0x1800000:f                               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r62.0<1;1,0>:f    r19.5<0;1,0>:f   {Compacted}
(f0.1)  sel (8|M0)               r8.0<2>:b     r7.0<0;1,0>:w     0:w               {F@3}
(f0.1)  sel (8|M0)               acc1.0<1>:f   r3.0<0;1,0>:f     1.0:f               {F@2}
        add (8|M0)               r9.0<1>:d     r8.0<2;1,0>:ub    r56.0<1;1,0>:d   {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:d     r9.0<1;1,0>:d     -124:w               {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:d     r9.0<1;1,0>:d     127:w
(f1.1)  sel (8|M0)               r12.0<2>:b    r7.0<0;1,0>:w     0:w
(f1.1)  sel (8|M0)               acc2.0<1>:f   r3.0<0;1,0>:f     1.0:f
(~f1.0) sel (8|M0)               r13.0<1>:d    r12.0<2;1,0>:ub   -127:w               {I@1}
(~f1.0) sel (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   0x7F000000:f
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@1}
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    23:w               {Compacted,I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:d     r13.0<1;1,0>:d    -124:w               {F@2}
        cmp (8|M0)    (gt)f1.0   null<1>:d     r13.0<1;1,0>:d    127:w               {F@1}
        add (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    1065353216:d               {I@3}
(~f1.1) sel (8|M0)               r15.0<1>:f    r14.0<1;1,0>:f    0x1800000:f               {I@1}
(f1.0)  mov (8|M0)               r15.0<1>:f    0x7F000000:f
        mul (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,F@1}
        mul (8|M0)               r52.0<1>:f    acc2.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,F@1}
L2472:
        join (8|M0)                          L2728
L2488:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r52.0<1;1,0>:ud   r33.0<0;1,0>:ud  {F@1}
(f0.1)  goto (8|M0)                          L2616                  L2616
L2520:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r52.0<1;1,0>:ud   0x7F800000:ud
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:d     r52.0<1;1,0>:d    r33.0<0;1,0>:d
(f0.1)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    acc0.0<1;1,0>:d
        goto (8|M0)                          L2616                  L2672
L2616:
        join (8|M0)                          L2672
L2632:
        mul (8|M0)               r2.0<1>:f     r52.0<1;1,0>:f    -1.442695e+00:f               {I@4}
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {@1,$7}
        add (8|M0)               r45.0<1>:f    r45.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$7.dst}
L2672:
        join (8|M0)                          L2728
L2688:
        add (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    128:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r41.0<1;1,0>:ud   r19.4<0;1,0>:ud  {I@1}
(f1.1)  goto.b (8|M0)                        L2728                  L920
L2728:
        join (8|M0)                          L2744
L2744:
(W)     mov (8|M0)               r2.0<1>:d     0:w
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r6.0<1>:w     0x76543210:v                               {$4.src}
        mov (8|M0)               r2.0<1>:f     r49.0<1;1,0>:f                   {Compacted,I@2}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r6.0<1;1,0>:w     0:w               {I@1}
(W)     add (4|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r2.4<1;1,0>:d    {F@1}
(W)     mov (4|M0)               r58.0<1>:f    r45.0<1;1,0>:f
(W)     add (2|M0)               r5.0<1>:d     r3.0<1;1,0>:d     r3.2<1;1,0>:d    {Compacted,I@1}
(W)     mov (4|M0)               r27.4<1>:f    r45.4<1;1,0>:f                   {$4.dst}
(W)     add (1|M0)               r57.0<1>:d    r5.0<0;1,0>:d     r5.1<0;1,0>:d    {Compacted,I@1}
(~f1.0) goto (8|M0)                          L3048                  L3048
L2888:
(W)     add (1|M0)               r2.0<1>:f     r58.0<0;1,0>:f    r58.1<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r3.0<1>:f     r58.2<0;1,0>:f    r58.3<0;1,0>:f
(W)     add (1|M0)               r6.0<1>:f     r27.4<0;1,0>:f    r27.5<0;1,0>:f   {F@3}
(W)     add (1|M0)               r7.0<1>:f     r27.6<0;1,0>:f    r27.7<0;1,0>:f
(W)     shl (1|M0)               r10.0<1>:d    r18.8<0;1,0>:ub   2:w
(W)     add (1|M0)               r5.0<1>:f     r2.0<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,A@3}
(W)     add (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@2}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:ud                  {I@1}
(W)     add (1|M0)               r12.0<1>:d    r10.0<0;1,0>:d    64:w               {Compacted}
(W)     add (1|M0)               r9.0<1>:f     r5.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     send.slm (1|M0)          null     r11     r9:1    0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          null     r12     r57:1   0x0            0x02008504           {$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
L3048:
        join (8|M0)                          L3064
L3064:
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$10} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$10.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w
(~f0.1) goto (8|M0)                          L3776                  L3776
L3184:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw
(W)     mov (1|M0)               r6.0<1>:ud    0x40:uw
        sync.nop                             null                             {Compacted,$11.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x20:uw
(W)     send.slm (1|M0)          r10      r6      null:0  0x0            0x0210C500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x8t.a32
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.slm (1|M0)          r11      r7      null:0  0x0            0x0210C500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r14.0<1>:ud   0x60:uw
(W)     shl (1|M0)               r23.0<1>:d    r19.0<0;1,0>:d    1:w               {Compacted}
(W)     send.slm (1|M0)          r17      r14     null:0  0x0            0x0210C500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,$12.dst}
(W)     add (1|M0)               r9.0<1>:f     r3.2<0;1,0>:f     r3.3<0;1,0>:f
(W)     add (1|M0)               r8.0<1>:f     r5.0<0;1,0>:f     0.0:f               {Compacted,F@2}
(W)     add (1|M0)               r13.0<1>:f    r3.4<0;1,0>:f     r3.5<0;1,0>:f
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r12.0<1>:f    r8.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r16.0<1>:f    r3.6<0;1,0>:f     r3.7<0;1,0>:f
(W)     add (1|M0)               r15.0<1>:f    r12.0<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r20.0<1>:d    r10.2<0;1,0>:d    r10.3<0;1,0>:d   {$13.dst}
(W)     add (1|M0)               r22.0<1>:f    r11.0<0;1,0>:f    r11.1<0;1,0>:f   {Compacted,$14.dst}
(W)     add (1|M0)               r21.0<1>:f    r15.0<0;1,0>:f    r16.0<0;1,0>:f   {Compacted,F@2}
(W)     shl (1|M0)               r31.0<1>:d    r23.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     add (1|M0)               r26.0<1>:d    r10.4<0;1,0>:d    r10.5<0;1,0>:d
(W)     add (1|M0)               r28.0<1>:d    r10.6<0;1,0>:d    r10.7<0;1,0>:d
(W)     add (1|M0)               r30.0<1>:f    r11.2<0;1,0>:f    r11.3<0;1,0>:f
(W)     add3 (1|M0)              r24.0<1>:d    r10.0<0;0>:d      r10.1<0;0>:d      r20.0<0>:d       {I@4}
(W)     add (1|M0)               r29.0<1>:f    r21.0<0;1,0>:f    r22.0<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r37.0<1>:f    r11.4<0;1,0>:f    r11.5<0;1,0>:f
(W)     add (1|M0)               r34.0<1>:d    r17.0<0;1,0>:d    r17.1<0;1,0>:d   {Compacted,$15.dst}
(W)     add (1|M0)               r36.0<1>:d    r17.2<0;1,0>:d    r17.3<0;1,0>:d
(W)     addc (1|M0)              r38.0<1>:ud   r31.0<0;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,I@6}
(W)     add3 (1|M0)              r32.0<1>:d    r24.0<0;0>:d      r26.0<0;0>:d      r28.0<0>:d       {I@4}
(W)     add (1|M0)               r35.0<1>:f    r29.0<0;1,0>:f    r30.0<0;1,0>:f   {Compacted,F@2}
(W)     shr (1|M0)               r46.0<1>:ud   r23.0<0;1,0>:ud   30:w
(W)     add (1|M0)               r43.0<1>:f    r11.6<0;1,0>:f    r11.7<0;1,0>:f
(W)     add (1|M0)               r42.0<1>:d    r17.4<0;1,0>:d    r17.5<0;1,0>:d
(W)     add (1|M0)               r44.0<1>:d    r17.6<0;1,0>:d    r17.7<0;1,0>:d
(W)     mov (1|M0)               r47.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r39.0<1>:d    r32.0<0;0>:d      r34.0<0;0>:d      r36.0<0>:d       {I@5}
(W)     add (1|M0)               r40.0<1>:f    r35.0<0;1,0>:f    r37.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (1|M0)               r50.0<2>:f    r38.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r50.1<2>:ud   r47.0<0;0>:ud     r46.0<0;0>:ud     r4.5<0>:ud       {I@2}
(W)     add3 (1|M0)              r48.1<1>:d    r39.0<0;0>:d      r42.0<0;0>:d      r44.0<0>:d       {I@2}
(W)     add (1|M0)               r48.0<1>:f    r40.0<0;1,0>:f    r43.0<0;1,0>:f   {Compacted,F@2}
(W)     send.ugm (1|M0)          null     r50     r48:1   0x0            0x02009584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L3776:
        join (8|M0)                          L3792
L3792:
(W)     mov (8|M0)               r127.0<1>:f   r18.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3816:
(W)     mov (16|M0)              null<1>:ud    0xD4422967:ud
(W)     mov (16|M0)              null<1>:ud    0x8B6FC0B2:ud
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
