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
(W)     mov (8|M0)               r18.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2)
(W)     mov (2|M0)               r2.0<1>:f     r5.0<1;1,0>:f                    {Compacted,A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r18.1<0;1,0>:d    0:w               {I@2}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r3       r2      null:0  0x0            0x02108580           {$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W&f0.0) cmp (8|M0)   (ne)f0.0   null<1>:d     r6.0<0;1,0>:d     0:w
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r3.0<0;1,0>:d     0:w               {$1.dst}
(W&f1.0) sel (1|M0)              r19.2<1>:d    r4.4<0;1,0>:d     r4.6<0;1,0>:d
(W&f1.0) sel (1|M0)              r19.3<1>:d    r4.5<0;1,0>:d     r4.7<0;1,0>:d
(~f0.0) goto (8|M0)                          L1152                  L1152
L456:
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r5.7<0;1,0>:ud    0x1:uw
(f1.1)  goto (8|M0)                          L520                  L520
L488:
(W)     mov (1|M0)               r26.0<1>:d    0:w
        goto (8|M0)                          L520                  L1072
L520:
        join (8|M0)                          L1072
L536:
(W)     mov (1|M0)               r2.0<1>:hf    0x4:hf
(W)     mov (1|M0)               r19.4<1>:d    r5.2<0;1,0>:d
(W&f1.0) sel (1|M0)              r3.0<2>:b     r2.0<0;1,0>:w     2:w               {F@1}
(W)     mov (1|M0)               r19.5<1>:d    r5.3<0;1,0>:d
(W)     mov (1|M0)               r19.7<1>:d    1:w
(W)     mov (1|M0)               r23.0<1>:d    0:w
(W)     mov (1|M0)               r19.6<1>:d    r3.0<0;1,0>:ub                   {I@4}
L648:
(W)     shl (1|M0)               r2.0<1>:d     r23.0<0;1,0>:d    r19.6<0;1,0>:d   {Compacted,I@1}
(W)     shl (1|M0)               r3.1<1>:d     r19.7<0;1,0>:d    2:w
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r8.2<1>:ud    r19.7<0;1,0>:ud   30:w
(W)     addc (1|M0)              r3.0<1>:ud    r2.1<0;1,0>:ud    r19.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     shr (1|M0)               r8.1<1>:ud    r2.0<0;1,0>:ud    30:w
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r3.1<0;1,0>:ud    r19.4<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r12.0<2>:f    r3.0<0;1,0>:f                    {Compacted,I@4}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r12.1<2>:ud   r7.0<0;0>:ud      r8.1<0;0>:ud      r19.3<0>:ud      {I@3}
(W)     mov (1|M0)               r14.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r14.1<2>:ud   r10.0<0;0>:ud     r8.2<0;0>:ud      r19.5<0>:ud      {I@2}
(W)     send.ugm (1|M0)          r9       r12     null:0  0x0            0x02108580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r11      r14     null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r23.1<1>:d    r23.0<0;1,0>:d
        sync.nop                             null                             {Compacted,$4.dst}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r9.0<0;1,0>:d     r11.0<0;1,0>:d   {$3.dst}
(f1.1)  goto (8|M0)                          L928                  L928
L896:
(W)     mov (1|M0)               r26.0<1>:d    r23.1<0;1,0>:d                   {I@3}
        goto (8|M0)                          L928                  L1072
L928:
        join (8|M0)                          L1072
L944:
(W)     add (1|M0)               r26.0<1>:d    r19.7<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r26.0<0;1,0>:ud   r5.7<0;1,0>:ud   {I@1}
(f0.1)  goto (8|M0)                          L1008                  L1008
L984:
(W)     add (1|M0)               r26.0<1>:d    r5.7<0;1,0>:d     -1:w               {Compacted}
        goto (8|M0)                          L1008                  L1072
L1008:
        join (8|M0)                          L1072
L1024:
(W)     mov (1|M0)               r23.0<1>:d    r19.7<0;1,0>:d
(W)     mov (1|M0)               r19.7<1>:d    r26.0<0;1,0>:d                   {I@4}
(W)     jmpi                                 L648
L1072:
        join (8|M0)                          L1152
L1088:
(W)     addc (1|M0)              r2.0<1>:ud    r4.4<0;1,0>:ud    0x24:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r3.0<0;1,0>:ud    r4.5<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          null     r8      r26:1   0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L1152:
        join (8|M0)                          L1168
L1168:
(W)     mov (1|M0)               r23.2<1>:f    r4.2<0;1,0>:f
(W)     mov (1|M0)               r23.3<1>:f    r4.3<0;1,0>:f                    {Compacted}
(W)     addc (1|M0)              r2.0<1>:ud    r23.2<0;1,0>:ud   0xC:ud              {AccWrEn,F@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (1|M0)               r8.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r3.0<0;1,0>:ud    r23.3<0;1,0>:ud  {A@1}
(W)     send.ugm (1|M0)          r7       r8      null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r7.0<0;1,0>:d     0:w               {$6.dst}
(f0.0)  goto (8|M0)                          L10000                  L10000
L1296:
(W)     mov (1|M0)               r2.0<1>:hf    0x4:hf
        mov (8|M0)               r29.0<1>:d    r1.0<1;1,0>:uw
(W&f1.0) sel (1|M0)              r3.0<2>:b     r2.0<0;1,0>:w     2:w               {F@1}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     0:w
(W)     mov (1|M0)               r6.2<1>:uw    r3.0<0;1,0>:ub                   {I@2}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.6<0;1,0>:ud    r29.0<1;1,0>:ud
(W)     shl (1|M0)               r7.0<1>:d     r18.1<0;1,0>:d    r6.2<0;1,0>:uw   {I@2}
(W)     mul (1|M0)               r6.1<1>:d     r18.1<0;1,0>:d    21:w               {Compacted}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:ud    30:w
(W)     addc (1|M0)              r9.0<1>:ud    r7.1<0;1,0>:ud    r19.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     shl (1|M0)               r6.2<1>:d     r6.1<0;1,0>:d     3:w
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r19.3<0>:ud      {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r18.1<0;1,0>:d    r5.12<0;1,0>:uw
(W)     send.ugm (1|M0)          r19      r12     null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mach (1|M0)              r11.0<1>:d    r18.1<0;1,0>:d    r5.6<0;1,0>:d
(W)     shr (1|M0)               r7.0<1>:ud    r6.1<0;1,0>:ud    29:w
(W)     shl (1|M0)               r2.0<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.1<1>:ud    r11.0<0;1,0>:ud   30:w
(W)     addc (1|M0)              r25.0<1>:ud   r2.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                              {I@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r27.0<1>:ud   r6.2<0;1,0>:ud    r5.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r27.7<1>:uw   f1.1<0;1,0>:uw
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r23.4<1>:ud   r3.0<0;0>:ud      r2.1<0;0>:ud      r4.1<0>:ud       {I@4}
(W)     add3 (1|M0)              r23.5<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r5.5<0>:ud       {I@2}
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(W)     mov (1|M0)               r27.6<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw
(W)     addc (1|M0)              r9.0<1>:ud    r23.2<0;1,0>:ud   0x10:ud              {AccWrEn}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x20:uw
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r30.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@4}
(W)     mov (1|M0)               r27.5<1>:uw   f0.0<0;1,0>:uw
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw
        shl (8|M0)               r31.0<1>:d    r29.0<1;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r30.1<2>:ud   r10.0<0;1,0>:ud   r23.3<0;1,0>:ud  {I@4}
(W)     mov (1|M0)               r23.6<1>:f    0x3F317200:f
(W)     mov (1|M0)               r23.7<1>:f    0x35BFBE8E:f
(W)     mov (1|M0)               r25.1<1>:f    -0.5:f                               {Compacted}
(W)     mov (1|M0)               r25.2<1>:f    0x3EAAAA83:f
(W)     mov (1|M0)               r25.3<1>:f    0xBE7FFF78:f
(W)     mov (1|M0)               r25.4<1>:f    0x3E4CE814:f
(W)     mov (1|M0)               r25.5<1>:f    0xBE2ACEE6:f
(W)     mov (1|M0)               r25.6<1>:f    1.400587e-01:f
(W)     mov (1|M0)               r25.7<1>:f    0xBDF9889E:f
(W)     mov (1|M0)               r28.2<1>:f    0xBE0402C8:f
(W)     mov (1|M0)               r26.1<1>:f    0x3E0F335D:f
(W)     mov (1|M0)               r26.2<1>:d    0:w
(W)     mov (1|M0)               r47.0<1>:d    0:w
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r50.0<1>:f    inf:f                               {Compacted}
(W)     mov (1|M0)               r28.0<2>:f    r27.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r28.1<2>:d    r23.5<0;1,0>:d
(W)     mov (1|M0)               r27.3<1>:uw   f1.0<0;1,0>:uw
(W)     mov (1|M0)               r27.4<1>:uw   f1.1<0;1,0>:uw
        add (8|M0)               r32.0<1>:d    r31.0<1;1,0>:d    1024:w               {Compacted,I@7}
        add (8|M0)               r33.0<1>:d    r31.0<1;1,0>:d    512:w               {Compacted}
        add (8|M0)               r35.0<1>:d    r31.0<1;1,0>:d    1536:w               {Compacted}
        add (8|M0)               r36.0<1>:d    r31.0<1;1,0>:d    256:w               {Compacted}
        add (8|M0)               r37.0<1>:d    r31.0<1;1,0>:d    1280:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r19.0<0;1,0>:ud   r5.6<0;1,0>:ud   {$7.dst}
(W)     shl (1|M0)               r6.1<1>:d     r19.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r8.0<1>:ud    r19.0<0;1,0>:ud   30:w
(W)     addc (1|M0)              r9.0<1>:ud    r25.0<0;1,0>:ud   r6.1<0;1,0>:ud   {AccWrEn,I@2}
(f0.1)  sel (8|M0)               r7.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw
(W)     mov (1|M0)               f0.1<1>:uw    r27.7<0;1,0>:uw
        and (8|M0)    (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        add (8|M0)               r38.0<1>:d    r31.0<1;1,0>:d    128:w               {Compacted}
        add (8|M0)               r39.0<1>:d    r31.0<1;1,0>:d    1152:w               {Compacted}
(W)     mov (1|M0)               r27.7<1>:uw   f0.1<0;1,0>:uw
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x10:uw
        add (8|M0)               r40.0<1>:d    r31.0<1;1,0>:d    64:w               {Compacted}
        add (8|M0)               r41.0<1>:d    r31.0<1;1,0>:d    1088:w               {Compacted}
        add (8|M0)               r42.0<1>:d    r31.0<1;1,0>:d    32:w               {Compacted}
        add (8|M0)               r43.0<1>:d    r31.0<1;1,0>:d    1056:w               {Compacted}
        add (8|M0)               r44.0<1>:d    r31.0<1;1,0>:d    16:w               {Compacted}
        add (8|M0)               r45.0<1>:d    r31.0<1;1,0>:d    1040:w               {Compacted}
        or (8|M0)                r46.0<1>:d    r31.0<1;1,0>:d    1024:w               {Compacted}
(W)     mov (1|M0)               r26.14<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r34.0<2>:f    r9.0<0;1,0>:f                    {Compacted}
(W)     add3 (1|M0)              r34.1<2>:ud   r10.0<0;0>:ud     r23.4<0;0>:ud     r8.0<0>:ud
(W)     mov (1|M0)               r27.2<1>:uw   f0.1<0;1,0>:uw
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x2:uw
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x4:uw
L2480:
(W)     mov (1|M0)               f1.1<1>:uw    r27.6<0;1,0>:uw
(W)     add (1|M0)               r26.3<1>:d    r26.2<0;1,0>:d    1:w
(f1.1)  goto (8|M0)                          L2568                  L2568
L2528:
        mov (8|M0)               r51.0<1>:f    -inf:f                               {Compacted,$15.src}
        mov (8|M0)               r52.0<1>:d    -1:w                               {$4.src}
        goto (8|M0)                          L2568                  L3224
L2568:
        join (8|M0)                          L3224
L2584:
        mov (8|M0)               r53.0<1>:d    r29.0<1;1,0>:d
        mov (8|M0)               r54.0<1>:d    -1:w
        mov (8|M0)               r51.0<1>:f    -inf:f                               {Compacted,$15.src}
L2624:
        shl (8|M0)               r2.0<1>:d     r53.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r53.0<1;1,0>:ud   30:w               {$3.src}
        sync.nop                             null                             {Compacted,$10.src}
        addc (8|M0)              r3.0<1>:ud    r25.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r23.4<0;0>:ud     r8.0<1>:ud       {A@3}
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d
        send.ugm (8|M0)          r55      r10     null:0  0x0            0x04100580           {A@1,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (eq)f1.0   null<1>:f     (abs)r55.0<1;1,0>:f  inf:f            {$8.dst}
(~f1.0) cmp (8|M0)    (ne)f1.0   null<1>:f     (abs)r55.0<1;1,0>:f  (abs)r55.0<1;1,0>:f
(~f1.0) goto (8|M0)                          L2832                  L2832
L2800:
        mov (8|M0)               r52.0<1>:d    r54.0<1;1,0>:d                   {$4.src}
        goto (8|M0)                          L2832                  L3128
L2832:
        join (8|M0)                          L3128
L2848:
        cmp (8|M0)    (lt)f1.1   null<1>:f     r55.0<1;1,0>:f    r50.0<0;1,0>:f
(f1.1)  goto (8|M0)                          L2960                  L2960
L2880:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r53.0<1;1,0>:ud   r47.0<0;1,0>:ud  {F@1}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r55.0<1;1,0>:f    r50.0<0;1,0>:f   {I@1}
(f1.1)  goto (8|M0)                          L2960                  L2960
L2928:
        mov (8|M0)               r52.0<1>:d    r54.0<1;1,0>:d                   {$4.src}
        goto (8|M0)                          L2960                  L3128
L2960:
        join (8|M0)                          L3128
L2976:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r55.0<1;1,0>:f    r51.0<1;1,0>:f
(~f1.0) goto (8|M0)                          L3048                  L3048
L3008:
        mov (8|M0)               r51.0<1>:f    r55.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r52.0<1>:d    r53.0<1;1,0>:d                   {$4.src}
        goto (8|M0)                          L3048                  L3128
L3048:
        join (8|M0)                          L3128
L3064:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r53.0<1;1,0>:ud   r54.0<1;1,0>:ud  {F@2}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r55.0<1;1,0>:f    r51.0<1;1,0>:f   {A@1}
(f1.0)  mov (8|M0)               r51.0<1>:f    r55.0<1;1,0>:f
(f1.0)  sel (8|M0)               r52.0<1>:d    r53.0<1;1,0>:d    r54.0<1;1,0>:d   {$4.src}
L3128:
        join (8|M0)                          L3224
L3144:
        add (8|M0)               r56.0<1>:d    r53.0<1;1,0>:d    256:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r56.0<1;1,0>:ud   r5.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L3224                  L3224
L3184:
        mov (8|M0)               r53.0<1>:f    r56.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r54.0<1>:d    r52.0<1;1,0>:d
(W)     jmpi                                 L2624
L3224:
        join (8|M0)                          L10000
L3240:
        sync.nop                             null                             {Compacted,F@2}
        send.slm (8|M0)          null     r31     r51:1   0x0            0x02000504           {$15} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r32     r52:1   0x0            0x02000504           {$4} // wr:1+1, rd:0; store.slm.d32.a32
        sync.allwr                           ($2,$6,$10,$11,$13)
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$12.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               f1.0<1>:uw    r27.5<0;1,0>:uw
(~f1.0) goto (8|M0)                          L3632                  L3632
L3416:
        send.slm (8|M0)          r57      r33     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r59      r31     null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r58      r35     null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($3,$5)
        cmp (8|M0)    (gt)f1.0   null<1>:f     r57.0<1;1,0>:f    r59.0<1;1,0>:f   {A@1}
(f1.0)  goto (8|M0)                          L3584                  L3584
L3512:
        send.slm (8|M0)          r2       r32     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r58.0<1;1,0>:ud   r2.0<1;1,0>:ud   {$12.dst}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r57.0<1;1,0>:f    r59.0<1;1,0>:f   {I@1}
(~f1.1) goto (8|M0)                          L3584                  L3632
L3584:
        join (8|M0)                          L3632
L3600:
        send.slm (8|M0)          null     r31     r57:1   0x0            0x02000504           {$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r32     r58:1   0x0            0x02000504           {$12} // wr:1+1, rd:0; store.slm.d32.a32
L3632:
        join (8|M0)                          L10000
L3648:
        sync.allwr                           ($2,$4,$6,$10,$12,$13)
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$7.src}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$11.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               f1.1<1>:uw    r27.4<0;1,0>:uw
(~f1.1) goto (8|M0)                          L4008                  L4008
L3784:
        send.slm (8|M0)          r60      r36     null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r62      r31     null:0  0x0            0x02100500           {$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r61      r37     null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($1,$13)
        cmp (8|M0)    (gt)f1.1   null<1>:f     r60.0<1;1,0>:f    r62.0<1;1,0>:f   {A@1}
(f1.1)  goto (8|M0)                          L3952                  L3952
L3880:
        send.slm (8|M0)          r2       r32     null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$15.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r61.0<1;1,0>:ud   r2.0<1;1,0>:ud   {$6.dst}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r60.0<1;1,0>:f    r62.0<1;1,0>:f   {I@1}
(~f1.0) goto (8|M0)                          L3952                  L4008
L3952:
        join (8|M0)                          L4008
L3968:
        send.slm (8|M0)          null     r31     r60:1   0x0            0x02000504           {$14} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$6.dst}
        send.slm (8|M0)          null     r32     r61:1   0x0            0x02000504           {$0} // wr:1+1, rd:0; store.slm.d32.a32
L4008:
        join (8|M0)                          L10000
L4024:
        sync.allwr                           ($2,$4,$6,$10,$12,$13)
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$8.src}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$11.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$4} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               f1.0<1>:uw    r27.3<0;1,0>:uw
(~f1.0) goto (8|M0)                          L4376                  L4376
L4160:
        send.slm (8|M0)          r63      r38     null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r65      r31     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r64      r39     null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($3,$7)
        cmp (8|M0)    (gt)f1.0   null<1>:f     r63.0<1;1,0>:f    r65.0<1;1,0>:f   {A@1}
(f1.0)  goto (8|M0)                          L4328                  L4328
L4256:
        send.slm (8|M0)          r2       r32     null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$5.dst}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r64.0<1;1,0>:ud   r2.0<1;1,0>:ud   {$11.dst}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r63.0<1;1,0>:f    r65.0<1;1,0>:f   {I@1}
(~f1.1) goto (8|M0)                          L4328                  L4376
L4328:
        join (8|M0)                          L4376
L4344:
        send.slm (8|M0)          null     r31     r63:1   0x0            0x02000504           {$9} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r32     r64:1   0x0            0x02000504           {$11} // wr:1+1, rd:0; store.slm.d32.a32
L4376:
        join (8|M0)                          L10000
L4392:
        sync.allwr                           ($2,$4,$6,$10,$12,$13)
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$11.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               f1.1<1>:uw    r27.2<0;1,0>:uw
(~f1.1) goto (8|M0)                          L4744                  L4744
L4528:
        send.slm (8|M0)          r66      r40     null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r68      r31     null:0  0x0            0x02100500           {$8} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r67      r41     null:0  0x0            0x02100500           {$13} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($8,$12)
        cmp (8|M0)    (gt)f1.1   null<1>:f     r66.0<1;1,0>:f    r68.0<1;1,0>:f   {A@1}
(f1.1)  goto (8|M0)                          L4696                  L4696
L4624:
        send.slm (8|M0)          r2       r32     null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$6.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r67.0<1;1,0>:ud   r2.0<1;1,0>:ud   {$13.dst}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r66.0<1;1,0>:f    r68.0<1;1,0>:f   {I@1}
(~f1.0) goto (8|M0)                          L4696                  L4744
L4696:
        join (8|M0)                          L4744
L4712:
        send.slm (8|M0)          null     r31     r66:1   0x0            0x02000504           {$1} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r32     r67:1   0x0            0x02000504           {$13} // wr:1+1, rd:0; store.slm.d32.a32
L4744:
        join (8|M0)                          L10000
L4760:
        sync.allwr                           ($2,$4,$6,$10,$12,$13)
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$11.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               f1.0<1>:uw    r26.14<0;1,0>:uw
(~f1.0) goto (8|M0)                          L5112                  L5112
L4896:
        send.slm (8|M0)          r69      r42     null:0  0x0            0x02100500           {$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r71      r31     null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r70      r43     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($0,$14)
        cmp (8|M0)    (gt)f1.0   null<1>:f     r69.0<1;1,0>:f    r71.0<1;1,0>:f   {A@1}
(f1.0)  goto (8|M0)                          L5064                  L5064
L4992:
        send.slm (8|M0)          r2       r32     null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$7.dst}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r70.0<1;1,0>:ud   r2.0<1;1,0>:ud   {$2.dst}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r69.0<1;1,0>:f    r71.0<1;1,0>:f   {I@1}
(~f1.1) goto (8|M0)                          L5064                  L5112
L5064:
        join (8|M0)                          L5112
L5080:
        send.slm (8|M0)          null     r31     r69:1   0x0            0x02000504           {$5} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r32     r70:1   0x0            0x02000504           {$2} // wr:1+1, rd:0; store.slm.d32.a32
L5112:
        join (8|M0)                          L10000
L5128:
        sync.allwr                           ($2,$4,$6,$10,$11,$12)
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$15.src}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(~f0.1) goto (8|M0)                          L5464                  L5464
L5248:
        send.slm (8|M0)          r72      r44     null:0  0x0            0x02100500           {$8} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r74      r31     null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r73      r45     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$6.dst}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r72.0<1;1,0>:f    r74.0<1;1,0>:f   {$8.dst}
