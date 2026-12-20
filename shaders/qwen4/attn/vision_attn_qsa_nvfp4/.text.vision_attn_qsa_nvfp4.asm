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
(W)     mov (8|M0)               r62.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r62.6<0;1,0>:d    r5.6<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r14.0<1>:d    r62.6<0;1,0>:d    r5.3<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r14.0<0;1,0>:d    3:w               {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r6.2<0;1,0>:d     0:w
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r63.0<1>:d    r2.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r62.6<0;1,0>:d    r5.4<0;1,0>:uw
(W)     mach (1|M0)              r65.0<1>:d    r62.6<0;1,0>:d    r5.2<0;1,0>:d
(W)     mov (1|M0)               r63.2<1>:d    r62.1<0;1,0>:d
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:ud    r65.0<0;1,0>:d    2:w               {I@2}
(W)     mov (1|M0)               r63.1<1>:d    r62.7<0;1,0>:d
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x22108500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r63.4<1>:d    r4.0<0;1,0>:d                    {$3.dst}
(W)     add (1|M0)               r5.0<1>:d     r63.4<0;1,0>:d    63:w               {Compacted,I@1}
(W)     shr (1|M0)               r63.5<1>:ud   r5.0<0;1,0>:ud    6:w               {I@1}
(~f1.0) goto (8|M0)                          L592                  L592
L560:
(W)     mov (1|M0)               r63.3<1>:d    -1:w
        goto (8|M0)                          L592                  L1024
L592:
        join (8|M0)                          L1024
L608:
(W)     add (1|M0)               r2.0<1>:d     r63.5<0;1,0>:d    r6.2<0;1,0>:d    {I@5}
(W)     add3 (1|M0)              r2.1<1>:d     r63.5<0;0>:d      r6.2<0;0>:d       -1:w
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r6.2<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r3.2<1>:f     r2.1<0;1,0>:ud                   {I@2}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r3.3<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.2<1>:ud    r4.0<0;1,0>:f
(W)     mov (1|M0)               r5.6<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r3.2<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r6.2<0;1,0>:d     -r2.2<0;1,0>:d   {I@2}
(W)     add3 (1|M0)              r3.1<1>:d     r2.0<0;0>:d       -r5.6<0;0>:d      -1:w               {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f
(W)     add (1|M0)               r9.0<1>:f     r7.2<0;1,0>:f     r2.1<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r6.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r12.0<1>:d    r11.1<0;1,0>:d    r6.2<0;1,0>:d
(W)     add3 (1|M0)              r13.0<1>:d    r2.0<0;0>:d       -r12.0<0;0>:d     -1:w               {I@1}
(W)     cmp (1|M0)    (ge)f1.1   r16.0<1>:ud   r13.0<0;1,0>:ud   r6.2<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r63.3<1>:d    r11.0<0;0>:d      r7.0<0;0>:d       -r16.0<0>:d      {I@1}
L1024:
        join (8|M0)                          L1040
L1040:
(W)     mul (1|M0)               acc0.0<1>:d   r63.1<0;1,0>:d    r63.6<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r64.0<1>:d    r63.1<0;1,0>:d    r63.3<0;1,0>:d
        mov (8|M0)               r66.0<1>:d    r1.0<1;1,0>:uw
(W)     add (1|M0)               r2.0<1>:d     r64.0<0;1,0>:d    r63.3<0;1,0>:d   {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r63.3<1>:ud   r63.5<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r64.0<0;1,0>:ud   r63.3<0;1,0>:ud  {I@1}
(f0.1)  goto (8|M0)                          L1328                  L1328
L1144:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw
(~f0.0) goto (8|M0)                          L1328                  L10848
L1176:
(W)     shl (1|M0)               r2.0<1>:d     r63.2<0;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:d     1024:w
        or (8|M0)                r4.0<1>:d     r2.0<0;1,0>:d     r66.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mul (8|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
        mach (8|M0)              r4.0<1>:d     r4.0<1;1,0>:d     r6.2<0;1,0>:d    {Compacted}
        mov (8|M0)               r9.0<1>:f     -inf:f                               {Compacted}
        add3 (8|M0)              r8.0<1>:d     r63.0<0;0>:d      r4.0<1;0>:d       r63.1<0>:d       {I@1}
        mov (8|M0)               r10.0<1>:d    0:w
        mad (8|M0)               r7.0<1>:d     r3.0<0;0>:w       r8.0<1;0>:d       1032:w               {I@2}
        send.ugm (8|M0)          null     r7      r9:2    a0.0        0x22001504           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
        goto (8|M0)                          L1328                  L10848
L1328:
        join (8|M0)                          L10848
L1344:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x200:uw
(W)     mov (8|M0)               r13.0<1>:w    0x76543210:v
(~f1.1) goto (8|M0)                          L2192                  L2192
L1392:
(W)     add (1|M0)               r2.0<1>:d     r14.0<0;1,0>:d    r63.2<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.0<1>:d     r2.0<0;1,0>:d     9:w               {Compacted,I@2}
        shl (8|M0)               r4.0<1>:w     r1.0<1;1,0>:w     4:w
        or (8|M0)                acc0.0<1>:d   r5.0<0;1,0>:d     r66.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x180:uw
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   4:w
        mov (8|M0)               r11.0<1>:ud   r4.0<1;1,0>:uw                   {I@4}
        send.ugm (8|M0)          r7       r3      null:0  a0.0        0x22403500           {ExBSO,A@2,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          null     r11     r7:4    0x0            0x02003504           {A@1,$6} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f1.0) goto (8|M0)                          L1936                  L1936
L1552:
        add (8|M0)               acc0.0<1>:d   r66.0<1;1,0>:d    128:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        or (8|M0)                acc2.0<1>:d   acc0.0<1;1,0>:d   r5.0<0;1,0>:d
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   4:w
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w
        sync.nop                             null                             {Compacted,$6.src}
        send.ugm (8|M0)          r7       r3      null:0  a0.0        0x22403500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          null     r2      r7:4    0x0            0x02003504           {A@1,$7} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.1) goto (8|M0)                          L1936                  L1936
L1696:
        add (8|M0)               acc0.0<1>:d   r66.0<1;1,0>:d    256:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        or (8|M0)                acc2.0<1>:d   acc0.0<1;1,0>:d   r5.0<0;1,0>:d
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   4:w
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w               {$7.src}
        send.ugm (8|M0)          r7       r3      null:0  a0.0        0x22403500           {ExBSO,A@2,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          null     r2      r7:4    0x0            0x02003504           {A@1,$8} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.0) goto (8|M0)                          L1936                  L1936
L1832:
        add (8|M0)               acc0.0<1>:d   r66.0<1;1,0>:d    384:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        or (8|M0)                acc2.0<1>:d   acc0.0<1;1,0>:d   r5.0<0;1,0>:d
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w               {$8.src}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   4:w
        send.ugm (8|M0)          r7       r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          null     r2      r7:4    0x0            0x02003504           {$9} // wr:1+4, rd:0; store.slm.d32x4.a32
L1936:
        join (8|M0)                          L2192
L1952:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw
(~f1.1) goto (8|M0)                          L2192                  L2192
L1984:
        sync.allrd                           ($8,$9)
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     2:w               {$7.src}
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r7.0<1>:f     -inf:f                               {Compacted,$5.src}
        or (8|M0)                r3.0<1>:w     r2.0<1;1,0>:w     10240:w               {I@1}
        or (8|M0)                r8.0<1>:w     r2.0<1;1,0>:w     10272:w
        or (8|M0)                r2.0<1>:w     r2.0<1;1,0>:w     10304:w
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:f    1.0:f                               {Compacted}
        mov (8|M0)               r4.0<1>:ud    r3.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r11.0<1>:ud   r2.0<1;1,0>:uw                   {I@3}
        send.slm (8|M0)          null     r4      r7:1    0x0            0x02000504           {A@3,$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r10:1   0x0            0x02000504           {A@2,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r12:1   0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
L2192:
        join (8|M0)                          L10848
L2208:
(W)     mul (1|M0)               r64.1<1>:d    r5.3<0;1,0>:d     144:w
        sync.allrd                           ($7,$8,$9)
(W)     send.slm (1|M0)          r2       r62     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r62.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        mov (8|M0)               r75.0<1>:d    r13.0<1;1,0>:uw
(W)     mov (1|M0)               r63.6<1>:d    r62.8<0;1,0>:ub
        shl (8|M0)               r74.0<1>:d    r75.0<1;1,0>:d    4:w               {Compacted,I@2}
        shl (8|M0)               r76.0<1>:d    r66.0<1;1,0>:d    2:w               {Compacted}
(W)     mul (1|M0)               r63.7<1>:d    r63.2<0;1,0>:d    144:w
        shr (8|M0)               r2.0<1>:ud    r66.0<1;1,0>:ud   3:w
(W)     shl (1|M0)               r63.5<1>:d    r63.6<0;1,0>:d    2:w               {I@5}
        and (8|M0)               r73.0<1>:d    r74.0<1;1,0>:d    16:w               {Compacted,I@5}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r13.0<1;1,0>:w    0:w
(W)     cmp (8|M0)    (lt)f0.0   null<1>:uw    r62.8<0;1,0>:ub   0x8:uw
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r107.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        add (8|M0)               r76.0<1>:d    r76.0<1;1,0>:d    10336:w               {I@7}
(W)     add (2|M0)               r64.4<1>:d    r63.7<0;1,0>:d    r5.4<1;1,0>:d    {I@7}
        add (8|M0)               r110.0<1>:d   r2.0<1;1,0>:d     128:w               {Compacted,I@7}
(W)     or (1|M0)                r69.0<1>:d    r63.5<0;1,0>:d    10240:w               {I@7}
(W)     add (1|M0)               r68.0<1>:d    r63.5<0;1,0>:d    10304:w
(W)     add (1|M0)               r67.0<1>:d    r63.5<0;1,0>:d    10272:w
        or (8|M0)                r72.0<1>:d    r73.0<1;1,0>:d    4:w               {Compacted,I@7}
        or (8|M0)                r71.0<1>:d    r73.0<1;1,0>:d    8:w               {Compacted}
        or (8|M0)                r70.0<1>:d    r73.0<1;1,0>:d    12:w               {Compacted}
L2704:
(W)     shl (1|M0)               r5.0<1>:d     r64.0<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r64.7<1>:d    r63.4<0;1,0>:d    -r5.0<0;1,0>:d   {I@1}
(W)     sel (1|M0)    (lt)f0.0   r64.3<1>:ud   r64.7<0;1,0>:ud   0x40:uw              {I@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r64.3<0;1,0>:ud   r66.0<1;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L2880                  L2880
L2776:
        add3 (8|M0)              acc0.0<1>:d   r65.0<0;0>:d      r66.0<1;0>:d      r5.0<0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@1}
        sync.allrd                           ($14,$15)
        send.ugm (8|M0)          r3       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.slm (8|M0)          null     r76     r3:1    0x0            0x02000504           {$0} // wr:1+1, rd:0; store.slm.d32.a32
L2880:
        join (8|M0)                          L8376
L2896:
(W)     send.slm (1|M0)          r2       r62     null:0  0x0            0x0210001F           {$1} // wr:1+0, rd:1; fence.slm.none.group
        sync.allrd                           ($0,$15)
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$14.src}
(W)     mov (2|M0)               r3.10<1>:ub   r62.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$1.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$2} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r64.3<0;1,0>:ud   r63.6<0;1,0>:ud
(W)     mov (1|M0)               r64.2<1>:f    -7.052966e-38:f                               {Compacted}
(~f1.0) goto (8|M0)                          L6184                  L6184
L3040:
(W)     mov (1|M0)               r64.6<1>:d    r63.6<0;1,0>:d
L3056:
        sync.nop                             null                             {Compacted,$3.src}
(W)     shl (1|M0)               r2.0<1>:d     r64.6<0;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     10336:w               {I@1}
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.slm (1|M0)          r4       r3      null:0  0x0            0x02108500           {$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
        mov (8|M0)               r113.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r114.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r118.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r117.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r116.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r115.0<1>:f   0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r64.2<0;1,0>:uw  {Compacted,$4.dst}
(W)     mach (1|M0)              r80.0<1>:d    r4.0<0;1,0>:d     r64.1<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               r65.1<1>:d    0:w
(W)     add3 (1|M0)              r65.2<1>:d    r80.0<0;0>:d      r63.7<0;0>:d      r5.4<0>:d        {I@2}
L3240:
(W)     shl (1|M0)               r2.0<1>:d     r65.1<0;1,0>:d    3:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r2.0<0;1,0>:d     r75.0<1;1,0>:d   {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r65.1<0;1,0>:d    7:w               {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        shl (8|M0)               r8.0<1>:d     r4.0<1;1,0>:d     1:w               {Compacted,I@2}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    2:w
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     -4:w               {Compacted,I@2}
        add3 (8|M0)              r4.0<1>:d     r4.0<1;0>:d       r65.2<0;0>:d      128:w               {I@2}
        add3 (8|M0)              r8.0<1>:d     r80.0<0;0>:d      r64.4<0;0>:d      r8.0<1>:d        {I@2}
        send.ugm (8|M0)          r7       r4      null:0  a0.0        0x22100900           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        send.ugm (8|M0)          r3       r8      null:0  a0.0        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r11.0<1>:d    r74.0<1;0>:d      r5.0<0;0>:d       2048:w               {$12.src}
        add3 (8|M0)              r14.0<1>:d    r74.0<1;0>:d      r5.0<0;0>:d       3072:w
        add3 (8|M0)              r15.0<1>:d    r74.0<1;0>:d      r5.0<0;0>:d       4096:w
        add3 (8|M0)              r17.0<1>:d    r74.0<1;0>:d      r5.0<0;0>:d       5120:w
        add3 (8|M0)              r18.0<1>:d    r74.0<1;0>:d      r5.0<0;0>:d       6144:w
        add3 (8|M0)              r19.0<1>:d    r74.0<1;0>:d      r5.0<0;0>:d       7168:w
        add (8|M0)               r4.0<1>:d     r74.0<1;1,0>:d    r5.0<0;1,0>:d    {Compacted,$7.src}
        add3 (8|M0)              r8.0<1>:d     r74.0<1;0>:d      r5.0<0;0>:d       1024:w               {$8.src}
        send.slm (8|M0)          r34      r11     null:0  0x0            0x02403500           {A@7,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r38      r14     null:0  0x0            0x02403500           {A@7,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r42      r15     null:0  0x0            0x02403500           {A@6,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r46      r17     null:0  0x0            0x02403500           {A@5,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r50      r18     null:0  0x0            0x02403500           {A@4,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r54      r19     null:0  0x0            0x02403500           {A@3,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r26      r4      null:0  0x0            0x02403500           {A@2,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r30      r8      null:0  0x0            0x02403500           {A@1,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r9.0<1>:d     r7.0<4;1,0>:ub                   {$5.src}
        shr (8|M0)               r12.0<1>:ud   r3.0<1;1,0>:ud    r70.0<1;1,0>:d   {$8.dst}
        cmp (8|M0)    (gt)f1.1   null<1>:uw    r7.0<4;1,0>:ub    0x7:uw
        shr (8|M0)               r13.0<1>:ud   r3.0<1;1,0>:ud    r71.0<1;1,0>:d
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     20:w               {Compacted,I@4}
        and (8|M0)               acc0.0<1>:d   r12.0<1;1,0>:d    15:w               {Compacted,I@4}
        mov (8|M0)               r2.0<1>:f     r7.0<4;1,0>:ub                   {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r7.0<4;1,0>:b     127:w
        shr (8|M0)               r16.0<1>:ud   r3.0<1;1,0>:ud    r72.0<1;1,0>:d
        and (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    15:w               {Compacted,I@5}
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1006632960:d               {I@5}
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   22:w
        shl (8|M0)               r12.0<1>:d    acc0.0<1;1,0>:d   28:w
        shr (8|M0)               r20.0<1>:ud   r3.0<1;1,0>:ud    r73.0<1;1,0>:d
        mul (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     1.953125e-03:f               {Compacted,F@1}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    15:w               {Compacted,I@6}
        shl (8|M0)               r22.0<1>:d    acc2.0<1;1,0>:d   22:w
        bfn.0xE0 (8|M0)          r21.0<1>:ud   r10.0<1;0>:ud     r12.0<1;0>:ud     r64.2<0>:ud      {I@4} // (s0|s1)&s2
(f1.1)  mov (8|M0)               r2.0<1>:f     r9.0<1;1,0>:f
        shl (8|M0)               r13.0<1>:d    acc2.0<1;1,0>:d   28:w
        and (8|M0)               acc2.0<1>:d   r20.0<1;1,0>:d    15:w               {Compacted,I@5}
        shl (8|M0)               r7.0<1>:d     r16.0<1;1,0>:d    22:w               {Compacted,I@5}
        sync.nop                             null                             {Compacted,$6.src}
        mul (8|M0)               r4.0<1>:f     r21.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@4}
(~f1.0) sel (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:f     qnan(0x3FFFFF):f               {F@2}
        bfn.0xE0 (8|M0)          r9.0<1>:ud    r22.0<1;0>:ud     r13.0<1;0>:ud     r64.2<0>:ud      {I@3} // (s0|s1)&s2
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r10.0<1>:d    acc2.0<1;1,0>:d   22:w
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@2}
        sync.nop                             null                             {Compacted,$9.src}
        mul (8|M0)               r11.0<1>:f    r9.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    acc2.0<1;1,0>:d   28:w
        sync.nop                             null                             {Compacted,$10.src}
        bfn.0xE0 (8|M0)          r8.0<1>:ud    r7.0<1;0>:ud      r16.0<1;0>:ud     r64.2<0>:ud      {I@3} // (s0|s1)&s2
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               r17.0<1>:f    acc1.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,$4.src}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               r18.0<1>:f    acc1.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted,$15.src}
        mul (8|M0)               r13.0<1>:f    acc1.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,$5.src}
        mul (8|M0)               r19.0<1>:f    acc1.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r21.0<1>:f    acc1.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r22.0<1>:f    acc1.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               acc2.0<1>:f   r11.0<1;1,0>:f    acc0.0<1;1,0>:f  {A@2}
        bfn.0xE0 (8|M0)          r14.0<1>:ud   r10.0<1;0>:ud     r20.0<1;0>:ud     r64.2<0>:ud      // (s0|s1)&s2
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r2.0<1>:f     r8.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@2}
        mul (8|M0)               r4.0<1>:f     r14.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@1}
        mad (8|M0)               r8.0<1>:f     r17.0<1;0>:f      acc2.0<1;0>:f     r28.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r18.0<1;0>:f      acc2.0<1;0>:f     r32.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r13.0<1;0>:f      acc2.0<1;0>:f     r36.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r19.0<1;0>:f      acc2.0<1;0>:f     r40.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r23.0<1>:f    r21.0<1;0>:f      acc2.0<1;0>:f     r44.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r24.0<1>:f    r22.0<1;0>:f      acc2.0<1;0>:f     r48.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r25.0<1>:f    acc1.0<1;0>:f     acc2.0<1;0>:f     r52.0<1>:f
        mad (8|M0)               r58.0<1>:f    r9.0<1;0>:f       acc2.0<1;0>:f     r56.0<1>:f       {Compacted}
        mul (8|M0)               acc3.0<1>:f   r2.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@7}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r65.1<0;1,0>:ud   0x7:uw
        mul (8|M0)               acc0.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@7}
        mad (8|M0)               acc1.0<1>:f   r8.0<1;0>:f       acc3.0<1;0>:f     r27.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r10.0<1;0>:f      acc3.0<1;0>:f     r31.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r59.0<1>:f    r11.0<1;0>:f      acc3.0<1;0>:f     r35.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r2.0<1>:f     r20.0<1;0>:f      acc3.0<1;0>:f     r39.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r17.0<1>:f    r23.0<1;0>:f      acc3.0<1;0>:f     r43.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r18.0<1>:f    r24.0<1;0>:f      acc3.0<1;0>:f     r47.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r25.0<1;0>:f      acc3.0<1;0>:f     r51.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r58.0<1;0>:f      acc3.0<1;0>:f     r55.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r26.0<1>:f
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r30.0<1>:f
        mad (8|M0)               r3.0<1>:f     r59.0<1;0>:f      acc0.0<1;0>:f     r34.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r4.0<1>:f     r2.0<1;0>:f       acc0.0<1;0>:f     r38.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r8.0<1>:f     r17.0<1;0>:f      acc0.0<1;0>:f     r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r18.0<1;0>:f      acc0.0<1;0>:f     r46.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r13.0<1;0>:f      acc0.0<1;0>:f     r50.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f
        add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc1.0<1;1,0>:f
        add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc2.0<1;1,0>:f
        add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@7}
        add (8|M0)               r118.0<1>:f   r118.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@7}
        add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@7}
        add (8|M0)               r113.0<1>:f   r113.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r112.0<1>:f   r112.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r111.0<1>:f   r111.0<1;1,0>:f   acc0.0<1;1,0>:f
(~f1.1) goto (8|M0)                          L4616                  L4616
L4592:
(W)     add (1|M0)               r65.1<1>:d    r65.1<0;1,0>:d    1:w               {Compacted}
(W)     jmpi                                 L3240
L4616:
        join (8|M0)                          L6184
L4632:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud
        mov (8|M0)               r2.0<1>:ud    r115.0<1;1,0>:ud                 {F@7}
(W)     shl (1|M0)               r5.0<1>:d     r64.6<0;1,0>:d    5:w               {Compacted}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {A@2}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r5.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L4808                  L4808
L4768:
(W)     mul (1|M0)               r2.0<1>:f     r5.1<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     8192:w
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4808:
        join (8|M0)                          L6184
L4824:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$7.src}
        mov (8|M0)               r2.0<1>:ud    r116.0<1;1,0>:ud
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r5.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L4992                  L4992
L4952:
(W)     mul (1|M0)               r2.0<1>:f     r5.1<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     8196:w
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4992:
        join (8|M0)                          L6184
L5008:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$8.src}
        mov (8|M0)               r2.0<1>:ud    r117.0<1;1,0>:ud
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r5.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5176                  L5176
L5136:
(W)     mul (1|M0)               r2.0<1>:f     r5.1<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     8200:w
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5176:
        join (8|M0)                          L6184
L5192:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$9.src}
        mov (8|M0)               r2.0<1>:ud    r118.0<1;1,0>:ud
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r5.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5360                  L5360
L5320:
(W)     mul (1|M0)               r2.0<1>:f     r5.1<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     8204:w
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5360:
        join (8|M0)                          L6184
L5376:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$13.src}
        mov (8|M0)               r2.0<1>:ud    r114.0<1;1,0>:ud
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r5.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5544                  L5544
L5504:
(W)     mul (1|M0)               r2.0<1>:f     r5.1<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     8208:w
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5544:
        join (8|M0)                          L6184
L5560:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$1.src}
        mov (8|M0)               r2.0<1>:ud    r113.0<1;1,0>:ud
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r5.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5728                  L5728
L5688:
(W)     mul (1|M0)               r2.0<1>:f     r5.1<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     8212:w
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5728:
        join (8|M0)                          L6184
L5744:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$4.src}
        mov (8|M0)               r2.0<1>:ud    r112.0<1;1,0>:ud
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r5.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5912                  L5912
L5872:
(W)     mul (1|M0)               r2.0<1>:f     r5.1<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     8216:w
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5912:
        join (8|M0)                          L6184
