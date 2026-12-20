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
(W)     mov (8|M0)               r104.0<1>:ud  r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:ud    r104.6<0;1,0>:d   4:w               {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r104.6<0;1,0>:d   r5.4<0;1,0>:uw
(W)     mach (1|M0)              r14.0<1>:d    r104.6<0;1,0>:d   r5.2<0;1,0>:d
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x22108500           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.7<0;1,0>:d     0:w
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r14.0<0;1,0>:d    3:w               {Compacted,I@2}
(W)     mov (1|M0)               r77.5<1>:d    r104.1<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
(W)     mov (1|M0)               r76.0<1>:d    r104.7<0;1,0>:d
(W)     mach (1|M0)              r79.0<1>:d    r2.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r77.4<1>:d    r4.0<0;1,0>:d                    {$3.dst}
(W)     add (1|M0)               r5.0<1>:d     r77.4<0;1,0>:d    64:w               {Compacted,I@1}
(W)     shr (1|M0)               r76.2<1>:ud   r5.0<0;1,0>:ud    6:w               {I@1}
(~f0.1) goto (8|M0)                          L560                  L560
L528:
(W)     mov (1|M0)               r76.1<1>:d    -1:w
        goto (8|M0)                          L560                  L1008
L560:
        join (8|M0)                          L1008
L576:
(W)     add (1|M0)               r2.0<1>:d     r76.2<0;1,0>:d    r5.7<0;1,0>:d    {I@5}
(W)     add3 (1|M0)              r2.1<1>:d     r76.2<0;0>:d      r5.7<0;0>:d       -1:w
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r5.7<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r3.2<1>:f     r2.1<0;1,0>:ud                   {I@2}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r3.3<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.2<1>:ud    r4.0<0;1,0>:f
(W)     mov (1|M0)               r8.0<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r3.2<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.7<0;1,0>:d     -r2.2<0;1,0>:d   {I@2}
(W)     add3 (1|M0)              r3.1<1>:d     r2.0<0;0>:d       -r8.0<0;0>:d      -1:w               {I@2}
(W)     mov (1|M0)               r6.5<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r9.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r9.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r6.6<1>:f     r6.5<0;1,0>:ud                   {I@1}
(W)     mad (1|M0)               r6.7<1>:f     r3.2<0;0>:f       r6.6<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r9.1<0;0>:f       r6.6<0;0>:f       -r9.0<0>:f
(W)     add (1|M0)               r7.0<1>:f     r6.7<0;1,0>:f     r2.1<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r6.5<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r5.14<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r8.0<1>:d     r11.1<0;1,0>:d    r5.7<0;1,0>:d
(W)     add3 (1|M0)              r12.0<1>:d    r2.0<0;0>:d       -r8.0<0;0>:d      -1:w               {I@1}
(W)     cmp (1|M0)    (ge)f0.0   r13.0<1>:ud   r12.0<0;1,0>:ud   r5.7<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r76.1<1>:d    r11.0<0;0>:d      r6.5<0;0>:d       -r13.0<0>:d      {I@1}
L1008:
        join (8|M0)                          L1024
L1024:
(W)     mul (1|M0)               acc0.0<1>:d   r76.0<0;1,0>:d    r76.2<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r77.0<1>:d    r76.0<0;1,0>:d    r76.1<0;1,0>:d   {Compacted}
        mov (8|M0)               r106.0<1>:d   r1.0<1;1,0>:uw
(W)     add (1|M0)               r2.0<1>:d     r77.0<0;1,0>:d    r76.1<0;1,0>:d   {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r77.3<1>:ud   r76.2<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r77.0<0;1,0>:ud   r77.3<0;1,0>:ud  {I@1}
(f0.0)  goto (8|M0)                          L1296                  L1296
L1112:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw
(~f1.1) goto (8|M0)                          L1296                  L16768
L1144:
(W)     shl (1|M0)               r2.0<1>:d     r77.5<0;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:d     1024:w
        or (8|M0)                r4.0<1>:d     r2.0<0;1,0>:d     r106.0<1;1,0>:d  {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     mul (8|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r4.0<1>:d     r4.0<1;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        mov (8|M0)               r9.0<1>:f     -inf:f                               {Compacted}
        add3 (8|M0)              r8.0<1>:d     r79.0<0;0>:d      r4.0<1;0>:d       r76.0<0>:d       {I@1}
        mov (8|M0)               r10.0<1>:d    0:w
        mad (8|M0)               r7.0<1>:d     r3.0<0;0>:w       r8.0<1;0>:d       1032:w               {I@2}
        send.ugm (8|M0)          null     r7      r9:2    a0.0        0x22001504           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
        goto (8|M0)                          L1296                  L16768
L1296:
        join (8|M0)                          L16768
L1312:
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x200:uw
(W)     mov (8|M0)               r13.0<1>:w    0x76543210:v
(~f1.0) goto (8|M0)                          L2160                  L2160
L1360:
(W)     add (1|M0)               r2.0<1>:d     r14.0<0;1,0>:d    r77.5<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.4<1>:d     r2.0<0;1,0>:d     9:w               {Compacted,I@2}
        shl (8|M0)               r4.0<1>:w     r1.0<1;1,0>:w     4:w
        or (8|M0)                acc0.0<1>:d   r6.4<0;1,0>:d     r106.0<1;1,0>:d  {I@2}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x180:uw
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   4:w
        mov (8|M0)               r11.0<1>:ud   r4.0<1;1,0>:uw                   {I@4}
        send.ugm (8|M0)          r7       r3      null:0  a0.0        0x22403500           {ExBSO,A@2,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          null     r11     r7:4    0x0            0x02003504           {A@1,$6} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.1) goto (8|M0)                          L1904                  L1904
L1520:
        add (8|M0)               acc0.0<1>:d   r106.0<1;1,0>:d   128:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        or (8|M0)                acc2.0<1>:d   acc0.0<1;1,0>:d   r6.4<0;1,0>:d
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   4:w
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w
        sync.nop                             null                             {Compacted,$6.src}
        send.ugm (8|M0)          r7       r3      null:0  a0.0        0x22403500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          null     r2      r7:4    0x0            0x02003504           {A@1,$7} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.0) goto (8|M0)                          L1904                  L1904
L1664:
        add (8|M0)               acc0.0<1>:d   r106.0<1;1,0>:d   256:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        or (8|M0)                acc2.0<1>:d   acc0.0<1;1,0>:d   r6.4<0;1,0>:d
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   4:w
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w               {$7.src}
        send.ugm (8|M0)          r7       r3      null:0  a0.0        0x22403500           {ExBSO,A@2,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          null     r2      r7:4    0x0            0x02003504           {A@1,$8} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f1.1) goto (8|M0)                          L1904                  L1904
L1800:
        add (8|M0)               acc0.0<1>:d   r106.0<1;1,0>:d   384:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        or (8|M0)                acc2.0<1>:d   acc0.0<1;1,0>:d   r6.4<0;1,0>:d
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w               {$8.src}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   4:w
        send.ugm (8|M0)          r7       r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          null     r2      r7:4    0x0            0x02003504           {$9} // wr:1+4, rd:0; store.slm.d32x4.a32
L1904:
        join (8|M0)                          L2160
L1920:
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw
(~f1.0) goto (8|M0)                          L2160                  L2160
L1952:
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
L2160:
        join (8|M0)                          L16768
L2176:
(W)     mul (1|M0)               r76.4<1>:d    r5.2<0;1,0>:d     144:w
        sync.allrd                           ($7,$8,$9)
(W)     send.slm (1|M0)          r2       r104    null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r104.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        mov (8|M0)               r112.0<1>:d   r13.0<1;1,0>:uw
(W)     mov (1|M0)               r76.2<1>:d    r104.8<0;1,0>:ub
(W)     cmp (8|M0)    (lt)f1.0   null<1>:uw    r104.8<0;1,0>:ub  0x8:uw
        shl (8|M0)               r111.0<1>:d   r112.0<1;1,0>:d   4:w               {Compacted,I@3}
(W)     mul (1|M0)               r76.3<1>:d    r77.5<0;1,0>:d    144:w
        shr (8|M0)               r4.0<1>:ud    r106.0<1;1,0>:ud  3:w               {$10.src}
(W)     shl (1|M0)               r76.1<1>:d    r76.2<0;1,0>:d    2:w               {I@5}
        and (8|M0)               r110.0<1>:d   r111.0<1;1,0>:d   16:w               {Compacted,I@4}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r13.0<1;1,0>:w    0:w
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r77.12<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
(W)     add (1|M0)               r77.1<1>:d    r76.3<0;1,0>:d    r5.4<0;1,0>:d    {I@6}
        add (8|M0)               r115.0<1>:d   r4.0<1;1,0>:d     128:w               {Compacted,I@6}
(W)     or (1|M0)                r81.0<1>:d    r76.1<0;1,0>:d    10240:w               {I@6}
(W)     add (1|M0)               r83.0<1>:d    r76.1<0;1,0>:d    10304:w
(W)     add (1|M0)               r80.0<1>:d    r76.1<0;1,0>:d    10272:w
        or (8|M0)                r109.0<1>:d   r110.0<1;1,0>:d   4:w               {Compacted,I@7}
        or (8|M0)                r108.0<1>:d   r110.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                r107.0<1>:d   r110.0<1;1,0>:d   12:w               {Compacted}
L2656:
(W)     shl (1|M0)               r76.7<1>:d    r77.0<0;1,0>:d    6:w               {Compacted}
(W)     mov (1|M0)               r76.5<1>:f    -7.052966e-38:f                               {Compacted}
(W)     add3 (1|M0)              r77.2<1>:d    r77.4<0;0>:d      -r76.7<0;0>:d     1:w               {I@1}
(W)     sel (1|M0)    (lt)f0.0   r76.6<1>:ud   r77.2<0;1,0>:ud   0x40:uw              {I@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r76.6<0;1,0>:ud   r76.2<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L6960                  L6960
L2736:
(W)     mov (1|M0)               r6.5<1>:d     r76.2<0;1,0>:d                   {$15.src}
L2752:
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r2.0<1>:d     r76.7<0;1,0>:d    r6.5<0;1,0>:d    {I@1}
        mov (8|M0)               r123.0<1>:ud  0x0:ud
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r76.8<0;1,0>:uw  {Compacted,I@2}
        sync.nop                             null                             {Compacted,$0.src}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r76.4<0;1,0>:d   {Compacted,$14.src}
        mov (8|M0)               r122.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r121.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r120.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r119.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r118.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r117.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r116.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r6.0<1>:d     0:w
(W)     add3 (1|M0)              r6.4<1>:d     r3.0<0;0>:d       r76.3<0;0>:d      r5.3<0>:d        {I@2}
L2904:
(W)     shl (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     3:w               {Compacted,I@2}
(W)     or (1|M0)                r2.1<1>:d     r6.0<0;1,0>:d     1:w               {Compacted}
        add (8|M0)               r4.0<1>:d     r2.0<0;1,0>:d     r112.0<1;1,0>:d  {Compacted,I@2}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     3:w               {Compacted,I@2}
        sync.allrd                           ($5,$6)
        shl (8|M0)               r7.0<1>:d     r4.0<1;1,0>:d     1:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r3.0<0;1,0>:d     r112.0<1;1,0>:d  {Compacted,I@3}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    2:w
        and (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     -4:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$11.src}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted,I@3}
        add3 (8|M0)              r4.0<1>:d     r4.0<1;0>:d       r6.4<0;0>:d       128:w               {I@3}
        add (8|M0)               r7.0<1>:d     r6.4<0;1,0>:d     acc0.0<1;1,0>:d
        sync.nop                             null                             {Compacted,$12.src}
        send.ugm (8|M0)          r11      r4      null:0  a0.0        0x22100900           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        send.ugm (8|M0)          r10      r7      null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    2:w
        and (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     -4:w               {Compacted}
        add3 (8|M0)              r8.0<1>:d     r8.0<1;0>:d       r6.4<0;0>:d       128:w               {I@2}
        add (8|M0)               r9.0<1>:d     r6.4<0;1,0>:d     acc0.0<1;1,0>:d
        send.ugm (8|M0)          r12      r8      null:0  a0.0        0x22100900           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        send.ugm (8|M0)          r3       r9      null:0  a0.0        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     shl (1|M0)               r4.0<1>:d     r6.0<0;1,0>:d     7:w               {Compacted,$3.src}
(W)     shl (1|M0)               r5.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,$1.src}
        add (8|M0)               r18.0<1>:d    r111.0<1;1,0>:d   r4.0<0;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r19.0<1>:d    r111.0<1;0>:d     r4.0<0;0>:d       1024:w
        add3 (8|M0)              r22.0<1>:d    r111.0<1;0>:d     r4.0<0;0>:d       2048:w
        add3 (8|M0)              r23.0<1>:d    r111.0<1;0>:d     r4.0<0;0>:d       3072:w
        add3 (8|M0)              r24.0<1>:d    r111.0<1;0>:d     r4.0<0;0>:d       4096:w
        add3 (8|M0)              r25.0<1>:d    r111.0<1;0>:d     r4.0<0;0>:d       5120:w
        add3 (8|M0)              r26.0<1>:d    r111.0<1;0>:d     r4.0<0;0>:d       6144:w
        add3 (8|M0)              r27.0<1>:d    r111.0<1;0>:d     r4.0<0;0>:d       7168:w
        send.slm (8|M0)          r34      r18     null:0  0x0            0x02403500           {A@7,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r38      r19     null:0  0x0            0x02403500           {A@7,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r42      r22     null:0  0x0            0x02403500           {A@6,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r46      r23     null:0  0x0            0x02403500           {A@5,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r50      r24     null:0  0x0            0x02403500           {A@4,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r54      r25     null:0  0x0            0x02403500           {A@3,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r58      r26     null:0  0x0            0x02403500           {A@2,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r62      r27     null:0  0x0            0x02403500           {A@1,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        mov (8|M0)               r13.0<1>:d    r11.0<4;1,0>:ub                  {$3.dst}
        shr (8|M0)               r16.0<1>:ud   r10.0<1;1,0>:ud   r107.0<1;1,0>:d  {$4.dst}
        cmp (8|M0)    (gt)f1.0   null<1>:uw    r11.0<4;1,0>:ub   0x7:uw
        shr (8|M0)               r17.0<1>:ud   r10.0<1;1,0>:ud   r108.0<1;1,0>:d
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    20:w               {Compacted,I@4}
        and (8|M0)               acc0.0<1>:d   r16.0<1;1,0>:d    15:w               {Compacted,I@4}
        mov (8|M0)               r14.0<1>:f    r11.0<4;1,0>:ub                  {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r11.0<4;1,0>:b    127:w
        shr (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud   r109.0<1;1,0>:d  {$7.src}
        and (8|M0)               acc2.0<1>:d   r17.0<1;1,0>:d    15:w               {Compacted,I@5}
        mov (8|M0)               r15.0<1>:d    r12.0<4;1,0>:ub                  {$7.dst}
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1006632960:d               {I@6}
        shr (8|M0)               r20.0<1>:ud   r3.0<1;1,0>:ud    r107.0<1;1,0>:d  {$8.dst}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   22:w
        shl (8|M0)               r16.0<1>:d    acc0.0<1;1,0>:d   28:w
        shr (8|M0)               r28.0<1>:ud   r10.0<1;1,0>:ud   r110.0<1;1,0>:d
        cmp (8|M0)    (gt)f1.1   null<1>:uw    r12.0<4;1,0>:ub   0x7:uw
        shr (8|M0)               r21.0<1>:ud   r3.0<1;1,0>:ud    r108.0<1;1,0>:d
        mul (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.953125e-03:f               {Compacted,F@1}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     15:w               {Compacted,I@7}
        shl (8|M0)               r30.0<1>:d    acc2.0<1;1,0>:d   22:w
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    20:w               {Compacted,I@7}
        and (8|M0)               acc0.0<1>:d   r20.0<1;1,0>:d    15:w               {Compacted,I@7}
        bfn.0xE0 (8|M0)          r29.0<1>:ud   r7.0<1;0>:ud      r16.0<1;0>:ud     r76.5<0>:ud      {I@7} // (s0|s1)&s2
(f1.0)  mov (8|M0)               r14.0<1>:f    r13.0<1;1,0>:f
        shl (8|M0)               r17.0<1>:d    acc2.0<1;1,0>:d   28:w
        add3 (8|M0)              r10.0<1>:d    r111.0<1;0>:d     r5.0<0;0>:d       1024:w
        add (8|M0)               r7.0<1>:d     r111.0<1;1,0>:d   r5.0<0;1,0>:d    {Compacted}
        mov (8|M0)               r9.0<1>:f     r12.0<4;1,0>:ub                  {Compacted}
        shr (8|M0)               r4.0<1>:ud    r3.0<1;1,0>:ud    r109.0<1;1,0>:d
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    15:w               {Compacted,I@7}
        sync.nop                             null                             {Compacted,$9.src}
        shl (8|M0)               r18.0<1>:d    r8.0<1;1,0>:d     22:w               {Compacted,I@7}
        add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    1006632960:d               {I@7}
        shl (8|M0)               r11.0<1>:d    acc0.0<1;1,0>:d   22:w
        cmp (8|M0)    (eq)f1.0   null<1>:w     r12.0<4;1,0>:b    127:w               {F@2}
        sync.nop                             null                             {Compacted,$10.src}
        mul (8|M0)               r19.0<1>:f    r29.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
(~f0.1) sel (8|M0)               r13.0<1>:f    r14.0<1;1,0>:f    qnan(0x3FFFFF):f
        bfn.0xE0 (8|M0)          r16.0<1>:ud   r30.0<1;0>:ud     r17.0<1;0>:ud     r76.5<0>:ud      {I@7} // (s0|s1)&s2
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w               {Compacted}
        shl (8|M0)               r20.0<1>:d    acc0.0<1;1,0>:d   28:w
        send.slm (8|M0)          r70      r10     null:0  0x0            0x02403500           {$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r66      r7      null:0  0x0            0x02403500           {A@7,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        shr (8|M0)               r24.0<1>:ud   r3.0<1;1,0>:ud    r110.0<1;1,0>:d  {$0.src}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.953125e-03:f               {Compacted,F@3}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted,I@7}
        sync.nop                             null                             {Compacted,$5.src}
        shl (8|M0)               r26.0<1>:d    r21.0<1;1,0>:d    22:w               {Compacted,I@7}
        shl (8|M0)               r14.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted,F@2}
        sync.nop                             null                             {Compacted,$13.src}
        mul (8|M0)               r22.0<1>:f    r16.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@7}
        bfn.0xE0 (8|M0)          r17.0<1>:ud   r18.0<1;0>:ud     r8.0<1;0>:ud      r76.5<0>:ud      {I@6} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r12.0<1>:ud   r11.0<1;0>:ud     r20.0<1;0>:ud     r76.5<0>:ud      {I@6} // (s0|s1)&s2
(f1.1)  mov (8|M0)               r9.0<1>:f     r15.0<1;1,0>:f
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    15:w               {Compacted,I@7}
        sync.nop                             null                             {Compacted,$15.src}
        shl (8|M0)               r23.0<1>:d    r4.0<1;1,0>:d     22:w               {Compacted,I@7}
        mul (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,F@3}
        sync.nop                             null                             {Compacted,$3.src}
        mul (8|M0)               r10.0<1>:f    r17.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@6}
        mul (8|M0)               r20.0<1>:f    r12.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@5}
(~f1.0) sel (8|M0)               r3.0<1>:f     r9.0<1;1,0>:f     qnan(0x3FFFFF):f               {F@5}
        bfn.0xE0 (8|M0)          r11.0<1>:ud   r26.0<1;0>:ud     r21.0<1;0>:ud     r76.5<0>:ud      {I@4} // (s0|s1)&s2
        sync.nop                             null                             {Compacted,$4.src}
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r14.0<1;0>:ud     r28.0<1;0>:ud     r76.5<0>:ud      {I@4} // (s0|s1)&s2
        mul (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r16.0<1>:f    acc3.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r18.0<1>:f    acc3.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$1.src}
        mul (8|M0)               r25.0<1>:f    acc3.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r29.0<1>:f    acc3.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r19.0<1>:f    acc3.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$5.dst}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     28:w               {Compacted}
        mul (8|M0)               r9.0<1>:f     acc3.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               r21.0<1>:f    acc3.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,I@3}
        shl (8|M0)               r30.0<1>:d    r24.0<1;1,0>:d    22:w               {Compacted}
        mul (8|M0)               acc3.0<1>:f   r20.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@7}
        mul (8|M0)               r14.0<1>:f    r11.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@3}
        mul (8|M0)               acc2.0<1>:f   r10.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r22.0<1>:f    r7.0<1;1,0>:f     8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r12.0<1>:ud   r23.0<1;0>:ud     r4.0<1;0>:ud      r76.5<0>:ud      {I@2} // (s0|s1)&s2
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    28:w               {Compacted}
        mad (8|M0)               r26.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r36.0<1>:f
        mad (8|M0)               r31.0<1>:f    r16.0<1;0>:f      acc0.0<1;0>:f     r40.0<1>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r18.0<1;0>:f      acc0.0<1;0>:f     r44.0<1>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r9.0<1;0>:f       acc0.0<1;0>:f     r48.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r74.0<1>:f    r25.0<1;0>:f      acc0.0<1;0>:f     r52.0<1>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r29.0<1;0>:f      acc0.0<1;0>:f     r56.0<1>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    r19.0<1;0>:f      acc0.0<1;0>:f     r60.0<1>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r21.0<1;0>:f      acc0.0<1;0>:f     r64.0<1>:f       {Compacted,I@2}
        mul (8|M0)               r7.0<1>:f     acc3.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r20.0<1>:f    r12.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r11.0<1>:ud   r30.0<1;0>:ud     r24.0<1;0>:ud     r76.5<0>:ud      {I@1} // (s0|s1)&s2
        mul (8|M0)               r8.0<1>:f     acc3.0<1;1,0>:f   r73.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               acc1.0<1>:f   r22.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r10.0<1>:f    r26.0<1;0>:f      acc2.0<1;0>:f     r35.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r31.0<1;0>:f      acc2.0<1;0>:f     r39.0<1>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r32.0<1;0>:f      acc2.0<1;0>:f     r43.0<1>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r33.0<1;0>:f      acc2.0<1;0>:f     r47.0<1>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r74.0<1;0>:f      acc2.0<1;0>:f     r51.0<1>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r15.0<1;0>:f      acc2.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r75.0<1;0>:f      acc2.0<1;0>:f     r59.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r4.0<1;0>:f       acc2.0<1;0>:f     r63.0<1>:f       {Compacted}
        mul (8|M0)               acc2.0<1>:f   r20.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@7}
        mul (8|M0)               r14.0<1>:f    r11.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@1}
        mad (8|M0)               r24.0<1>:f    r7.0<1;0>:f       acc0.0<1;0>:f     r68.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r8.0<1;0>:f       acc0.0<1;0>:f     r72.0<1>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r34.0<1>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r9.0<1;0>:f       acc1.0<1;0>:f     r38.0<1>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r18.0<1;0>:f      acc1.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r25.0<1;0>:f      acc1.0<1;0>:f     r46.0<1>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r29.0<1;0>:f      acc1.0<1;0>:f     r50.0<1>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r27.0<1;0>:f      acc1.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r19.0<1;0>:f      acc1.0<1;0>:f     r58.0<1>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r12.0<1;0>:f      acc1.0<1;0>:f     r62.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r24.0<1;0>:f      acc2.0<1;0>:f     r67.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r13.0<1;0>:f      acc2.0<1;0>:f     r71.0<1>:f       {Compacted,F@7}
        add3 (8|M0)              r16.0<1>:d    r111.0<1;0>:d     r5.0<0;0>:d       4096:w
        add (8|M0)               r7.0<1>:f     r116.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r25.0<1>:f    r121.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,F@7}
        add3 (8|M0)              r14.0<1>:d    r111.0<1;0>:d     r5.0<0;0>:d       3072:w               {F@5}
        add3 (8|M0)              r13.0<1>:d    r111.0<1;0>:d     r5.0<0;0>:d       2048:w               {F@3}
        add3 (8|M0)              r24.0<1>:d    r111.0<1;0>:d     r5.0<0;0>:d       6144:w
        add3 (8|M0)              r22.0<1>:d    r111.0<1;0>:d     r5.0<0;0>:d       5120:w               {F@2}
        add3 (8|M0)              r15.0<1>:d    r111.0<1;0>:d     r5.0<0;0>:d       7168:w               {F@1}
        send.slm (8|M0)          r42      r16     null:0  0x0            0x02403500           {A@6,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r38      r14     null:0  0x0            0x02403500           {A@5,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r34      r13     null:0  0x0            0x02403500           {A@4,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r50      r24     null:0  0x0            0x02403500           {A@3,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r46      r22     null:0  0x0            0x02403500           {A@2,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r12.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r66.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r20.0<1;0>:f      acc1.0<1;0>:f     r70.0<1>:f       {Compacted}
        send.slm (8|M0)          r66      r15     null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r8.0<1>:f     r117.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               r19.0<1>:f    r123.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted}
        add (8|M0)               r116.0<1>:f   r7.0<1;1,0>:f     r12.0<1;1,0>:f   {Compacted}
        add (8|M0)               r117.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@3}
        mul (8|M0)               r4.0<1>:f     acc3.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r11.0<1>:f    acc3.0<1;1,0>:f   r53.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r8.0<1>:f     acc3.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r3.0<1>:f     acc3.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r7.0<1>:f     acc3.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$3.dst}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.1<0;1,0>:ud    0x7:uw
        mad (8|M0)               r20.0<1>:f    r4.0<1;0>:f       acc0.0<1;0>:f     r36.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    r8.0<1;0>:f       acc0.0<1;0>:f     r40.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r14.0<1>:f    r3.0<1;0>:f       acc0.0<1;0>:f     r44.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r16.0<1>:f    r7.0<1;0>:f       acc0.0<1;0>:f     r48.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r22.0<1>:f    r11.0<1;0>:f      acc0.0<1;0>:f     r52.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r68.0<1>:f
        add (8|M0)               r9.0<1>:f     r118.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted}
        add (8|M0)               r10.0<1>:f    r119.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   r20.0<1;0>:f      acc2.0<1;0>:f     r35.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r26.0<1>:f    r13.0<1;0>:f      acc2.0<1;0>:f     r39.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r29.0<1>:f    r14.0<1;0>:f      acc2.0<1;0>:f     r43.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r30.0<1>:f    r16.0<1;0>:f      acc2.0<1;0>:f     r47.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r31.0<1>:f    r22.0<1;0>:f      acc2.0<1;0>:f     r51.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r17.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r67.0<1>:f
        add (8|M0)               r18.0<1>:f    r120.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted}
        add (8|M0)               r27.0<1>:f    r122.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc1.0<1;0>:f     r34.0<1>:f
        mad (8|M0)               acc2.0<1>:f   r26.0<1;0>:f      acc1.0<1;0>:f     r38.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r29.0<1;0>:f      acc1.0<1;0>:f     r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r8.0<1>:f     r30.0<1;0>:f      acc1.0<1;0>:f     r46.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r31.0<1;0>:f      acc1.0<1;0>:f     r50.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r17.0<1;0>:f      acc1.0<1;0>:f     r66.0<1>:f       {Compacted,F@7}
        add (8|M0)               r118.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f
        add (8|M0)               r119.0<1>:f   r10.0<1;1,0>:f    acc2.0<1;1,0>:f
        add (8|M0)               r120.0<1>:f   r18.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@7}
        add (8|M0)               r121.0<1>:f   r25.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@6}
        add (8|M0)               r122.0<1>:f   r27.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               r123.0<1>:f   r19.0<1;1,0>:f    acc1.0<1;1,0>:f
(~f1.0) goto (8|M0)                          L5392                  L5392
L5368:
(W)     add (1|M0)               r6.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted}
(W)     jmpi                                 L2904
L5392:
        join (8|M0)                          L6960
L5408:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud
        mov (8|M0)               r2.0<1>:ud    r116.0<1;1,0>:ud
(W)     shl (1|M0)               r6.0<1>:d     r6.5<0;1,0>:d     5:w               {Compacted}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r6.4<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L5584                  L5584
L5544:
(W)     mul (1|M0)               r2.0<1>:f     r6.4<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r6.0<0;1,0>:d     8192:w
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5584:
        join (8|M0)                          L6960
L5600:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$4.src}
        mov (8|M0)               r2.0<1>:ud    r117.0<1;1,0>:ud
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r6.4<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L5768                  L5768
L5728:
(W)     mul (1|M0)               r2.0<1>:f     r6.4<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r6.0<0;1,0>:d     8196:w
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5768:
        join (8|M0)                          L6960
L5784:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$7.src}
        mov (8|M0)               r2.0<1>:ud    r118.0<1;1,0>:ud
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r6.4<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L5952                  L5952
L5912:
(W)     mul (1|M0)               r2.0<1>:f     r6.4<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r6.0<0;1,0>:d     8200:w
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5952:
        join (8|M0)                          L6960