(f1.1)  goto (8|M0)                          L5408                  L5408
L5336:
        send.slm (8|M0)          r2       r32     null:0  0x0            0x02100500           {A@3,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$1.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r73.0<1;1,0>:ud   r2.0<1;1,0>:ud   {$4.dst}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r72.0<1;1,0>:f    r74.0<1;1,0>:f   {I@1}
(~f1.0) goto (8|M0)                          L5408                  L5464
L5408:
        join (8|M0)                          L5464
L5424:
        send.slm (8|M0)          null     r31     r72:1   0x0            0x02000504           {$12} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$4.dst}
        send.slm (8|M0)          null     r32     r73:1   0x0            0x02000504           {$3} // wr:1+1, rd:0; store.slm.d32.a32
L5464:
        join (8|M0)                          L10000
L5480:
        sync.allwr                           ($4,$6,$10,$11,$12,$13)
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$9.src}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$2.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(~f0.0) goto (8|M0)                          L5768                  L5768
L5600:
        send.slm (8|M0)          r75      r31     null:0  0x0            0x02302500           {$14} // wr:1+0, rd:3; load.slm.d32x3.a32
        send.slm (8|M0)          r78      r46     null:0  0x0            0x02302500           {$10} // wr:1+0, rd:3; load.slm.d32x3.a32
        cmp (8|M0)    (gt)f1.0   null<1>:f     r77.0<1;1,0>:f    r75.0<1;1,0>:f   {$14.dst}