L5928:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$11.src}
        mov (8|M0)               r2.0<1>:ud    r111.0<1;1,0>:ud
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r5.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L6096                  L6096
L6056:
(W)     mul (1|M0)               r2.0<1>:f     r5.1<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     8220:w
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6096:
        join (8|M0)                          L6184
L6112:
(W)     add (1|M0)               r5.0<1>:d     r64.6<0;1,0>:d    16:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r64.3<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L6184                  L6184
L6152:
(W)     mov (1|M0)               r64.6<1>:d    r5.0<0;1,0>:d
(W)     jmpi                                 L3056
L6184:
        join (8|M0)                          L8376
L6200:
        sync.allrd                           ($1,$3,$4,$7,$8,$9,$11,$13)
(W)     send.slm (1|M0)          r2       r62     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$2.src}
(W)     mov (2|M0)               r3.10<1>:ub   r62.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(~f0.0) goto (8|M0)                          L7304                  L7304
L6320:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r64.7<0;1,0>:ud   r75.0<1;1,0>:ud
(f1.1)  goto (8|M0)                          L6376                  L6376
L6352:
        mov (8|M0)               r124.0<1>:f   -inf:f                               {Compacted}
        goto (8|M0)                          L6376                  L6568
L6376:
        join (8|M0)                          L6568