L5968:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$8.src}
        mov (8|M0)               r2.0<1>:ud    r119.0<1;1,0>:ud
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r6.4<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L6136                  L6136
L6096:
(W)     mul (1|M0)               r2.0<1>:f     r6.4<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r6.0<0;1,0>:d     8204:w
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6136:
        join (8|M0)                          L6960
L6152:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$9.src}
        mov (8|M0)               r2.0<1>:ud    r120.0<1;1,0>:ud
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r6.4<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L6320                  L6320
L6280:
(W)     mul (1|M0)               r2.0<1>:f     r6.4<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r6.0<0;1,0>:d     8208:w
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6320:
        join (8|M0)                          L6960
L6336:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$10.src}
        mov (8|M0)               r2.0<1>:ud    r121.0<1;1,0>:ud
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r6.4<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L6504                  L6504
L6464:
(W)     mul (1|M0)               r2.0<1>:f     r6.4<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r6.0<0;1,0>:d     8212:w
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6504:
        join (8|M0)                          L6960
L6520:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$13.src}
        mov (8|M0)               r2.0<1>:ud    r122.0<1;1,0>:ud
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r6.4<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L6688                  L6688
L6648:
(W)     mul (1|M0)               r2.0<1>:f     r6.4<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r6.0<0;1,0>:d     8216:w
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6688:
        join (8|M0)                          L6960
