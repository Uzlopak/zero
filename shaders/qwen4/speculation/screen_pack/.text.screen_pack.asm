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
(W)     mov (8|M0)               r89.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r4.3<0;1,0>:d     r89.2<0;1,0>:uw  {A@1}
(W)     mach (1|M0)              r2.0<1>:d     r4.3<0;1,0>:d     r89.1<0;1,0>:d   {$0.dst}
        add3 (8|M0)              r90.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r90.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L3584                  L3584
L376:
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     r90.0<1;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r43.0<1>:d    r90.0<1;1,0>:d    2:w               {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted,I@2}
        send.ugm (8|M0)          r92      r2      null:0  a0.0        0x22403500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r96      r3      null:0  a0.0        0x22403500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add (8|M0)               r4.0<1>:d     r2.0<1;1,0>:d     32:w               {Compacted}
        add (8|M0)               r6.0<1>:d     r2.0<1;1,0>:d     48:w               {Compacted}
        send.ugm (8|M0)          r100     r4      null:0  a0.0        0x22403500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r104     r6      null:0  a0.0        0x22403500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     64:w               {Compacted}
        add (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     80:w               {Compacted}
        send.ugm (8|M0)          r108     r7      null:0  a0.0        0x22403500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r112     r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     96:w               {Compacted}
        add (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     112:w               {Compacted}
        send.ugm (8|M0)          r116     r9      null:0  a0.0        0x22403500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r120     r10     null:0  a0.0        0x22403500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r91.0<1>:d    r90.0<1;1,0>:d    3:w               {Compacted}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r92.0<1;1,0>:f  (abs)r93.0<1;1,0>:f {Compacted,$3.dst}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r94.0<1;1,0>:f  (abs)r95.0<1;1,0>:f {Compacted}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   (abs)r96.0<1;1,0>:f  (abs)r97.0<1;1,0>:f {Compacted,$4.dst}
        sel (8|M0)    (ge)f0.0   acc3.0<1>:f   (abs)r98.0<1;1,0>:f  (abs)r99.0<1;1,0>:f {Compacted}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r18.0<1>:f    (abs)r100.0<1;1,0>:f  (abs)r101.0<1;1,0>:f {Compacted,$5.dst}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r102.0<1;1,0>:f  (abs)r103.0<1;1,0>:f {Compacted}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        sel (8|M0)    (ge)f0.0   r22.0<1>:f    (abs)r104.0<1;1,0>:f  (abs)r105.0<1;1,0>:f {Compacted,$6.dst}
        sel (8|M0)    (ge)f0.0   acc3.0<1>:f   (abs)r106.0<1;1,0>:f  (abs)r107.0<1;1,0>:f {Compacted}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   r18.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@6}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r26.0<1>:f    (abs)r108.0<1;1,0>:f  (abs)r109.0<1;1,0>:f {Compacted,$7.dst}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   (abs)r110.0<1;1,0>:f  (abs)r111.0<1;1,0>:f {Compacted}
        sel (8|M0)    (ge)f0.0   acc3.0<1>:f   r22.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@6}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r30.0<1>:f    (abs)r112.0<1;1,0>:f  (abs)r113.0<1;1,0>:f {Compacted,$8.dst}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r114.0<1;1,0>:f  (abs)r115.0<1;1,0>:f {Compacted}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   r26.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@6}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r34.0<1>:f    (abs)r116.0<1;1,0>:f  (abs)r117.0<1;1,0>:f {Compacted,$9.dst}
        sel (8|M0)    (ge)f0.0   r35.0<1>:f    (abs)r118.0<1;1,0>:f  (abs)r119.0<1;1,0>:f {Compacted}
        sel (8|M0)    (ge)f0.0   r33.0<1>:f    r30.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@6}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   (abs)r120.0<1;1,0>:f  (abs)r121.0<1;1,0>:f {Compacted,$10.dst}
        sel (8|M0)    (ge)f0.0   acc3.0<1>:f   (abs)r122.0<1;1,0>:f  (abs)r123.0<1;1,0>:f {Compacted}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   r34.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,F@5}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted,F@5}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r124.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f
        cmp (8|M0)    (gt)f0.1   null<1>:f     r124.0<1;1,0>:f   0.0:f               {F@1}
        mul (8|M0)               r42.0<1>:f    r124.0<1;1,0>:f   7.874016e-03:f
        send.ugm (8|M0)          null     r43     r42:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(f0.1)  math.inv (8|M0)          r2.0<1>:f     r124.0<1;1,0>:f                  {$12}