L6392:
        mov (8|M0)               r119.0<1>:d   r75.0<1;1,0>:d
        mov (8|M0)               r124.0<1>:f   -inf:f                               {Compacted}
L6416:
        shl (8|M0)               r2.0<1>:d     r119.0<1;1,0>:d   5:w               {Compacted,I@1}
        add (8|M0)               r121.0<1>:d   r119.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r63.5<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r121.0<1;1,0>:ud  r64.3<0;1,0>:ud  {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w
        sync.nop                             null                             {Compacted,$6.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$12.dst}
        sel (8|M0)    (ge)f0.0   r124.0<1>:f   r124.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@1}
(~f1.0) goto (8|M0)                          L6568                  L6568
L6536:
        mov (8|M0)               r119.0<1>:d   r121.0<1;1,0>:d
(W)     jmpi                                 L6416
L6568:
        join (8|M0)                          L7304
L6584:
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud
        mov (8|M0)               r2.0<1>:f     r124.0<1;1,0>:f                  {Compacted,A@1}
        sync.allrd                           ($5,$6,$11)
(W)     send.slm (1|M0)          r9       r69     null:0  0x0            0x02108500           {$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r5.0<1>:ud    r4.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r8.0<1>:f     r7.0<0;1,0>:f     r7.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     sel (1|M0)    (ge)f0.0   r8.0<1>:f     r9.0<0;1,0>:f     r8.0<0;1,0>:f    {F@1}
(f1.1)  goto (8|M0)                          L6792                  L6792
L6768:
        mov (8|M0)               r123.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L6792                  L7048
L6792:
        join (8|M0)                          L7048
L6808:
        mov (8|M0)               r120.0<1>:d   r75.0<1;1,0>:d
        mov (8|M0)               r123.0<1>:f   0.0:f                               {Compacted}
L6832:
        sync.nop                             null                             {Compacted,$14.src}
        shl (8|M0)               r2.0<1>:d     r120.0<1;1,0>:d   5:w               {Compacted,I@1}
        add (8|M0)               r122.0<1>:d   r120.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r63.5<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r122.0<1;1,0>:ud  r64.3<0;1,0>:ud  {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -r8.0<0;1,0>:f   {Compacted,F@3}
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f
        math.exp (8|M0)          r4.0<1>:f     r3.0<1;1,0>:f                    {@1,$2}
        sync.nop                             null                             {Compacted,$2.dst}
        send.slm (8|M0)          null     r2      r4:1    0x0            0x02000504           {$14} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r123.0<1>:f   r123.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted}
(~f1.1) goto (8|M0)                          L7048                  L7048
L7016:
        mov (8|M0)               r120.0<1>:d   r122.0<1;1,0>:d
(W)     jmpi                                 L6832
L7048:
        join (8|M0)                          L7304
L7064:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$14.src}
        mov (8|M0)               r2.0<1>:ud    r123.0<1;1,0>:ud                 {F@1}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r8.1<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L7304                  L7304