L6704:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$3.src}
        mov (8|M0)               r2.0<1>:ud    r123.0<1;1,0>:ud
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r6.4<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L6872                  L6872
L6832:
(W)     mul (1|M0)               r2.0<1>:f     r6.4<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r6.0<0;1,0>:d     8220:w
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6872:
        join (8|M0)                          L6960
L6888:
(W)     add (1|M0)               r6.0<1>:d     r6.5<0;1,0>:d     16:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r6.0<0;1,0>:ud    r76.6<0;1,0>:ud  {I@1}
(~f0.1) goto (8|M0)                          L6960                  L6960
L6928:
(W)     mov (1|M0)               r6.5<1>:d     r6.0<0;1,0>:d
(W)     jmpi                                 L2752
L6960:
        join (8|M0)                          L14400
L6976:
        sync.allrd                           ($2,$3,$4,$7,$8,$9,$10,$13)
(W)     send.slm (1|M0)          r2       r104    null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$14.src}
(W)     mov (2|M0)               r3.10<1>:ub   r104.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               f0.1<1>:uw    r77.12<0;1,0>:uw
(~f0.1) goto (8|M0)                          L8112                  L8112
L7120:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r77.2<0;1,0>:ud   r112.0<1;1,0>:ud
(f0.1)  goto (8|M0)                          L7176                  L7176
L7152:
        mov (8|M0)               r8.0<1>:f     -inf:f                               {Compacted,$6.src}
        goto (8|M0)                          L7176                  L7368
L7176:
        join (8|M0)                          L7368
L7192:
        mov (8|M0)               r124.0<1>:d   r112.0<1;1,0>:d
        mov (8|M0)               r8.0<1>:f     -inf:f                               {Compacted,$6.src}
