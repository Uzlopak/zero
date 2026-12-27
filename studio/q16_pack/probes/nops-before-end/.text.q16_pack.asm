// block-loads with one token row a thread: unit = group * 16 + thread, token = unit / blocks, block = unit % blocks.
// Row t of a tile is 32 bytes, so each store writes half a cache line: for passes of at most 8 rows.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// the arguments are inline data: r1.0 = up surface, r1.1 = words surface, r1.4..6 = m, k, flags, r1.7 = x surface
(W)     mov (8|M0)               r5.0<1>:ud    r1.0<1;1,0>:ud
(W)     mov (2|M0)               r6.0<1>:ud    r1.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     and (1|M0)               r3.0<1>:ud    r0.2<0;1,0>:ud    0xFF:ud               {A@1}
(W)     shl (1|M0)               r3.1<1>:ud    r0.1<0;1,0>:ud    4:ud
(W)     add (1|M0)               r3.0<1>:ud    r3.0<0;1,0>:ud    r3.1<0;1,0>:ud       {A@1}
// r3.2 = blocks = k / 32, r3.3 = blocks - 1
(W)     shr (1|M0)               r3.2<1>:ud    r5.5<0;1,0>:ud    5:ud
(W)     add (1|M0)               r3.3<1>:d     r3.2<0;1,0>:d     -1:d                 {I@1}
(W)     and (1|M0)    (ne)f0.1   r3.4<1>:ud    r3.2<0;1,0>:ud    r3.3<0;1,0>:ud       {I@1}
(W&f0.1) jmpi Lgeneric {A@1}
(W)     fbl (1|M0)               r3.4<1>:ud    r3.2<0;1,0>:ud                          {A@1}
(W)     and (1|M0)               r3.6<1>:ud    r3.0<0;1,0>:ud    r3.3<0;1,0>:ud
(W)     shr (1|M0)               r3.5<1>:ud    r3.0<0;1,0>:ud    r3.4<0;1,0>:ud       {I@2}
Ltoken:
// r3.5 = token, r3.6 = block; r3.2:ud is also r3.4:uw from here on
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.5<0;1,0>:ud    r5.4<0;1,0>:ud       {A@1}
(~f0.0) goto (8|M0)                          Lend                  Lend
// r7 = byte offset of the row of the block
(W)     mul (1|M0)               r7.0<1>:d     r3.5<0;1,0>:d     r3.4<0;1,0>:uw       {A@1}
(W)     add (1|M0)               r7.0<1>:d     r7.0<0;1,0>:d     r3.6<0;1,0>:d        {I@1}
(W)     shl (1|M0)               r7.0<1>:d     r7.0<0;1,0>:d     7:w                  {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:ud                         {A@1}
        send.ugm (1|M0)          r10      r7      null:0  a0.0        0x2240E500           {ExBSO,A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     and (1|M0)               r9.0<1>:d     r5.6<0;1,0>:d     2:w
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r9.0<0;1,0>:d     0:w                  {I@1}
(f0.1)  goto (8|M0)                          Lplain                Lplain
// SiLU(x) * up, x in r10-r13, up in r14-r17
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:ud                         {A@1}
        send.ugm (1|M0)          r14      r7      null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mul (8|M0)               r26.0<1>:f    r10.0<1;1,0>:f    -1.442695e+00:f      {$1.dst}
        mul (8|M0)               r27.0<1>:f    r11.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r28.0<1>:f    r12.0<1;1,0>:f    -1.442695e+00:f
        mul (8|M0)               r29.0<1>:f    r13.0<1;1,0>:f    -1.442695e+00:f
        sync.nop                             null                             {Compacted,A@1}
        math.exp (8|M0)          r34.0<1>:f    r26.0<1;1,0>:f                   {$5}
        math.exp (8|M0)          r35.0<1>:f    r27.0<1;1,0>:f                   {$6}
        math.exp (8|M0)          r36.0<1>:f    r28.0<1;1,0>:f                   {$7}
        math.exp (8|M0)          r37.0<1>:f    r29.0<1;1,0>:f                   {$8}
        add (8|M0)               r42.0<1>:f    r34.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        add (8|M0)               r43.0<1>:f    r35.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        add (8|M0)               r44.0<1>:f    r36.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        add (8|M0)               r45.0<1>:f    r37.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,A@1}
        math.inv (8|M0)          r50.0<1>:f    r42.0<1;1,0>:f                   {$13}
        math.inv (8|M0)          r51.0<1>:f    r43.0<1;1,0>:f                   {$14}
        math.inv (8|M0)          r52.0<1>:f    r44.0<1;1,0>:f                   {$15}
        math.inv (8|M0)          r53.0<1>:f    r45.0<1;1,0>:f                   {$0}
        mul (8|M0)               r58.0<1>:f    r10.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r59.0<1>:f    r11.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r60.0<1>:f    r12.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r61.0<1>:f    r13.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               r10.0<1>:f    r58.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,F@4}
        mul (8|M0)               r11.0<1>:f    r59.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,F@4}
        mul (8|M0)               r12.0<1>:f    r60.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@4}
        mul (8|M0)               r13.0<1>:f    r61.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,F@4}