L7192:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     -r8.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r7.0<1>:f     r3.0<0;1,0>:f                    {@1,$7}
(W)     send.slm (1|M0)          null     r68     r7:1    0x0            0x02008504           {$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          r4       r67     null:0  0x0            0x02108500           {$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mad (1|M0)               r5.0<1>:f     r8.1<0;0>:f       r7.0<0;0>:f       r4.0<0>:f        {Compacted,$8.dst}
(W)     send.slm (1|M0)          null     r67     r5:1    0x0            0x02008504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r69     r8:1    0x0            0x02008504           {$13} // wr:1+1, rd:0; store.slm.d32x1t.a32
L7304:
        join (8|M0)                          L8376
L7320:
        sync.nop                             null                             {Compacted,$14.src}
(W)     send.slm (1|M0)          r2       r62     null:0  0x0            0x0210001F           {$1} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                              {$6.src}
(W)     mov (2|M0)               r3.10<1>:ub   r62.11<0;1,0>:ub
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$1.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$4} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               r4.0<1>:ud    0x2840:uw                              {$10.src}
(W)     mov (1|M0)               r64.6<1>:d    0:w
        sync.allrd                           ($5,$6,$7)
(W)     send.slm (1|M0)          r7       r4      null:0  0x0            0x0210C500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mul (8|M0)               r78.0<1>:f    r78.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted,$11.dst}
        mul (8|M0)               r77.0<1>:f    r77.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r79.0<1>:f    r79.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r94.0<1>:f    r94.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r93.0<1>:f    r93.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r105.0<1>:f   r105.0<1;1,0>:f   r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r104.0<1>:f   r104.0<1;1,0>:f   r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r107.0<1>:f   r107.0<1;1,0>:f   r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r106.0<1>:f   r106.0<1;1,0>:f   r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r109.0<1>:f   r109.0<1;1,0>:f   r7.7<0;1,0>:f    {Compacted}
        mul (8|M0)               r108.0<1>:f   r108.0<1;1,0>:f   r7.7<0;1,0>:f    {Compacted}