(f1.0)  goto (8|M0)                          L5712                  L5712
L5664:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r80.0<1;1,0>:ud   r78.0<1;1,0>:ud  {$10.dst}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r77.0<1;1,0>:f    r75.0<1;1,0>:f   {I@1}
(~f1.1) goto (8|M0)                          L5712                  L5768
L5712:
        join (8|M0)                          L5768
L5728:
        send.slm (8|M0)          null     r31     r77:1   0x0            0x02000504           {$15} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$10.dst}
        send.slm (8|M0)          null     r32     r80:1   0x0            0x02000504           {$7} // wr:1+1, rd:0; store.slm.d32.a32
L5768:
        join (8|M0)                          L10000
L5784:
        sync.allwr                           ($2,$6,$10,$11,$12,$13)
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$4.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$0} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     0:w
(~f1.1) goto (8|M0)                          L6120                  L6120
L5920:
        send.slm (8|M0)          r81      r31     null:0  0x0            0x02201500           {$5} // wr:1+0, rd:2; load.slm.d32x2.a32
(W)     mov (1|M0)               r2.0<1>:ud    0x400:uw
(W)     send.slm (1|M0)          r83      r2      null:0  0x0            0x02109500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32x2t.a32
        cmp (8|M0)    (gt)f1.0   null<1>:f     r82.0<1;1,0>:f    r81.0<1;1,0>:f   {$5.dst}