Lplain:
        join (8|M0)                          Lend
        sync.nop                             null                             {Compacted,$1.dst}
// r72.0 = peak |v| of the row
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r10.0<1;1,0>:f  (abs)r11.0<1;1,0>:f  {A@1}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r12.0<1;1,0>:f  (abs)r13.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r66.0<1>:f    acc0.0<1;1,0>:f      acc1.0<1;1,0>:f      {F@1}
(W)     mov (4|M0)               r68.0<1>:ud   r66.4<1;1,0>:ud                          {F@1}
(W)     sel (4|M0)    (ge)f0.0   r68.0<1>:f    r66.0<1;1,0>:f    r68.0<1;1,0>:f       {I@1}
(W)     mov (2|M0)               r70.0<1>:ud   r68.2<1;1,0>:ud                          {F@1}
(W)     sel (2|M0)    (ge)f0.0   r68.0<1>:f    r68.0<1;1,0>:f    r70.0<1;1,0>:f       {I@1}
(W)     sel (1|M0)    (ge)f0.0   r72.0<1>:f    r68.0<0;1,0>:f    r68.1<0;1,0>:f       {F@1}
        sync.nop                             null                             {Compacted,A@1}
(W)     math.inv (1|M0)          r73.0<1>:f    r72.0<0;1,0>:f                   {$9}
// r75.0 = 32767 / peak, 0 for a zero block
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r72.0<0;1,0>:f    0.0:f
(W)     mul (1|M0)               r73.1<1>:f    r73.0<0;1,0>:f    32767.0:f               {$9.dst}
(W&f1.0) sel (1|M0)              r75.0<1>:f    r73.1<0;1,0>:f    0.0:f               {F@1}
(W)     mul (1|M0)               r76.0<1>:f    r72.0<0;1,0>:f    3.051851e-05:f
        mul (8|M0)               r40.0<1>:f    r10.0<1;1,0>:f    r75.0<0;1,0>:f    {F@2}
        mul (8|M0)               r41.0<1>:f    r11.0<1;1,0>:f    r75.0<0;1,0>:f
        mul (8|M0)               r42.0<1>:f    r12.0<1;1,0>:f    r75.0<0;1,0>:f
        mul (8|M0)               r43.0<1>:f    r13.0<1;1,0>:f    r75.0<0;1,0>:f
