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
(W)     mov (8|M0)               r6.0<1>:ud    r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$1)
(W)     add3 (1|M0)              r3.1<1>:d     r6.6<0;0>:d       r2.0<0;0>:uw      r4.1<0>:d        {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r6.1<0;1,0>:d     7:w               {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.1<0;1,0>:ud    r5.3<0;1,0>:ud   {I@2}
        add3 (8|M0)              r7.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r7.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L2024                  L2024
L408:
(W)     mov (2|M0)               r13.0<1>:ud   r4.4<1;1,0>:ud
        mul (8|M0)               r15.0<1>:d    r7.0<1;1,0>:d     3:w               {Compacted}
(W)     send.ugm (1|M0)          r12      r13     null:0  0x0            0x0210A780           {A@2,$3} // wr:1+0, rd:1; load.ugm.d64x3t.a64
(W)     shl (1|M0)               r3.2<1>:d     r3.1<0;1,0>:d     2:w
        add (8|M0)               r16.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     addc (1|M0)              r8.0<1>:ud    r3.2<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
        shl (8|M0)               r17.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.3<1>:ud    r3.1<0;1,0>:ud    30:w
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:ud   30:w
(W)     add3 (1|M0)              r10.1<2>:ud   r9.0<0;0>:ud      r3.3<0;0>:ud      r4.7<0>:ud       {I@2}
(W)     send.ugm (1|M0)          r11      r10     null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r3.6<1>:d     r12.2<0;1,0>:d                   {$3.dst}
(W)     mov (1|M0)               r3.7<1>:d     r12.3<0;1,0>:d
        addc (8|M0)              r18.0<1>:ud   r3.6<0;1,0>:ud    r17.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r3.4<1>:d     r12.0<0;1,0>:d
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud
(W)     mov (1|M0)               r3.5<1>:d     r12.1<0;1,0>:d
        add3 (8|M0)              r61.0<1>:ud   acc0.0<1;0>:ud    r3.7<0;0>:ud      r16.0<1>:ud      {I@5}
(W)     mov (1|M0)               r14.0<2>:d    r3.4<0;1,0>:d                    {I@4}
        mov (8|M0)               r20.1<2>:ud   r61.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r20.0<2>:d    r18.0<1;1,0>:d
(W)     mov (1|M0)               r14.1<2>:d    r3.5<0;1,0>:d
        send.ugm (8|M0)          r22      r20     null:0  0x0            0x04100580           {A@2,$5} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     cmp (8|M0)    (lt)f0.1   null<1>:d     r11.0<0;1,0>:d    0:w               {$4.dst}
(f0.1)  goto (8|M0)                          L840                  L840
L792:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r11.0<0;1,0>:d    0:w
(f0.0)  goto (8|M0)                          L840                  L1872
L824:
        goto (8|M0)                          L840                  L888
L840:
        join (8|M0)                          L888
L856:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r11.0<0;1,0>:d    -1:w
(f1.1)  goto (8|M0)                          L888                  L1800
L888:
        join (8|M0)                          L1800
L904:
(W)     send.ugm (1|M0)          r23      r14     null:0  0x0            0x02108580           {A@7,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r11.0<0;1,0>:ud   r23.0<0;1,0>:ud  {$6.dst}
(~f1.0) goto (8|M0)                          L1800                  L1872
L952:
        cmp (8|M0)    (eq)f0.1   null<1>:d     r22.0<1;1,0>:d    1:w               {$5.dst}
(f0.1)  goto (8|M0)                          L1632                  L1632
L984:
        add (8|M0)               r24.0<1>:d    r15.0<1;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               r64.0<1>:f    -qnan(0x3FFFFF):f
        shl (8|M0)               r25.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r24.0<1>:ud   r24.0<1;1,0>:ud   30:w
        addc (8|M0)              r26.0<1>:ud   r3.6<0;1,0>:ud    r25.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r27.0<1>:ud   acc0.0<1;0>:ud    r3.7<0;0>:ud      r24.0<1>:ud      {I@2}
        addc (8|M0)              r28.0<1>:ud   r26.0<1;1,0>:ud   0xFFFFFFFC:ud              {AccWrEn,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud
        add3 (8|M0)              r62.0<1>:ud   acc0.0<1;0>:ud    r27.0<1;0>:ud     r64.0<0>:ud      {A@1}
        mov (8|M0)               r29.1<2>:ud   r62.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r29.0<2>:d    r28.0<1;1,0>:d
        send.ugm (8|M0)          r33      r29     null:0  0x0            0x04201580           {A@1,$7} // wr:2+0, rd:2; load.ugm.d32x2.a64
        cmp (8|M0)    (eq)f1.1   null<1>:d     r34.0<1;1,0>:d    0:w               {$7.dst}
(~f1.1) cmp (8|M0)    (ne)f1.1   null<1>:d     r22.0<1;1,0>:d    0:w
(~f1.1) sel (8|M0)               r31.0<1>:d    r11.0<0;1,0>:d    0:w
        cmp (8|M0)    (ne)f1.0   null<1>:d     r31.0<1;1,0>:d    0:w               {I@1}
(f1.0)  cmp (8|M0)    (ne)f1.0   null<1>:d     r34.0<1;1,0>:d    0:w
(~f1.0) goto (8|M0)                          L1632                  L1832
L1248:
(W)     mov (1|M0)               r4.3<1>:d     r12.4<0;1,0>:d
(W)     mov (1|M0)               r5.4<1>:d     r12.5<0;1,0>:d
(W)     mov (1|M0)               r5.5<1>:d     0:w
L1296:
        add (8|M0)               r36.0<1>:d    r33.0<1;1,0>:d    r5.5<0;1,0>:d    {Compacted,I@1}
        shl (8|M0)               r35.0<1>:d    r31.0<1;1,0>:d    8:w               {Compacted}
        addc (8|M0)              r37.0<1>:ud   r4.3<0;1,0>:ud    r36.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r23.0<0;1,0>:d    r35.0<1;1,0>:d   {I@2}
        mov (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r5.5<1>:d     r5.5<0;1,0>:d     1:w
        add (8|M0)               r39.1<2>:ud   r38.0<1;1,0>:ud   r5.4<0;1,0>:ud   {I@2}
        mov (8|M0)               r39.0<2>:d    r37.0<1;1,0>:d
        send.ugm (8|M0)          r41      r39     null:0  0x0            0x04100980           {A@1,$8} // wr:2+0, rd:1; load.ugm.d8u32.a64
        mov (8|M0)               r44.0<1>:d    r41.0<4;1,0>:ub                  {$8.dst}
        add3 (8|M0)              r45.0<1>:d    acc2.0<1;0>:d     r44.0<1;0>:d      4:w               {I@1}
        shl (8|M0)               r42.0<1>:d    r45.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r45.0<1>:ud   r45.0<1;1,0>:ud   30:w
        addc (8|M0)              r43.0<1>:ud   r3.4<0;1,0>:ud    r42.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud
        add3 (8|M0)              r63.0<1>:ud   acc0.0<1;0>:ud    r3.5<0;0>:ud      r45.0<1>:ud      {I@3}
        mov (8|M0)               r47.1<2>:ud   r63.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r47.0<2>:d    r43.0<1;1,0>:d
        send.ugm (8|M0)          r31      r47     null:0  0x0            0x04100580           {A@1,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f0.1   null<1>:d     r31.0<1;1,0>:d    0:w               {$9.dst}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.5<0;1,0>:ud    r34.0<1;1,0>:ud
(f0.1)  goto.b (8|M0)                        L1600                  L1296
L1600:
        join (8|M0)                          L1632
L1616:
        goto (8|M0)                          L1632                  L1832
L1632:
        join (8|M0)                          L1800
L1648:
(W)     add (1|M0)               r5.6<1>:d     r11.0<0;1,0>:d    4:w               {Compacted}
(W)     shl (1|M0)               r5.7<1>:d     r5.6<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r5.6<0;1,0>:ud    30:w
(W)     addc (1|M0)              r49.0<1>:ud   r3.4<0;1,0>:ud    r5.7<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r50.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r52.0<2>:f    r49.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r52.1<2>:ud   r50.0<0;0>:ud     r3.5<0;0>:ud      r8.1<0>:ud       {I@1}
(W)     send.ugm (1|M0)          r51      r52     null:0  0x0            0x02108580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (1|M0)    (ne)f1.1   r8.2<1>:d     r51.0<0;1,0>:d    0:w               {$10.dst}
        mov (8|M0)               r31.0<1>:d    r8.2<0;1,0>:d                    {I@1}
        goto (8|M0)                          L1800                  L1832
L1800:
        join (8|M0)                          L1832
L1816:
        cmp (8|M0)    (eq)f1.0   r31.0<1>:d    r22.0<1;1,0>:d    1:w               {$5.dst}
L1832:
        join (8|M0)                          L1872
L1848:
        cmp (8|M0)    (eq)f0.0   null<1>:d     r31.0<1;1,0>:d    0:w               {Compacted,I@2}
(~f0.0) goto (8|M0)                          L1872                  L2024
L1872:
        join (8|M0)                          L2024
L1888:
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r5.4<0;1,0>:uw
(W)     mach (1|M0)              r53.0<1>:d    r3.1<0;1,0>:d     r5.2<0;1,0>:d
        mov (8|M0)               r60.0<1>:f    -inf:f                               {Compacted}
        add (8|M0)               r54.0<1>:d    r53.0<0;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@1}
        shl (8|M0)               r55.0<1>:d    r54.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r54.0<1>:ud   r54.0<1;1,0>:ud   30:w
        addc (8|M0)              r56.0<1>:ud   r55.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r57.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r58.1<2>:ud   r57.0<1;0>:ud     r54.0<1;0>:ud     r5.1<0>:ud       {I@1}
        mov (8|M0)               r58.0<2>:d    r56.0<1;1,0>:d
        send.ugm (8|M0)          null     r58     r60:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
L2024:
        join (8|M0)                          L2040
L2040:
(W)     mov (8|M0)               r127.0<1>:f   r6.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2064:
(W)     mov (16|M0)              null<1>:ud    0xA3BB4808:ud
(W)     mov (16|M0)              null<1>:ud    0x25F5536:ud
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