L7616:
(W)     shl (1|M0)               r2.0<1>:d     r64.6<0;1,0>:d    2:w               {Compacted,I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     10336:w               {I@2}
(W)     send.slm (1|M0)          r4       r3      null:0  0x0            0x02108500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shl (1|M0)               r3.0<1>:d     r64.6<0;1,0>:d    5:w               {Compacted,$3.src}
(W)     add (1|M0)               r64.6<1>:d    r64.6<0;1,0>:d    1:w
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r64.2<0;1,0>:uw  {Compacted,$3.dst}
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r64.1<0;1,0>:d   {Compacted,$9.src}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     8192:w               {I@4}
        add3 (8|M0)              r7.0<1>:d     r5.0<0;0>:d       r64.5<0;0>:d      r66.0<1>:d       {A@1}
        add3 (8|M0)              r8.0<1>:d     r5.0<0;0>:d       r64.5<0;0>:d      r110.0<1>:d      {$13.src}
        sync.nop                             null                             {Compacted,$11.src}
        send.ugm (8|M0)          r9       r7      null:0  a0.0        0x22100900           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        send.ugm (8|M0)          r10      r8      null:0  a0.0        0x22100900           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        mov (8|M0)               r12.0<1>:d    r9.0<4;1,0>:ub                   {$12.dst}
        mov (8|M0)               r11.0<1>:d    r10.0<4;1,0>:ub                  {$0.dst}
        shl (8|M0)               r14.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted,I@2}
        shl (8|M0)               r16.0<1>:d    r12.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   4:w
        cmp (8|M0)    (gt)f1.0   null<1>:uw    r10.0<4;1,0>:ub   0x7:uw
        cmp (8|M0)    (eq)f1.1   null<1>:w     r10.0<4;1,0>:b    127:w
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    20:w               {Compacted,I@6}
        shl (8|M0)               r18.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted,I@4}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    28:w               {Compacted}
