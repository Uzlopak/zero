// pack_decode(x, words, x16, blocks, m): one row of activations packed for both matrix paths at once, what q16_pack
// writes of row 0 into words (its INT16 tiles laid out for m rows, 8 at decode) and what f16_pack writes into x16.
// Hand-written. Grid x = blocks / 16, 16 SIMD8 threads; thread t of group g takes block 16 g + t of 32 values: one
// gather, four stores. No cross-thread data: the arguments are inline.
// r1: x r1.0-1, words r1.2-3, x16 r1.4-5, blocks r1.6, m r1.7 (below 65536).
// words: [block m] = max |x| / 32767; at dword m blocks + 128 block the high bytes of the 32 rounded values, and
// 64 dwords further the low bytes. Rows 1 and up are not written: q8_xmx_row reads row 0 only.
// x16: the 32 values as FP16, 16 dwords at 16 block, in value order.
L0:
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw
        sync.nop                             null                            {A@1}
(W)     and (1|M0)               r2.0<1>:ud    r0.2<0;1,0>:ud    0xFF:ud
(W)     shl (1|M0)               r2.1<1>:ud    r0.1<0;1,0>:ud    4:w
(W)     add (1|M0)               r2.0<1>:ud    r2.0<0;1,0>:ud    r2.1<0;1,0>:ud       {A@1}
(W)     mov (8|M0)               r3.0<1>:uw    0x76543210:v
(W)     mov (8|M0)               r4.0<1>:ud    r3.0<1;1,0>:uw                         {A@1}
// The lanes' float4s: x + 128 block + 16 lane.
(W)     shl (1|M0)               r2.2<1>:ud    r2.0<0;1,0>:ud    7:w                  {A@1}
(W)     shl (8|M0)               r5.0<1>:ud    r4.0<1;1,0>:ud    4:w                  {A@1}
(W)     add (8|M0)               r5.0<1>:ud    r5.0<1;1,0>:ud    r2.2<0;1,0>:ud       {A@1}
(W)     addc (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    r1.0<0;1,0>:ud       {AccWrEn,A@1}
(W)     mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                       {A@1}
(W)     add (8|M0)               r7.0<1>:ud    r7.0<1;1,0>:ud    r1.1<0;1,0>:ud       {A@1}
(W)     mov (8|M0)               r8.0<2>:ud    r6.0<1;1,0>:ud                         {A@1}
(W)     mov (8|M0)               r8.1<2>:ud    r7.0<1;1,0>:ud                         {A@1}
(W)     send.ugm (8|M0)          r10      r8      null:0  0x0            0x04403580           {A@1,$0} // r10..13 = x, y, z, w
// While it loads, the addresses. r17: x16 + 64 block + 8 lane.
(W)     shl (1|M0)               r2.3<1>:ud    r2.0<0;1,0>:ud    6:w
(W)     shl (8|M0)               r14.0<1>:ud   r4.0<1;1,0>:ud    3:w
(W)     add (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   r2.3<0;1,0>:ud       {A@1}
(W)     addc (8|M0)              r15.0<1>:ud   r14.0<1;1,0>:ud   r1.4<0;1,0>:ud       {AccWrEn,A@1}
(W)     mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                       {A@1}
(W)     add (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:ud   r1.5<0;1,0>:ud       {A@1}
(W)     mov (8|M0)               r17.0<2>:ud   r15.0<1;1,0>:ud                        {A@1}
(W)     mov (8|M0)               r17.1<2>:ud   r16.0<1;1,0>:ud                        {A@1}
// r19: words + 4 (blocks + 128 block), the high bytes; r21: 256 bytes further, the low bytes; r22: words + 4 block.
(W)     shl (1|M0)               r2.4<1>:ud    r2.0<0;1,0>:ud    9:w
(W)     mul (1|M0)               r2.7<1>:ud    r1.6<0;1,0>:ud    r1.14<0;1,0>:uw
(W)     shl (1|M0)               r2.5<1>:ud    r2.7<0;1,0>:ud    2:w                  {A@1}
(W)     add (1|M0)               r2.4<1>:ud    r2.4<0;1,0>:ud    r2.5<0;1,0>:ud       {A@1}
(W)     addc (1|M0)              r19.0<1>:ud   r1.2<0;1,0>:ud    r2.4<0;1,0>:ud       {AccWrEn,A@1}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r19.1<1>:ud   r20.0<0;1,0>:ud   r1.3<0;1,0>:ud       {A@1}
(W)     addc (1|M0)              r21.0<1>:ud   r19.0<0;1,0>:ud   0x100:uw             {AccWrEn,A@1}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r21.1<1>:ud   r19.1<0;1,0>:ud   r20.0<0;1,0>:ud      {A@1}
(W)     mul (1|M0)               r2.7<1>:ud    r2.0<0;1,0>:ud    r1.14<0;1,0>:uw
(W)     shl (1|M0)               r2.6<1>:ud    r2.7<0;1,0>:ud    2:w                  {A@1}
(W)     addc (1|M0)              r22.0<1>:ud   r1.2<0;1,0>:ud    r2.6<0;1,0>:ud       {AccWrEn,A@1}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                       {A@1}
(W)     add (1|M0)               r22.1<1>:ud   r20.0<0;1,0>:ud   r1.3<0;1,0>:ud       {A@1}
// FP16, round to nearest even: (x, y) and (z, w) of a lane, stored as two dwords a lane.
(W)     mov (8|M0)               r23.0<1>:hf   r10.0<1;1,0>:f                         {$0.dst}
(W)     mov (8|M0)               r24.0<1>:hf   r11.0<1;1,0>:f
(W)     mov (8|M0)               r25.0<1>:hf   r12.0<1;1,0>:f
(W)     mov (8|M0)               r26.0<1>:hf   r13.0<1;1,0>:f
(W)     mov (8|M0)               r27.0<2>:uw   r23.0<1;1,0>:uw                        {A@1}
(W)     mov (8|M0)               r27.1<2>:uw   r24.0<1;1,0>:uw                        {A@1}
(W)     mov (8|M0)               r28.0<2>:uw   r25.0<1;1,0>:uw
(W)     mov (8|M0)               r28.1<2>:uw   r26.0<1;1,0>:uw                        {A@1}
(W)     send.ugm (8|M0)          null     r17     r27:2   0x0            0x04001584           {A@1,$1}
// The largest magnitude, reduced in q16_pack's order: per lane, then lanes 4 apart, 2 apart, 1 apart.
// r10 and r11 are in one bank, as are r12 and r13: pair them across. The last value taken stays r13's.
(W)     sel (8|M0)  (ge)f0.0     r30.0<1>:f    (abs)r10.0<1;1,0>:f  (abs)r12.0<1;1,0>:f
(W)     sel (8|M0)  (ge)f0.0     r29.0<1>:f    (abs)r11.0<1;1,0>:f  (abs)r13.0<1;1,0>:f
(W)     sel (8|M0)  (ge)f0.0     r32.0<1>:f    r30.0<1;1,0>:f    r29.0<1;1,0>:f       {A@1}
(W)     mov (4|M0)               r31.0<1>:ud   r32.4<1;1,0>:ud                        {A@1}
(W)     sel (4|M0)  (ge)f0.0     r34.0<1>:f    r32.0<1;1,0>:f    r31.0<1;1,0>:f       {A@1}
(W)     mov (2|M0)               r33.0<1>:ud   r34.2<1;1,0>:ud                        {A@1}
(W)     sel (2|M0)  (ge)f0.0     r36.0<1>:f    r34.0<1;1,0>:f    r33.0<1;1,0>:f       {A@1}
(W)     sel (1|M0)  (ge)f0.0     r37.0<1>:f    r36.0<0;1,0>:f    r36.1<0;1,0>:f       {A@1}
        sync.nop                             null                            {A@1}
(W)     math.inv (1|M0)          r38.0<1>:f    r37.0<0;1,0>:f                         {$2}
(W)     cmp (1|M0)  (gt)f1.0     null<1>:f     r37.0<0;1,0>:f    0.0:f
(W)     mul (1|M0)               r41.0<1>:f    r37.0<0;1,0>:f    0x38000100:f         // 1 / 32767
(W)     send.ugm (1|M0)          null     r22     r41:1   0x0            0x02008584           {A@1,$3}
(W)     mul (1|M0)               r39.0<1>:f    r38.0<0;1,0>:f    32767.0:f            {$2.dst}
(W&f1.0) sel (1|M0)              r40.0<1>:f    r39.0<0;1,0>:f    0.0:f                {A@1}
// q = x * iv rounded to even, as int32; its bytes 1 and 0.
(W)     mul (8|M0)               r42.0<1>:f    r10.0<1;1,0>:f    r40.0<0;1,0>:f       {A@1}
(W)     mul (8|M0)               r43.0<1>:f    r11.0<1;1,0>:f    r40.0<0;1,0>:f
(W)     mul (8|M0)               r44.0<1>:f    r12.0<1;1,0>:f    r40.0<0;1,0>:f
(W)     mul (8|M0)               r45.0<1>:f    r13.0<1;1,0>:f    r40.0<0;1,0>:f
(W)     rnde (8|M0)              r46.0<1>:f    r42.0<1;1,0>:f                         {A@1}
(W)     rnde (8|M0)              r47.0<1>:f    r43.0<1;1,0>:f
(W)     rnde (8|M0)              r48.0<1>:f    r44.0<1;1,0>:f
(W)     rnde (8|M0)              r49.0<1>:f    r45.0<1;1,0>:f
(W)     mov (8|M0)               r50.0<1>:d    r46.0<1;1,0>:f                         {A@1}
(W)     mov (8|M0)               r51.0<1>:d    r47.0<1;1,0>:f
(W)     mov (8|M0)               r52.0<1>:d    r48.0<1;1,0>:f
(W)     mov (8|M0)               r53.0<1>:d    r49.0<1;1,0>:f
(W)     shr (8|M0)               r54.0<1>:ud   r50.0<1;1,0>:ud   8:w                  {A@1}
(W)     shr (8|M0)               r55.0<1>:ud   r51.0<1;1,0>:ud   8:w
(W)     shr (8|M0)               r56.0<1>:ud   r52.0<1;1,0>:ud   8:w
(W)     shr (8|M0)               r57.0<1>:ud   r53.0<1;1,0>:ud   8:w
// A dword narrows to byte 0 or 1 of a dword only, so bytes 2 and 3 go through r62..r65.
(W)     mov (8|M0)               r58.0<4>:b    r54.0<1;1,0>:d                         {A@1}
(W)     mov (8|M0)               r58.1<4>:b    r55.0<1;1,0>:d
(W)     mov (8|M0)               r62.0<4>:b    r56.0<1;1,0>:d
(W)     mov (8|M0)               r63.0<4>:b    r57.0<1;1,0>:d
(W)     mov (8|M0)               r60.0<4>:b    r50.0<1;1,0>:d
(W)     mov (8|M0)               r60.1<4>:b    r51.0<1;1,0>:d
(W)     mov (8|M0)               r64.0<4>:b    r52.0<1;1,0>:d
(W)     mov (8|M0)               r65.0<4>:b    r53.0<1;1,0>:d
(W)     mov (8|M0)               r58.2<4>:b    r62.0<4;1,0>:b                         {A@1}
(W)     mov (8|M0)               r58.3<4>:b    r63.0<4;1,0>:b
(W)     mov (8|M0)               r60.2<4>:b    r64.0<4;1,0>:b
(W)     mov (8|M0)               r60.3<4>:b    r65.0<4;1,0>:b
(W)     send.ugm (1|M0)          null     r19     r58:1   0x0            0x0200C584           {A@1,$4}
(W)     send.ugm (1|M0)          null     r21     r60:1   0x0            0x0200C584           {$5}
(W)     mov (8|M0)               r127.0<1>:ud  r0.0<1;1,0>:ud
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1}
