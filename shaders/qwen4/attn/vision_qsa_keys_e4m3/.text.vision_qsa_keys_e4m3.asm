L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x60:ud              {I@2}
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
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$2.src}
(W)     send.dc0 (8|M0)          r7       r127    null:0  0x0            0x021842FD           {A@1,$3} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r29.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2)
(W)     mov (2|M0)               r2.0<1>:ud    r5.4<1;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r30.5<1>:d    r29.1<0;1,0>:d                   {I@3}
(W)     send.ugm (1|M0)          r34      r2      null:0  0x0            0x02109580           {A@2,$4} // wr:1+0, rd:1; load.ugm.d32x2t.a64
        sync.nop                             null                             {Compacted,$4.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r30.5<0;1,0>:ud   r34.1<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L15768                  L15768
L432:
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r7.3<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r30.4<1>:d    r34.0<0;1,0>:d    r30.5<0;1,0>:d
(W)     add3 (1|M0)              r3.2<1>:d     r34.0<0;0>:d      r30.5<0;0>:d      1:w               {$1.dst}
(W)     mov (1|M0)               r2.0<1>:ud    8:w
(W)     shl (1|M0)               r30.3<1>:d    r30.5<0;1,0>:d    7:w
        mov (8|M0)               r32.0<1>:d    r1.0<1;1,0>:uw
(W)     and (1|M0)               r17.2<1>:d    r30.4<0;1,0>:d    3:w               {I@5}
(W)     shr (1|M0)               r17.3<1>:ud   r3.2<0;1,0>:ud    2:w               {I@5}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22109500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:d   r30.3<0;1,0>:d    r32.0<1;1,0>:d
(W)     cmp (1|M0)    (eq)f0.0   null<1>:d     r17.2<0;1,0>:d    3:w               {Compacted}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:ud    r17.3<0;1,0>:ud   r6.1<0;1,0>:ud
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:hf    0.0:hf
(W)     mov (1|M0)               r4.1<1>:hf    0x5:hf
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w
(W&f0.1) sel (1|M0)              r5.0<2>:b     r4.0<0;1,0>:w     4:w               {F@2}
(W&f0.0) sel (1|M0)              r5.2<2>:b     r4.1<0;1,0>:w     4:w               {F@1}
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     shl (1|M0)               r2.0<1>:d     r30.4<0;1,0>:d    7:w               {Compacted,$5.src}
(W)     mov (1|M0)               r30.2<1>:d    r5.0<0;1,0>:ub
(W)     mov (1|M0)               r30.1<1>:d    r5.2<0;1,0>:ub
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r32.0<1;1,0>:d   {I@4}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r30.2<0;1,0>:d    r30.1<0;1,0>:d   {I@3}
        shl (8|M0)               r31.0<1>:d    acc0.0<1;1,0>:d   2:w
(W)     mov (2|M0)               r33.0<1>:f    r3.0<1;1,0>:f                    {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          null     r31     r4:1    a0.0        0x22000504           {ExBSO,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(f0.1)  goto (8|M0)                          L15768                  L15768
L888:
(W)     shr (1|M0)               r2.0<1>:ud    r6.0<0;1,0>:ud    1:w
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r6.0<0;1,0>:ud    r32.0<1;1,0>:ud
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    r32.0<1;1,0>:ud  {I@2}
        add (8|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r32.0<1;1,0>:d   {Compacted,F@1}
        add (8|M0)               r102.0<1>:d   r32.0<1;1,0>:d    -r2.0<0;1,0>:d   {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r6.0<0;1,0>:ud    r32.0<1;1,0>:ud
(W)     mov (1|M0)               r30.7<1>:f    -0.0:f                               {Compacted}
(W)     mov (1|M0)               r30.6<1>:f    0x7FFFFF:f
(W)     mov (1|M0)               r30.0<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  sel (8|M0)               r35.0<1>:d    r3.0<1;1,0>:d     r102.0<1;1,0>:d  {I@3}
(f1.1)  goto (8|M0)                          L1088                  L1088
L1032:
(W)     mov (1|M0)               f1.0<1>:uw    r30.0<0;1,0>:uw                  {I@3}
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
(f1.0)  sel (8|M0)               r90.0<1>:d    r32.0<1;1,0>:d    r102.0<1;1,0>:d
        goto (8|M0)                          L1088                  L7608
L1088:
        join (8|M0)                          L7608
L1104:
(W)     mov (1|M0)               r4.0<1>:f     r6.0<0;1,0>:ud                   {Compacted,$6.src}
(W)     mov (1|M0)               f0.0<1>:uw    r30.0<0;1,0>:uw
(W)     and (1|M0)    (eq)f1.0   r4.1<1>:d     r4.0<0;1,0>:d     2139095040:d               {F@1}
(W)     and (1|M0)               r9.0<1>:d     r4.0<0;1,0>:d     8388607:d
(W)     mov (1|M0)               r4.2<1>:f     0x4F800000:f                               {Compacted}
(f0.0)  sel (8|M0)               r90.0<1>:d    r32.0<1;1,0>:d    r102.0<1;1,0>:d
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r4.1<0;1,0>:ud    0x64000000:ud              {I@3}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r9.0<0;1,0>:d     0:w               {I@3}
(W&f1.0) sel (1|M0)              r5.0<1>:f     r4.2<0;1,0>:f     1.0:f               {F@1}
        mov (8|M0)               r2.0<1>:f     r90.0<1;1,0>:ud                  {Compacted,I@3}
(W&~f1.1) sel (1|M0)             r6.2<1>:f     r5.0<0;1,0>:f     0x2F800000:f               {F@2}
(W&~f0.0) cmp (8|M0)  (eq)f0.0   null<1>:d     r4.1<0;1,0>:d     0:w
(W)     mul (1|M0)               r6.3<1>:f     r4.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
        mul (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:f     -2.0:f               {Compacted}
(W)     math.inv (1|M0)          r7.6<1>:f     r6.3<0;1,0>:f                    {@2,$7}
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r7.6<0;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
(W)     add (1|M0)               r2.0<1>:d     r33.1<0;1,0>:d    -1065350751:d               {F@2}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r6.2<0;1,0>:f    {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r4.0<0;1,0>:f    {I@2}
(~f1.1) sel (8|M0)               r64.0<1>:f    acc1.0<1;1,0>:f   1.0:f
        cmp (8|M0)    (eq)f1.0   null<1>:d     r64.0<1;1,0>:d    987371264:d               {F@1}
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r64.0<1;1,0>:d    969974724:d
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r64.0<1;1,0>:d    998371128:d
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r64.0<1;1,0>:d    992228577:d
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r64.0<1;1,0>:d    1030953463:d
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x9A1:uw              {I@6}
(~f1.0) goto (8|M0)                          L1536                  L1536
L1504:
        mov (8|M0)               r36.0<1>:f    0x3F7FFFFF:f
        goto (8|M0)                          L1536                  L7608
L1536:
        join (8|M0)                          L7608
L1552:
        mov (8|M0)               r87.0<1>:f    (abs)r64.0<1;1,0>:f              {Compacted}
(W)     and (1|M0)               r4.1<1>:d     r33.1<0;1,0>:d    8323072:d
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r87.0<1;1,0>:ud   0x7F7FFFFF:ud              {F@1}
(W)     add (1|M0)               r5.0<1>:d     r4.1<0;1,0>:d     65536:d               {I@2}
(W)     add (1|M0)               r2.0<1>:d     r33.1<0;1,0>:d    2139095040:d
(W)     mov (1|M0)               r6.2<1>:d     20:w
(W)     mov (1|M0)               a0.0<1>:ud    r7.5<0;1,0>:d                    {A@1}
(W)     shr (1|M0)               r8.0<1>:ud    r5.0<0;1,0>:ud    17:w               {I@4}
(~f1.0) cmp (8|M0)    (gt)f1.0   null<1>:d     r2.0<0;1,0>:d     -16777218:d               {I@4}
(W)     mad (1|M0)               r2.0<1>:ud    r6.4<0;0>:w       r8.0<0;0>:d       12:w               {I@2}
(W)     and (1|M0)               r33.5<1>:d    r33.1<0;1,0>:d    8388607:d
(W)     send.ugm (1|M0)          r9       r2      null:0  a0.0        0x2210A500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32x3t.a32.bss[a0.0]
(W)     mov (1|M0)               r33.3<1>:d    1065353216:d
(W)     mov (1|M0)               r12.0<1>:d    1073725440:d
(W)     bfn.0xF8 (1|M0)          r3.1<1>:ud    r33.1<0;0>:ud     r30.6<0;0>:ud     r33.3<0>:ud      {I@2} // s0&s1|s2
(W)     bfn.0xE0 (1|M0)          r7.6<1>:ud    r33.5<0;0>:ud     r33.3<0;0>:ud     r12.0<0>:d       {I@2} // (s0|s1)&s2
(W)     shr (1|M0)               r33.4<1>:ud   r33.1<0;1,0>:ud   23:w
(W)     add (1|M0)               r7.7<1>:f     r3.1<0;1,0>:f     -r7.6<0;1,0>:f   {A@2}
(W)     add (1|M0)               r3.2<1>:d     r33.4<0;1,0>:d    -127:w               {I@1}
(W)     add (1|M0)               r3.0<1>:d     r33.1<0;1,0>:d    1081999360:d
(W)     mov (1|M0)               r4.0<1>:f     r3.2<0;1,0>:d                    {Compacted,I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:d     r3.0<0;1,0>:d     2147221505:d               {I@1}
(W)     mul (1|M0)               r3.2<1>:f     r4.0<0;1,0>:f     0x3805FDF4:f               {F@1}
(W)     mul (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f     0x3F317000:f
(W)     mul (1|M0)               r9.3<1>:f     r9.2<0;1,0>:f     r7.6<0;1,0>:f    {$8.dst}
(W)     mul (1|M0)               r4.2<1>:f     r7.7<0;1,0>:f     r9.2<0;1,0>:f
(W)     add (1|M0)               r10.3<1>:f    r9.3<0;1,0>:f     -1.0:f               {Compacted,F@2}
(W)     mov (2|M0)               r10.0<1>:ud   r9.0<1;1,0>:ud
(W)     add (1|M0)               r4.3<1>:f     r4.2<0;1,0>:f     r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r4.1<1>:f     r10.0<0;1,0>:f    r10.3<0;1,0>:f   {I@1}
(W)     mul (1|M0)               r4.4<1>:f     r4.3<0;1,0>:f     0.25:f               {F@2}
(W)     mul (1|M0)               r2.1<1>:f     r4.3<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r5.0<1>:f     -r4.4<0;1,0>:f    0x3EAAAAAB:f               {F@2}
(W)     add (1|M0)               r8.2<1>:f     r3.2<0;1,0>:f     r10.1<0;1,0>:f
(W)     mul (1|M0)               r6.2<1>:f     r4.3<0;1,0>:f     r5.0<0;1,0>:f    {F@2}
(W&~f1.1) sel (1|M0)             r7.7<1>:d     r4.2<0;1,0>:d     0:w
(W)     add (1|M0)               r2.0<1>:f     r6.2<0;1,0>:f     -0.5:f               {Compacted,F@1}
(W)     add (1|M0)               r8.1<1>:f     r3.1<0;1,0>:f     r4.1<0;1,0>:f
(W)     mul (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@2}
(W&f1.1) sel (1|M0)              r5.0<1>:d     r4.2<0;1,0>:d     0:w
(W)     add (1|M0)               r7.6<1>:f     r8.2<0;1,0>:f     r8.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r33.2<1>:f    r8.1<0;1,0>:f     r7.7<0;1,0>:f    {I@2}
(W)     add (1|M0)               r7.6<1>:f     r7.6<0;1,0>:f     r5.0<0;1,0>:f    {A@1}
        mul (8|M0)               acc0.0<1>:f   r64.0<1;1,0>:f    4097.0:f
(W)     add (1|M0)               r6.2<1>:f     r33.2<0;1,0>:f    r7.6<0;1,0>:f    {F@2}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r64.0<1;1,0>:f  {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r6.2<0;1,0>:f     4097.0:f               {F@2}
        add (8|M0)               r89.0<1>:f    acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
(W)     add (1|M0)               r2.1<1>:f     r6.2<0;1,0>:f     r2.0<0;1,0>:f    {F@2}
        add (8|M0)               r101.0<1>:f   r64.0<1;1,0>:f    -r89.0<1;1,0>:f  {Compacted,F@2}
(W)     add (1|M0)               r7.3<1>:f     r2.1<0;1,0>:f     -r2.0<0;1,0>:f   {F@2}
        mul (8|M0)               r105.0<1>:f   r89.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r3.0<1>:f     (abs)r105.0<1;1,0>:f             {Compacted,F@1}
(~f1.0) cmp (8|M0)    (gt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(f1.0)  goto (8|M0)                          L2704                  L2704
L2360:
        mul (8|M0)               acc0.0<1>:f   r105.0<1;1,0>:f   1.442695e+00:f
(W)     add (1|M0)               r2.0<1>:f     r33.2<0;1,0>:f    -r7.3<0;1,0>:f
        add (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
(W)     add (1|M0)               r3.0<1>:f     r7.6<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,A@2}
        add (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r101.0<1;1,0>:f   r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r101.0<1;1,0>:f   r3.0<0;1,0>:f    {Compacted,F@3}
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   0x3F317200:f
        mul (8|M0)               r9.0<1>:f     r89.0<1;1,0>:f    r3.0<0;1,0>:f    {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0x35BFBE8E:f
        add (8|M0)               acc2.0<1>:f   r105.0<1;1,0>:f   -acc3.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     acc1.0<1;1,0>:f  {F@4}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   -acc0.0<1;1,0>:f
        shl (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    23:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               r36.0<1>:d    r12.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L2704                  L7608
L2704:
        join (8|M0)                          L7608
L2720:
        add (8|M0)               r3.0<1>:d     r87.0<1;1,0>:d    -2139095040:d
        shr (8|M0)               r2.0<1>:ud    r64.0<1;1,0>:ud   23:w
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    0xC0000000:ud              {I@2}
(W)     and (1|M0)               r33.2<1>:d    r33.4<0;1,0>:d    255:w
        and (8|M0)               r109.0<1>:d   r64.0<1;1,0>:d    8388607:d
        and (8|M0)               r88.0<1>:d    r2.0<1;1,0>:d     255:w               {Compacted,I@4}
(~f1.0) goto (8|M0)                          L2872                  L2872
L2824:
(W)     mov (1|M0)               r2.0<2>:b     0:w
        mov (8|M0)               r5.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L2872                  L3200
L2872:
        join (8|M0)                          L3200
L2888:
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r87.0<1;1,0>:ud   0x4B7FFFFF:ud
(~f0.0) goto (8|M0)                          L2968                  L2968
L2920:
(W)     mov (1|M0)               r2.0<2>:b     2:w
        mov (8|M0)               r5.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L2968                  L3200
L2968:
        join (8|M0)                          L3200
L2984:
        add (8|M0)               r2.0<1>:d     r87.0<1;1,0>:d    8388608:d
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    23:w               {I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     31:w               {Compacted,I@1}
        shl (8|M0)               r106.0<1>:d   r87.0<1;1,0>:d    acc0.0<1;1,0>:d
        and (8|M0)    (eq)f1.1   null<1>:d     r106.0<1;1,0>:d   8388607:d               {I@1}
(f1.1)  goto (8|M0)                          L3120                  L3120
L3072:
(W)     mov (1|M0)               r2.0<2>:b     0:w
        mov (8|M0)               r5.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L3120                  L3200
L3120:
        join (8|M0)                          L3200
L3136:
        and (8|M0)    (eq)f0.0   null<1>:d     r106.0<1;1,0>:d   8388608:d
(W)     mov (1|M0)               r2.0<1>:hf    0x2:hf                              {I@4}
(f0.0)  sel (8|M0)               r3.0<2>:b     r2.0<0;1,0>:w     1:w               {F@1}
        mov (8|M0)               r5.0<1>:b     r3.0<2;1,0>:b                    {I@1}
L3200:
        join (8|M0)                          L7608
L3216:
(W)     cmp (8|M0)    (ne)f0.0   null<1>:d     r33.2<0;1,0>:d    127:w
(W)     and (1|M0)               r2.0<1>:d     r33.1<0;1,0>:d    -2139095041:d
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r64.0<1;0>:ud     r30.6<0;0>:ud     r88.0<1>:ud      // s0&s1|s2
(W&~f0.0) cmp (8|M0)  (ne)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w               {I@2}
(f0.0)  cmp (8|M0)    (ne)f0.0   null<1>:d     r3.0<1;1,0>:d     0:w               {I@2}
(f0.0)  goto (8|M0)                          L3360                  L3360
L3312:
        add (8|M0)               r4.0<1>:f     r64.0<1;1,0>:f    r33.1<0;1,0>:f   {Compacted}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r33.3<0;0>:ud     r4.0<1;0>:ud      r30.7<0>:ud      {F@1} // s0|s1&s2
        mul (8|M0)               r36.0<1>:f    r2.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,I@1}
        goto (8|M0)                          L3360                  L7608
L3360:
        join (8|M0)                          L7608
L3376:
(W)     cmp (8|M0)    (ne)f1.1   null<1>:d     r33.2<0;1,0>:d    255:w
        cmp (8|M0)    (ne)f1.0   null<1>:d     r88.0<1;1,0>:d    255:w
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r33.5<0;1,0>:d    0:w
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r109.0<1;1,0>:d   0:w
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.0)  sel (8|M0)               r4.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw
        and (8|M0)    (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r4.0<1;1,0>:uw   {I@1}
(f1.0)  goto (8|M0)                          L3544                  L3544
L3520:
        add (8|M0)               r36.0<1>:f    r64.0<1;1,0>:f    r33.1<0;1,0>:f   {Compacted}
        goto (8|M0)                          L3544                  L7608
L3544:
        join (8|M0)                          L7608
L3560:
(W)     cmp (8|M0)    (ne)f0.0   null<1>:f     r33.1<0;1,0>:f    0.0:f
(W)     shr (1|M0)               r16.3<1>:ud   r33.1<0;1,0>:ud   31:w
        mov (8|M0)               r83.0<1>:d    r5.0<1;1,0>:ub
(f0.0)  goto (8|M0)                          L4048                  L4048
L3624:
        and (8|M0)               acc0.0<1>:d   r83.0<1;1,0>:d    r16.3<0;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r7.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w
        cmp (8|M0)    (gt)f1.1   null<1>:d     r64.0<1;1,0>:d    -1:w
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@2}
(W)     mul (1|M0)               r7.3<1>:f     r33.1<0;1,0>:f    r33.1<0;1,0>:f
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r104     r2      null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(f1.1)  goto (8|M0)                          L4008                  L4008
L3760:
        sync.nop                             null                             {Compacted,$9.src}
(W)     and (1|M0)    (eq)f1.1   r2.0<1>:d     r7.3<0;1,0>:d     2139095040:d               {F@1}
(W)     mov (1|M0)               r2.1<1>:ud    0x4F800000:ud
(W)     and (1|M0)               r6.2<1>:d     r7.3<0;1,0>:d     8388607:d
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x64000000:ud              {I@3}
(W&f1.1) sel (1|M0)              r3.0<1>:f     r2.1<0;1,0>:f     1.0:f               {I@3}
(W&~f1.0) sel (1|M0)             r4.0<1>:f     r3.0<0;1,0>:f     0x2F800000:f               {F@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r6.2<0;1,0>:d     0:w               {A@1}
(W)     mul (1|M0)               r4.1<1>:f     r7.3<0;1,0>:f     r4.0<0;1,0>:f
(W)     math.inv (1|M0)          r5.0<1>:f     r4.1<0;1,0>:f                    {@1,$10}
(W&~f1.0) cmp (8|M0)  (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     0:w
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               acc0.0<1>:f   r5.0<0;1,0>:f     r104.0<1;1,0>:f  {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<0;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r104.0<1;1,0>:f   r7.3<0;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r36.0<1>:f    acc0.0<1;1,0>:f   1.0:f
        goto (8|M0)                          L4008                  L7608
L4008:
        join (8|M0)                          L4048
L4024:
        mul (8|M0)               r36.0<1>:f    r7.3<0;1,0>:f     r104.0<1;1,0>:f  {Compacted,$9.dst}
        goto (8|M0)                          L4048                  L7608
L4048:
        join (8|M0)                          L7608
L4064:
        cmp (8|M0)    (ne)f0.0   null<1>:d     r88.0<1;1,0>:d    255:w               {A@2}
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(~f1.1) cmp (8|M0)    (ne)f1.1   null<1>:d     r83.0<1;1,0>:d    0:w
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r33.1<0;1,0>:f    -1.0:f               {A@1}
(f1.1)  goto (8|M0)                          L7528                  L7528
L4136:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r88.0<1;1,0>:d    255:w               {F@1}
(f1.1)  cmp (8|M0)    (ne)f1.1   null<1>:d     r33.2<0;1,0>:d    255:w
(f1.1)  goto (8|M0)                          L4608                  L4608
L4184:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r33.2<0;1,0>:ud   0x7F:uw
        cmp (8|M0)    (gt)f0.0   null<1>:d     r64.0<1;1,0>:d    -1:w
(f1.1)  goto (8|M0)                          L4552                  L4552
L4232:
(f0.0)  goto (8|M0)                          L4344                  L4344
L4248:
        and (8|M0)               acc0.0<1>:d   r83.0<1;1,0>:d    r16.3<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r7.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2436:w               {I@1}
        send.ugm (8|M0)          r36      r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L4344                  L7608
L4344:
        join (8|M0)                          L4552
L4360:
        and (8|M0)               acc0.0<1>:d   r83.0<1;1,0>:d    r16.3<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r7.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     (abs)r33.1<0;1,0>:f  inf:f
        or (8|M0)                r4.0<1>:d     r4.0<1;1,0>:d     2408:w               {I@1}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mul (1|M0)               r2.0<1>:f     r33.1<0;1,0>:f    r33.1<0;1,0>:f   {$9.src}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r8       r4      null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r64.0<1;1,0>:f   {Compacted,F@1}
(f1.0)  mov (8|M0)               r3.0<1>:f     inf:f
        sync.allwr                           ($11,$12)
        mul (8|M0)               r36.0<1>:f    r3.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L4552                  L7608
L4552:
        join (8|M0)                          L4608
L4568:
        mul (8|M0)               acc0.0<1>:f   r64.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted}
(~f0.0) sel (8|M0)               r36.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {$11.dst}
        goto (8|M0)                          L4608                  L7608
L4608:
        join (8|M0)                          L7528
L4624:
        sync.nop                             null                             {Compacted,$11.src}
(W)     cmp (1|M0)    (gt)f1.0   r2.0<1>:f     r33.1<0;1,0>:f    0.0:f               {$9.src}
(W)     mov (1|M0)               r3.0<1>:d     -r2.0<0;1,0>:d                   {F@1}
        or (8|M0)     (eq)f0.0   null<1>:d     r83.0<1;1,0>:d    r3.0<0;1,0>:d    {I@1}
(~f0.0) goto (8|M0)                          L4720                  L4720
L4696:
        mov (8|M0)               r36.0<1>:f    qnan(0x0):f                               {Compacted,$11.dst}
        goto (8|M0)                          L4720                  L7608
L4720:
        join (8|M0)                          L7528
L4736:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r33.2<0;1,0>:d    0:w
(W)     mul (1|M0)               r2.0<1>:f     (abs)r33.1<0;1,0>:f  0x5F800000:f            {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r16.7<1>:f    0x807FFFFF:f
(W&f0.0) sel (1|M0)              r4.0<1>:f     r2.0<0;1,0>:f     (abs)r33.1<0;1,0>:f {F@2}
(W)     and (1|M0)               r3.0<1>:d     r4.0<0;1,0>:d     7864320:d               {F@1}
(W)     bfn.0xF8 (1|M0)          r16.2<1>:ud   r4.0<0;0>:ud      r16.7<0;0>:ud     r33.3<0>:ud      // s0&s1|s2
(W)     add (1|M0)               r4.1<1>:d     r3.0<0;1,0>:d     524288:d               {I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r4.1<0;1,0>:ud    20:w               {I@1}
(W)     shl (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r7.6<1>:d     r5.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r8.0<1>:ud    r5.1<0;1,0>:d     924:w               {I@2}
(W)     mov (1|M0)               r5.0<1>:f     (abs)r4.0<0;1,0>:f               {Compacted,I@2}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x22108500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r8.0<1>:ud    r7.6<0;1,0>:d     960:w               {$13.src}
(W)     mov (1|M0)               r16.6<1>:f    r9.0<0;1,0>:f                    {Compacted,$13.dst}
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x22109500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     mul (1|M0)               r6.2<1>:f     r16.6<0;1,0>:f    r16.2<0;1,0>:f
(W)     and (1|M0)               r2.0<1>:d     r6.2<0;1,0>:d     1966080:d               {F@1}
(W)     add (1|M0)               r6.3<1>:d     r2.0<0;1,0>:d     131072:d               {I@1}
(W)     shr (1|M0)               r3.0<1>:ud    r6.3<0;1,0>:ud    18:w               {I@1}
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r2.0<1>:d     r3.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r10.0<1>:ud   r3.1<0;1,0>:d     1032:w               {I@2}
(W)     add (1|M0)               r12.0<1>:ud   r2.0<0;1,0>:d     1068:w               {I@2}
(W)     send.ugm (1|M0)          r11      r10     null:0  a0.0        0x22108500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.ugm (1|M0)          r10      r12     null:0  a0.0        0x22109500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     -1060634624:d
(W)     mov (2|M0)               r17.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$14.dst}
(W)     mov (1|M0)               r16.5<1>:f    r11.0<0;1,0>:f                   {Compacted,$15.dst}
(W)     mov (2|M0)               r16.0<1>:f    r10.0<1;1,0>:f                   {Compacted,$0.dst}
(W)     mul (1|M0)               r4.1<1>:f     r6.2<0;1,0>:f     r16.5<0;1,0>:f   {F@2}
(W)     asr (1|M0)               r6.2<1>:d     r3.0<0;1,0>:d     23:w               {Compacted,A@1}
(W)     and (1|M0)               r4.2<1>:d     r4.1<0;1,0>:d     507904:d
(W)     add (1|M0)               r5.1<1>:d     r4.2<0;1,0>:d     16384:w               {I@1}
(W)     shr (1|M0)               r7.7<1>:ud    r5.1<0;1,0>:ud    15:w               {I@1}
(W)     mov (1|M0)               r5.2<1>:hf    -qnan(0x1C0):hf                              {I@1}
(W)     shl (1|M0)               r2.1<1>:d     r7.7<0;1,0>:d     2:w
(W)     shl (1|M0)               r9.2<1>:d     r7.7<0;1,0>:d     3:w
(W)     add (1|M0)               r13.0<1>:ud   r2.1<0;1,0>:d     1140:w               {I@2}
(W)     add (1|M0)               r14.0<1>:ud   r9.2<0;1,0>:d     1208:w               {I@2}
(W)     send.ugm (1|M0)          r11      r13     null:0  a0.0        0x22108500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r15      r14     null:0  a0.0        0x22109500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W&f0.0) sel (1|M0)              r3.1<1>:d     r5.2<0;1,0>:w     0:w               {F@1}
(W)     add (1|M0)               r8.0<1>:d     r6.2<0;1,0>:d     r3.1<0;1,0>:d    {I@1}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (1|M0)               r14.7<1>:f    r8.0<0;1,0>:d                    {Compacted,I@1}
        and (8|M0)               acc0.0<1>:d   r83.0<1;1,0>:d    r16.3<0;1,0>:d
(W)     add (1|M0)               r14.5<1>:f    r17.0<0;1,0>:f    r14.7<0;1,0>:f   {F@1}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w
(W)     add (1|M0)               r14.4<1>:f    r14.5<0;1,0>:f    r16.0<0;1,0>:f   {F@1}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     2408:w               {I@1}
        send.ugm (8|M0)          r36      r8      null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r16.4<1>:f    r11.0<0;1,0>:f                   {Compacted,$1.dst}
(W)     mov (2|M0)               r14.0<1>:f    r15.0<1;1,0>:f                   {Compacted,$2.dst}
(W)     mul (1|M0)               r14.6<1>:f    r4.1<0;1,0>:f     r16.4<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.3<1>:f    r14.4<0;1,0>:f    r14.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r14.2<1>:f    r14.6<0;1,0>:f    0xBFB88000:f               {F@2}
(W)     add (1|M0)               r33.5<1>:f    r14.3<0;1,0>:f    r14.2<0;1,0>:f   {F@1}
(W)     shr (1|M0)               r2.0<1>:ud    r33.5<0;1,0>:ud   23:w               {F@1}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r108.0<1>:d   r3.0<0;1,0>:d     r88.0<1;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r108.0<1;1,0>:ud  0x109:uw              {I@1}
(f1.0)  goto (8|M0)                          L5760                  L5760
L5640:
        xor (8|M0)               r2.0<1>:d     r33.5<0;1,0>:d    r64.0<1;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.5<0;1,0>:d                    {A@1}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    29:w               {I@2}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     4:w               {Compacted,I@1}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2396:w
        send.ugm (8|M0)          r3       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    acc0.0<1;1,0>:f  {$11.dst}
        goto (8|M0)                          L5760                  L7608
L5760:
        join (8|M0)                          L7528
L5776:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r108.0<1;1,0>:ud  0xC0:uw
(~f1.1) goto (8|M0)                          L7528                  L7608
L5808:
(W)     mul (1|M0)               r9.0<1>:f     r16.6<0;1,0>:f    r16.5<0;1,0>:f
(W)     add (1|M0)               r2.0<1>:f     r14.7<0;1,0>:f    -r14.5<0;1,0>:f
(W)     add (1|M0)               r3.1<1>:f     r14.5<0;1,0>:f    -r14.4<0;1,0>:f
(W)     mul (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     r16.4<0;1,0>:f   {Compacted,F@3}
(W)     add (1|M0)               r3.0<1>:f     r17.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r4.0<1>:f     r16.0<0;1,0>:f    r3.1<0;1,0>:f    {Compacted,F@3}
(W)     mul (1|M0)               r2.0<1>:f     r16.2<0;1,0>:f    4097.0:f
(W)     mul (1|M0)               r10.3<1>:f    r10.0<0;1,0>:f    4097.0:f               {F@4}
(W)     add (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r2.1<1>:f     r2.0<0;1,0>:f     -r16.2<0;1,0>:f  {F@3}
(W)     add (1|M0)               r3.0<1>:f     r10.3<0;1,0>:f    -r10.0<0;1,0>:f  {Compacted,F@3}
(W)     add (1|M0)               r4.1<1>:f     r14.4<0;1,0>:f    -r14.3<0;1,0>:f
(W)     add (1|M0)               r10.1<1>:f    r2.0<0;1,0>:f     -r2.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r4.0<1>:f     r10.3<0;1,0>:f    -r3.0<0;1,0>:f   {Compacted,F@3}
(W)     add (1|M0)               r5.0<1>:f     r14.0<0;1,0>:f    r4.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r10.2<1>:f    r16.2<0;1,0>:f    -r10.1<0;1,0>:f  {F@3}
(W)     mul (1|M0)               r4.2<1>:f     r10.1<0;1,0>:f    r4.0<0;1,0>:f    {F@3}
(W)     add (1|M0)               r4.1<1>:f     r10.0<0;1,0>:f    -r4.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r6.2<1>:f     r5.1<0;1,0>:f     r5.0<0;1,0>:f    {F@4}
(W)     add (1|M0)               r5.0<1>:f     r4.2<0;1,0>:f     -r14.6<0;1,0>:f  {F@3}
(W)     mul (1|M0)               r5.1<1>:f     r10.2<0;1,0>:f    r4.0<0;1,0>:f
(W)     mul (1|M0)               r6.3<1>:f     r10.1<0;1,0>:f    r4.1<0;1,0>:f    {F@4}
(W)     add (1|M0)               r7.6<1>:f     r17.1<0;1,0>:f    r6.2<0;1,0>:f    {F@4}
(W)     add (1|M0)               r6.2<1>:f     r5.1<0;1,0>:f     r5.0<0;1,0>:f    {F@3}
(W)     mul (1|M0)               r2.0<1>:f     r10.2<0;1,0>:f    r4.1<0;1,0>:f
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r8.0<1>:f     r16.1<0;1,0>:f    r7.6<0;1,0>:f    {F@3}
(W)     add (1|M0)               r7.6<1>:f     r6.3<0;1,0>:f     r6.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r33.4<1>:f    r14.1<0;1,0>:f    r8.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.1<1>:f     r2.0<0;1,0>:f     r7.6<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.0<1>:f     r14.3<0;1,0>:f    -r33.5<0;1,0>:f
(W)     add (1|M0)               r8.5<1>:f     r14.2<0;1,0>:f    r8.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.4<1>:f     r14.2<0;1,0>:f    r8.0<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r3.0<1>:f     r8.5<0;1,0>:f     0x3DAB1EA1:f               {F@2}
(W)     add (1|M0)               r13.0<1>:f    r8.4<0;1,0>:f     r8.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.2<1>:f     -r3.0<0;1,0>:f    0x3E246F69:f               {F@2}
(W)     add (1|M0)               r2.0<1>:f     r33.4<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@2}
(W)     mul (1|M0)               r9.0<1>:f     r8.5<0;1,0>:f     r8.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r7.5<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r11.0<1>:f    r9.0<0;1,0>:f     0xBEB1C35D:f               {F@1}
(W)     mul (1|M0)               r5.0<1>:f     r8.5<0;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r12.0<1>:f    r5.0<0;1,0>:f     8.941205e-04:f               {F@1}
(W)     mul (1|M0)               r13.1<1>:f    r8.5<0;1,0>:f     r12.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r2.1<1>:f     r33.5<0;1,0>:f    r13.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r4.1<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r33.5<0;1,0>:f    -r2.1<0;1,0>:f
(W)     mul (1|M0)               r6.3<1>:f     r4.1<0;1,0>:f     4097.0:f               {F@2}
(W)     add (1|M0)               r3.0<1>:f     r2.1<0;1,0>:f     -r4.1<0;1,0>:f
(W)     add (1|M0)               r5.0<1>:f     r6.3<0;1,0>:f     -r4.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r4.2<1>:f     r2.0<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r7.6<1>:f     r6.3<0;1,0>:f     -r5.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r4.0<1>:f     r13.1<0;1,0>:f    r2.2<0;1,0>:f
(W)     add (1|M0)               r7.7<1>:f     r4.1<0;1,0>:f     -r7.6<0;1,0>:f   {F@2}
        mul (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               acc1.0<1>:f   r101.0<1;1,0>:f   r7.7<0;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   r89.0<1;1,0>:f    r7.7<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r101.0<1;1,0>:f   r7.6<0;1,0>:f    {Compacted}
        add (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   98304.0:f               {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f
(W)     add (1|M0)               r6.2<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f
        shl (8|M0)               r9.0<1>:d     r3.0<1;1,0>:d     3:w               {Compacted,F@4}
        add (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     -98304.0:f               {Compacted}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1016:w               {Compacted,I@1}
        mul (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    r6.2<0;1,0>:f    {Compacted,F@3}
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1344:w               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc2.0<1;1,0>:f
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r84      r9      null:0  a0.0        0x22201500           {ExBSO,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f
        shl (8|M0)               r13.0<1>:d    r3.0<1;1,0>:d     10:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        asr (8|M0)               r103.0<1>:d   r13.0<1;1,0>:d    17:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   5.550411e-02:f
        add (8|M0)               r4.0<1>:f     acc1.0<1;1,0>:f   2.402265e-01:f
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r4.0<1>:f     acc1.0<1;1,0>:f   6.931472e-01:f
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r84.0<1;1,0>:f   {Compacted,$5.dst}
        add (8|M0)               r107.0<1>:f   acc0.0<1;1,0>:f   r85.0<1;1,0>:f   {Compacted}
        add (8|M0)               r82.0<1>:f    r84.0<1;1,0>:f    r107.0<1;1,0>:f  {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r82.0<1;1,0>:ud   23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r86.0<1>:d    acc0.0<1;1,0>:d   r103.0<1;1,0>:d
        cmp (8|M0)    (lt)f1.0   null<1>:d     r86.0<1;1,0>:d    255:w               {I@1}
(f1.0)  goto (8|M0)                          L6960                  L6960
L6936:
        mul (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    inf:f               {Compacted,$11.dst}
        goto (8|M0)                          L6960                  L7608
L6960:
        join (8|M0)                          L7528
L6976:
        cmp (8|M0)    (gt)f0.0   null<1>:d     r86.0<1;1,0>:d    0:w
(f0.0)  goto (8|M0)                          L7456                  L7456
L7008:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r86.0<1;1,0>:d    -10:w
(f1.1)  goto (8|M0)                          L7216                  L7216
L7040:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r86.0<1;1,0>:ud   0xFFFFFFDF:ud
(f1.0)  goto (8|M0)                          L7104                  L7104
L7072:
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    0.0:f               {Compacted,F@1}
        goto (8|M0)                          L7104                  L7608
L7104:
        join (8|M0)                          L7216
L7120:
        shl (8|M0)               r3.0<1>:d     r103.0<1;1,0>:d   23:w               {Compacted}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   r36.0<1;1,0>:f    5.421011e-20:f               {Compacted,F@1}
        add (8|M0)               acc2.0<1>:d   r3.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   2139095040:d
        mul (8|M0)               r4.0<1>:f     r82.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r36.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L7216                  L7608
L7216:
        join (8|M0)                          L7456
L7232:
        mul (8|M0)               acc0.0<1>:f   r82.0<1;1,0>:f    4097.0:f
        shl (8|M0)               r4.0<1>:d     r103.0<1;1,0>:d   23:w               {Compacted,F@3}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r82.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc2.0<1>:d   r4.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r10.0<1>:f    r84.0<1;1,0>:f    -r82.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2139095040:d
        add (8|M0)               acc1.0<1>:f   r107.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r82.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               r9.0<1>:f     r36.0<1;1,0>:f    5.421011e-20:f               {Compacted,$11.dst}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     acc2.0<1;1,0>:f  {F@2}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f
        add (8|M0)               r36.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L7456                  L7608
L7456:
        join (8|M0)                          L7528
L7472:
        shl (8|M0)               r4.0<1>:d     r86.0<1;1,0>:d    23:w               {Compacted,F@4}
        bfn.0xEA (8|M0)          r4.0<1>:ud    r4.0<1;0>:ud      r82.0<1;0>:ud     r16.7<0>:ud      {I@1} // s0|s1&s2
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L7528                  L7608
L7528:
        join (8|M0)                          L7608
L7544:
        sync.nop                             null                             {Compacted,$11.src}
        shl (8|M0)               r2.0<1>:d     r83.0<1;1,0>:d    2:w               {Compacted,$9.src}
(W)     mov (1|M0)               a0.0<1>:ud    r7.5<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@2}
        send.ugm (8|M0)          r36      r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
L7608:
        join (8|M0)                          L15768
L7624:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r6.0<0;1,0>:ud    r32.0<1;1,0>:ud
(W)     mul (8|M0)               acc0.0<1>:ud  r90.0<1;1,0>:ud   0xAAAB:uw
        mach (8|M0)              r8.0<1>:ud    r90.0<1;1,0>:ud   0xAAAAAAAB:ud              {AccWrEn,$11.src}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                              {$9.src}
(W)     mov (1|M0)               r39.2<1>:uw   f1.1<0;1,0>:uw
        shr (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:ud    1:w               {I@3}
(W)     mov (1|M0)               f1.0<1>:uw    r39.2<0;1,0>:uw                  {I@2}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.3<0;1,0>:ud   r6.1<0;1,0>:ud
        mad (8|M0)               r75.0<1>:d    r90.0<1;0>:d      r9.0<1;0>:d       -3:w               {I@3}
(f0.1)  sel (8|M0)               r4.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {$6.src}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:d     r17.2<0;1,0>:d    3:w
        cmp (8|M0)    (eq)f0.0   null<1>:d     r75.0<1;1,0>:d    0:w               {Compacted,I@3}
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw
(W)     add3 (1|M0)              r38.2<1>:d    r34.0<0;0>:d      r30.5<0;0>:d      -3:w
(W)     mov (1|M0)               r38.1<1>:ud   0x3E2AAAAB:ud
(W)     mov (1|M0)               r7.3<1>:ud    0x3F000000:ud
(W)     mov (1|M0)               r38.0<1>:ud   0x3C088887:ud
(W)     mov (1|M0)               r37.7<1>:ud   0xB95009D4:ud
(W)     mov (1|M0)               r37.6<1>:ud   0x3636DF25:ud
(W)     mov (1|M0)               r37.5<1>:f    1.589691e-10:f
(W)     mov (1|M0)               r37.4<1>:f    -2.505076e-08:f
(W)     mov (1|M0)               r39.0<1>:f    0x27C234C4:f
(W)     mov (1|M0)               r37.3<1>:f    0x33A22168:f
(W)     mov (1|M0)               r33.2<1>:f    0x3FC90FDA:f
(W)     mov (1|M0)               r38.7<1>:f    0x3F22F983:f
(W)     mov (1|M0)               r37.2<1>:f    0x3D2AAAAB:f
(W)     mov (1|M0)               r37.1<1>:f    0xBAB60B60:f
(W)     mov (1|M0)               r37.0<1>:f    2.48006e-05:f
(W)     mov (1|M0)               r34.7<1>:f    0xB492923A:f
(W)     mov (1|M0)               r34.6<1>:f    0xAD47D74E:f
(W)     mov (1|M0)               r34.5<1>:f    0x310F74F6:f
(W)     mov (1|M0)               r7.5<1>:d     31:w
(W)     mov (1|M0)               r38.6<1>:d    8388608:d
(W)     mov (1|M0)               r34.4<1>:f    -1.666666e-01:f
(W)     mov (1|M0)               r34.3<1>:f    0x3C08876A:f
(W)     mov (1|M0)               r34.2<1>:f    0x362EDEF8:f
(W)     mov (1|M0)               r33.7<1>:f    0xB94FB7FF:f
(W)     mov (1|M0)               r33.6<1>:f    -5.126688e-12:f
(W)     mov (1|M0)               r33.5<1>:f    0xB4222000:f
(W)     mov (1|M0)               r33.4<1>:f    -9.675026e-04:f
(W)     mov (1|M0)               r33.3<1>:f    -3.140625e+00:f
(W)     mov (1|M0)               r38.5<1>:d    1056964608:d
(W)     mov (1|M0)               r38.4<1>:f    0x3EA2F983:f
(W)     mov (1|M0)               r38.3<1>:f    0x4B400000:f                               {Compacted}
(W)     mov (1|M0)               r7.7<1>:d     0:w
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r39.2<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
        and (8|M0)    (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r4.0<1;1,0>:uw
(W)     mov (1|M0)               r39.3<1>:uw   f0.0<0;1,0>:uw
L8400:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r7.7<0;1,0>:d     0:w               {I@4}
(f0.0)  goto (8|M0)                          L8496                  L8496
L8432:
(W)     mov (1|M0)               f1.0<1>:uw    r39.2<0;1,0>:uw                  {I@5}
(~f1.0) goto (8|M0)                          L8496                  L12792
L8464:
(W)     mov (1|M0)               r7.6<1>:d     r38.2<0;1,0>:d
        goto (8|M0)                          L8496                  L8544
L8496:
        join (8|M0)                          L8544
L8512:
(~f1.1) goto (8|M0)                          L8544                  L12728
L8528:
(W)     mov (1|M0)               r7.6<1>:d     r30.4<0;1,0>:d
L8544:
        join (8|M0)                          L12728
L8560:
(W)     mov (1|M0)               a0.0<1>:ud    r7.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:ud    r7.6<0;1,0>:d     4:w               {I@3}
(W)     mov (1|M0)               f0.1<1>:uw    r39.3<0;1,0>:uw
        cmp (8|M0)    (eq)f1.0   r13.0<1>:d    r75.0<1;1,0>:d    2:w
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x2210B500           {ExBSO,A@3,$7} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     mov (4|M0)               r10.0<1>:f    r3.0<1;1,0>:f                    {$7.dst}
(f0.1)  sel (8|M0)               r4.0<1>:d     r10.0<0;1,0>:d    0:w               {F@1}
        cmp (8|M0)    (eq)f0.1   r12.0<1>:d    r75.0<1;1,0>:d    1:w
        cmp (8|M0)    (eq)f0.1   r14.0<1>:d    r75.0<1;1,0>:d    3:w
        bfn.0xD8 (8|M0)          r4.0<1>:ud    r12.0<1;0>:ud     r10.1<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r4.0<1>:ud    r13.0<1;0>:ud     r10.2<0;0>:ud     r4.0<1>:ud       {I@1} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r4.0<1>:ud    r14.0<1;0>:ud     r10.3<0;0>:ud     r4.0<1>:ud       {I@1} // s0&s1|~s0&s2
        mov (8|M0)               r8.0<1>:f     r4.0<1;1,0>:ud                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r58.0<1>:f    r36.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@1}
        cmp (8|M0)    (gt)f0.1   null<1>:f     (abs)r58.0<1;1,0>:f  10000.0:f            {F@1}
        mov (8|M0)               r66.0<1>:f    (abs)r58.0<1;1,0>:f              {Compacted}
(f0.1)  goto (8|M0)                          L9192                  L9192
L8816:
        mad (8|M0)               r2.0<1>:f     r38.3<0;0>:f      (abs)r58.0<1;0>:f  r38.4<0>:f
        add (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:f     0xCB400000:f               {Compacted,F@1}
        shl (8|M0)               r4.0<1>:d     r2.0<1;1,0>:d     31:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   (abs)r58.0<1;0>:f  acc0.0<1;0>:f    r33.3<0>:f
        mad (8|M0)               r12.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r33.4<0>:f
        bfn.0xEA (8|M0)          r2.0<1>:ud    r38.5<0;0>:ud     r12.0<1;0>:ud     r30.7<0>:ud      {F@1} // s0|s1&s2
        mad (8|M0)               acc1.0<1>:f   r12.0<1;0>:f      acc0.0<1;0>:f     r33.5<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,I@1}
        mad (8|M0)               r9.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r33.6<0>:f
        mad (8|M0)               acc0.0<1>:f   (abs)r58.0<1;0>:f  acc2.0<1;0>:f    r33.3<0>:f
        mul (8|M0)               r13.0<1>:f    r9.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r33.4<0>:f
        mad (8|M0)               acc1.0<1>:f   r33.7<0;0>:f      r13.0<1;0>:f      r34.2<0>:f       {F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r33.5<0>:f
        xor (8|M0)               r10.0<1>:d    r4.0<1;1,0>:d     r9.0<1;1,0>:d    {Compacted}
        mad (8|M0)               r20.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r33.6<0>:f
        mad (8|M0)               acc0.0<1>:f   r34.3<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        mul (8|M0)               r9.0<1>:f     r20.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,A@1}
        mad (8|M0)               acc0.0<1>:f   r34.4<0;0>:f      acc0.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r33.7<0;0>:f      r9.0<1;0>:f       r34.2<0>:f       {F@2}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    acc0.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   r34.3<0;0>:f      acc1.0<1;0>:f     r9.0<1>:f        {Compacted}
        bfn.0x78 (8|M0)          acc2.0<1>:ud  r12.0<1;0>:ud     r30.7<0;0>:ud     r20.0<1>:ud      // (~s0|~s1)^~s2
        mad (8|M0)               r16.0<1>:f    r10.0<1;0>:f      acc0.0<1;0>:f     r10.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r34.4<0;0>:f      acc1.0<1;0>:f     r9.0<1>:f        {Compacted}
        bfn.0x96 (8|M0)          r18.0<1>:ud   acc2.0<1;0>:ud    r4.0<1;0>:ud      r30.7<0>:ud      // s0^s1^s2
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f
        bfn.0x78 (8|M0)          r70.0<1>:ud   r58.0<1;0>:ud     r30.7<0;0>:ud     r16.0<1>:ud      {F@3} // (~s0|~s1)^~s2
        mad (8|M0)               r69.0<1>:f    r18.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted,I@2}
        goto (8|M0)                          L9192                  L12648
L9192:
        join (8|M0)                          L12648
L9208:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r66.0<1;0>:ud     r30.6<0;0>:ud     r38.6<0>:ud      // s0&s1|s2
        shr (8|M0)               r4.0<1>:ud    r66.0<1;1,0>:ud   23:w
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {A@1}
        mach (8|M0)              r3.0<1>:d     r2.0<1;1,0>:d     -28220501:d
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw
        mach (8|M0)              r8.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1011060801:d
(W)     mov (1|M0)               r5.0<1>:hf    -qnan(0x1E0):hf
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw
        add (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -614296167:d
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw
        mach (8|M0)              r17.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw
        add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r8.0<1>:d     r2.0<1;1,0>:d     -181084736:d
        add (8|M0)               r16.0<1>:d    -r4.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw
        add (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -64530479:d
        addc (8|M0)              r21.0<1>:ud   r12.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw
        add (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r8.0<1>:d     r2.0<1;1,0>:d     1313084713:d
        addc (8|M0)              r23.0<1>:ud   r17.0<1;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r8.0<1>:d     r4.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw
        add (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d     r24.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:d     -1560706194:d
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r8.0<1;1,0>:ud    0x1F:uw
        addc (8|M0)              r25.0<1>:ud   r18.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        and (8|M0)               r20.0<1>:d    r8.0<1;1,0>:d     31:w               {Compacted}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f0.1)  sel (8|M0)               acc2.0<1>:d   r5.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r26.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r13.0<1>:d    acc2.0<1;0>:d     r4.0<1;0>:d       -120:w
(f0.1)  sel (8|M0)               r27.0<1>:d    r19.0<1;1,0>:d    r21.0<1;1,0>:d
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r13.0<1;1,0>:ud   0x1F:uw              {I@2}
(f0.1)  sel (8|M0)               r28.0<1>:d    r15.0<1;1,0>:d    r19.0<1;1,0>:d
(f0.1)  sel (8|M0)               r18.0<1>:d    r3.0<1;1,0>:d     r10.0<1;1,0>:d
(f0.1)  sel (8|M0)               r17.0<1>:d    r23.0<1;1,0>:d    r25.0<1;1,0>:d
(f1.0)  sel (8|M0)               r19.0<1>:d    r5.0<0;1,0>:w     0:w
(f0.1)  sel (8|M0)               r9.0<1>:d     r21.0<1;1,0>:d    r23.0<1;1,0>:d
        add3 (8|M0)              r3.0<1>:d     r19.0<1;0>:d      acc2.0<1;0>:d     r8.0<1>:d        {I@2}
(f0.1)  sel (8|M0)               acc2.0<1>:d   r10.0<1;1,0>:d    r15.0<1;1,0>:d
(f0.1)  mov (8|M0)               r14.0<1>:f    r25.0<1;1,0>:f
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r3.0<1;1,0>:ud    0x1F:uw              {A@1}
(f1.0)  mov (8|M0)               r14.0<1>:f    r17.0<1;1,0>:f
(~f1.0) mov (8|M0)               r18.0<1>:d    acc2.0<1;1,0>:d
(f1.0)  mov (8|M0)               r17.0<1>:f    r9.0<1;1,0>:f
(f0.1)  sel (8|M0)               r10.0<1>:d    r5.0<0;1,0>:w     0:w
(f1.0)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f
        add3 (8|M0)              r10.0<1>:d    r10.0<1;0>:d      r19.0<1;0>:d      r13.0<1>:d       {I@1}
(f1.0)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f
(f1.0)  mov (8|M0)               r28.0<1>:d    acc2.0<1;1,0>:d                  {F@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x1F:uw              {I@2}
(f0.1)  mov (8|M0)               r14.0<1>:f    r17.0<1;1,0>:f
(f0.1)  mov (8|M0)               r17.0<1>:f    r9.0<1;1,0>:f
(f0.1)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f
(f1.0)  sel (8|M0)               r11.0<1>:d    r17.0<1;1,0>:d    r14.0<1;1,0>:d   {F@2}
(f1.0)  sel (8|M0)               r15.0<1>:d    r5.0<0;1,0>:w     0:w
(f1.0)  sel (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r17.0<1;1,0>:d   {F@1}
(~f0.1) mov (8|M0)               r18.0<1>:f    r28.0<1;1,0>:f                   {I@5}
(f0.1)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r16.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r15.0<1;1,0>:d    -r10.0<1;1,0>:d  {F@1}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
(f1.0)  sel (8|M0)               r2.0<1>:d     r27.0<1;1,0>:d    r9.0<1;1,0>:d
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
(f0.1)  sel (8|M0)               r4.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@3}
(f1.0)  sel (8|M0)               r3.0<1>:d     r18.0<1;1,0>:d    r27.0<1;1,0>:d
        shr (8|M0)               r14.0<1>:ud   r2.0<1;1,0>:ud    r16.0<1;1,0>:d   {I@4}
        shr (8|M0)               r8.0<1>:ud    r4.0<1;1,0>:ud    29:w               {I@3}
        shr (8|M0)               r16.0<1>:ud   r3.0<1;1,0>:ud    r16.0<1;1,0>:d   {I@3}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@3}
        and (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted,I@3}
(f0.1)  mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:f                   {I@2}
        shl (8|M0)               r9.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r24.0<1>:d    -r3.0<1;1,0>:d                   {I@2}
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r14.0<1>:ud   r9.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@3} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
(f0.1)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r14.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r15.0<1>:ud   r2.0<1;0>:ud      r7.5<0;0>:ud      r7.5<0>:ud       // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r13.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@4}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r8.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r13.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r18.0<1>:ud   r8.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r5.0<1>:f     0.5:f                               {Compacted}
        lzd (8|M0)               r16.0<1>:ud   r14.0<1;1,0>:ud                  {I@1}
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    -r9.0<1;1,0>:d   {Compacted}
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r7.5<0;0>:ud      r7.5<0>:ud       // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w
        shr (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d
        add3 (8|M0)              acc2.0<1>:d   r2.0<1;0>:d       r16.0<1;0>:d      1:w
        add3 (8|M0)              r17.0<1>:d    r13.0<1;0>:d      r10.0<1;0>:d      r5.0<0>:d        {F@1}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@3}
        shl (8|M0)               r19.0<1>:d    acc2.0<1;1,0>:d   23:w
(W)     mov (1|M0)               r5.0<1>:f     -4.056482e+31:f                               {Compacted,I@3}
        mul (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    0x3FC90FDA:f               {I@1}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   9:w
(W)     mov (1|M0)               r9.0<1>:f     1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r17.0<1;0>:f      r33.2<0>:f
        add3 (8|M0)              r14.0<1>:d    r14.0<1;0>:d      -r19.0<1;0>:d     r5.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r4.0<1;1,0>:ud    30:w
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r37.3<0>:f       {Compacted}
        add3 (8|M0)              r13.0<1>:d    r14.0<1;0>:d      r10.0<1;0>:d      r9.0<0>:d        {A@2}
        add (8|M0)               r62.0<1>:d    r3.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r13.0<1;0>:f      r33.2<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f1.0   null<1>:d     r62.0<1;1,0>:d    1:w               {I@1}
        add (8|M0)               r55.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f
        add (8|M0)               acc2.0<1>:f   r55.0<1;1,0>:f    -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r54.0<1>:f    r55.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        add (8|M0)               r60.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.0)  goto (8|M0)                          L11536                  L11536
L11280:
        mad (8|M0)               acc0.0<1>:f   r34.5<0;0>:f      r54.0<1;0>:f      r34.6<0>:f       {F@2}
        mov (8|M0)               r3.0<1>:f     (abs)r55.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r34.7<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        add (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r37.0<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    0x3F480000:ud
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r11.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r37.1<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     -16777216:d
        mad (8|M0)               acc0.0<1>:f   r37.2<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r60.0<1;1,0>:f    -r55.0<1;1,0>:f  {Compacted}
(f0.1)  sel (8|M0)               r16.0<1>:f    r10.0<1;1,0>:f    0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    acc0.0<1;1,0>:f
(f1.0)  mov (8|M0)               r16.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f
        mad (8|M0)               acc1.0<1>:f   -r16.0<1;0>:f     r54.0<1;0>:f      r7.3<0>:f        {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r16.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r77.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f
        goto (8|M0)                          L11536                  L11672
L11536:
        join (8|M0)                          L11672
L11552:
        mad (8|M0)               acc0.0<1>:f   r37.4<0;0>:f      r54.0<1;0>:f      r37.5<0>:f
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r37.6<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r37.7<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r38.0<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r7.3<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r60.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r38.1<0>:f
        add (8|M0)               r77.0<1>:f    r55.0<1;1,0>:f    -acc0.0<1;1,0>:f
L11672:
        join (8|M0)                          L12648
L11688:
        shl (8|M0)               r4.0<1>:d     r62.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r66.0<1;1,0>:ud   0x7F7FFFFF:ud
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r58.0<1;1,0>:f  2.0:f
        bfn.0x78 (8|M0)          acc0.0<1>:ud  r4.0<1;0>:ud      r30.7<0;0>:ud     r58.0<1>:ud      {A@2} // (~s0|~s1)^~s2
        bfn.0x96 (8|M0)          r2.0<1>:ud    acc0.0<1;0>:ud    r77.0<1;0>:ud     r66.0<1>:ud      // s0^s1^s2
(~f1.0) sel (8|M0)               r70.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
(~f0.1) goto (8|M0)                          L12144                  L12144
L11792:
        mad (8|M0)               acc0.0<1>:f   r7.3<0;0>:f       (abs)r58.0<1;0>:f  r38.7<0>:f
        rndz (8|M0)              r4.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r4.0<1;1,0>:f     0x3FC90FDA:f               {F@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     0x33A22168:f
        add (8|M0)               acc2.0<1>:f   (abs)r58.0<1;1,0>:f  -acc0.0<1;1,0>:f
        mad (8|M0)               r3.0<1>:f     -acc0.0<1;0>:f    r4.0<1;0>:f       r33.2<0>:f
        add (8|M0)               acc3.0<1>:f   (abs)r58.0<1;1,0>:f  -acc2.0<1;1,0>:f
        mad (8|M0)               r12.0<1>:f    -acc1.0<1;0>:f    r4.0<1;0>:f       r37.3<0>:f
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   -acc0.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r4.0<1;1,0>:f     0x27C234C4:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -r3.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               r14.0<1>:f    -acc3.0<1;0>:f    r4.0<1;0>:f       r39.0<0>:f
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f
        mov (8|M0)               r62.0<1>:d    r4.0<1;1,0>:f                    {Compacted}
        add (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        mov (8|M0)               r60.0<1>:f    -r14.0<1;1,0>:f                  {Compacted,F@3}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -r12.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -acc3.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc3.0<1;1,0>:f
        add (8|M0)               r55.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f
        mul (8|M0)               r54.0<1>:f    r55.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,F@1}
L12144:
        join (8|M0)                          L12648
L12160:
        and (8|M0)    (eq)f0.1   null<1>:d     r62.0<1;1,0>:d    1:w               {I@2}
(f0.1)  goto (8|M0)                          L12336                  L12336
L12192:
        mad (8|M0)               acc0.0<1>:f   r37.4<0;0>:f      r54.0<1;0>:f      r37.5<0>:f       {F@1}
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r37.6<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r37.7<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r38.0<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r7.3<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r60.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r38.1<0>:f
        add (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r76.0<1>:f    -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L12336                  L12592
L12336:
        join (8|M0)                          L12592
L12352:
        mov (8|M0)               r3.0<1>:f     (abs)r55.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r34.5<0;0>:f      r54.0<1;0>:f      r34.6<0>:f
        add (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r34.7<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r11.0<1;1,0>:ud   0xAE6667:ud              {I@1}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     -16777216:d
        mad (8|M0)               acc0.0<1>:f   r37.0<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r60.0<1;1,0>:f    -r55.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc0.0<1>:f   r37.1<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
(f0.1)  sel (8|M0)               r16.0<1>:f    r10.0<1;1,0>:f    0.0:f               {I@1}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r3.0<1;1,0>:ud    0x3F480000:ud              {F@1}
        mad (8|M0)               acc0.0<1>:f   r37.2<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    acc0.0<1;1,0>:f
(f0.1)  mov (8|M0)               r16.0<1>:ud   0x3E900000:ud
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f
        mad (8|M0)               acc1.0<1>:f   -r16.0<1;0>:f     r54.0<1;0>:f      r7.3<0>:f        {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r16.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r76.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f
L12592:
        join (8|M0)                          L12648
L12608:
        shl (8|M0)               r4.0<1>:d     r62.0<1;1,0>:d    30:w               {Compacted}
        bfn.0x78 (8|M0)          r2.0<1>:ud    r4.0<1;0>:ud      r30.7<0;0>:ud     r76.0<1>:ud      {A@1} // (~s0|~s1)^~s2
(~f1.0) sel (8|M0)               r69.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L12648:
        join (8|M0)                          L12728
L12664:
(f0.0)  mov (8|M0)               r78.0<1>:ud   r69.0<1;1,0>:ud                  {F@1}
(f0.0)  mov (8|M0)               r79.0<1>:ud   r70.0<1;1,0>:ud
(~f0.0) mov (8|M0)               r80.0<1>:f    r69.0<1;1,0>:f
(~f0.0) mov (8|M0)               r81.0<1>:f    r70.0<1;1,0>:f
L12728:
        join (8|M0)                          L12792
L12744:
(~f0.0) goto (8|M0)                          L12792                  L12792
L12760:
(W)     add (1|M0)               r7.7<1>:d     r7.7<0;1,0>:d     1:w
(W)     jmpi                                 L8400
L12792:
        join (8|M0)                          L15768
L12808:
(W)     add3 (1|M0)              r3.0<1>:d     r30.4<0;0>:d      -r34.0<0;0>:d     -3:w
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r38.2<0;1,0>:ud   r34.0<0;1,0>:ud
(W)     shl (1|M0)               r2.0<1>:d     r38.2<0;1,0>:d    5:w               {Compacted}
(W)     add3 (1|M0)              r9.0<1>:d     r34.0<0;0>:d      r30.5<0;0>:d      -2:w
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     7:w               {Compacted,I@4}
(W)     and (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     -128:w               {Compacted,I@3}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r9.0<0;1,0>:ud    r34.0<0;1,0>:ud  {I@3}
(W&~f1.1) sel (1|M0)             r6.2<1>:d     r5.0<0;1,0>:d     0:w               {I@3}
(W)     add3 (1|M0)              r2.0<1>:d     r30.4<0;0>:d      -r34.0<0;0>:d     -2:w
        add3 (8|M0)              r100.0<1>:d   r6.4<0;0>:d       r4.0<0;0>:d       r32.0<1>:d       {I@4}
        add (8|M0)               acc0.0<1>:d   r6.2<0;1,0>:d     r32.0<1;1,0>:d   {I@3}
(W)     shl (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@3}
(W)     add3 (1|M0)              r6.2<1>:d     r34.0<0;0>:d      r30.5<0;0>:d      -1:w
        shl (8|M0)               r68.0<1>:d    r32.0<1;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r7.6<1>:d     r38.2<0;1,0>:d    9:w
(W)     add3 (1|M0)              r6.3<1>:d     r30.4<0;0>:d      -r34.0<0;0>:d     -1:w
(W)     mov (1|M0)               r33.4<1>:uw   f0.1<0;1,0>:uw
(W&~f0.1) sel (1|M0)             r3.0<1>:d     r4.0<0;1,0>:d     0:w               {I@6}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r6.2<0;1,0>:ud    r34.0<0;1,0>:ud  {I@6}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r30.4<0;1,0>:ud   r34.0<0;1,0>:ud
        add (8|M0)               r98.0<1>:d    r7.6<0;1,0>:d     r68.0<1;1,0>:d   {Compacted,I@6}
(W)     shl (1|M0)               r7.6<1>:d     r6.3<0;1,0>:d     7:w               {I@6}
        add (8|M0)               r10.0<1>:d    r3.0<0;1,0>:d     r32.0<1;1,0>:d   {Compacted,I@5}
(W&~f1.0) sel (1|M0)             r2.0<1>:d     r7.6<0;1,0>:d     0:w               {I@2}
(W&~f0.1) sel (1|M0)             r3.0<1>:d     r30.3<0;1,0>:d    0:w
(W)     shl (1|M0)               r5.0<1>:d     r9.0<0;1,0>:d     9:w               {Compacted}
        shl (8|M0)               r99.0<1>:d    acc0.0<1;1,0>:d   2:w
(W)     shl (1|M0)               r4.0<1>:d     r6.2<0;1,0>:d     9:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r32.0<1;1,0>:d   {I@4}
        add (8|M0)               acc2.0<1>:d   r2.0<0;1,0>:d     r32.0<1;1,0>:d
(W)     shl (1|M0)               r30.6<1>:d    r30.5<0;1,0>:d    9:w
(W)     shl (1|M0)               r30.7<1>:d    r29.8<0;1,0>:ub   2:w
        shl (8|M0)               r92.0<1>:d    r35.0<1;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r33.5<1>:uw   f1.1<0;1,0>:uw
(W)     mov (1|M0)               r30.4<1>:d    128:w
        shl (8|M0)               r97.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r96.0<1>:d    r5.0<0;1,0>:d     r68.0<1;1,0>:d   {Compacted,I@7}
        add (8|M0)               r94.0<1>:d    r4.0<0;1,0>:d     r68.0<1;1,0>:d   {Compacted,I@7}
        shl (8|M0)               r93.0<1>:d    acc0.0<1;1,0>:d   2:w
        shl (8|M0)               r95.0<1>:d    acc2.0<1;1,0>:d   2:w
L13344:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r30.2<0;1,0>:ud   0x4:uw              {F@1}
(W)     and (1|M0)               r30.3<1>:d    r30.2<0;1,0>:d    1:w
(f0.0)  goto (8|M0)                          L13768                  L13768
L13392:
(W)     mov (1|M0)               a0.2<1>:ud    r6.6<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r33.5<0;1,0>:uw
        sync.nop                             null                             {Compacted,$8.src}
        send.ugm (8|M0)          r2       r99     null:0  a0.2        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r3       r98     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r4       r97     null:0  a0.2        0x22100500           {ExBSO,A@7,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r8       r96     null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r9       r95     null:0  a0.2        0x22100500           {ExBSO,A@7,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r10      r94     null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r11      r93     null:0  a0.2        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r12      r31     null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$13.dst}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r2.0<1;1,0>:f    {$12.dst}
(W)     mov (1|M0)               f1.1<1>:uw    r33.4<0;1,0>:uw                  {F@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r10.0<1;1,0>:f    r9.0<1;1,0>:f    {$0.dst}
        sync.nop                             null                             {Compacted,$15.dst}
(f1.1)  sel (8|M0)               acc2.0<1>:f   r8.0<1;1,0>:f     r4.0<1;1,0>:f    {$14.dst}
        sync.nop                             null                             {Compacted,$4.dst}
(f0.1)  sel (8|M0)               acc3.0<1>:f   r12.0<1;1,0>:f    r11.0<1;1,0>:f   {$2.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f
        mul (8|M0)               r63.0<1>:f    acc0.0<1;1,0>:f   0.25:f               {Compacted}
        goto (8|M0)                          L13768                  L13880
L13768:
        join (8|M0)                          L13880
L13784:
        sync.nop                             null                             {Compacted,$9.src}
(W)     shl (1|M0)               r2.0<1>:d     r30.2<0;1,0>:d    7:w               {Compacted,$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     r30.6<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r32.0<1;1,0>:d   {A@1}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w
        send.ugm (8|M0)          r63      r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
L13880:
        join (8|M0)                          L15768
L13896:
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$8.src}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r2.0<1>:f     r63.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,I@1}
        mov (8|M0)               r5.0<1>:w     0x76543210:v
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r5.0<1;1,0>:w     0:w               {I@2}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f
(W)     add (1|M0)               r4.0<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14104                  L14104
L14072:
(W)     shl (1|M0)               r2.0<1>:d     r30.3<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r30.7<0;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@1}
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
L14104:
        join (8|M0)                          L15768
L14120:
(W)     send.slm (1|M0)          r2       r29     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$6.src}
(W)     mov (2|M0)               r3.10<1>:ub   r29.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$7.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               a0.0<1>:ud    r7.1<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r4.0<1>:d     r30.3<0;1,0>:d    6:w               {Compacted}
(W)     shl (1|M0)               r7.3<1>:d     r30.3<0;1,0>:d    9:w               {Compacted}
(W)     mov (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f                    {Compacted,I@2}
        send.ugm (8|M0)          r9       r68     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r7.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.slm (1|M0)          r8       r5      null:0  0x0            0x0210B500           {$14} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     add (1|M0)               r11.0<1>:d    r4.0<0;1,0>:d     16:w               {Compacted}
(W)     add (1|M0)               r13.0<1>:d    r4.0<0;1,0>:d     32:w               {Compacted}
        send.ugm (8|M0)          r10      r68     null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.slm (1|M0)          r12      r11     null:0  0x0            0x0210B500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     send.slm (1|M0)          r14      r13     null:0  0x0            0x0210B500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     add (1|M0)               r16.0<1>:d    r4.0<0;1,0>:d     48:w               {Compacted}
(W)     add (1|M0)               r2.0<1>:f     r8.0<0;1,0>:f     0.0:f               {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r17      r16     null:0  0x0            0x0210B500           {$2} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     add (1|M0)               r4.1<1>:f     r2.0<0;1,0>:f     r8.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$12.src}
(W)     add (1|M0)               r3.0<1>:f     r4.1<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.2<1>:f     r3.0<0;1,0>:f     r8.3<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     add (1|M0)               r7.6<1>:f     r6.2<0;1,0>:f     r12.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r5.0<1>:f     r7.6<0;1,0>:f     r12.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r12.4<1>:f    r5.0<0;1,0>:f     r12.2<0;1,0>:f   {F@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     add (1|M0)               r14.4<1>:f    r12.4<0;1,0>:f    r12.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r15.0<1>:f    r14.4<0;1,0>:f    r14.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r15.0<0;1,0>:f    r14.1<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r11.0<1>:f    r2.0<0;1,0>:f     r14.2<0;1,0>:f   {Compacted,F@1}
        add3 (8|M0)              r2.0<1>:d     r7.3<0;0>:d       r68.0<1;0>:d      128:w               {F@1}
(W)     add (1|M0)               r3.0<1>:f     r11.0<0;1,0>:f    r14.3<0;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     add (1|M0)               r6.2<1>:f     r3.0<0;1,0>:f     r17.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r8.0<1>:f     r6.2<0;1,0>:f     r17.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r7.6<1>:f     r8.0<0;1,0>:f     r17.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r18.0<1>:f    r7.6<0;1,0>:f     r17.3<0;1,0>:f   {F@1}
(W)     mul (1|M0)               r5.0<1>:f     r18.0<0;1,0>:f    0.0078125:f               {Compacted,F@1}
(W)     add (1|M0)               r12.0<1>:f    r5.0<0;1,0>:f     r33.0<0;1,0>:f   {Compacted,F@1}
(W)     math.rsqt (1|M0)         r13.0<1>:f    r12.0<0;1,0>:f                   {@1,$4}
        mul (8|M0)               acc0.0<1>:f   r63.0<1;1,0>:f    r13.0<0;1,0>:f   {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$15.dst}
(f0.0)  sel (8|M0)               r15.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {$13.dst}
        mul (8|M0)               r59.0<1>:f    acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,F@1}
        send.slm (8|M0)          null     r2      r59:1   0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r3       r29     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r8.2<1>:ud    0x0:ud
(W)     mov (2|M0)               r8.10<1>:ub   r29.11<0;1,0>:ub
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r8      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r6.0<0;1,0>:ud    r32.0<1;1,0>:ud
(~f1.1) goto (8|M0)                          L15000                  L15000
L14872:
        add3 (8|M0)              r2.0<1>:d     r7.3<0;0>:d       r92.0<1;0>:d      128:w               {$8.src}
(W)     mov (1|M0)               f1.1<1>:uw    r30.0<0;1,0>:uw
        send.slm (8|M0)          r10      r2      null:0  0x0            0x02100500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32.a32
(f0.0)  sel (8|M0)               acc0.0<1>:f   r79.0<1;1,0>:f    r81.0<1;1,0>:f
(f0.0)  sel (8|M0)               acc1.0<1>:f   r78.0<1;1,0>:f    r80.0<1;1,0>:f
(f1.1)  mov (8|M0)               r10.0<1>:f    -r10.0<1;1,0>:f                  {$7.dst}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@1}
        mad (8|M0)               r59.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r59.0<1>:f
L15000:
        join (8|M0)                          L15768
L15016:
        mov (8|M0)               r61.0<1>:f    (abs)r59.0<1;1,0>:f              {Compacted,F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r61.0<1;1,0>:ud   0x7F800000:ud              {F@1}
(~f1.1) goto (8|M0)                          L15088                  L15088
L15056:
        mov (8|M0)               r71.0<1>:d    127:w
        goto (8|M0)                          L15088                  L15336
L15088:
        join (8|M0)                          L15336
L15104:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r61.0<1;1,0>:ud   0x3C800000:ud
(f1.1)  goto (8|M0)                          L15240                  L15240
L15136:
        shr (8|M0)               r2.0<1>:ud    r61.0<1;1,0>:ud   20:w               {$8.src}
(W)     mov (1|M0)               r4.0<1>:f     0xC407FFFF:f
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     1:w               {Compacted,I@1}
        add3 (8|M0)              r3.0<1>:d     acc0.0<1;0>:d     r61.0<1;0>:d      r4.0<0>:d        {F@1}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    20:w               {I@1}
        sel (8|M0)    (lt)f0.0   r74.0<1>:ud   r3.0<1;1,0>:ud    0x7E:uw              {I@1}
        goto (8|M0)                          L15240                  L15288
L15240:
        join (8|M0)                          L15288
L15256:
        mul (8|M0)               acc0.0<1>:f   (abs)r59.0<1;1,0>:f  512.0:f            {Compacted}
        rnde (8|M0)              r3.0<1>:f     acc0.0<1;1,0>:f                  {Compacted,I@3}
        mov (8|M0)               r74.0<1>:ud   r3.0<1;1,0>:f                    {F@1}
L15288:
        join (8|M0)                          L15336
L15304:
        shr (8|M0)               acc0.0<1>:ud  r59.0<1;1,0>:ud   24:w
        bfn.0xF8 (8|M0)          r71.0<1>:ud   acc0.0<1;0>:ud    r30.4<0;0>:ud     r74.0<1>:ud      {I@3} // s0&s1|s2
L15336:
        join (8|M0)                          L15768
L15352:
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r8.0<1>:b     r71.0<4;1,0>:b                   {I@2}
(f0.0)  goto (8|M0)                          L15464                  L15464
L15392:
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r2.0<1>:ud    r8.0<1;1,0>:ub                   {I@3}
        send.ugm (8|M0)          null     r100    r2:1    a0.0        0x22000904           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d8u32.a32.bss[a0.0]
        goto (8|M0)                          L15464                  L15704
L15464:
        join (8|M0)                          L15704
L15480:
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r2.0<1>:d     r8.0<1;1,0>:ub                   {$8.src}
        and (8|M0)               r4.0<2>:b     r8.0<1;1,0>:b     127:w
(W)     shl (1|M0)               r5.0<1>:d     r30.2<0;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     20:w               {Compacted,I@3}
        cmp (8|M0)    (lt)f1.1   null<1>:w     r8.0<1;1,0>:b     0:w
        cmp (8|M0)    (eq)f0.0   null<1>:w     r4.0<2;1,0>:ub    127:w               {I@4}
(W)     or (1|M0)                r6.2<1>:d     r5.0<0;1,0>:d     r30.6<0;1,0>:d   {I@4}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     133169152:d               {I@4}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r6.2<0;1,0>:d     r32.0<1;1,0>:d   {I@3}
        mul (8|M0)               r3.0<1>:f     r2.0<1;1,0>:f     1.329228e+36:f               {Compacted,I@3}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w
(f1.1)  mov (8|M0)               r3.0<1>:f     -r3.0<1;1,0>:f                   {F@1}
(f0.0)  mov (8|M0)               r3.0<1>:f     qnan(0x3FFFFF):f
        send.ugm (8|M0)          null     r8      r3:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15704:
        join (8|M0)                          L15768
L15720:
(W)     add (1|M0)               r30.2<1>:d    r30.2<0;1,0>:d    1:w
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r30.2<0;1,0>:ud   r30.1<0;1,0>:ud  {I@1}
(f1.1)  goto.b (8|M0)                        L15768                  L13344
L15768:
        join (8|M0)                          L15784
L15784:
(W)     mov (8|M0)               r127.0<1>:f   r29.0<1;1,0>:f                   {Compacted,$3.src}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L15808:
(W)     mov (16|M0)              null<1>:ud    0x3EDB294E:ud
(W)     mov (16|M0)              null<1>:ud    0x43D728AF:ud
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