(W)     send.slm (1|M0)          r9       r4      null:0  0x0            0x0210C500           {$2} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mov (8|M0)               r2.0<1>:f     r10.0<4;1,0>:ub                  {Compacted}
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r14.0<1;0>:ud     r16.0<1;0>:ud     r64.2<0>:ud      // (s0|s1)&s2
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    1006632960:d               {I@4}
        bfn.0xE0 (8|M0)          r8.0<1>:ud    r18.0<1;0>:ud     r12.0<1;0>:ud     r64.2<0>:ud      {I@3} // (s0|s1)&s2
        mul (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     1.953125e-03:f               {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@3}
(f1.0)  mov (8|M0)               r2.0<1>:f     r11.0<1;1,0>:f                   {I@2}
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@1}
(f1.1)  mov (8|M0)               r2.0<1>:f     qnan(0x3FFFFF):f
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r64.6<0;1,0>:ud   r64.3<0;1,0>:ud  {F@3}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      acc0.0<1;0>:f     r9.0<0>:f        {Compacted,$2.dst}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      acc0.0<1;0>:f     r9.1<0>:f        {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r9.2<0>:f        {Compacted}
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      acc0.0<1;0>:f     r9.3<0>:f        {Compacted}
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      acc0.0<1;0>:f     r9.4<0>:f        {Compacted}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc0.0<1;0>:f     r9.5<0>:f        {Compacted}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     acc0.0<1;0>:f     r9.6<0>:f        {Compacted}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc0.0<1;0>:f     r9.7<0>:f        {Compacted}
        mad (8|M0)               r77.0<1>:f    r77.0<1;0>:f      acc1.0<1;0>:f     r9.0<0>:f        {Compacted}
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      acc1.0<1;0>:f     r9.1<0>:f        {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc1.0<1;0>:f     r9.2<0>:f        {Compacted}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc1.0<1;0>:f     r9.3<0>:f        {Compacted}
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      acc1.0<1;0>:f     r9.4<0>:f        {Compacted}
        mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     acc1.0<1;0>:f     r9.5<0>:f        {Compacted}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     acc1.0<1;0>:f     r9.6<0>:f        {Compacted}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc1.0<1;0>:f     r9.7<0>:f        {Compacted}
(f1.0)  goto.b (8|M0)                        L8232                  L7616
L8232:
        join (8|M0)                          L8376
L8248:
(W)     send.slm (1|M0)          r2       r62     null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r62.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$14.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     add (1|M0)               r64.0<1>:d    r64.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r64.0<0;1,0>:ud   r63.3<0;1,0>:ud  {I@1}
(f1.0)  goto.b (8|M0)                        L8376                  L2704
L8376:
        join (8|M0)                          L10848
L8392:
(W)     shl (1|M0)               r6.3<1>:d     r63.2<0;1,0>:d    3:w
        shl (8|M0)               r125.0<1>:d   r1.0<1;1,0>:uw    3:w
(W)     mul (1|M0)               acc0.0<1>:d   r6.3<0;1,0>:d     r6.4<0;1,0>:uw   {I@2}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mach (1|M0)              r4.0<1>:d     r6.3<0;1,0>:d     r6.2<0;1,0>:d    {$10.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     add3 (1|M0)              r5.0<1>:d     r4.0<0;0>:d       r63.1<0;0>:d      r63.0<0>:d       {I@2}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w
(W)     mul (1|M0)               r6.5<1>:d     r5.0<0;1,0>:d     1032:w               {Compacted,I@2}
        sync.allrd                           ($1,$3,$4,$8,$11,$13)
        mov (8|M0)               r2.0<1>:ud    r78.0<1;1,0>:ud                  {$7.src}
        sync.allrd                           ($2,$6,$15)
        mov (8|M0)               r3.0<1>:ud    r77.0<1;1,0>:ud                  {$0.src}
        sync.allrd                           ($5,$7)
        add (8|M0)               r7.0<1>:d     r6.5<0;1,0>:d     r125.0<1;1,0>:d  {Compacted,I@3}
        mov (8|M0)               r18.0<1>:ud   r88.0<1;1,0>:ud
        send.ugm (8|M0)          null     r7      r2:2    a0.0        0x22001504           {ExBSO,A@2,$10} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r19.0<1>:f    r79.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r16.0<1>:f    r90.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r17.0<1>:f    r89.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r14.0<1>:f    r92.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r15.0<1>:f    r91.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r12.0<1>:f    r94.0<1;1,0>:f                   {Compacted,$12.src}
        mov (8|M0)               r13.0<1>:f    r93.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r10.0<1>:f    r105.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r11.0<1>:f    r104.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r8.0<1>:f     r107.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r9.0<1>:f     r106.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r126.0<1>:f   r109.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r127.0<1>:f   r108.0<1;1,0>:f                  {Compacted}
(~f0.1) goto (8|M0)                          L8896                  L8896
L8768:
(W)     mov (1|M0)               r2.0<1>:ud    0x2820:uw                              {$10.src}
(W)     mov (1|M0)               r4.0<1>:ud    0x2800:uw
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.5<0;1,0>:d     1024:w
        sync.nop                             null                             {Compacted,$15.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$14.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L8896:
        join (8|M0)                          L10848
L8912:
(W)     add (1|M0)               r2.0<1>:d     r6.3<0;1,0>:d     1:w               {Compacted,$10.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     1:w
(W)     add3 (1|M0)              r3.0<1>:d     r4.0<0;0>:d       r63.1<0;0>:d      r63.0<0>:d       {I@2}
(W)     mul (1|M0)               r6.5<1>:d     r3.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$0.src}
        add (8|M0)               r7.0<1>:d     r6.5<0;1,0>:d     r125.0<1;1,0>:d  {Compacted,I@1}
        send.ugm (8|M0)          null     r7      r18:2   a0.0        0x22001504           {ExBSO,A@1,$1} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L9168                  L9168
L9040:
(W)     mov (1|M0)               r2.0<1>:ud    0x2824:uw
(W)     mov (1|M0)               r4.0<1>:ud    0x2804:uw
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.5<0;1,0>:d     1024:w               {$1.src}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$2.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L9168:
        join (8|M0)                          L10848
L9184:
(W)     add (1|M0)               r2.0<1>:d     r6.3<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     2:w
(W)     add3 (1|M0)              r3.0<1>:d     r4.0<0;0>:d       r63.1<0;0>:d      r63.0<0>:d       {I@2}
(W)     mul (1|M0)               r6.5<1>:d     r3.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.allrd                           ($1,$4)
        add (8|M0)               r7.0<1>:d     r6.5<0;1,0>:d     r125.0<1;1,0>:d  {Compacted,I@1}
        send.ugm (8|M0)          null     r7      r16:2   a0.0        0x22001504           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L9448                  L9448
L9320:
(W)     mov (1|M0)               r2.0<1>:ud    0x2828:uw
(W)     mov (1|M0)               r4.0<1>:ud    0x2808:uw
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.5<0;1,0>:d     1024:w               {$5.src}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$6.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L9448:
        join (8|M0)                          L10848
L9464:
(W)     add (1|M0)               r2.0<1>:d     r6.3<0;1,0>:d     3:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     3:w
(W)     add3 (1|M0)              r3.0<1>:d     r4.0<0;0>:d       r63.1<0;0>:d      r63.0<0>:d       {I@2}
(W)     mul (1|M0)               r6.5<1>:d     r3.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.allrd                           ($5,$8)
        add (8|M0)               r7.0<1>:d     r6.5<0;1,0>:d     r125.0<1;1,0>:d  {Compacted,I@1}
        send.ugm (8|M0)          null     r7      r14:2   a0.0        0x22001504           {ExBSO,A@1,$9} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L9728                  L9728
L9600:
(W)     mov (1|M0)               r2.0<1>:ud    0x282C:uw
(W)     mov (1|M0)               r4.0<1>:ud    0x280C:uw
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.5<0;1,0>:d     1024:w               {$9.src}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$10.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L9728:
        join (8|M0)                          L10848
L9744:
(W)     add (1|M0)               r2.0<1>:d     r6.3<0;1,0>:d     4:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     4:w
(W)     add3 (1|M0)              r3.0<1>:d     r4.0<0;0>:d       r63.1<0;0>:d      r63.0<0>:d       {I@2}
(W)     mul (1|M0)               r6.5<1>:d     r3.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.allrd                           ($9,$12)
        add (8|M0)               r7.0<1>:d     r6.5<0;1,0>:d     r125.0<1;1,0>:d  {Compacted,I@1}
        send.ugm (8|M0)          null     r7      r12:2   a0.0        0x22001504           {ExBSO,A@1,$13} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L10008                  L10008
L9880:
(W)     mov (1|M0)               r2.0<1>:ud    0x2830:uw
(W)     mov (1|M0)               r4.0<1>:ud    0x2810:uw
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.5<0;1,0>:d     1024:w               {$13.src}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$14.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L10008:
        join (8|M0)                          L10848
L10024:
(W)     add (1|M0)               r2.0<1>:d     r6.3<0;1,0>:d     5:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     5:w
(W)     add3 (1|M0)              r3.0<1>:d     r4.0<0;0>:d       r63.1<0;0>:d      r63.0<0>:d       {I@2}
(W)     mul (1|M0)               r6.5<1>:d     r3.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.allrd                           ($0,$13)
        add (8|M0)               r7.0<1>:d     r6.5<0;1,0>:d     r125.0<1;1,0>:d  {Compacted,I@1}
        send.ugm (8|M0)          null     r7      r10:2   a0.0        0x22001504           {ExBSO,A@1,$1} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L10288                  L10288
L10160:
(W)     mov (1|M0)               r2.0<1>:ud    0x2834:uw
(W)     mov (1|M0)               r4.0<1>:ud    0x2814:uw
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.5<0;1,0>:d     1024:w               {$1.src}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$2.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L10288:
        join (8|M0)                          L10848
L10304:
(W)     add (1|M0)               r2.0<1>:d     r6.3<0;1,0>:d     6:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     6:w
(W)     add3 (1|M0)              r3.0<1>:d     r4.0<0;0>:d       r63.1<0;0>:d      r63.0<0>:d       {I@2}
(W)     mul (1|M0)               r6.5<1>:d     r3.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.allrd                           ($1,$4)
        add (8|M0)               r7.0<1>:d     r6.5<0;1,0>:d     r125.0<1;1,0>:d  {Compacted,I@1}
        send.ugm (8|M0)          null     r7      r8:2    a0.0        0x22001504           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L10568                  L10568
L10440:
(W)     mov (1|M0)               r2.0<1>:ud    0x2838:uw
(W)     mov (1|M0)               r4.0<1>:ud    0x2818:uw
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.5<0;1,0>:d     1024:w               {$5.src}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$6.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L10568:
        join (8|M0)                          L10848
L10584:
(W)     add (1|M0)               r2.0<1>:d     r6.3<0;1,0>:d     7:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r6.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r6.2<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     7:w
(W)     add3 (1|M0)              r3.0<1>:d     r4.0<0;0>:d       r63.1<0;0>:d      r63.0<0>:d       {I@2}
(W)     mul (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.allrd                           ($5,$8)
        add (8|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r125.0<1;1,0>:d  {Compacted,I@1}
        send.ugm (8|M0)          null     r7      r126:2  a0.0        0x22001504           {ExBSO,A@1,$9} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L10848                  L10848
L10720:
(W)     mov (1|M0)               r2.0<1>:ud    0x283C:uw
(W)     mov (1|M0)               r4.0<1>:ud    0x281C:uw
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.0<0;1,0>:d     1024:w               {$9.src}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$10.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L10848:
        join (8|M0)                          L10864
L10864:
(W)     mov (8|M0)               r127.0<1>:f   r62.0<1;1,0>:f                   {Compacted,$9.src}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L10888:
(W)     mov (16|M0)              null<1>:ud    0xDB8444A0:ud
(W)     mov (16|M0)              null<1>:ud    0xEC54E7B4:ud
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