(f1.0)  goto (8|M0)                          L6056                  L6056
L6000:
        sync.nop                             null                             {Compacted,$13.dst}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r83.1<0;1,0>:ud   r83.0<0;1,0>:ud  {F@1}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r82.0<1;1,0>:f    r81.0<1;1,0>:f   {I@1}
(~f1.0) goto (8|M0)                          L6056                  L6120
L6056:
        join (8|M0)                          L6120
L6072:
        mov (8|M0)               r2.0<1>:d     r83.1<0;1,0>:d                   {$13.dst}
        send.slm (8|M0)          null     r31     r82:1   0x0            0x02000504           {$8} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r32     r2:1    0x0            0x02000504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32.a32
L6120:
        join (8|M0)                          L10000
L6136:
        sync.allwr                           ($2,$4,$6,$11,$12,$13)
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$10} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$0.src}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$10.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               r7.0<1>:ud    0x0:uw                              {$3.src}
(W)     mov (1|M0)               r8.0<1>:ud    0x400:uw
(W)     send.slm (1|M0)          r50      r7      null:0  0x0            0x02108500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r47      r8      null:0  0x0            0x02108500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$3.dst}
(W)     send.slm (1|M0)          r9       r18     null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r10.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r10.10<1>:ub  r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r9.0<1;1,0>:ud                   {$12.dst}
(W)     send.gtwy (1|M0)         null     r10     null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r26.2<0;1,0>:d    0:w
(~f1.1) goto (8|M0)                          L9408                  L9408
L6440:
(W)     mov (1|M0)               f1.1<1>:uw    r27.6<0;1,0>:uw
(f1.1)  goto (8|M0)                          L6496                  L6496
L6472:
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted,$9.src}
        goto (8|M0)                          L6496                  L6920
