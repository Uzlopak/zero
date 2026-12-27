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
(W)     mov (8|M0)               r38.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$1,$2)
// Registers: r6/r7/r11 scalars, r8 lane, r9 barrier header, r20-r39 queries (block b of row t: r[20+4b+t]),
// r40-r71 scores of keys 32sub..32sub+31 (key group kb, query t: r[40+8kb+t], lane = key), then the weights W,
// r72-r87 FP16 weight pairs for SLM, r88-r107 accumulators, r108-r127 value products, r128-r167 key blocks,
// r168-r175 the ninth value block, r176-r207 value blocks, r208-r231 temporaries, r232 row maxima, r233 factors,
// r234-r235 denominators.
// Thread t of a group: qt = t >> 2 picks 8 query rows, sub = t & 3 picks 32 keys of each 128 and two channel groups.
(W)     mov (8|M0)               r6.0<1>:ud    0x0:ud
(W)     mov (8|M0)               r7.0<1>:ud    0x0:ud                              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    r0.6<0;1,0>:ud                      {A@1}
(W)     and (1|M0)               r10.0<1>:ud   r0.2<0;1,0>:ud    0xFF:ud
(W)     and (1|M0)               r6.2<1>:ud    r10.0<0;1,0>:ud   0x3:ud            {A@1}
(W)     shr (1|M0)               r6.3<1>:ud    r10.0<0;1,0>:ud   2:w               {A@1}
(W)     and (1|M0)               r6.4<1>:ud    r10.0<0;1,0>:ud   0x1:ud            {A@1}
(W)     shl (1|M0)               r6.1<1>:ud    r0.1<0;1,0>:ud    5:w
(W)     shl (1|M0)               r10.1<1>:ud   r6.3<0;1,0>:ud    3:w               {A@1}
(W)     add (1|M0)               r6.1<1>:ud    r6.1<0;1,0>:ud    r10.1<0;1,0>:ud   {A@1}
(W)     add (1|M0)               r10.2<1>:ud   r4.6<0;1,0>:ud    127:w             {A@1}
(W)     shr (1|M0)               r10.2<1>:ud   r10.2<0;1,0>:ud   7:w               {A@1}
(W)     shl (1|M0)               r6.5<1>:ud    r10.2<0;1,0>:ud   4:w               {A@1}
(W)     shl (1|M0)               r6.6<1>:ud    r10.2<0;1,0>:ud   3:w               {A@1}
(W)     add (1|M0)               r7.4<1>:ud    r4.6<0;1,0>:ud    -1:d              {A@1}
// r7.2: byte address of this pass's key blocks, (head * kgroups + base / 8 + 4sub) * 1280.
(W)     mul (1|M0)               r10.3<1>:ud   r6.5<0;1,0>:ud    r6.0<0;1,0>:uw    {A@1}
(W)     shl (1|M0)               r10.4<1>:ud   r6.2<0;1,0>:ud    2:w               {A@1}
(W)     add (1|M0)               r10.3<1>:ud   r10.3<0;1,0>:ud   r10.4<0;1,0>:ud   {A@1}
(W)     mul (1|M0)               r7.2<1>:ud    r10.3<0;1,0>:ud   1280:uw           {A@1}
// r7.3: this pass's value block 0 of channels sub * 8; r11.0: that of channels 64..71.
(W)     mul (1|M0)               r10.5<1>:ud   r6.6<0;1,0>:ud    r6.0<0;1,0>:uw    {A@1}
(W)     mul (1|M0)               r10.5<1>:ud   r10.5<0;1,0>:ud   2304:uw           {A@1}
(W)     shl (1|M0)               r10.6<1>:ud   r4.7<0;1,0>:ud    2:w               {A@1}
(W)     shl (1|M0)               r10.7<1>:ud   r6.2<0;1,0>:ud    8:w               {A@1}
(W)     add (1|M0)               r10.5<1>:ud   r10.5<0;1,0>:ud   r10.6<0;1,0>:ud   {A@1}
(W)     add (1|M0)               r11.0<1>:ud   r10.5<0;1,0>:ud   2048:uw           {A@1}
(W)     add (1|M0)               r7.3<1>:ud    r10.5<0;1,0>:ud   r10.7<0;1,0>:ud   {A@1}
// SLM: row maxima [qt][sub][16] at 0, FP16 weights [qt][half][block][row][8] at 1024, denominators [qt][sub][2][8] at 9216.
(W)     shl (1|M0)               r11.1<1>:ud   r6.3<0;1,0>:ud    8:w               {A@1}
(W)     add (1|M0)               r11.2<1>:ud   r11.1<0;1,0>:ud   9216:uw           {A@1}
(W)     shl (1|M0)               r7.5<1>:ud    r6.3<0;1,0>:ud    11:w              {A@1}
(W)     add (1|M0)               r7.5<1>:ud    r7.5<0;1,0>:ud    1024:uw           {A@1}
(W)     shl (1|M0)               r11.3<1>:ud   r6.2<0;1,0>:ud    6:w               {A@1}
(W)     add (1|M0)               r11.4<1>:ud   r11.1<0;1,0>:ud   r11.3<0;1,0>:ud   {A@1}
(W)     add (1|M0)               r11.5<1>:ud   r11.2<0;1,0>:ud   r11.3<0;1,0>:ud   {A@1}
(W)     shl (1|M0)               r11.6<1>:ud   r6.2<0;1,0>:ud    8:w               {A@1}
(W)     add (1|M0)               r11.6<1>:ud   r11.6<0;1,0>:ud   r7.5<0;1,0>:ud    {A@1}
(W)     shl (1|M0)               r11.7<1>:ud   r6.4<0;1,0>:ud    10:w              {A@1}
(W)     add (1|M0)               r11.7<1>:ud   r11.7<0;1,0>:ud   r7.5<0;1,0>:ud    {A@1}
// r7.6: byte of output row query0, channel sub * 8.
(W)     mul (1|M0)               r7.6<1>:ud    r6.1<0;1,0>:ud    2304:uw           {A@1}
(W)     mul (1|M0)               r10.0<1>:ud   r6.0<0;1,0>:ud    144:uw            {A@1}
(W)     shl (1|M0)               r10.1<1>:ud   r6.2<0;1,0>:ud    4:w               {A@1}
(W)     add (1|M0)               r7.6<1>:ud    r7.6<0;1,0>:ud    r10.0<0;1,0>:ud   {A@1}
(W)     add (1|M0)               r7.6<1>:ud    r7.6<0;1,0>:ud    r10.1<0;1,0>:ud   {A@1}
(W)     add (1|M0)               r7.6<1>:ud    r7.6<0;1,0>:ud    r5.1<0;1,0>:ud    {A@1}
(W)     and (8|M0)               r8.0<1>:ud    r1.0<1;1,0>:uw    0x7:uw            {A@1}
(W)     mov (8|M0)               r9.0<1>:ud    0x0:ud
(W)     mov (2|M0)               r9.10<1>:ub   r0.11<0;1,0>:ub                     {A@1}
(W)     math.inv (1|M0)          r7.0<1>:f     r5.0<0;1,0>:f                       {$10}
        sync.nop                             null                             {$10.dst}