// the scale word, at words[block * m + token]
(W)     mul (1|M0)               r77.0<1>:d    r5.4<0;1,0>:d     r3.12<0;1,0>:uw      {A@1}
(W)     add (1|M0)               r77.0<1>:d    r77.0<0;1,0>:d    r3.5<0;1,0>:d        {I@1}
(W)     shl (1|M0)               r90.0<1>:d    r77.0<0;1,0>:d    2:w                  {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:ud                         {A@1}
        send.ugm (1|M0)          null     r90     r76:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        rnde (8|M0)              r40.0<1>:f    r40.0<1;1,0>:f                       {Compacted,F@4}
        rnde (8|M0)              r41.0<1>:f    r41.0<1;1,0>:f                       {Compacted,F@4}
        rnde (8|M0)              r42.0<1>:f    r42.0<1;1,0>:f                       {Compacted,F@4}
        rnde (8|M0)              r43.0<1>:f    r43.0<1;1,0>:f                       {Compacted,F@4}
        mov (8|M0)               r96.0<1>:d    r40.0<1;1,0>:f                       {A@1}
        mov (8|M0)               r97.0<1>:d    r41.0<1;1,0>:f
        mov (8|M0)               r98.0<1>:d    r42.0<1;1,0>:f
        mov (8|M0)               r99.0<1>:d    r43.0<1;1,0>:f
// r80 = high bytes, r82 = low bytes
(W)     mov (16|M0)              r80.0<1>:b    r96.1<4;1,0>:b                       {I@3}
(W)     mov (16|M0)              r80.16<1>:b   r98.1<4;1,0>:b                       {I@2}
(W)     mov (16|M0)              r82.0<1>:b    r96.0<4;1,0>:b
(W)     mov (16|M0)              r82.16<1>:b   r98.0<4;1,0>:b
// tile address of the row: words[m * blocks + ((token / 8) * blocks + block) * 128 + (token % 8) * 8]
(W)     shr (1|M0)               r84.0<1>:ud   r3.5<0;1,0>:ud    3:ud                 {A@1}
(W)     and (1|M0)               r84.1<1>:ud   r3.5<0;1,0>:ud    7:ud
(W)     mul (1|M0)               r84.0<1>:d    r84.0<0;1,0>:d    r3.4<0;1,0>:uw       {I@2}
(W)     mul (1|M0)               r84.2<1>:d    r5.4<0;1,0>:d     r3.4<0;1,0>:uw
(W)     add (1|M0)               r84.0<1>:d    r84.0<0;1,0>:d    r3.6<0;1,0>:d        {I@2}
(W)     shl (1|M0)               r84.1<1>:d    r84.1<0;1,0>:d    3:w
(W)     shl (1|M0)               r84.0<1>:d    r84.0<0;1,0>:d    7:w                  {I@2}
(W)     add (1|M0)               r84.0<1>:d    r84.0<0;1,0>:d    r84.1<0;1,0>:d       {I@1}
(W)     add (1|M0)               r84.0<1>:d    r84.0<0;1,0>:d    r84.2<0;1,0>:d       {I@1}
(W)     shl (1|M0)               r85.0<1>:d    r84.0<0;1,0>:d    2:w                  {I@1}
(W)     add (1|M0)               r86.0<1>:d    r85.0<0;1,0>:d    256:w                {I@1}
        send.ugm (1|M0)          null     r85     r80:1   a0.0        0x2200B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
        send.ugm (1|M0)          null     r86     r82:1   a0.0        0x2200B704           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
Lend:
        join (8|M0)                          Ldone
Ldone:
(W)     mov (8|M0)               r127.0<1>:ud  r0.0<1;1,0>:ud                         {A@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// k / 32 not a power of two: the token is a float quotient, corrected by one either way
Lgeneric:
(W)     mov (1|M0)               r9.1<1>:f     r3.2<0;1,0>:ud                          {A@1}
(W)     mov (1|M0)               r9.2<1>:f     r3.0<0;1,0>:ud
        sync.nop                             null                             {Compacted,A@1}
(W)     math.inv (1|M0)          r9.3<1>:f     r9.1<0;1,0>:f                    {$14}
(W)     mul (1|M0)               r9.4<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f       {$14.dst}
(W)     mov (1|M0)               r3.5<1>:d     r9.4<0;1,0>:f                           {F@1}
(W)     mul (1|M0)               r9.5<1>:d     r3.5<0;1,0>:d     r3.4<0;1,0>:uw       {I@1}
(W)     add (1|M0)               r9.6<1>:d     r3.0<0;1,0>:d     -r9.5<0;1,0>:d       {I@1}
(W)     cmp (1|M0)    (lt)f0.1   null<1>:d     r9.6<0;1,0>:d     0:d                  {I@1}
(W&f0.1) add (1|M0)              r3.5<1>:d     r3.5<0;1,0>:d     -1:d                 {I@1}
(W&f0.1) add (1|M0)              r9.6<1>:d     r9.6<0;1,0>:d     r3.2<0;1,0>:d
(W)     cmp (1|M0)    (ge)f0.1   null<1>:d     r9.6<0;1,0>:d     r3.2<0;1,0>:d        {I@1}
(W&f0.1) add (1|M0)              r3.5<1>:d     r3.5<0;1,0>:d     1:d                  {I@1}
(W&f0.1) add (1|M0)              r9.6<1>:d     r9.6<0;1,0>:d     -r3.2<0;1,0>:d
(W)     mov (1|M0)               r3.6<1>:ud    r9.6<0;1,0>:ud                          {I@1}
(W)     jmpi Ltoken {A@1}
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
        nop
