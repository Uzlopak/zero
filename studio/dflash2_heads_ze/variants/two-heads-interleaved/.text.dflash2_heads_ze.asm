// DFlash 2's norm and neox rotation of two heads of one row, in place, FP32. Grid (heads / 2, rows), group 256 = 16
// threads. Thread n holds elements d = 16m .. 16m+15 (64 bytes, one cache line), m = n & 7, of head 2 * group + h,
// h = n >> 3, in two registers:
//   n[d] = x[d] * weight[d] / sqrt(mean of x^2 + epsilon), then
//   x[d] = n[d] * cos(a) + (d < 64 ? -n[d + 64] : n[d - 64]) * sin(a),  a = (position + row) * theta^(-(d % 64) / 64)
// Each thread puts its x and weights into SLM (from 1024h: x at 64m, weights at 512 + 64m), and after the one barrier
// reads the whole head's x from there. The sum of squares is then a tree in registers, in the order of seven halving
// steps (element d with d + 64, then d + 32, .. d + 1), and the partner 64 away is thread n ^ 4's x and weights.
// The number of heads must be even.
L0:
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2: rope_base
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// The thread number n gives h = n >> 3 (r3.3), m = n & 7 (r3.4), 64m (r3.6); the head's SLM starts at 1024h (r27, its
// second half at r28); the thread's offsets there are 1024h + 64m (r16) and 512 more (r17), and the partner's, with
// 64(m ^ 4) = 64m ^ 256, r18 and r19. The head's number is 2 * group + h (r3.5), its address x + (row * heads + head)
// * 512: the row number in r8 (low) and r9.1 (high), then in bytes in r10; this thread's x in r11, its weights in r12,
// the position of row 0 in r14. The chains are interleaved, so that each instruction finds its operands ready.
(W)     and (1|M0)               r3.0<1>:ud    r2.2<0;1,0>:ud    0xFF:ud                   {A@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.6<0;1,0>:ud    r4.12<0;1,0>:uw           {A@1}
(W)     shl (1|M0)               r3.5<1>:ud    r2.1<0;1,0>:ud    1:w
(W)     shr (1|M0)               r3.3<1>:ud    r3.0<0;1,0>:ud    3:w                       {I@3}
(W)     mach (1|M0)              r7.0<1>:ud    r2.6<0;1,0>:ud    r4.6<0;1,0>:ud            {AccWrEn}
(W)     and (1|M0)               r3.4<1>:ud    r3.0<0;1,0>:ud    0x7:ud                    {I@5}
(W)     add (1|M0)               r3.5<1>:ud    r3.5<0;1,0>:ud    r3.3<0;1,0>:ud            {I@3}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud
(W)     shl (1|M0)               r3.6<1>:ud    r3.4<0;1,0>:ud    6:w                       {I@3}
(W)     shl (1|M0)               r27.0<1>:ud   r3.3<0;1,0>:ud    10:w                      {I@6}
(W)     addc (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r3.5<0;1,0>:ud            {AccWrEn,I@3}
(W)     mov (2|M0)               r14.0<1>:ud   r4.4<1;1,0>:ud
(W)     add (1|M0)               r16.0<1>:ud   r3.6<0;1,0>:ud    r27.0<0;1,0>:ud           {I@3}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud
(W)     shl (1|M0)               r9.2<1>:ud    r8.0<0;1,0>:ud    9:w                       {I@4}
(W)     add (1|M0)               r9.1<1>:ud    r7.0<0;1,0>:ud    r9.0<0;1,0>:ud            {I@2}
(W)     shr (1|M0)               r9.3<1>:ud    r8.0<0;1,0>:ud    23:w
(W)     addc (1|M0)              r10.0<1>:ud   r9.2<0;1,0>:ud    r4.0<0;1,0>:ud            {AccWrEn,I@3}
(W)     add (1|M0)               r17.0<1>:ud   r16.0<0;1,0>:ud   0x200:ud                  {I@6}
(W)     mov (1|M0)               r90.0<1>:ud   acc0.0<0;1,0>:ud
(W)     shl (1|M0)               r9.4<1>:ud    r9.1<0;1,0>:ud    9:w                       {I@5}
(W)     xor (1|M0)               r18.0<1>:ud   r16.0<0;1,0>:ud   0x100:ud
(W)     or (1|M0)                r9.5<1>:ud    r9.4<0;1,0>:ud    r9.3<0;1,0>:ud            {I@2}
(W)     addc (1|M0)              r11.0<1>:ud   r10.0<0;1,0>:ud   r3.6<0;1,0>:ud            {AccWrEn,I@6}
(W)     xor (1|M0)               r19.0<1>:ud   r17.0<0;1,0>:ud   0x100:ud                  {I@6}
(W)     mov (1|M0)               r91.0<1>:ud   acc0.0<0;1,0>:ud
(W)     add3 (1|M0)              r10.1<1>:ud   r90.0<0;0>:ud     r9.5<0;0>:ud      r4.1<0>:ud       {I@4}
(W)     addc (1|M0)              r12.0<1>:ud   r4.2<0;1,0>:ud    r3.6<0;1,0>:ud            {AccWrEn}
(W)     add (1|M0)               r28.0<1>:ud   r27.0<0;1,0>:ud   0x100:ud
(W)     mov (1|M0)               r92.0<1>:ud   acc0.0<0;1,0>:ud
(W)     add (1|M0)               r11.1<1>:ud   r10.1<0;1,0>:ud   r91.0<0;1,0>:ud           {I@4}
(W)     add (1|M0)               r12.1<1>:ud   r4.3<0;1,0>:ud    r92.0<0;1,0>:ud           {I@2}
(W)     send.ugm (1|M0)          r20      r11     null:0  0x0            0x0220D580           {A@1,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r22      r12     null:0  0x0            0x0220D580           {A@1,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r24      r14     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {$1.dst}
(W)     send.slm (1|M0)          null     r16     r20:2   0x0            0x0200D504           {A@1,$4} // wr:1+2, rd:0; store.slm.d32x16t.a32
        sync.nop                             null                             {$2.dst}
(W)     send.slm (1|M0)          null     r17     r22:2   0x0            0x0200D504           {A@1,$5} // wr:1+2, rd:0; store.slm.d32x16t.a32
(W)     send.slm (1|M0)          r25      r2      null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r26.2<1>:f    0.0:f
(W)     mov (2|M0)               r26.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r25.0<1;1,0>:ud                  {$6.dst}
(W)     send.gtwy (1|M0)         null     r26     null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null
// All 128 x in r32..r47, register i holding elements 8i .. 8i+7; the partner's weights in r48, r49 and x in r50, r51.
(W)     send.slm (1|M0)          r32      r27     null:0  0x0            0x0280F500           {A@1,$8} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r40      r28     null:0  0x0            0x0280F500           {A@1,$9} // wr:1+0, rd:8; load.slm.d32x64t.a32
(W)     send.slm (1|M0)          r48      r19     null:0  0x0            0x0220D500           {A@1,$10} // wr:1+0, rd:2; load.slm.d32x16t.a32
(W)     send.slm (1|M0)          r50      r18     null:0  0x0            0x0220D500           {A@1,$11} // wr:1+0, rd:2; load.slm.d32x16t.a32
// The squares first, then the halving steps: element d takes d + 64 (8 registers on), d + 32, d + 16, d + 8, and in the
// last register d + 4, d + 2, d + 1. Elements 8..15 sum up in r55, so that no add reads one register pair twice.
// The angles (d % 64 = 16 (n & 3) + lane, 8 more in the second register), the norm's factor and the partner's part are
// interleaved with the one-register steps, so that each instruction finds its operands ready.
        sync.nop                             null                             {$0.dst}
        sync.nop                             null                             {$3.dst}
        mul (8|M0)               r52.0<1>:f    r32.0<1;1,0>:f    r32.0<1;1,0>:f            {$8.dst}
        mul (8|M0)               r53.0<1>:f    r33.0<1;1,0>:f    r33.0<1;1,0>:f
        mul (8|M0)               r54.0<1>:f    r34.0<1;1,0>:f    r34.0<1;1,0>:f
        mul (8|M0)               r55.0<1>:f    r35.0<1;1,0>:f    r35.0<1;1,0>:f
        mul (8|M0)               r56.0<1>:f    r36.0<1;1,0>:f    r36.0<1;1,0>:f
        mul (8|M0)               r57.0<1>:f    r37.0<1;1,0>:f    r37.0<1;1,0>:f
        mul (8|M0)               r58.0<1>:f    r38.0<1;1,0>:f    r38.0<1;1,0>:f
        mul (8|M0)               r59.0<1>:f    r39.0<1;1,0>:f    r39.0<1;1,0>:f
        mul (8|M0)               r60.0<1>:f    r40.0<1;1,0>:f    r40.0<1;1,0>:f            {$9.dst}
        mul (8|M0)               r61.0<1>:f    r41.0<1;1,0>:f    r41.0<1;1,0>:f
        mul (8|M0)               r62.0<1>:f    r42.0<1;1,0>:f    r42.0<1;1,0>:f
        mul (8|M0)               r63.0<1>:f    r43.0<1;1,0>:f    r43.0<1;1,0>:f
        mul (8|M0)               r64.0<1>:f    r44.0<1;1,0>:f    r44.0<1;1,0>:f
        mul (8|M0)               r65.0<1>:f    r45.0<1;1,0>:f    r45.0<1;1,0>:f
        mul (8|M0)               r66.0<1>:f    r46.0<1;1,0>:f    r46.0<1;1,0>:f
        mul (8|M0)               r67.0<1>:f    r47.0<1;1,0>:f    r47.0<1;1,0>:f
        add (8|M0)               r52.0<1>:f    r52.0<1;1,0>:f    r60.0<1;1,0>:f            {F@1}
        add (8|M0)               r53.0<1>:f    r53.0<1;1,0>:f    r61.0<1;1,0>:f
        add (8|M0)               r54.0<1>:f    r54.0<1;1,0>:f    r62.0<1;1,0>:f
        add (8|M0)               r55.0<1>:f    r55.0<1;1,0>:f    r63.0<1;1,0>:f
        add (8|M0)               r56.0<1>:f    r56.0<1;1,0>:f    r64.0<1;1,0>:f
        add (8|M0)               r57.0<1>:f    r57.0<1;1,0>:f    r65.0<1;1,0>:f
        add (8|M0)               r58.0<1>:f    r58.0<1;1,0>:f    r66.0<1;1,0>:f
        add (8|M0)               r59.0<1>:f    r59.0<1;1,0>:f    r67.0<1;1,0>:f
        add (8|M0)               r52.0<1>:f    r52.0<1;1,0>:f    r56.0<1;1,0>:f            {F@1}
        add (8|M0)               r53.0<1>:f    r53.0<1;1,0>:f    r57.0<1;1,0>:f
        add (8|M0)               r54.0<1>:f    r54.0<1;1,0>:f    r58.0<1;1,0>:f
        add (8|M0)               r55.0<1>:f    r55.0<1;1,0>:f    r59.0<1;1,0>:f
        add (8|M0)               r52.0<1>:f    r52.0<1;1,0>:f    r54.0<1;1,0>:f            {F@1}
        add (8|M0)               r55.0<1>:f    r53.0<1;1,0>:f    r55.0<1;1,0>:f
(W)     and (1|M0)               r3.1<1>:ud    r3.0<0;1,0>:ud    3:ud
        add (8|M0)               r52.0<1>:f    r52.0<1;1,0>:f    r55.0<1;1,0>:f            {F@1}
        mov (8|M0)               r29.0<1>:uw   0x76543210:uv
(W)     shl (1|M0)               r3.2<1>:ud    r3.1<0;1,0>:ud    4:w                       {I@2}
(W)     mov (4|M0)               r56.0<1>:ud   r52.4<1;1,0>:ud                             {F@1}
(W)     add (4|M0)               r52.0<1>:f    r52.0<1;1,0>:f    r56.0<1;1,0>:f            {A@1}
        add (8|M0)               r30.0<1>:ud   r29.0<1;1,0>:uw   r3.2<0;1,0>:ud            {I@2}
(W)     mov (2|M0)               r54.0<1>:ud   r52.2<1;1,0>:ud                             {F@1}
        mov (8|M0)               r74.0<1>:f    r30.0<1;1,0>:ud                             {I@2}
(W)     add (2|M0)               r52.0<1>:f    r52.0<1;1,0>:f    r54.0<1;1,0>:f            {A@1}
(W)     math.log (1|M0)          r5.5<1>:f     r5.0<0;1,0>:f                    {$12}
(W)     add (1|M0)               r52.0<1>:f    r52.0<0;1,0>:f    r52.1<0;1,0>:f            {F@1}
        mul (8|M0)               acc0.0<1>:f   r74.0<1;1,0>:f    -2.0:f                    {F@3}
        add (8|M0)               r31.0<1>:ud   r30.0<1;1,0>:ud   0x8:ud                    {I@2}
(W)     mul (1|M0)               r78.0<1>:f    r52.0<0;1,0>:f    0.0078125:f               {F@2}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0.0078125:f
        mov (8|M0)               r75.0<1>:f    r31.0<1;1,0>:ud                             {I@1}
(W)     add (1|M0)               r78.1<1>:f    r78.0<0;1,0>:f    r4.7<0;1,0>:f             {F@3}
        mul (8|M0)               r74.0<1>:f    acc0.0<1;1,0>:f   r5.5<0;1,0>:f             {$12.dst}
        mul (8|M0)               acc0.0<1>:f   r75.0<1;1,0>:f    -2.0:f                    {F@3}
(W)     math.rsqt (1|M0)         r78.2<1>:f    r78.1<0;1,0>:f                   {@3,$15}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0.0078125:f
(W)     add (1|M0)               r5.3<1>:d     r24.0<0;1,0>:d    r2.6<0;1,0>:d
        math.exp (8|M0)          r76.0<1>:f    r74.0<1;1,0>:f                   {@3,$13}
        mul (8|M0)               r75.0<1>:f    acc0.0<1;1,0>:f   r5.5<0;1,0>:f
// n = x * rsqrt * weight: this thread's in r70, r71, the partner's in r72, r73; for d < 64 (m 0..3) the partner counts
// negative.
        mul (8|M0)               acc0.0<1>:f   r20.0<1;1,0>:f    r78.2<0;1,0>:f            {$15.dst}
(W)     mov (1|M0)               r5.4<1>:f     r5.3<0;1,0>:ud                   {I@1}
        math.exp (8|M0)          r77.0<1>:f    r75.0<1;1,0>:f                   {@3,$14}
        mul (8|M0)               r70.0<1>:f    acc0.0<1;1,0>:f   r22.0<1;1,0>:f
        mul (8|M0)               acc0.0<1>:f   r21.0<1;1,0>:f    r78.2<0;1,0>:f
        sync.nop                             null                             {$13.dst}
        mul (8|M0)               r76.0<1>:f    r76.0<1;1,0>:f    r5.4<0;1,0>:f             {F@3}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r3.8<0;1,0>:uw    0x4:uw
        mul (8|M0)               r71.0<1>:f    acc0.0<1;1,0>:f   r23.0<1;1,0>:f
        mul (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    r78.2<0;1,0>:f            {$11.dst}
        math.sin (8|M0)          r84.0<1>:f    r76.0<1;1,0>:f                   {@3,$0}
        mul (8|M0)               r72.0<1>:f    acc0.0<1;1,0>:f   r48.0<1;1,0>:f            {$10.dst}
        sync.nop                             null                             {$14.dst}
        mul (8|M0)               r77.0<1>:f    r77.0<1;1,0>:f    r5.4<0;1,0>:f
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r78.2<0;1,0>:f
        math.cos (8|M0)          r80.0<1>:f    r76.0<1;1,0>:f                   {$1}
(f0.0)  mov (8|M0)               r72.0<1>:f    -r72.0<1;1,0>:f                             {F@3}
        math.sin (8|M0)          r85.0<1>:f    r77.0<1;1,0>:f                   {@3,$2}
        mul (8|M0)               r73.0<1>:f    acc0.0<1;1,0>:f   r49.0<1;1,0>:f
        sync.nop                             null                             {$0.dst}
        mul (8|M0)               acc0.0<1>:f   r72.0<1;1,0>:f    r84.0<1;1,0>:f            {F@2}
        math.cos (8|M0)          r81.0<1>:f    r77.0<1;1,0>:f                   {$3}
(f0.0)  mov (8|M0)               r73.0<1>:f    -r73.0<1;1,0>:f                             {F@2}
        mad (8|M0)               r88.0<1>:f    acc0.0<1;0>:f     r80.0<1;0>:f      r70.0<1>:f       {$1.dst}
        sync.nop                             null                             {$2.dst}
        mul (8|M0)               acc0.0<1>:f   r73.0<1;1,0>:f    r85.0<1;1,0>:f            {F@2}
        mad (8|M0)               r89.0<1>:f    acc0.0<1;0>:f     r81.0<1;0>:f      r71.0<1>:f       {$3.dst}
(W)     send.ugm (1|M0)          null     r11     r88:2   0x0            0x0200D584           {A@1,$4} // wr:1+2, rd:0; store.ugm.d32x16t.a64
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {A@1,EOT} // wr:1+0, rd:0; end of thread
L2800:
(W)     mov (16|M0)              null<1>:ud    0xE174D0B5:ud
(W)     mov (16|M0)              null<1>:ud    0xD954DC2A:ud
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