L6496:
        join (8|M0)                          L6920
L6512:
(W)     mov (1|M0)               r26.4<1>:ud   0xB5BFBE8E:ud
(W)     mov (1|M0)               r26.5<1>:f    0xBF317200:f
        mov (8|M0)               r52.0<1>:d    r29.0<1;1,0>:d                   {$4.src}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted,$9.src}
L6568:
        shl (8|M0)               r2.0<1>:d     r52.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r52.0<1;1,0>:ud   30:w
        sync.nop                             null                             {Compacted,$1.src}
        addc (8|M0)              r3.0<1>:ud    r25.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    256:w               {Compacted}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r23.4<0;0>:ud     r8.0<1>:ud       {I@4}
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04100580           {A@1,$2} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    -r50.0<0;1,0>:f  {Compacted,$2.dst}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   1.442695e+00:f
        cmp (8|M0)    (lt)f1.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f
        rndz (8|M0)              r16.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r26.5<0>:f       {Compacted,F@2}
        math.exp (8|M0)          r2.0<1>:f     r16.0<1;1,0>:f                   {$11}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r26.4<0>:f       {Compacted}
        mul (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f
        math.exp (8|M0)          r17.0<1>:f    r15.0<1;1,0>:f                   {@1,$14}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     r17.0<1;1,0>:f   {Compacted,$11.dst}
(f1.0)  mov (8|M0)               r2.0<1>:f     0.0:f
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r52.0<1;1,0>:ud   r5.6<0;1,0>:ud   {F@1}
(f1.1)  mov (8|M0)               r2.0<1>:f     inf:f
        add (8|M0)               r84.0<1>:f    r84.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,F@1}