L7216:
        shl (8|M0)               r2.0<1>:d     r124.0<1;1,0>:d   5:w               {Compacted,I@1}
        add (8|M0)               r126.0<1>:d   r124.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r76.1<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r126.0<1;1,0>:ud  r76.6<0;1,0>:ud  {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w
        sync.nop                             null                             {Compacted,$6.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$11.dst}
        sel (8|M0)    (ge)f0.0   r8.0<1>:f     r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
(~f1.1) goto (8|M0)                          L7368                  L7368
L7336:
        mov (8|M0)               r124.0<1>:d   r126.0<1;1,0>:d
(W)     jmpi                                 L7216
L7368:
        join (8|M0)                          L8112
L7384:
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud
        mov (8|M0)               r2.0<1>:f     r8.0<1;1,0>:f                    {Compacted,A@1}
        sync.allrd                           ($5,$6,$11)
(W)     send.slm (1|M0)          r9       r81     null:0  0x0            0x02108500           {$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r5.0<1>:ud    r4.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r7.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
        sync.nop                             null                             {Compacted,$15.src}
(W)     sel (1|M0)    (ge)f0.0   r6.5<1>:f     r7.0<0;1,0>:f     r7.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     sel (1|M0)    (ge)f0.0   r6.0<1>:f     r9.0<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(f0.1)  goto (8|M0)                          L7600                  L7600
L7576:
        mov (8|M0)               r7.0<1>:f     0.0:f                               {Compacted}
        goto (8|M0)                          L7600                  L7856
L7600:
        join (8|M0)                          L7856
L7616:
        mov (8|M0)               r125.0<1>:d   r112.0<1;1,0>:d
        mov (8|M0)               r7.0<1>:f     0.0:f                               {Compacted}
L7640:
        sync.nop                             null                             {Compacted,$14.src}
        shl (8|M0)               r2.0<1>:d     r125.0<1;1,0>:d   5:w               {Compacted,I@1}
        add (8|M0)               r127.0<1>:d   r125.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r76.1<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r127.0<1;1,0>:ud  r76.6<0;1,0>:ud  {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -r6.0<0;1,0>:f   {Compacted,F@3}
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f
        math.exp (8|M0)          r4.0<1>:f     r3.0<1;1,0>:f                    {@1,$4}
        sync.nop                             null                             {Compacted,$4.dst}
        send.slm (8|M0)          null     r2      r4:1    0x0            0x02000504           {$14} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted}
(~f1.0) goto (8|M0)                          L7856                  L7856
L7824:
        mov (8|M0)               r125.0<1>:d   r127.0<1;1,0>:d
(W)     jmpi                                 L7640
L7856:
        join (8|M0)                          L8112
L7872:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$14.src}
        mov (8|M0)               r2.0<1>:ud    r7.0<1;1,0>:ud                   {F@1}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r6.4<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L8112                  L8112
L8000:
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     -r6.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r7.0<1>:f     r3.0<0;1,0>:f                    {@1,$7}
(W)     send.slm (1|M0)          null     r83     r7:1    0x0            0x02008504           {$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          r4       r80     null:0  0x0            0x02108500           {$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mad (1|M0)               r5.0<1>:f     r6.4<0;0>:f       r7.0<0;0>:f       r4.0<0>:f        {Compacted,$8.dst}
(W)     send.slm (1|M0)          null     r80     r5:1    0x0            0x02008504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r81     r6:1    0x0            0x02008504           {$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
L8112:
        join (8|M0)                          L14400
L8128:
        sync.nop                             null                             {Compacted,$14.src}
(W)     send.slm (1|M0)          r2       r104    null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                              {$6.src}
(W)     mov (2|M0)               r3.10<1>:ub   r104.11<0;1,0>:ub
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$9.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               r4.0<1>:ud    0x2840:uw
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r77.2<0;1,0>:ud   0x8:uw
        sync.allrd                           ($5,$6,$7)
(W)     send.slm (1|M0)          r7       r4      null:0  0x0            0x0210C500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mul (8|M0)               r50.0<1>:f    r88.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted,$13.dst}
        mul (8|M0)               r49.0<1>:f    r89.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r48.0<1>:f    r90.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r47.0<1>:f    r91.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r45.0<1>:f    r92.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r43.0<1>:f    r93.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r41.0<1>:f    r94.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r57.0<1>:f    r95.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r56.0<1>:f    r96.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r59.0<1>:f    r97.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r58.0<1>:f    r98.0<1;1,0>:f    r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r61.0<1>:f    r99.0<1;1,0>:f    r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r60.0<1>:f    r100.0<1;1,0>:f   r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r62.0<1>:f    r101.0<1;1,0>:f   r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r63.0<1>:f    r102.0<1;1,0>:f   r7.7<0;1,0>:f    {Compacted}
        mul (8|M0)               r68.0<1>:f    r103.0<1;1,0>:f   r7.7<0;1,0>:f    {Compacted}
(f1.0)  goto (8|M0)                          L13392                  L13392
L8440:
(W)     mov (1|M0)               r79.1<1>:d    8:w
(W)     mov (1|M0)               r77.7<1>:d    0:w
L8472:
(W)     add (1|M0)               r2.0<1>:d     r76.7<0;1,0>:d    r77.7<0;1,0>:d   {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r76.8<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r76.4<0;1,0>:d   {Compacted}
(W)     or (1|M0)                r2.1<1>:d     r77.7<0;1,0>:d    1:w
        add3 (8|M0)              r8.0<1>:d     r4.0<0;0>:d       r77.1<0;0>:d      r115.0<1>:d      {I@2}
(W)     add (1|M0)               r2.2<1>:d     r76.7<0;1,0>:d    r2.1<0;1,0>:d    {I@2}
        sync.nop                             null                             {Compacted,$11.src}
        send.ugm (8|M0)          r10      r8      null:0  a0.0        0x22100900           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
(W)     or (1|M0)                r2.3<1>:d     r77.7<0;1,0>:d    2:w
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r76.8<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r5.0<1>:d     r2.2<0;1,0>:d     r76.4<0;1,0>:d   {$1.src}
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r3.0<1>:d     r76.7<0;1,0>:d    r2.3<0;1,0>:d    {I@3}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r12.0<1>:d    r5.0<0;0>:d       r77.1<0;0>:d      r115.0<1>:d      {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r76.8<0;1,0>:uw  {Compacted,I@2}
        send.ugm (8|M0)          r15      r12     null:0  a0.0        0x22100900           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
(W)     mach (1|M0)              r13.0<1>:d    r3.0<0;1,0>:d     r76.4<0;1,0>:d   {Compacted}
(W)     or (1|M0)                r3.1<1>:d     r77.7<0;1,0>:d    3:w
        add3 (8|M0)              r17.0<1>:d    r13.0<0;0>:d      r77.1<0;0>:d      r115.0<1>:d      {I@2}
        add3 (8|M0)              r7.0<1>:d     r4.0<0;0>:d       r77.1<0;0>:d      r106.0<1>:d      {A@1}
        send.ugm (8|M0)          r8       r17     null:0  a0.0        0x22100900           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        add3 (8|M0)              r11.0<1>:d    r5.0<0;0>:d       r77.1<0;0>:d      r106.0<1>:d
(W)     add (1|M0)               r3.2<1>:d     r76.7<0;1,0>:d    r3.1<0;1,0>:d
        send.ugm (8|M0)          r9       r7      null:0  a0.0        0x22100900           {ExBSO,A@3,$0} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        send.ugm (8|M0)          r14      r11     null:0  a0.0        0x22100900           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
(W)     or (1|M0)                r3.3<1>:d     r77.7<0;1,0>:d    4:w
(W)     mul (1|M0)               acc0.0<1>:d   r3.2<0;1,0>:d     r76.8<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r20.0<1>:d    r3.2<0;1,0>:d     r76.4<0;1,0>:d
(W)     add (1|M0)               r4.0<1>:d     r76.7<0;1,0>:d    r3.3<0;1,0>:d    {I@3}
        add3 (8|M0)              r19.0<1>:d    r20.0<0;0>:d      r77.1<0;0>:d      r115.0<1>:d      {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r76.8<0;1,0>:uw  {Compacted,I@2}
        send.ugm (8|M0)          r12      r19     null:0  a0.0        0x22100900           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
(W)     mach (1|M0)              r5.0<1>:d     r4.0<0;1,0>:d     r76.4<0;1,0>:d   {Compacted}
(W)     or (1|M0)                r2.0<1>:d     r77.7<0;1,0>:d    5:w               {Compacted}
        add3 (8|M0)              r21.0<1>:d    r5.0<0;0>:d       r77.1<0;0>:d      r115.0<1>:d      {I@2}
        add3 (8|M0)              r16.0<1>:d    r13.0<0;0>:d      r77.1<0;0>:d      r106.0<1>:d
        send.ugm (8|M0)          r4       r21     null:0  a0.0        0x22100900           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
(W)     add (1|M0)               r2.2<1>:d     r76.7<0;1,0>:d    r2.0<0;1,0>:d
        send.ugm (8|M0)          r7       r16     null:0  a0.0        0x22100900           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
(W)     or (1|M0)                r2.4<1>:d     r77.7<0;1,0>:d    6:w
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r76.8<0;1,0>:uw  {I@2}
        add3 (8|M0)              r13.0<1>:d    r5.0<0;0>:d       r77.1<0;0>:d      r106.0<1>:d
(W)     mach (1|M0)              r24.0<1>:d    r2.2<0;1,0>:d     r76.4<0;1,0>:d
(W)     add (1|M0)               r2.5<1>:d     r76.7<0;1,0>:d    r2.4<0;1,0>:d    {I@4}
        send.ugm (8|M0)          r16      r13     null:0  a0.0        0x22100900           {ExBSO,A@3,$12} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        add3 (8|M0)              r18.0<1>:d    r20.0<0;0>:d      r77.1<0;0>:d      r106.0<1>:d
        add3 (8|M0)              r20.0<1>:d    r24.0<0;0>:d      r77.1<0;0>:d      r115.0<1>:d      {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r2.5<0;1,0>:d     r76.8<0;1,0>:uw  {I@3}
        send.ugm (8|M0)          r11      r18     null:0  a0.0        0x22100900           {ExBSO,A@3,$7} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        send.ugm (8|M0)          r19      r20     null:0  a0.0        0x22100900           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
(W)     mach (1|M0)              r25.0<1>:d    r2.5<0;1,0>:d     r76.4<0;1,0>:d
(W)     or (1|M0)                r2.6<1>:d     r77.7<0;1,0>:d    7:w
        add3 (8|M0)              r23.0<1>:d    r25.0<0;0>:d      r77.1<0;0>:d      r115.0<1>:d      {I@2}
        add3 (8|M0)              r17.0<1>:d    r24.0<0;0>:d      r77.1<0;0>:d      r106.0<1>:d      {$11.src}
(W)     add (1|M0)               r3.0<1>:d     r76.7<0;1,0>:d    r2.6<0;1,0>:d    {I@3}
        send.ugm (8|M0)          r27      r23     null:0  a0.0        0x22100900           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        send.ugm (8|M0)          r18      r17     null:0  a0.0        0x22100900           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r76.8<0;1,0>:uw  {Compacted,I@1}
        add3 (8|M0)              r22.0<1>:d    r25.0<0;0>:d      r77.1<0;0>:d      r106.0<1>:d
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r76.4<0;1,0>:d   {Compacted}
        send.ugm (8|M0)          r26      r22     null:0  a0.0        0x22100900           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r13.0<1>:d    r5.0<0;0>:d       r77.1<0;0>:d      r106.0<1>:d      {I@1}
        add3 (8|M0)              r21.0<1>:d    r5.0<0;0>:d       r77.1<0;0>:d      r115.0<1>:d      {$5.src}
        send.ugm (8|M0)          r24      r13     null:0  a0.0        0x22100900           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        send.ugm (8|M0)          r28      r21     null:0  a0.0        0x22100900           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        mov (8|M0)               r30.0<1>:d    r10.0<4;1,0>:ub                  {$3.dst}
        cmp (8|M0)    (gt)f1.1   null<1>:uw    r10.0<4;1,0>:ub   0x7:uw
        shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    20:w               {Compacted,I@2}
        mov (8|M0)               r20.0<1>:f    r10.0<4;1,0>:ub                  {Compacted,$8.src}
        add (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    1006632960:d               {I@1}
        mul (8|M0)               r20.0<1>:f    r20.0<1;1,0>:f    1.953125e-03:f               {Compacted,F@1}
(f1.1)  mov (8|M0)               r20.0<1>:f    r30.0<1;1,0>:f                   {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r15.0<4;1,0>:b    127:w               {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r10.0<4;1,0>:b    127:w
        mov (8|M0)               r22.0<1>:d    r15.0<4;1,0>:ub                  {$9.src}
        cmp (8|M0)    (gt)f0.1   null<1>:uw    r15.0<4;1,0>:ub   0x7:uw
(W)     mov (1|M0)               r6.10<1>:uw   f1.1<0;1,0>:uw                   {$15.src}
        cmp (8|M0)    (gt)f1.1   null<1>:uw    r8.0<4;1,0>:ub    0x7:uw              {$11.dst}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    20:w               {Compacted,I@4}
(f1.0)  mov (8|M0)               r20.0<1>:f    qnan(0x3FFFFF):f
(W)     mov (1|M0)               f1.0<1>:uw    r6.10<0;1,0>:uw                  {A@1}
        mov (8|M0)               r13.0<1>:f    r15.0<4;1,0>:ub                  {Compacted,$10.src}
        mov (8|M0)               r29.0<1>:d    r9.0<4;1,0>:ub                   {$0.dst}
        mov (8|M0)               r25.0<1>:d    r14.0<4;1,0>:ub                  {$4.dst}
        add (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    1006632960:d               {I@4}
(W)     mov (1|M0)               r6.11<1>:uw   f1.1<0;1,0>:uw
        mov (8|M0)               r14.0<1>:d    r8.0<4;1,0>:ub
        mul (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.953125e-03:f               {Compacted,F@1}
        shl (8|M0)               r31.0<1>:d    r29.0<1;1,0>:d    22:w               {Compacted,I@5}
        shl (8|M0)               r17.0<1>:d    r29.0<1;1,0>:d    28:w               {Compacted,$15.src}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    20:w               {Compacted,I@3}
(f0.1)  mov (8|M0)               r13.0<1>:f    r22.0<1;1,0>:f
        shr (8|M0)               r29.0<1>:ud   r29.0<1;1,0>:ud   4:w
(f1.0)  mov (8|M0)               r13.0<1>:f    qnan(0x3FFFFF):f
(W)     mov (1|M0)               f1.0<1>:uw    r6.11<0;1,0>:uw                  {F@1}
        mov (8|M0)               r10.0<1>:f    r8.0<4;1,0>:ub                   {Compacted}
        add (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    1006632960:d               {I@3}
        sync.nop                             null                             {Compacted,$1.src}
        shl (8|M0)               r23.0<1>:d    r29.0<1;1,0>:d    22:w               {Compacted,I@3}
        shl (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.953125e-03:f               {Compacted,F@1}
        bfn.0xE0 (8|M0)          r33.0<1>:ud   r23.0<1;0>:ud     r29.0<1;0>:ud     r76.5<0>:ud      {I@1} // (s0|s1)&s2
(f1.0)  mov (8|M0)               r10.0<1>:f    r14.0<1;1,0>:f
        mov (8|M0)               r23.0<1>:d    r12.0<4;1,0>:ub                  {$14.dst}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r12.0<4;1,0>:b    127:w               {F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:uw    r12.0<4;1,0>:ub   0x7:uw
        bfn.0xE0 (8|M0)          r32.0<1>:ud   r31.0<1;0>:ud     r17.0<1;0>:ud     r76.5<0>:ud      // (s0|s1)&s2
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    20:w               {Compacted,I@4}
        shl (8|M0)               r34.0<1>:d    r25.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r25.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r32.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@4}
(W)     mov (1|M0)               r6.10<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
        add (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    1006632960:d               {I@4}
        shr (8|M0)               r25.0<1>:ud   r25.0<1;1,0>:ud   4:w
        mov (8|M0)               r32.0<1>:f    r12.0<4;1,0>:ub                  {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:uw    r4.0<4;1,0>:ub    0x7:uw              {$5.dst}
        shl (8|M0)               r35.0<1>:d    r25.0<1;1,0>:d    22:w               {Compacted,I@2}
        mul (8|M0)               r32.0<1>:f    r32.0<1;1,0>:f    1.953125e-03:f               {Compacted,F@1}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    28:w               {Compacted}
(f1.1)  mov (8|M0)               r32.0<1>:f    r23.0<1;1,0>:f
(W)     mov (1|M0)               f1.1<1>:uw    r6.10<0;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r21.0<1>:d    r7.0<4;1,0>:ub                   {$6.dst}
(W)     mov (1|M0)               r6.11<1>:uw   f1.0<0;1,0>:uw
        bfn.0xE0 (8|M0)          r36.0<1>:ud   r35.0<1;0>:ud     r25.0<1;0>:ud     r76.5<0>:ud      {I@4} // (s0|s1)&s2
        mov (8|M0)               r25.0<1>:d    r4.0<4;1,0>:ub
(W)     shl (1|M0)               r2.2<1>:d     r77.7<0;1,0>:d    5:w
        shl (8|M0)               r7.0<1>:d     r21.0<1;1,0>:d    22:w               {Compacted,I@5}
        shl (8|M0)               r44.0<1>:d    r21.0<1;1,0>:d    28:w               {Compacted}
(f1.1)  mov (8|M0)               r32.0<1>:f    qnan(0x3FFFFF):f
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    20:w               {Compacted,I@4}
        shr (8|M0)               r21.0<1>:ud   r21.0<1;1,0>:ud   4:w
(W)     mov (1|M0)               f1.1<1>:uw    r6.11<0;1,0>:uw                  {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.2<0;1,0>:d     8192:w               {I@6}
(W)     shl (1|M0)               r3.2<1>:d     r2.1<0;1,0>:d     5:w
        cmp (8|M0)    (eq)f0.1   null<1>:w     r8.0<4;1,0>:b     127:w
        bfn.0xE0 (8|M0)          r31.0<1>:ud   r34.0<1;0>:ud     r9.0<1;0>:ud      r76.5<0>:ud      // (s0|s1)&s2
        add (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    1006632960:d               {I@7}
        shl (8|M0)               r38.0<1>:d    r21.0<1;1,0>:d    22:w               {Compacted,I@7}
        mov (8|M0)               r9.0<1>:d     r16.0<4;1,0>:ub                  {$12.dst}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    28:w               {Compacted}
        bfn.0xE0 (8|M0)          r16.0<1>:ud   r7.0<1;0>:ud      r44.0<1;0>:ud     r76.5<0>:ud      // (s0|s1)&s2
        mov (8|M0)               r7.0<1>:f     r4.0<4;1,0>:ub                   {Compacted,I@1}
(W)     send.slm (1|M0)          r29      r3      null:0  0x0            0x0210C500           {$3} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     shl (1|M0)               r5.1<1>:d     r2.3<0;1,0>:d     5:w
        mov (8|M0)               r17.0<1>:d    r11.0<4;1,0>:ub                  {$7.dst}
(W)     add (1|M0)               r5.0<1>:d     r3.2<0;1,0>:d     8192:w
        bfn.0xE0 (8|M0)          r40.0<1>:ud   r38.0<1;0>:ud     r21.0<1;0>:ud     r76.5<0>:ud      // (s0|s1)&s2
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.953125e-03:f               {Compacted,F@1}
        mov (8|M0)               r21.0<1>:d    r19.0<4;1,0>:ub                  {$8.dst}
(f1.1)  mov (8|M0)               r7.0<1>:f     r25.0<1;1,0>:f
        cmp (8|M0)    (eq)f1.1   null<1>:w     r19.0<4;1,0>:b    127:w               {F@1}
(W)     shl (1|M0)               r2.1<1>:d     r3.1<0;1,0>:d     5:w               {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:f    qnan(0x3FFFFF):f
        mul (8|M0)               acc1.0<1>:f   r33.0<1;1,0>:f    8.507059e+37:f               {Compacted}
(W)     send.slm (1|M0)          r33      r5      null:0  0x0            0x0210C500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r3.0<1>:d     r5.1<0;1,0>:d     8192:w               {$3.src}
        shl (8|M0)               r15.0<1>:d    r17.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r37.0<1>:d    r17.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    20:w               {Compacted,I@6}
        cmp (8|M0)    (gt)f0.1   null<1>:uw    r19.0<4;1,0>:ub   0x7:uw
(W)     shl (1|M0)               r5.1<1>:d     r3.3<0;1,0>:d     5:w               {$2.src}
        shr (8|M0)               r17.0<1>:ud   r17.0<1;1,0>:ud   4:w
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r36.0<1;1,0>:f    8.507059e+37:f               {Compacted}
(W)     send.slm (1|M0)          r36      r3      null:0  0x0            0x0210C500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mul (8|M0)               r51.0<1>:f    r16.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r5.0<1>:d     r2.1<0;1,0>:d     8192:w
        add (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    1006632960:d               {I@5}
(W)     add (1|M0)               r23.0<1>:d    r5.1<0;1,0>:d     8192:w               {I@4}
        shl (8|M0)               r42.0<1>:d    r17.0<1;1,0>:d    22:w               {Compacted,I@4}
        mov (8|M0)               r16.0<1>:f    r19.0<4;1,0>:ub                  {Compacted}
(W)     mov (1|M0)               r5.2<1>:uw    f1.1<0;1,0>:uw
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    28:w               {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:uw    r27.0<4;1,0>:ub   0x7:uw              {$1.dst}
        mov (8|M0)               r8.0<1>:d     r18.0<4;1,0>:ub                  {$15.dst}
        mul (8|M0)               acc3.0<1>:f   r31.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     22:w               {Compacted}
        shl (8|M0)               r20.0<1>:d    r9.0<1;1,0>:d     28:w               {Compacted,F@3}
        sync.nop                             null                             {Compacted,$11.src}
        mad (8|M0)               r3.0<1>:f     r43.0<1;0>:f      acc1.0<1;0>:f     r29.2<0>:f       {Compacted,$3.dst}
        mul (8|M0)               r16.0<1>:f    r16.0<1;1,0>:f    1.953125e-03:f               {Compacted,F@3}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    4:w
        mad (8|M0)               r43.0<1>:f    r56.0<1;0>:f      acc0.0<1;0>:f     r29.4<0>:f       {Compacted}
(f0.1)  mov (8|M0)               r16.0<1>:f    r21.0<1;1,0>:f                   {I@7}
        bfn.0xE0 (8|M0)          r56.0<1>:ud   r42.0<1;0>:ud     r17.0<1;0>:ud     r76.5<0>:ud      {A@2} // (s0|s1)&s2
(W)     send.slm (1|M0)          r17      r5      null:0  0x0            0x0210C500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               f0.1<1>:uw    r5.2<0;1,0>:uw                   {F@1}
(W)     shl (1|M0)               r6.6<1>:d     r2.0<0;1,0>:d     5:w               {Compacted}
        mul (8|M0)               r52.0<1>:f    r40.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r53.0<1>:ud   r15.0<1;0>:ud     r37.0<1;0>:ud     r76.5<0>:ud      // (s0|s1)&s2
        mad (8|M0)               r14.0<1>:f    r50.0<1;0>:f      acc0.0<1;0>:f     r29.0<0>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r48.0<1;0>:f      acc0.0<1;0>:f     r29.1<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r45.0<1;0>:f      acc0.0<1;0>:f     r29.2<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      acc0.0<1;0>:f     r29.3<0>:f       {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r12.0<1>:f    r57.0<1;0>:f      acc1.0<1;0>:f     r29.3<0>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r59.0<1;0>:f      acc1.0<1;0>:f     r29.4<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r61.0<1;0>:f      acc1.0<1;0>:f     r29.5<0>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r49.0<1;0>:f      acc1.0<1;0>:f     r29.0<0>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r47.0<1;0>:f      acc1.0<1;0>:f     r29.1<0>:f       {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r50.0<1>:f    r68.0<1;0>:f      acc1.0<1;0>:f     r29.7<0>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r62.0<1;0>:f      acc1.0<1;0>:f     r29.6<0>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r58.0<1;0>:f      acc0.0<1;0>:f     r29.5<0>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r63.0<1;0>:f      acc0.0<1;0>:f     r29.7<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r60.0<1;0>:f      acc0.0<1;0>:f     r29.6<0>:f       {Compacted}
        shl (8|M0)               r13.0<1>:d    r8.0<1;1,0>:d     28:w               {Compacted,F@6}
        shl (8|M0)               r22.0<1>:d    r8.0<1;1,0>:d     22:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    4:w
        cmp (8|M0)    (eq)f1.0   null<1>:w     r4.0<4;1,0>:b     127:w
(W)     mov (1|M0)               r5.3<1>:uw    f1.1<0;1,0>:uw                   {$0.src}
        mov (8|M0)               r15.0<1>:d    r27.0<4;1,0>:ub
        shl (8|M0)               r58.0<1>:d    r9.0<1;1,0>:d     22:w               {Compacted,F@3}
        sync.nop                             null                             {Compacted,$9.dst}
        mov (8|M0)               r29.0<1>:d    r26.0<4;1,0>:ub                  {F@1}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     28:w               {Compacted}
(W)     send.slm (1|M0)          r25      r23     null:0  0x0            0x0210C500           {$4} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r2.4<0;1,0>:d     5:w               {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r6.6<0;1,0>:d     8192:w
        mul (8|M0)               acc1.0<1>:f   r52.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r57.0<1>:f    r12.0<1;0>:f      acc2.0<1;0>:f     r33.3<0>:f       {Compacted,$2.dst}
        mad (8|M0)               r61.0<1>:f    r46.0<1;0>:f      acc2.0<1;0>:f     r33.5<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r18.0<1;0>:f      acc2.0<1;0>:f     r33.0<0>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r31.0<1;0>:f      acc2.0<1;0>:f     r33.1<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r30.0<1;0>:f      acc3.0<1;0>:f     r33.1<0>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    r38.0<1;0>:f      acc3.0<1;0>:f     r33.2<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r41.0<1;0>:f      acc3.0<1;0>:f     r33.3<0>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r43.0<1;0>:f      acc3.0<1;0>:f     r33.4<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r14.0<1;0>:f      acc3.0<1;0>:f     r33.0<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r44.0<1;0>:f      acc2.0<1;0>:f     r33.4<0>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r45.0<1;0>:f      acc3.0<1;0>:f     r33.5<0>:f       {Compacted,I@7}
        mad (8|M0)               r26.0<1>:f    r3.0<1;0>:f       acc2.0<1;0>:f     r33.2<0>:f       {Compacted,I@4}
        mul (8|M0)               r12.0<1>:f    r56.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r46.0<1>:d    r8.0<1;1,0>:d     22:w               {Compacted}
        mad (8|M0)               r18.0<1>:f    r48.0<1;0>:f      acc2.0<1;0>:f     r33.6<0>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r50.0<1;0>:f      acc2.0<1;0>:f     r33.7<0>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r49.0<1;0>:f      acc3.0<1;0>:f     r33.7<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r47.0<1;0>:f      acc3.0<1;0>:f     r33.6<0>:f       {Compacted}
        mul (8|M0)               acc2.0<1>:f   r53.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     28:w               {Compacted}
(f0.1)  mov (8|M0)               r16.0<1>:f    qnan(0x3FFFFF):f
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    20:w               {Compacted}
        shl (8|M0)               r10.0<1>:d    r29.0<1;1,0>:d    22:w               {Compacted}
        bfn.0xE0 (8|M0)          r38.0<1>:ud   r11.0<1;0>:ud     r20.0<1;0>:ud     r76.5<0>:ud      // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r41.0<1>:ud   r58.0<1;0>:ud     r9.0<1;0>:ud      r76.5<0>:ud      {I@7} // (s0|s1)&s2
        shl (8|M0)               r33.0<1>:d    r29.0<1;1,0>:d    28:w               {Compacted,A@3}
(W)     mov (1|M0)               f0.1<1>:uw    r5.3<0;1,0>:uw                   {F@1}
        mov (8|M0)               r9.0<1>:d     r24.0<4;1,0>:ub                  {$10.dst}
        shr (8|M0)               r29.0<1>:ud   r29.0<1;1,0>:ud   4:w
(W)     shl (1|M0)               r6.5<1>:d     r2.6<0;1,0>:d     5:w
        mad (8|M0)               r19.0<1>:f    r57.0<1;0>:f      acc1.0<1;0>:f     r36.3<0>:f       {Compacted,$11.dst}
        mad (8|M0)               r52.0<1>:f    r61.0<1;0>:f      acc1.0<1;0>:f     r36.5<0>:f       {Compacted}
        mad (8|M0)               r23.0<1>:f    r40.0<1;0>:f      acc0.0<1;0>:f     r36.2<0>:f       {Compacted,$4.src}
        mad (8|M0)               r43.0<1>:f    r34.0<1;0>:f      acc0.0<1;0>:f     r36.0<0>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r37.0<1;0>:f      acc0.0<1;0>:f     r36.1<0>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r39.0<1;0>:f      acc1.0<1;0>:f     r36.1<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r4.0<1;0>:f       acc0.0<1;0>:f     r36.5<0>:f       {Compacted}
        mul (8|M0)               acc3.0<1>:f   r12.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r48.0<1>:f    r42.0<1;0>:f      acc0.0<1;0>:f     r36.3<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r60.0<1;0>:f      acc1.0<1;0>:f     r36.4<0>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r59.0<1;0>:f      acc0.0<1;0>:f     r36.4<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r26.0<1;0>:f      acc1.0<1;0>:f     r36.2<0>:f       {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r24.0<1>:f    r35.0<1;0>:f      acc1.0<1;0>:f     r36.0<0>:f       {Compacted,I@3}
        mad (8|M0)               r34.0<1>:f    r14.0<1;0>:f      acc0.0<1;0>:f     r36.6<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r30.0<1;0>:f      acc0.0<1;0>:f     r36.7<0>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r31.0<1;0>:f      acc1.0<1;0>:f     r36.7<0>:f       {Compacted}
        bfn.0xE0 (8|M0)          r4.0<1>:ud    r46.0<1;0>:ud     r8.0<1;0>:ud      r76.5<0>:ud      {F@7} // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r42.0<1>:ud   r22.0<1;0>:ud     r13.0<1;0>:ud     r76.5<0>:ud      {F@7} // (s0|s1)&s2
(W)     send.slm (1|M0)          r13      r2      null:0  0x0            0x0210C500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mad (8|M0)               r35.0<1>:f    r18.0<1;0>:f      acc1.0<1;0>:f     r36.6<0>:f       {Compacted}
(W)     add (1|M0)               r8.0<1>:d     r5.0<0;1,0>:d     8192:w
        cmp (8|M0)    (eq)f1.1   null<1>:w     r27.0<4;1,0>:b    127:w
(f1.0)  mov (8|M0)               r7.0<1>:f     qnan(0x3FFFFF):f
        add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    1006632960:d
        mov (8|M0)               r11.0<1>:f    r27.0<4;1,0>:ub                  {Compacted}
        mov (8|M0)               r20.0<1>:d    r28.0<4;1,0>:ub                  {$13.dst}
        mul (8|M0)               r40.0<1>:f    r41.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     28:w               {Compacted}
        mul (8|M0)               acc1.0<1>:f   r38.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        shl (8|M0)               r3.0<1>:d     r9.0<1;1,0>:d     22:w               {Compacted}
        shl (8|M0)               r14.0<1>:d    r29.0<1;1,0>:d    22:w               {Compacted,F@7}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    4:w
        shl (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    28:w               {Compacted}
        mad (8|M0)               r53.0<1>:f    r52.0<1;0>:f      acc3.0<1;0>:f     r17.5<0>:f       {Compacted,$0.dst}
        mad (8|M0)               r21.0<1>:f    r43.0<1;0>:f      acc2.0<1;0>:f     r17.0<0>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r23.0<1;0>:f      acc2.0<1;0>:f     r17.2<0>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r44.0<1;0>:f      acc2.0<1;0>:f     r17.1<0>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r45.0<1;0>:f      acc3.0<1;0>:f     r17.1<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r49.0<1;0>:f      acc2.0<1;0>:f     r17.4<0>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r24.0<1;0>:f      acc3.0<1;0>:f     r17.0<0>:f       {Compacted}
        mad (8|M0)               r2.0<1>:f     r50.0<1;0>:f      acc3.0<1;0>:f     r17.4<0>:f       {Compacted,$13.src}
        mad (8|M0)               r36.0<1>:f    r47.0<1;0>:f      acc3.0<1;0>:f     r17.2<0>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r51.0<1;0>:f      acc2.0<1;0>:f     r17.5<0>:f       {Compacted,I@7}
        mad (8|M0)               r41.0<1>:f    r19.0<1;0>:f      acc3.0<1;0>:f     r17.3<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r48.0<1;0>:f      acc2.0<1;0>:f     r17.3<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r34.0<1;0>:f      acc2.0<1;0>:f     r17.6<0>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r37.0<1;0>:f      acc2.0<1;0>:f     r17.7<0>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r39.0<1;0>:f      acc3.0<1;0>:f     r17.7<0>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r35.0<1;0>:f      acc3.0<1;0>:f     r17.6<0>:f       {Compacted}
(W)     send.slm (1|M0)          r17      r8      null:0  0x0            0x0210C500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mul (8|M0)               acc3.0<1>:f   r4.0<1;1,0>:f     8.507059e+37:f               {Compacted}
(W)     add (1|M0)               r4.0<1>:d     r6.5<0;1,0>:d     8192:w               {F@1}
        cmp (8|M0)    (gt)f1.0   null<1>:uw    r28.0<4;1,0>:ub   0x7:uw
        mul (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.953125e-03:f               {Compacted}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    20:w               {Compacted,I@7}
        mul (8|M0)               acc2.0<1>:f   r40.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r23.0<1>:f    r42.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        bfn.0xE0 (8|M0)          r47.0<1>:ud   r10.0<1;0>:ud     r33.0<1;0>:ud     r76.5<0>:ud      // (s0|s1)&s2
        bfn.0xE0 (8|M0)          r48.0<1>:ud   r14.0<1;0>:ud     r29.0<1;0>:ud     r76.5<0>:ud      {I@5} // (s0|s1)&s2
        shl (8|M0)               r34.0<1>:d    r9.0<1;1,0>:d     22:w               {Compacted}
(f0.1)  mov (8|M0)               r11.0<1>:f    r15.0<1;1,0>:f
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     28:w               {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r28.0<4;1,0>:b    127:w               {F@1}
(W)     send.slm (1|M0)          r40      r4      null:0  0x0            0x0210C500           {A@7,$3} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r6.0<1>:d     r79.1<0;1,0>:d    8:w               {Compacted}
        mov (8|M0)               r18.0<1>:f    r28.0<4;1,0>:ub                  {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        add (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    1006632960:d               {I@7}
        mad (8|M0)               r26.0<1>:f    r31.0<1;0>:f      acc2.0<1;0>:f     r25.1<0>:f       {Compacted,$4.dst}
        mad (8|M0)               r35.0<1>:f    r41.0<1;0>:f      acc2.0<1;0>:f     r25.3<0>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r2.0<1;0>:f       acc2.0<1;0>:f     r25.4<0>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r21.0<1;0>:f      acc1.0<1;0>:f     r25.0<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r46.0<1;0>:f      acc1.0<1;0>:f     r25.4<0>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r27.0<1;0>:f      acc1.0<1;0>:f     r25.5<0>:f       {Compacted,$10.src}
        mad (8|M0)               r10.0<1>:f    r22.0<1;0>:f      acc2.0<1;0>:f     r25.0<0>:f       {Compacted,I@7}
        mad (8|M0)               r33.0<1>:f    r38.0<1;0>:f      acc1.0<1;0>:f     r25.3<0>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r14.0<1>:f    r30.0<1;0>:f      acc1.0<1;0>:f     r25.1<0>:f       {Compacted,I@6}
        mad (8|M0)               r29.0<1>:f    r36.0<1;0>:f      acc2.0<1;0>:f     r25.2<0>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r32.0<1;0>:f      acc1.0<1;0>:f     r25.2<0>:f       {Compacted}
(f1.1)  mov (8|M0)               r11.0<1>:f    qnan(0x3FFFFF):f
        mad (8|M0)               r28.0<1>:f    r53.0<1;0>:f      acc2.0<1;0>:f     r25.5<0>:f       {Compacted,I@3}
        mad (8|M0)               r31.0<1>:f    r45.0<1;0>:f      acc2.0<1;0>:f     r25.7<0>:f       {Compacted}
        bfn.0xE0 (8|M0)          r2.0<1>:ud    r3.0<1;0>:ud      r12.0<1;0>:ud     r76.5<0>:ud      // (s0|s1)&s2
        mad (8|M0)               r21.0<1>:f    r43.0<1;0>:f      acc1.0<1;0>:f     r25.6<0>:f       {Compacted}
        bfn.0xE0 (8|M0)          r27.0<1>:ud   r34.0<1;0>:ud     r9.0<1;0>:ud      r76.5<0>:ud      {F@7} // (s0|s1)&s2
        mad (8|M0)               r22.0<1>:f    r24.0<1;0>:f      acc2.0<1;0>:f     r25.6<0>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r44.0<1;0>:f      acc1.0<1;0>:f     r25.7<0>:f       {Compacted}
        mul (8|M0)               acc2.0<1>:f   r48.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r32.0<1>:f    r47.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r18.0<1>:f    r18.0<1;1,0>:f    1.953125e-03:f               {Compacted}
        mad (8|M0)               r16.0<1>:f    r26.0<1;0>:f      acc3.0<1;0>:f     r13.1<0>:f       {Compacted,$13.dst}
        mad (8|M0)               r41.0<1>:f    r33.0<1;0>:f      acc0.0<1;0>:f     r13.3<0>:f       {Compacted}
        mad (8|M0)               r23.0<1>:f    r14.0<1;0>:f      acc0.0<1;0>:f     r13.1<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r29.0<1;0>:f      acc3.0<1;0>:f     r13.2<0>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r15.0<1;0>:f      acc0.0<1;0>:f     r13.2<0>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r28.0<1;0>:f      acc3.0<1;0>:f     r13.5<0>:f       {Compacted,$3.src}
        mad (8|M0)               r3.0<1>:f     r35.0<1;0>:f      acc3.0<1;0>:f     r13.3<0>:f       {Compacted,I@2}
        mad (8|M0)               r12.0<1>:f    r39.0<1;0>:f      acc3.0<1;0>:f     r13.4<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r37.0<1;0>:f      acc0.0<1;0>:f     r13.4<0>:f       {Compacted,I@1}
        mad (8|M0)               r24.0<1>:f    r7.0<1;0>:f       acc0.0<1;0>:f     r13.0<0>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r10.0<1;0>:f      acc3.0<1;0>:f     r13.0<0>:f       {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted}
(f1.0)  mov (8|M0)               r18.0<1>:f    r20.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r32.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r26.0<1>:f    r31.0<1;0>:f      acc3.0<1;0>:f     r13.7<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r30.0<1;0>:f      acc0.0<1;0>:f     r13.7<0>:f       {Compacted}
        mul (8|M0)               r29.0<1>:f    r27.0<1;1,0>:f    8.507059e+37:f               {Compacted}
        mul (8|M0)               r15.0<1>:f    r2.0<1;1,0>:f     8.507059e+37:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     r21.0<1;0>:f      acc0.0<1;0>:f     r13.6<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r22.0<1;0>:f      acc3.0<1;0>:f     r13.6<0>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r8.0<1;0>:f       acc0.0<1;0>:f     r13.5<0>:f       {Compacted}
(f0.1)  mov (8|M0)               r18.0<1>:f    qnan(0x3FFFFF):f
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r6.0<0;1,0>:ud    r76.6<0;1,0>:ud  {F@1}
        mad (8|M0)               r28.0<1>:f    r25.0<1;0>:f      acc2.0<1;0>:f     r17.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               r33.0<1>:f    r4.0<1;0>:f       acc2.0<1;0>:f     r17.5<0>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r3.0<1;0>:f       acc2.0<1;0>:f     r17.3<0>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r41.0<1;0>:f      acc1.0<1;0>:f     r17.3<0>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r19.0<1;0>:f      acc1.0<1;0>:f     r17.2<0>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r12.0<1;0>:f      acc2.0<1;0>:f     r17.4<0>:f       {Compacted}
        mad (8|M0)               r2.0<1>:f     r9.0<1;0>:f       acc1.0<1;0>:f     r17.4<0>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r23.0<1;0>:f      acc1.0<1;0>:f     r17.1<0>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r16.0<1;0>:f      acc2.0<1;0>:f     r17.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r24.0<1;0>:f      acc1.0<1;0>:f     r17.0<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r38.0<1;0>:f      acc2.0<1;0>:f     r17.2<0>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r20.0<1;0>:f      acc1.0<1;0>:f     r17.5<0>:f       {Compacted}
        mul (8|M0)               acc3.0<1>:f   r15.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r25.0<1>:f    r10.0<1;0>:f      acc2.0<1;0>:f     r17.6<0>:f       {Compacted}
        mad (8|M0)               r23.0<1>:f    r14.0<1;0>:f      acc1.0<1;0>:f     r17.7<0>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r26.0<1;0>:f      acc2.0<1;0>:f     r17.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r7.0<1;0>:f       acc1.0<1;0>:f     r17.6<0>:f       {Compacted}
        mul (8|M0)               acc2.0<1>:f   r29.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r77.2<1>:d    r79.1<0;1,0>:d
        mad (8|M0)               r50.0<1>:f    acc0.0<1;0>:f     acc3.0<1;0>:f     r40.0<0>:f       {$3.dst}
        mad (8|M0)               r48.0<1>:f    r21.0<1;0>:f      acc3.0<1;0>:f     r40.1<0>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r30.0<1;0>:f      acc3.0<1;0>:f     r40.2<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r31.0<1;0>:f      acc3.0<1;0>:f     r40.3<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r2.0<1;0>:f       acc3.0<1;0>:f     r40.4<0>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r32.0<1;0>:f      acc3.0<1;0>:f     r40.5<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    r23.0<1;0>:f      acc3.0<1;0>:f     r40.7<0>:f       {Compacted,F@7}
        mad (8|M0)               r60.0<1>:f    acc1.0<1;0>:f     acc3.0<1;0>:f     r40.6<0>:f
        mad (8|M0)               r49.0<1>:f    r28.0<1;0>:f      acc2.0<1;0>:f     r40.0<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r22.0<1;0>:f      acc2.0<1;0>:f     r40.1<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r13.0<1;0>:f      acc2.0<1;0>:f     r40.2<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r11.0<1;0>:f      acc2.0<1;0>:f     r40.3<0>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r27.0<1;0>:f      acc2.0<1;0>:f     r40.4<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r33.0<1;0>:f      acc2.0<1;0>:f     r40.5<0>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    r25.0<1;0>:f      acc2.0<1;0>:f     r40.6<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r16.0<1;0>:f      acc2.0<1;0>:f     r40.7<0>:f       {Compacted}
(f0.1)  goto (8|M0)                          L13168                  L13168
L13120:
(W)     mov (1|M0)               r77.7<1>:d    r79.1<0;1,0>:d
(W)     mov (1|M0)               r79.1<1>:d    r6.0<0;1,0>:d
(W)     jmpi                                 L8472
L13168:
        join (8|M0)                          L13392
L13184:
        mov (8|M0)               r88.0<1>:ud   r50.0<1;1,0>:ud
        mov (8|M0)               r89.0<1>:ud   r49.0<1;1,0>:ud                  {F@7}
        mov (8|M0)               r90.0<1>:ud   r48.0<1;1,0>:ud
        mov (8|M0)               r91.0<1>:ud   r47.0<1;1,0>:ud                  {F@7}
        mov (8|M0)               r92.0<1>:ud   r45.0<1;1,0>:ud
        mov (8|M0)               r93.0<1>:ud   r43.0<1;1,0>:ud                  {F@6}
        mov (8|M0)               r94.0<1>:ud   r41.0<1;1,0>:ud
        mov (8|M0)               r95.0<1>:ud   r57.0<1;1,0>:ud                  {F@5}
        mov (8|M0)               r96.0<1>:f    r56.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r97.0<1>:f    r59.0<1;1,0>:f                   {Compacted,F@5}
        mov (8|M0)               r98.0<1>:f    r58.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r99.0<1>:f    r61.0<1;1,0>:f                   {Compacted,F@6}
        mov (8|M0)               r100.0<1>:f   r60.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r101.0<1>:f   r62.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r102.0<1>:f   r63.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r103.0<1>:f   r68.0<1;1,0>:f                   {Compacted,F@7}
        goto (8|M0)                          L13392                  L13608
L13392:
        join (8|M0)                          L13608
L13408:
        mov (8|M0)               r88.0<1>:ud   r50.0<1;1,0>:ud
        mov (8|M0)               r89.0<1>:ud   r49.0<1;1,0>:ud
        mov (8|M0)               r90.0<1>:ud   r48.0<1;1,0>:ud
        mov (8|M0)               r91.0<1>:ud   r47.0<1;1,0>:ud
        mov (8|M0)               r92.0<1>:ud   r45.0<1;1,0>:ud
        mov (8|M0)               r93.0<1>:ud   r43.0<1;1,0>:ud
        mov (8|M0)               r94.0<1>:ud   r41.0<1;1,0>:ud
        mov (8|M0)               r95.0<1>:f    r57.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r96.0<1>:f    r56.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r97.0<1>:f    r59.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r98.0<1>:f    r58.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r99.0<1>:f    r61.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r100.0<1>:f   r60.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r101.0<1>:f   r62.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r102.0<1>:f   r63.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r103.0<1>:f   r68.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r77.2<1>:d    0:w
L13608:
        join (8|M0)                          L14400
L13624:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r77.2<0;1,0>:ud   r76.6<0;1,0>:ud  {I@2}
(~f0.1) goto (8|M0)                          L14256                  L14256
L13656:
(W)     add (1|M0)               r2.0<1>:d     r76.7<0;1,0>:d    r77.2<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r76.8<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r76.4<0;1,0>:d   {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r77.2<0;1,0>:d    5:w               {Compacted,$1.src}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r3.0<1>:d     r4.0<0;0>:d       r77.1<0;0>:d      r106.0<1>:d      {I@2}
        add3 (8|M0)              r7.0<1>:d     r4.0<0;0>:d       r77.1<0;0>:d      r115.0<1>:d
        send.ugm (8|M0)          r8       r3      null:0  a0.0        0x22100900           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$11.src}
        send.ugm (8|M0)          r9       r7      null:0  a0.0        0x22100900           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.0]
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     8192:w               {$14.src}
(W)     add (1|M0)               r77.2<1>:d    r77.2<0;1,0>:d    1:w
        sync.nop                             null                             {Compacted,$14.dst}
        mov (8|M0)               r12.0<1>:d    r8.0<4;1,0>:ub                   {$12.src}
        mov (8|M0)               r10.0<1>:d    r9.0<4;1,0>:ub                   {$5.dst}
        shl (8|M0)               r11.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted,I@2}
        shl (8|M0)               r16.0<1>:d    r12.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   4:w
        cmp (8|M0)    (gt)f1.1   null<1>:uw    r9.0<4;1,0>:ub    0x7:uw
        cmp (8|M0)    (eq)f1.0   null<1>:w     r9.0<4;1,0>:b     127:w
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    20:w               {Compacted,I@6}
        shl (8|M0)               r18.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted,I@4}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    28:w               {Compacted}
(W)     send.slm (1|M0)          r8       r3      null:0  0x0            0x0210C500           {$6} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mov (8|M0)               r2.0<1>:f     r9.0<4;1,0>:ub                   {Compacted}
        bfn.0xE0 (8|M0)          r4.0<1>:ud    r11.0<1;0>:ud     r16.0<1;0>:ud     r76.5<0>:ud      // (s0|s1)&s2
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    1006632960:d               {I@4}
        bfn.0xE0 (8|M0)          r7.0<1>:ud    r18.0<1;0>:ud     r12.0<1;0>:ud     r76.5<0>:ud      {I@3} // (s0|s1)&s2
        mul (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     1.953125e-03:f               {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   r4.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@3}
(f1.1)  mov (8|M0)               r2.0<1>:f     r10.0<1;1,0>:f                   {I@2}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@1}
(f1.0)  mov (8|M0)               r2.0<1>:f     qnan(0x3FFFFF):f
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r77.2<0;1,0>:ud   r76.6<0;1,0>:ud  {F@3}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      acc0.0<1;0>:f     r8.0<0>:f        {Compacted,$6.dst}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r8.1<0>:f        {Compacted}
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      acc0.0<1;0>:f     r8.2<0>:f        {Compacted}
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      acc0.0<1;0>:f     r8.3<0>:f        {Compacted}
        mad (8|M0)               r96.0<1>:f    r96.0<1;0>:f      acc0.0<1;0>:f     r8.4<0>:f        {Compacted}
        mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      acc0.0<1;0>:f     r8.5<0>:f        {Compacted}
        mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     acc0.0<1;0>:f     r8.6<0>:f        {Compacted}
        mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     acc0.0<1;0>:f     r8.7<0>:f        {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc1.0<1;0>:f     r8.0<0>:f        {Compacted}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc1.0<1;0>:f     r8.1<0>:f        {Compacted}
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      acc1.0<1;0>:f     r8.2<0>:f        {Compacted}
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      acc1.0<1;0>:f     r8.3<0>:f        {Compacted}
        mad (8|M0)               r97.0<1>:f    r97.0<1;0>:f      acc1.0<1;0>:f     r8.4<0>:f        {Compacted}
        mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      acc1.0<1;0>:f     r8.5<0>:f        {Compacted}
        mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     acc1.0<1;0>:f     r8.6<0>:f        {Compacted}
        mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     acc1.0<1;0>:f     r8.7<0>:f        {Compacted}
(f1.1)  goto.b (8|M0)                        L14256                  L13656
L14256:
        join (8|M0)                          L14400
L14272:
(W)     send.slm (1|M0)          r2       r104    null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$10.src}
(W)     mov (2|M0)               r3.10<1>:ub   r104.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$12.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$0} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     add (1|M0)               r77.0<1>:d    r77.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r77.0<0;1,0>:ud   r77.3<0;1,0>:ud  {I@1}
(f1.1)  goto.b (8|M0)                        L14400                  L2656
L14400:
        join (8|M0)                          L16768
L14416:
(W)     shl (1|M0)               r6.0<1>:d     r77.5<0;1,0>:d    3:w               {Compacted,$15.src}
        shl (8|M0)               r69.0<1>:d    r1.0<1;1,0>:uw    3:w
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r6.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,$14.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        sync.allrd                           ($2,$3,$4,$7,$8,$9,$10,$13)
(W)     add3 (1|M0)              r2.0<1>:d     r4.0<0;0>:d       r76.0<0;0>:d      r79.0<0>:d       {I@2}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     0:w
(W)     mul (1|M0)               r6.2<1>:d     r2.0<0;1,0>:d     1032:w               {Compacted,I@2}
        sync.allrd                           ($0,$6)
        add (8|M0)               r3.0<1>:d     r6.2<0;1,0>:d     r69.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r3      r88:2   a0.0        0x22001504           {ExBSO,A@1,$15} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L14744                  L14744
L14584:
(W)     mov (1|M0)               r2.0<1>:ud    0x2820:uw
(W)     mov (1|M0)               r4.0<1>:ud    0x2800:uw
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        sync.allrd                           ($6,$7)
(W)     add (1|M0)               r7.0<1>:ud    r6.2<0;1,0>:d     1024:w               {$5.src}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$0.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L14744:
        join (8|M0)                          L16768
L14760:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     1:w
        sync.nop                             null                             {Compacted,$15.src}
(W)     add3 (1|M0)              r3.0<1>:d     r4.0<0;0>:d       r76.0<0;0>:d      r79.0<0>:d       {I@2}
(W)     mul (1|M0)               r6.2<1>:d     r3.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.allrd                           ($3,$5,$6,$7)
        add (8|M0)               r7.0<1>:d     r6.2<0;1,0>:d     r69.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r7      r90:2   a0.0        0x22001504           {ExBSO,A@1,$4} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L15040                  L15040
L14904:
(W)     mov (1|M0)               r2.0<1>:ud    0x2824:uw
(W)     mov (1|M0)               r4.0<1>:ud    0x2804:uw
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.2<0;1,0>:d     1024:w               {$4.src}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$8.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L15040:
        join (8|M0)                          L16768
L15056:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     2:w
(W)     add3 (1|M0)              r3.0<1>:d     r4.0<0;0>:d       r76.0<0;0>:d      r79.0<0>:d       {I@2}
(W)     mul (1|M0)               r6.2<1>:d     r3.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.allrd                           ($4,$10)
        add (8|M0)               r7.0<1>:d     r6.2<0;1,0>:d     r69.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r7      r92:2   a0.0        0x22001504           {ExBSO,A@1,$13} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L15328                  L15328
L15192:
(W)     mov (1|M0)               r2.0<1>:ud    0x2828:uw
(W)     mov (1|M0)               r4.0<1>:ud    0x2808:uw
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.2<0;1,0>:d     1024:w               {$13.src}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$14.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L15328:
        join (8|M0)                          L16768
L15344:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     3:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     3:w
(W)     add3 (1|M0)              r3.0<1>:d     r4.0<0;0>:d       r76.0<0;0>:d      r79.0<0>:d       {I@2}
(W)     mul (1|M0)               r6.2<1>:d     r3.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.allrd                           ($2,$13)
        add (8|M0)               r7.0<1>:d     r6.2<0;1,0>:d     r69.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r7      r94:2   a0.0        0x22001504           {ExBSO,A@1,$15} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L15616                  L15616
L15480:
(W)     mov (1|M0)               r2.0<1>:ud    0x282C:uw
(W)     mov (1|M0)               r4.0<1>:ud    0x280C:uw
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.2<0;1,0>:d     1024:w               {$15.src}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$5.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L15616:
        join (8|M0)                          L16768
L15632:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     4:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     4:w
(W)     add3 (1|M0)              r3.0<1>:d     r4.0<0;0>:d       r76.0<0;0>:d      r79.0<0>:d       {I@2}
(W)     mul (1|M0)               r6.2<1>:d     r3.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.allrd                           ($7,$15)
        add (8|M0)               r7.0<1>:d     r6.2<0;1,0>:d     r69.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r7      r96:2   a0.0        0x22001504           {ExBSO,A@1,$8} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L15904                  L15904
L15768:
(W)     mov (1|M0)               r2.0<1>:ud    0x2830:uw
(W)     mov (1|M0)               r4.0<1>:ud    0x2810:uw
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.2<0;1,0>:d     1024:w               {$8.src}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$9.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L15904:
        join (8|M0)                          L16768
L15920:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     5:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     5:w
(W)     add3 (1|M0)              r3.0<1>:d     r4.0<0;0>:d       r76.0<0;0>:d      r79.0<0>:d       {I@2}
(W)     mul (1|M0)               r6.2<1>:d     r3.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.allrd                           ($8,$14)
        add (8|M0)               r7.0<1>:d     r6.2<0;1,0>:d     r69.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r7      r98:2   a0.0        0x22001504           {ExBSO,A@1,$0} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L16192                  L16192
L16056:
(W)     mov (1|M0)               r2.0<1>:ud    0x2834:uw
(W)     mov (1|M0)               r4.0<1>:ud    0x2814:uw
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.2<0;1,0>:d     1024:w               {$0.src}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$3.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L16192:
        join (8|M0)                          L16768
L16208:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     6:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     6:w
(W)     add3 (1|M0)              r3.0<1>:d     r4.0<0;0>:d       r76.0<0;0>:d      r79.0<0>:d       {I@2}
(W)     mul (1|M0)               r6.2<1>:d     r3.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.allrd                           ($0,$5)
        add (8|M0)               r7.0<1>:d     r6.2<0;1,0>:d     r69.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r7      r100:2  a0.0        0x22001504           {ExBSO,A@1,$6} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L16480                  L16480
L16344:
(W)     mov (1|M0)               r2.0<1>:ud    0x2838:uw
(W)     mov (1|M0)               r4.0<1>:ud    0x2818:uw
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.2<0;1,0>:d     1024:w               {$6.src}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$13.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L16480:
        join (8|M0)                          L16768
L16496:
(W)     add (1|M0)               r2.0<1>:d     r6.0<0;1,0>:d     7:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.14<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     7:w
(W)     add3 (1|M0)              r3.0<1>:d     r4.0<0;0>:d       r76.0<0;0>:d      r79.0<0>:d       {I@2}
(W)     mul (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     1032:w               {Compacted,I@1}
        sync.allrd                           ($2,$6)
        add (8|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r69.0<1;1,0>:d   {Compacted,I@1}
        send.ugm (8|M0)          null     r7      r102:2  a0.0        0x22001504           {ExBSO,A@1,$7} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L16768                  L16768
L16632:
(W)     mov (1|M0)               r2.0<1>:ud    0x283C:uw
(W)     mov (1|M0)               r4.0<1>:ud    0x281C:uw
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r5       r4      null:0  0x0            0x02108500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.0<0;1,0>:d     1024:w               {$7.src}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mov (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f                    {Compacted,$8.dst}
(W)     send.ugm (1|M0)          null     r7      r5:1    a0.0        0x22009504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32x2t.a32.bss[a0.0]
L16768:
        join (8|M0)                          L16784
L16784:
(W)     mov (8|M0)               r127.0<1>:f   r104.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L16808:
(W)     mov (16|M0)              null<1>:ud    0xD4C90EB0:ud
(W)     mov (16|M0)              null<1>:ud    0x5B62F7C8:ud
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