(W)     mul (1|M0)               r7.1<1>:f     r7.0<0;1,0>:f     1.442695e+00:f    {A@1}
// The thread's four query rows, FP32: 72 channels each. Rows past the end read the last row; their results are not stored.
(W)     shl (1|M0)               r10.0<1>:ud   r6.4<0;1,0>:ud    2:w               {A@1}
(W)     add (1|M0)               r10.0<1>:ud   r10.0<0;1,0>:ud   r6.1<0;1,0>:ud    {A@1}
(W)     mov (4|M0)               r12.0<1>:w    0x3210:v
(W)     add (4|M0)               r13.0<1>:ud   r10.0<0;1,0>:ud   r12.0<1;1,0>:uw   {A@1}
(W)     sel (4|M0)    (lt)f0.0   r13.0<1>:ud   r13.0<1;1,0>:ud   r7.4<0;1,0>:ud    {A@1}
(W)     mul (4|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   13824:uw          {A@1}
(W)     mul (1|M0)               r10.1<1>:ud   r6.0<0;1,0>:ud    288:uw            {A@1}
(W)     add (4|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   r10.1<0;1,0>:ud   {A@1}
(W)     mov (1|M0)               r240.0<1>:ud  r13.0<0;1,0>:ud                     {A@1}
(W)     mov (1|M0)               r241.0<1>:ud  r13.1<0;1,0>:ud
(W)     mov (1|M0)               r242.0<1>:ud  r13.2<0;1,0>:ud
(W)     mov (1|M0)               r243.0<1>:ud  r13.3<0;1,0>:ud
(W)     add (1|M0)               r244.0<1>:ud  r13.0<0;1,0>:ud   256:uw
(W)     add (1|M0)               r245.0<1>:ud  r13.1<0;1,0>:ud   256:uw
(W)     add (1|M0)               r246.0<1>:ud  r13.2<0;1,0>:ud   256:uw
(W)     add (1|M0)               r247.0<1>:ud  r13.3<0;1,0>:ud   256:uw
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:ud                      {A@1}
(W)     send.ugm (1|M0)          r40      r240    null:0  a0.0        0x2280F500           {ExBSO,A@1,$0} // load.ugm.d32x64t.a32.bss
(W)     send.ugm (1|M0)          r48      r241    null:0  a0.0        0x2280F500           {ExBSO,A@1,$1}
(W)     send.ugm (1|M0)          r56      r242    null:0  a0.0        0x2280F500           {ExBSO,A@1,$2}
(W)     send.ugm (1|M0)          r64      r243    null:0  a0.0        0x2280F500           {ExBSO,A@1,$3}
(W)     send.ugm (1|M0)          r72      r244    null:0  a0.0        0x2210C500           {ExBSO,A@1,$4} // load.ugm.d32x8t.a32.bss
(W)     send.ugm (1|M0)          r73      r245    null:0  a0.0        0x2210C500           {ExBSO,A@1,$5}
(W)     send.ugm (1|M0)          r74      r246    null:0  a0.0        0x2210C500           {ExBSO,A@1,$6}
(W)     send.ugm (1|M0)          r75      r247    null:0  a0.0        0x2210C500           {ExBSO,A@1,$7}
        sync.allwr                           ($0,$1,$2,$3)
// convert_half2_rte; block 4 holds channels 64..71 and eight zeros.
(W)     mov (8|M0)               r20.0<1>:hf   r40.0<1;1,0>:f
(W)     mov (8|M0)               r20.8<1>:hf   r41.0<1;1,0>:f
(W)     mov (8|M0)               r21.0<1>:hf   r48.0<1;1,0>:f
(W)     mov (8|M0)               r21.8<1>:hf   r49.0<1;1,0>:f
(W)     mov (8|M0)               r22.0<1>:hf   r56.0<1;1,0>:f
(W)     mov (8|M0)               r22.8<1>:hf   r57.0<1;1,0>:f
(W)     mov (8|M0)               r23.0<1>:hf   r64.0<1;1,0>:f
(W)     mov (8|M0)               r23.8<1>:hf   r65.0<1;1,0>:f
(W)     mov (8|M0)               r24.0<1>:hf   r42.0<1;1,0>:f
(W)     mov (8|M0)               r24.8<1>:hf   r43.0<1;1,0>:f
(W)     mov (8|M0)               r25.0<1>:hf   r50.0<1;1,0>:f
(W)     mov (8|M0)               r25.8<1>:hf   r51.0<1;1,0>:f
(W)     mov (8|M0)               r26.0<1>:hf   r58.0<1;1,0>:f
(W)     mov (8|M0)               r26.8<1>:hf   r59.0<1;1,0>:f
(W)     mov (8|M0)               r27.0<1>:hf   r66.0<1;1,0>:f
(W)     mov (8|M0)               r27.8<1>:hf   r67.0<1;1,0>:f
(W)     mov (8|M0)               r28.0<1>:hf   r44.0<1;1,0>:f
(W)     mov (8|M0)               r28.8<1>:hf   r45.0<1;1,0>:f
(W)     mov (8|M0)               r29.0<1>:hf   r52.0<1;1,0>:f
(W)     mov (8|M0)               r29.8<1>:hf   r53.0<1;1,0>:f
(W)     mov (8|M0)               r30.0<1>:hf   r60.0<1;1,0>:f
(W)     mov (8|M0)               r30.8<1>:hf   r61.0<1;1,0>:f
(W)     mov (8|M0)               r31.0<1>:hf   r68.0<1;1,0>:f
(W)     mov (8|M0)               r31.8<1>:hf   r69.0<1;1,0>:f
(W)     mov (8|M0)               r32.0<1>:hf   r46.0<1;1,0>:f
(W)     mov (8|M0)               r32.8<1>:hf   r47.0<1;1,0>:f
(W)     mov (8|M0)               r33.0<1>:hf   r54.0<1;1,0>:f
(W)     mov (8|M0)               r33.8<1>:hf   r55.0<1;1,0>:f
(W)     mov (8|M0)               r34.0<1>:hf   r62.0<1;1,0>:f
(W)     mov (8|M0)               r34.8<1>:hf   r63.0<1;1,0>:f
(W)     mov (8|M0)               r35.0<1>:hf   r70.0<1;1,0>:f
(W)     mov (8|M0)               r35.8<1>:hf   r71.0<1;1,0>:f
        sync.allwr                           ($4,$5,$6,$7)
(W)     mov (8|M0)               r36.0<1>:hf   r72.0<1;1,0>:f
(W)     mov (8|M0)               r37.0<1>:hf   r73.0<1;1,0>:f
(W)     mov (8|M0)               r38.0<1>:hf   r74.0<1;1,0>:f
(W)     mov (8|M0)               r39.0<1>:hf   r75.0<1;1,0>:f
(W)     mov (4|M0)               r36.4<1>:ud   0x0:ud                              {A@1}
(W)     mov (4|M0)               r37.4<1>:ud   0x0:ud
(W)     mov (4|M0)               r38.4<1>:ud   0x0:ud
(W)     mov (4|M0)               r39.4<1>:ud   0x0:ud
        mov (8|M0)               r232.0<1>:f   -inf:f
        mov (8|M0)               r233.0<1>:f   0.0:f
        mov (8|M0)               r234.0<1>:f   0.0:f
        mov (8|M0)               r235.0<1>:f   0.0:f
        mov (8|M0)               r88.0<1>:f    0.0:f
        mov (8|M0)               r89.0<1>:f    0.0:f
        mov (8|M0)               r90.0<1>:f    0.0:f
        mov (8|M0)               r91.0<1>:f    0.0:f
        mov (8|M0)               r92.0<1>:f    0.0:f
        mov (8|M0)               r93.0<1>:f    0.0:f
        mov (8|M0)               r94.0<1>:f    0.0:f
        mov (8|M0)               r95.0<1>:f    0.0:f
        mov (8|M0)               r96.0<1>:f    0.0:f
        mov (8|M0)               r97.0<1>:f    0.0:f
        mov (8|M0)               r98.0<1>:f    0.0:f
        mov (8|M0)               r99.0<1>:f    0.0:f
        mov (8|M0)               r100.0<1>:f   0.0:f
        mov (8|M0)               r101.0<1>:f   0.0:f
        mov (8|M0)               r102.0<1>:f   0.0:f
        mov (8|M0)               r103.0<1>:f   0.0:f
        mov (8|M0)               r104.0<1>:f   0.0:f
        mov (8|M0)               r105.0<1>:f   0.0:f
        mov (8|M0)               r106.0<1>:f   0.0:f
        mov (8|M0)               r107.0<1>:f   0.0:f
// Per-lane byte offsets of the lines this thread pulls into L1 before each later pass.
// r14: lines qt * 20 + lane of the 80 lines of the thread's keys, one region of 5120 bytes (+ 512: the next eight,
// + 1024: the last four, in lanes 0..3). r16: values of blocks 2qt (r16 + 2304 for 2qt + 1), channel groups sub and 4 + sub.
// r17: lines 2 * thread + (lane & 1) of the ninth group's blocks, four lines a block (lanes 4..7 of the third key pull).
(W)     mul (1|M0)               r10.0<1>:ud   r6.3<0;1,0>:ud    20:uw             {A@1}
(W)     add (8|M0)               r14.0<1>:ud   r8.0<1;1,0>:ud    r10.0<0;1,0>:ud   {A@1}
(W)     shl (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   6:w               {A@1}
(W)     mul (1|M0)               r10.1<1>:ud   r6.3<0;1,0>:ud    4608:uw           {A@1}
(W)     and (8|M0)               r16.0<1>:ud   r8.0<1;1,0>:ud    0x3:ud            {A@1}
(W)     shl (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:ud   6:w               {A@1}
(W)     shr (8|M0)               r18.0<1>:ud   r8.0<1;1,0>:ud    2:w               {A@1}
(W)     shl (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   10:w              {A@1}
(W)     add (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:ud   r18.0<1;1,0>:ud   {A@1}
(W)     add (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:ud   r10.1<0;1,0>:ud   {A@1}
(W)     shl (1|M0)               r10.2<1>:ud   r6.3<0;1,0>:ud    3:w               {A@1}
(W)     shl (1|M0)               r10.3<1>:ud   r6.2<0;1,0>:ud    1:w               {A@1}
(W)     add (1|M0)               r10.2<1>:ud   r10.2<0;1,0>:ud   r10.3<0;1,0>:ud   {A@1}
(W)     and (8|M0)               r18.0<1>:ud   r8.0<1;1,0>:ud    0x1:ud            {A@1}
(W)     add (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   r10.2<0;1,0>:ud   {A@1}
(W)     shr (8|M0)               r19.0<1>:ud   r18.0<1;1,0>:ud   2:w               {A@1}
(W)     mul (8|M0)               r19.0<1>:ud   r19.0<1;1,0>:ud   2304:uw           {A@1}
(W)     and (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   0x3:ud            {A@1}
(W)     shl (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   6:w               {A@1}
(W)     add (8|M0)               r17.0<1>:ud   r19.0<1;1,0>:ud   r18.0<1;1,0>:ud   {A@1}
// The first pass's pull into L1, as before every later pass. One group of 32 rows is faster without it.
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:ud                      {A@1}
(W)     cmp (8|M0)    (le)f0.0   null<1>:ud    r4.6<0;1,0>:ud    32:uw             {A@1}
(W&f0.0) jmpi                                LNoFirstLines
        add (8|M0)               r248.0<1>:ud  r7.2<0;1,0>:ud    r14.0<1;1,0>:ud   {A@1}
        send.ugm (8|M0)          r108     r248    null:0  a0.0        0x22100500           {ExBSO,A@1,$10}
        add (8|M0)               r249.0<1>:ud  r248.0<1;1,0>:ud  512:uw            {A@1}
        send.ugm (8|M0)          r109     r249    null:0  a0.0        0x22100500           {ExBSO,A@1,$11}
        add (4|M0)               r254.0<1>:ud  r248.0<1;1,0>:ud  1024:uw           {A@1}
        add (4|M0)               r254.4<1>:ud  r11.0<0;1,0>:ud   r17.0<1;1,0>:ud
        send.ugm (8|M0)          r110     r254    null:0  a0.0        0x22100500           {ExBSO,A@1,$12}
        add (8|M0)               r252.0<1>:ud  r7.3<0;1,0>:ud    r16.0<1;1,0>:ud
        send.ugm (8|M0)          r111     r252    null:0  a0.0        0x22100500           {ExBSO,A@1,$13}
        add (8|M0)               r253.0<1>:ud  r252.0<1;1,0>:ud  2304:uw           {A@1}
        send.ugm (8|M0)          r112     r253    null:0  a0.0        0x22100500           {ExBSO,A@1,$14}
LNoFirstLines:
(W)     mov (1|M0)               r6.7<1>:ud    0x0:ud
// One pass: 128 keys, from base (r6.7).
LPass:
// The pass's first five key blocks (in L1 from the pull), then value blocks 0 and 1 (loads 0..3) and the ninth group's
// block 0 for sub < 2.
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:ud                      {A@1}
(W)     mov (1|M0)               r240.0<1>:ud  r7.2<0;1,0>:ud                      {A@1}
(W)     add (1|M0)               r242.0<1>:ud  r7.2<0;1,0>:ud    1280:uw
(W)     add (1|M0)               r243.0<1>:ud  r7.2<0;1,0>:ud    2560:uw
(W)     add (1|M0)               r244.0<1>:ud  r7.2<0;1,0>:ud    3840:uw
(W)     add (1|M0)               r245.0<1>:ud  r7.2<0;1,0>:ud    256:uw
(W)     send.ugm (1|M0)          r128     r240    null:0  a0.0        0x2280F500           {ExBSO,A@1,$0}
(W)     send.ugm (1|M0)          r136     r242    null:0  a0.0        0x2280F500           {ExBSO,A@1,$1}
(W)     send.ugm (1|M0)          r144     r243    null:0  a0.0        0x2280F500           {ExBSO,A@1,$2}
(W)     send.ugm (1|M0)          r152     r244    null:0  a0.0        0x2280F500           {ExBSO,A@1,$3}
(W)     send.ugm (1|M0)          r160     r245    null:0  a0.0        0x2280F500           {ExBSO,A@1,$4}
(W)     mov (1|M0)               r241.0<1>:ud  r7.3<0;1,0>:ud                      {A@1}
(W)     send.ugm (1|M0)          r176     r241    null:0  a0.0        0x2280F500           {ExBSO,A@1,$6}
(W)     add (1|M0)               r241.0<1>:ud  r7.3<0;1,0>:ud    1024:uw           {$6.src}
(W)     send.ugm (1|M0)          r184     r241    null:0  a0.0        0x2280F500           {ExBSO,A@1,$7}
(W)     add (1|M0)               r241.0<1>:ud  r7.3<0;1,0>:ud    2304:uw           {$7.src}
(W)     send.ugm (1|M0)          r192     r241    null:0  a0.0        0x2280F500           {ExBSO,A@1,$8}
(W)     add (1|M0)               r241.0<1>:ud  r7.3<0;1,0>:ud    3328:uw           {$8.src}
(W)     send.ugm (1|M0)          r200     r241    null:0  a0.0        0x2280F500           {ExBSO,A@1,$9}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r6.2<0;1,0>:ud    0x2:ud            {A@1}
(W&~f1.0) jmpi                               LNoNinthFirst
(W)     mov (1|M0)               r246.0<1>:ud  r11.0<0;1,0>:ud                     {A@1}
(W)     send.ugm (1|M0)          r168     r246    null:0  a0.0        0x2280F500           {ExBSO,A@1,$5}
LNoNinthFirst:
// Scores: key block b of group kb is 256 bytes at kb * 1280 + b * 256; five buffers, the next block sent as each is read.
// Each group's five dpasw form one chain under one token.
        sync.nop                             null                             {$0.dst}
        dpasw.8x8 (8|M0)         r40:f         null:f            r128:hf           r20.0:hf        {$10}
        sync.nop                             null                             {$10.src}
(W)     add (1|M0)               r240.0<1>:ud  r7.2<0;1,0>:ud    1536:uw           {$4.src}
(W)     send.ugm (1|M0)          r128     r240    null:0  a0.0        0x2280F500           {ExBSO,A@1,$0}
        sync.nop                             null                             {$1.dst}
        dpasw.8x8 (8|M0)         r48:f         null:f            r136:hf           r20.0:hf        {$11}
        sync.nop                             null                             {$11.src}
(W)     add (1|M0)               r240.0<1>:ud  r7.2<0;1,0>:ud    2816:uw           {$0.src}
(W)     send.ugm (1|M0)          r136     r240    null:0  a0.0        0x2280F500           {ExBSO,A@1,$1}
        sync.nop                             null                             {$2.dst}
        dpasw.8x8 (8|M0)         r56:f         null:f            r144:hf           r20.0:hf        {$12}
        sync.nop                             null                             {$12.src}
(W)     add (1|M0)               r240.0<1>:ud  r7.2<0;1,0>:ud    4096:uw           {$1.src}
(W)     send.ugm (1|M0)          r144     r240    null:0  a0.0        0x2280F500           {ExBSO,A@1,$2}
        sync.nop                             null                             {$3.dst}
        dpasw.8x8 (8|M0)         r64:f         null:f            r152:hf           r20.0:hf        {$13}
        sync.nop                             null                             {$13.src}
(W)     add (1|M0)               r240.0<1>:ud  r7.2<0;1,0>:ud    512:uw            {$2.src}
(W)     send.ugm (1|M0)          r152     r240    null:0  a0.0        0x2280F500           {ExBSO,A@1,$3}
        sync.nop                             null                             {$4.dst}
        dpasw.8x8 (8|M0)         r40:f         r40:f             r160:hf           r24.0:hf        {$10}
        sync.nop                             null                             {$10.src}
(W)     add (1|M0)               r240.0<1>:ud  r7.2<0;1,0>:ud    1792:uw           {$3.src}
(W)     send.ugm (1|M0)          r160     r240    null:0  a0.0        0x2280F500           {ExBSO,A@1,$4}
        sync.nop                             null                             {$0.dst}
        dpasw.8x8 (8|M0)         r48:f         r48:f             r128:hf           r24.0:hf        {$11}
        sync.nop                             null                             {$11.src}
(W)     add (1|M0)               r240.0<1>:ud  r7.2<0;1,0>:ud    3072:uw           {$4.src}
(W)     send.ugm (1|M0)          r128     r240    null:0  a0.0        0x2280F500           {ExBSO,A@1,$0}
        sync.nop                             null                             {$1.dst}
        dpasw.8x8 (8|M0)         r56:f         r56:f             r136:hf           r24.0:hf        {$12}
        sync.nop                             null                             {$12.src}
(W)     add (1|M0)               r240.0<1>:ud  r7.2<0;1,0>:ud    4352:uw           {$0.src}
(W)     send.ugm (1|M0)          r136     r240    null:0  a0.0        0x2280F500           {ExBSO,A@1,$1}
        sync.nop                             null                             {$2.dst}
        dpasw.8x8 (8|M0)         r64:f         r64:f             r144:hf           r24.0:hf        {$13}
        sync.nop                             null                             {$13.src}
(W)     add (1|M0)               r240.0<1>:ud  r7.2<0;1,0>:ud    768:uw            {$1.src}
(W)     send.ugm (1|M0)          r144     r240    null:0  a0.0        0x2280F500           {ExBSO,A@1,$2}
        sync.nop                             null                             {$3.dst}
        dpasw.8x8 (8|M0)         r40:f         r40:f             r152:hf           r28.0:hf        {$10}
        sync.nop                             null                             {$10.src}
(W)     add (1|M0)               r240.0<1>:ud  r7.2<0;1,0>:ud    2048:uw           {$2.src}
(W)     send.ugm (1|M0)          r152     r240    null:0  a0.0        0x2280F500           {ExBSO,A@1,$3}
        sync.nop                             null                             {$4.dst}
        dpasw.8x8 (8|M0)         r48:f         r48:f             r160:hf           r28.0:hf        {$11}
        sync.nop                             null                             {$11.src}
(W)     add (1|M0)               r240.0<1>:ud  r7.2<0;1,0>:ud    3328:uw           {$3.src}
(W)     send.ugm (1|M0)          r160     r240    null:0  a0.0        0x2280F500           {ExBSO,A@1,$4}
        sync.nop                             null                             {$0.dst}
        dpasw.8x8 (8|M0)         r56:f         r56:f             r128:hf           r28.0:hf        {$12}
        sync.nop                             null                             {$12.src}
(W)     add (1|M0)               r240.0<1>:ud  r7.2<0;1,0>:ud    4608:uw           {$4.src}
(W)     send.ugm (1|M0)          r128     r240    null:0  a0.0        0x2280F500           {ExBSO,A@1,$0}
        sync.nop                             null                             {$1.dst}
        dpasw.8x8 (8|M0)         r64:f         r64:f             r136:hf           r28.0:hf        {$13}
        sync.nop                             null                             {$13.src}
(W)     add (1|M0)               r240.0<1>:ud  r7.2<0;1,0>:ud    1024:uw           {$0.src}
(W)     send.ugm (1|M0)          r136     r240    null:0  a0.0        0x2280F500           {ExBSO,A@1,$1}
        sync.nop                             null                             {$2.dst}
        dpasw.8x8 (8|M0)         r40:f         r40:f             r144:hf           r32.0:hf        {$10}
        sync.nop                             null                             {$10.src}
(W)     add (1|M0)               r240.0<1>:ud  r7.2<0;1,0>:ud    2304:uw           {$1.src}
(W)     send.ugm (1|M0)          r144     r240    null:0  a0.0        0x2280F500           {ExBSO,A@1,$2}
        sync.nop                             null                             {$3.dst}
        dpasw.8x8 (8|M0)         r48:f         r48:f             r152:hf           r32.0:hf        {$11}
        sync.nop                             null                             {$11.src}
(W)     add (1|M0)               r240.0<1>:ud  r7.2<0;1,0>:ud    3584:uw           {$2.src}
(W)     send.ugm (1|M0)          r152     r240    null:0  a0.0        0x2280F500           {ExBSO,A@1,$3}
        sync.nop                             null                             {$4.dst}
        dpasw.8x8 (8|M0)         r56:f         r56:f             r160:hf           r32.0:hf        {$12}
        sync.nop                             null                             {$12.src}
(W)     add (1|M0)               r240.0<1>:ud  r7.2<0;1,0>:ud    4864:uw           {$3.src}
(W)     send.ugm (1|M0)          r160     r240    null:0  a0.0        0x2280F500           {ExBSO,A@1,$4}
        sync.nop                             null                             {$0.dst}
        dpasw.8x8 (8|M0)         r64:f         r64:f             r128:hf           r32.0:hf        {$13}
        sync.nop                             null                             {$1.dst}
        dpasw.8x8 (8|M0)         r40:f         r40:f             r136:hf           r36.0:hf        {$10}
        sync.nop                             null                             {$2.dst}
        dpasw.8x8 (8|M0)         r48:f         r48:f             r144:hf           r36.0:hf        {$11}
        sync.nop                             null                             {$3.dst}
        dpasw.8x8 (8|M0)         r56:f         r56:f             r152:hf           r36.0:hf        {$12}
        sync.nop                             null                             {$4.dst}
        dpasw.8x8 (8|M0)         r64:f         r64:f             r160:hf           r36.0:hf        {$13}
        sync.allwr                           ($10,$11,$12,$13)
// Pull the next pass's keys and values into L1, if there is one: one line a lane, split among the group's threads.
// The results are not used. The tokens are the key loads', free until the value loads take them.
(W)     add (1|M0)               r10.0<1>:ud   r6.7<0;1,0>:ud    128:uw            {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.0<0;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
(W&~f0.0) jmpi                               LNoNextKeys
(W)     add (1|M0)               r7.2<1>:ud    r7.2<0;1,0>:ud    20480:uw          {A@1}
(W)     add (1|M0)               r10.4<1>:ud   r7.3<0;1,0>:ud    18432:uw
(W)     add (1|M0)               r10.5<1>:ud   r11.0<0;1,0>:ud   18432:uw
        add (8|M0)               r248.0<1>:ud  r7.2<0;1,0>:ud    r14.0<1;1,0>:ud   {A@1}
        send.ugm (8|M0)          r108     r248    null:0  a0.0        0x22100500           {ExBSO,A@1,$0}
        add (8|M0)               r249.0<1>:ud  r248.0<1;1,0>:ud  512:uw            {A@1}
        send.ugm (8|M0)          r109     r249    null:0  a0.0        0x22100500           {ExBSO,A@1,$1}
        add (4|M0)               r254.0<1>:ud  r248.0<1;1,0>:ud  1024:uw           {A@1}
        add (4|M0)               r254.4<1>:ud  r10.5<0;1,0>:ud   r17.0<1;1,0>:ud
        send.ugm (8|M0)          r110     r254    null:0  a0.0        0x22100500           {ExBSO,A@1,$2}
        add (8|M0)               r252.0<1>:ud  r10.4<0;1,0>:ud   r16.0<1;1,0>:ud
        send.ugm (8|M0)          r111     r252    null:0  a0.0        0x22100500           {ExBSO,A@1,$3}
        add (8|M0)               r253.0<1>:ud  r252.0<1;1,0>:ud  2304:uw           {A@1}
        send.ugm (8|M0)          r112     r253    null:0  a0.0        0x22100500           {ExBSO,A@1,$4}
LNoNextKeys:
// Keys past the end score -inf (only in the last, partial pass).
(W)     cmp (8|M0)    (le)f0.0   null<1>:ud    r10.0<0;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
(W&f0.0) jmpi                                LScoresFull
(W)     shl (1|M0)               r10.1<1>:ud   r6.2<0;1,0>:ud    5:w               {A@1}
(W)     add (1|M0)               r10.1<1>:ud   r10.1<0;1,0>:ud   r6.7<0;1,0>:ud    {A@1}
(W)     add (8|M0)               r12.0<1>:ud   r10.1<0;1,0>:ud   r8.0<1;1,0>:ud    {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r12.0<1;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
        add (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   8:uw
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r12.0<1;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
        add (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   8:uw
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r12.0<1;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
        add (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   8:uw
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r12.0<1;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
(~f0.0) mov (8|M0)               r40.0<1>:f    -inf:f
(~f0.0) mov (8|M0)               r41.0<1>:f    -inf:f
(~f0.0) mov (8|M0)               r42.0<1>:f    -inf:f
(~f0.0) mov (8|M0)               r43.0<1>:f    -inf:f
(~f0.0) mov (8|M0)               r44.0<1>:f    -inf:f
(~f0.0) mov (8|M0)               r45.0<1>:f    -inf:f
(~f0.0) mov (8|M0)               r46.0<1>:f    -inf:f
(~f0.0) mov (8|M0)               r47.0<1>:f    -inf:f
(~f0.1) mov (8|M0)               r48.0<1>:f    -inf:f
(~f0.1) mov (8|M0)               r49.0<1>:f    -inf:f
(~f0.1) mov (8|M0)               r50.0<1>:f    -inf:f
(~f0.1) mov (8|M0)               r51.0<1>:f    -inf:f
(~f0.1) mov (8|M0)               r52.0<1>:f    -inf:f
(~f0.1) mov (8|M0)               r53.0<1>:f    -inf:f
(~f0.1) mov (8|M0)               r54.0<1>:f    -inf:f
(~f0.1) mov (8|M0)               r55.0<1>:f    -inf:f
(~f1.0) mov (8|M0)               r56.0<1>:f    -inf:f
(~f1.0) mov (8|M0)               r57.0<1>:f    -inf:f
(~f1.0) mov (8|M0)               r58.0<1>:f    -inf:f
(~f1.0) mov (8|M0)               r59.0<1>:f    -inf:f
(~f1.0) mov (8|M0)               r60.0<1>:f    -inf:f
(~f1.0) mov (8|M0)               r61.0<1>:f    -inf:f
(~f1.0) mov (8|M0)               r62.0<1>:f    -inf:f
(~f1.0) mov (8|M0)               r63.0<1>:f    -inf:f
(~f1.1) mov (8|M0)               r64.0<1>:f    -inf:f
(~f1.1) mov (8|M0)               r65.0<1>:f    -inf:f
(~f1.1) mov (8|M0)               r66.0<1>:f    -inf:f
(~f1.1) mov (8|M0)               r67.0<1>:f    -inf:f
(~f1.1) mov (8|M0)               r68.0<1>:f    -inf:f
(~f1.1) mov (8|M0)               r69.0<1>:f    -inf:f
(~f1.1) mov (8|M0)               r70.0<1>:f    -inf:f
(~f1.1) mov (8|M0)               r71.0<1>:f    -inf:f
LScoresFull:
// Row maxima over the thread's 32 keys: elementwise over the four key groups, then eight rows at once into r236, lane = row.
        sel (8|M0)    (ge)f0.0   r208.0<1>:f   r40.0<1;1,0>:f    r48.0<1;1,0>:f    {A@1}
        sel (8|M0)    (ge)f0.0   r209.0<1>:f   r41.0<1;1,0>:f    r49.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r210.0<1>:f   r42.0<1;1,0>:f    r50.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r211.0<1>:f   r43.0<1;1,0>:f    r51.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r212.0<1>:f   r44.0<1;1,0>:f    r52.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r213.0<1>:f   r45.0<1;1,0>:f    r53.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r214.0<1>:f   r46.0<1;1,0>:f    r54.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r215.0<1>:f   r47.0<1;1,0>:f    r55.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r216.0<1>:f   r56.0<1;1,0>:f    r64.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r217.0<1>:f   r57.0<1;1,0>:f    r65.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r218.0<1>:f   r58.0<1;1,0>:f    r66.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r219.0<1>:f   r59.0<1;1,0>:f    r67.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r220.0<1>:f   r60.0<1;1,0>:f    r68.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r221.0<1>:f   r61.0<1;1,0>:f    r69.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r222.0<1>:f   r62.0<1;1,0>:f    r70.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r223.0<1>:f   r63.0<1;1,0>:f    r71.0<1;1,0>:f
        sel (8|M0)    (ge)f0.0   r208.0<1>:f   r208.0<1;1,0>:f   r216.0<1;1,0>:f   {F@7}
        sel (8|M0)    (ge)f0.0   r209.0<1>:f   r209.0<1;1,0>:f   r217.0<1;1,0>:f   {F@7}
        sel (8|M0)    (ge)f0.0   r210.0<1>:f   r210.0<1;1,0>:f   r218.0<1;1,0>:f   {F@7}
        sel (8|M0)    (ge)f0.0   r211.0<1>:f   r211.0<1;1,0>:f   r219.0<1;1,0>:f   {F@7}
        sel (8|M0)    (ge)f0.0   r212.0<1>:f   r212.0<1;1,0>:f   r220.0<1;1,0>:f   {F@7}
        sel (8|M0)    (ge)f0.0   r213.0<1>:f   r213.0<1;1,0>:f   r221.0<1;1,0>:f   {F@7}
        sel (8|M0)    (ge)f0.0   r214.0<1>:f   r214.0<1;1,0>:f   r222.0<1;1,0>:f   {F@7}
        sel (8|M0)    (ge)f0.0   r215.0<1>:f   r215.0<1;1,0>:f   r223.0<1;1,0>:f   {F@7}
(W)     mov (4|M0)               r224.0<1>:ud  r208.0<1;1,0>:ud                    {F@7}
(W)     mov (4|M0)               r224.4<1>:ud  r209.0<1;1,0>:ud                    {F@7}
(W)     mov (4|M0)               r225.0<1>:ud  r208.4<1;1,0>:ud
(W)     mov (4|M0)               r225.4<1>:ud  r209.4<1;1,0>:ud
(W)     mov (4|M0)               r226.0<1>:ud  r210.0<1;1,0>:ud                    {F@5}
(W)     mov (4|M0)               r226.4<1>:ud  r211.0<1;1,0>:ud                    {F@4}
(W)     mov (4|M0)               r227.0<1>:ud  r210.4<1;1,0>:ud
(W)     mov (4|M0)               r227.4<1>:ud  r211.4<1;1,0>:ud
(W)     mov (4|M0)               r228.0<1>:ud  r212.0<1;1,0>:ud                    {F@3}
(W)     mov (4|M0)               r228.4<1>:ud  r213.0<1;1,0>:ud                    {F@2}
(W)     mov (4|M0)               r229.0<1>:ud  r212.4<1;1,0>:ud
(W)     mov (4|M0)               r229.4<1>:ud  r213.4<1;1,0>:ud
(W)     mov (4|M0)               r230.0<1>:ud  r214.0<1;1,0>:ud                    {F@1}
(W)     mov (4|M0)               r230.4<1>:ud  r215.0<1;1,0>:ud                    {F@1}
(W)     mov (4|M0)               r231.0<1>:ud  r214.4<1;1,0>:ud
(W)     mov (4|M0)               r231.4<1>:ud  r215.4<1;1,0>:ud
        sel (8|M0)    (ge)f0.0   r216.0<1>:f   r224.0<1;1,0>:f   r225.0<1;1,0>:f   {I@7}
        sel (8|M0)    (ge)f0.0   r217.0<1>:f   r226.0<1;1,0>:f   r227.0<1;1,0>:f   {I@7}
        sel (8|M0)    (ge)f0.0   r218.0<1>:f   r228.0<1;1,0>:f   r229.0<1;1,0>:f   {I@4}
        sel (8|M0)    (ge)f0.0   r219.0<1>:f   r230.0<1;1,0>:f   r231.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r224.0<1>:ud  r216.0<1;1,0>:ud                    {F@4}
(W)     mov (2|M0)               r224.2<1>:ud  r216.4<1;1,0>:ud
(W)     mov (2|M0)               r224.4<1>:ud  r217.0<1;1,0>:ud                    {F@3}
(W)     mov (2|M0)               r224.6<1>:ud  r217.4<1;1,0>:ud
(W)     mov (2|M0)               r225.0<1>:ud  r216.2<1;1,0>:ud
(W)     mov (2|M0)               r225.2<1>:ud  r216.6<1;1,0>:ud
(W)     mov (2|M0)               r225.4<1>:ud  r217.2<1;1,0>:ud
(W)     mov (2|M0)               r225.6<1>:ud  r217.6<1;1,0>:ud
(W)     mov (2|M0)               r226.0<1>:ud  r218.0<1;1,0>:ud                    {F@2}
(W)     mov (2|M0)               r226.2<1>:ud  r218.4<1;1,0>:ud
(W)     mov (2|M0)               r226.4<1>:ud  r219.0<1;1,0>:ud                    {F@1}
(W)     mov (2|M0)               r226.6<1>:ud  r219.4<1;1,0>:ud
(W)     mov (2|M0)               r227.0<1>:ud  r218.2<1;1,0>:ud
(W)     mov (2|M0)               r227.2<1>:ud  r218.6<1;1,0>:ud
(W)     mov (2|M0)               r227.4<1>:ud  r219.2<1;1,0>:ud
(W)     mov (2|M0)               r227.6<1>:ud  r219.6<1;1,0>:ud
        sel (8|M0)    (ge)f0.0   r216.0<1>:f   r224.0<1;1,0>:f   r225.0<1;1,0>:f   {I@7}
        sel (8|M0)    (ge)f0.0   r217.0<1>:f   r226.0<1;1,0>:f   r227.0<1;1,0>:f   {I@1}
(W)     mov (4|M0)               r224.0<1>:ud  r216.0<2;1,0>:ud                    {F@2}
(W)     mov (4|M0)               r224.4<1>:ud  r217.0<2;1,0>:ud                    {F@1}
(W)     mov (4|M0)               r225.0<1>:ud  r216.1<2;1,0>:ud
(W)     mov (4|M0)               r225.4<1>:ud  r217.1<2;1,0>:ud
        sel (8|M0)    (ge)f0.0   r236.0<1>:f   r224.0<1;1,0>:f   r225.0<1;1,0>:f   {I@1}
(W)     mov (1|M0)               r242.0<1>:ud  r11.4<0;1,0>:ud                     {A@1}
(W)     send.slm (1|M0)          null     r242    r236:2  0x0            0x0200D504           {A@1,$14} // store.slm.d32x16t
        sync.allrd                           ($14)
(W)     send.slm (1|M0)          r250     r0      null:0  0x0            0x0210001F           {$15} // fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r250.0<1;1,0>:ud                    {$15.dst}
(W)     send.gtwy (1|M0)         null     r9      null:0  0x0            0x02000004           {A@1,$15} // signal barrier
(W)     sync.bar                             null
// The four threads' maxima (r208 + 2sub), then maxima = max(maxima, them) and factor = exp2((old - new) * c1).
(W)     mov (1|M0)               r242.0<1>:ud  r11.1<0;1,0>:ud                     {A@1}
(W)     send.slm (1|M0)          r208     r242    null:0  0x0            0x0280F500           {A@1,$14} // load.slm.d32x64t
        sync.nop                             null                             {$14.dst}
        sel (8|M0)    (ge)f0.0   r236.0<1>:f   r232.0<1;1,0>:f   r208.0<1;1,0>:f   {A@1}
        sel (8|M0)    (ge)f0.0   r236.0<1>:f   r236.0<1;1,0>:f   r210.0<1;1,0>:f   {F@1}
        sel (8|M0)    (ge)f0.0   r236.0<1>:f   r236.0<1;1,0>:f   r212.0<1;1,0>:f   {F@1}
        sel (8|M0)    (ge)f0.0   r236.0<1>:f   r236.0<1;1,0>:f   r214.0<1;1,0>:f   {F@1}
        add (8|M0)               r233.0<1>:f   r232.0<1;1,0>:f   -r236.0<1;1,0>:f  {F@1}
        mul (8|M0)               r233.0<1>:f   r7.1<0;1,0>:f     r233.0<1;1,0>:f   {F@1}
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r233.0<1>:f   r233.0<1;1,0>:f                     {$10}
        mov (8|M0)               r232.0<1>:f   r236.0<1;1,0>:f
(W)     cmp (8|M0)    (eq)f0.0   null<1>:ud    r6.7<0;1,0>:ud    0x0:ud            {A@1}
        sync.nop                             null                             {$10.dst}
(f0.0)  mov (8|M0)               r233.0<1>:f   0.0:f
// accum *= factor; r237 = the factors of the thread's own four rows, for channels 64..71.
(W)     cmp (8|M0)    (eq)f0.1   null<1>:ud    r6.4<0;1,0>:ud    0x0:ud            {A@1}
(W)     mov (4|M0)               r237.0<1>:ud  r233.0<1;1,0>:ud                    {A@1}
(~f0.1) mov (4|M0)               r237.0<1>:ud  r233.4<1;1,0>:ud                    {A@1}
        mul (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r233.0<0;1,0>:f   {A@1}
        mul (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    r233.1<0;1,0>:f
        mul (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r233.2<0;1,0>:f
        mul (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    r233.3<0;1,0>:f
        mul (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r233.4<0;1,0>:f
        mul (8|M0)               r93.0<1>:f    r93.0<1;1,0>:f    r233.5<0;1,0>:f
        mul (8|M0)               r94.0<1>:f    r94.0<1;1,0>:f    r233.6<0;1,0>:f
        mul (8|M0)               r95.0<1>:f    r95.0<1;1,0>:f    r233.7<0;1,0>:f
        mul (8|M0)               r96.0<1>:f    r96.0<1;1,0>:f    r233.0<0;1,0>:f
        mul (8|M0)               r97.0<1>:f    r97.0<1;1,0>:f    r233.1<0;1,0>:f
        mul (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    r233.2<0;1,0>:f
        mul (8|M0)               r99.0<1>:f    r99.0<1;1,0>:f    r233.3<0;1,0>:f
        mul (8|M0)               r100.0<1>:f   r100.0<1;1,0>:f   r233.4<0;1,0>:f
        mul (8|M0)               r101.0<1>:f   r101.0<1;1,0>:f   r233.5<0;1,0>:f
        mul (8|M0)               r102.0<1>:f   r102.0<1;1,0>:f   r233.6<0;1,0>:f
        mul (8|M0)               r103.0<1>:f   r103.0<1;1,0>:f   r233.7<0;1,0>:f
        mul (8|M0)               r104.0<1>:f   r104.0<1;1,0>:f   r237.0<0;1,0>:f
        mul (8|M0)               r105.0<1>:f   r105.0<1;1,0>:f   r237.1<0;1,0>:f
        mul (8|M0)               r106.0<1>:f   r106.0<1;1,0>:f   r237.2<0;1,0>:f
        mul (8|M0)               r107.0<1>:f   r107.0<1;1,0>:f   r237.3<0;1,0>:f
// score = exp2((score - maximum) * inv * 1.442695), eight rows of a key group at a time.
        add (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    -r232.0<0;1,0>:f  {A@1}
        add (8|M0)               r41.0<1>:f    r41.0<1;1,0>:f    -r232.1<0;1,0>:f
        add (8|M0)               r42.0<1>:f    r42.0<1;1,0>:f    -r232.2<0;1,0>:f
        add (8|M0)               r43.0<1>:f    r43.0<1;1,0>:f    -r232.3<0;1,0>:f
        add (8|M0)               r44.0<1>:f    r44.0<1;1,0>:f    -r232.4<0;1,0>:f
        add (8|M0)               r45.0<1>:f    r45.0<1;1,0>:f    -r232.5<0;1,0>:f
        add (8|M0)               r46.0<1>:f    r46.0<1;1,0>:f    -r232.6<0;1,0>:f
        add (8|M0)               r47.0<1>:f    r47.0<1;1,0>:f    -r232.7<0;1,0>:f
        mul (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r41.0<1>:f    r41.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r42.0<1>:f    r42.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r43.0<1>:f    r43.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r44.0<1>:f    r44.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r45.0<1>:f    r45.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r46.0<1>:f    r46.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r47.0<1>:f    r47.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r41.0<1>:f    r41.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r42.0<1>:f    r42.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r43.0<1>:f    r43.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r44.0<1>:f    r44.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r45.0<1>:f    r45.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r46.0<1>:f    r46.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r47.0<1>:f    r47.0<1;1,0>:f    1.442695e+00:f    {F@7}
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r40.0<1>:f    r40.0<1;1,0>:f                      {$10}
        math.exp (8|M0)          r41.0<1>:f    r41.0<1;1,0>:f                      {$11}
        math.exp (8|M0)          r42.0<1>:f    r42.0<1;1,0>:f                      {$12}
        math.exp (8|M0)          r43.0<1>:f    r43.0<1;1,0>:f                      {$13}
        math.exp (8|M0)          r44.0<1>:f    r44.0<1;1,0>:f                      {$14}
        math.exp (8|M0)          r45.0<1>:f    r45.0<1;1,0>:f                      {$15}
        math.exp (8|M0)          r46.0<1>:f    r46.0<1;1,0>:f                      {$10}
        math.exp (8|M0)          r47.0<1>:f    r47.0<1;1,0>:f                      {$11}
        add (8|M0)               r48.0<1>:f    r48.0<1;1,0>:f    -r232.0<0;1,0>:f
        add (8|M0)               r49.0<1>:f    r49.0<1;1,0>:f    -r232.1<0;1,0>:f
        add (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    -r232.2<0;1,0>:f
        add (8|M0)               r51.0<1>:f    r51.0<1;1,0>:f    -r232.3<0;1,0>:f
        add (8|M0)               r52.0<1>:f    r52.0<1;1,0>:f    -r232.4<0;1,0>:f
        add (8|M0)               r53.0<1>:f    r53.0<1;1,0>:f    -r232.5<0;1,0>:f
        add (8|M0)               r54.0<1>:f    r54.0<1;1,0>:f    -r232.6<0;1,0>:f
        add (8|M0)               r55.0<1>:f    r55.0<1;1,0>:f    -r232.7<0;1,0>:f
        mul (8|M0)               r48.0<1>:f    r48.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r49.0<1>:f    r49.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r51.0<1>:f    r51.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r52.0<1>:f    r52.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r53.0<1>:f    r53.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r54.0<1>:f    r54.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r55.0<1>:f    r55.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r48.0<1>:f    r48.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r49.0<1>:f    r49.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r51.0<1>:f    r51.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r52.0<1>:f    r52.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r53.0<1>:f    r53.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r54.0<1>:f    r54.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r55.0<1>:f    r55.0<1;1,0>:f    1.442695e+00:f    {F@7}
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r48.0<1>:f    r48.0<1;1,0>:f                      {$12}
        math.exp (8|M0)          r49.0<1>:f    r49.0<1;1,0>:f                      {$13}
        math.exp (8|M0)          r50.0<1>:f    r50.0<1;1,0>:f                      {$14}
        math.exp (8|M0)          r51.0<1>:f    r51.0<1;1,0>:f                      {$15}
        math.exp (8|M0)          r52.0<1>:f    r52.0<1;1,0>:f                      {$10}
        math.exp (8|M0)          r53.0<1>:f    r53.0<1;1,0>:f                      {$11}
        math.exp (8|M0)          r54.0<1>:f    r54.0<1;1,0>:f                      {$12}
        math.exp (8|M0)          r55.0<1>:f    r55.0<1;1,0>:f                      {$13}
        add (8|M0)               r56.0<1>:f    r56.0<1;1,0>:f    -r232.0<0;1,0>:f
        add (8|M0)               r57.0<1>:f    r57.0<1;1,0>:f    -r232.1<0;1,0>:f
        add (8|M0)               r58.0<1>:f    r58.0<1;1,0>:f    -r232.2<0;1,0>:f
        add (8|M0)               r59.0<1>:f    r59.0<1;1,0>:f    -r232.3<0;1,0>:f
        add (8|M0)               r60.0<1>:f    r60.0<1;1,0>:f    -r232.4<0;1,0>:f
        add (8|M0)               r61.0<1>:f    r61.0<1;1,0>:f    -r232.5<0;1,0>:f
        add (8|M0)               r62.0<1>:f    r62.0<1;1,0>:f    -r232.6<0;1,0>:f
        add (8|M0)               r63.0<1>:f    r63.0<1;1,0>:f    -r232.7<0;1,0>:f
        mul (8|M0)               r56.0<1>:f    r56.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r57.0<1>:f    r57.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r58.0<1>:f    r58.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r59.0<1>:f    r59.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r60.0<1>:f    r60.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r61.0<1>:f    r61.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r62.0<1>:f    r62.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r63.0<1>:f    r63.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r56.0<1>:f    r56.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r57.0<1>:f    r57.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r58.0<1>:f    r58.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r59.0<1>:f    r59.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r60.0<1>:f    r60.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r61.0<1>:f    r61.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r62.0<1>:f    r62.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r63.0<1>:f    r63.0<1;1,0>:f    1.442695e+00:f    {F@7}
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r56.0<1>:f    r56.0<1;1,0>:f                      {$14}
        math.exp (8|M0)          r57.0<1>:f    r57.0<1;1,0>:f                      {$15}
        math.exp (8|M0)          r58.0<1>:f    r58.0<1;1,0>:f                      {$10}
        math.exp (8|M0)          r59.0<1>:f    r59.0<1;1,0>:f                      {$11}
        math.exp (8|M0)          r60.0<1>:f    r60.0<1;1,0>:f                      {$12}
        math.exp (8|M0)          r61.0<1>:f    r61.0<1;1,0>:f                      {$13}
        math.exp (8|M0)          r62.0<1>:f    r62.0<1;1,0>:f                      {$14}
        math.exp (8|M0)          r63.0<1>:f    r63.0<1;1,0>:f                      {$15}
        add (8|M0)               r64.0<1>:f    r64.0<1;1,0>:f    -r232.0<0;1,0>:f
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    -r232.1<0;1,0>:f
        add (8|M0)               r66.0<1>:f    r66.0<1;1,0>:f    -r232.2<0;1,0>:f
        add (8|M0)               r67.0<1>:f    r67.0<1;1,0>:f    -r232.3<0;1,0>:f
        add (8|M0)               r68.0<1>:f    r68.0<1;1,0>:f    -r232.4<0;1,0>:f
        add (8|M0)               r69.0<1>:f    r69.0<1;1,0>:f    -r232.5<0;1,0>:f
        add (8|M0)               r70.0<1>:f    r70.0<1;1,0>:f    -r232.6<0;1,0>:f
        add (8|M0)               r71.0<1>:f    r71.0<1;1,0>:f    -r232.7<0;1,0>:f
        mul (8|M0)               r64.0<1>:f    r64.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r66.0<1>:f    r66.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r67.0<1>:f    r67.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r68.0<1>:f    r68.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r69.0<1>:f    r69.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r70.0<1>:f    r70.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r71.0<1>:f    r71.0<1;1,0>:f    r7.0<0;1,0>:f     {F@7}
        mul (8|M0)               r64.0<1>:f    r64.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r66.0<1>:f    r66.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r67.0<1>:f    r67.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r68.0<1>:f    r68.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r69.0<1>:f    r69.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r70.0<1>:f    r70.0<1;1,0>:f    1.442695e+00:f    {F@7}
        mul (8|M0)               r71.0<1>:f    r71.0<1;1,0>:f    1.442695e+00:f    {F@7}
        sync.nop                             null                             {F@1}
        math.exp (8|M0)          r64.0<1>:f    r64.0<1;1,0>:f                      {$10}
        math.exp (8|M0)          r65.0<1>:f    r65.0<1;1,0>:f                      {$11}
        math.exp (8|M0)          r66.0<1>:f    r66.0<1;1,0>:f                      {$12}
        math.exp (8|M0)          r67.0<1>:f    r67.0<1;1,0>:f                      {$13}
        math.exp (8|M0)          r68.0<1>:f    r68.0<1;1,0>:f                      {$14}
        math.exp (8|M0)          r69.0<1>:f    r69.0<1;1,0>:f                      {$15}
        math.exp (8|M0)          r70.0<1>:f    r70.0<1;1,0>:f                      {$10}
        math.exp (8|M0)          r71.0<1>:f    r71.0<1;1,0>:f                      {$11}
        sync.allwr                           ($10,$11,$12,$13,$14,$15)
// Weights of keys past the end are zero.
(W)     cmp (8|M0)    (le)f0.0   null<1>:ud    r10.0<0;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
(W&f0.0) jmpi                                LExpFull
(W)     shl (1|M0)               r10.1<1>:ud   r6.2<0;1,0>:ud    5:w               {A@1}
(W)     add (1|M0)               r10.1<1>:ud   r10.1<0;1,0>:ud   r6.7<0;1,0>:ud    {A@1}
(W)     add (8|M0)               r12.0<1>:ud   r10.1<0;1,0>:ud   r8.0<1;1,0>:ud    {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r12.0<1;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
        add (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   8:uw
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r12.0<1;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
        add (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   8:uw
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r12.0<1;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
        add (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   8:uw
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r12.0<1;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
(~f0.0) mov (8|M0)               r40.0<1>:f    0.0:f
(~f0.0) mov (8|M0)               r41.0<1>:f    0.0:f
(~f0.0) mov (8|M0)               r42.0<1>:f    0.0:f
(~f0.0) mov (8|M0)               r43.0<1>:f    0.0:f
(~f0.0) mov (8|M0)               r44.0<1>:f    0.0:f
(~f0.0) mov (8|M0)               r45.0<1>:f    0.0:f
(~f0.0) mov (8|M0)               r46.0<1>:f    0.0:f
(~f0.0) mov (8|M0)               r47.0<1>:f    0.0:f
(~f0.1) mov (8|M0)               r48.0<1>:f    0.0:f
(~f0.1) mov (8|M0)               r49.0<1>:f    0.0:f
(~f0.1) mov (8|M0)               r50.0<1>:f    0.0:f
(~f0.1) mov (8|M0)               r51.0<1>:f    0.0:f
(~f0.1) mov (8|M0)               r52.0<1>:f    0.0:f
(~f0.1) mov (8|M0)               r53.0<1>:f    0.0:f
(~f0.1) mov (8|M0)               r54.0<1>:f    0.0:f
(~f0.1) mov (8|M0)               r55.0<1>:f    0.0:f
(~f1.0) mov (8|M0)               r56.0<1>:f    0.0:f
(~f1.0) mov (8|M0)               r57.0<1>:f    0.0:f
(~f1.0) mov (8|M0)               r58.0<1>:f    0.0:f
(~f1.0) mov (8|M0)               r59.0<1>:f    0.0:f
(~f1.0) mov (8|M0)               r60.0<1>:f    0.0:f
(~f1.0) mov (8|M0)               r61.0<1>:f    0.0:f
(~f1.0) mov (8|M0)               r62.0<1>:f    0.0:f
(~f1.0) mov (8|M0)               r63.0<1>:f    0.0:f
(~f1.1) mov (8|M0)               r64.0<1>:f    0.0:f
(~f1.1) mov (8|M0)               r65.0<1>:f    0.0:f
(~f1.1) mov (8|M0)               r66.0<1>:f    0.0:f
(~f1.1) mov (8|M0)               r67.0<1>:f    0.0:f
(~f1.1) mov (8|M0)               r68.0<1>:f    0.0:f
(~f1.1) mov (8|M0)               r69.0<1>:f    0.0:f
(~f1.1) mov (8|M0)               r70.0<1>:f    0.0:f
(~f1.1) mov (8|M0)               r71.0<1>:f    0.0:f
LExpFull:
// Row sums over keys 32sub + 16j .. + 15, added in key order: r216 lane t is row t of part 2sub, r217 of 2sub + 1.
// Key group kb (registers r40 + 8kb + t, lane = key) is transposed into eight vectors with lane = row: first r40.0<8;4,1>
// pairs the rows' halves, then <4;1,0> takes every fourth dword. Groups 0 and 2 go through r72..r87, then 1 and 3; the other
// half of each set through r208..r215 and r218..r225.
(W)     mov (8|M0)               r72.0<1>:ud   r40.0<8;4,1>:ud                     {A@1}
(W)     mov (8|M0)               r73.0<1>:ud   r42.0<8;4,1>:ud
(W)     mov (8|M0)               r74.0<1>:ud   r44.0<8;4,1>:ud
(W)     mov (8|M0)               r75.0<1>:ud   r46.0<8;4,1>:ud
(W)     mov (8|M0)               r76.0<1>:ud   r40.4<8;4,1>:ud
(W)     mov (8|M0)               r77.0<1>:ud   r42.4<8;4,1>:ud
(W)     mov (8|M0)               r78.0<1>:ud   r44.4<8;4,1>:ud
(W)     mov (8|M0)               r79.0<1>:ud   r46.4<8;4,1>:ud
(W)     mov (8|M0)               r208.0<1>:ud  r56.0<8;4,1>:ud
(W)     mov (8|M0)               r209.0<1>:ud  r58.0<8;4,1>:ud
(W)     mov (8|M0)               r210.0<1>:ud  r60.0<8;4,1>:ud
(W)     mov (8|M0)               r211.0<1>:ud  r62.0<8;4,1>:ud
(W)     mov (8|M0)               r212.0<1>:ud  r56.4<8;4,1>:ud
(W)     mov (8|M0)               r213.0<1>:ud  r58.4<8;4,1>:ud
(W)     mov (8|M0)               r214.0<1>:ud  r60.4<8;4,1>:ud
(W)     mov (8|M0)               r215.0<1>:ud  r62.4<8;4,1>:ud
(W)     mov (4|M0)               r80.0<1>:ud   r72.0<4;1,0>:ud                     {A@1}
(W)     mov (4|M0)               r80.4<1>:ud   r74.0<4;1,0>:ud
(W)     mov (4|M0)               r81.0<1>:ud   r72.1<4;1,0>:ud
(W)     mov (4|M0)               r81.4<1>:ud   r74.1<4;1,0>:ud
(W)     mov (4|M0)               r82.0<1>:ud   r72.2<4;1,0>:ud
(W)     mov (4|M0)               r82.4<1>:ud   r74.2<4;1,0>:ud
(W)     mov (4|M0)               r83.0<1>:ud   r72.3<4;1,0>:ud
(W)     mov (4|M0)               r83.4<1>:ud   r74.3<4;1,0>:ud
(W)     mov (4|M0)               r84.0<1>:ud   r76.0<4;1,0>:ud
(W)     mov (4|M0)               r84.4<1>:ud   r78.0<4;1,0>:ud
(W)     mov (4|M0)               r85.0<1>:ud   r76.1<4;1,0>:ud
(W)     mov (4|M0)               r85.4<1>:ud   r78.1<4;1,0>:ud
(W)     mov (4|M0)               r86.0<1>:ud   r76.2<4;1,0>:ud
(W)     mov (4|M0)               r86.4<1>:ud   r78.2<4;1,0>:ud
(W)     mov (4|M0)               r87.0<1>:ud   r76.3<4;1,0>:ud
(W)     mov (4|M0)               r87.4<1>:ud   r78.3<4;1,0>:ud
(W)     mov (4|M0)               r218.0<1>:ud  r208.0<4;1,0>:ud
(W)     mov (4|M0)               r218.4<1>:ud  r210.0<4;1,0>:ud
(W)     mov (4|M0)               r219.0<1>:ud  r208.1<4;1,0>:ud
(W)     mov (4|M0)               r219.4<1>:ud  r210.1<4;1,0>:ud
(W)     mov (4|M0)               r220.0<1>:ud  r208.2<4;1,0>:ud
(W)     mov (4|M0)               r220.4<1>:ud  r210.2<4;1,0>:ud
(W)     mov (4|M0)               r221.0<1>:ud  r208.3<4;1,0>:ud
(W)     mov (4|M0)               r221.4<1>:ud  r210.3<4;1,0>:ud
(W)     mov (4|M0)               r222.0<1>:ud  r212.0<4;1,0>:ud
(W)     mov (4|M0)               r222.4<1>:ud  r214.0<4;1,0>:ud
(W)     mov (4|M0)               r223.0<1>:ud  r212.1<4;1,0>:ud
(W)     mov (4|M0)               r223.4<1>:ud  r214.1<4;1,0>:ud
(W)     mov (4|M0)               r224.0<1>:ud  r212.2<4;1,0>:ud
(W)     mov (4|M0)               r224.4<1>:ud  r214.2<4;1,0>:ud
(W)     mov (4|M0)               r225.0<1>:ud  r212.3<4;1,0>:ud
(W)     mov (4|M0)               r225.4<1>:ud  r214.3<4;1,0>:ud
        mov (8|M0)               r216.0<1>:f   r80.0<1;1,0>:f                      {A@1}
        mov (8|M0)               r217.0<1>:f   r218.0<1;1,0>:f
        add (8|M0)               r216.0<1>:f   r216.0<1;1,0>:f   r81.0<1;1,0>:f    {F@2}
        add (8|M0)               r217.0<1>:f   r217.0<1;1,0>:f   r219.0<1;1,0>:f   {F@2}
        add (8|M0)               r216.0<1>:f   r216.0<1;1,0>:f   r82.0<1;1,0>:f    {F@2}
        add (8|M0)               r217.0<1>:f   r217.0<1;1,0>:f   r220.0<1;1,0>:f   {F@2}
        add (8|M0)               r216.0<1>:f   r216.0<1;1,0>:f   r83.0<1;1,0>:f    {F@2}
        add (8|M0)               r217.0<1>:f   r217.0<1;1,0>:f   r221.0<1;1,0>:f   {F@2}
        add (8|M0)               r216.0<1>:f   r216.0<1;1,0>:f   r84.0<1;1,0>:f    {F@2}
        add (8|M0)               r217.0<1>:f   r217.0<1;1,0>:f   r222.0<1;1,0>:f   {F@2}
        add (8|M0)               r216.0<1>:f   r216.0<1;1,0>:f   r85.0<1;1,0>:f    {F@2}
        add (8|M0)               r217.0<1>:f   r217.0<1;1,0>:f   r223.0<1;1,0>:f   {F@2}
        add (8|M0)               r216.0<1>:f   r216.0<1;1,0>:f   r86.0<1;1,0>:f    {F@2}
        add (8|M0)               r217.0<1>:f   r217.0<1;1,0>:f   r224.0<1;1,0>:f   {F@2}
        add (8|M0)               r216.0<1>:f   r216.0<1;1,0>:f   r87.0<1;1,0>:f    {F@2}
        add (8|M0)               r217.0<1>:f   r217.0<1;1,0>:f   r225.0<1;1,0>:f   {F@2}
(W)     mov (8|M0)               r72.0<1>:ud   r48.0<8;4,1>:ud                     {A@1}
(W)     mov (8|M0)               r73.0<1>:ud   r50.0<8;4,1>:ud
(W)     mov (8|M0)               r74.0<1>:ud   r52.0<8;4,1>:ud
(W)     mov (8|M0)               r75.0<1>:ud   r54.0<8;4,1>:ud
(W)     mov (8|M0)               r76.0<1>:ud   r48.4<8;4,1>:ud
(W)     mov (8|M0)               r77.0<1>:ud   r50.4<8;4,1>:ud
(W)     mov (8|M0)               r78.0<1>:ud   r52.4<8;4,1>:ud
(W)     mov (8|M0)               r79.0<1>:ud   r54.4<8;4,1>:ud
(W)     mov (8|M0)               r208.0<1>:ud  r64.0<8;4,1>:ud
(W)     mov (8|M0)               r209.0<1>:ud  r66.0<8;4,1>:ud
(W)     mov (8|M0)               r210.0<1>:ud  r68.0<8;4,1>:ud
(W)     mov (8|M0)               r211.0<1>:ud  r70.0<8;4,1>:ud
(W)     mov (8|M0)               r212.0<1>:ud  r64.4<8;4,1>:ud
(W)     mov (8|M0)               r213.0<1>:ud  r66.4<8;4,1>:ud
(W)     mov (8|M0)               r214.0<1>:ud  r68.4<8;4,1>:ud
(W)     mov (8|M0)               r215.0<1>:ud  r70.4<8;4,1>:ud
(W)     mov (4|M0)               r80.0<1>:ud   r72.0<4;1,0>:ud                     {A@1}
(W)     mov (4|M0)               r80.4<1>:ud   r74.0<4;1,0>:ud
(W)     mov (4|M0)               r81.0<1>:ud   r72.1<4;1,0>:ud
(W)     mov (4|M0)               r81.4<1>:ud   r74.1<4;1,0>:ud
(W)     mov (4|M0)               r82.0<1>:ud   r72.2<4;1,0>:ud
(W)     mov (4|M0)               r82.4<1>:ud   r74.2<4;1,0>:ud
(W)     mov (4|M0)               r83.0<1>:ud   r72.3<4;1,0>:ud
(W)     mov (4|M0)               r83.4<1>:ud   r74.3<4;1,0>:ud
(W)     mov (4|M0)               r84.0<1>:ud   r76.0<4;1,0>:ud
(W)     mov (4|M0)               r84.4<1>:ud   r78.0<4;1,0>:ud
(W)     mov (4|M0)               r85.0<1>:ud   r76.1<4;1,0>:ud
(W)     mov (4|M0)               r85.4<1>:ud   r78.1<4;1,0>:ud
(W)     mov (4|M0)               r86.0<1>:ud   r76.2<4;1,0>:ud
(W)     mov (4|M0)               r86.4<1>:ud   r78.2<4;1,0>:ud
(W)     mov (4|M0)               r87.0<1>:ud   r76.3<4;1,0>:ud
(W)     mov (4|M0)               r87.4<1>:ud   r78.3<4;1,0>:ud
(W)     mov (4|M0)               r218.0<1>:ud  r208.0<4;1,0>:ud
(W)     mov (4|M0)               r218.4<1>:ud  r210.0<4;1,0>:ud
(W)     mov (4|M0)               r219.0<1>:ud  r208.1<4;1,0>:ud
(W)     mov (4|M0)               r219.4<1>:ud  r210.1<4;1,0>:ud
(W)     mov (4|M0)               r220.0<1>:ud  r208.2<4;1,0>:ud
(W)     mov (4|M0)               r220.4<1>:ud  r210.2<4;1,0>:ud
(W)     mov (4|M0)               r221.0<1>:ud  r208.3<4;1,0>:ud
(W)     mov (4|M0)               r221.4<1>:ud  r210.3<4;1,0>:ud
(W)     mov (4|M0)               r222.0<1>:ud  r212.0<4;1,0>:ud
(W)     mov (4|M0)               r222.4<1>:ud  r214.0<4;1,0>:ud
(W)     mov (4|M0)               r223.0<1>:ud  r212.1<4;1,0>:ud
(W)     mov (4|M0)               r223.4<1>:ud  r214.1<4;1,0>:ud
(W)     mov (4|M0)               r224.0<1>:ud  r212.2<4;1,0>:ud
(W)     mov (4|M0)               r224.4<1>:ud  r214.2<4;1,0>:ud
(W)     mov (4|M0)               r225.0<1>:ud  r212.3<4;1,0>:ud
(W)     mov (4|M0)               r225.4<1>:ud  r214.3<4;1,0>:ud
        add (8|M0)               r216.0<1>:f   r216.0<1;1,0>:f   r80.0<1;1,0>:f    {A@1}
        add (8|M0)               r217.0<1>:f   r217.0<1;1,0>:f   r218.0<1;1,0>:f
        add (8|M0)               r216.0<1>:f   r216.0<1;1,0>:f   r81.0<1;1,0>:f    {F@2}
        add (8|M0)               r217.0<1>:f   r217.0<1;1,0>:f   r219.0<1;1,0>:f   {F@2}
        add (8|M0)               r216.0<1>:f   r216.0<1;1,0>:f   r82.0<1;1,0>:f    {F@2}
        add (8|M0)               r217.0<1>:f   r217.0<1;1,0>:f   r220.0<1;1,0>:f   {F@2}
        add (8|M0)               r216.0<1>:f   r216.0<1;1,0>:f   r83.0<1;1,0>:f    {F@2}
        add (8|M0)               r217.0<1>:f   r217.0<1;1,0>:f   r221.0<1;1,0>:f   {F@2}
        add (8|M0)               r216.0<1>:f   r216.0<1;1,0>:f   r84.0<1;1,0>:f    {F@2}
        add (8|M0)               r217.0<1>:f   r217.0<1;1,0>:f   r222.0<1;1,0>:f   {F@2}
        add (8|M0)               r216.0<1>:f   r216.0<1;1,0>:f   r85.0<1;1,0>:f    {F@2}
        add (8|M0)               r217.0<1>:f   r217.0<1;1,0>:f   r223.0<1;1,0>:f   {F@2}
        add (8|M0)               r216.0<1>:f   r216.0<1;1,0>:f   r86.0<1;1,0>:f    {F@2}
        add (8|M0)               r217.0<1>:f   r217.0<1;1,0>:f   r224.0<1;1,0>:f   {F@2}
        add (8|M0)               r216.0<1>:f   r216.0<1;1,0>:f   r87.0<1;1,0>:f    {F@2}
        add (8|M0)               r217.0<1>:f   r217.0<1;1,0>:f   r225.0<1;1,0>:f   {F@2}
(W)     jmpi                                 LAfterSums
        mov (1|M0)               r216.0<1>:f   r40.0<0;1,0>:f                      {A@1}
        mov (1|M0)               r216.1<1>:f   r41.0<0;1,0>:f
        mov (1|M0)               r216.2<1>:f   r42.0<0;1,0>:f
        mov (1|M0)               r216.3<1>:f   r43.0<0;1,0>:f
        mov (1|M0)               r216.4<1>:f   r44.0<0;1,0>:f
        mov (1|M0)               r216.5<1>:f   r45.0<0;1,0>:f
        mov (1|M0)               r216.6<1>:f   r46.0<0;1,0>:f
        mov (1|M0)               r216.7<1>:f   r47.0<0;1,0>:f
        mov (1|M0)               r217.0<1>:f   r56.0<0;1,0>:f
        mov (1|M0)               r217.1<1>:f   r57.0<0;1,0>:f
        mov (1|M0)               r217.2<1>:f   r58.0<0;1,0>:f
        mov (1|M0)               r217.3<1>:f   r59.0<0;1,0>:f
        mov (1|M0)               r217.4<1>:f   r60.0<0;1,0>:f
        mov (1|M0)               r217.5<1>:f   r61.0<0;1,0>:f
        mov (1|M0)               r217.6<1>:f   r62.0<0;1,0>:f
        mov (1|M0)               r217.7<1>:f   r63.0<0;1,0>:f
        add (1|M0)               r216.0<1>:f   r216.0<0;1,0>:f   r40.1<0;1,0>:f    {F@7}
        add (1|M0)               r216.1<1>:f   r216.1<0;1,0>:f   r41.1<0;1,0>:f    {F@7}
        add (1|M0)               r216.2<1>:f   r216.2<0;1,0>:f   r42.1<0;1,0>:f    {F@7}
        add (1|M0)               r216.3<1>:f   r216.3<0;1,0>:f   r43.1<0;1,0>:f    {F@7}
        add (1|M0)               r216.4<1>:f   r216.4<0;1,0>:f   r44.1<0;1,0>:f    {F@7}
        add (1|M0)               r216.5<1>:f   r216.5<0;1,0>:f   r45.1<0;1,0>:f    {F@7}
        add (1|M0)               r216.6<1>:f   r216.6<0;1,0>:f   r46.1<0;1,0>:f    {F@7}
        add (1|M0)               r216.7<1>:f   r216.7<0;1,0>:f   r47.1<0;1,0>:f    {F@7}
        add (1|M0)               r217.0<1>:f   r217.0<0;1,0>:f   r56.1<0;1,0>:f    {F@7}
        add (1|M0)               r217.1<1>:f   r217.1<0;1,0>:f   r57.1<0;1,0>:f    {F@7}
        add (1|M0)               r217.2<1>:f   r217.2<0;1,0>:f   r58.1<0;1,0>:f    {F@7}
        add (1|M0)               r217.3<1>:f   r217.3<0;1,0>:f   r59.1<0;1,0>:f    {F@7}
        add (1|M0)               r217.4<1>:f   r217.4<0;1,0>:f   r60.1<0;1,0>:f    {F@7}
        add (1|M0)               r217.5<1>:f   r217.5<0;1,0>:f   r61.1<0;1,0>:f    {F@7}
        add (1|M0)               r217.6<1>:f   r217.6<0;1,0>:f   r62.1<0;1,0>:f    {F@7}
        add (1|M0)               r217.7<1>:f   r217.7<0;1,0>:f   r63.1<0;1,0>:f    {F@7}
        add (1|M0)               r216.0<1>:f   r216.0<0;1,0>:f   r40.2<0;1,0>:f    {F@7}
        add (1|M0)               r216.1<1>:f   r216.1<0;1,0>:f   r41.2<0;1,0>:f    {F@7}
        add (1|M0)               r216.2<1>:f   r216.2<0;1,0>:f   r42.2<0;1,0>:f    {F@7}
        add (1|M0)               r216.3<1>:f   r216.3<0;1,0>:f   r43.2<0;1,0>:f    {F@7}
        add (1|M0)               r216.4<1>:f   r216.4<0;1,0>:f   r44.2<0;1,0>:f    {F@7}
        add (1|M0)               r216.5<1>:f   r216.5<0;1,0>:f   r45.2<0;1,0>:f    {F@7}
        add (1|M0)               r216.6<1>:f   r216.6<0;1,0>:f   r46.2<0;1,0>:f    {F@7}
        add (1|M0)               r216.7<1>:f   r216.7<0;1,0>:f   r47.2<0;1,0>:f    {F@7}
        add (1|M0)               r217.0<1>:f   r217.0<0;1,0>:f   r56.2<0;1,0>:f    {F@7}
        add (1|M0)               r217.1<1>:f   r217.1<0;1,0>:f   r57.2<0;1,0>:f    {F@7}
        add (1|M0)               r217.2<1>:f   r217.2<0;1,0>:f   r58.2<0;1,0>:f    {F@7}
        add (1|M0)               r217.3<1>:f   r217.3<0;1,0>:f   r59.2<0;1,0>:f    {F@7}
        add (1|M0)               r217.4<1>:f   r217.4<0;1,0>:f   r60.2<0;1,0>:f    {F@7}
        add (1|M0)               r217.5<1>:f   r217.5<0;1,0>:f   r61.2<0;1,0>:f    {F@7}
        add (1|M0)               r217.6<1>:f   r217.6<0;1,0>:f   r62.2<0;1,0>:f    {F@7}
        add (1|M0)               r217.7<1>:f   r217.7<0;1,0>:f   r63.2<0;1,0>:f    {F@7}
        add (1|M0)               r216.0<1>:f   r216.0<0;1,0>:f   r40.3<0;1,0>:f    {F@7}
        add (1|M0)               r216.1<1>:f   r216.1<0;1,0>:f   r41.3<0;1,0>:f    {F@7}
        add (1|M0)               r216.2<1>:f   r216.2<0;1,0>:f   r42.3<0;1,0>:f    {F@7}
        add (1|M0)               r216.3<1>:f   r216.3<0;1,0>:f   r43.3<0;1,0>:f    {F@7}
        add (1|M0)               r216.4<1>:f   r216.4<0;1,0>:f   r44.3<0;1,0>:f    {F@7}
        add (1|M0)               r216.5<1>:f   r216.5<0;1,0>:f   r45.3<0;1,0>:f    {F@7}
        add (1|M0)               r216.6<1>:f   r216.6<0;1,0>:f   r46.3<0;1,0>:f    {F@7}
        add (1|M0)               r216.7<1>:f   r216.7<0;1,0>:f   r47.3<0;1,0>:f    {F@7}
        add (1|M0)               r217.0<1>:f   r217.0<0;1,0>:f   r56.3<0;1,0>:f    {F@7}
        add (1|M0)               r217.1<1>:f   r217.1<0;1,0>:f   r57.3<0;1,0>:f    {F@7}
        add (1|M0)               r217.2<1>:f   r217.2<0;1,0>:f   r58.3<0;1,0>:f    {F@7}
        add (1|M0)               r217.3<1>:f   r217.3<0;1,0>:f   r59.3<0;1,0>:f    {F@7}
        add (1|M0)               r217.4<1>:f   r217.4<0;1,0>:f   r60.3<0;1,0>:f    {F@7}
        add (1|M0)               r217.5<1>:f   r217.5<0;1,0>:f   r61.3<0;1,0>:f    {F@7}
        add (1|M0)               r217.6<1>:f   r217.6<0;1,0>:f   r62.3<0;1,0>:f    {F@7}
        add (1|M0)               r217.7<1>:f   r217.7<0;1,0>:f   r63.3<0;1,0>:f    {F@7}
        add (1|M0)               r216.0<1>:f   r216.0<0;1,0>:f   r40.4<0;1,0>:f    {F@7}
        add (1|M0)               r216.1<1>:f   r216.1<0;1,0>:f   r41.4<0;1,0>:f    {F@7}
        add (1|M0)               r216.2<1>:f   r216.2<0;1,0>:f   r42.4<0;1,0>:f    {F@7}
        add (1|M0)               r216.3<1>:f   r216.3<0;1,0>:f   r43.4<0;1,0>:f    {F@7}
        add (1|M0)               r216.4<1>:f   r216.4<0;1,0>:f   r44.4<0;1,0>:f    {F@7}
        add (1|M0)               r216.5<1>:f   r216.5<0;1,0>:f   r45.4<0;1,0>:f    {F@7}
        add (1|M0)               r216.6<1>:f   r216.6<0;1,0>:f   r46.4<0;1,0>:f    {F@7}
        add (1|M0)               r216.7<1>:f   r216.7<0;1,0>:f   r47.4<0;1,0>:f    {F@7}
        add (1|M0)               r217.0<1>:f   r217.0<0;1,0>:f   r56.4<0;1,0>:f    {F@7}
        add (1|M0)               r217.1<1>:f   r217.1<0;1,0>:f   r57.4<0;1,0>:f    {F@7}
        add (1|M0)               r217.2<1>:f   r217.2<0;1,0>:f   r58.4<0;1,0>:f    {F@7}
        add (1|M0)               r217.3<1>:f   r217.3<0;1,0>:f   r59.4<0;1,0>:f    {F@7}
        add (1|M0)               r217.4<1>:f   r217.4<0;1,0>:f   r60.4<0;1,0>:f    {F@7}
        add (1|M0)               r217.5<1>:f   r217.5<0;1,0>:f   r61.4<0;1,0>:f    {F@7}
        add (1|M0)               r217.6<1>:f   r217.6<0;1,0>:f   r62.4<0;1,0>:f    {F@7}
        add (1|M0)               r217.7<1>:f   r217.7<0;1,0>:f   r63.4<0;1,0>:f    {F@7}
        add (1|M0)               r216.0<1>:f   r216.0<0;1,0>:f   r40.5<0;1,0>:f    {F@7}
        add (1|M0)               r216.1<1>:f   r216.1<0;1,0>:f   r41.5<0;1,0>:f    {F@7}
        add (1|M0)               r216.2<1>:f   r216.2<0;1,0>:f   r42.5<0;1,0>:f    {F@7}
        add (1|M0)               r216.3<1>:f   r216.3<0;1,0>:f   r43.5<0;1,0>:f    {F@7}
        add (1|M0)               r216.4<1>:f   r216.4<0;1,0>:f   r44.5<0;1,0>:f    {F@7}
        add (1|M0)               r216.5<1>:f   r216.5<0;1,0>:f   r45.5<0;1,0>:f    {F@7}
        add (1|M0)               r216.6<1>:f   r216.6<0;1,0>:f   r46.5<0;1,0>:f    {F@7}
        add (1|M0)               r216.7<1>:f   r216.7<0;1,0>:f   r47.5<0;1,0>:f    {F@7}
        add (1|M0)               r217.0<1>:f   r217.0<0;1,0>:f   r56.5<0;1,0>:f    {F@7}
        add (1|M0)               r217.1<1>:f   r217.1<0;1,0>:f   r57.5<0;1,0>:f    {F@7}
        add (1|M0)               r217.2<1>:f   r217.2<0;1,0>:f   r58.5<0;1,0>:f    {F@7}
        add (1|M0)               r217.3<1>:f   r217.3<0;1,0>:f   r59.5<0;1,0>:f    {F@7}
        add (1|M0)               r217.4<1>:f   r217.4<0;1,0>:f   r60.5<0;1,0>:f    {F@7}
        add (1|M0)               r217.5<1>:f   r217.5<0;1,0>:f   r61.5<0;1,0>:f    {F@7}
        add (1|M0)               r217.6<1>:f   r217.6<0;1,0>:f   r62.5<0;1,0>:f    {F@7}
        add (1|M0)               r217.7<1>:f   r217.7<0;1,0>:f   r63.5<0;1,0>:f    {F@7}
        add (1|M0)               r216.0<1>:f   r216.0<0;1,0>:f   r40.6<0;1,0>:f    {F@7}
        add (1|M0)               r216.1<1>:f   r216.1<0;1,0>:f   r41.6<0;1,0>:f    {F@7}
        add (1|M0)               r216.2<1>:f   r216.2<0;1,0>:f   r42.6<0;1,0>:f    {F@7}
        add (1|M0)               r216.3<1>:f   r216.3<0;1,0>:f   r43.6<0;1,0>:f    {F@7}
        add (1|M0)               r216.4<1>:f   r216.4<0;1,0>:f   r44.6<0;1,0>:f    {F@7}
        add (1|M0)               r216.5<1>:f   r216.5<0;1,0>:f   r45.6<0;1,0>:f    {F@7}
        add (1|M0)               r216.6<1>:f   r216.6<0;1,0>:f   r46.6<0;1,0>:f    {F@7}
        add (1|M0)               r216.7<1>:f   r216.7<0;1,0>:f   r47.6<0;1,0>:f    {F@7}
        add (1|M0)               r217.0<1>:f   r217.0<0;1,0>:f   r56.6<0;1,0>:f    {F@7}
        add (1|M0)               r217.1<1>:f   r217.1<0;1,0>:f   r57.6<0;1,0>:f    {F@7}
        add (1|M0)               r217.2<1>:f   r217.2<0;1,0>:f   r58.6<0;1,0>:f    {F@7}
        add (1|M0)               r217.3<1>:f   r217.3<0;1,0>:f   r59.6<0;1,0>:f    {F@7}
        add (1|M0)               r217.4<1>:f   r217.4<0;1,0>:f   r60.6<0;1,0>:f    {F@7}
        add (1|M0)               r217.5<1>:f   r217.5<0;1,0>:f   r61.6<0;1,0>:f    {F@7}
        add (1|M0)               r217.6<1>:f   r217.6<0;1,0>:f   r62.6<0;1,0>:f    {F@7}
        add (1|M0)               r217.7<1>:f   r217.7<0;1,0>:f   r63.6<0;1,0>:f    {F@7}
        add (1|M0)               r216.0<1>:f   r216.0<0;1,0>:f   r40.7<0;1,0>:f    {F@7}
        add (1|M0)               r216.1<1>:f   r216.1<0;1,0>:f   r41.7<0;1,0>:f    {F@7}
        add (1|M0)               r216.2<1>:f   r216.2<0;1,0>:f   r42.7<0;1,0>:f    {F@7}
        add (1|M0)               r216.3<1>:f   r216.3<0;1,0>:f   r43.7<0;1,0>:f    {F@7}
        add (1|M0)               r216.4<1>:f   r216.4<0;1,0>:f   r44.7<0;1,0>:f    {F@7}
        add (1|M0)               r216.5<1>:f   r216.5<0;1,0>:f   r45.7<0;1,0>:f    {F@7}
        add (1|M0)               r216.6<1>:f   r216.6<0;1,0>:f   r46.7<0;1,0>:f    {F@7}
        add (1|M0)               r216.7<1>:f   r216.7<0;1,0>:f   r47.7<0;1,0>:f    {F@7}
        add (1|M0)               r217.0<1>:f   r217.0<0;1,0>:f   r56.7<0;1,0>:f    {F@7}
        add (1|M0)               r217.1<1>:f   r217.1<0;1,0>:f   r57.7<0;1,0>:f    {F@7}
        add (1|M0)               r217.2<1>:f   r217.2<0;1,0>:f   r58.7<0;1,0>:f    {F@7}
        add (1|M0)               r217.3<1>:f   r217.3<0;1,0>:f   r59.7<0;1,0>:f    {F@7}
        add (1|M0)               r217.4<1>:f   r217.4<0;1,0>:f   r60.7<0;1,0>:f    {F@7}
        add (1|M0)               r217.5<1>:f   r217.5<0;1,0>:f   r61.7<0;1,0>:f    {F@7}
        add (1|M0)               r217.6<1>:f   r217.6<0;1,0>:f   r62.7<0;1,0>:f    {F@7}
        add (1|M0)               r217.7<1>:f   r217.7<0;1,0>:f   r63.7<0;1,0>:f    {F@7}
        add (1|M0)               r216.0<1>:f   r216.0<0;1,0>:f   r48.0<0;1,0>:f    {F@7}
        add (1|M0)               r216.1<1>:f   r216.1<0;1,0>:f   r49.0<0;1,0>:f    {F@7}
        add (1|M0)               r216.2<1>:f   r216.2<0;1,0>:f   r50.0<0;1,0>:f    {F@7}
        add (1|M0)               r216.3<1>:f   r216.3<0;1,0>:f   r51.0<0;1,0>:f    {F@7}
        add (1|M0)               r216.4<1>:f   r216.4<0;1,0>:f   r52.0<0;1,0>:f    {F@7}
        add (1|M0)               r216.5<1>:f   r216.5<0;1,0>:f   r53.0<0;1,0>:f    {F@7}
        add (1|M0)               r216.6<1>:f   r216.6<0;1,0>:f   r54.0<0;1,0>:f    {F@7}
        add (1|M0)               r216.7<1>:f   r216.7<0;1,0>:f   r55.0<0;1,0>:f    {F@7}
        add (1|M0)               r217.0<1>:f   r217.0<0;1,0>:f   r64.0<0;1,0>:f    {F@7}
        add (1|M0)               r217.1<1>:f   r217.1<0;1,0>:f   r65.0<0;1,0>:f    {F@7}
        add (1|M0)               r217.2<1>:f   r217.2<0;1,0>:f   r66.0<0;1,0>:f    {F@7}
        add (1|M0)               r217.3<1>:f   r217.3<0;1,0>:f   r67.0<0;1,0>:f    {F@7}
        add (1|M0)               r217.4<1>:f   r217.4<0;1,0>:f   r68.0<0;1,0>:f    {F@7}
        add (1|M0)               r217.5<1>:f   r217.5<0;1,0>:f   r69.0<0;1,0>:f    {F@7}
        add (1|M0)               r217.6<1>:f   r217.6<0;1,0>:f   r70.0<0;1,0>:f    {F@7}
        add (1|M0)               r217.7<1>:f   r217.7<0;1,0>:f   r71.0<0;1,0>:f    {F@7}
        add (1|M0)               r216.0<1>:f   r216.0<0;1,0>:f   r48.1<0;1,0>:f    {F@7}
        add (1|M0)               r216.1<1>:f   r216.1<0;1,0>:f   r49.1<0;1,0>:f    {F@7}
        add (1|M0)               r216.2<1>:f   r216.2<0;1,0>:f   r50.1<0;1,0>:f    {F@7}
        add (1|M0)               r216.3<1>:f   r216.3<0;1,0>:f   r51.1<0;1,0>:f    {F@7}
        add (1|M0)               r216.4<1>:f   r216.4<0;1,0>:f   r52.1<0;1,0>:f    {F@7}
        add (1|M0)               r216.5<1>:f   r216.5<0;1,0>:f   r53.1<0;1,0>:f    {F@7}
        add (1|M0)               r216.6<1>:f   r216.6<0;1,0>:f   r54.1<0;1,0>:f    {F@7}
        add (1|M0)               r216.7<1>:f   r216.7<0;1,0>:f   r55.1<0;1,0>:f    {F@7}
        add (1|M0)               r217.0<1>:f   r217.0<0;1,0>:f   r64.1<0;1,0>:f    {F@7}
        add (1|M0)               r217.1<1>:f   r217.1<0;1,0>:f   r65.1<0;1,0>:f    {F@7}
        add (1|M0)               r217.2<1>:f   r217.2<0;1,0>:f   r66.1<0;1,0>:f    {F@7}
        add (1|M0)               r217.3<1>:f   r217.3<0;1,0>:f   r67.1<0;1,0>:f    {F@7}
        add (1|M0)               r217.4<1>:f   r217.4<0;1,0>:f   r68.1<0;1,0>:f    {F@7}
        add (1|M0)               r217.5<1>:f   r217.5<0;1,0>:f   r69.1<0;1,0>:f    {F@7}
        add (1|M0)               r217.6<1>:f   r217.6<0;1,0>:f   r70.1<0;1,0>:f    {F@7}
        add (1|M0)               r217.7<1>:f   r217.7<0;1,0>:f   r71.1<0;1,0>:f    {F@7}
        add (1|M0)               r216.0<1>:f   r216.0<0;1,0>:f   r48.2<0;1,0>:f    {F@7}
        add (1|M0)               r216.1<1>:f   r216.1<0;1,0>:f   r49.2<0;1,0>:f    {F@7}
        add (1|M0)               r216.2<1>:f   r216.2<0;1,0>:f   r50.2<0;1,0>:f    {F@7}
        add (1|M0)               r216.3<1>:f   r216.3<0;1,0>:f   r51.2<0;1,0>:f    {F@7}
        add (1|M0)               r216.4<1>:f   r216.4<0;1,0>:f   r52.2<0;1,0>:f    {F@7}
        add (1|M0)               r216.5<1>:f   r216.5<0;1,0>:f   r53.2<0;1,0>:f    {F@7}
        add (1|M0)               r216.6<1>:f   r216.6<0;1,0>:f   r54.2<0;1,0>:f    {F@7}
        add (1|M0)               r216.7<1>:f   r216.7<0;1,0>:f   r55.2<0;1,0>:f    {F@7}
        add (1|M0)               r217.0<1>:f   r217.0<0;1,0>:f   r64.2<0;1,0>:f    {F@7}
        add (1|M0)               r217.1<1>:f   r217.1<0;1,0>:f   r65.2<0;1,0>:f    {F@7}
        add (1|M0)               r217.2<1>:f   r217.2<0;1,0>:f   r66.2<0;1,0>:f    {F@7}
        add (1|M0)               r217.3<1>:f   r217.3<0;1,0>:f   r67.2<0;1,0>:f    {F@7}
        add (1|M0)               r217.4<1>:f   r217.4<0;1,0>:f   r68.2<0;1,0>:f    {F@7}
        add (1|M0)               r217.5<1>:f   r217.5<0;1,0>:f   r69.2<0;1,0>:f    {F@7}
        add (1|M0)               r217.6<1>:f   r217.6<0;1,0>:f   r70.2<0;1,0>:f    {F@7}
        add (1|M0)               r217.7<1>:f   r217.7<0;1,0>:f   r71.2<0;1,0>:f    {F@7}
        add (1|M0)               r216.0<1>:f   r216.0<0;1,0>:f   r48.3<0;1,0>:f    {F@7}
        add (1|M0)               r216.1<1>:f   r216.1<0;1,0>:f   r49.3<0;1,0>:f    {F@7}
        add (1|M0)               r216.2<1>:f   r216.2<0;1,0>:f   r50.3<0;1,0>:f    {F@7}
        add (1|M0)               r216.3<1>:f   r216.3<0;1,0>:f   r51.3<0;1,0>:f    {F@7}
        add (1|M0)               r216.4<1>:f   r216.4<0;1,0>:f   r52.3<0;1,0>:f    {F@7}
        add (1|M0)               r216.5<1>:f   r216.5<0;1,0>:f   r53.3<0;1,0>:f    {F@7}
        add (1|M0)               r216.6<1>:f   r216.6<0;1,0>:f   r54.3<0;1,0>:f    {F@7}
        add (1|M0)               r216.7<1>:f   r216.7<0;1,0>:f   r55.3<0;1,0>:f    {F@7}
        add (1|M0)               r217.0<1>:f   r217.0<0;1,0>:f   r64.3<0;1,0>:f    {F@7}
        add (1|M0)               r217.1<1>:f   r217.1<0;1,0>:f   r65.3<0;1,0>:f    {F@7}
        add (1|M0)               r217.2<1>:f   r217.2<0;1,0>:f   r66.3<0;1,0>:f    {F@7}
        add (1|M0)               r217.3<1>:f   r217.3<0;1,0>:f   r67.3<0;1,0>:f    {F@7}
        add (1|M0)               r217.4<1>:f   r217.4<0;1,0>:f   r68.3<0;1,0>:f    {F@7}
        add (1|M0)               r217.5<1>:f   r217.5<0;1,0>:f   r69.3<0;1,0>:f    {F@7}
        add (1|M0)               r217.6<1>:f   r217.6<0;1,0>:f   r70.3<0;1,0>:f    {F@7}
        add (1|M0)               r217.7<1>:f   r217.7<0;1,0>:f   r71.3<0;1,0>:f    {F@7}
        add (1|M0)               r216.0<1>:f   r216.0<0;1,0>:f   r48.4<0;1,0>:f    {F@7}
        add (1|M0)               r216.1<1>:f   r216.1<0;1,0>:f   r49.4<0;1,0>:f    {F@7}
        add (1|M0)               r216.2<1>:f   r216.2<0;1,0>:f   r50.4<0;1,0>:f    {F@7}
        add (1|M0)               r216.3<1>:f   r216.3<0;1,0>:f   r51.4<0;1,0>:f    {F@7}
        add (1|M0)               r216.4<1>:f   r216.4<0;1,0>:f   r52.4<0;1,0>:f    {F@7}
        add (1|M0)               r216.5<1>:f   r216.5<0;1,0>:f   r53.4<0;1,0>:f    {F@7}
        add (1|M0)               r216.6<1>:f   r216.6<0;1,0>:f   r54.4<0;1,0>:f    {F@7}
        add (1|M0)               r216.7<1>:f   r216.7<0;1,0>:f   r55.4<0;1,0>:f    {F@7}
        add (1|M0)               r217.0<1>:f   r217.0<0;1,0>:f   r64.4<0;1,0>:f    {F@7}
        add (1|M0)               r217.1<1>:f   r217.1<0;1,0>:f   r65.4<0;1,0>:f    {F@7}
        add (1|M0)               r217.2<1>:f   r217.2<0;1,0>:f   r66.4<0;1,0>:f    {F@7}
        add (1|M0)               r217.3<1>:f   r217.3<0;1,0>:f   r67.4<0;1,0>:f    {F@7}
        add (1|M0)               r217.4<1>:f   r217.4<0;1,0>:f   r68.4<0;1,0>:f    {F@7}
        add (1|M0)               r217.5<1>:f   r217.5<0;1,0>:f   r69.4<0;1,0>:f    {F@7}
        add (1|M0)               r217.6<1>:f   r217.6<0;1,0>:f   r70.4<0;1,0>:f    {F@7}
        add (1|M0)               r217.7<1>:f   r217.7<0;1,0>:f   r71.4<0;1,0>:f    {F@7}
        add (1|M0)               r216.0<1>:f   r216.0<0;1,0>:f   r48.5<0;1,0>:f    {F@7}
        add (1|M0)               r216.1<1>:f   r216.1<0;1,0>:f   r49.5<0;1,0>:f    {F@7}
        add (1|M0)               r216.2<1>:f   r216.2<0;1,0>:f   r50.5<0;1,0>:f    {F@7}
        add (1|M0)               r216.3<1>:f   r216.3<0;1,0>:f   r51.5<0;1,0>:f    {F@7}
        add (1|M0)               r216.4<1>:f   r216.4<0;1,0>:f   r52.5<0;1,0>:f    {F@7}
        add (1|M0)               r216.5<1>:f   r216.5<0;1,0>:f   r53.5<0;1,0>:f    {F@7}
        add (1|M0)               r216.6<1>:f   r216.6<0;1,0>:f   r54.5<0;1,0>:f    {F@7}
        add (1|M0)               r216.7<1>:f   r216.7<0;1,0>:f   r55.5<0;1,0>:f    {F@7}
        add (1|M0)               r217.0<1>:f   r217.0<0;1,0>:f   r64.5<0;1,0>:f    {F@7}
        add (1|M0)               r217.1<1>:f   r217.1<0;1,0>:f   r65.5<0;1,0>:f    {F@7}
        add (1|M0)               r217.2<1>:f   r217.2<0;1,0>:f   r66.5<0;1,0>:f    {F@7}
        add (1|M0)               r217.3<1>:f   r217.3<0;1,0>:f   r67.5<0;1,0>:f    {F@7}
        add (1|M0)               r217.4<1>:f   r217.4<0;1,0>:f   r68.5<0;1,0>:f    {F@7}
        add (1|M0)               r217.5<1>:f   r217.5<0;1,0>:f   r69.5<0;1,0>:f    {F@7}
        add (1|M0)               r217.6<1>:f   r217.6<0;1,0>:f   r70.5<0;1,0>:f    {F@7}
        add (1|M0)               r217.7<1>:f   r217.7<0;1,0>:f   r71.5<0;1,0>:f    {F@7}
        add (1|M0)               r216.0<1>:f   r216.0<0;1,0>:f   r48.6<0;1,0>:f    {F@7}
        add (1|M0)               r216.1<1>:f   r216.1<0;1,0>:f   r49.6<0;1,0>:f    {F@7}
        add (1|M0)               r216.2<1>:f   r216.2<0;1,0>:f   r50.6<0;1,0>:f    {F@7}
        add (1|M0)               r216.3<1>:f   r216.3<0;1,0>:f   r51.6<0;1,0>:f    {F@7}
        add (1|M0)               r216.4<1>:f   r216.4<0;1,0>:f   r52.6<0;1,0>:f    {F@7}
        add (1|M0)               r216.5<1>:f   r216.5<0;1,0>:f   r53.6<0;1,0>:f    {F@7}
        add (1|M0)               r216.6<1>:f   r216.6<0;1,0>:f   r54.6<0;1,0>:f    {F@7}
        add (1|M0)               r216.7<1>:f   r216.7<0;1,0>:f   r55.6<0;1,0>:f    {F@7}
        add (1|M0)               r217.0<1>:f   r217.0<0;1,0>:f   r64.6<0;1,0>:f    {F@7}
        add (1|M0)               r217.1<1>:f   r217.1<0;1,0>:f   r65.6<0;1,0>:f    {F@7}
        add (1|M0)               r217.2<1>:f   r217.2<0;1,0>:f   r66.6<0;1,0>:f    {F@7}
        add (1|M0)               r217.3<1>:f   r217.3<0;1,0>:f   r67.6<0;1,0>:f    {F@7}
        add (1|M0)               r217.4<1>:f   r217.4<0;1,0>:f   r68.6<0;1,0>:f    {F@7}
        add (1|M0)               r217.5<1>:f   r217.5<0;1,0>:f   r69.6<0;1,0>:f    {F@7}
        add (1|M0)               r217.6<1>:f   r217.6<0;1,0>:f   r70.6<0;1,0>:f    {F@7}
        add (1|M0)               r217.7<1>:f   r217.7<0;1,0>:f   r71.6<0;1,0>:f    {F@7}
        add (1|M0)               r216.0<1>:f   r216.0<0;1,0>:f   r48.7<0;1,0>:f    {F@7}
        add (1|M0)               r216.1<1>:f   r216.1<0;1,0>:f   r49.7<0;1,0>:f    {F@7}
        add (1|M0)               r216.2<1>:f   r216.2<0;1,0>:f   r50.7<0;1,0>:f    {F@7}
        add (1|M0)               r216.3<1>:f   r216.3<0;1,0>:f   r51.7<0;1,0>:f    {F@7}
        add (1|M0)               r216.4<1>:f   r216.4<0;1,0>:f   r52.7<0;1,0>:f    {F@7}
        add (1|M0)               r216.5<1>:f   r216.5<0;1,0>:f   r53.7<0;1,0>:f    {F@7}
        add (1|M0)               r216.6<1>:f   r216.6<0;1,0>:f   r54.7<0;1,0>:f    {F@7}
        add (1|M0)               r216.7<1>:f   r216.7<0;1,0>:f   r55.7<0;1,0>:f    {F@7}
        add (1|M0)               r217.0<1>:f   r217.0<0;1,0>:f   r64.7<0;1,0>:f    {F@7}
        add (1|M0)               r217.1<1>:f   r217.1<0;1,0>:f   r65.7<0;1,0>:f    {F@7}
        add (1|M0)               r217.2<1>:f   r217.2<0;1,0>:f   r66.7<0;1,0>:f    {F@7}
        add (1|M0)               r217.3<1>:f   r217.3<0;1,0>:f   r67.7<0;1,0>:f    {F@7}
        add (1|M0)               r217.4<1>:f   r217.4<0;1,0>:f   r68.7<0;1,0>:f    {F@7}
        add (1|M0)               r217.5<1>:f   r217.5<0;1,0>:f   r69.7<0;1,0>:f    {F@7}
        add (1|M0)               r217.6<1>:f   r217.6<0;1,0>:f   r70.7<0;1,0>:f    {F@7}
        add (1|M0)               r217.7<1>:f   r217.7<0;1,0>:f   r71.7<0;1,0>:f    {F@7}
LAfterSums:
// den = den * factor + sum.
        mul (8|M0)               r234.0<1>:f   r234.0<1;1,0>:f   r233.0<1;1,0>:f   {F@1}
        mul (8|M0)               r235.0<1>:f   r235.0<1;1,0>:f   r233.0<1;1,0>:f
        add (8|M0)               r234.0<1>:f   r234.0<1;1,0>:f   r216.0<1;1,0>:f   {F@2}
        add (8|M0)               r235.0<1>:f   r235.0<1;1,0>:f   r217.0<1;1,0>:f   {F@2}
// convert_half2_rte of each row's 16 keys per block into one register: w[half][j][row], block 2sub + j.
(W)     mov (8|M0)               r72.0<1>:hf   r40.0<1;1,0>:f
(W)     mov (8|M0)               r72.8<1>:hf   r48.0<1;1,0>:f
(W)     mov (8|M0)               r73.0<1>:hf   r41.0<1;1,0>:f
(W)     mov (8|M0)               r73.8<1>:hf   r49.0<1;1,0>:f
(W)     mov (8|M0)               r74.0<1>:hf   r42.0<1;1,0>:f
(W)     mov (8|M0)               r74.8<1>:hf   r50.0<1;1,0>:f
(W)     mov (8|M0)               r75.0<1>:hf   r43.0<1;1,0>:f
(W)     mov (8|M0)               r75.8<1>:hf   r51.0<1;1,0>:f
(W)     mov (8|M0)               r76.0<1>:hf   r56.0<1;1,0>:f
(W)     mov (8|M0)               r76.8<1>:hf   r64.0<1;1,0>:f
(W)     mov (8|M0)               r77.0<1>:hf   r57.0<1;1,0>:f
(W)     mov (8|M0)               r77.8<1>:hf   r65.0<1;1,0>:f
(W)     mov (8|M0)               r78.0<1>:hf   r58.0<1;1,0>:f
(W)     mov (8|M0)               r78.8<1>:hf   r66.0<1;1,0>:f
(W)     mov (8|M0)               r79.0<1>:hf   r59.0<1;1,0>:f
(W)     mov (8|M0)               r79.8<1>:hf   r67.0<1;1,0>:f
(W)     mov (8|M0)               r80.0<1>:hf   r44.0<1;1,0>:f
(W)     mov (8|M0)               r80.8<1>:hf   r52.0<1;1,0>:f
(W)     mov (8|M0)               r81.0<1>:hf   r45.0<1;1,0>:f
(W)     mov (8|M0)               r81.8<1>:hf   r53.0<1;1,0>:f
(W)     mov (8|M0)               r82.0<1>:hf   r46.0<1;1,0>:f
(W)     mov (8|M0)               r82.8<1>:hf   r54.0<1;1,0>:f
(W)     mov (8|M0)               r83.0<1>:hf   r47.0<1;1,0>:f
(W)     mov (8|M0)               r83.8<1>:hf   r55.0<1;1,0>:f
(W)     mov (8|M0)               r84.0<1>:hf   r60.0<1;1,0>:f
(W)     mov (8|M0)               r84.8<1>:hf   r68.0<1;1,0>:f
(W)     mov (8|M0)               r85.0<1>:hf   r61.0<1;1,0>:f
(W)     mov (8|M0)               r85.8<1>:hf   r69.0<1;1,0>:f
(W)     mov (8|M0)               r86.0<1>:hf   r62.0<1;1,0>:f
(W)     mov (8|M0)               r86.8<1>:hf   r70.0<1;1,0>:f
(W)     mov (8|M0)               r87.0<1>:hf   r63.0<1;1,0>:f
(W)     mov (8|M0)               r87.8<1>:hf   r71.0<1;1,0>:f
(W)     mov (1|M0)               r242.0<1>:ud  r11.6<0;1,0>:ud                     {A@1}
(W)     add (1|M0)               r243.0<1>:ud  r11.6<0;1,0>:ud   1024:uw           {A@1}
(W)     send.slm (1|M0)          null     r242    r72:8   0x0            0x0200F504           {A@1,$14} // store.slm.d32x64t
(W)     send.slm (1|M0)          null     r243    r80:8   0x0            0x0200F504           {A@1,$15}
        sync.allrd                           ($14,$15)
(W)     send.slm (1|M0)          r250     r0      null:0  0x0            0x0210001F           {$14} // fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r250.0<1;1,0>:ud                    {$14.dst}
(W)     send.gtwy (1|M0)         null     r9      null:0  0x0            0x02000004           {A@1,$15} // signal barrier
(W)     sync.bar                             null
// The weights of the thread's four rows over all 128 keys: W[block][row] = r[40 + 4block + row].
(W)     mov (1|M0)               r242.0<1>:ud  r11.7<0;1,0>:ud                     {A@1}
(W)     add (1|M0)               r243.0<1>:ud  r11.7<0;1,0>:ud   256:uw            {A@1}
(W)     add (1|M0)               r244.0<1>:ud  r11.7<0;1,0>:ud   512:uw
(W)     add (1|M0)               r245.0<1>:ud  r11.7<0;1,0>:ud   768:uw
(W)     send.slm (1|M0)          r40      r242    null:0  0x0            0x0280F500           {A@1,$10} // load.slm.d32x64t
(W)     send.slm (1|M0)          r48      r243    null:0  0x0            0x0280F500           {A@1,$11}
(W)     send.slm (1|M0)          r56      r244    null:0  0x0            0x0280F500           {A@1,$12}
(W)     send.slm (1|M0)          r64      r245    null:0  0x0            0x0280F500           {A@1,$13}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r6.2<0;1,0>:ud    0x2:ud            {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:ud                      {A@1}
// Value blocks 0..7: two dpasw chains (channels sub * 8 and 32 + sub * 8) and for sub 0 and 1 a dpas.8x4 chain
// (channels 64..71, the thread's own four rows). Load k (block k / 2, channel group k & 1) goes into buffer k mod 9:
// r176, r184, r192, r200 ($6..$9), r128, r136, r144, r152, r160 ($0..$4, free once the score pass has read its keys).
// Loads 0..3 are sent at the pass's start, 4..8 here, and load k + 9 once dpasw has read load k.
(W)     add (1|M0)               r241.0<1>:ud  r7.3<0;1,0>:ud    4608:uw           {$9.src}
(W)     send.ugm (1|M0)          r128     r241    null:0  a0.0        0x2280F500           {ExBSO,A@1,$0}
(W)     add (1|M0)               r241.0<1>:ud  r7.3<0;1,0>:ud    5632:uw           {$0.src}
(W)     send.ugm (1|M0)          r136     r241    null:0  a0.0        0x2280F500           {ExBSO,A@1,$1}
(W)     add (1|M0)               r241.0<1>:ud  r7.3<0;1,0>:ud    6912:uw           {$1.src}
(W)     send.ugm (1|M0)          r144     r241    null:0  a0.0        0x2280F500           {ExBSO,A@1,$2}
(W)     add (1|M0)               r241.0<1>:ud  r7.3<0;1,0>:ud    7936:uw           {$2.src}
(W)     send.ugm (1|M0)          r152     r241    null:0  a0.0        0x2280F500           {ExBSO,A@1,$3}
(W)     add (1|M0)               r241.0<1>:ud  r7.3<0;1,0>:ud    9216:uw           {$3.src}
(W)     send.ugm (1|M0)          r160     r241    null:0  a0.0        0x2280F500           {ExBSO,A@1,$4}
        sync.nop                             null                             {$6.dst}
        sync.nop                             null                             {$10.dst}
        dpasw.8x8 (8|M0)         r108:f        null:f            r176:hf           r40.0:hf        {$14}
        sync.nop                             null                             {$7.dst}
        dpasw.8x8 (8|M0)         r116:f        null:f            r184:hf           r40.0:hf        {$15}
(W&~f1.0) jmpi                               LNinth0
        sync.nop                             null                             {$5.dst}
        dpas.8x4 (8|M0)          r124:f        null:f            r168:hf           r40.0:hf        {$13}
(W)     add (1|M0)               r246.0<1>:ud  r11.0<0;1,0>:ud   2304:uw           {A@1}
        sync.nop                             null                             {$13.src}
(W)     send.ugm (1|M0)          r168     r246    null:0  a0.0        0x2280F500           {ExBSO,A@1,$5}
LNinth0:
        sync.nop                             null                             {$14.src}
(W)     add (1|M0)               r241.0<1>:ud  r7.3<0;1,0>:ud    10240:uw          {$4.src}
(W)     send.ugm (1|M0)          r176     r241    null:0  a0.0        0x2280F500           {ExBSO,A@1,$6}
        sync.nop                             null                             {$15.src}
(W)     add (1|M0)               r241.0<1>:ud  r7.3<0;1,0>:ud    11520:uw          {$6.src}
(W)     send.ugm (1|M0)          r184     r241    null:0  a0.0        0x2280F500           {ExBSO,A@1,$7}
        sync.nop                             null                             {$8.dst}
        dpasw.8x8 (8|M0)         r108:f        r108:f            r192:hf           r44.0:hf        {$14}
        sync.nop                             null                             {$9.dst}
        dpasw.8x8 (8|M0)         r116:f        r116:f            r200:hf           r44.0:hf        {$15}
(W&~f1.0) jmpi                               LNinth1
        sync.nop                             null                             {$5.dst}
        dpas.8x4 (8|M0)          r124:f        r124:f            r168:hf           r44.0:hf        {$13}
(W)     add (1|M0)               r246.0<1>:ud  r11.0<0;1,0>:ud   4608:uw           {A@1}
        sync.nop                             null                             {$13.src}
(W)     send.ugm (1|M0)          r168     r246    null:0  a0.0        0x2280F500           {ExBSO,A@1,$5}
LNinth1:
        sync.nop                             null                             {$14.src}
(W)     add (1|M0)               r241.0<1>:ud  r7.3<0;1,0>:ud    12544:uw          {$7.src}
(W)     send.ugm (1|M0)          r192     r241    null:0  a0.0        0x2280F500           {ExBSO,A@1,$8}
        sync.nop                             null                             {$15.src}
(W)     add (1|M0)               r241.0<1>:ud  r7.3<0;1,0>:ud    13824:uw          {$8.src}
(W)     send.ugm (1|M0)          r200     r241    null:0  a0.0        0x2280F500           {ExBSO,A@1,$9}
        sync.nop                             null                             {$0.dst}
        sync.nop                             null                             {$11.dst}
        dpasw.8x8 (8|M0)         r108:f        r108:f            r128:hf           r48.0:hf        {$14}
        sync.nop                             null                             {$1.dst}
        dpasw.8x8 (8|M0)         r116:f        r116:f            r136:hf           r48.0:hf        {$15}
(W&~f1.0) jmpi                               LNinth2
        sync.nop                             null                             {$5.dst}
        dpas.8x4 (8|M0)          r124:f        r124:f            r168:hf           r48.0:hf        {$13}
(W)     add (1|M0)               r246.0<1>:ud  r11.0<0;1,0>:ud   6912:uw           {A@1}
        sync.nop                             null                             {$13.src}
(W)     send.ugm (1|M0)          r168     r246    null:0  a0.0        0x2280F500           {ExBSO,A@1,$5}
LNinth2:
        sync.nop                             null                             {$14.src}
(W)     add (1|M0)               r241.0<1>:ud  r7.3<0;1,0>:ud    14848:uw          {$9.src}
(W)     send.ugm (1|M0)          r128     r241    null:0  a0.0        0x2280F500           {ExBSO,A@1,$0}
        sync.nop                             null                             {$15.src}
(W)     add (1|M0)               r241.0<1>:ud  r7.3<0;1,0>:ud    16128:uw          {$0.src}
(W)     send.ugm (1|M0)          r136     r241    null:0  a0.0        0x2280F500           {ExBSO,A@1,$1}
        sync.nop                             null                             {$2.dst}
        dpasw.8x8 (8|M0)         r108:f        r108:f            r144:hf           r52.0:hf        {$14}
        sync.nop                             null                             {$3.dst}
        dpasw.8x8 (8|M0)         r116:f        r116:f            r152:hf           r52.0:hf        {$15}
(W&~f1.0) jmpi                               LNinth3
        sync.nop                             null                             {$5.dst}
        dpas.8x4 (8|M0)          r124:f        r124:f            r168:hf           r52.0:hf        {$13}
(W)     add (1|M0)               r246.0<1>:ud  r11.0<0;1,0>:ud   9216:uw           {A@1}
        sync.nop                             null                             {$13.src}
(W)     send.ugm (1|M0)          r168     r246    null:0  a0.0        0x2280F500           {ExBSO,A@1,$5}
LNinth3:
        sync.nop                             null                             {$14.src}
(W)     add (1|M0)               r241.0<1>:ud  r7.3<0;1,0>:ud    17152:uw          {$1.src}
(W)     send.ugm (1|M0)          r144     r241    null:0  a0.0        0x2280F500           {ExBSO,A@1,$2}
        sync.nop                             null                             {$4.dst}
        sync.nop                             null                             {$12.dst}
        dpasw.8x8 (8|M0)         r108:f        r108:f            r160:hf           r56.0:hf        {$14}
        sync.nop                             null                             {$6.dst}
        dpasw.8x8 (8|M0)         r116:f        r116:f            r176:hf           r56.0:hf        {$15}
(W&~f1.0) jmpi                               LNinth4
        sync.nop                             null                             {$5.dst}
        dpas.8x4 (8|M0)          r124:f        r124:f            r168:hf           r56.0:hf        {$13}
(W)     add (1|M0)               r246.0<1>:ud  r11.0<0;1,0>:ud   11520:uw          {A@1}
        sync.nop                             null                             {$13.src}
(W)     send.ugm (1|M0)          r168     r246    null:0  a0.0        0x2280F500           {ExBSO,A@1,$5}
LNinth4:
        sync.nop                             null                             {$7.dst}
        dpasw.8x8 (8|M0)         r108:f        r108:f            r184:hf           r60.0:hf        {$14}
        sync.nop                             null                             {$8.dst}
        dpasw.8x8 (8|M0)         r116:f        r116:f            r192:hf           r60.0:hf        {$15}
(W&~f1.0) jmpi                               LNinth5
        sync.nop                             null                             {$5.dst}
        dpas.8x4 (8|M0)          r124:f        r124:f            r168:hf           r60.0:hf        {$13}
(W)     add (1|M0)               r246.0<1>:ud  r11.0<0;1,0>:ud   13824:uw          {A@1}
        sync.nop                             null                             {$13.src}
(W)     send.ugm (1|M0)          r168     r246    null:0  a0.0        0x2280F500           {ExBSO,A@1,$5}
LNinth5:
        sync.nop                             null                             {$9.dst}
        sync.nop                             null                             {$13.dst}
        dpasw.8x8 (8|M0)         r108:f        r108:f            r200:hf           r64.0:hf        {$14}
        sync.nop                             null                             {$0.dst}
        dpasw.8x8 (8|M0)         r116:f        r116:f            r128:hf           r64.0:hf        {$15}
(W&~f1.0) jmpi                               LNinth6
        sync.nop                             null                             {$5.dst}
        dpas.8x4 (8|M0)          r124:f        r124:f            r168:hf           r64.0:hf        {$13}
(W)     add (1|M0)               r246.0<1>:ud  r11.0<0;1,0>:ud   16128:uw          {A@1}
        sync.nop                             null                             {$13.src}
(W)     send.ugm (1|M0)          r168     r246    null:0  a0.0        0x2280F500           {ExBSO,A@1,$5}
LNinth6:
        sync.nop                             null                             {$1.dst}
        dpasw.8x8 (8|M0)         r108:f        r108:f            r136:hf           r68.0:hf        {$14}
        sync.nop                             null                             {$2.dst}
        dpasw.8x8 (8|M0)         r116:f        r116:f            r144:hf           r68.0:hf        {$15}
(W&~f1.0) jmpi                               LNinth7
        sync.nop                             null                             {$5.dst}
        dpas.8x4 (8|M0)          r124:f        r124:f            r168:hf           r68.0:hf        {$13}
        sync.nop                             null                             {$13.dst}
LNinth7:
        sync.allwr                           ($14,$15)
// accum += the pass's products.
        add (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r108.0<1;1,0>:f   {A@1}
        add (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    r109.0<1;1,0>:f
        add (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r110.0<1;1,0>:f
        add (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    r111.0<1;1,0>:f
        add (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r112.0<1;1,0>:f
        add (8|M0)               r93.0<1>:f    r93.0<1;1,0>:f    r113.0<1;1,0>:f
        add (8|M0)               r94.0<1>:f    r94.0<1;1,0>:f    r114.0<1;1,0>:f
        add (8|M0)               r95.0<1>:f    r95.0<1;1,0>:f    r115.0<1;1,0>:f
        add (8|M0)               r96.0<1>:f    r96.0<1;1,0>:f    r116.0<1;1,0>:f
        add (8|M0)               r97.0<1>:f    r97.0<1;1,0>:f    r117.0<1;1,0>:f
        add (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    r118.0<1;1,0>:f
        add (8|M0)               r99.0<1>:f    r99.0<1;1,0>:f    r119.0<1;1,0>:f
        add (8|M0)               r100.0<1>:f   r100.0<1;1,0>:f   r120.0<1;1,0>:f
        add (8|M0)               r101.0<1>:f   r101.0<1;1,0>:f   r121.0<1;1,0>:f
        add (8|M0)               r102.0<1>:f   r102.0<1;1,0>:f   r122.0<1;1,0>:f
        add (8|M0)               r103.0<1>:f   r103.0<1;1,0>:f   r123.0<1;1,0>:f
        add (8|M0)               r104.0<1>:f   r104.0<1;1,0>:f   r124.0<1;1,0>:f
        add (8|M0)               r105.0<1>:f   r105.0<1;1,0>:f   r125.0<1;1,0>:f
        add (8|M0)               r106.0<1>:f   r106.0<1;1,0>:f   r126.0<1;1,0>:f
        add (8|M0)               r107.0<1>:f   r107.0<1;1,0>:f   r127.0<1;1,0>:f
(W)     add (1|M0)               r6.7<1>:ud    r6.7<0;1,0>:ud    128:uw            {A@1}
(W)     add (1|M0)               r7.3<1>:ud    r7.3<0;1,0>:ud    18432:uw          {A@1}
(W)     add (1|M0)               r11.0<1>:ud   r11.0<0;1,0>:ud   18432:uw          {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r6.7<0;1,0>:ud    r4.6<0;1,0>:ud    {A@1}
(W&f0.0) jmpi                                LPass
// The denominators: part 2sub + j of row t from each thread, added in part order.
(W)     mov (1|M0)               r242.0<1>:ud  r11.5<0;1,0>:ud                     {A@1}
(W)     send.slm (1|M0)          null     r242    r234:2  0x0            0x0200D504           {A@1,$14} // store.slm.d32x16t
        sync.allrd                           ($14)
(W)     send.slm (1|M0)          r250     r0      null:0  0x0            0x0210001F           {$15} // fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r250.0<1;1,0>:ud                    {$15.dst}
(W)     send.gtwy (1|M0)         null     r9      null:0  0x0            0x02000004           {A@1,$15} // signal barrier
(W)     sync.bar                             null
(W)     mov (1|M0)               r242.0<1>:ud  r11.2<0;1,0>:ud                     {A@1}
(W)     send.slm (1|M0)          r208     r242    null:0  0x0            0x0280F500           {A@1,$14} // load.slm.d32x64t
        sync.nop                             null                             {$14.dst}
        add (8|M0)               r236.0<1>:f   r208.0<1;1,0>:f   0.0:f             {A@1}
        add (8|M0)               r236.0<1>:f   r236.0<1;1,0>:f   r209.0<1;1,0>:f   {F@1}
        add (8|M0)               r236.0<1>:f   r236.0<1;1,0>:f   r210.0<1;1,0>:f   {F@1}
        add (8|M0)               r236.0<1>:f   r236.0<1;1,0>:f   r211.0<1;1,0>:f   {F@1}
        add (8|M0)               r236.0<1>:f   r236.0<1;1,0>:f   r212.0<1;1,0>:f   {F@1}
        add (8|M0)               r236.0<1>:f   r236.0<1;1,0>:f   r213.0<1;1,0>:f   {F@1}
        add (8|M0)               r236.0<1>:f   r236.0<1;1,0>:f   r214.0<1;1,0>:f   {F@1}
        add (8|M0)               r236.0<1>:f   r236.0<1;1,0>:f   r215.0<1;1,0>:f   {F@1}
        sync.nop                             null                             {F@1}
        math.inv (8|M0)          r233.0<1>:f   r236.0<1;1,0>:f                     {$10}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:ud                      {A@1}
// r12: byte of each lane of output row query0 (channels sub * 8 + lane).
(W)     shl (8|M0)               r12.0<1>:ud   r8.0<1;1,0>:ud    1:w               {A@1}
(W)     add (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   r7.6<0;1,0>:ud    {A@1}
        sync.nop                             null                             {$10.dst}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:ud    r6.4<0;1,0>:ud    0x0:ud            {A@1}
(W)     mov (4|M0)               r237.0<1>:ud  r233.0<1;1,0>:ud                    {A@1}
(~f0.1) mov (4|M0)               r237.0<1>:ud  r233.4<1;1,0>:ud                    {A@1}
// Rows query0 .. + 7, channels sub * 8 and 32 + sub * 8; a row past the end is not stored.
(W)     add (1|M0)               r10.0<1>:ud   r6.1<0;1,0>:ud    0x0:ud            {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.0<0;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
        mul (8|M0)               r128.0<1>:f   r88.0<1;1,0>:f    r233.0<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r144.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r160.0<1>:ud  r12.0<1;1,0>:ud   0x0:ud            {A@1}
(f0.0)  send.ugm (8|M0)          null     r160    r144:1  a0.0        0x22000B04           {ExBSO,A@1,$0} // store.ugm.d16u32.a32.bss
        mul (8|M0)               r128.0<1>:f   r96.0<1;1,0>:f    r233.0<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r152.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r168.0<1>:ud  r12.0<1;1,0>:ud   64:uw             {A@1}
(f0.0)  send.ugm (8|M0)          null     r168    r152:1  a0.0        0x22000B04           {ExBSO,A@1,$8}
(W)     add (1|M0)               r10.0<1>:ud   r6.1<0;1,0>:ud    0x1:ud            {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.0<0;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
        mul (8|M0)               r128.0<1>:f   r89.0<1;1,0>:f    r233.1<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r145.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r161.0<1>:ud  r12.0<1;1,0>:ud   2304:uw           {A@1}
(f0.0)  send.ugm (8|M0)          null     r161    r145:1  a0.0        0x22000B04           {ExBSO,A@1,$1}
        mul (8|M0)               r128.0<1>:f   r97.0<1;1,0>:f    r233.1<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r153.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r169.0<1>:ud  r12.0<1;1,0>:ud   2368:uw           {A@1}
(f0.0)  send.ugm (8|M0)          null     r169    r153:1  a0.0        0x22000B04           {ExBSO,A@1,$9}
(W)     add (1|M0)               r10.0<1>:ud   r6.1<0;1,0>:ud    0x2:ud            {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.0<0;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
        mul (8|M0)               r128.0<1>:f   r90.0<1;1,0>:f    r233.2<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r146.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r162.0<1>:ud  r12.0<1;1,0>:ud   4608:uw           {A@1}
(f0.0)  send.ugm (8|M0)          null     r162    r146:1  a0.0        0x22000B04           {ExBSO,A@1,$2}
        mul (8|M0)               r128.0<1>:f   r98.0<1;1,0>:f    r233.2<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r154.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r170.0<1>:ud  r12.0<1;1,0>:ud   4672:uw           {A@1}
(f0.0)  send.ugm (8|M0)          null     r170    r154:1  a0.0        0x22000B04           {ExBSO,A@1,$10}
(W)     add (1|M0)               r10.0<1>:ud   r6.1<0;1,0>:ud    0x3:ud            {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.0<0;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
        mul (8|M0)               r128.0<1>:f   r91.0<1;1,0>:f    r233.3<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r147.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r163.0<1>:ud  r12.0<1;1,0>:ud   6912:uw           {A@1}
(f0.0)  send.ugm (8|M0)          null     r163    r147:1  a0.0        0x22000B04           {ExBSO,A@1,$3}
        mul (8|M0)               r128.0<1>:f   r99.0<1;1,0>:f    r233.3<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r155.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r171.0<1>:ud  r12.0<1;1,0>:ud   6976:uw           {A@1}
(f0.0)  send.ugm (8|M0)          null     r171    r155:1  a0.0        0x22000B04           {ExBSO,A@1,$11}
(W)     add (1|M0)               r10.0<1>:ud   r6.1<0;1,0>:ud    0x4:ud            {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.0<0;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
        mul (8|M0)               r128.0<1>:f   r92.0<1;1,0>:f    r233.4<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r148.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r164.0<1>:ud  r12.0<1;1,0>:ud   9216:uw           {A@1}
(f0.0)  send.ugm (8|M0)          null     r164    r148:1  a0.0        0x22000B04           {ExBSO,A@1,$4}
        mul (8|M0)               r128.0<1>:f   r100.0<1;1,0>:f   r233.4<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r156.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r172.0<1>:ud  r12.0<1;1,0>:ud   9280:uw           {A@1}
(f0.0)  send.ugm (8|M0)          null     r172    r156:1  a0.0        0x22000B04           {ExBSO,A@1,$12}
(W)     add (1|M0)               r10.0<1>:ud   r6.1<0;1,0>:ud    0x5:ud            {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.0<0;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
        mul (8|M0)               r128.0<1>:f   r93.0<1;1,0>:f    r233.5<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r149.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r165.0<1>:ud  r12.0<1;1,0>:ud   11520:uw          {A@1}
(f0.0)  send.ugm (8|M0)          null     r165    r149:1  a0.0        0x22000B04           {ExBSO,A@1,$5}
        mul (8|M0)               r128.0<1>:f   r101.0<1;1,0>:f   r233.5<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r157.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r173.0<1>:ud  r12.0<1;1,0>:ud   11584:uw          {A@1}
(f0.0)  send.ugm (8|M0)          null     r173    r157:1  a0.0        0x22000B04           {ExBSO,A@1,$13}
(W)     add (1|M0)               r10.0<1>:ud   r6.1<0;1,0>:ud    0x6:ud            {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.0<0;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
        mul (8|M0)               r128.0<1>:f   r94.0<1;1,0>:f    r233.6<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r150.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r166.0<1>:ud  r12.0<1;1,0>:ud   13824:uw          {A@1}
(f0.0)  send.ugm (8|M0)          null     r166    r150:1  a0.0        0x22000B04           {ExBSO,A@1,$6}
        mul (8|M0)               r128.0<1>:f   r102.0<1;1,0>:f   r233.6<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r158.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r174.0<1>:ud  r12.0<1;1,0>:ud   13888:uw          {A@1}
(f0.0)  send.ugm (8|M0)          null     r174    r158:1  a0.0        0x22000B04           {ExBSO,A@1,$14}
(W)     add (1|M0)               r10.0<1>:ud   r6.1<0;1,0>:ud    0x7:ud            {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.0<0;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
        mul (8|M0)               r128.0<1>:f   r95.0<1;1,0>:f    r233.7<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r151.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r167.0<1>:ud  r12.0<1;1,0>:ud   16128:uw          {A@1}
(f0.0)  send.ugm (8|M0)          null     r167    r151:1  a0.0        0x22000B04           {ExBSO,A@1,$7}
        mul (8|M0)               r128.0<1>:f   r103.0<1;1,0>:f   r233.7<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r159.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r175.0<1>:ud  r12.0<1;1,0>:ud   16192:uw          {A@1}
(f0.0)  send.ugm (8|M0)          null     r175    r159:1  a0.0        0x22000B04           {ExBSO,A@1,$15}
// Channels 64..71 of the thread's own rows (sub 0 and 1, where sub equals half): r12 less sub * 16 bytes, plus half * 4 rows.
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r6.2<0;1,0>:ud    0x2:ud            {A@1}
(W&~f1.0) jmpi                               LDone
(W)     mul (1|M0)               r10.1<1>:ud   r6.4<0;1,0>:ud    9200:uw           {A@1}
(W)     add (1|M0)               r10.1<1>:ud   r10.1<0;1,0>:ud   128:uw            {A@1}
(W)     add (8|M0)               r13.0<1>:ud   r12.0<1;1,0>:ud   r10.1<0;1,0>:ud   {A@1}
(W)     shl (1|M0)               r10.2<1>:ud   r6.4<0;1,0>:ud    2:w               {A@1}
(W)     add (1|M0)               r10.2<1>:ud   r10.2<0;1,0>:ud   r6.1<0;1,0>:ud    {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.2<0;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
        mul (8|M0)               r128.0<1>:f   r104.0<1;1,0>:f   r237.0<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r176.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r184.0<1>:ud  r13.0<1;1,0>:ud   0x0:ud            {A@1}
(f0.0)  send.ugm (8|M0)          null     r184    r176:1  a0.0        0x22000B04           {ExBSO,A@1,$0}
(W)     add (1|M0)               r10.2<1>:ud   r10.2<0;1,0>:ud   0x1:ud            {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.2<0;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
        mul (8|M0)               r128.0<1>:f   r105.0<1;1,0>:f   r237.1<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r177.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r185.0<1>:ud  r13.0<1;1,0>:ud   2304:uw           {A@1}
(f0.0)  send.ugm (8|M0)          null     r185    r177:1  a0.0        0x22000B04           {ExBSO,A@1,$1}
(W)     add (1|M0)               r10.2<1>:ud   r10.2<0;1,0>:ud   0x1:ud            {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.2<0;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
        mul (8|M0)               r128.0<1>:f   r106.0<1;1,0>:f   r237.2<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r178.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r186.0<1>:ud  r13.0<1;1,0>:ud   4608:uw           {A@1}
(f0.0)  send.ugm (8|M0)          null     r186    r178:1  a0.0        0x22000B04           {ExBSO,A@1,$2}
(W)     add (1|M0)               r10.2<1>:ud   r10.2<0;1,0>:ud   0x1:ud            {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.2<0;1,0>:ud   r4.6<0;1,0>:ud    {A@1}
        mul (8|M0)               r128.0<1>:f   r107.0<1;1,0>:f   r237.3<0;1,0>:f   {A@1}
        mov (8|M0)               r129.0<1>:hf  r128.0<1;1,0>:f                     {F@1}
(W)     mov (8|M0)               r179.0<1>:ud  r129.0<1;1,0>:uw                    {A@1}
(W)     add (8|M0)               r187.0<1>:ud  r13.0<1;1,0>:ud   6912:uw           {A@1}
(f0.0)  send.ugm (8|M0)          null     r187    r179:1  a0.0        0x22000B04           {ExBSO,A@1,$3}
LDone:
        sync.allrd
(W)     mov (8|M0)               r112.0<1>:ud  r0.0<1;1,0>:ud
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // end of thread
L_pad:
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