(f1.0)  goto.b (8|M0)                        L6920                  L6568
L6920:
        join (8|M0)                          L9408
L6936:
        sync.nop                             null                             {Compacted,F@1}
        send.slm (8|M0)          null     r31     r84:1   0x0            0x02000504           {$9} // wr:1+1, rd:0; store.slm.d32.a32
        sync.allwr                           ($2,$4,$6,$10,$11,$12)
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.src}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               f1.0<1>:uw    r27.5<0;1,0>:uw
(~f1.0) goto (8|M0)                          L7168                  L7168
L7096:
        send.slm (8|M0)          r2       r33     null:0  0x0            0x02100500           {A@3,$11} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$15.src}
        send.slm (8|M0)          r3       r31     null:0  0x0            0x02100500           {$14} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$14.dst}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,$11.dst}
        send.slm (8|M0)          null     r31     r3:1    0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
L7168:
        join (8|M0)                          L9408
L7184:
        sync.allwr                           ($2,$6,$10,$11,$12,$13)
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$15.src}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$4.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$0} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               f1.1<1>:uw    r27.4<0;1,0>:uw
(~f1.1) goto (8|M0)                          L7400                  L7400
L7328:
        send.slm (8|M0)          r2       r36     null:0  0x0            0x02100500           {A@3,$5} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$0.src}
        send.slm (8|M0)          r3       r31     null:0  0x0            0x02100500           {$8} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$8.dst}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,$5.dst}
        send.slm (8|M0)          null     r31     r3:1    0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
L7400:
        join (8|M0)                          L9408
L7416:
        sync.allwr                           ($2,$4,$6,$10,$11,$12,$13)
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$1} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$0.src}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$1.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$3} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               f1.0<1>:uw    r27.3<0;1,0>:uw
(~f1.0) goto (8|M0)                          L7624                  L7624
L7552:
        send.slm (8|M0)          r2       r38     null:0  0x0            0x02100500           {A@3,$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$3.src}
        send.slm (8|M0)          r3       r31     null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,$2.dst}
        send.slm (8|M0)          null     r31     r3:1    0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
L7624:
        join (8|M0)                          L9408
L7640:
        sync.allwr                           ($2,$4,$6,$10,$11,$12,$13)
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$3.src}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$9.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$13} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               f1.1<1>:uw    r27.2<0;1,0>:uw
(~f1.1) goto (8|M0)                          L7848                  L7848
L7776:
        send.slm (8|M0)          r2       r40     null:0  0x0            0x02100500           {A@3,$15} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$13.src}
        send.slm (8|M0)          r3       r31     null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,$15.dst}
        send.slm (8|M0)          null     r31     r3:1    0x0            0x02000504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32.a32
