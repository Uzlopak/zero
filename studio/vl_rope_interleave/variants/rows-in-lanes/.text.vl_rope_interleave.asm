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
(W)     mov (8|M0)               r27.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r27.1<0;1,0>:d    7:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     127:w               {Compacted,$1.dst}
// Rows in lanes: the K part has a thread per (8 rows, 8 pairs, 4 heads), padded rows * 20 ids in place of kwords = padded * 640.
// r5.1 takes that count; the V part's ids start after it.
(W)     shr (1|M0)               r5.1<1>:ud    r5.1<0;1,0>:ud    5:w                                {A@1}
        add3 (8|M0)              r29.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
(W)     mov (1|M0)               r30.1<1>:d    7:w
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r29.0<1;1,0>:ud   r5.1<0;1,0>:ud   {I@2}
(W)     and (1|M0)               r30.0<1>:d    r3.0<0;1,0>:d     -128:w               {Compacted}
(f1.1)  goto (8|M0)                          L1872                  L1872
L400:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r30.0<0;1,0>:d    0:w               {I@2}
        add (8|M0)               r32.0<1>:d    r29.0<1;1,0>:d    -r5.1<0;1,0>:d   {Compacted}
(W)     shr (1|M0)               r30.2<1>:ud   r30.0<0;1,0>:ud   4:w
(f0.1)  goto (8|M0)                          L888                  L888
L456:
(W)     mul (8|M0)               acc0.0<1>:ud  r32.0<1;1,0>:ud   0x8E39:uw              {I@3}
        mach (8|M0)              r2.0<1>:ud    r32.0<1;1,0>:ud   0x38E38E39:ud              {AccWrEn}
        shr (8|M0)               r3.0<1>:ud    r2.0<1;1,0>:ud    7:w               {I@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r30.2<0;1,0>:ud                  {Compacted,A@1}
(W)     mov (1|M0)               r6.1<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r5.5<1>:f     r4.0<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r7.0<1>:f     r3.0<1;1,0>:ud                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r8.0<1>:f     r5.5<0;0>:f       r6.1<0;0>:f       r5.5<0>:f        {F@2}
(W)     mov (1|M0)               r4.1<1>:ud    r4.0<0;1,0>:f
        mov (8|M0)               r10.0<1>:ud   r7.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r9.0<1>:f     r7.0<1;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r5.4<1>:d     r30.2<0;1,0>:d    -r4.1<0;1,0>:d   {I@2}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     -r10.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r2.0<1>:ud    r9.0<1;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.1<1>:f     r5.4<0;1,0>:ud                   {I@3}
        mov (8|M0)               r11.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r18.0<1>:f    r2.0<1;1,0>:ud                   {Compacted,I@1}
        mad (8|M0)               acc2.0<1>:f   r7.0<1;0>:f       r18.0<1;0>:f      -r4.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc3.0<1>:f   r11.0<1;0>:f      r18.0<1;0>:f      -r8.1<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   acc3.0<1;1,0>:f
        mul (8|M0)               r15.0<1>:f    r8.0<0;1,0>:f     acc2.0<1;1,0>:f
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r19.0<1>:ud   r15.0<1;1,0>:f                   {A@1}
        add (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r19.0<1;1,0>:d    r30.4<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r19.0<1>:d    r19.0<1;1,0>:d    r30.2<0;1,0>:d   {Compacted}
        add (8|M0)               r9.0<1>:d     r3.0<1;1,0>:d     -r19.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r9.0<1;1,0>:ud    r30.2<0;1,0>:ud  {I@1}
(~f0.0) sel (8|M0)               r24.0<1>:d    r30.2<0;1,0>:d    0:w
        add3 (8|M0)              acc0.0<1>:d   r3.0<1;0>:d       -r19.0<1;0>:d     -r24.0<1>:d      {I@1}
        shl (8|M0)               r36.0<1>:d    acc0.0<1;1,0>:d   4:w
        goto (8|M0)                          L888                  L920
L888:
        join (8|M0)                          L920
L904:
        mov (8|M0)               r36.0<1>:d    -16:w
L920:
        join (8|M0)                          L1872
L936:
(W)     mul (1|M0)               r30.3<1>:d    r30.2<0;1,0>:d    576:w
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r30.3<0;1,0>:d    0:w               {I@1}
(f1.1)  goto (8|M0)                          L1344                  L1344
L984:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r30.3<0;1,0>:ud                  {Compacted,A@1}
(W)     mov (1|M0)               r3.1<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$4}
        mov (8|M0)               r7.0<1>:f     r32.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r5.4<1>:f     r4.1<0;0>:f       r3.1<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.0<1>:ud    r4.0<0;1,0>:f
        mov (8|M0)               r9.0<1>:ud    r7.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r5.4<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r30.3<0;1,0>:d    -r2.0<0;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r9.0<1>:d     r29.0<1;0>:d      -r5.1<0;0>:d      -r9.0<1>:d       {I@2}
        mov (8|M0)               r10.0<1>:ud   r8.0<1;1,0>:f                    {F@1}
(W)     mov (1|M0)               r5.5<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r11.0<1>:f    r9.0<1;1,0>:ud                   {Compacted,I@2}
        mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       r18.0<1;0>:f      -r4.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r11.0<1;0>:f      r18.0<1;0>:f      -r5.5<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mul (8|M0)               r14.0<1>:f    r5.4<0;1,0>:f     acc0.0<1;1,0>:f
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r15.0<1>:ud   r14.0<1;1,0>:f                   {A@1}
        add (8|M0)               r16.0<1>:d    r15.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r16.0<1;1,0>:d    r30.6<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r16.0<1>:d    r16.0<1;1,0>:d    r30.3<0;1,0>:d   {Compacted}
        add3 (8|M0)              r16.0<1>:d    r29.0<1;0>:d      -r5.1<0;0>:d      -r16.0<1>:d      {I@1}
        cmp (8|M0)    (ge)f1.0   r17.0<1>:ud   r16.0<1;1,0>:ud   r30.3<0;1,0>:ud  {I@1}
        add3 (8|M0)              r3.0<1>:d     r15.0<1;0>:d      r10.0<1;0>:d      -r17.0<1>:d      {I@1}
        mul (8|M0)               r31.0<1>:d    r3.0<1;1,0>:d     72:w               {Compacted,I@1}
        goto (8|M0)                          L1344                  L1376
L1344:
        join (8|M0)                          L1376
L1360:
        mov (8|M0)               r31.0<1>:d    -72:w
L1376:
        join (8|M0)                          L1872
L1392:
        shr (8|M0)               acc0.0<1>:ud  r32.0<1;1,0>:ud   2:w
(W)     mov (1|M0)               r4.0<1>:d     14:w
        bfn.0xEA (8|M0)          r37.0<1>:ud   r36.0<1;0>:ud     acc0.0<1;0>:ud    r4.0<0>:ud       {I@1} // s0|s1&s2
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r37.0<1;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L1696                  L1696
L1472:
        shr (8|M0)               r4.0<1>:ud    r32.0<1;1,0>:ud   6:w
        mad (8|M0)               r11.0<1>:d    r31.0<1;0>:d      r37.0<1;0>:d      3456:w
(W)     mul (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    0x8E39:uw              {I@2}
        mach (8|M0)              r2.0<1>:ud    r4.0<1;1,0>:ud    0x38E38E39:ud              {AccWrEn}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        shr (8|M0)               r10.0<1>:ud   r2.0<1;1,0>:ud    1:w               {I@2}
        mad (8|M0)               r4.0<1>:d     r4.0<1;0>:d       r10.0<1;0>:d      -9:w               {I@1}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     3:w               {Compacted,I@1}
        add3 (8|M0)              r8.0<1>:d     r11.0<1;0>:d      r4.0<1;0>:d       2304:w               {I@1}
        bfn.0xEA (8|M0)          r8.0<1>:ud    r8.0<1;0>:ud      r32.0<1;0>:ud     r30.1<0>:ud      {I@1} // s0|s1&s2
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        send.ugm (8|M0)          r33      r8      null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     13824:w               {$5.src}
        send.ugm (8|M0)          r34      r8      null:0  a0.0        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L1696                  L1736
L1696:
        join (8|M0)                          L1736
L1712:
        mov (8|M0)               r33.0<1>:ud   0x0:ud                              {$5.dst}
        mov (8|M0)               r34.0<1>:f    0.0:f                               {Compacted,$6.dst}
L1736:
        join (8|M0)                          L1872
L1752:
        sync.nop                             null                             {Compacted,$6.dst}
        mov (8|M0)               r2.0<2>:hf    r34.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
// The V word's index is the shipped kernel's id, kwords + j = id + 31 * r5.1 here.
        mad (8|M0)               r4.0<1>:d     r29.0<1;0>:d      r5.1<0;0>:d       31:w                 {A@1}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     2:w                                    {A@1}
        mov (8|M0)               r3.1<2>:uw    r2.0<2;1,0>:uw                   {F@1}
        sync.nop                             null                             {Compacted,$5.dst}
        mov (8|M0)               r3.0<2>:hf    r33.0<1;1,0>:f                   {A@1}
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L1872                  L12832
L1872:
        join (8|M0)                          L12832
L1888:
// K thread k (lane 0's id / 8): rb = k / 20 is its block of 8 rows, pb = k % 20 / 4 its block of 8 pairs (pb 4: pairs 32-35 and
// the zero words), hg = k % 4 its 4 heads. Threads 2n and 2n+1 share rb and pb, so both threads of a pair jump alike.
// Kept through the maths (which writes r2-r86 and r5.0-r5.2): r88-r95 cos and r96-r103 sin of the 8 pairs; r104 grid_w and the
// constants surface; r105 each lane's row; r106 -1 for a live row (< rows); r107 .0 8*pb, .1 pair, .2 head; r110-r113 byte
// addresses of qa, qb, ka, kb per lane; r114-r116 of the packed a, b and zero words; r117 their step per head; r119 pb;
// r123-r126 zeros.
(W)     shr (8|M0)               r109.0<1>:ud  r29.0<0;1,0>:ud   3:w                                {A@1}
(W)     mul (8|M0)               acc0.0<1>:ud  r109.0<1;1,0>:ud  0xCCCD:uw                          {I@1}
        mach (8|M0)              r118.0<1>:ud  r109.0<1;1,0>:ud  0xCCCCCCCD:ud                      {AccWrEn}
(W)     shr (8|M0)               r118.0<1>:ud  r118.0<1;1,0>:ud  4:w                                {A@1}
(W)     mad (8|M0)               r109.0<1>:d   r109.0<1;0>:d     r118.0<1;0>:d     -20:w            {A@1}
(W)     shr (8|M0)               r119.0<1>:ud  r109.0<1;1,0>:ud  2:w                                {A@1}
(W)     and (8|M0)               r120.0<1>:ud  r109.0<1;1,0>:ud  3:w
(W)     shl (8|M0)               r107.0<1>:d   r119.0<1;1,0>:d   3:w                                {I@2}
        and (8|M0)               r105.0<1>:d   r29.0<1;1,0>:d    7:w
        shl (8|M0)               r121.0<1>:d   r118.0<1;1,0>:d   3:w
        add (8|M0)               r105.0<1>:d   r105.0<1;1,0>:d   r121.0<1;1,0>:d                    {I@1}
(W)     cmp (8|M0)    (ge)f1.1   null<1>:d     r121.0<1;1,0>:d   r5.0<0;1,0>:d                      {I@2}
        cmp (8|M0)    (lt)f0.0   r106.0<1>:d   r105.0<1;1,0>:d   r5.0<0;1,0>:d                      {I@2}
// Row r's Q of head h starts at r * 13824 + h * 288 bytes, pair block pb 32 pb further; qb, ka and kb 144, 4608 and 4752 after qa.
        mul (8|M0)               r110.0<1>:d   r105.0<1;1,0>:d   13824:w                            {I@1}
        mad (8|M0)               r110.0<1>:d   r110.0<1;0>:d     r120.0<1;0>:d     1152:w           {A@1}
        mad (8|M0)               r110.0<1>:d   r110.0<1;0>:d     r119.0<1;0>:d     32:w             {A@1}
        add (8|M0)               r111.0<1>:d   r110.0<1;1,0>:d   144:w                              {A@1}
        add (8|M0)               r112.0<1>:d   r110.0<1;1,0>:d   4608:w
        add (8|M0)               r113.0<1>:d   r110.0<1;1,0>:d   4752:w
// The packed K words of (head h, rb) are 320 words at (h * padded/8 + rb) * 1280 bytes: 40 slots of 8 rows, a of pairs 2k and
// 2k+1 in slot k, b in slot 18 + k, zeros in slots 36-39. Two slots make a 64-byte line.
(W)     shr (8|M0)               r117.0<1>:ud  r30.0<0;1,0>:ud   3:w
(W)     shl (8|M0)               r121.0<1>:d   r120.0<1;1,0>:d   2:w
(W)     mul (8|M0)               r114.0<1>:d   r121.0<1;1,0>:d   r117.0<0;1,0>:uw                   {I@1}
(W)     add (8|M0)               r114.0<1>:d   r114.0<1;1,0>:d   r118.0<1;1,0>:d                    {A@1}
(W)     mul (8|M0)               r114.0<1>:d   r114.0<1;1,0>:d   1280:w                             {A@1}
(W)     mad (8|M0)               r114.0<1>:d   r114.0<1;0>:d     r119.0<1;0>:d     128:w            {A@1}
(W)     add (8|M0)               r115.0<1>:d   r114.0<1;1,0>:d   576:w                              {A@1}
(W)     add (8|M0)               r116.0<1>:d   r114.0<1;1,0>:d   640:w
(W)     mul (8|M0)               r117.0<1>:d   r117.0<1;1,0>:d   1280:w                             {A@1}
(W)     mov (8|M0)               r123.0<1>:ud  0x0:ud
(W)     mov (8|M0)               r124.0<1>:ud  0x0:ud
(W)     mov (8|M0)               r125.0<1>:ud  0x0:ud
(W)     mov (8|M0)               r126.0<1>:ud  0x0:ud
(W)     mov (1|M0)               r104.1<1>:ud  r5.2<0;1,0>:ud
(W)     mov (1|M0)               r104.2<1>:ud  r6.0<0;1,0>:ud
(W)     mov (1|M0)               r107.1<1>:d   0:w                                                  {A@1}
(W)     mov (1|M0)               a0.2<1>:uw    2816:uw
(W)     mov (1|M0)               a0.3<1>:uw    3072:uw
(W&f1.1) jmpi                                LrowsDead
// One pass of the shipped maths per pair 8 pb + .1: cos(theta) comes out in r65, sin(theta) in r67.
LrowsPair:
// The id the shipped thread for this row and pair had at head 0, and what it derived from it: the maths reads r29, r35, r38, r46,
// r42, grid_w (r5.2) and the constants surface (r6.0).
        mul (8|M0)               r29.0<1>:d    r105.0<1;1,0>:d   640:w                              {A@1}
(W)     add (8|M0)               r122.0<1>:d   r107.0<0;1,0>:d   r107.1<0;1,0>:d
        add (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    r122.0<1;1,0>:d                    {A@1}
(W)     mul (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   0xCCCD:uw                          {A@1}
        mach (8|M0)              r35.0<1>:ud   r29.0<1;1,0>:ud   0xCCCCCCCD:ud                      {AccWrEn}
        shr (8|M0)               r2.0<1>:ud    r35.0<1;1,0>:ud   5:w                                {A@1}
        mul (8|M0)               r38.0<1>:d    r2.0<1;1,0>:d     -40:w                              {A@1}
        add (8|M0)               r46.0<1>:d    r38.0<1;1,0>:d    r29.0<1;1,0>:d                     {A@1}
        shr (8|M0)               r42.0<1>:ud   r35.0<1;1,0>:ud   9:w
(W)     mov (1|M0)               r5.2<1>:ud    r104.1<0;1,0>:ud
(W)     mov (1|M0)               r6.0<1>:ud    r104.2<0;1,0>:ud
        sync.nop                             null                             {A@1}
L2224:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r5.2<0;1,0>:d     0:w
(f1.1)  goto (8|M0)                          L2680                  L2680
L2256:
        shr (8|M0)               r2.0<1>:ud    r35.0<1;1,0>:ud   11:w               {$8.src}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r5.2<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r6.1<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.2<1>:f     r4.0<0;1,0>:f                    {@2,$9}
        mov (8|M0)               r7.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.2<0;0>:f       r6.1<0;0>:f       r4.2<0>:f        {F@2}
(W)     mov (1|M0)               r3.0<1>:ud    r4.0<0;1,0>:f
        mov (8|M0)               r9.0<1>:ud    r7.0<1;1,0>:f                    {F@2}
        sync.nop                             null                             {Compacted,$6.src}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.1<1>:d     r5.2<0;1,0>:d     -r3.0<0;1,0>:d   {I@2}
        add (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     -r9.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   r8.0<1;1,0>:f                    {F@1}
(W)     mov (1|M0)               r5.1<1>:f     r4.1<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r11.0<1>:f    r9.0<1;1,0>:ud                   {Compacted,I@2}
        mov (8|M0)               r18.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       r18.0<1;0>:f      -r4.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r11.0<1;0>:f      r18.0<1;0>:f      -r5.1<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f
        mul (8|M0)               r14.0<1>:f    r5.0<0;1,0>:f     acc0.0<1;1,0>:f
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r15.0<1>:ud   r14.0<1;1,0>:f                   {A@1}
        add (8|M0)               r19.0<1>:d    r15.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r19.0<1;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r19.0<1>:d    r19.0<1;1,0>:d    r5.2<0;1,0>:d    {Compacted}
        add (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     -r19.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f0.1   r24.0<1>:ud   r8.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
        add3 (8|M0)              acc0.0<1>:d   r15.0<1;0>:d      r10.0<1;0>:d      -r24.0<1>:d      {I@1}
        and (8|M0)               r24.0<1>:d    r5.2<0;1,0>:d     r24.0<1;1,0>:d   {Compacted}
        shl (8|M0)               r41.0<1>:d    acc0.0<1;1,0>:d   1:w
        add3 (8|M0)              acc0.0<1>:d   r2.0<1;0>:d       -r19.0<1;0>:d     -r24.0<1>:d      {I@2}
        shl (8|M0)               r44.0<1>:d    acc0.0<1;1,0>:d   1:w
        goto (8|M0)                          L2680                  L2728
L2680:
        join (8|M0)                          L2728
L2696:
        mov (8|M0)               r44.0<1>:d    -2:w
        mov (8|M0)               r41.0<1>:d    -2:w
L2728:
        join (8|M0)                          L12544
L2744:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r46.0<1;1,0>:ud   0x12:uw
        add3 (8|M0)              r8.0<1>:d     r38.0<1;0>:d      r29.0<1;0>:d      -18:w               {$6.src}
        shr (8|M0)               acc0.0<1>:ud  r35.0<1;1,0>:ud   10:w
(W)     mov (1|M0)               r4.0<1>:d     1:w                               {$8.src}
(f1.1)  mov (8|M0)               r8.0<1>:f     r46.0<1;1,0>:f                   {I@3}
        bfn.0xEA (8|M0)          r3.0<1>:ud    r41.0<1;0>:ud     acc0.0<1;0>:ud    r4.0<0>:ud       {I@1} // s0|s1&s2
        mov (8|M0)               r52.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:d     r5.3<0;1,0>:d     -1065350751:d
        cmp (8|M0)    (eq)f1.0   null<1>:d     r52.0<1;1,0>:d    987371264:d               {F@1}
        bfn.0xEA (8|M0)          r7.0<1>:ud    r44.0<1;0>:ud     r42.0<1;0>:ud     r4.0<0>:ud       // s0|s1&s2
(W)     mov (1|M0)               r30.4<1>:f    -0.0:f                               {Compacted}
(~f1.1) mov (8|M0)               r3.0<1>:f     r7.0<1;1,0>:f                    {I@1}
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r52.0<1;1,0>:d    969974724:d
(W)     mov (1|M0)               r30.5<1>:f    0x7FFFFF:f
(W)     mov (1|M0)               r30.6<1>:f    0x4B400000:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    r3.0<1;1,0>:ud                   {Compacted,F@3}
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r52.0<1;1,0>:d    998371128:d
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r52.0<1;1,0>:d    992228577:d
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r52.0<1;1,0>:d    1030953463:d
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x9A1:uw
(f1.0)  goto (8|M0)                          L8312                  L8312
L3048:
(W)     and (1|M0)               r4.0<1>:d     r5.3<0;1,0>:d     8323072:d
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r52.0<1;1,0>:ud   0x7F7FFFFF:ud
(W)     add (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     65536:d               {I@2}
(W)     add (1|M0)               r2.0<1>:d     r5.3<0;1,0>:d     2139095040:d
(W)     mov (1|M0)               r6.2<1>:d     20:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     shr (1|M0)               r8.0<1>:ud    r5.0<0;1,0>:ud    17:w               {I@4}
(~f0.1) cmp (8|M0)    (gt)f0.1   null<1>:d     r2.0<0;1,0>:d     -16777218:d               {I@4}
(W)     mad (1|M0)               r2.0<1>:ud    r6.4<0;0>:w       r8.0<0;0>:d       12:w               {I@2}
(W)     and (1|M0)               r30.7<1>:d    r5.3<0;1,0>:d     8388607:d
(W)     send.ugm (1|M0)          r7       r2      null:0  a0.0        0x2210A500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32x3t.a32.bss[a0.0]
(W)     mov (1|M0)               r47.0<1>:d    1065353216:d
(W)     mov (1|M0)               r12.0<1>:d    1073725440:d
(W)     bfn.0xF8 (1|M0)          r3.1<1>:ud    r5.3<0;0>:ud      r30.5<0;0>:ud     r47.0<0>:ud      {A@1} // s0&s1|s2
(W)     bfn.0xE0 (1|M0)          r9.3<1>:ud    r30.7<0;0>:ud     r47.0<0;0>:ud     r12.0<0>:d       {I@2} // (s0|s1)&s2
(W)     mov (1|M0)               r7.4<1>:ud    0xBF800000:ud                              {$10.dst}
(W)     add (1|M0)               r7.3<1>:f     r3.1<0;1,0>:f     -r9.3<0;1,0>:f   {A@2}
(W)     shr (1|M0)               r45.0<1>:ud   r5.3<0;1,0>:ud    23:w
(W)     add (1|M0)               r3.0<1>:d     r5.3<0;1,0>:d     1081999360:d
(W)     mov (1|M0)               r4.2<1>:ud    0x3E800000:ud
(W)     mov (1|M0)               r4.3<1>:ud    0x3EAAAAAB:ud
(W)     add (1|M0)               r3.2<1>:d     r45.0<0;1,0>:d    -127:w               {Compacted,I@4}
(W)     mov (1|M0)               r2.0<1>:f     -0.5:f                               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:d     r3.0<0;1,0>:d     2147221505:d               {I@4}
(W)     mov (1|M0)               r6.1<1>:f     r3.2<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r8.1<1>:f     0x3F317000:f
(W)     mov (1|M0)               r47.1<1>:f    4097.0:f
(W)     mov (1|M0)               r45.3<1>:f    0.0:f                               {Compacted}
(W)     mad (1|M0)               r10.0<1>:f    r7.4<0;0>:f       r7.2<0;0>:f       r9.3<0>:f
(W)     mul (1|M0)               r4.1<1>:f     r7.3<0;1,0>:f     r7.2<0;1,0>:f    {F@7}
(W)     mov (2|M0)               r9.0<1>:f     r7.0<1;1,0>:f                    {Compacted}
(W)     add (1|M0)               r11.0<1>:f    r4.1<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (1|M0)               r9.3<1>:f     0x3805FDF4:f
(W)     mad (1|M0)               r5.0<1>:f     r4.3<0;0>:f       -r11.0<0;0>:f     r4.2<0>:f        {Compacted,F@2}
(W)     add (1|M0)               r4.0<1>:f     r9.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r6.2<1>:f     r11.0<0;1,0>:f    r11.0<0;1,0>:f   {Compacted}
(W)     mad (1|M0)               r3.2<1>:f     r9.1<0;0>:f       r6.1<0;0>:f       r9.3<0>:f        {F@4}
(W)     mad (1|M0)               r8.0<1>:f     r2.0<0;0>:f       r11.0<0;0>:f      r5.0<0>:f        {Compacted,F@4}
(W&~f0.0) sel (1|M0)             r7.1<1>:d     r4.1<0;1,0>:d     0:w
(W&f0.0) sel (1|M0)              r10.0<1>:d    r4.1<0;1,0>:d     0:w               {F@4}
(W)     mad (1|M0)               r3.1<1>:f     r4.0<0;0>:f       r6.1<0;0>:f       r8.1<0>:f
(W)     mad (1|M0)               r7.0<1>:f     r3.2<0;0>:f       r6.2<0;0>:f       r8.0<0>:f        {F@2}
(W)     add (1|M0)               r45.1<1>:f    r3.1<0;1,0>:f     r7.1<0;1,0>:f    {A@2}
(W)     add (1|M0)               r45.2<1>:f    r7.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,A@1}
(W)     add (1|M0)               r5.0<1>:f     r45.1<0;1,0>:f    r45.2<0;1,0>:f   {F@1}
(W)     mad (1|M0)               r2.0<1>:f     r5.0<0;0>:f       r5.0<0;0>:f       r47.1<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r47.2<1>:f    r2.0<0;0>:f       -r5.0<0;0>:f      r47.1<0>:f       {F@1}
        mul (8|M0)               r50.0<1>:f    r47.2<0;1,0>:f    r52.0<1;1,0>:f   {Compacted,F@1}
        mov (8|M0)               r9.0<1>:f     (abs)r50.0<1;1,0>:f              {Compacted,F@1}
(~f0.1) cmp (8|M0)    (gt)f0.1   null<1>:ud    r9.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(f0.1)  goto (8|M0)                          L4096                  L4096
L3760:
(W)     mov (1|M0)               r5.0<1>:ud    0x3FB8AA3B:ud
(W)     add (1|M0)               r2.0<1>:f     r45.1<0;1,0>:f    -r47.2<0;1,0>:f
        mad (8|M0)               r8.0<1>:f     r30.6<0;0>:f      r50.0<1;0>:f      r5.0<0>:f        {Compacted,I@1}
(W)     add (1|M0)               r4.0<1>:f     r45.2<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0xCB400000:f               {Compacted,F@2}
(W)     mul (1|M0)               r3.0<1>:f     r4.0<0;1,0>:f     0.0:f               {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3F317200:f
(W)     mov (1|M0)               r13.0<1>:ud   0x35BFBE8E:ud
(W)     mad (1|M0)               r6.1<1>:f     r3.0<0;0>:f       r47.2<0;0>:f      r45.3<0>:f       {F@2}
        mad (8|M0)               acc1.0<1>:f   -acc1.0<1;0>:f    r52.0<1;0>:f      r47.2<0>:f
        mad (8|M0)               acc2.0<1>:f   r6.1<0;0>:f       r52.0<1;0>:f      r4.0<0>:f        {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     -acc0.0<1;0>:f    r13.0<0>:f       {I@1}
(W)     mov (1|M0)               r16.0<1>:ud   0x3C07D9FE:ud
(W)     mov (1|M0)               r2.0<1>:ud    0x3D2B8392:ud
        add (8|M0)               r7.0<1>:f     acc2.0<1;1,0>:f   acc0.0<1;1,0>:f
(W)     mov (1|M0)               r3.0<1>:ud    0x3E2AACAC:ud
        mad (8|M0)               acc0.0<1>:f   r2.0<0;0>:f       r7.0<1;0>:f       r16.0<0>:f       {Compacted,A@1}
(W)     mov (1|M0)               r4.0<1>:ud    0x3EFFFF34:ud
        mad (8|M0)               acc0.0<1>:f   r3.0<0;0>:f       acc0.0<1;0>:f     r7.0<1>:f        {Compacted,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    0x3F7FFFFE:ud
        mad (8|M0)               acc0.0<1>:f   r4.0<0;0>:f       acc0.0<1;0>:f     r7.0<1>:f        {Compacted,I@2}
(W)     mov (1|M0)               r6.1<1>:ud    0x3F800000:ud
        mad (8|M0)               acc0.0<1>:f   r5.0<0;0>:f       acc0.0<1;0>:f     r7.0<1>:f        {Compacted,I@2}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     23:w               {Compacted}
        mad (8|M0)               r8.0<1>:f     r6.1<0;0>:f       acc0.0<1;0>:f     r7.0<1>:f        {Compacted,A@1}
        add (8|M0)               r48.0<1>:d    r9.0<1;1,0>:d     r8.0<1;1,0>:d    {Compacted,F@1}
        goto (8|M0)                          L4096                  L8344
L4096:
        join (8|M0)                          L8312
L4112:
        add (8|M0)               r2.0<1>:d     r52.0<1;1,0>:d    -2139095040:d
(W)     and (1|M0)               r45.4<1>:d    r45.0<0;1,0>:d    255:w               {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0xC0000000:ud              {I@2}
        shr (8|M0)               r49.0<1>:ud   r52.0<1;1,0>:ud   23:w
        and (8|M0)               r51.0<1>:d    r52.0<1;1,0>:d    8388607:d
(f1.0)  goto (8|M0)                          L4528                  L4528
L4200:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r52.0<1;1,0>:ud   0x4B7FFFFF:ud
(f0.1)  goto (8|M0)                          L4464                  L4464
L4232:
        add (8|M0)               r2.0<1>:d     r52.0<1;1,0>:d    8388608:d
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    23:w               {I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     31:w               {Compacted,I@1}
        shl (8|M0)               r53.0<1>:d    r52.0<1;1,0>:d    acc0.0<1;1,0>:d
        and (8|M0)    (eq)f0.0   null<1>:d     r53.0<1;1,0>:d    8388607:d               {I@1}
(~f0.0) goto (8|M0)                          L4400                  L4400
L4320:
        and (8|M0)    (eq)f1.0   null<1>:d     r53.0<1;1,0>:d    8388608:d
(W)     mov (1|M0)               r2.0<1>:hf    0x2:hf
(f1.0)  sel (8|M0)               r3.0<2>:b     r2.0<0;1,0>:w     1:w               {F@1}
        mov (8|M0)               r54.0<1>:b    r3.0<2;1,0>:b                    {I@1}
        goto (8|M0)                          L4400                  L4576
L4400:
        join (8|M0)                          L4464
L4416:
(W)     mov (1|M0)               r2.0<2>:b     0:w
        mov (8|M0)               r54.0<1>:b    r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L4464                  L4576
L4464:
        join (8|M0)                          L4528
L4480:
(W)     mov (1|M0)               r2.0<2>:b     2:w
        mov (8|M0)               r54.0<1>:b    r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L4528                  L4576
L4528:
        join (8|M0)                          L4576
L4544:
(W)     mov (1|M0)               r2.0<2>:b     0:w
        mov (8|M0)               r54.0<1>:b    r2.0<0;1,0>:b                    {I@1}
L4576:
        join (8|M0)                          L8312
L4592:
(W)     cmp (8|M0)    (ne)f0.0   null<1>:d     r45.4<0;1,0>:d    127:w
(W)     and (1|M0)               r2.0<1>:d     r5.3<0;1,0>:d     -2139095041:d
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r52.0<1;0>:ud     r30.5<0;0>:ud     r49.0<1>:ud      // s0&s1|s2
(W&~f0.0) cmp (8|M0)  (ne)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w               {I@2}
(f0.0)  cmp (8|M0)    (ne)f0.0   null<1>:d     r3.0<1;1,0>:d     0:w               {I@2}
(f0.0)  goto (8|M0)                          L4736                  L4736
L4688:
        add (8|M0)               r4.0<1>:f     r5.3<0;1,0>:f     r52.0<1;1,0>:f   {Compacted}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r47.0<0;0>:ud     r4.0<1;0>:ud      r30.4<0>:ud      {F@1} // s0|s1&s2
        mul (8|M0)               r48.0<1>:f    r2.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,I@1}
        goto (8|M0)                          L4736                  L8344
L4736:
        join (8|M0)                          L8312
L4752:
(W)     cmp (8|M0)    (ne)f0.1   null<1>:d     r45.4<0;1,0>:d    255:w
        cmp (8|M0)    (ne)f0.0   null<1>:d     r49.0<1;1,0>:d    255:w
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf
(W&~f0.1) cmp (8|M0)  (eq)f0.1   null<1>:d     r30.7<0;1,0>:d    0:w
(~f0.0) cmp (8|M0)    (eq)f0.0   null<1>:d     r51.0<1;1,0>:d    0:w
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f0.0)  sel (8|M0)               r4.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw
        and (8|M0)    (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r4.0<1;1,0>:uw   {I@1}
(f1.1)  goto (8|M0)                          L4920                  L4920
L4896:
        add (8|M0)               r48.0<1>:f    r5.3<0;1,0>:f     r52.0<1;1,0>:f   {Compacted}
        goto (8|M0)                          L4920                  L8344
L4920:
        join (8|M0)                          L8312
L4936:
(W)     cmp (8|M0)    (ne)f1.0   null<1>:f     r5.3<0;1,0>:f     0.0:f
(W)     shr (1|M0)               r45.5<1>:ud   r5.3<0;1,0>:ud    31:w
        mov (8|M0)               r55.0<1>:d    r54.0<1;1,0>:ub
(f1.0)  goto (8|M0)                          L5128                  L5128
L5000:
        and (8|M0)               acc0.0<1>:d   r55.0<1;1,0>:d    r45.5<0;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w
(W)     mul (1|M0)               r2.0<1>:f     r5.3<0;1,0>:f     r5.3<0;1,0>:f
        or (8|M0)                r3.0<1>:d     r3.0<1;1,0>:d     2408:w               {I@1}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r48.0<1>:f    r2.0<0;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L5128                  L8344
L5128:
        join (8|M0)                          L8312
L5144:
        cmp (8|M0)    (ne)f0.1   null<1>:d     r49.0<1;1,0>:d    255:w
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(~f1.1) cmp (8|M0)    (ne)f1.1   null<1>:d     r55.0<1;1,0>:d    0:w
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r5.3<0;1,0>:f     -1.0:f               {A@1}
(f1.1)  goto (8|M0)                          L8224                  L8224
L5216:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r49.0<1;1,0>:d    255:w               {F@1}
(f1.1)  cmp (8|M0)    (ne)f1.1   null<1>:d     r45.4<0;1,0>:d    255:w
(f1.1)  goto (8|M0)                          L5512                  L5512
L5264:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r45.4<0;1,0>:ud   0x7F:uw
(f0.0)  goto (8|M0)                          L5472                  L5472
L5296:
        and (8|M0)               acc0.0<1>:d   r55.0<1;1,0>:d    r45.5<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     (abs)r5.3<0;1,0>:f  inf:f             {A@6}
        or (8|M0)                r4.0<1>:d     r4.0<1;1,0>:d     2408:w               {I@1}
(W)     mul (1|M0)               r2.0<1>:f     r5.3<0;1,0>:f     r5.3<0;1,0>:f
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r7       r4      null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r52.0<1;1,0>:f   {Compacted,F@1}
(f1.1)  mov (8|M0)               r3.0<1>:f     inf:f
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               r48.0<1>:f    r3.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L5472                  L8344
L5472:
        join (8|M0)                          L5512
L5488:
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L5512                  L8344
L5512:
        join (8|M0)                          L8224
L5528:
(W)     cmp (1|M0)    (gt)f0.0   r2.0<1>:f     r5.3<0;1,0>:f     0.0:f
(W)     mov (1|M0)               r3.0<1>:d     -r2.0<0;1,0>:d                   {F@1}
        or (8|M0)     (eq)f1.0   null<1>:d     r55.0<1;1,0>:d    r3.0<0;1,0>:d    {I@1}
(f1.0)  goto (8|M0)                          L8184                  L8184
L5592:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r45.4<0;1,0>:d    0:w
(W)     mul (1|M0)               r2.0<1>:f     (abs)r5.3<0;1,0>:f  0x5F800000:f             {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r45.7<1>:f    0x807FFFFF:f
(W&f1.0) sel (1|M0)              r4.0<1>:f     r2.0<0;1,0>:f     (abs)r5.3<0;1,0>:f {F@2}
(W)     and (1|M0)               r3.0<1>:d     r4.0<0;1,0>:d     7864320:d               {F@1}
(W)     bfn.0xF8 (1|M0)          r45.6<1>:ud   r4.0<0;0>:ud      r45.7<0;0>:ud     r47.0<0>:ud      // s0&s1|s2
(W)     add (1|M0)               r4.1<1>:d     r3.0<0;1,0>:d     524288:d               {I@2}
(W)     shr (1|M0)               r6.1<1>:ud    r4.1<0;1,0>:ud    20:w               {I@1}
(W)     shl (1|M0)               r6.2<1>:d     r6.1<0;1,0>:d     2:w               {I@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.2<0;1,0>:d     924:w               {I@1}
(W)     send.ugm (1|M0)          r8       r7      null:0  a0.0        0x22108500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     shl (1|M0)               r7.0<1>:d     r6.1<0;1,0>:d     3:w               {Compacted,$13.src}
(W)     mov (1|M0)               r6.1<1>:f     (abs)r4.0<0;1,0>:f               {Compacted,I@1}
(W)     mov (1|M0)               r47.3<1>:f    r8.0<0;1,0>:f                    {Compacted,$13.dst}
(W)     add (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:d     960:w               {F@1}
(W)     mul (1|M0)               r9.0<1>:f     r47.3<0;1,0>:f    r45.6<0;1,0>:f
(W)     and (1|M0)               r2.0<1>:d     r9.0<0;1,0>:d     1966080:d               {F@1}
(W)     add (1|M0)               r5.0<1>:d     r2.0<0;1,0>:d     131072:d               {I@1}
(W)     shr (1|M0)               r3.0<1>:ud    r5.0<0;1,0>:ud    18:w               {I@1}
(W)     send.ugm (1|M0)          r5       r8      null:0  a0.0        0x22109500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r3.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r10.0<1>:ud   r3.1<0;1,0>:d     1032:w               {I@2}
(W)     add (1|M0)               r12.0<1>:ud   r2.0<0;1,0>:d     1068:w               {I@2}
(W)     send.ugm (1|M0)          r11      r10     null:0  a0.0        0x22108500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r3.0<1>:d     r6.1<0;1,0>:d     -1060634624:d
(W)     asr (1|M0)               r9.2<1>:d     r3.0<0;1,0>:d     23:w               {Compacted,I@1}
(W)     mov (2|M0)               r56.0<1>:f    r5.0<1;1,0>:f                    {Compacted,$14.dst}
(W)     mov (1|M0)               r47.4<1>:f    r11.0<0;1,0>:f                   {Compacted,$15.dst}
(W)     mul (1|M0)               r4.1<1>:f     r9.0<0;1,0>:f     r47.4<0;1,0>:f   {F@1}
(W)     send.ugm (1|M0)          r9       r12     null:0  a0.0        0x22109500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     and (1|M0)               r4.2<1>:d     r4.1<0;1,0>:d     507904:d
(W)     add (1|M0)               r6.2<1>:d     r4.2<0;1,0>:d     16384:w               {I@1}
(W)     shr (1|M0)               r7.1<1>:ud    r6.2<0;1,0>:ud    15:w               {I@1}
(W)     mov (1|M0)               r6.4<1>:hf    -qnan(0x1C0):hf                              {I@1}
(W)     shl (1|M0)               r2.1<1>:d     r7.1<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r7.1<0;1,0>:d     3:w
(W)     add (1|M0)               r13.0<1>:ud   r2.1<0;1,0>:d     1140:w               {I@2}
(W)     add (1|M0)               r11.0<1>:ud   r5.2<0;1,0>:d     1208:w               {I@2}
(W)     send.ugm (1|M0)          r10      r13     null:0  a0.0        0x22108500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r14      r11     null:0  a0.0        0x22109500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
        and (8|M0)               acc0.0<1>:d   r55.0<1;1,0>:d    r45.5<0;1,0>:d
(W&f1.0) sel (1|M0)              r3.1<1>:d     r6.4<0;1,0>:w     0:w               {F@1}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   2:w
        sync.nop                             null                             {Compacted,$0.dst}
(W)     add (1|M0)               r8.0<1>:d     r9.2<0;1,0>:d     r3.1<0;1,0>:d    {I@2}
        or (8|M0)                r7.0<1>:d     r7.0<1;1,0>:d     2408:w               {I@2}
(W)     mov (1|M0)               r47.6<1>:f    r8.0<0;1,0>:d                    {Compacted,I@2}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r48      r7      null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     add (1|M0)               r47.7<1>:f    r56.0<0;1,0>:f    r47.6<0;1,0>:f   {F@1}
(W)     mov (2|M0)               r57.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
(W)     add (1|M0)               r54.2<1>:f    r47.7<0;1,0>:f    r57.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r47.5<1>:f    r10.0<0;1,0>:f                   {Compacted,$1.dst}
(W)     mov (2|M0)               r58.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$2.dst}
(W)     mul (1|M0)               r54.4<1>:f    r4.1<0;1,0>:f     r47.5<0;1,0>:f   {F@2}
(W)     add (1|M0)               r54.3<1>:f    r54.2<0;1,0>:f    r58.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r54.5<1>:f    r54.4<0;1,0>:f    0xBFB88000:f               {F@2}
(W)     add (1|M0)               r54.6<1>:f    r54.3<0;1,0>:f    r54.5<0;1,0>:f   {F@1}
(W)     shr (1|M0)               r2.0<1>:ud    r54.6<0;1,0>:ud   23:w               {F@1}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r59.0<1>:d    r3.0<0;1,0>:d     r49.0<1;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r59.0<1;1,0>:ud   0x109:uw              {I@1}
(f0.1)  goto (8|M0)                          L6600                  L6600
L6488:
(W)     shr (1|M0)               r2.0<1>:ud    r54.6<0;1,0>:ud   29:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     4:w               {Compacted,I@2}
(W)     add (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:d     2396:w               {I@1}
(W)     send.ugm (1|M0)          r5       r4      null:0  a0.0        0x22108500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mul (1|M0)               r6.1<1>:f     r5.0<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               r48.0<1>:f    r48.0<1;1,0>:f    r6.1<0;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L6600                  L8344
L6600:
        join (8|M0)                          L8184
L6616:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r59.0<1;1,0>:ud   0xC0:uw
(~f0.1) goto (8|M0)                          L8184                  L8344
L6648:
(W)     mul (1|M0)               r10.0<1>:f    r47.3<0;1,0>:f    r47.4<0;1,0>:f
(W)     add (1|M0)               r2.0<1>:f     r47.6<0;1,0>:f    -r47.7<0;1,0>:f
(W)     mul (1|M0)               r9.1<1>:f     r10.0<0;1,0>:f    r47.5<0;1,0>:f   {F@2}
(W)     add (1|M0)               r3.1<1>:f     r47.7<0;1,0>:f    -r54.2<0;1,0>:f
(W)     mad (1|M0)               r9.2<1>:f     -r45.6<0;0>:f     r45.6<0;0>:f      r47.1<0>:f
(W)     mad (1|M0)               r2.2<1>:f     -r9.1<0;0>:f      r9.1<0;0>:f       r47.1<0>:f       {F@3}
(W)     add (1|M0)               r4.1<1>:f     r54.2<0;1,0>:f    -r54.3<0;1,0>:f
(W)     add (1|M0)               r3.0<1>:f     r56.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r4.0<1>:f     r57.0<0;1,0>:f    r3.1<0;1,0>:f    {Compacted,F@5}
(W)     mad (1|M0)               r12.0<1>:f    -r2.2<0;0>:f      r9.1<0;0>:f       r47.1<0>:f       {F@4}
(W)     mad (1|M0)               r2.0<1>:f     -r9.2<0;0>:f      r45.6<0;0>:f      r47.1<0>:f
(W)     add (1|M0)               r5.0<1>:f     r58.0<0;1,0>:f    r4.1<0;1,0>:f    {Compacted,F@5}
(W)     add (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@4}
(W)     add (1|M0)               r2.1<1>:f     r45.6<0;1,0>:f    -r2.0<0;1,0>:f   {F@3}
(W)     mad (1|M0)               r3.0<1>:f     -r54.4<0;0>:f     r2.0<0;0>:f       r12.0<0>:f
(W)     mad (1|M0)               r4.0<1>:f     -r12.0<0;0>:f     r10.0<0;0>:f      r47.5<0>:f
(W)     add (1|M0)               r6.1<1>:f     r5.1<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@4}
(W)     mad (1|M0)               r4.1<1>:f     r3.0<0;0>:f       r2.1<0;0>:f       r12.0<0>:f       {F@3}
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r7.0<1>:f     r56.1<0;1,0>:f    r6.1<0;1,0>:f    {F@2}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r2.0<0;0>:f       r4.0<0>:f        {Compacted,F@2}
(W)     add (1|M0)               r8.0<1>:f     r57.1<0;1,0>:f    r7.0<0;1,0>:f    {Compacted,F@2}
(W)     mad (1|M0)               r6.5<1>:f     r5.0<0;0>:f       r2.1<0;0>:f       r4.0<0>:f        {F@2}
(W)     mov (1|M0)               r6.1<1>:ud    0x3E246F69:ud
(W)     add (1|M0)               r9.0<1>:f     r58.1<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r7.1<1>:f     r54.5<0;1,0>:f    r6.5<0;1,0>:f    {F@2}
(W)     mov (1|M0)               r8.0<1>:ud    0x3DAB1EA1:ud                              {F@2}
(W)     add (1|M0)               r6.4<1>:f     r54.3<0;1,0>:f    -r54.6<0;1,0>:f
(W)     mov (1|M0)               r7.2<1>:ud    0xBEB1C35D:ud
(W)     mad (1|M0)               r13.0<1>:f    r6.1<0;0>:f       -r7.1<0;0>:f      r8.0<0>:f        {A@2}
(W)     mov (1|M0)               r9.2<1>:ud    0x3A6A6369:ud
(W)     add (1|M0)               r7.0<1>:f     r54.5<0;1,0>:f    r6.4<0;1,0>:f    {F@2}
(W)     mad (1|M0)               r9.1<1>:f     r7.2<0;0>:f       r7.1<0;0>:f       r13.0<0>:f       {A@2}
(W)     add (1|M0)               r3.0<1>:f     r7.0<0;1,0>:f     r6.5<0;1,0>:f    {Compacted,F@2}
(W)     mad (1|M0)               r12.0<1>:f    r9.2<0;0>:f       r7.1<0;0>:f       r9.1<0>:f        {A@1}
(W)     add (1|M0)               r2.0<1>:f     r9.0<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@2}
(W)     mad (1|M0)               r2.1<1>:f     r54.6<0;0>:f      r7.1<0;0>:f       r12.0<0>:f       {F@2}
(W)     mov (1|M0)               r9.0<1>:ud    0x47C00000:ud                              {F@2}
(W)     add (1|M0)               r4.1<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r10.0<1>:f    -r4.1<0;0>:f      r4.1<0;0>:f       r47.1<0>:f       {F@1}
(W)     add (1|M0)               r2.2<1>:f     r54.6<0;1,0>:f    -r2.1<0;1,0>:f
(W)     mad (1|M0)               r11.0<1>:f    -r10.0<0;0>:f     r4.1<0;0>:f       r47.1<0>:f       {F@2}
(W)     add (1|M0)               r4.2<1>:f     r2.1<0;1,0>:f     -r4.1<0;1,0>:f
        mad (8|M0)               r3.0<1>:f     r9.0<0;0>:f       r52.0<1;0>:f      r11.0<0>:f       {Compacted,A@2}
(W)     add (1|M0)               r8.1<1>:f     r4.1<0;1,0>:f     -r11.0<0;1,0>:f  {Compacted}
        shl (8|M0)               r9.0<1>:d     r3.0<1;1,0>:d     3:w               {Compacted,F@2}
        mul (8|M0)               acc0.0<1>:f   r8.1<0;1,0>:f     r52.0<1;1,0>:f   {Compacted,F@1}
        and (8|M0)               acc2.0<1>:d   r9.0<1;1,0>:d     1016:w               {Compacted,I@1}
(W)     mad (1|M0)               r4.0<1>:f     r2.2<0;0>:f       r7.1<0;0>:f       r12.0<0>:f
        add (8|M0)               r9.0<1>:d     acc2.0<1;1,0>:d   1344:w
(W)     add (1|M0)               r5.0<1>:f     r2.0<0;1,0>:f     r4.2<0;1,0>:f    {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r62      r9      null:0  a0.0        0x22201500           {ExBSO,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.1<0;0>:f       r45.3<0>:f
        add (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     -98304.0:f               {Compacted}
(W)     add (1|M0)               r8.0<1>:f     r4.0<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<0;0>:f      r45.3<0>:f
(W)     mov (1|M0)               r2.1<1>:ud    0x3E75FDF0:ud
        mad (8|M0)               acc1.0<1>:f   -acc1.0<1;0>:f    r52.0<1;0>:f      r11.0<0>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r8.0<0>:f        {Compacted,F@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3D635847:ud
        add (8|M0)               r12.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f
(W)     mov (1|M0)               r4.0<1>:ud    0x3F317218:ud
        mad (8|M0)               acc0.0<1>:f   r2.1<0;0>:f       r12.0<1;0>:f      r2.0<0>:f        {Compacted,A@1}
        shl (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     10:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.0<0;0>:f       acc0.0<1;0>:f     r12.0<1>:f       {Compacted,I@2}
        asr (8|M0)               r60.0<1>:d    r7.0<1;1,0>:d     17:w               {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    acc0.0<1;1,0>:f
        mad (8|M0)               r61.0<1>:f    r63.0<1;0>:f      acc0.0<1;0>:f     r62.0<1>:f       {Compacted,$5.dst}
        add (8|M0)               r72.0<1>:f    r62.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,F@1}
        shr (8|M0)               r7.0<1>:ud    r72.0<1;1,0>:ud   23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r64.0<1>:d    acc0.0<1;1,0>:d   r60.0<1;1,0>:d
        cmp (8|M0)    (lt)f0.0   null<1>:d     r64.0<1;1,0>:d    255:w               {Compacted,I@1}
(f0.0)  goto (8|M0)                          L7656                  L7656
L7632:
        mul (8|M0)               r48.0<1>:f    r48.0<1;1,0>:f    inf:f               {Compacted,$3.dst}
        goto (8|M0)                          L7656                  L8344
L7656:
        join (8|M0)                          L8184
L7672:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r64.0<1;1,0>:d    0:w
(f1.1)  goto (8|M0)                          L8112                  L8112
L7704:
        cmp (8|M0)    (gt)f1.0   null<1>:d     r64.0<1;1,0>:d    -10:w
(f1.0)  goto (8|M0)                          L7904                  L7904
L7736:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r64.0<1;1,0>:ud   0xFFFFFFDF:ud
(f0.1)  goto (8|M0)                          L7800                  L7800
L7768:
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               r48.0<1>:f    r48.0<1;1,0>:f    0.0:f               {Compacted,F@1}
        goto (8|M0)                          L7800                  L8344
L7800:
        join (8|M0)                          L7904
L7816:
        shl (8|M0)               r3.0<1>:d     r60.0<1;1,0>:d    23:w               {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               r2.0<1>:f     r48.0<1;1,0>:f    5.421011e-20:f               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2139095040:d
        mul (8|M0)               acc0.0<1>:f   r72.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,I@1}
        mad (8|M0)               r48.0<1>:f    r45.3<0;0>:f      acc0.0<1;0>:f     r2.0<1>:f        {Compacted,F@2}
        goto (8|M0)                          L7904                  L8344
L7904:
        join (8|M0)                          L8112
L7920:
        shl (8|M0)               r2.0<1>:d     r60.0<1;1,0>:d    23:w               {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   -r72.0<1;0>:f     r72.0<1;0>:f      r47.1<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:d   r2.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               acc1.0<1>:f   r62.0<1;1,0>:f    -r72.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc0.0<1>:f   -acc0.0<1;0>:f    r72.0<1;0>:f      r47.1<0>:f
        and (8|M0)               r2.0<1>:d     acc2.0<1;1,0>:d   2139095040:d
        add (8|M0)               acc1.0<1>:f   r61.0<1;1,0>:f    acc1.0<1;1,0>:f
        mul (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r72.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r48.0<1;1,0>:f    5.421011e-20:f               {Compacted,$3.dst}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r8.0<1>:f
        add (8|M0)               r48.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L8112                  L8344
L8112:
        join (8|M0)                          L8184
L8128:
        shl (8|M0)               r2.0<1>:d     r64.0<1;1,0>:d    23:w               {Compacted}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r2.0<1;0>:ud      r72.0<1;0>:ud     r45.7<0>:ud      {I@1} // s0|s1&s2
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               r48.0<1>:f    r48.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L8184                  L8344
L8184:
        join (8|M0)                          L8224
L8200:
        mov (8|M0)               r48.0<1>:f    qnan(0x0):f                               {Compacted,$3.dst}
        goto (8|M0)                          L8224                  L8344
L8224:
        join (8|M0)                          L8312
L8240:
        shl (8|M0)               r2.0<1>:d     r55.0<1;1,0>:d    2:w               {Compacted,F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@2}
        send.ugm (8|M0)          r48      r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L8312                  L8344
L8312:
        join (8|M0)                          L8344
L8328:
        mov (8|M0)               r48.0<1>:f    0x3F7FFFFF:f                               {$3.dst}
L8344:
        join (8|M0)                          L12544
L8360:
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               r78.0<1>:f    r48.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,F@1}
        cmp (8|M0)    (gt)f0.0   null<1>:f     (abs)r78.0<1;1,0>:f  10000.0:f            {F@1}
        mov (8|M0)               r66.0<1>:f    (abs)r78.0<1;1,0>:f              {Compacted}
(f0.0)  goto (8|M0)                          L8920                  L8920
L8416:
        add (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    0x3FC90FDB:f
(W)     mov (1|M0)               r4.0<1>:ud    0x3EA2F983:ud
(W)     mov (1|M0)               r4.1<1>:ud    0xC0490000:ud
        mad (8|M0)               r3.0<1>:f     r30.6<0;0>:f      acc0.0<1;0>:f     r4.0<0>:f        {Compacted,I@2}
(W)     mov (1|M0)               r4.2<1>:ud    0xBA7DA000:ud
        shl (8|M0)               r6.0<1>:d     r3.0<1;1,0>:d     31:w               {Compacted,F@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     0xCB400000:f               {Compacted}
(W)     mov (1|M0)               r4.3<1>:ud    0xB4222000:ud
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -0.5:f               {Compacted}
(W)     mov (1|M0)               r4.4<1>:ud    0xACB4611A:ud
        mad (8|M0)               acc1.0<1>:f   r78.0<1;0>:f      acc0.0<1;0>:f     r4.1<0>:f        {Compacted,I@5}
(W)     mov (1|M0)               r2.0<1>:ud    0x362EDEF8:ud
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r4.2<0>:f        {I@5}
(W)     mov (1|M0)               r2.1<1>:ud    0xB94FB7FF:ud
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r4.3<0>:f        {I@4}
(W)     mov (1|M0)               r2.2<1>:ud    0x3C08876A:ud
        mad (8|M0)               r7.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r4.4<0>:f        {I@4}
        mad (8|M0)               r10.0<1>:f    r30.6<0;0>:f      (abs)r78.0<1;0>:f  r4.0<0>:f
        mul (8|M0)               r12.0<1>:f    r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        shl (8|M0)               r3.0<1>:d     r10.0<1;1,0>:d    31:w               {Compacted,F@2}
        add (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    0xCB400000:f               {Compacted}
        xor (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted}
        mad (8|M0)               acc1.0<1>:f   (abs)r78.0<1;0>:f  acc0.0<1;0>:f    r4.1<0>:f
        mad (8|M0)               acc2.0<1>:f   r2.1<0;0>:f       r12.0<1;0>:f      r2.0<0>:f        {Compacted,A@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r4.2<0>:f
(W)     mov (1|M0)               r2.3<1>:ud    0xBE2AAAA6:ud
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r4.3<0>:f
        mad (8|M0)               acc2.0<1>:f   r2.2<0;0>:f       acc2.0<1;0>:f     r12.0<1>:f       {Compacted,I@4}
        mad (8|M0)               r7.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r4.4<0>:f        {I@2}
        mad (8|M0)               acc0.0<1>:f   r2.3<0;0>:f       acc2.0<1;0>:f     r12.0<1>:f       {Compacted,I@1}
        mul (8|M0)               r9.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    acc0.0<1;1,0>:f
        mad (8|M0)               acc1.0<1>:f   r2.1<0;0>:f       r9.0<1;0>:f       r2.0<0>:f        {Compacted,F@2}
        mad (8|M0)               r65.0<1>:f    r6.0<1;0>:f       acc0.0<1;0>:f     r6.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r2.2<0;0>:f       acc1.0<1;0>:f     r9.0<1>:f        {Compacted}
        xor (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r2.3<0;0>:f       acc0.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f
        mad (8|M0)               r8.0<1>:f     r3.0<1;0>:f       acc0.0<1;0>:f     r3.0<1>:f        {Compacted,I@1}
        bfn.0x78 (8|M0)          r67.0<1>:ud   r78.0<1;0>:ud     r30.4<0;0>:ud     r8.0<1>:ud       {F@1} // (~s0|~s1)^~s2
        goto (8|M0)                          L8920                  L12160
L8920:
        join (8|M0)                          L12160
L8936:
(W)     mov (1|M0)               r5.0<1>:f     0x800000:f                               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r66.0<1;1,0>:ud   23:w
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r66.0<1;0>:ud     r30.5<0;0>:ud     r5.0<0>:d        {F@1} // s0&s1|s2
        add (8|M0)               r25.0<1>:d    r4.0<1;1,0>:d     -120:w               {Compacted,I@2}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {I@2}
        mach (8|M0)              r3.0<1>:d     r2.0<1;1,0>:d     -28220501:d
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw
        mach (8|M0)              r6.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     1011060801:d
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r25.0<1;1,0>:ud   0x1F:uw              {I@7}
        addc (8|M0)              r8.0<1>:ud    r7.0<1;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r5.0<1>:hf    -qnan(0x1E0):hf
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw
        add (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:d     -614296167:d
(W)     mov (1|M0)               r54.7<1>:f    0.5:f                               {Compacted}
        addc (8|M0)              r13.0<1>:ud   r11.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               r56.2<1>:f    0x3D2AAAAB:f
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw
        mach (8|M0)              r15.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw
        add (8|M0)               r16.0<1>:d    r15.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r6.0<1>:d     r2.0<1;1,0>:d     -181084736:d
        and (8|M0)               r14.0<1>:d    r25.0<1;1,0>:d    31:w               {Compacted}
        addc (8|M0)              r17.0<1>:ud   r16.0<1;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r56.3<1>:f    0xBAB60B60:f
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     r18.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r11.0<1>:d    r2.0<1;1,0>:d     -64530479:d
(f1.1)  sel (8|M0)               r26.0<1>:d    r13.0<1;1,0>:d    r17.0<1;1,0>:d
        addc (8|M0)              r19.0<1>:ud   r10.0<1;1,0>:ud   r11.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r56.4<1>:f    2.48006e-05:f
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw
        add (8|M0)               r15.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r6.0<1>:d     r2.0<1;1,0>:d     1313084713:d
(W)     mov (1|M0)               r56.5<1>:f    0xB492923A:f
        addc (8|M0)              r21.0<1>:ud   r15.0<1;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
(f1.1)  sel (8|M0)               r15.0<1>:d    r17.0<1;1,0>:d    r19.0<1;1,0>:d
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw
        add (8|M0)               r16.0<1>:d    r7.0<1;1,0>:d     r22.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r10.0<1>:d    r2.0<1;1,0>:d     -1560706194:d
(f1.1)  sel (8|M0)               r7.0<1>:d     r19.0<1;1,0>:d    r21.0<1;1,0>:d
        addc (8|M0)              r23.0<1>:ud   r16.0<1;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(f1.1)  sel (8|M0)               r16.0<1>:d    r3.0<1;1,0>:d     r8.0<1;1,0>:d
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw
        mach (8|M0)              r11.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.1)  sel (8|M0)               acc2.0<1>:d   r5.0<0;1,0>:w     0:w               {F@6}
        add (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r28.0<1>:d    acc2.0<1;0>:d     r4.0<1;0>:d       -120:w
(f1.1)  sel (8|M0)               r6.0<1>:d     r21.0<1;1,0>:d    r23.0<1;1,0>:d
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r28.0<1;1,0>:ud   0x1F:uw              {I@2}
(f1.1)  sel (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     r13.0<1;1,0>:d
(f1.1)  mov (8|M0)               r12.0<1>:f    r23.0<1;1,0>:f
        add (8|M0)               r13.0<1>:d    -r4.0<1;1,0>:d    24:w               {Compacted}
(f0.0)  sel (8|M0)               r11.0<1>:d    r5.0<0;1,0>:w     0:w
(f0.0)  mov (8|M0)               r12.0<1>:f    r6.0<1;1,0>:f                    {I@5}
        add3 (8|M0)              r3.0<1>:d     r11.0<1;0>:d      acc2.0<1;0>:d     r25.0<1>:d       {I@1}
(f0.0)  mov (8|M0)               r6.0<1>:f     r7.0<1;1,0>:f
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r3.0<1;1,0>:ud    0x1F:uw              {I@1}
(f0.0)  mov (8|M0)               r7.0<1>:f     r15.0<1;1,0>:f
(f0.0)  mov (8|M0)               r15.0<1>:f    r26.0<1;1,0>:f
(f0.0)  mov (8|M0)               r26.0<1>:f    r10.0<1;1,0>:f
(f0.1)  sel (8|M0)               acc2.0<1>:d   r5.0<0;1,0>:w     0:w
(f0.1)  mov (8|M0)               r12.0<1>:f    r6.0<1;1,0>:f                    {F@4}
        add3 (8|M0)              r17.0<1>:d    acc2.0<1;0>:d     r11.0<1;0>:d      r28.0<1>:d
(f0.1)  mov (8|M0)               r6.0<1>:f     r7.0<1;1,0>:f                    {F@4}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r17.0<1;1,0>:ud   0x1F:uw              {I@1}
(f0.1)  mov (8|M0)               r7.0<1>:f     r15.0<1;1,0>:f                   {F@4}
(~f0.0) mov (8|M0)               r16.0<1>:f    r10.0<1;1,0>:f
        and (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    31:w               {Compacted}
(f0.1)  mov (8|M0)               r15.0<1>:f    r26.0<1;1,0>:f                   {F@5}
(~f0.1) mov (8|M0)               r16.0<1>:f    r26.0<1;1,0>:f
(f1.0)  sel (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     r12.0<1;1,0>:d   {F@5}
(f1.0)  sel (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     r6.0<1;1,0>:d    {F@4}
(f1.0)  sel (8|M0)               r10.0<1>:d    r5.0<0;1,0>:w     0:w               {F@3}
(f1.0)  sel (8|M0)               r2.0<1>:d     r15.0<1;1,0>:d    r7.0<1;1,0>:d    {F@2}
(f1.0)  sel (8|M0)               r3.0<1>:d     r16.0<1;1,0>:d    r15.0<1;1,0>:d   {F@1}
        shl (8|M0)               r18.0<1>:d    r8.0<1;1,0>:d     r14.0<1;1,0>:d   {Compacted,I@5}
        shr (8|M0)               r19.0<1>:ud   r9.0<1;1,0>:ud    acc2.0<1;1,0>:d  {I@5}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r10.0<1;1,0>:d    -r17.0<1;1,0>:d  {I@5}
        or (8|M0)                r18.0<1>:d    r18.0<1;1,0>:d    r19.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     r14.0<1;1,0>:d   {Compacted}
        shr (8|M0)               r12.0<1>:ud   r2.0<1;1,0>:ud    acc2.0<1;1,0>:d
(f1.0)  sel (8|M0)               r4.0<1>:d     r8.0<1;1,0>:d     r18.0<1;1,0>:d   {I@3}
        shr (8|M0)               r13.0<1>:ud   r3.0<1;1,0>:ud    acc2.0<1;1,0>:d
        shr (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:ud    29:w               {I@2}
        or (8|M0)                r11.0<1>:d    r11.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted}
(f1.0)  mov (8|M0)               r11.0<1>:f    r9.0<1;1,0>:f                    {I@1}
        and (8|M0)               r3.0<1>:d     r6.0<1;1,0>:d     1:w               {Compacted}
        shl (8|M0)               r7.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r11.0<1;1,0>:ud   30:w               {F@1}
        mov (8|M0)               r24.0<1>:d    -r3.0<1;1,0>:d                   {I@3}
        shl (8|M0)               r14.0<1>:d    r2.0<1;1,0>:d     r14.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r12.0<1>:ud   r7.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@2} // (s0|s1)^s2
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@2}
(f1.0)  mov (8|M0)               r14.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r12.0<1;1,0>:ud                  {F@1}
(W)     mov (1|M0)               r18.0<1>:d    31:w
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r14.0<1;1,0>:ud   30:w
        add (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     1:w               {Compacted,I@4}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r13.0<1>:ud   r2.0<1;0>:ud      r18.0<0;0>:ud     r18.0<0>:ud      {I@5} // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r8.0<1>:ud    r11.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r9.0<1;1,0>:d     31:w               {Compacted,I@4}
        xor (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r8.0<1;1,0>:ud    r13.0<1;1,0>:d   {I@3}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    acc2.0<1;1,0>:d
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     acc2.0<1;1,0>:d
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   r13.0<1;1,0>:d   {I@4}
        shl (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r6.0<1>:d     r8.0<1;1,0>:d     r14.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r15.0<1>:ud   r12.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r17.0<1>:ud   r6.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r5.0<1>:f     0.5:f                               {Compacted}
        lzd (8|M0)               r20.0<1>:ud   r12.0<1;1,0>:ud                  {I@1}
        add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    -r7.0<1;1,0>:d   {Compacted}
        add (8|M0)               acc2.0<1>:d   r20.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r8.0<1>:ud    r20.0<1;0>:ud     r18.0<0;0>:ud     r18.0<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w
        shr (8|M0)               r8.0<1>:ud    r6.0<1;1,0>:ud    r8.0<1;1,0>:d    {I@2}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    acc2.0<1;1,0>:d
        add3 (8|M0)              acc2.0<1>:d   r2.0<1;0>:d       r20.0<1;0>:d      1:w
        add3 (8|M0)              r11.0<1>:d    r15.0<1;0>:d      r10.0<1;0>:d      r5.0<0>:d        {F@1}
        or (8|M0)                r12.0<1>:d    r12.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@3}
(W)     mov (1|M0)               r9.0<1>:f     0x3FC90FDA:f
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   23:w
(W)     mov (1|M0)               r5.0<1>:f     -4.056482e+31:f                               {Compacted,I@3}
        mul (8|M0)               acc2.0<1>:f   r11.0<1;1,0>:f    0x3FC90FDA:f               {I@1}
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   9:w
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
(W)     mov (1|M0)               r9.1<1>:f     0x33A22168:f
        mad (8|M0)               acc2.0<1>:f   -acc2.0<1;0>:f    r11.0<1;0>:f      r9.0<0>:f        {F@5}
        add3 (8|M0)              r12.0<1>:d    r12.0<1;0>:d      -r7.0<1;0>:d      r5.0<0>:d        {A@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r9.1<0>:f        {Compacted,F@2}
        shr (8|M0)               r7.0<1>:ud    r4.0<1;1,0>:ud    30:w
        add3 (8|M0)              r14.0<1>:d    r12.0<1;0>:d      r10.0<1;0>:d      r13.0<0>:d       {I@2}
        add (8|M0)               r70.0<1>:d    r3.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r9.0<0>:f        {Compacted,I@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r70.0<1;1,0>:d    1:w               {Compacted,I@1}
        mad (8|M0)               r68.0<1>:f    acc2.0<1;0>:f     r11.0<1;0>:f      r9.0<0>:f        {Compacted}
(W)     mov (1|M0)               r56.6<1>:f    0x2D47D74E:f
        mad (8|M0)               acc3.0<1>:f   r68.0<1;0>:f      -r11.0<1;0>:f     r9.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r56.7<1>:f    0x310F74F6:f
(W)     mov (1|M0)               r57.2<1>:f    0x3E2AAAAB:f
(W)     mov (1|M0)               r57.3<1>:f    8.333332e-03:f
(W)     mov (1|M0)               r57.4<1>:f    0xB95009D4:f
(W)     mov (1|M0)               r57.5<1>:f    2.725e-06:f
(W)     mov (1|M0)               r57.6<1>:f    1.589691e-10:f
(W)     mov (1|M0)               r57.7<1>:f    -2.505076e-08:f
        mul (8|M0)               r86.0<1>:f    r68.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted}
        add (8|M0)               r69.0<1>:f    acc2.0<1;1,0>:f   -acc3.0<1;1,0>:f
(f0.0)  goto (8|M0)                          L11376                  L11376
L11240:
        mad (8|M0)               acc0.0<1>:f   r57.7<0;0>:f      r86.0<1;0>:f      r57.6<0>:f       {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r68.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r57.5<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r57.4<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r57.3<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   -acc0.0<1;0>:f    r69.0<1;0>:f      r54.7<0>:f
        mad (8|M0)               acc0.0<1>:f   -r69.0<1;0>:f     acc0.0<1;0>:f     r86.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r57.2<0>:f
        add (8|M0)               acc0.0<1>:f   r68.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r71.0<1>:f    -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L11376                  L11624
L11376:
        join (8|M0)                          L11624
L11392:
        mad (8|M0)               acc0.0<1>:f   r56.7<0;0>:f      -r86.0<1;0>:f     r56.6<0>:f       {Compacted}
        mov (8|M0)               r3.0<1>:f     (abs)r68.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r56.5<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r56.4<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    0x3F480000:ud
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r7.0<1;1,0>:ud    0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r56.3<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        add (8|M0)               r6.0<1>:d     r3.0<1;1,0>:d     -16777216:d
        mad (8|M0)               acc0.0<1>:f   r56.2<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r68.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted}
(f1.1)  sel (8|M0)               r16.0<1>:f    r6.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r86.0<1;1,0>:f    acc0.0<1;1,0>:f
(f1.0)  mov (8|M0)               r16.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   -acc1.0<1;0>:f    acc0.0<1;0>:f     r86.0<1>:f
        mad (8|M0)               acc1.0<1>:f   -r16.0<1;0>:f     r86.0<1;0>:f      r54.7<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r16.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r71.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f
L11624:
        join (8|M0)                          L12160
L11640:
        shl (8|M0)               r4.0<1>:d     r70.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r66.0<1;1,0>:ud   0x7F7FFFFF:ud
        bfn.0x78 (8|M0)          r2.0<1>:ud    r4.0<1;0>:ud      r30.4<0;0>:ud     r71.0<1>:ud      {A@1} // (~s0|~s1)^~s2
        and (8|M0)               r73.0<1>:d    r4.0<1;1,0>:d     -2147483648:d
(~f1.0) sel (8|M0)               r65.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@2}
(f0.0)  goto (8|M0)                          L11976                  L11976
L11728:
        mad (8|M0)               acc0.0<1>:f   r56.7<0;0>:f      -r86.0<1;0>:f     r56.6<0>:f       {Compacted}
        mov (8|M0)               r3.0<1>:f     (abs)r68.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r56.5<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r56.4<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r3.0<1;1,0>:ud    0x3F480000:ud
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r7.0<1;1,0>:ud    0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r56.3<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        add (8|M0)               r6.0<1>:d     r3.0<1;1,0>:d     -16777216:d
        mad (8|M0)               acc0.0<1>:f   r56.2<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r68.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted}
(f0.1)  sel (8|M0)               r16.0<1>:f    r6.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r86.0<1;1,0>:f    acc0.0<1;1,0>:f
(f0.0)  mov (8|M0)               r16.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   -acc1.0<1;0>:f    acc0.0<1;0>:f     r86.0<1>:f
        mad (8|M0)               acc1.0<1>:f   -r16.0<1;0>:f     r86.0<1;0>:f      r54.7<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r16.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r74.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f
        goto (8|M0)                          L11976                  L12104
L11976:
        join (8|M0)                          L12104
L11992:
        mad (8|M0)               acc0.0<1>:f   r57.7<0;0>:f      r86.0<1;0>:f      r57.6<0>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r68.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r57.5<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r57.4<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r57.3<0;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   -acc0.0<1;0>:f    r69.0<1;0>:f      r54.7<0>:f
        mad (8|M0)               acc0.0<1>:f   -r69.0<1;0>:f     acc0.0<1;0>:f     r86.0<1>:f
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r57.2<0>:f
        add (8|M0)               r74.0<1>:f    r68.0<1;1,0>:f    -acc0.0<1;1,0>:f
L12104:
        join (8|M0)                          L12160
L12120:
        xor (8|M0)               r4.0<1>:d     r78.0<1;1,0>:d    r74.0<1;1,0>:d   {Compacted,F@1}
        bfn.0x96 (8|M0)          r2.0<1>:ud    r4.0<1;0>:ud      r73.0<1;0>:ud     r66.0<1>:ud      {I@1} // s0^s1^s2
(~f1.0) sel (8|M0)               r67.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L12160:
        join (8|M0)                          L12544
L12544:
// The pair's cos into r88 + i, its sin into r96 + i.
        mov (8|M0)               r[a0.2]<1>:f  r65.0<1;1,0>:f                                       {A@1}
        mov (8|M0)               r[a0.3]<1>:f  r67.0<1;1,0>:f
(W)     add (1|M0)               a0.2<1>:uw    a0.2<0;1,0>:uw    32:uw                              {A@1}
(W)     add (1|M0)               a0.3<1>:uw    a0.3<0;1,0>:uw    32:uw
(W)     add (1|M0)               r107.1<1>:d   r107.1<0;1,0>:d   1:w
(W)     cmp (8|M0)    (lt)f1.0   null<1>:d     r107.1<0;1,0>:d   8:w                                {I@1}
(W&f1.0) jmpi                                LrowsPair
// Four heads. A head's Q and K come in with a register a pair and the rows in the lanes: qa r8+, qb r16+, ka r32+, kb r40+,
// pairs 0-7 of the block (the tail block has 4, its registers for the other 4 hold rubbish that is never stored). Q goes out
// from r48+ and r56+, K from r64+ and r72+ through the words r80-r87. f0.0 live lanes, f0.1 the tail block.
        sync.nop                             null                             {A@1}
        cmp (8|M0)    (ne)f0.0   null<1>:d     r106.0<1;1,0>:d   0:w
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r119.0<1;1,0>:d   4:w
(W)     mov (1|M0)               r107.2<1>:d   0:w
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                                        {A@1}
(W&f0.1) jmpi                                LrowsLoad4
(f0.0)  send.ugm (8|M0)          r8       r110    null:0  a0.0        0x22804500           {ExBSO,A@1,$0} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(f0.0)  send.ugm (8|M0)          r16      r111    null:0  a0.0        0x22804500           {ExBSO,$1} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(f0.0)  send.ugm (8|M0)          r32      r112    null:0  a0.0        0x22804500           {ExBSO,$2} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(f0.0)  send.ugm (8|M0)          r40      r113    null:0  a0.0        0x22804500           {ExBSO,$3} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     jmpi                                 LrowsHead
LrowsLoad4:
(f0.0)  send.ugm (8|M0)          r8       r110    null:0  a0.0        0x22403500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(f0.0)  send.ugm (8|M0)          r16      r111    null:0  a0.0        0x22403500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(f0.0)  send.ugm (8|M0)          r32      r112    null:0  a0.0        0x22403500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(f0.0)  send.ugm (8|M0)          r40      r113    null:0  a0.0        0x22403500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
LrowsHead:
        sync.nop                             null                             {$0.dst}
        sync.nop                             null                             {$1.dst}
        sync.nop                             null                             {$2.dst}
        sync.nop                             null                             {$3.dst}
// a' = qa c - qb s and b' = qa s + qb c, K alike, with the shipped kernel's operations: the product with qb or kb rounded on
// its own, the other fused.
        mul (8|M0)               acc0.0<1>:f   r96.0<1;1,0>:f    r16.0<1;1,0>:f                     {A@1}
        mul (8|M0)               acc1.0<1>:f   r16.0<1;1,0>:f    r88.0<1;1,0>:f
        mad (8|M0)               r48.0<1>:f    -acc0.0<1;0>:f    r8.0<1;0>:f       r88.0<1>:f
        mul (8|M0)               acc0.0<1>:f   r96.0<1;1,0>:f    r40.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r40.0<1;1,0>:f    r88.0<1;1,0>:f
        mad (8|M0)               r56.0<1>:f    acc1.0<1;0>:f     r8.0<1;0>:f       r96.0<1>:f
        mad (8|M0)               r64.0<1>:f    -acc0.0<1;0>:f    r32.0<1;0>:f      r88.0<1>:f
        mad (8|M0)               r72.0<1>:f    acc2.0<1;0>:f     r32.0<1;0>:f      r96.0<1>:f
        mul (8|M0)               acc0.0<1>:f   r97.0<1;1,0>:f    r17.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r17.0<1;1,0>:f    r89.0<1;1,0>:f
        mad (8|M0)               r49.0<1>:f    -acc0.0<1;0>:f    r9.0<1;0>:f       r89.0<1>:f
        mul (8|M0)               acc0.0<1>:f   r97.0<1;1,0>:f    r41.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r41.0<1;1,0>:f    r89.0<1;1,0>:f
        mad (8|M0)               r57.0<1>:f    acc1.0<1;0>:f     r9.0<1;0>:f       r97.0<1>:f
        mad (8|M0)               r65.0<1>:f    -acc0.0<1;0>:f    r33.0<1;0>:f      r89.0<1>:f
        mad (8|M0)               r73.0<1>:f    acc2.0<1;0>:f     r33.0<1;0>:f      r97.0<1>:f
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r18.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r18.0<1;1,0>:f    r90.0<1;1,0>:f
        mad (8|M0)               r50.0<1>:f    -acc0.0<1;0>:f    r10.0<1;0>:f      r90.0<1>:f
        mul (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r42.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r42.0<1;1,0>:f    r90.0<1;1,0>:f
        mad (8|M0)               r58.0<1>:f    acc1.0<1;0>:f     r10.0<1;0>:f      r98.0<1>:f
        mad (8|M0)               r66.0<1>:f    -acc0.0<1;0>:f    r34.0<1;0>:f      r90.0<1>:f
        mad (8|M0)               r74.0<1>:f    acc2.0<1;0>:f     r34.0<1;0>:f      r98.0<1>:f
        mul (8|M0)               acc0.0<1>:f   r99.0<1;1,0>:f    r19.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    r91.0<1;1,0>:f
        mad (8|M0)               r51.0<1>:f    -acc0.0<1;0>:f    r11.0<1;0>:f      r91.0<1>:f
        mul (8|M0)               acc0.0<1>:f   r99.0<1;1,0>:f    r43.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r43.0<1;1,0>:f    r91.0<1;1,0>:f
        mad (8|M0)               r59.0<1>:f    acc1.0<1;0>:f     r11.0<1;0>:f      r99.0<1>:f
        mad (8|M0)               r67.0<1>:f    -acc0.0<1;0>:f    r35.0<1;0>:f      r91.0<1>:f
        mad (8|M0)               r75.0<1>:f    acc2.0<1;0>:f     r35.0<1;0>:f      r99.0<1>:f
        mul (8|M0)               acc0.0<1>:f   r100.0<1;1,0>:f   r20.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r20.0<1;1,0>:f    r92.0<1;1,0>:f
        mad (8|M0)               r52.0<1>:f    -acc0.0<1;0>:f    r12.0<1;0>:f      r92.0<1>:f
        mul (8|M0)               acc0.0<1>:f   r100.0<1;1,0>:f   r44.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r44.0<1;1,0>:f    r92.0<1;1,0>:f
        mad (8|M0)               r60.0<1>:f    acc1.0<1;0>:f     r12.0<1;0>:f      r100.0<1>:f
        mad (8|M0)               r68.0<1>:f    -acc0.0<1;0>:f    r36.0<1;0>:f      r92.0<1>:f
        mad (8|M0)               r76.0<1>:f    acc2.0<1;0>:f     r36.0<1;0>:f      r100.0<1>:f
        mul (8|M0)               acc0.0<1>:f   r101.0<1;1,0>:f   r21.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r21.0<1;1,0>:f    r93.0<1;1,0>:f
        mad (8|M0)               r53.0<1>:f    -acc0.0<1;0>:f    r13.0<1;0>:f      r93.0<1>:f
        mul (8|M0)               acc0.0<1>:f   r101.0<1;1,0>:f   r45.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r45.0<1;1,0>:f    r93.0<1;1,0>:f
        mad (8|M0)               r61.0<1>:f    acc1.0<1;0>:f     r13.0<1;0>:f      r101.0<1>:f
        mad (8|M0)               r69.0<1>:f    -acc0.0<1;0>:f    r37.0<1;0>:f      r93.0<1>:f
        mad (8|M0)               r77.0<1>:f    acc2.0<1;0>:f     r37.0<1;0>:f      r101.0<1>:f
        mul (8|M0)               acc0.0<1>:f   r102.0<1;1,0>:f   r22.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r22.0<1;1,0>:f    r94.0<1;1,0>:f
        mad (8|M0)               r54.0<1>:f    -acc0.0<1;0>:f    r14.0<1;0>:f      r94.0<1>:f
        mul (8|M0)               acc0.0<1>:f   r102.0<1;1,0>:f   r46.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r46.0<1;1,0>:f    r94.0<1;1,0>:f
        mad (8|M0)               r62.0<1>:f    acc1.0<1;0>:f     r14.0<1;0>:f      r102.0<1>:f
        mad (8|M0)               r70.0<1>:f    -acc0.0<1;0>:f    r38.0<1;0>:f      r94.0<1>:f
        mad (8|M0)               r78.0<1>:f    acc2.0<1;0>:f     r38.0<1;0>:f      r102.0<1>:f
        mul (8|M0)               acc0.0<1>:f   r103.0<1;1,0>:f   r23.0<1;1,0>:f
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r95.0<1;1,0>:f
        mad (8|M0)               r55.0<1>:f    -acc0.0<1;0>:f    r15.0<1;0>:f      r95.0<1>:f
        mul (8|M0)               acc0.0<1>:f   r103.0<1;1,0>:f   r47.0<1;1,0>:f
        mul (8|M0)               acc2.0<1>:f   r47.0<1;1,0>:f    r95.0<1;1,0>:f
        mad (8|M0)               r63.0<1>:f    acc1.0<1;0>:f     r15.0<1;0>:f      r103.0<1>:f
        mad (8|M0)               r71.0<1>:f    -acc0.0<1;0>:f    r39.0<1;0>:f      r95.0<1>:f
        mad (8|M0)               r79.0<1>:f    acc2.0<1;0>:f     r39.0<1;0>:f      r103.0<1>:f
// Q in place.
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                                        {A@1}
(W&f0.1) jmpi                                LrowsQ4
(f0.0)  send.ugm (8|M0)          null     r110    r48:8   a0.0        0x22004504           {ExBSO,A@1,$4} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
(f0.0)  send.ugm (8|M0)          null     r111    r56:8   a0.0        0x22004504           {ExBSO,$5} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
(W)     jmpi                                 LrowsPack
LrowsQ4:
(f0.0)  send.ugm (8|M0)          null     r110    r48:4   a0.0        0x22003504           {ExBSO,A@1,$4} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
(f0.0)  send.ugm (8|M0)          null     r111    r56:4   a0.0        0x22003504           {ExBSO,$5} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
// K as FP16 words: pair 2k in the low half of slot k (r80+k for a, r84+k for b), pair 2k+1 in the high half.
LrowsPack:
        mov (8|M0)               r80.0<2>:hf   r64.0<1;1,0>:f                                       {A@1}
        mov (8|M0)               r122.0<2>:hf  r65.0<1;1,0>:f
        mov (8|M0)               r80.1<2>:uw   r122.0<2;1,0>:uw                                     {F@1}
        mov (8|M0)               r81.0<2>:hf   r66.0<1;1,0>:f
        mov (8|M0)               r122.0<2>:hf  r67.0<1;1,0>:f                                       {A@1}
        mov (8|M0)               r81.1<2>:uw   r122.0<2;1,0>:uw                                     {F@1}
        mov (8|M0)               r82.0<2>:hf   r68.0<1;1,0>:f
        mov (8|M0)               r122.0<2>:hf  r69.0<1;1,0>:f                                       {A@1}
        mov (8|M0)               r82.1<2>:uw   r122.0<2;1,0>:uw                                     {F@1}
        mov (8|M0)               r83.0<2>:hf   r70.0<1;1,0>:f
        mov (8|M0)               r122.0<2>:hf  r71.0<1;1,0>:f                                       {A@1}
        mov (8|M0)               r83.1<2>:uw   r122.0<2;1,0>:uw                                     {F@1}
        mov (8|M0)               r84.0<2>:hf   r72.0<1;1,0>:f
        mov (8|M0)               r122.0<2>:hf  r73.0<1;1,0>:f                                       {A@1}
        mov (8|M0)               r84.1<2>:uw   r122.0<2;1,0>:uw                                     {F@1}
        mov (8|M0)               r85.0<2>:hf   r74.0<1;1,0>:f
        mov (8|M0)               r122.0<2>:hf  r75.0<1;1,0>:f                                       {A@1}
        mov (8|M0)               r85.1<2>:uw   r122.0<2;1,0>:uw                                     {F@1}
        mov (8|M0)               r86.0<2>:hf   r76.0<1;1,0>:f
        mov (8|M0)               r122.0<2>:hf  r77.0<1;1,0>:f                                       {A@1}
        mov (8|M0)               r86.1<2>:uw   r122.0<2;1,0>:uw                                     {F@1}
        mov (8|M0)               r87.0<2>:hf   r78.0<1;1,0>:f
        mov (8|M0)               r122.0<2>:hf  r79.0<1;1,0>:f                                       {A@1}
        mov (8|M0)               r87.1<2>:uw   r122.0<2;1,0>:uw                                     {F@1}
// A dead row's words are zero.
        sync.nop                             null                             {A@1}
        and (8|M0)               r80.0<1>:ud   r80.0<1;1,0>:ud   r106.0<1;1,0>:ud
        and (8|M0)               r81.0<1>:ud   r81.0<1;1,0>:ud   r106.0<1;1,0>:ud
        and (8|M0)               r82.0<1>:ud   r82.0<1;1,0>:ud   r106.0<1;1,0>:ud
        and (8|M0)               r83.0<1>:ud   r83.0<1;1,0>:ud   r106.0<1;1,0>:ud
        and (8|M0)               r84.0<1>:ud   r84.0<1;1,0>:ud   r106.0<1;1,0>:ud
        and (8|M0)               r85.0<1>:ud   r85.0<1;1,0>:ud   r106.0<1;1,0>:ud
        and (8|M0)               r86.0<1>:ud   r86.0<1;1,0>:ud   r106.0<1;1,0>:ud
        and (8|M0)               r87.0<1>:ud   r87.0<1;1,0>:ud   r106.0<1;1,0>:ud
// The next head's loads go out before this head's K is stored.
        sync.nop                             null                             {$4.src}
        sync.nop                             null                             {$5.src}
        add (8|M0)               r110.0<1>:d   r110.0<1;1,0>:d   288:w                              {A@1}
        add (8|M0)               r111.0<1>:d   r111.0<1;1,0>:d   288:w
        add (8|M0)               r112.0<1>:d   r112.0<1;1,0>:d   288:w
        add (8|M0)               r113.0<1>:d   r113.0<1;1,0>:d   288:w
(W)     add (1|M0)               r107.2<1>:d   r107.2<0;1,0>:d   1:w
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r107.2<0;1,0>:d   4:w                                {I@1}
(W&f1.0) jmpi                                LrowsStore
(W&f0.1) jmpi                                LrowsNext4
(f0.0)  send.ugm (8|M0)          r8       r110    null:0  a0.0        0x22804500           {ExBSO,A@1,$0} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(f0.0)  send.ugm (8|M0)          r16      r111    null:0  a0.0        0x22804500           {ExBSO,$1} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(f0.0)  send.ugm (8|M0)          r32      r112    null:0  a0.0        0x22804500           {ExBSO,$2} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(f0.0)  send.ugm (8|M0)          r40      r113    null:0  a0.0        0x22804500           {ExBSO,$3} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     jmpi                                 LrowsStore
LrowsNext4:
(f0.0)  send.ugm (8|M0)          r8       r110    null:0  a0.0        0x22403500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(f0.0)  send.ugm (8|M0)          r16      r111    null:0  a0.0        0x22403500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(f0.0)  send.ugm (8|M0)          r32      r112    null:0  a0.0        0x22403500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(f0.0)  send.ugm (8|M0)          r40      r113    null:0  a0.0        0x22403500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
LrowsStore:
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                                        {A@1}
(W&f0.1) jmpi                                LrowsStore4
(W)     send.ugm (1|M0)          null     r114    r80:4   a0.0        0x2200E504           {ExBSO,A@1,$6} // wr:1+4, rd:0; store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r115    r84:4   a0.0        0x2200E504           {ExBSO,$7} // wr:1+4, rd:0; store.ugm.d32x32t.a32.bss[a0.0]
(W)     jmpi                                 LrowsStored
LrowsStore4:
(W)     send.ugm (1|M0)          null     r114    r80:2   a0.0        0x2200D504           {ExBSO,A@1,$6} // wr:1+2, rd:0; store.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r115    r84:2   a0.0        0x2200D504           {ExBSO,$7} // wr:1+2, rd:0; store.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r116    r123:4  a0.0        0x2200E504           {ExBSO,$8} // wr:1+4, rd:0; store.ugm.d32x32t.a32.bss[a0.0]
LrowsStored:
        sync.nop                             null                             {$6.src}
        sync.nop                             null                             {$7.src}
        sync.nop                             null                             {$8.src}
(W)     add (8|M0)               r114.0<1>:d   r114.0<1;1,0>:d   r117.0<1;1,0>:d                    {A@1}
(W)     add (8|M0)               r115.0<1>:d   r115.0<1;1,0>:d   r117.0<1;1,0>:d
(W)     add (8|M0)               r116.0<1>:d   r116.0<1;1,0>:d   r117.0<1;1,0>:d
(W&~f1.0) jmpi                               LrowsHead
(W)     jmpi                                 L12832
// A block with no live row: only its packed words, all zero.
LrowsDead:
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                                        {A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r119.0<1;1,0>:d   4:w                                {A@1}
(W)     mov (1|M0)               r107.2<1>:d   0:w
LrowsDeadHead:
(W&f0.1) jmpi                                LrowsDead4
(W)     send.ugm (1|M0)          null     r114    r123:4  a0.0        0x2200E504           {ExBSO,A@1,$6} // wr:1+4, rd:0; store.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r115    r123:4  a0.0        0x2200E504           {ExBSO,$7} // wr:1+4, rd:0; store.ugm.d32x32t.a32.bss[a0.0]
(W)     jmpi                                 LrowsDeadNext
LrowsDead4:
(W)     send.ugm (1|M0)          null     r114    r123:2  a0.0        0x2200D504           {ExBSO,A@1,$6} // wr:1+2, rd:0; store.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r115    r123:2  a0.0        0x2200D504           {ExBSO,$7} // wr:1+2, rd:0; store.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r116    r123:4  a0.0        0x2200E504           {ExBSO,$8} // wr:1+4, rd:0; store.ugm.d32x32t.a32.bss[a0.0]
LrowsDeadNext:
        sync.nop                             null                             {$6.src}
        sync.nop                             null                             {$7.src}
        sync.nop                             null                             {$8.src}
(W)     add (8|M0)               r114.0<1>:d   r114.0<1;1,0>:d   r117.0<1;1,0>:d                    {A@1}
(W)     add (8|M0)               r115.0<1>:d   r115.0<1;1,0>:d   r117.0<1;1,0>:d
(W)     add (8|M0)               r116.0<1>:d   r116.0<1;1,0>:d   r117.0<1;1,0>:d
(W)     add (1|M0)               r107.2<1>:d   r107.2<0;1,0>:d   1:w
(W)     cmp (8|M0)    (lt)f1.0   null<1>:d     r107.2<0;1,0>:d   4:w                                {I@1}
(W&f1.0) jmpi                                LrowsDeadHead
L12832:
        join (8|M0)                          L12848
L12848:
(W)     mov (8|M0)               r127.0<1>:f   r27.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L12872:
(W)     mov (16|M0)              null<1>:ud    0x1F69225C:ud
(W)     mov (16|M0)              null<1>:ud    0x2A66928F:ud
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
