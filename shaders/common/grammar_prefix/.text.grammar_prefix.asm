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
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     3:w               {Compacted,A@1}
        mov (8|M0)               r6.0<1>:d     r1.0<1;1,0>:uw
(W)     shr (1|M0)               r3.1<1>:ud    r2.1<0;1,0>:ud    29:w
        addc (8|M0)              r7.0<1>:ud    r3.0<0;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        or (8|M0)     (eq)f0.1   null<1>:d     r7.0<1;1,0>:d     r4.0<0;1,0>:d    {I@1}
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r3.1<0;1,0>:ud
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:d     r8.0<1;1,0>:d     0:w               {I@1}
(~f0.1) goto (8|M0)                          L2344                  L2344
L416:
(W)     addc (1|M0)              r9.0<1>:ud    r4.4<0;1,0>:ud    0x18:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.3<0;1,0>:ud    0x1:uw              {$2.dst}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r4.5<0;1,0>:ud   {I@1}
(W)     mov (2|M0)               r11.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
(W)     send.ugm (1|M0)          r14      r12     null:0  0x0            0x02108780           {A@1,$3} // wr:1+0, rd:1; load.ugm.d64x1t.a64
(W)     send.ugm (1|M0)          r16      r14     null:0  0x0            0x02108580           {$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          null     r11     r16:1   0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(~f1.0) goto (8|M0)                          L2344                  L2344
L552:
(W)     mov (1|M0)               r3.2<1>:d     r4.6<0;1,0>:d
(W)     mov (1|M0)               r3.3<1>:d     r4.7<0;1,0>:d
(W)     mov (1|M0)               r3.4<1>:d     r5.0<0;1,0>:d
(W)     mov (1|M0)               r3.5<1>:d     r5.1<0;1,0>:d
(W)     mov (1|M0)               r3.6<1>:d     1:w
(W)     mov (1|M0)               r3.7<1>:d     r16.0<0;1,0>:d
L648:
(W)     shl (1|M0)               r4.3<1>:d     r3.6<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r5.4<1>:ud    r3.6<0;1,0>:ud    30:w
(W)     addc (1|M0)              r13.0<1>:ud   r4.3<0;1,0>:ud    r3.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r18.0<2>:f    r13.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r18.1<2>:ud   r17.0<0;0>:ud     r5.4<0;0>:ud      r3.3<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r15      r18     null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r15.0<0;1,0>:ud   r5.2<0;1,0>:ud   {$6.dst}
(W&f0.1) cmp (8|M0)   (ne)f0.1   null<1>:d     r3.7<0;1,0>:d     0:w
(f0.1)  goto (8|M0)                          L824                  L824
L792:
(W)     mov (1|M0)               r20.0<1>:d    0:w                               {$5.src}
        goto (8|M0)                          L824                  L2184
L824:
        join (8|M0)                          L2184
L840:
(W)     mov (2|M0)               r21.0<1>:ud   r4.4<1;1,0>:ud
(W)     mul (1|M0)               r5.7<1>:d     r15.0<0;1,0>:d    3:w               {Compacted}
(W)     send.ugm (1|M0)          r19      r21     null:0  0x0            0x0210A780           {A@2,$7} // wr:1+0, rd:1; load.ugm.d64x3t.a64
(W)     add (1|M0)               r9.1<1>:d     r5.7<0;1,0>:d     2:w               {I@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r3.7<0;1,0>:d     -1:w
(W)     shl (1|M0)               r9.2<1>:d     r9.1<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r9.3<1>:ud    r9.1<0;1,0>:ud    30:w
(W)     mov (1|M0)               r5.5<1>:d     r19.2<0;1,0>:d                   {$7.dst}
(W)     mov (1|M0)               r5.6<1>:d     r19.3<0;1,0>:d
(W)     addc (1|M0)              r22.0<1>:ud   r5.5<0;1,0>:ud    r9.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r24.0<2>:f    r22.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r24.1<2>:ud   r23.0<0;0>:ud     r5.6<0;0>:ud      r9.3<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r25      r24     null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(f1.0)  goto (8|M0)                          L2128                  L2128
L1064:
(W)     mov (1|M0)               r9.4<1>:d     r19.0<0;1,0>:d
(W)     mov (1|M0)               r9.5<1>:d     r19.1<0;1,0>:d
(W)     mov (1|M0)               r26.0<2>:d    r9.4<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r26.1<2>:d    r9.5<0;1,0>:d                    {I@2}
(W)     send.ugm (1|M0)          r27      r26     null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.7<0;1,0>:ud    r27.0<0;1,0>:ud  {$8.dst}
(f1.0)  goto (8|M0)                          L1208                  L1208
L1176:
(W)     mov (1|M0)               r20.0<1>:d    0:w                               {$5.src}
        goto (8|M0)                          L1208                  L2184
L1208:
        join (8|M0)                          L2128
L1224:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r25.0<0;1,0>:d    1:w               {$4.dst}
(f0.1)  goto (8|M0)                          L1952                  L1952
L1256:
(W)     add (1|M0)               r9.6<1>:d     r5.7<0;1,0>:d     1:w
(W)     mov (1|M0)               r49.0<1>:f    -qnan(0x3FFFFF):f
(W)     shl (1|M0)               r9.7<1>:d     r9.6<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r12.2<1>:ud   r9.6<0;1,0>:ud    30:w
(W)     addc (1|M0)              r28.0<1>:ud   r5.5<0;1,0>:ud    r9.7<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r30.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r29.0<1>:ud   r28.0<0;1,0>:ud   0xFFFFFFFC:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r10.1<1>:ud   r30.0<0;0>:ud     r5.6<0;0>:ud      r12.2<0>:ud      {I@2}
(W)     mov (1|M0)               r31.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r32.0<2>:f    r29.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r47.0<1>:ud   r31.0<0;0>:ud     r10.1<0;0>:ud     r49.0<0>:ud      {A@1}
(W)     mov (1|M0)               r32.1<2>:ud   r47.0<0;1,0>:ud                  {I@1}
(W)     send.ugm (1|M0)          r33      r32     null:0  0x0            0x02109580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r33.1<0;1,0>:d    0:w               {$9.dst}
(W&~f0.0) cmp (8|M0)  (ne)f0.0   null<1>:d     r25.0<0;1,0>:d    0:w
(~f0.0) goto (8|M0)                          L1520                  L1520
L1488:
(W)     mov (1|M0)               r20.0<1>:d    0:w                               {$5.src}
        goto (8|M0)                          L1520                  L2184
L1520:
        join (8|M0)                          L1952
L1536:
(W)     mov (1|M0)               r10.2<1>:d    r19.4<0;1,0>:d
(W)     mov (1|M0)               r10.3<1>:d    r19.5<0;1,0>:d
(W)     mov (1|M0)               r10.4<1>:d    0:w
(W)     mov (1|M0)               r34.0<1>:d    r3.7<0;1,0>:d
L1600:
(W)     add (1|M0)               r10.7<1>:d    r33.0<0;1,0>:d    r10.4<0;1,0>:d   {I@2}
(W)     shl (1|M0)               r10.5<1>:d    r34.0<0;1,0>:d    8:w               {Compacted,I@2}
(W)     addc (1|M0)              r35.0<1>:ud   r10.2<0;1,0>:ud   r10.7<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r10.6<1>:d    r27.0<0;1,0>:d    r10.5<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r36.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r38.0<2>:f    r35.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r38.1<2>:ud   r36.0<0;1,0>:ud   r10.3<0;1,0>:ud  {I@1}
(W)     add (1|M0)               r10.4<1>:d    r10.4<0;1,0>:d    1:w
(W)     send.ugm (1|M0)          r40      r38     null:0  0x0            0x04100980           {A@1,$10} // wr:2+0, rd:1; load.ugm.d8u32.a64
(W)     mov (1|M0)               r12.3<1>:d    r40.0<0;1,0>:ub                  {$10.dst}
        sync.nop                             null                             {Compacted,$3.src}
(W)     add3 (1|M0)              r11.2<1>:d    r10.6<0;0>:d      r12.3<0;0>:d      4:w               {I@1}
(W)     shl (1|M0)               r11.3<1>:d    r11.2<0;1,0>:d    2:w               {I@1}
(W)     shr (1|M0)               r12.4<1>:ud   r11.2<0;1,0>:ud   30:w
(W)     addc (1|M0)              r37.0<1>:ud   r9.4<0;1,0>:ud    r11.3<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r39.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r42.0<2>:f    r37.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r42.1<2>:ud   r39.0<0;0>:ud     r9.5<0;0>:ud      r12.4<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r34      r42     null:0  0x0            0x02108580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (ne)f1.1   null<1>:d     r34.0<0;1,0>:d    0:w               {$11.dst}
(W&f1.1) cmp (8|M0)   (lt)f1.1   null<1>:ud    r10.4<0;1,0>:ud   r33.1<0;1,0>:ud
(f1.1)  goto.b (8|M0)                        L1904                  L1600
L1904:
        join (8|M0)                          L1952
L1920:
(W)     mov (1|M0)               r20.0<1>:d    r34.0<0;1,0>:d                   {$5.src}
        goto (8|M0)                          L1952                  L2184
L1952:
        join (8|M0)                          L2128
L1968:
(W)     add (1|M0)               r11.4<1>:d    r3.7<0;1,0>:d     4:w               {$3.src}
(W)     shl (1|M0)               r11.5<1>:d    r11.4<0;1,0>:d    2:w               {I@1}
(W)     shr (1|M0)               r12.5<1>:ud   r11.4<0;1,0>:ud   30:w
(W)     addc (1|M0)              r41.0<1>:ud   r9.4<0;1,0>:ud    r11.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r43.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r44.0<2>:f    r41.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r44.1<2>:ud   r43.0<0;0>:ud     r9.5<0;0>:ud      r12.5<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r45      r44     null:0  0x0            0x02108580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (1|M0)    (ne)f0.0   r34.0<1>:d    r45.0<0;1,0>:d    0:w               {$12.dst}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (1|M0)               r20.0<1>:f    r34.0<0;1,0>:f                   {Compacted,I@1}
        goto (8|M0)                          L2128                  L2184
L2128:
        join (8|M0)                          L2184
L2144:
        sync.nop                             null                             {Compacted,$4.dst}
(W)     cmp (1|M0)    (eq)f1.1   r34.0<1>:d    r25.0<0;1,0>:d    1:w               {F@1}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (1|M0)               r20.0<1>:f    r34.0<0;1,0>:f                   {Compacted,I@1}
L2184:
        join (8|M0)                          L2344
L2200:
(W)     addc (1|M0)              r46.0<1>:ud   r4.3<0;1,0>:ud    r3.4<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r3.6<1>:d     r3.6<0;1,0>:d     1:w
(W)     mov (1|M0)               r48.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.6<0;1,0>:ud    r5.3<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r50.0<2>:f    r46.0<0;1,0>:f                   {Compacted,$5.src}
(W)     add3 (1|M0)              r50.1<2>:ud   r48.0<0;0>:ud     r5.4<0;0>:ud      r3.5<0>:ud       {I@2}
(W)     send.ugm (1|M0)          null     r50     r20:1   0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(~f0.0) goto (8|M0)                          L2344                  L2344
L2312:
(W)     mov (1|M0)               r3.7<1>:d     r20.0<0;1,0>:d
(W)     jmpi                                 L648
L2344:
        join (8|M0)                          L2360
L2360:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted,$2.src}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2384:
(W)     mov (16|M0)              null<1>:ud    0x94019E6C:ud
(W)     mov (16|M0)              null<1>:ud    0x2D40BDB3:ud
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