L7848:
        join (8|M0)                          L9408
L7864:
        sync.allwr                           ($2,$4,$6,$10,$11,$12,$13)
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$14.src}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$7.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$4} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               f1.0<1>:uw    r26.14<0;1,0>:uw
(~f1.0) goto (8|M0)                          L8072                  L8072
L8000:
        send.slm (8|M0)          r2       r42     null:0  0x0            0x02100500           {A@3,$0} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$4.src}
        send.slm (8|M0)          r3       r31     null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,$0.dst}
        send.slm (8|M0)          null     r31     r3:1    0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
L8072:
        join (8|M0)                          L9408
L8088:
        sync.allwr                           ($2,$4,$6,$11,$12,$13)
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$10} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$8.src}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$10.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(~f0.1) goto (8|M0)                          L8280                  L8280
L8208:
        send.slm (8|M0)          r2       r44     null:0  0x0            0x02100500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$1.src}
        send.slm (8|M0)          r3       r31     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,$3.dst}
        send.slm (8|M0)          null     r31     r3:1    0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
L8280:
        join (8|M0)                          L9408
L8296:
        sync.allwr                           ($2,$4,$10,$11,$12,$13)
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.src}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(~f0.0) goto (8|M0)                          L8464                  L8464
L8416:
        send.slm (8|M0)          r7       r31     null:0  0x0            0x02302500           {$13} // wr:1+0, rd:3; load.slm.d32x3.a32
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               r2.0<1>:f     r7.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,I@2}
        send.slm (8|M0)          null     r31     r2:1    0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
L8464:
        join (8|M0)                          L9408
L8480:
        sync.allwr                           ($2,$4,$6,$10,$11,$12,$13)
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$9.src}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$14.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     0:w
(~f1.1) goto (8|M0)                          L8672                  L8672
L8624:
        sync.nop                             null                             {Compacted,$7.src}
        send.slm (8|M0)          r2       r31     null:0  0x0            0x02201500           {A@3,$4} // wr:1+0, rd:2; load.slm.d32x2.a32
        add (8|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,$4.dst}
        send.slm (8|M0)          null     r31     r7:1    0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
L8672:
        join (8|M0)                          L9408
