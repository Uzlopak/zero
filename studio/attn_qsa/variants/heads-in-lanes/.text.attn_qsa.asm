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
(W)     mov (8|M0)               r61.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r61.6<0;1,0>:d    r5.6<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r63.0<1>:d    r61.6<0;1,0>:d    r5.3<0;1,0>:d
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r63.0<0;1,0>:d    3:w               {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.6<0;1,0>:d     0:w
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r66.0<1>:d    r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r61.6<0;1,0>:d    r5.4<0;1,0>:uw
(W)     mach (1|M0)              r64.0<1>:d    r61.6<0;1,0>:d    r5.2<0;1,0>:d
(W)     mov (1|M0)               r62.0<1>:d    r61.1<0;1,0>:d
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:ud    r64.0<0;1,0>:d    2:w               {I@2}
(W)     mov (1|M0)               r62.1<1>:d    r61.7<0;1,0>:d
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x22108500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (8|M0)               r65.0<1>:w    0x76543210:v
(W)     mov (1|M0)               r62.2<1>:d    r4.0<0;1,0>:d                    {$3.dst}
(W)     add (1|M0)               r5.0<1>:d     r62.2<0;1,0>:d    63:w               {Compacted,I@1}
(W)     shr (1|M0)               r62.3<1>:ud   r5.0<0;1,0>:ud    6:w               {I@1}
(~f0.1) goto (8|M0)                          L608                  L608
L576:
(W)     mov (1|M0)               r62.4<1>:d    -1:w
        goto (8|M0)                          L608                  L1056
L608:
        join (8|M0)                          L1056
L624:
(W)     add (1|M0)               r2.0<1>:d     r62.3<0;1,0>:d    r5.6<0;1,0>:d    {I@5}
(W)     add3 (1|M0)              r2.1<1>:d     r62.3<0;0>:d      r5.6<0;0>:d       -1:w
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r5.6<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r3.2<1>:f     r2.1<0;1,0>:ud                   {I@2}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r3.3<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.2<1>:ud    r4.0<0;1,0>:f
(W)     mov (1|M0)               r8.0<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r3.2<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.6<0;1,0>:d     -r2.2<0;1,0>:d   {I@2}
(W)     add3 (1|M0)              r3.1<1>:d     r2.0<0;0>:d       -r8.0<0;0>:d      -1:w               {I@2}
(W)     mov (1|M0)               r6.4<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r9.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r9.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r6.5<1>:f     r6.4<0;1,0>:ud                   {I@1}
(W)     mad (1|M0)               r6.6<1>:f     r3.2<0;0>:f       r6.5<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r9.1<0;0>:f       r6.5<0;0>:f       -r9.0<0>:f
(W)     add (1|M0)               r7.0<1>:f     r6.6<0;1,0>:f     r2.1<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r6.4<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r5.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r8.0<1>:d     r11.1<0;1,0>:d    r5.6<0;1,0>:d
(W)     add3 (1|M0)              r12.0<1>:d    r2.0<0;0>:d       -r8.0<0;0>:d      -1:w               {I@1}
(W)     cmp (1|M0)    (ge)f0.1   r13.0<1>:ud   r12.0<0;1,0>:ud   r5.6<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r62.4<1>:d    r11.0<0;0>:d      r6.4<0;0>:d       -r13.0<0>:d      {I@1}
L1056:
        join (8|M0)                          L1072
L1072:
(W)     mul (1|M0)               acc0.0<1>:d   r62.1<0;1,0>:d    r62.8<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r67.0<1>:d    r62.1<0;1,0>:d    r62.4<0;1,0>:d
        mov (8|M0)               r70.0<1>:d    r1.0<1;1,0>:uw
(W)     add (1|M0)               r2.0<1>:d     r67.0<0;1,0>:d    r62.4<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r62.6<1>:d    1024:w
(W)     sel (1|M0)    (lt)f0.0   r62.5<1>:ud   r62.3<0;1,0>:ud   r2.0<0;1,0>:ud   {I@2}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r67.0<0;1,0>:ud   r62.5<0;1,0>:ud  {I@1}
// From here on the kernel is written by hand; the start above (ids, row, count, the run's chunks [begin, end)) is the shipped one.
// A group is one token, key head and run. Keys: thread t holds the query of column group L = t & 7 in registers, the eight heads
// in the lanes (part p of component c in r(32 + 4 p + c)), and scores 32 keys of a chunk (thread half s = t >> 3). A key's eight
// parts are the lanes of its gather, so each query component is used as a scalar. Eight such partial scores make a score: threads
// 0-7 add them in the order of the shipped lane reduction and run the softmax for the keys of one class (key mod 8).
// Values: as shipped, thread t adds up channels 16 t ... 16 t + 15 of all heads, in r98-r113.
// SLM: 64 slots of 256 bytes. Scoring writes slot k with the eight L rows of key k. Afterwards slot j < 8 holds the weights of
// keys 8 j ... 8 j + 7 (row c is key 8 j + c), and slot 8 + c the class maximum (byte 32) and mass (byte 64).
// r7: key head, segment, count, chunk, end, partial base, row bytes, thread. r8: keys of the chunk, its first, L, half, loops,
// value loops, class keys, tail. r9: scratch, value offset. r10: key bytes by part (lanes). r11: lane numbers.
// r12-r19: load addresses, later the class scores and weights. r20-r23: the thread's key offsets, r24-r31: the chunk's.
// r66-r97: key rows, score slots or value rows. r118: decay, r119: peak, r120: total, eight heads each.
(W)     mov (8|M0)               r4.0<1>:ud    r61.0<1;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r7.0<1>:d     r62.0<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r7.1<1>:d     r62.1<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r7.2<1>:d     r62.2<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r7.3<1>:d     r67.0<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r7.4<1>:d     r62.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r7.5<1>:d     r66.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r7.6<1>:d     r64.0<0;1,0>:d    2:w               {A@1}
(W)     mov (1|M0)               r7.7<1>:ud    r61.8<0;1,0>:ub                   {A@1}
(W)     mov (8|M0)               r11.0<1>:ud   r65.0<1;1,0>:uw                   {A@1}
(W)     add (1|M0)               r9.4<1>:d     r63.0<0;1,0>:d    r62.0<0;1,0>:d    {A@1}
(W&~f0.0) jmpi                               LEmpty
(W)     and (1|M0)               r8.2<1>:ud    r7.7<0;1,0>:ud    7:w               {A@1}
(W)     shr (1|M0)               r8.3<1>:ud    r7.7<0;1,0>:ud    3:w               {A@1}
// Key bytes of the lanes (part p at lane p): p * 128 + key head * 1024 + L * 16.
(W)     shl (1|M0)               r9.0<1>:d     r7.0<0;1,0>:d     10:w              {A@1}
(W)     shl (1|M0)               r9.2<1>:d     r8.2<0;1,0>:d     4:w               {A@1}
(W)     shl (8|M0)               r10.0<1>:d    r11.0<1;1,0>:d    7:w               {A@1}
(W)     add (1|M0)               r9.3<1>:d     r9.0<0;1,0>:d     r9.2<0;1,0>:d     {I@2}
(W)     shl (1|M0)               r9.1<1>:d     r7.7<0;1,0>:d     6:w               {A@1}
(W)     add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r9.3<0;1,0>:d     {A@1}
(W)     add (1|M0)               r9.1<1>:d     r9.1<0;1,0>:d     r9.0<0;1,0>:d     {A@1}
// The query: head h of part p, column group L, at (token * key heads + key head) * 8192 + h * 1024 + L * 16 + p * 128.
(W)     shl (1|M0)               r9.4<1>:d     r9.4<0;1,0>:d     13:w              {A@1}
(W)     add (1|M0)               r9.4<1>:d     r9.4<0;1,0>:d     r9.2<0;1,0>:d     {I@1}
(W)     shl (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    10:w              {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                     {A@1}
(W)     add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    r9.4<0;1,0>:d     {I@2}
(W)     add (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    128:w             {I@1}
(W)     add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    128:w             {I@1}
(W)     add (8|M0)               r15.0<1>:d    r14.0<1;1,0>:d    128:w             {I@1}
(W)     add (8|M0)               r16.0<1>:d    r15.0<1;1,0>:d    128:w             {I@1}
(W)     add (8|M0)               r17.0<1>:d    r16.0<1;1,0>:d    128:w             {I@1}
(W)     add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    128:w             {I@1}
(W)     add (8|M0)               r19.0<1>:d    r18.0<1;1,0>:d    128:w             {I@1}
        sync.allrd                           null
        sync.allwr                           null
(W)     send.ugm (8|M0)          r32      r12     null:0  a0.0        0x22403500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r36      r13     null:0  a0.0        0x22403500           {ExBSO,A@1,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r40      r14     null:0  a0.0        0x22403500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r44      r15     null:0  a0.0        0x22403500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r48      r16     null:0  a0.0        0x22403500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r52      r17     null:0  a0.0        0x22403500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r56      r18     null:0  a0.0        0x22403500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r60      r19     null:0  a0.0        0x22403500           {ExBSO,A@1,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (8|M0)               r98.0<1>:f    0.0:f
(W)     mov (8|M0)               r99.0<1>:f    0.0:f
(W)     mov (8|M0)               r100.0<1>:f   0.0:f
(W)     mov (8|M0)               r101.0<1>:f   0.0:f
(W)     mov (8|M0)               r102.0<1>:f   0.0:f
(W)     mov (8|M0)               r103.0<1>:f   0.0:f
(W)     mov (8|M0)               r104.0<1>:f   0.0:f
(W)     mov (8|M0)               r105.0<1>:f   0.0:f
(W)     mov (8|M0)               r106.0<1>:f   0.0:f
(W)     mov (8|M0)               r107.0<1>:f   0.0:f
(W)     mov (8|M0)               r108.0<1>:f   0.0:f
(W)     mov (8|M0)               r109.0<1>:f   0.0:f
(W)     mov (8|M0)               r110.0<1>:f   0.0:f
(W)     mov (8|M0)               r111.0<1>:f   0.0:f
(W)     mov (8|M0)               r112.0<1>:f   0.0:f
(W)     mov (8|M0)               r113.0<1>:f   0.0:f
(W)     mov (8|M0)               r119.0<1>:f   -inf:f
(W)     mov (8|M0)               r120.0<1>:f   0.0:f
LChunk:
        sync.allwr                           null
        sync.allrd                           null
(W)     shl (1|M0)               r8.1<1>:d     r7.3<0;1,0>:d     6:w               {A@1}
(W)     add (1|M0)               r8.0<1>:d     r7.2<0;1,0>:d     -r8.1<0;1,0>:d    {I@1}
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:d     r8.0<0;1,0>:d     64:w              {I@1}
// The chunk's cell positions, r24-r31, then in key bytes. A short chunk repeats its last position, which keeps every address valid.
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                     {A@1}
(W)     cmp (1|M0)    (eq)f0.0   null<1>:d     r8.0<0;1,0>:d     64:w              {A@1}
(W&~f0.0) jmpi                               LShortCells
(W)     shl (1|M0)               r9.2<1>:d     r8.1<0;1,0>:d     2:w               {A@1}
(W)     add (1|M0)               r9.3<1>:d     r7.6<0;1,0>:d     4:w               {A@1}
(W)     add (1|M0)               r121.0<1>:d   r9.2<0;1,0>:d     r9.3<0;1,0>:d     {I@1}
(W)     send.ugm (1|M0)          r24      r121    null:0  a0.0        0x2280F500           {ExBSO,A@1,$0} // wr:1+0, rd:8; load.ugm.d32x64t.a32.bss[a0.0]
(W)     jmpi                                 LCells
LShortCells:
(W)     add (1|M0)               r9.2<1>:d     r8.1<0;1,0>:d     1:w               {A@1}
(W)     add (1|M0)               r9.3<1>:d     r8.0<0;1,0>:d     -1:w              {A@1}
(W)     shl (1|M0)               r9.2<1>:d     r9.2<0;1,0>:d     2:w               {I@2}
(W)     add (1|M0)               r9.2<1>:d     r9.2<0;1,0>:d     r7.6<0;1,0>:d     {I@1}
(W)     sel (8|M0)    (lt)f0.1   r12.0<1>:d    r11.0<1;1,0>:d    r9.3<0;1,0>:d     {I@2}
(W)     add (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    8:w               {A@1}
(W)     add (8|M0)               r14.0<1>:d    r11.0<1;1,0>:d    16:w              {A@1}
(W)     add (8|M0)               r15.0<1>:d    r11.0<1;1,0>:d    24:w              {A@1}
(W)     add (8|M0)               r16.0<1>:d    r11.0<1;1,0>:d    32:w              {A@1}
(W)     add (8|M0)               r17.0<1>:d    r11.0<1;1,0>:d    40:w              {A@1}
(W)     add (8|M0)               r18.0<1>:d    r11.0<1;1,0>:d    48:w              {A@1}
(W)     add (8|M0)               r19.0<1>:d    r11.0<1;1,0>:d    56:w              {A@1}
(W)     sel (8|M0)    (lt)f0.1   r13.0<1>:d    r13.0<1;1,0>:d    r9.3<0;1,0>:d     {I@7}
(W)     sel (8|M0)    (lt)f0.1   r14.0<1>:d    r14.0<1;1,0>:d    r9.3<0;1,0>:d     {I@7}
(W)     sel (8|M0)    (lt)f0.1   r15.0<1>:d    r15.0<1;1,0>:d    r9.3<0;1,0>:d     {I@7}
(W)     sel (8|M0)    (lt)f0.1   r16.0<1>:d    r16.0<1;1,0>:d    r9.3<0;1,0>:d     {I@7}
(W)     sel (8|M0)    (lt)f0.1   r17.0<1>:d    r17.0<1;1,0>:d    r9.3<0;1,0>:d     {I@7}
(W)     sel (8|M0)    (lt)f0.1   r18.0<1>:d    r18.0<1;1,0>:d    r9.3<0;1,0>:d     {I@7}
(W)     sel (8|M0)    (lt)f0.1   r19.0<1>:d    r19.0<1;1,0>:d    r9.3<0;1,0>:d     {I@7}
(W)     shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    2:w               {I@7}
(W)     shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {I@7}
(W)     shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {I@7}
(W)     shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    2:w               {I@7}
(W)     shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    2:w               {I@7}
(W)     shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    2:w               {I@7}
(W)     shl (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    2:w               {I@7}
(W)     shl (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    2:w               {I@7}
(W)     add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    r9.2<0;1,0>:d     {I@7}
(W)     add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    r9.2<0;1,0>:d     {I@7}
(W)     add (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    r9.2<0;1,0>:d     {I@7}
(W)     add (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    r9.2<0;1,0>:d     {I@7}
(W)     add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    r9.2<0;1,0>:d     {I@7}
(W)     add (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    r9.2<0;1,0>:d     {I@7}
(W)     add (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    r9.2<0;1,0>:d     {I@7}
(W)     add (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    r9.2<0;1,0>:d     {I@7}
(W)     send.ugm (8|M0)          r24      r12     null:0  a0.0        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r25      r13     null:0  a0.0        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r26      r14     null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r27      r15     null:0  a0.0        0x22100500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r28      r16     null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r29      r17     null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r30      r18     null:0  a0.0        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r31      r19     null:0  a0.0        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
LCells:
        sync.allwr                           null
        sync.allrd                           null
// Position * key heads * 1024 bytes: the key heads as a word.
(W)     mul (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    r5.6<0;1,0>:uw    {A@1}
(W)     mul (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    r5.6<0;1,0>:uw    {A@1}
(W)     mul (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    r5.6<0;1,0>:uw    {A@1}
(W)     mul (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    r5.6<0;1,0>:uw    {A@1}
(W)     mul (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    r5.6<0;1,0>:uw    {A@1}
(W)     mul (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    r5.6<0;1,0>:uw    {A@1}
(W)     mul (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    r5.6<0;1,0>:uw    {A@1}
(W)     mul (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    r5.6<0;1,0>:uw    {A@1}
(W)     shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    10:w              {A@1}
(W)     shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    10:w              {I@7}
(W)     shl (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    10:w              {I@7}
(W)     shl (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    10:w              {I@7}
(W)     shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    10:w              {I@7}
(W)     shl (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    10:w              {I@7}
(W)     shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    10:w              {I@7}
(W)     shl (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    10:w              {I@7}
// The thread's 32 keys of the chunk, r20-r23, its number of loops of eight, and the addresses of its score stores.
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r8.3<0;1,0>:d     1:w               {A@1}
(f1.0)  sel (8|M0)               r20.0<1>:ud   r28.0<1;1,0>:ud   r24.0<1;1,0>:ud   {A@1}
(f1.0)  sel (8|M0)               r21.0<1>:ud   r29.0<1;1,0>:ud   r25.0<1;1,0>:ud
(f1.0)  sel (8|M0)               r22.0<1>:ud   r30.0<1;1,0>:ud   r26.0<1;1,0>:ud
(f1.0)  sel (8|M0)               r23.0<1>:ud   r31.0<1;1,0>:ud   r27.0<1;1,0>:ud
(W)     shl (1|M0)               r9.2<1>:d     r8.3<0;1,0>:d     5:w               {A@1}
(W)     add (1|M0)               r8.4<1>:d     r8.0<0;1,0>:d     -r9.2<0;1,0>:d    {I@1}
(W)     sel (1|M0)    (ge)f0.1   r8.4<1>:d     r8.4<0;1,0>:d     0:w               {I@1}
(W)     sel (1|M0)    (lt)f0.1   r8.4<1>:d     r8.4<0;1,0>:d     32:w              {I@1}
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     7:w               {I@1}
(W)     shr (1|M0)               r8.4<1>:ud    r8.4<0;1,0>:ud    3:w               {I@1}
(W)     shl (1|M0)               r9.2<1>:d     r8.3<0;1,0>:d     13:w              {A@1}
(W)     shl (1|M0)               r9.3<1>:d     r8.2<0;1,0>:d     5:w               {A@1}
(W)     add (1|M0)               r9.2<1>:d     r9.2<0;1,0>:d     r9.3<0;1,0>:d     {I@1}
(W)     add (1|M0)               r122.0<1>:d   r9.2<0;1,0>:d     -1024:w           {I@1}
(W)     add (1|M0)               r123.0<1>:d   r9.2<0;1,0>:d     -768:w
(W)     add (1|M0)               r124.0<1>:d   r9.2<0;1,0>:d     -512:w
(W)     add (1|M0)               r125.0<1>:d   r9.2<0;1,0>:d     -256:w
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                     {A@1}
(W)     cmp (1|M0)    (eq)f0.0   null<1>:d     r8.4<0;1,0>:d     0:w               {A@1}
(W&f0.0) jmpi                                LScored
(W)     add (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    r20.0<0;1,0>:d    {A@1}
(W)     add (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    r20.1<0;1,0>:d
(W)     add (8|M0)               r14.0<1>:d    r10.0<1;1,0>:d    r20.2<0;1,0>:d
(W)     add (8|M0)               r15.0<1>:d    r10.0<1;1,0>:d    r20.3<0;1,0>:d
(W)     add (8|M0)               r16.0<1>:d    r10.0<1;1,0>:d    r20.4<0;1,0>:d
(W)     add (8|M0)               r17.0<1>:d    r10.0<1;1,0>:d    r20.5<0;1,0>:d
(W)     add (8|M0)               r18.0<1>:d    r10.0<1;1,0>:d    r20.6<0;1,0>:d
(W)     add (8|M0)               r19.0<1>:d    r10.0<1;1,0>:d    r20.7<0;1,0>:d
(W)     send.ugm (8|M0)          r66      r12     null:0  a0.0        0x22403500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r70      r13     null:0  a0.0        0x22403500           {ExBSO,A@1,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r74      r14     null:0  a0.0        0x22403500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r78      r15     null:0  a0.0        0x22403500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r82      r16     null:0  a0.0        0x22403500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r86      r17     null:0  a0.0        0x22403500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r90      r18     null:0  a0.0        0x22403500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     send.ugm (8|M0)          r94      r19     null:0  a0.0        0x22403500           {ExBSO,A@1,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
LScore:
// Eight keys. f1.1: another loop follows, so the next eight rows are asked for as each row has been used.
(W)     cmp (8|M0)    (gt)f1.1   null<1>:d     r8.4<0;1,0>:d     1:w               {A@1}
// Key 0: rows r66-r69, score r114.
        sync.nop                             null                             {$0.dst}
        sync.nop                             null                             {$8.src}
(W)     mov (8|M0)               r114.0<1>:f   0.0:f
(W)     add (1|M0)               r122.0<1>:d   r122.0<0;1,0>:d   1024:w            {A@1}
(W)     mul (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    r69.0<0;1,0>:f    {A@1}
(W)     mul (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:f    r69.1<0;1,0>:f
(W)     mul (8|M0)               acc2.0<1>:f   r43.0<1;1,0>:f    r69.2<0;1,0>:f
(W)     mul (8|M0)               acc3.0<1>:f   r47.0<1;1,0>:f    r69.3<0;1,0>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r68.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r68.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r68.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r68.3<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r67.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r37.0<1;0>:f      r67.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r41.0<1;0>:f      r67.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:f      r67.3<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r66.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r36.0<1;0>:f      r66.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r66.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r44.0<1;0>:f      r66.3<0>:f       {F@4}
(W)     add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc0.0<1;1,0>:f   {F@4}
(W)     add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc1.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc2.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc3.0<1;1,0>:f   {F@1}
(W)     mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r69.4<0;1,0>:f
(W)     mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r69.5<0;1,0>:f
(W)     mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r69.6<0;1,0>:f
(W)     mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r69.7<0;1,0>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r68.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r68.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r58.0<1;0>:f      r68.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r68.7<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r49.0<1;0>:f      r67.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r67.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r57.0<1;0>:f      r67.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r61.0<1;0>:f      r67.7<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r66.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r66.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r66.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r66.7<0>:f       {F@4}
(W&f1.1) add (8|M0)              r12.0<1>:d    r10.0<1;1,0>:d    r21.0<0;1,0>:d    {A@1}
(W&f1.1) send.ugm (8|M0)         r66      r12     null:0  a0.0        0x22403500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc0.0<1;1,0>:f   {F@4}
(W)     add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc1.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc2.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc3.0<1;1,0>:f   {F@1}
(W)     send.slm (1|M0)          null     r122    r114:1  0x0         0x0200B704           {A@1,$8} // wr:1+1, rd:0; store.slm.d64x4t.a32
// Key 1: rows r70-r73, score r115.
        sync.nop                             null                             {$1.dst}
        sync.nop                             null                             {$9.src}
(W)     mov (8|M0)               r115.0<1>:f   0.0:f
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   1024:w            {A@1}
(W)     mul (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    r73.0<0;1,0>:f    {A@1}
(W)     mul (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:f    r73.1<0;1,0>:f
(W)     mul (8|M0)               acc2.0<1>:f   r43.0<1;1,0>:f    r73.2<0;1,0>:f
(W)     mul (8|M0)               acc3.0<1>:f   r47.0<1;1,0>:f    r73.3<0;1,0>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r72.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r72.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r72.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r72.3<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r71.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r37.0<1;0>:f      r71.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r41.0<1;0>:f      r71.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:f      r71.3<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r70.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r36.0<1;0>:f      r70.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r70.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r44.0<1;0>:f      r70.3<0>:f       {F@4}
(W)     add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc0.0<1;1,0>:f   {F@4}
(W)     add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc1.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc2.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc3.0<1;1,0>:f   {F@1}
(W)     mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r73.4<0;1,0>:f
(W)     mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r73.5<0;1,0>:f
(W)     mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r73.6<0;1,0>:f
(W)     mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r73.7<0;1,0>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r72.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r72.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r58.0<1;0>:f      r72.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r72.7<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r49.0<1;0>:f      r71.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r71.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r57.0<1;0>:f      r71.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r61.0<1;0>:f      r71.7<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r70.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r70.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r70.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r70.7<0>:f       {F@4}
(W&f1.1) add (8|M0)              r13.0<1>:d    r10.0<1;1,0>:d    r21.1<0;1,0>:d    {A@1}
(W&f1.1) send.ugm (8|M0)         r70      r13     null:0  a0.0        0x22403500           {ExBSO,A@1,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc0.0<1;1,0>:f   {F@4}
(W)     add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc1.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc2.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc3.0<1;1,0>:f   {F@1}
(W)     send.slm (1|M0)          null     r123    r115:1  0x0         0x0200B704           {A@1,$9} // wr:1+1, rd:0; store.slm.d64x4t.a32
// Key 2: rows r74-r77, score r116.
        sync.nop                             null                             {$2.dst}
        sync.nop                             null                             {$10.src}
(W)     mov (8|M0)               r116.0<1>:f   0.0:f
(W)     add (1|M0)               r124.0<1>:d   r124.0<0;1,0>:d   1024:w            {A@1}
(W)     mul (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    r77.0<0;1,0>:f    {A@1}
(W)     mul (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:f    r77.1<0;1,0>:f
(W)     mul (8|M0)               acc2.0<1>:f   r43.0<1;1,0>:f    r77.2<0;1,0>:f
(W)     mul (8|M0)               acc3.0<1>:f   r47.0<1;1,0>:f    r77.3<0;1,0>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r76.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r76.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r76.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r76.3<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r75.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r37.0<1;0>:f      r75.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r41.0<1;0>:f      r75.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:f      r75.3<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r74.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r36.0<1;0>:f      r74.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r74.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r44.0<1;0>:f      r74.3<0>:f       {F@4}
(W)     add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc0.0<1;1,0>:f   {F@4}
(W)     add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc1.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc2.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc3.0<1;1,0>:f   {F@1}
(W)     mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r77.4<0;1,0>:f
(W)     mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r77.5<0;1,0>:f
(W)     mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r77.6<0;1,0>:f
(W)     mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r77.7<0;1,0>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r76.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r76.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r58.0<1;0>:f      r76.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r76.7<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r49.0<1;0>:f      r75.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r75.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r57.0<1;0>:f      r75.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r61.0<1;0>:f      r75.7<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r74.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r74.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r74.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r74.7<0>:f       {F@4}
(W&f1.1) add (8|M0)              r14.0<1>:d    r10.0<1;1,0>:d    r21.2<0;1,0>:d    {A@1}
(W&f1.1) send.ugm (8|M0)         r74      r14     null:0  a0.0        0x22403500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc0.0<1;1,0>:f   {F@4}
(W)     add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc1.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc2.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc3.0<1;1,0>:f   {F@1}
(W)     send.slm (1|M0)          null     r124    r116:1  0x0         0x0200B704           {A@1,$10} // wr:1+1, rd:0; store.slm.d64x4t.a32
// Key 3: rows r78-r81, score r117.
        sync.nop                             null                             {$3.dst}
        sync.nop                             null                             {$11.src}
(W)     mov (8|M0)               r117.0<1>:f   0.0:f
(W)     add (1|M0)               r125.0<1>:d   r125.0<0;1,0>:d   1024:w            {A@1}
(W)     mul (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    r81.0<0;1,0>:f    {A@1}
(W)     mul (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:f    r81.1<0;1,0>:f
(W)     mul (8|M0)               acc2.0<1>:f   r43.0<1;1,0>:f    r81.2<0;1,0>:f
(W)     mul (8|M0)               acc3.0<1>:f   r47.0<1;1,0>:f    r81.3<0;1,0>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r80.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r80.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r80.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r80.3<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r79.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r37.0<1;0>:f      r79.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r41.0<1;0>:f      r79.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:f      r79.3<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r78.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r36.0<1;0>:f      r78.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r78.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r44.0<1;0>:f      r78.3<0>:f       {F@4}
(W)     add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc0.0<1;1,0>:f   {F@4}
(W)     add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc1.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc2.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc3.0<1;1,0>:f   {F@1}
(W)     mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r81.4<0;1,0>:f
(W)     mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r81.5<0;1,0>:f
(W)     mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r81.6<0;1,0>:f
(W)     mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r81.7<0;1,0>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r80.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r80.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r58.0<1;0>:f      r80.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r80.7<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r49.0<1;0>:f      r79.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r79.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r57.0<1;0>:f      r79.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r61.0<1;0>:f      r79.7<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r78.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r78.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r78.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r78.7<0>:f       {F@4}
(W&f1.1) add (8|M0)              r15.0<1>:d    r10.0<1;1,0>:d    r21.3<0;1,0>:d    {A@1}
(W&f1.1) send.ugm (8|M0)         r78      r15     null:0  a0.0        0x22403500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc0.0<1;1,0>:f   {F@4}
(W)     add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc1.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc2.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc3.0<1;1,0>:f   {F@1}
(W)     send.slm (1|M0)          null     r125    r117:1  0x0         0x0200B704           {A@1,$11} // wr:1+1, rd:0; store.slm.d64x4t.a32
// Key 4: rows r82-r85, score r114.
        sync.nop                             null                             {$4.dst}
        sync.nop                             null                             {$8.src}
(W)     mov (8|M0)               r114.0<1>:f   0.0:f
(W)     add (1|M0)               r122.0<1>:d   r122.0<0;1,0>:d   1024:w            {A@1}
(W)     mul (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    r85.0<0;1,0>:f    {A@1}
(W)     mul (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:f    r85.1<0;1,0>:f
(W)     mul (8|M0)               acc2.0<1>:f   r43.0<1;1,0>:f    r85.2<0;1,0>:f
(W)     mul (8|M0)               acc3.0<1>:f   r47.0<1;1,0>:f    r85.3<0;1,0>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r84.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r84.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r84.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r84.3<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r83.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r37.0<1;0>:f      r83.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r41.0<1;0>:f      r83.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:f      r83.3<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r82.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r36.0<1;0>:f      r82.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r82.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r44.0<1;0>:f      r82.3<0>:f       {F@4}
(W)     add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc0.0<1;1,0>:f   {F@4}
(W)     add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc1.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc2.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc3.0<1;1,0>:f   {F@1}
(W)     mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r85.4<0;1,0>:f
(W)     mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r85.5<0;1,0>:f
(W)     mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r85.6<0;1,0>:f
(W)     mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r85.7<0;1,0>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r84.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r84.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r58.0<1;0>:f      r84.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r84.7<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r49.0<1;0>:f      r83.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r83.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r57.0<1;0>:f      r83.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r61.0<1;0>:f      r83.7<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r82.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r82.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r82.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r82.7<0>:f       {F@4}
(W&f1.1) add (8|M0)              r16.0<1>:d    r10.0<1;1,0>:d    r21.4<0;1,0>:d    {A@1}
(W&f1.1) send.ugm (8|M0)         r82      r16     null:0  a0.0        0x22403500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc0.0<1;1,0>:f   {F@4}
(W)     add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc1.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc2.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   acc3.0<1;1,0>:f   {F@1}
(W)     send.slm (1|M0)          null     r122    r114:1  0x0         0x0200B704           {A@1,$8} // wr:1+1, rd:0; store.slm.d64x4t.a32
// Key 5: rows r86-r89, score r115.
        sync.nop                             null                             {$5.dst}
        sync.nop                             null                             {$9.src}
(W)     mov (8|M0)               r115.0<1>:f   0.0:f
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   1024:w            {A@1}
(W)     mul (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    r89.0<0;1,0>:f    {A@1}
(W)     mul (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:f    r89.1<0;1,0>:f
(W)     mul (8|M0)               acc2.0<1>:f   r43.0<1;1,0>:f    r89.2<0;1,0>:f
(W)     mul (8|M0)               acc3.0<1>:f   r47.0<1;1,0>:f    r89.3<0;1,0>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r88.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r88.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r88.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r88.3<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r87.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r37.0<1;0>:f      r87.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r41.0<1;0>:f      r87.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:f      r87.3<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r86.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r36.0<1;0>:f      r86.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r86.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r44.0<1;0>:f      r86.3<0>:f       {F@4}
(W)     add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc0.0<1;1,0>:f   {F@4}
(W)     add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc1.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc2.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc3.0<1;1,0>:f   {F@1}
(W)     mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r89.4<0;1,0>:f
(W)     mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r89.5<0;1,0>:f
(W)     mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r89.6<0;1,0>:f
(W)     mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r89.7<0;1,0>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r88.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r88.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r58.0<1;0>:f      r88.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r88.7<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r49.0<1;0>:f      r87.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r87.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r57.0<1;0>:f      r87.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r61.0<1;0>:f      r87.7<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r86.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r86.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r86.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r86.7<0>:f       {F@4}
(W&f1.1) add (8|M0)              r17.0<1>:d    r10.0<1;1,0>:d    r21.5<0;1,0>:d    {A@1}
(W&f1.1) send.ugm (8|M0)         r86      r17     null:0  a0.0        0x22403500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc0.0<1;1,0>:f   {F@4}
(W)     add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc1.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc2.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   acc3.0<1;1,0>:f   {F@1}
(W)     send.slm (1|M0)          null     r123    r115:1  0x0         0x0200B704           {A@1,$9} // wr:1+1, rd:0; store.slm.d64x4t.a32
// Key 6: rows r90-r93, score r116.
        sync.nop                             null                             {$6.dst}
        sync.nop                             null                             {$10.src}
(W)     mov (8|M0)               r116.0<1>:f   0.0:f
(W)     add (1|M0)               r124.0<1>:d   r124.0<0;1,0>:d   1024:w            {A@1}
(W)     mul (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    r93.0<0;1,0>:f    {A@1}
(W)     mul (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:f    r93.1<0;1,0>:f
(W)     mul (8|M0)               acc2.0<1>:f   r43.0<1;1,0>:f    r93.2<0;1,0>:f
(W)     mul (8|M0)               acc3.0<1>:f   r47.0<1;1,0>:f    r93.3<0;1,0>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r92.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r92.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r92.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r92.3<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r91.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r37.0<1;0>:f      r91.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r41.0<1;0>:f      r91.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:f      r91.3<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r90.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r36.0<1;0>:f      r90.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r90.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r44.0<1;0>:f      r90.3<0>:f       {F@4}
(W)     add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc0.0<1;1,0>:f   {F@4}
(W)     add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc1.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc2.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc3.0<1;1,0>:f   {F@1}
(W)     mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r93.4<0;1,0>:f
(W)     mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r93.5<0;1,0>:f
(W)     mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r93.6<0;1,0>:f
(W)     mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r93.7<0;1,0>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r92.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r92.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r58.0<1;0>:f      r92.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r92.7<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r49.0<1;0>:f      r91.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r91.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r57.0<1;0>:f      r91.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r61.0<1;0>:f      r91.7<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r90.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r90.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r90.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r90.7<0>:f       {F@4}
(W&f1.1) add (8|M0)              r18.0<1>:d    r10.0<1;1,0>:d    r21.6<0;1,0>:d    {A@1}
(W&f1.1) send.ugm (8|M0)         r90      r18     null:0  a0.0        0x22403500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc0.0<1;1,0>:f   {F@4}
(W)     add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc1.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc2.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   acc3.0<1;1,0>:f   {F@1}
(W)     send.slm (1|M0)          null     r124    r116:1  0x0         0x0200B704           {A@1,$10} // wr:1+1, rd:0; store.slm.d64x4t.a32
// Key 7: rows r94-r97, score r117.
        sync.nop                             null                             {$7.dst}
        sync.nop                             null                             {$11.src}
(W)     mov (8|M0)               r117.0<1>:f   0.0:f
(W)     add (1|M0)               r125.0<1>:d   r125.0<0;1,0>:d   1024:w            {A@1}
(W)     mul (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    r97.0<0;1,0>:f    {A@1}
(W)     mul (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:f    r97.1<0;1,0>:f
(W)     mul (8|M0)               acc2.0<1>:f   r43.0<1;1,0>:f    r97.2<0;1,0>:f
(W)     mul (8|M0)               acc3.0<1>:f   r47.0<1;1,0>:f    r97.3<0;1,0>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r96.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r96.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r96.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r96.3<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r95.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r37.0<1;0>:f      r95.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r41.0<1;0>:f      r95.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:f      r95.3<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r94.0<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r36.0<1;0>:f      r94.1<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r94.2<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r44.0<1;0>:f      r94.3<0>:f       {F@4}
(W)     add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc0.0<1;1,0>:f   {F@4}
(W)     add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc1.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc2.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc3.0<1;1,0>:f   {F@1}
(W)     mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r97.4<0;1,0>:f
(W)     mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r97.5<0;1,0>:f
(W)     mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r97.6<0;1,0>:f
(W)     mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r97.7<0;1,0>:f
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r96.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r96.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r58.0<1;0>:f      r96.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r96.7<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r49.0<1;0>:f      r95.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r95.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r57.0<1;0>:f      r95.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r61.0<1;0>:f      r95.7<0>:f       {F@4}
(W)     mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r94.4<0>:f       {F@4}
(W)     mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r94.5<0>:f       {F@4}
(W)     mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r94.6<0>:f       {F@4}
(W)     mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r60.0<1;0>:f      r94.7<0>:f       {F@4}
(W&f1.1) add (8|M0)              r19.0<1>:d    r10.0<1;1,0>:d    r21.7<0;1,0>:d    {A@1}
(W&f1.1) send.ugm (8|M0)         r94      r19     null:0  a0.0        0x22403500           {ExBSO,A@1,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc0.0<1;1,0>:f   {F@4}
(W)     add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc1.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc2.0<1;1,0>:f   {F@1}
(W)     add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc3.0<1;1,0>:f   {F@1}
(W)     send.slm (1|M0)          null     r125    r117:1  0x0         0x0200B704           {A@1,$11} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     mov (8|M0)               r20.0<1>:ud   r21.0<1;1,0>:ud                   {A@1}
(W)     mov (8|M0)               r21.0<1>:ud   r22.0<1;1,0>:ud                   {A@1}
(W)     mov (8|M0)               r22.0<1>:ud   r23.0<1;1,0>:ud                   {A@1}
(W)     add (1|M0)               r8.4<1>:d     r8.4<0;1,0>:d     -1:w              {A@1}
(W)     cmp (1|M0)    (gt)f0.0   null<1>:d     r8.4<0;1,0>:d     0:w               {I@1}
(W&f0.0) jmpi                                LScore
LScored:
        sync.allwr                           null
        sync.allrd                           null
(W)     send.slm (1|M0)          r2       r4      null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud
(W)     mov (2|M0)               r3.10<1>:ub   r4.11<0;1,0>:ub                   {I@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                    {$14.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r7.7<0;1,0>:ud    8:w               {A@1}
(W&~f0.0) jmpi                               LMaxed
// Threads 0-7, class t: keys t + 8 j. A slot's eight rows are added as the shipped lane reduction did:
// ((L0+L4) + (L2+L6)) + ((L1+L5) + (L3+L7)), then times 1/16. The scores go to r12-r19.
(W)     shl (1|M0)               r122.0<1>:d   r7.7<0;1,0>:d     8:w               {A@1}
(W)     add (1|M0)               r123.0<1>:d   r122.0<0;1,0>:d   2048:w            {I@1}
(W)     add (1|M0)               r124.0<1>:d   r122.0<0;1,0>:d   4096:w
(W)     add (1|M0)               r125.0<1>:d   r122.0<0;1,0>:d   6144:w
(W)     send.slm (1|M0)          r66      r122    null:0  0x0            0x0280F500           {A@1,$0} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r74      r123    null:0  0x0            0x0280F500           {A@1,$1} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r82      r124    null:0  0x0            0x0280F500           {A@1,$2} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r90      r125    null:0  0x0            0x0280F500           {A@1,$3} // wr:1+0, rd:8; load.slm.d32x64t.a32
        sync.nop                             null                             {$0.dst}
(W)     add (8|M0)               r66.0<1>:f    r66.0<1;1,0>:f    r70.0<1;1,0>:f
(W)     add (8|M0)               r68.0<1>:f    r68.0<1;1,0>:f    r72.0<1;1,0>:f
(W)     add (8|M0)               r67.0<1>:f    r67.0<1;1,0>:f    r71.0<1;1,0>:f
(W)     add (8|M0)               r69.0<1>:f    r69.0<1;1,0>:f    r73.0<1;1,0>:f
(W)     add (8|M0)               r66.0<1>:f    r66.0<1;1,0>:f    r68.0<1;1,0>:f    {F@3}
(W)     add (8|M0)               r67.0<1>:f    r67.0<1;1,0>:f    r69.0<1;1,0>:f    {F@2}
(W)     add (8|M0)               r66.0<1>:f    r66.0<1;1,0>:f    r67.0<1;1,0>:f    {F@1}
(W)     mul (8|M0)               r12.0<1>:f    r66.0<1;1,0>:f    0.0625:f          {F@1}
        sync.nop                             null                             {$1.dst}
(W)     add (8|M0)               r74.0<1>:f    r74.0<1;1,0>:f    r78.0<1;1,0>:f
(W)     add (8|M0)               r76.0<1>:f    r76.0<1;1,0>:f    r80.0<1;1,0>:f
(W)     add (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r79.0<1;1,0>:f
(W)     add (8|M0)               r77.0<1>:f    r77.0<1;1,0>:f    r81.0<1;1,0>:f
(W)     add (8|M0)               r74.0<1>:f    r74.0<1;1,0>:f    r76.0<1;1,0>:f    {F@3}
(W)     add (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r77.0<1;1,0>:f    {F@2}
(W)     add (8|M0)               r74.0<1>:f    r74.0<1;1,0>:f    r75.0<1;1,0>:f    {F@1}
(W)     mul (8|M0)               r13.0<1>:f    r74.0<1;1,0>:f    0.0625:f          {F@1}
        sync.nop                             null                             {$2.dst}
(W)     add (8|M0)               r82.0<1>:f    r82.0<1;1,0>:f    r86.0<1;1,0>:f
(W)     add (8|M0)               r84.0<1>:f    r84.0<1;1,0>:f    r88.0<1;1,0>:f
(W)     add (8|M0)               r83.0<1>:f    r83.0<1;1,0>:f    r87.0<1;1,0>:f
(W)     add (8|M0)               r85.0<1>:f    r85.0<1;1,0>:f    r89.0<1;1,0>:f
(W)     add (8|M0)               r82.0<1>:f    r82.0<1;1,0>:f    r84.0<1;1,0>:f    {F@3}
(W)     add (8|M0)               r83.0<1>:f    r83.0<1;1,0>:f    r85.0<1;1,0>:f    {F@2}
(W)     add (8|M0)               r82.0<1>:f    r82.0<1;1,0>:f    r83.0<1;1,0>:f    {F@1}
(W)     mul (8|M0)               r14.0<1>:f    r82.0<1;1,0>:f    0.0625:f          {F@1}
        sync.nop                             null                             {$3.dst}
(W)     add (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r94.0<1;1,0>:f
(W)     add (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r96.0<1;1,0>:f
(W)     add (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    r95.0<1;1,0>:f
(W)     add (8|M0)               r93.0<1>:f    r93.0<1;1,0>:f    r97.0<1;1,0>:f
(W)     add (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r92.0<1;1,0>:f    {F@3}
(W)     add (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    r93.0<1;1,0>:f    {F@2}
(W)     add (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r91.0<1;1,0>:f    {F@1}
(W)     mul (8|M0)               r15.0<1>:f    r90.0<1;1,0>:f    0.0625:f          {F@1}
(W)     add (1|M0)               r122.0<1>:d   r122.0<0;1,0>:d   8192:w            {A@1}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   8192:w            {A@1}
(W)     add (1|M0)               r124.0<1>:d   r124.0<0;1,0>:d   8192:w            {A@1}
(W)     add (1|M0)               r125.0<1>:d   r125.0<0;1,0>:d   8192:w            {A@1}
(W)     send.slm (1|M0)          r66      r122    null:0  0x0            0x0280F500           {A@1,$0} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r74      r123    null:0  0x0            0x0280F500           {A@1,$1} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r82      r124    null:0  0x0            0x0280F500           {A@1,$2} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r90      r125    null:0  0x0            0x0280F500           {A@1,$3} // wr:1+0, rd:8; load.slm.d32x64t.a32
        sync.nop                             null                             {$0.dst}
(W)     add (8|M0)               r66.0<1>:f    r66.0<1;1,0>:f    r70.0<1;1,0>:f
(W)     add (8|M0)               r68.0<1>:f    r68.0<1;1,0>:f    r72.0<1;1,0>:f
(W)     add (8|M0)               r67.0<1>:f    r67.0<1;1,0>:f    r71.0<1;1,0>:f
(W)     add (8|M0)               r69.0<1>:f    r69.0<1;1,0>:f    r73.0<1;1,0>:f
(W)     add (8|M0)               r66.0<1>:f    r66.0<1;1,0>:f    r68.0<1;1,0>:f    {F@3}
(W)     add (8|M0)               r67.0<1>:f    r67.0<1;1,0>:f    r69.0<1;1,0>:f    {F@2}
(W)     add (8|M0)               r66.0<1>:f    r66.0<1;1,0>:f    r67.0<1;1,0>:f    {F@1}
(W)     mul (8|M0)               r16.0<1>:f    r66.0<1;1,0>:f    0.0625:f          {F@1}
        sync.nop                             null                             {$1.dst}
(W)     add (8|M0)               r74.0<1>:f    r74.0<1;1,0>:f    r78.0<1;1,0>:f
(W)     add (8|M0)               r76.0<1>:f    r76.0<1;1,0>:f    r80.0<1;1,0>:f
(W)     add (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r79.0<1;1,0>:f
(W)     add (8|M0)               r77.0<1>:f    r77.0<1;1,0>:f    r81.0<1;1,0>:f
(W)     add (8|M0)               r74.0<1>:f    r74.0<1;1,0>:f    r76.0<1;1,0>:f    {F@3}
(W)     add (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r77.0<1;1,0>:f    {F@2}
(W)     add (8|M0)               r74.0<1>:f    r74.0<1;1,0>:f    r75.0<1;1,0>:f    {F@1}
(W)     mul (8|M0)               r17.0<1>:f    r74.0<1;1,0>:f    0.0625:f          {F@1}
        sync.nop                             null                             {$2.dst}
(W)     add (8|M0)               r82.0<1>:f    r82.0<1;1,0>:f    r86.0<1;1,0>:f
(W)     add (8|M0)               r84.0<1>:f    r84.0<1;1,0>:f    r88.0<1;1,0>:f
(W)     add (8|M0)               r83.0<1>:f    r83.0<1;1,0>:f    r87.0<1;1,0>:f
(W)     add (8|M0)               r85.0<1>:f    r85.0<1;1,0>:f    r89.0<1;1,0>:f
(W)     add (8|M0)               r82.0<1>:f    r82.0<1;1,0>:f    r84.0<1;1,0>:f    {F@3}
(W)     add (8|M0)               r83.0<1>:f    r83.0<1;1,0>:f    r85.0<1;1,0>:f    {F@2}
(W)     add (8|M0)               r82.0<1>:f    r82.0<1;1,0>:f    r83.0<1;1,0>:f    {F@1}
(W)     mul (8|M0)               r18.0<1>:f    r82.0<1;1,0>:f    0.0625:f          {F@1}
        sync.nop                             null                             {$3.dst}
(W)     add (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r94.0<1;1,0>:f
(W)     add (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r96.0<1;1,0>:f
(W)     add (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    r95.0<1;1,0>:f
(W)     add (8|M0)               r93.0<1>:f    r93.0<1;1,0>:f    r97.0<1;1,0>:f
(W)     add (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r92.0<1;1,0>:f    {F@3}
(W)     add (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    r93.0<1;1,0>:f    {F@2}
(W)     add (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r91.0<1;1,0>:f    {F@1}
(W)     mul (8|M0)               r19.0<1>:f    r90.0<1;1,0>:f    0.0625:f          {F@1}
// The class's keys within the chunk: (keys - t + 7) / 8. The others score -inf.
(W)     add (1|M0)               r8.6<1>:d     r8.0<0;1,0>:d     -r7.7<0;1,0>:d    {A@1}
(W)     add (1|M0)               r8.6<1>:d     r8.6<0;1,0>:d     7:w               {I@1}
(W)     shr (1|M0)               r8.6<1>:ud    r8.6<0;1,0>:ud    3:w               {I@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:d     r8.6<0;1,0>:d     0:w               {I@1}
(W&~f0.1) mov (8|M0)             r12.0<1>:f    -inf:f                              {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:d     r8.6<0;1,0>:d     1:w               {A@1}
(W&~f0.1) mov (8|M0)             r13.0<1>:f    -inf:f                              {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:d     r8.6<0;1,0>:d     2:w               {A@1}
(W&~f0.1) mov (8|M0)             r14.0<1>:f    -inf:f                              {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:d     r8.6<0;1,0>:d     3:w               {A@1}
(W&~f0.1) mov (8|M0)             r15.0<1>:f    -inf:f                              {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:d     r8.6<0;1,0>:d     4:w               {A@1}
(W&~f0.1) mov (8|M0)             r16.0<1>:f    -inf:f                              {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:d     r8.6<0;1,0>:d     5:w               {A@1}
(W&~f0.1) mov (8|M0)             r17.0<1>:f    -inf:f                              {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:d     r8.6<0;1,0>:d     6:w               {A@1}
(W&~f0.1) mov (8|M0)             r18.0<1>:f    -inf:f                              {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:d     r8.6<0;1,0>:d     7:w               {A@1}
(W&~f0.1) mov (8|M0)             r19.0<1>:f    -inf:f                              {A@1}
(W)     mov (8|M0)               r126.0<1>:f   -inf:f                              {A@1}
(W)     sel (8|M0)    (ge)f0.0   r126.0<1>:f   r126.0<1;1,0>:f   r12.0<1;1,0>:f    {A@1}
(W)     sel (8|M0)    (ge)f0.0   r126.0<1>:f   r126.0<1;1,0>:f   r13.0<1;1,0>:f    {A@1}
(W)     sel (8|M0)    (ge)f0.0   r126.0<1>:f   r126.0<1;1,0>:f   r14.0<1;1,0>:f    {A@1}
(W)     sel (8|M0)    (ge)f0.0   r126.0<1>:f   r126.0<1;1,0>:f   r15.0<1;1,0>:f    {A@1}
(W)     sel (8|M0)    (ge)f0.0   r126.0<1>:f   r126.0<1;1,0>:f   r16.0<1;1,0>:f    {A@1}
(W)     sel (8|M0)    (ge)f0.0   r126.0<1>:f   r126.0<1;1,0>:f   r17.0<1;1,0>:f    {A@1}
(W)     sel (8|M0)    (ge)f0.0   r126.0<1>:f   r126.0<1;1,0>:f   r18.0<1;1,0>:f    {A@1}
(W)     sel (8|M0)    (ge)f0.0   r126.0<1>:f   r126.0<1;1,0>:f   r19.0<1;1,0>:f    {A@1}
(W)     shl (1|M0)               r121.0<1>:d   r7.7<0;1,0>:d     8:w               {A@1}
(W)     add (1|M0)               r121.0<1>:d   r121.0<0;1,0>:d   2080:w            {I@1}
(W)     send.slm (1|M0)          null     r121    r126:1  0x0         0x0200B704           {A@1,$4} // wr:1+1, rd:0; store.slm.d64x4t.a32
LMaxed:
        sync.allwr                           null
        sync.allrd                           null
(W)     send.slm (1|M0)          r2       r4      null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud
(W)     mov (2|M0)               r3.10<1>:ub   r4.11<0;1,0>:ub                   {I@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                    {$14.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
// All threads: the chunk's maximum of the eight class maxima, halved with max as the shipped reduction, and the new peak.
(W)     mov (1|M0)               r66.0<1>:d    2080:w
(W)     mov (1|M0)               r67.0<1>:d    2336:w
(W)     mov (1|M0)               r68.0<1>:d    2592:w
(W)     mov (1|M0)               r69.0<1>:d    2848:w
(W)     mov (1|M0)               r70.0<1>:d    3104:w
(W)     mov (1|M0)               r71.0<1>:d    3360:w
(W)     mov (1|M0)               r72.0<1>:d    3616:w
(W)     mov (1|M0)               r73.0<1>:d    3872:w
(W)     send.slm (1|M0)          r74      r66     null:0  0x0            0x0210C500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r75      r67     null:0  0x0            0x0210C500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r76      r68     null:0  0x0            0x0210C500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r77      r69     null:0  0x0            0x0210C500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r78      r70     null:0  0x0            0x0210C500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r79      r71     null:0  0x0            0x0210C500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r80      r72     null:0  0x0            0x0210C500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r81      r73     null:0  0x0            0x0210C500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32x8t.a32
        sync.allwr                           null
(W)     sel (8|M0)    (ge)f0.0   r74.0<1>:f    r74.0<1;1,0>:f    r78.0<1;1,0>:f    {A@1}
(W)     sel (8|M0)    (ge)f0.0   r76.0<1>:f    r76.0<1;1,0>:f    r80.0<1;1,0>:f    {A@1}
(W)     sel (8|M0)    (ge)f0.0   r75.0<1>:f    r75.0<1;1,0>:f    r79.0<1;1,0>:f    {A@1}
(W)     sel (8|M0)    (ge)f0.0   r77.0<1>:f    r77.0<1;1,0>:f    r81.0<1;1,0>:f    {A@1}
(W)     sel (8|M0)    (ge)f0.0   r74.0<1>:f    r74.0<1;1,0>:f    r76.0<1;1,0>:f    {A@1}
(W)     sel (8|M0)    (ge)f0.0   r75.0<1>:f    r75.0<1;1,0>:f    r77.0<1;1,0>:f    {A@1}
(W)     sel (8|M0)    (ge)f0.0   r74.0<1>:f    r74.0<1;1,0>:f    r75.0<1;1,0>:f    {A@1}
(W)     sel (8|M0)    (ge)f0.0   r121.0<1>:f   r119.0<1;1,0>:f   r74.0<1;1,0>:f    {A@1}
(W)     add (8|M0)               r122.0<1>:f   r119.0<1;1,0>:f   -r121.0<1;1,0>:f  {A@1}
(W)     mul (8|M0)               r122.0<1>:f   r122.0<1;1,0>:f   1.442695e+00:f    {F@1}
        math.exp (8|M0)          r118.0<1>:f   r122.0<1;1,0>:f                     {@1,$9}
        sync.nop                             null                             {$9.dst}
(W)     mov (8|M0)               r119.0<1>:f   r121.0<1;1,0>:f                     {A@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r7.7<0;1,0>:ud    8:w               {A@1}
(W&~f0.0) jmpi                               LSummed
// Threads 0-7: weights of the class keys, their mass in key order, and the weights into slots 0-7 (row t of slot j).
(W)     add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    -r121.0<1;1,0>:f  {A@1}
(W)     add (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    -r121.0<1;1,0>:f
(W)     add (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    -r121.0<1;1,0>:f
(W)     add (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    -r121.0<1;1,0>:f
(W)     add (8|M0)               r16.0<1>:f    r16.0<1;1,0>:f    -r121.0<1;1,0>:f
(W)     add (8|M0)               r17.0<1>:f    r17.0<1;1,0>:f    -r121.0<1;1,0>:f
(W)     add (8|M0)               r18.0<1>:f    r18.0<1;1,0>:f    -r121.0<1;1,0>:f
(W)     add (8|M0)               r19.0<1>:f    r19.0<1;1,0>:f    -r121.0<1;1,0>:f
(W)     mul (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    1.442695e+00:f    {F@7}
(W)     mul (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    1.442695e+00:f    {F@7}
(W)     mul (8|M0)               r14.0<1>:f    r14.0<1;1,0>:f    1.442695e+00:f    {F@7}
(W)     mul (8|M0)               r15.0<1>:f    r15.0<1;1,0>:f    1.442695e+00:f    {F@7}
(W)     mul (8|M0)               r16.0<1>:f    r16.0<1;1,0>:f    1.442695e+00:f    {F@7}
(W)     mul (8|M0)               r17.0<1>:f    r17.0<1;1,0>:f    1.442695e+00:f    {F@7}
(W)     mul (8|M0)               r18.0<1>:f    r18.0<1;1,0>:f    1.442695e+00:f    {F@7}
(W)     mul (8|M0)               r19.0<1>:f    r19.0<1;1,0>:f    1.442695e+00:f    {F@7}
        sync.nop                             null                             {A@1}
        math.exp (8|M0)          r12.0<1>:f    r12.0<1;1,0>:f                      {$0}
        math.exp (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                      {$1}
        math.exp (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                      {$2}
        math.exp (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                      {$3}
        math.exp (8|M0)          r16.0<1>:f    r16.0<1;1,0>:f                      {$4}
        math.exp (8|M0)          r17.0<1>:f    r17.0<1;1,0>:f                      {$5}
        math.exp (8|M0)          r18.0<1>:f    r18.0<1;1,0>:f                      {$6}
        math.exp (8|M0)          r19.0<1>:f    r19.0<1;1,0>:f                      {$7}
        sync.allwr                           null
(W)     mov (8|M0)               r123.0<1>:f   0.0:f                               {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:d     r8.6<0;1,0>:d     0:w               {A@1}
(W&f0.1) add (8|M0)              r123.0<1>:f   r123.0<1;1,0>:f   r12.0<1;1,0>:f    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:d     r8.6<0;1,0>:d     1:w               {A@1}
(W&f0.1) add (8|M0)              r123.0<1>:f   r123.0<1;1,0>:f   r13.0<1;1,0>:f    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:d     r8.6<0;1,0>:d     2:w               {A@1}
(W&f0.1) add (8|M0)              r123.0<1>:f   r123.0<1;1,0>:f   r14.0<1;1,0>:f    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:d     r8.6<0;1,0>:d     3:w               {A@1}
(W&f0.1) add (8|M0)              r123.0<1>:f   r123.0<1;1,0>:f   r15.0<1;1,0>:f    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:d     r8.6<0;1,0>:d     4:w               {A@1}
(W&f0.1) add (8|M0)              r123.0<1>:f   r123.0<1;1,0>:f   r16.0<1;1,0>:f    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:d     r8.6<0;1,0>:d     5:w               {A@1}
(W&f0.1) add (8|M0)              r123.0<1>:f   r123.0<1;1,0>:f   r17.0<1;1,0>:f    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:d     r8.6<0;1,0>:d     6:w               {A@1}
(W&f0.1) add (8|M0)              r123.0<1>:f   r123.0<1;1,0>:f   r18.0<1;1,0>:f    {A@1}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:d     r8.6<0;1,0>:d     7:w               {A@1}
(W&f0.1) add (8|M0)              r123.0<1>:f   r123.0<1;1,0>:f   r19.0<1;1,0>:f    {A@1}
(W)     shl (1|M0)               r66.0<1>:d    r7.7<0;1,0>:d     5:w               {A@1}
(W)     add (1|M0)               r67.0<1>:d    r66.0<0;1,0>:d    256:w             {I@1}
(W)     add (1|M0)               r68.0<1>:d    r66.0<0;1,0>:d    512:w
(W)     add (1|M0)               r69.0<1>:d    r66.0<0;1,0>:d    768:w
(W)     add (1|M0)               r70.0<1>:d    r66.0<0;1,0>:d    1024:w
(W)     add (1|M0)               r71.0<1>:d    r66.0<0;1,0>:d    1280:w
(W)     add (1|M0)               r72.0<1>:d    r66.0<0;1,0>:d    1536:w
(W)     add (1|M0)               r73.0<1>:d    r66.0<0;1,0>:d    1792:w
(W)     shl (1|M0)               r74.0<1>:d    r7.7<0;1,0>:d     8:w               {A@1}
(W)     add (1|M0)               r74.0<1>:d    r74.0<0;1,0>:d    2112:w            {I@1}
(W)     send.slm (1|M0)          null     r66     r12:1   0x0         0x0200B704           {A@1,$0} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r67     r13:1   0x0         0x0200B704           {A@1,$1} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r68     r14:1   0x0         0x0200B704           {A@1,$2} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r69     r15:1   0x0         0x0200B704           {A@1,$3} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r70     r16:1   0x0         0x0200B704           {A@1,$4} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r71     r17:1   0x0         0x0200B704           {A@1,$5} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r72     r18:1   0x0         0x0200B704           {A@1,$6} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r73     r19:1   0x0         0x0200B704           {A@1,$7} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r74     r123:1  0x0         0x0200B704           {A@1,$8} // wr:1+1, rd:0; store.slm.d64x4t.a32
LSummed:
        sync.allwr                           null
        sync.allrd                           null
(W)     send.slm (1|M0)          r2       r4      null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud
(W)     mov (2|M0)               r3.10<1>:ub   r4.11<0;1,0>:ub                   {I@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                    {$14.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
// Threads 0 and 1 keep the run's total: the eight class masses, halved, plus the total so far times the decay.
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r7.7<0;1,0>:ud    2:w               {A@1}
(W&~f0.0) jmpi                               LValues
(W)     mov (1|M0)               r66.0<1>:d    2112:w
(W)     mov (1|M0)               r67.0<1>:d    2368:w
(W)     mov (1|M0)               r68.0<1>:d    2624:w
(W)     mov (1|M0)               r69.0<1>:d    2880:w
(W)     mov (1|M0)               r70.0<1>:d    3136:w
(W)     mov (1|M0)               r71.0<1>:d    3392:w
(W)     mov (1|M0)               r72.0<1>:d    3648:w
(W)     mov (1|M0)               r73.0<1>:d    3904:w
(W)     send.slm (1|M0)          r74      r66     null:0  0x0            0x0210C500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r75      r67     null:0  0x0            0x0210C500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r76      r68     null:0  0x0            0x0210C500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r77      r69     null:0  0x0            0x0210C500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r78      r70     null:0  0x0            0x0210C500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r79      r71     null:0  0x0            0x0210C500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r80      r72     null:0  0x0            0x0210C500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r81      r73     null:0  0x0            0x0210C500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32x8t.a32
        sync.allwr                           null
(W)     add (8|M0)               r74.0<1>:f    r74.0<1;1,0>:f    r78.0<1;1,0>:f    {A@1}
(W)     add (8|M0)               r76.0<1>:f    r76.0<1;1,0>:f    r80.0<1;1,0>:f    {A@1}
(W)     add (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r79.0<1;1,0>:f    {A@1}
(W)     add (8|M0)               r77.0<1>:f    r77.0<1;1,0>:f    r81.0<1;1,0>:f    {A@1}
(W)     add (8|M0)               r74.0<1>:f    r74.0<1;1,0>:f    r76.0<1;1,0>:f    {A@1}
(W)     add (8|M0)               r75.0<1>:f    r75.0<1;1,0>:f    r77.0<1;1,0>:f    {A@1}
(W)     add (8|M0)               r74.0<1>:f    r74.0<1;1,0>:f    r75.0<1;1,0>:f    {A@1}
(W)     mad (8|M0)               r120.0<1>:f   r74.0<1;0>:f      r118.0<1;0>:f     r120.0<1>:f      {A@1}
LValues:
// The sums so far times the decay, then the chunk's values. Rows are asked for four keys ahead; the weights of eight keys
// are one slot. r8.5: the first key past the whole loops of eight, r9.4: keys begun.
        sync.allwr                           null
        sync.allrd                           null
(W)     mul (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    r118.0<0;1,0>:f   {A@1}
(W)     mul (8|M0)               r99.0<1>:f    r99.0<1;1,0>:f    r118.0<0;1,0>:f
(W)     mul (8|M0)               r100.0<1>:f   r100.0<1;1,0>:f   r118.1<0;1,0>:f
(W)     mul (8|M0)               r101.0<1>:f   r101.0<1;1,0>:f   r118.1<0;1,0>:f
(W)     mul (8|M0)               r102.0<1>:f   r102.0<1;1,0>:f   r118.2<0;1,0>:f
(W)     mul (8|M0)               r103.0<1>:f   r103.0<1;1,0>:f   r118.2<0;1,0>:f
(W)     mul (8|M0)               r104.0<1>:f   r104.0<1;1,0>:f   r118.3<0;1,0>:f
(W)     mul (8|M0)               r105.0<1>:f   r105.0<1;1,0>:f   r118.3<0;1,0>:f
(W)     mul (8|M0)               r106.0<1>:f   r106.0<1;1,0>:f   r118.4<0;1,0>:f
(W)     mul (8|M0)               r107.0<1>:f   r107.0<1;1,0>:f   r118.4<0;1,0>:f
(W)     mul (8|M0)               r108.0<1>:f   r108.0<1;1,0>:f   r118.5<0;1,0>:f
(W)     mul (8|M0)               r109.0<1>:f   r109.0<1;1,0>:f   r118.5<0;1,0>:f
(W)     mul (8|M0)               r110.0<1>:f   r110.0<1;1,0>:f   r118.6<0;1,0>:f
(W)     mul (8|M0)               r111.0<1>:f   r111.0<1;1,0>:f   r118.6<0;1,0>:f
(W)     mul (8|M0)               r112.0<1>:f   r112.0<1;1,0>:f   r118.7<0;1,0>:f
(W)     mul (8|M0)               r113.0<1>:f   r113.0<1;1,0>:f   r118.7<0;1,0>:f
(W)     and (1|M0)               r8.5<1>:d     r8.0<0;1,0>:d     0x78:w            {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                     {A@1}
(W)     mov (1|M0)               r9.4<1>:d     0:w                                {A@1}
(W)     mov (1|M0)               r126.0<1>:d   0:w                                {A@1}
(W)     add (1|M0)               r12.0<1>:d    r24.0<0;1,0>:d    r9.1<0;1,0>:d     {A@1}
(W)     add (1|M0)               r13.0<1>:d    r24.1<0;1,0>:d    r9.1<0;1,0>:d
(W)     add (1|M0)               r14.0<1>:d    r24.2<0;1,0>:d    r9.1<0;1,0>:d
(W)     add (1|M0)               r15.0<1>:d    r24.3<0;1,0>:d    r9.1<0;1,0>:d
(W)     add (1|M0)               r16.0<1>:d    r24.4<0;1,0>:d    r9.1<0;1,0>:d
(W)     add (1|M0)               r17.0<1>:d    r24.5<0;1,0>:d    r9.1<0;1,0>:d
(W)     add (1|M0)               r18.0<1>:d    r24.6<0;1,0>:d    r9.1<0;1,0>:d
(W)     add (1|M0)               r19.0<1>:d    r24.7<0;1,0>:d    r9.1<0;1,0>:d
(W)     send.ugm (1|M0)          r66      r12     null:0  a0.0        0x2220D500           {ExBSO,A@1,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r68      r13     null:0  a0.0        0x2220D500           {ExBSO,A@1,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r70      r14     null:0  a0.0        0x2220D500           {ExBSO,A@1,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r72      r15     null:0  a0.0        0x2220D500           {ExBSO,A@1,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r74      r16     null:0  a0.0        0x2220D500           {ExBSO,A@1,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r76      r17     null:0  a0.0        0x2220D500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r78      r18     null:0  a0.0        0x2220D500           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r80      r19     null:0  a0.0        0x2220D500           {ExBSO,A@1,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.slm (1|M0)          r90      r126    null:0  0x0            0x0280F500           {A@1,$8} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     cmp (1|M0)    (eq)f0.0   null<1>:d     r8.5<0;1,0>:d     0:w               {A@1}
(W&f0.0) jmpi                                LTail
LValue:
        sync.nop                             null                             {$8.dst}
(W)     mov (8|M0)               r82.0<1>:f    r90.0<1;1,0>:f                      {A@1}
(W)     mov (8|M0)               r83.0<1>:f    r91.0<1;1,0>:f
(W)     mov (8|M0)               r84.0<1>:f    r92.0<1;1,0>:f
(W)     mov (8|M0)               r85.0<1>:f    r93.0<1;1,0>:f
(W)     mov (8|M0)               r86.0<1>:f    r94.0<1;1,0>:f
(W)     mov (8|M0)               r87.0<1>:f    r95.0<1;1,0>:f
(W)     mov (8|M0)               r88.0<1>:f    r96.0<1;1,0>:f
(W)     mov (8|M0)               r89.0<1>:f    r97.0<1;1,0>:f
(W)     add (1|M0)               r9.4<1>:d     r9.4<0;1,0>:d     8:w               {A@1}
(W)     add (1|M0)               r126.0<1>:d   r126.0<0;1,0>:d   256:w             {A@1}
// f1.1: keys follow these eight, so their rows and weights are asked for.
(W)     cmp (8|M0)    (lt)f1.1   null<1>:d     r9.4<0;1,0>:d     r8.0<0;1,0>:d     {I@1}
(W&f1.1) send.slm (1|M0)         r90      r126    null:0  0x0            0x0280F500           {A@1,$8} // wr:1+0, rd:8; load.slm.d32x64t.a32
// Keys 0-3 of the eight.
        sync.nop                             null                             {$0.dst}
(W)     mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      r66.0<1;0>:f      r82.0<0>:f       {A@1}
(W)     mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      r67.0<1;0>:f      r82.0<0>:f
(W)     mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     r66.0<1;0>:f      r82.1<0>:f
(W)     mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     r67.0<1;0>:f      r82.1<0>:f
(W)     mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     r66.0<1;0>:f      r82.2<0>:f
(W)     mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     r67.0<1;0>:f      r82.2<0>:f
(W)     mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     r66.0<1;0>:f      r82.3<0>:f
(W)     mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r67.0<1;0>:f      r82.3<0>:f
(W)     mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r66.0<1;0>:f      r82.4<0>:f
(W)     mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r67.0<1;0>:f      r82.4<0>:f
(W)     mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r66.0<1;0>:f      r82.5<0>:f
(W)     mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r67.0<1;0>:f      r82.5<0>:f
(W)     mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r66.0<1;0>:f      r82.6<0>:f
(W)     mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     r67.0<1;0>:f      r82.6<0>:f
(W)     mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r66.0<1;0>:f      r82.7<0>:f
(W)     mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r67.0<1;0>:f      r82.7<0>:f
        sync.nop                             null                             {$1.dst}
(W)     mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      r68.0<1;0>:f      r83.0<0>:f
(W)     mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      r69.0<1;0>:f      r83.0<0>:f
(W)     mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     r68.0<1;0>:f      r83.1<0>:f
(W)     mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     r69.0<1;0>:f      r83.1<0>:f
(W)     mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     r68.0<1;0>:f      r83.2<0>:f
(W)     mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     r69.0<1;0>:f      r83.2<0>:f
(W)     mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     r68.0<1;0>:f      r83.3<0>:f
(W)     mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r69.0<1;0>:f      r83.3<0>:f
(W)     mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r68.0<1;0>:f      r83.4<0>:f
(W)     mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r69.0<1;0>:f      r83.4<0>:f
(W)     mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r68.0<1;0>:f      r83.5<0>:f
(W)     mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r69.0<1;0>:f      r83.5<0>:f
(W)     mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r68.0<1;0>:f      r83.6<0>:f
(W)     mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     r69.0<1;0>:f      r83.6<0>:f
(W)     mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r68.0<1;0>:f      r83.7<0>:f
(W)     mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r69.0<1;0>:f      r83.7<0>:f
        sync.nop                             null                             {$2.dst}
(W)     mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      r70.0<1;0>:f      r84.0<0>:f
(W)     mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      r71.0<1;0>:f      r84.0<0>:f
(W)     mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     r70.0<1;0>:f      r84.1<0>:f
(W)     mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     r71.0<1;0>:f      r84.1<0>:f
(W)     mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     r70.0<1;0>:f      r84.2<0>:f
(W)     mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     r71.0<1;0>:f      r84.2<0>:f
(W)     mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     r70.0<1;0>:f      r84.3<0>:f
(W)     mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r71.0<1;0>:f      r84.3<0>:f
(W)     mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r70.0<1;0>:f      r84.4<0>:f
(W)     mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r71.0<1;0>:f      r84.4<0>:f
(W)     mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r70.0<1;0>:f      r84.5<0>:f
(W)     mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r71.0<1;0>:f      r84.5<0>:f
(W)     mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r70.0<1;0>:f      r84.6<0>:f
(W)     mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     r71.0<1;0>:f      r84.6<0>:f
(W)     mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r70.0<1;0>:f      r84.7<0>:f
(W)     mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r71.0<1;0>:f      r84.7<0>:f
        sync.nop                             null                             {$3.dst}
(W)     mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      r72.0<1;0>:f      r85.0<0>:f
(W)     mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      r73.0<1;0>:f      r85.0<0>:f
(W)     mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     r72.0<1;0>:f      r85.1<0>:f
(W)     mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     r73.0<1;0>:f      r85.1<0>:f
(W)     mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     r72.0<1;0>:f      r85.2<0>:f
(W)     mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     r73.0<1;0>:f      r85.2<0>:f
(W)     mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     r72.0<1;0>:f      r85.3<0>:f
(W)     mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r73.0<1;0>:f      r85.3<0>:f
(W)     mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r72.0<1;0>:f      r85.4<0>:f
(W)     mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r73.0<1;0>:f      r85.4<0>:f
(W)     mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r72.0<1;0>:f      r85.5<0>:f
(W)     mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r73.0<1;0>:f      r85.5<0>:f
(W)     mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r72.0<1;0>:f      r85.6<0>:f
(W)     mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     r73.0<1;0>:f      r85.6<0>:f
(W)     mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r72.0<1;0>:f      r85.7<0>:f
(W)     mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r73.0<1;0>:f      r85.7<0>:f
(W&f1.1) add (1|M0)              r12.0<1>:d    r25.0<0;1,0>:d    r9.1<0;1,0>:d     {A@1}
(W&f1.1) add (1|M0)              r13.0<1>:d    r25.1<0;1,0>:d    r9.1<0;1,0>:d
(W&f1.1) add (1|M0)              r14.0<1>:d    r25.2<0;1,0>:d    r9.1<0;1,0>:d
(W&f1.1) add (1|M0)              r15.0<1>:d    r25.3<0;1,0>:d    r9.1<0;1,0>:d
(W&f1.1) send.ugm (1|M0)         r66      r12     null:0  a0.0        0x2220D500           {ExBSO,A@1,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W&f1.1) send.ugm (1|M0)         r68      r13     null:0  a0.0        0x2220D500           {ExBSO,A@1,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W&f1.1) send.ugm (1|M0)         r70      r14     null:0  a0.0        0x2220D500           {ExBSO,A@1,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W&f1.1) send.ugm (1|M0)         r72      r15     null:0  a0.0        0x2220D500           {ExBSO,A@1,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
// Keys 4-7.
        sync.nop                             null                             {$4.dst}
(W)     mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      r74.0<1;0>:f      r86.0<0>:f       {A@1}
(W)     mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      r75.0<1;0>:f      r86.0<0>:f
(W)     mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     r74.0<1;0>:f      r86.1<0>:f
(W)     mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     r75.0<1;0>:f      r86.1<0>:f
(W)     mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     r74.0<1;0>:f      r86.2<0>:f
(W)     mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     r75.0<1;0>:f      r86.2<0>:f
(W)     mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     r74.0<1;0>:f      r86.3<0>:f
(W)     mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r75.0<1;0>:f      r86.3<0>:f
(W)     mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r74.0<1;0>:f      r86.4<0>:f
(W)     mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r75.0<1;0>:f      r86.4<0>:f
(W)     mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r74.0<1;0>:f      r86.5<0>:f
(W)     mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r75.0<1;0>:f      r86.5<0>:f
(W)     mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r74.0<1;0>:f      r86.6<0>:f
(W)     mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     r75.0<1;0>:f      r86.6<0>:f
(W)     mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r74.0<1;0>:f      r86.7<0>:f
(W)     mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r75.0<1;0>:f      r86.7<0>:f
        sync.nop                             null                             {$5.dst}
(W)     mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      r76.0<1;0>:f      r87.0<0>:f
(W)     mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      r77.0<1;0>:f      r87.0<0>:f
(W)     mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     r76.0<1;0>:f      r87.1<0>:f
(W)     mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     r77.0<1;0>:f      r87.1<0>:f
(W)     mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     r76.0<1;0>:f      r87.2<0>:f
(W)     mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     r77.0<1;0>:f      r87.2<0>:f
(W)     mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     r76.0<1;0>:f      r87.3<0>:f
(W)     mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r77.0<1;0>:f      r87.3<0>:f
(W)     mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r76.0<1;0>:f      r87.4<0>:f
(W)     mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r77.0<1;0>:f      r87.4<0>:f
(W)     mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r76.0<1;0>:f      r87.5<0>:f
(W)     mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r77.0<1;0>:f      r87.5<0>:f
(W)     mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r76.0<1;0>:f      r87.6<0>:f
(W)     mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     r77.0<1;0>:f      r87.6<0>:f
(W)     mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r76.0<1;0>:f      r87.7<0>:f
(W)     mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r77.0<1;0>:f      r87.7<0>:f
        sync.nop                             null                             {$6.dst}
(W)     mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      r78.0<1;0>:f      r88.0<0>:f
(W)     mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      r79.0<1;0>:f      r88.0<0>:f
(W)     mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     r78.0<1;0>:f      r88.1<0>:f
(W)     mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     r79.0<1;0>:f      r88.1<0>:f
(W)     mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     r78.0<1;0>:f      r88.2<0>:f
(W)     mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     r79.0<1;0>:f      r88.2<0>:f
(W)     mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     r78.0<1;0>:f      r88.3<0>:f
(W)     mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r79.0<1;0>:f      r88.3<0>:f
(W)     mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r78.0<1;0>:f      r88.4<0>:f
(W)     mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r79.0<1;0>:f      r88.4<0>:f
(W)     mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r78.0<1;0>:f      r88.5<0>:f
(W)     mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r79.0<1;0>:f      r88.5<0>:f
(W)     mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r78.0<1;0>:f      r88.6<0>:f
(W)     mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     r79.0<1;0>:f      r88.6<0>:f
(W)     mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r78.0<1;0>:f      r88.7<0>:f
(W)     mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r79.0<1;0>:f      r88.7<0>:f
        sync.nop                             null                             {$7.dst}
(W)     mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      r80.0<1;0>:f      r89.0<0>:f
(W)     mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      r81.0<1;0>:f      r89.0<0>:f
(W)     mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     r80.0<1;0>:f      r89.1<0>:f
(W)     mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     r81.0<1;0>:f      r89.1<0>:f
(W)     mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     r80.0<1;0>:f      r89.2<0>:f
(W)     mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     r81.0<1;0>:f      r89.2<0>:f
(W)     mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     r80.0<1;0>:f      r89.3<0>:f
(W)     mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r81.0<1;0>:f      r89.3<0>:f
(W)     mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r80.0<1;0>:f      r89.4<0>:f
(W)     mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r81.0<1;0>:f      r89.4<0>:f
(W)     mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r80.0<1;0>:f      r89.5<0>:f
(W)     mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r81.0<1;0>:f      r89.5<0>:f
(W)     mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r80.0<1;0>:f      r89.6<0>:f
(W)     mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     r81.0<1;0>:f      r89.6<0>:f
(W)     mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r80.0<1;0>:f      r89.7<0>:f
(W)     mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r81.0<1;0>:f      r89.7<0>:f
(W&f1.1) add (1|M0)              r16.0<1>:d    r25.4<0;1,0>:d    r9.1<0;1,0>:d     {A@1}
(W&f1.1) add (1|M0)              r17.0<1>:d    r25.5<0;1,0>:d    r9.1<0;1,0>:d
(W&f1.1) add (1|M0)              r18.0<1>:d    r25.6<0;1,0>:d    r9.1<0;1,0>:d
(W&f1.1) add (1|M0)              r19.0<1>:d    r25.7<0;1,0>:d    r9.1<0;1,0>:d
(W&f1.1) send.ugm (1|M0)         r74      r16     null:0  a0.0        0x2220D500           {ExBSO,A@1,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W&f1.1) send.ugm (1|M0)         r76      r17     null:0  a0.0        0x2220D500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W&f1.1) send.ugm (1|M0)         r78      r18     null:0  a0.0        0x2220D500           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W&f1.1) send.ugm (1|M0)         r80      r19     null:0  a0.0        0x2220D500           {ExBSO,A@1,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     mov (8|M0)               r24.0<1>:ud   r25.0<1;1,0>:ud                   {A@1}
(W)     mov (8|M0)               r25.0<1>:ud   r26.0<1;1,0>:ud                   {A@1}
(W)     mov (8|M0)               r26.0<1>:ud   r27.0<1;1,0>:ud                   {A@1}
(W)     mov (8|M0)               r27.0<1>:ud   r28.0<1;1,0>:ud                   {A@1}
(W)     mov (8|M0)               r28.0<1>:ud   r29.0<1;1,0>:ud                   {A@1}
(W)     mov (8|M0)               r29.0<1>:ud   r30.0<1;1,0>:ud                   {A@1}
(W)     mov (8|M0)               r30.0<1>:ud   r31.0<1;1,0>:ud                   {A@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:d     r9.4<0;1,0>:d     r8.5<0;1,0>:d     {A@1}
(W&f0.0) jmpi                                LValue
LTail:
// The chunk's last keys, at most seven; their rows and weights are already asked for.
(W)     and (1|M0)               r8.7<1>:d     r8.0<0;1,0>:d     7:w               {A@1}
(W)     cmp (1|M0)    (eq)f0.0   null<1>:d     r8.7<0;1,0>:d     0:w               {I@1}
(W&f0.0) jmpi                                LValued
        sync.nop                             null                             {$8.dst}
(W)     mov (8|M0)               r82.0<1>:f    r90.0<1;1,0>:f                      {A@1}
(W)     mov (8|M0)               r83.0<1>:f    r91.0<1;1,0>:f
(W)     mov (8|M0)               r84.0<1>:f    r92.0<1;1,0>:f
(W)     mov (8|M0)               r85.0<1>:f    r93.0<1;1,0>:f
(W)     mov (8|M0)               r86.0<1>:f    r94.0<1;1,0>:f
(W)     mov (8|M0)               r87.0<1>:f    r95.0<1;1,0>:f
(W)     mov (8|M0)               r88.0<1>:f    r96.0<1;1,0>:f
(W)     mov (8|M0)               r89.0<1>:f    r97.0<1;1,0>:f
        sync.nop                             null                             {$0.dst}
(W)     mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      r66.0<1;0>:f      r82.0<0>:f       {A@1}
(W)     mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      r67.0<1;0>:f      r82.0<0>:f
(W)     mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     r66.0<1;0>:f      r82.1<0>:f
(W)     mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     r67.0<1;0>:f      r82.1<0>:f
(W)     mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     r66.0<1;0>:f      r82.2<0>:f
(W)     mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     r67.0<1;0>:f      r82.2<0>:f
(W)     mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     r66.0<1;0>:f      r82.3<0>:f
(W)     mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r67.0<1;0>:f      r82.3<0>:f
(W)     mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r66.0<1;0>:f      r82.4<0>:f
(W)     mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r67.0<1;0>:f      r82.4<0>:f
(W)     mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r66.0<1;0>:f      r82.5<0>:f
(W)     mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r67.0<1;0>:f      r82.5<0>:f
(W)     mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r66.0<1;0>:f      r82.6<0>:f
(W)     mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     r67.0<1;0>:f      r82.6<0>:f
(W)     mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r66.0<1;0>:f      r82.7<0>:f
(W)     mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r67.0<1;0>:f      r82.7<0>:f
(W)     cmp (1|M0)    (gt)f0.0   null<1>:d     r8.7<0;1,0>:d     1:w               {A@1}
(W&~f0.0) jmpi                               LValued
        sync.nop                             null                             {$1.dst}
(W)     mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      r68.0<1;0>:f      r83.0<0>:f       {A@1}
(W)     mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      r69.0<1;0>:f      r83.0<0>:f
(W)     mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     r68.0<1;0>:f      r83.1<0>:f
(W)     mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     r69.0<1;0>:f      r83.1<0>:f
(W)     mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     r68.0<1;0>:f      r83.2<0>:f
(W)     mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     r69.0<1;0>:f      r83.2<0>:f
(W)     mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     r68.0<1;0>:f      r83.3<0>:f
(W)     mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r69.0<1;0>:f      r83.3<0>:f
(W)     mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r68.0<1;0>:f      r83.4<0>:f
(W)     mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r69.0<1;0>:f      r83.4<0>:f
(W)     mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r68.0<1;0>:f      r83.5<0>:f
(W)     mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r69.0<1;0>:f      r83.5<0>:f
(W)     mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r68.0<1;0>:f      r83.6<0>:f
(W)     mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     r69.0<1;0>:f      r83.6<0>:f
(W)     mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r68.0<1;0>:f      r83.7<0>:f
(W)     mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r69.0<1;0>:f      r83.7<0>:f
(W)     cmp (1|M0)    (gt)f0.0   null<1>:d     r8.7<0;1,0>:d     2:w               {A@1}
(W&~f0.0) jmpi                               LValued
        sync.nop                             null                             {$2.dst}
(W)     mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      r70.0<1;0>:f      r84.0<0>:f       {A@1}
(W)     mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      r71.0<1;0>:f      r84.0<0>:f
(W)     mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     r70.0<1;0>:f      r84.1<0>:f
(W)     mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     r71.0<1;0>:f      r84.1<0>:f
(W)     mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     r70.0<1;0>:f      r84.2<0>:f
(W)     mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     r71.0<1;0>:f      r84.2<0>:f
(W)     mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     r70.0<1;0>:f      r84.3<0>:f
(W)     mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r71.0<1;0>:f      r84.3<0>:f
(W)     mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r70.0<1;0>:f      r84.4<0>:f
(W)     mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r71.0<1;0>:f      r84.4<0>:f
(W)     mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r70.0<1;0>:f      r84.5<0>:f
(W)     mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r71.0<1;0>:f      r84.5<0>:f
(W)     mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r70.0<1;0>:f      r84.6<0>:f
(W)     mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     r71.0<1;0>:f      r84.6<0>:f
(W)     mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r70.0<1;0>:f      r84.7<0>:f
(W)     mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r71.0<1;0>:f      r84.7<0>:f
(W)     cmp (1|M0)    (gt)f0.0   null<1>:d     r8.7<0;1,0>:d     3:w               {A@1}
(W&~f0.0) jmpi                               LValued
        sync.nop                             null                             {$3.dst}
(W)     mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      r72.0<1;0>:f      r85.0<0>:f       {A@1}
(W)     mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      r73.0<1;0>:f      r85.0<0>:f
(W)     mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     r72.0<1;0>:f      r85.1<0>:f
(W)     mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     r73.0<1;0>:f      r85.1<0>:f
(W)     mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     r72.0<1;0>:f      r85.2<0>:f
(W)     mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     r73.0<1;0>:f      r85.2<0>:f
(W)     mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     r72.0<1;0>:f      r85.3<0>:f
(W)     mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r73.0<1;0>:f      r85.3<0>:f
(W)     mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r72.0<1;0>:f      r85.4<0>:f
(W)     mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r73.0<1;0>:f      r85.4<0>:f
(W)     mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r72.0<1;0>:f      r85.5<0>:f
(W)     mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r73.0<1;0>:f      r85.5<0>:f
(W)     mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r72.0<1;0>:f      r85.6<0>:f
(W)     mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     r73.0<1;0>:f      r85.6<0>:f
(W)     mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r72.0<1;0>:f      r85.7<0>:f
(W)     mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r73.0<1;0>:f      r85.7<0>:f
(W)     cmp (1|M0)    (gt)f0.0   null<1>:d     r8.7<0;1,0>:d     4:w               {A@1}
(W&~f0.0) jmpi                               LValued
        sync.nop                             null                             {$4.dst}
(W)     mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      r74.0<1;0>:f      r86.0<0>:f       {A@1}
(W)     mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      r75.0<1;0>:f      r86.0<0>:f
(W)     mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     r74.0<1;0>:f      r86.1<0>:f
(W)     mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     r75.0<1;0>:f      r86.1<0>:f
(W)     mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     r74.0<1;0>:f      r86.2<0>:f
(W)     mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     r75.0<1;0>:f      r86.2<0>:f
(W)     mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     r74.0<1;0>:f      r86.3<0>:f
(W)     mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r75.0<1;0>:f      r86.3<0>:f
(W)     mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r74.0<1;0>:f      r86.4<0>:f
(W)     mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r75.0<1;0>:f      r86.4<0>:f
(W)     mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r74.0<1;0>:f      r86.5<0>:f
(W)     mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r75.0<1;0>:f      r86.5<0>:f
(W)     mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r74.0<1;0>:f      r86.6<0>:f
(W)     mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     r75.0<1;0>:f      r86.6<0>:f
(W)     mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r74.0<1;0>:f      r86.7<0>:f
(W)     mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r75.0<1;0>:f      r86.7<0>:f
(W)     cmp (1|M0)    (gt)f0.0   null<1>:d     r8.7<0;1,0>:d     5:w               {A@1}
(W&~f0.0) jmpi                               LValued
        sync.nop                             null                             {$5.dst}
(W)     mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      r76.0<1;0>:f      r87.0<0>:f       {A@1}
(W)     mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      r77.0<1;0>:f      r87.0<0>:f
(W)     mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     r76.0<1;0>:f      r87.1<0>:f
(W)     mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     r77.0<1;0>:f      r87.1<0>:f
(W)     mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     r76.0<1;0>:f      r87.2<0>:f
(W)     mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     r77.0<1;0>:f      r87.2<0>:f
(W)     mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     r76.0<1;0>:f      r87.3<0>:f
(W)     mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r77.0<1;0>:f      r87.3<0>:f
(W)     mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r76.0<1;0>:f      r87.4<0>:f
(W)     mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r77.0<1;0>:f      r87.4<0>:f
(W)     mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r76.0<1;0>:f      r87.5<0>:f
(W)     mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r77.0<1;0>:f      r87.5<0>:f
(W)     mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r76.0<1;0>:f      r87.6<0>:f
(W)     mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     r77.0<1;0>:f      r87.6<0>:f
(W)     mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r76.0<1;0>:f      r87.7<0>:f
(W)     mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r77.0<1;0>:f      r87.7<0>:f
(W)     cmp (1|M0)    (gt)f0.0   null<1>:d     r8.7<0;1,0>:d     6:w               {A@1}
(W&~f0.0) jmpi                               LValued
        sync.nop                             null                             {$6.dst}
(W)     mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      r78.0<1;0>:f      r88.0<0>:f       {A@1}
(W)     mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      r79.0<1;0>:f      r88.0<0>:f
(W)     mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     r78.0<1;0>:f      r88.1<0>:f
(W)     mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     r79.0<1;0>:f      r88.1<0>:f
(W)     mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     r78.0<1;0>:f      r88.2<0>:f
(W)     mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     r79.0<1;0>:f      r88.2<0>:f
(W)     mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     r78.0<1;0>:f      r88.3<0>:f
(W)     mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r79.0<1;0>:f      r88.3<0>:f
(W)     mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r78.0<1;0>:f      r88.4<0>:f
(W)     mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r79.0<1;0>:f      r88.4<0>:f
(W)     mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r78.0<1;0>:f      r88.5<0>:f
(W)     mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r79.0<1;0>:f      r88.5<0>:f
(W)     mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r78.0<1;0>:f      r88.6<0>:f
(W)     mad (8|M0)               r111.0<1>:f   r111.0<1;0>:f     r79.0<1;0>:f      r88.6<0>:f
(W)     mad (8|M0)               r112.0<1>:f   r112.0<1;0>:f     r78.0<1;0>:f      r88.7<0>:f
(W)     mad (8|M0)               r113.0<1>:f   r113.0<1;0>:f     r79.0<1;0>:f      r88.7<0>:f
LValued:
        sync.allwr                           null
        sync.allrd                           null
(W)     add (1|M0)               r7.3<1>:d     r7.3<0;1,0>:d     1:w               {A@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:d     r7.3<0;1,0>:d     r7.4<0;1,0>:d     {I@1}
(W&~f0.0) jmpi                               LOut
(W)     send.slm (1|M0)          r2       r4      null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud
(W)     mov (2|M0)               r3.10<1>:ub   r4.11<0;1,0>:ub                   {I@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                    {$14.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
(W)     jmpi                                 LChunk
LOut:
// The thread's 16 sums of each head: partial (token * key heads * 8 * runs + (key head * 8 + h) * runs + segment), 1032 bytes each.
(W)     shl (1|M0)               r9.0<1>:d     r7.0<0;1,0>:d     3:w               {A@1}
(W)     mul (1|M0)               r9.0<1>:d     r9.0<0;1,0>:d     r5.12<0;1,0>:uw   {I@1}
(W)     add (1|M0)               r9.0<1>:d     r9.0<0;1,0>:d     r7.5<0;1,0>:d     {A@1}
(W)     add (1|M0)               r9.0<1>:d     r9.0<0;1,0>:d     r7.1<0;1,0>:d     {I@1}
(W)     mul (1|M0)               r9.2<1>:d     r9.0<0;1,0>:d     1032:uw           {I@1}
(W)     shl (1|M0)               r9.3<1>:d     r7.7<0;1,0>:d     6:w               {A@1}
(W)     add (1|M0)               r12.0<1>:d    r9.2<0;1,0>:d     r9.3<0;1,0>:d     {A@1}
(W)     mul (1|M0)               r9.3<1>:d     r5.6<0;1,0>:d     1032:uw           {I@1}
(W)     add (1|M0)               r13.0<1>:d    r12.0<0;1,0>:d    r9.3<0;1,0>:d     {A@1}
(W)     add (1|M0)               r14.0<1>:d    r13.0<0;1,0>:d    r9.3<0;1,0>:d     {I@1}
(W)     add (1|M0)               r15.0<1>:d    r14.0<0;1,0>:d    r9.3<0;1,0>:d     {I@1}
(W)     add (1|M0)               r16.0<1>:d    r15.0<0;1,0>:d    r9.3<0;1,0>:d     {I@1}
(W)     add (1|M0)               r17.0<1>:d    r16.0<0;1,0>:d    r9.3<0;1,0>:d     {I@1}
(W)     add (1|M0)               r18.0<1>:d    r17.0<0;1,0>:d    r9.3<0;1,0>:d     {I@1}
(W)     add (1|M0)               r19.0<1>:d    r18.0<0;1,0>:d    r9.3<0;1,0>:d     {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                     {A@1}
(W)     send.ugm (1|M0)          null     r12     r98:2   a0.0        0x2200C704           {ExBSO,A@1,$0} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r13     r100:2  a0.0        0x2200C704           {ExBSO,A@1,$1} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r14     r102:2  a0.0        0x2200C704           {ExBSO,A@1,$2} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r15     r104:2  a0.0        0x2200C704           {ExBSO,A@1,$3} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r16     r106:2  a0.0        0x2200C704           {ExBSO,A@1,$4} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r17     r108:2  a0.0        0x2200C704           {ExBSO,A@1,$5} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r18     r110:2  a0.0        0x2200C704           {ExBSO,A@1,$6} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r19     r112:2  a0.0        0x2200C704           {ExBSO,A@1,$7} // wr:1+2, rd:0; store.ugm.d64x8t.a32.bss[a0.0]
// Thread 0: each head's peak and total, at byte 1024 of its partial.
(W)     mul (8|M0)               r126.0<1>:d   r11.0<1;1,0>:d    r5.12<0;1,0>:uw   {A@1}
(W)     add (8|M0)               r126.0<1>:d   r126.0<1;1,0>:d   r9.0<0;1,0>:d     {A@1}
(W)     mul (8|M0)               r126.0<1>:d   r126.0<1;1,0>:d   1032:uw           {I@1}
(W)     add (8|M0)               r126.0<1>:d   r126.0<1;1,0>:d   1024:w            {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r7.7<0;1,0>:d     0:w               {A@1}
(W&f0.0) send.ugm (8|M0)         null     r126    r119:2  a0.0        0x22001504           {ExBSO,A@1,$8} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
(W)     jmpi                                 LEnd
LEmpty:
// A run past the visible keys writes only its peaks (-inf) and totals (0).
(W)     shl (1|M0)               r9.0<1>:d     r7.0<0;1,0>:d     3:w               {A@1}
(W)     mul (1|M0)               r9.0<1>:d     r9.0<0;1,0>:d     r5.12<0;1,0>:uw   {I@1}
(W)     add (1|M0)               r9.0<1>:d     r9.0<0;1,0>:d     r7.5<0;1,0>:d     {A@1}
(W)     add (1|M0)               r9.0<1>:d     r9.0<0;1,0>:d     r7.1<0;1,0>:d     {I@1}
(W)     mul (8|M0)               r126.0<1>:d   r11.0<1;1,0>:d    r5.12<0;1,0>:uw   {A@1}
(W)     add (8|M0)               r126.0<1>:d   r126.0<1;1,0>:d   r9.0<0;1,0>:d     {A@1}
(W)     mul (8|M0)               r126.0<1>:d   r126.0<1;1,0>:d   1032:uw           {I@1}
(W)     add (8|M0)               r126.0<1>:d   r126.0<1;1,0>:d   1024:w            {A@1}
(W)     mov (8|M0)               r119.0<1>:f   -inf:f                              {A@1}
(W)     mov (8|M0)               r120.0<1>:f   0.0:f                               {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                     {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r7.7<0;1,0>:d     0:w               {A@1}
(W&f0.0) send.ugm (8|M0)         null     r126    r119:2  a0.0        0x22001504           {ExBSO,A@1,$8} // wr:1+2, rd:0; store.ugm.d32x2.a32.bss[a0.0]
LEnd:
        sync.allrd                           null
(W)     mov (8|M0)               r127.0<1>:f   r4.0<1;1,0>:f                      {A@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L11928:
(W)     mov (16|M0)              null<1>:ud    0x124B0F5C:ud
(W)     mov (16|M0)              null<1>:ud    0x81797F1E:ud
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