(f0.1)  mul (8|M0)               r125.0<1>:f   r2.0<1;1,0>:f     127.0:f               {$12.dst}
(~f0.1) mov (8|M0)               r125.0<1>:ud  0x0:ud                              {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        mul (8|M0)               acc0.0<1>:f   r93.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted,I@2}
        mul (8|M0)               acc1.0<1>:f   r94.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc3.0<1>:f   r98.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r48.0<1>:f    r101.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r49.0<1>:f    r102.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r3.0<1>:f     r92.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r7.0<1>:f     r95.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r28.0<1>:f    r96.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r47.0<1>:f    r100.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   -127.0:f
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   -127.0:f
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   -127.0:f
        sel (8|M0)    (ge)f0.0   acc3.0<1>:f   acc3.0<1;1,0>:f   -127.0:f
        sel (8|M0)    (ge)f0.0   r53.0<1>:f    r48.0<1;1,0>:f    -127.0:f               {F@7}
        sel (8|M0)    (ge)f0.0   r55.0<1>:f    r49.0<1;1,0>:f    -127.0:f               {F@7}
        mul (8|M0)               r31.0<1>:f    r99.0<1;1,0>:f    r125.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r50.0<1>:f    r103.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r67.0<1>:f    r105.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r68.0<1>:f    r106.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r69.0<1>:f    r107.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        sel (8|M0)    (ge)f0.0   r8.0<1>:f     r3.0<1;1,0>:f     -127.0:f
        sel (8|M0)    (ge)f0.0   r14.0<1>:f    r7.0<1;1,0>:f     -127.0:f
        sel (8|M0)    (ge)f0.0   r32.0<1>:f    r28.0<1;1,0>:f    -127.0:f
        sel (8|M0)    (ge)f0.0   r51.0<1>:f    r47.0<1;1,0>:f    -127.0:f
        sel (8|M0)    (lt)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   127.0:f
        sel (8|M0)    (lt)f0.0   acc1.0<1>:f   acc1.0<1;1,0>:f   127.0:f
        sel (8|M0)    (lt)f0.0   acc2.0<1>:f   acc2.0<1;1,0>:f   127.0:f
        sel (8|M0)    (lt)f0.0   acc3.0<1>:f   acc3.0<1;1,0>:f   127.0:f
        sel (8|M0)    (lt)f0.0   r54.0<1>:f    r53.0<1;1,0>:f    127.0:f
        sel (8|M0)    (lt)f0.0   r56.0<1>:f    r55.0<1;1,0>:f    127.0:f
        mul (8|M0)               r66.0<1>:f    r104.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        sel (8|M0)    (ge)f0.0   r38.0<1>:f    r31.0<1;1,0>:f    -127.0:f
        sel (8|M0)    (ge)f0.0   r57.0<1>:f    r50.0<1;1,0>:f    -127.0:f
        sel (8|M0)    (ge)f0.0   r72.0<1>:f    r67.0<1;1,0>:f    -127.0:f
        sel (8|M0)    (ge)f0.0   r74.0<1>:f    r68.0<1;1,0>:f    -127.0:f
        sel (8|M0)    (ge)f0.0   r76.0<1>:f    r69.0<1;1,0>:f    -127.0:f
        sel (8|M0)    (lt)f0.0   r9.0<1>:f     r8.0<1;1,0>:f     127.0:f
        sel (8|M0)    (lt)f0.0   r15.0<1>:f    r14.0<1;1,0>:f    127.0:f
        sel (8|M0)    (lt)f0.0   r33.0<1>:f    r32.0<1;1,0>:f    127.0:f
        sel (8|M0)    (lt)f0.0   r52.0<1>:f    r51.0<1;1,0>:f    127.0:f
        rnde (8|M0)              r21.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r23.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r41.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r43.0<1>:f    acc3.0<1;1,0>:f                  {Compacted,$11.src}
        rnde (8|M0)              r60.0<1>:f    r54.0<1;1,0>:f                   {Compacted}
        rnde (8|M0)              r62.0<1>:f    r56.0<1;1,0>:f                   {Compacted}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r66.0<1;1,0>:f    -127.0:f
        sel (8|M0)    (lt)f0.0   acc1.0<1>:f   r38.0<1;1,0>:f    127.0:f
        sel (8|M0)    (lt)f0.0   acc2.0<1>:f   r57.0<1;1,0>:f    127.0:f
        sel (8|M0)    (lt)f0.0   acc3.0<1>:f   r72.0<1;1,0>:f    127.0:f
        sel (8|M0)    (lt)f0.0   r75.0<1>:f    r74.0<1;1,0>:f    127.0:f
        sel (8|M0)    (lt)f0.0   r77.0<1>:f    r76.0<1;1,0>:f    127.0:f
        rnde (8|M0)              r16.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        rnde (8|M0)              r25.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
        rnde (8|M0)              r40.0<1>:f    r33.0<1;1,0>:f                   {Compacted}
        rnde (8|M0)              r59.0<1>:f    r52.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r22.0<4>:b    r21.0<1;1,0>:f
        mov (8|M0)               r24.0<4>:b    r23.0<1;1,0>:f
        mov (8|M0)               r42.0<4>:b    r41.0<1;1,0>:f
        mov (8|M0)               r44.0<4>:b    r43.0<1;1,0>:f
        mov (8|M0)               r61.0<4>:b    r60.0<1;1,0>:f
        mov (8|M0)               r63.0<4>:b    r62.0<1;1,0>:f                   {F@7}
        mul (8|M0)               r86.0<1>:f    r109.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r87.0<1>:f    r110.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r88.0<1>:f    r111.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        sel (8|M0)    (lt)f0.0   r71.0<1>:f    acc0.0<1;1,0>:f   127.0:f
        rnde (8|M0)              r45.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r64.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r79.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r81.0<1>:f    r75.0<1;1,0>:f                   {Compacted}
        rnde (8|M0)              r83.0<1>:f    r77.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r17.0<4>:b    r16.0<1;1,0>:f
        mov (8|M0)               r26.0<4>:b    r25.0<1;1,0>:f
        mov (8|M0)               r18.0<4>:b    r40.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r19.0<4>:b    r59.0<1;1,0>:f                   {F@7}
        mul (8|M0)               r23.0<1>:f    r113.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted,I@7}
        mul (8|M0)               r43.0<1>:f    r118.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted,I@7}
        mul (8|M0)               r62.0<1>:f    r122.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted,I@5}
        mov (8|M0)               r17.1<4>:b    r22.0<4;1,0>:b
        mul (8|M0)               r25.0<1>:f    r115.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted,I@4}
        mov (8|M0)               r18.1<4>:b    r42.0<4;1,0>:b
        mov (8|M0)               r19.1<4>:b    r61.0<4;1,0>:b
        mov (8|M0)               r17.2<4>:b    r24.0<4;1,0>:b
        mov (8|M0)               r18.2<4>:b    r44.0<4;1,0>:b
        mul (8|M0)               r42.0<1>:f    r117.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted,I@4}
        mov (8|M0)               r19.2<4>:b    r63.0<4;1,0>:b
        mul (8|M0)               r61.0<1>:f    r121.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted,I@4}
        mul (8|M0)               r24.0<1>:f    r114.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted,I@3}
        mul (8|M0)               r44.0<1>:f    r119.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted,I@2}
        mul (8|M0)               r63.0<1>:f    r123.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted,I@1}
        add (8|M0)               r2.0<1>:d     r5.2<0;1,0>:d     r91.0<1;1,0>:d   {Compacted}
        mul (8|M0)               r85.0<1>:f    r108.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r41.0<1>:f    r116.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r60.0<1>:f    r120.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        sel (8|M0)    (ge)f0.0   r4.0<1>:f     r86.0<1;1,0>:f    -127.0:f
        sel (8|M0)    (ge)f0.0   r6.0<1>:f     r87.0<1;1,0>:f    -127.0:f
        sel (8|M0)    (ge)f0.0   r8.0<1>:f     r88.0<1;1,0>:f    -127.0:f
        rnde (8|M0)              r78.0<1>:f    r71.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r46.0<4>:b    r45.0<1;1,0>:f
        mov (8|M0)               r65.0<4>:b    r64.0<1;1,0>:f
        mov (8|M0)               r80.0<4>:b    r79.0<1;1,0>:f
        mov (8|M0)               r82.0<4>:b    r81.0<1;1,0>:f
        mov (8|M0)               r84.0<4>:b    r83.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r28.0<1>:f    r23.0<1;1,0>:f    -127.0:f
        sel (8|M0)    (ge)f0.0   r49.0<1>:f    r43.0<1;1,0>:f    -127.0:f
        mul (8|M0)               r22.0<1>:f    r112.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   r62.0<1;1,0>:f    -127.0:f
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r25.0<1;1,0>:f    -127.0:f
        sel (8|M0)    (ge)f0.0   acc3.0<1>:f   r42.0<1;1,0>:f    -127.0:f
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   r61.0<1;1,0>:f    -127.0:f
        sel (8|M0)    (ge)f0.0   r30.0<1>:f    r24.0<1;1,0>:f    -127.0:f
        sel (8|M0)    (ge)f0.0   r51.0<1>:f    r44.0<1;1,0>:f    -127.0:f
        sel (8|M0)    (ge)f0.0   r70.0<1>:f    r63.0<1;1,0>:f    -127.0:f
        mov (8|M0)               r17.3<4>:b    r26.0<4;1,0>:b
        shl (8|M0)               r27.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@7}
        sel (8|M0)    (lt)f0.0   r5.0<1>:f     r4.0<1;1,0>:f     127.0:f
        sel (8|M0)    (lt)f0.0   r7.0<1>:f     r6.0<1;1,0>:f     127.0:f
        sel (8|M0)    (lt)f0.0   r9.0<1>:f     r8.0<1;1,0>:f     127.0:f
        mov (8|M0)               r20.0<4>:b    r78.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r45.0<1>:f    r41.0<1;1,0>:f    -127.0:f               {I@7}
        mov (8|M0)               r18.3<4>:b    r46.0<4;1,0>:b
        sel (8|M0)    (ge)f0.0   r64.0<1>:f    r60.0<1;1,0>:f    -127.0:f               {I@7}
        mov (8|M0)               r19.3<4>:b    r65.0<4;1,0>:b
        sel (8|M0)    (lt)f0.0   r29.0<1>:f    r28.0<1;1,0>:f    127.0:f
        sel (8|M0)    (lt)f0.0   r50.0<1>:f    r49.0<1;1,0>:f    127.0:f
        sel (8|M0)    (lt)f0.0   r69.0<1>:f    acc2.0<1;1,0>:f   127.0:f
        sel (8|M0)    (lt)f0.0   r33.0<1>:f    acc0.0<1;1,0>:f   127.0:f
        sel (8|M0)    (lt)f0.0   r48.0<1>:f    acc3.0<1;1,0>:f   127.0:f
        sel (8|M0)    (lt)f0.0   r67.0<1>:f    acc1.0<1;1,0>:f   127.0:f
        sel (8|M0)    (lt)f0.0   r31.0<1>:f    r30.0<1;1,0>:f    127.0:f
        sel (8|M0)    (lt)f0.0   r52.0<1>:f    r51.0<1;1,0>:f    127.0:f
        sel (8|M0)    (ge)f0.0   r26.0<1>:f    r22.0<1;1,0>:f    -127.0:f               {I@5}
        sel (8|M0)    (lt)f0.0   acc2.0<1>:f   r70.0<1;1,0>:f    127.0:f
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r85.0<1;1,0>:f    -127.0:f
        mov (8|M0)               r20.1<4>:b    r80.0<4;1,0>:b
        mov (8|M0)               r20.2<4>:b    r82.0<4;1,0>:b
        mov (8|M0)               r20.3<4>:b    r84.0<4;1,0>:b
        add (8|M0)               r21.0<1>:d    r27.0<1;1,0>:d    16:w               {Compacted,I@7}
        send.ugm (8|M0)          null     r27     r17:4   a0.0        0x22003504           {ExBSO,A@2,$13} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
        rnde (8|M0)              r15.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
        sel (8|M0)    (lt)f0.0   acc3.0<1>:f   r45.0<1;1,0>:f    127.0:f
        sel (8|M0)    (lt)f0.0   acc1.0<1>:f   r64.0<1;1,0>:f    127.0:f
        rnde (8|M0)              r35.0<1>:f    r29.0<1;1,0>:f                   {Compacted}
        rnde (8|M0)              r56.0<1>:f    r50.0<1;1,0>:f                   {Compacted}
        rnde (8|M0)              r75.0<1>:f    r69.0<1;1,0>:f                   {Compacted}
        rnde (8|M0)              r39.0<1>:f    r33.0<1;1,0>:f                   {Compacted}
        rnde (8|M0)              r54.0<1>:f    r48.0<1;1,0>:f                   {Compacted}
        rnde (8|M0)              r73.0<1>:f    r67.0<1;1,0>:f                   {Compacted}
        rnde (8|M0)              r37.0<1>:f    r31.0<1;1,0>:f                   {Compacted}
        rnde (8|M0)              r58.0<1>:f    r52.0<1;1,0>:f                   {Compacted}
        rnde (8|M0)              r77.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        sel (8|M0)    (lt)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   127.0:f
        rnde (8|M0)              r17.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$13.src}
        rnde (8|M0)              r19.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        sel (8|M0)    (lt)f0.0   acc2.0<1>:f   r26.0<1;1,0>:f    127.0:f
        mov (8|M0)               r16.0<4>:b    r15.0<1;1,0>:f
        rnde (8|M0)              r53.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r72.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r36.0<4>:b    r35.0<1;1,0>:f
        mov (8|M0)               r57.0<4>:b    r56.0<1;1,0>:f
        mov (8|M0)               r76.0<4>:b    r75.0<1;1,0>:f
        mov (8|M0)               r40.0<4>:b    r39.0<1;1,0>:f
        mov (8|M0)               r55.0<4>:b    r54.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r74.0<4>:b    r73.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r38.0<4>:b    r37.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r59.0<4>:b    r58.0<1;1,0>:f                   {F@7}
        mov (8|M0)               r78.0<4>:b    r77.0<1;1,0>:f                   {F@7}
        rnde (8|M0)              r10.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r18.0<4>:b    r17.0<1;1,0>:f                   {F@6}
        mov (8|M0)               r20.0<4>:b    r19.0<1;1,0>:f                   {F@5}
        rnde (8|M0)              r34.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r13.0<4>:b    r53.0<1;1,0>:f                   {F@4}
        mov (8|M0)               r14.0<4>:b    r72.0<1;1,0>:f                   {F@3}
        mov (8|M0)               r11.0<4>:b    r10.0<1;1,0>:f                   {F@2}
        mov (8|M0)               r12.0<4>:b    r34.0<1;1,0>:f                   {F@1}
        mov (8|M0)               r13.1<4>:b    r55.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r14.1<4>:b    r74.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r11.1<4>:b    r16.0<4;1,0>:b
        mov (8|M0)               r12.1<4>:b    r36.0<4;1,0>:b
        mov (8|M0)               r13.2<4>:b    r57.0<4;1,0>:b
        mov (8|M0)               r14.2<4>:b    r76.0<4;1,0>:b
        mov (8|M0)               r11.2<4>:b    r18.0<4;1,0>:b
        mov (8|M0)               r12.2<4>:b    r38.0<4;1,0>:b
        mov (8|M0)               r13.3<4>:b    r59.0<4;1,0>:b
        mov (8|M0)               r14.3<4>:b    r78.0<4;1,0>:b
        mov (8|M0)               r11.3<4>:b    r20.0<4;1,0>:b
        mov (8|M0)               r12.3<4>:b    r40.0<4;1,0>:b
        send.ugm (8|M0)          null     r21     r11:4   a0.0        0x22003504           {ExBSO,A@1,$14} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
L3584:
        join (8|M0)                          L3600
L3600:
(W)     mov (8|M0)               r127.0<1>:f   r89.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3624:
(W)     mov (16|M0)              null<1>:ud    0x143AEEA8:ud
(W)     mov (16|M0)              null<1>:ud    0x160928D1:ud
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