L8688:
        sync.allwr                           ($2,$4,$6,$10,$11,$12,$13)
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$7.src}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$0.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               r7.0<1>:ud    0x0:uw
(W)     send.slm (1|M0)          r85      r7      null:0  0x0            0x02108500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r6.1<1>:f     (abs)r85.0<0;1,0>:f              {Compacted,$8.dst}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     (abs)r85.0<0;1,0>:f  inf:f
(W)     add (1|M0)               r6.2<1>:d     r6.1<0;1,0>:d     -1:w               {F@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r6.2<0;1,0>:ud    0x7F7FFFFF:ud              {I@1}
(W&~f1.1) cmp (8|M0)  (gt)f1.1   null<1>:ud    r6.1<0;1,0>:ud    0x7F800000:ud              {F@1}
(W&f1.0) cmp (8|M0)   (lt)f1.0   null<1>:d     r85.0<0;1,0>:d    0:w
(W)     mov (1|M0)               r2.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(W)     or (1|M0)                f1.1<1>:uw    f1.1<0;1,0>:uw    r2.0<0;1,0>:uw   {I@1}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r6.1<0;1,0>:d     0:w
(f1.1)  goto (8|M0)                          L9296                  L9296
L8968:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:f     r85.0<0;1,0>:f    0x800000:f
(W)     mul (1|M0)               r2.0<1>:f     r85.0<0;1,0>:f    8.388608e+06:f               {Compacted,I@3}
(W)     mov (1|M0)               r2.1<1>:ud    0xC1B80000:ud
        sync.nop                             null                             {Compacted,$5.src}
(W&f1.0) sel (1|M0)              r3.1<1>:f     r2.0<0;1,0>:f     r85.0<0;1,0>:f   {F@1}
(W&f1.0) sel (1|M0)              r3.0<1>:f     r2.1<0;1,0>:f     0.0:f               {I@1}
(W)     add (1|M0)               r6.1<1>:d     r3.1<0;1,0>:d     -1059760811:d               {F@2}
(W)     and (1|M0)               r6.2<1>:d     r6.1<0;1,0>:d     8388607:d               {I@1}
(W)     asr (1|M0)               r7.1<1>:d     r6.1<0;1,0>:d     23:w               {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r6.2<0;1,0>:d     1059760811:d               {I@2}
(W)     mov (1|M0)               r8.0<1>:f     r7.1<0;1,0>:d                    {Compacted,I@2}
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r10.0<1>:f    r7.0<0;1,0>:f     -1.0:f               {Compacted,I@1}
(W)     add (1|M0)               r9.0<1>:f     r3.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@2}
(W)     mad (1|M0)               r9.1<1>:f     r26.1<0;0>:f      r28.2<0;0>:f      r10.0<0>:f       {F@2}
(W)     mad (1|M0)               r12.0<1>:f    r25.7<0;0>:f      r10.0<0;0>:f      r9.1<0>:f        {F@1}
(W)     mad (1|M0)               r13.0<1>:f    r25.6<0;0>:f      r10.0<0;0>:f      r12.0<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r16.0<1>:f    r25.5<0;0>:f      r10.0<0;0>:f      r13.0<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r17.0<1>:f    r25.4<0;0>:f      r10.0<0;0>:f      r16.0<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r20.0<1>:f    r25.3<0;0>:f      r10.0<0;0>:f      r17.0<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r21.0<1>:f    r25.2<0;0>:f      r10.0<0;0>:f      r20.0<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r2.0<1>:f     r25.1<0;0>:f      r10.0<0;0>:f      r21.0<0>:f       {Compacted,F@1}
(W)     mul (1|M0)               r24.0<1>:f    r10.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@1}
(W)     mad (1|M0)               r6.1<1>:f     r10.0<0;0>:f      r10.0<0;0>:f      r24.0<0>:f       {F@1}
(W)     mad (1|M0)               r3.0<1>:f     r6.1<0;0>:f       r23.7<0;0>:f      r9.0<0>:f        {F@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mad (1|M0)               r26.6<1>:f    r3.0<0;0>:f       r23.6<0;0>:f      r9.0<0>:f        {F@1}
        goto (8|M0)                          L9296                  L9336
L9296:
        join (8|M0)                          L9336
L9312:
        sync.nop                             null                             {Compacted,F@1}
(W)     math.log (1|M0)          r26.6<1>:f    r85.0<0;1,0>:f                   {$2}
L9336:
        join (8|M0)                          L9408
L9352:
(W)     mov (1|M0)               f1.1<1>:uw    r27.7<0;1,0>:uw
(f1.1)  goto (8|M0)                          L9408                  L9472
L9384:
        mov (8|M0)               r49.0<1>:ud   r50.0<0;1,0>:ud
        mov (8|M0)               r48.0<1>:f    r26.6<0;1,0>:f                   {Compacted,$2.dst}
L9408:
        join (8|M0)                          L9472
L9424:
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     0:w
(~f1.0) goto (8|M0)                          L9472                  L9744
L9456:
        goto (8|M0)                          L9472                  L9592
L9472:
        join (8|M0)                          L9592
L9488:
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.ugm (1|M0)          r2       r34     null:0  0x0            0x02108580           {$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        mov (8|M0)               r48.0<1>:f    r26.6<0;1,0>:f                   {Compacted,$2.dst}
        mov (8|M0)               r49.0<1>:ud   r50.0<0;1,0>:ud
        sync.allrd                           ($0,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14)
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     -r50.0<0;1,0>:f  {Compacted,$1.dst}
(W)     add (1|M0)               r19.1<1>:f    r3.0<0;1,0>:f     -r26.6<0;1,0>:f  {F@1}
(W)     send.ugm (1|M0)          null     r28     r19:1   0x0            0x02009584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L9592:
        join (8|M0)                          L9744
L9608:
        sync.allrd                           ($0,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)
(W)     shl (1|M0)               r3.0<1>:d     r26.3<0;1,0>:d    3:w               {Compacted,$1.src}
(W)     shr (1|M0)               r9.0<1>:ud    r26.3<0;1,0>:ud   29:w
(W)     addc (1|M0)              r10.0<1>:ud   r27.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@2}
        add (8|M0)               acc2.0<1>:f   r50.0<0;1,0>:f    -r49.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r7.0<1>:f     r47.0<0;1,0>:f                   {Compacted,$11.src}
(W)     add3 (1|M0)              r12.1<2>:ud   r11.0<0;0>:ud     r23.5<0;0>:ud     r9.0<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:f    r10.0<0;1,0>:f                   {Compacted}
        add (8|M0)               r8.0<1>:f     acc2.0<1;1,0>:f   -r48.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r14.1<2>:f    r12.1<0;1,0>:f                   {Compacted,I@1}
        send.ugm (8|M0)          null     r14     r7:2    0x0            0x04001584           {A@1,$3} // wr:2+2, rd:0; store.ugm.d32x2.a64
L9744:
        join (8|M0)                          L10000
L9760:
        sync.allwr                           ($2,$4,$6,$10,$11,$13)
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.slm (1|M0)          r2       r18     null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
        sync.allrd                           ($0,$3,$5,$7,$8,$9,$12,$14)
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.src}
(W)     mov (2|M0)               r3.10<1>:ub   r18.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$12.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r47.0<0;1,0>:d    -1:w
(f1.1)  goto (8|M0)                          L10000                  L10000
L9920:
(W)     send.ugm (1|M0)          r2       r30     null:0  0x0            0x02108580           {A@3,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    r26.3<0;1,0>:ud  {$6.dst}
(~f1.0) goto (8|M0)                          L10000                  L10000
L9968:
(W)     mov (1|M0)               r26.2<1>:d    r26.3<0;1,0>:d
(W)     jmpi                                 L2480
L10000:
        join (8|M0)                          L10016
L10016:
(W)     mov (8|M0)               r127.0<1>:f   r18.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L10040:
(W)     mov (16|M0)              null<1>:ud    0x12B7E448:ud
(W)     mov (16|M0)              null<1>:ud    0x4FBEC28D:ud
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
