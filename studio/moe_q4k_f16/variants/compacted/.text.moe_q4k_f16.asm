// Each SIMD8 subgroup accumulates 32 routed entries by 32 output rows.
// The two X groups start at entries 0 and 32, then advance by 64.
// r4..99 and r213..244 hold four FP32 row tiles per route. r100..163
// hold decoded weights. r164..179 and r197..212 alternate activation
// tiles. The second buffer borrows the headers after scale extraction.
// r245..252 and r180..187 alternate DPAS products. The latter becomes
// a tile of ones for the activation sum once its last product is consumed.
L0:
(W)     mov (8|M0)               r254.0<1>:ud  0x0:ud
(W)     and (1|M0)               r254.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r254.2<1>:ud  r254.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.dc0 (8|M0)          r2       r254    null:0  0x0            0x022843FD           {$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r1.0<1>:ud    r0.0<1;1,0>:ud
(W)     sync.allrd                           null
(W)     sync.allwr                           null
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r0.0<1>:d   r1.7<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r0.1<1>:d   r1.1<0;1,0>:d     32:w               {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r1.6<0;1,0>:d     8:w               {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r1.8<0;1,0>:ub    5:w
(W)     add (1|M0)               r0.2<1>:d   r2.0<0;1,0>:d     r2.1<0;1,0>:d    {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d
(W)     shl (1|M0)               r248.0<1>:d   r0.0<0;1,0>:d   2:w               {Compacted,I@6}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r249     r248    null:0  a0.0        0x22108500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r0.3<1>:d   r249.0<0;1,0>:d                  {$0.dst}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r0.1<0;1,0>:ud  r0.3<0;1,0>:ud {I@1}
(W&~f0.0) jmpi                               Ldone
Lchunk:
(W)     shl (1|M0) r248.0<1>:d r0.0<0;1,0>:d 2:w {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r0.3<0;1,0>:d   -r0.1<0;1,0>:d
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@1}
(W)     shr (1|M0)               r2.0<1>:ud    r2.0<0;1,0>:ud    3:w               {I@1}
(W)     sel (1|M0)    (lt)f0.0   r0.4<1>:ud  r2.0<0;1,0>:ud    4:w               {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.4<0;1,0>:d
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r249     r248    null:0  a0.0        0x22108500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r2.0<1>:d     r249.0<0;1,0>:d   r0.1<0;1,0>:d  {Compacted,$0.dst}
(W)     shl (1|M0)               r3.7<1>:d     r2.4<0;1,0>:d     1:w
(W)     mul (1|M0)               r254.0<1>:d   r2.0<0;1,0>:d     r3.14<0;1,0>:uw  {I@1}
(W)     mul (1|M0)               r254.1<1>:d   r2.0<0;1,0>:d     r3.15<0;1,0>:uw
(W)     shl (1|M0)               r254.1<1>:d   r254.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r0.7<1>:d   r254.0<0;1,0>:d   r254.1<0;1,0>:d  {I@1}
(W)     shl (1|M0)               r3.6<1>:d     r2.4<0;1,0>:d     4:w
(W)     shr (1|M0)               r253.0<1>:ud  r2.4<0;1,0>:ud    8:w
(W)     mul (1|M0)               r253.0<1>:d   r253.0<0;1,0>:d   1152:w               {Compacted,I@1}
(W)     mul (1|M0)               r254.0<1>:d   r0.0<0;1,0>:d   r2.10<0;1,0>:uw
(W)     mul (1|M0)               r254.1<1>:d   r0.0<0;1,0>:d   r2.11<0;1,0>:uw
(W)     shl (1|M0)               r254.1<1>:d   r254.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r2.0<1>:d     r254.0<0;1,0>:d   r254.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r0.2<0;1,0>:d  {Compacted,I@1}
(W)     shr (1|M0)               r2.0<1>:ud    r2.0<0;1,0>:ud    3:w               {I@1}
(W)     mul (1|M0)               r254.0<1>:d   r2.0<0;1,0>:d     r253.0<0;1,0>:uw {I@1}
(W)     mul (1|M0)               r254.1<1>:d   r2.0<0;1,0>:d     r253.1<0;1,0>:uw
(W)     shl (1|M0)               r254.1<1>:d   r254.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r253.1<1>:d   r254.0<0;1,0>:d   r254.1<0;1,0>:d  {I@1}
(W)     add (1|M0)               r253.1<1>:d   r253.1<0;1,0>:d   r2.7<0;1,0>:d    {I@1}
(W)     mul (1|M0)               r254.0<1>:d   r0.0<0;1,0>:d   r2.12<0;1,0>:uw
(W)     mul (1|M0)               r254.1<1>:d   r0.0<0;1,0>:d   r2.13<0;1,0>:uw
(W)     shl (1|M0)               r254.1<1>:d   r254.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r2.0<1>:d     r254.0<0;1,0>:d   r254.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r0.1<0;1,0>:d  {Compacted,I@1}
(W)     shl (1|M0)               r253.2<1>:d   r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r253.3<1>:d   r2.5<0;1,0>:d     2:w
(W)     shr (1|M0)               r0.5<1>:ud  r2.4<0;1,0>:ud    5:w
(W)     mov (1|M0)               r0.6<1>:d   0:w
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d
(W)     mov (1|M0)               a0.1<1>:ud    r3.1<0;1,0>:d
(W)     mov (1|M0)               a0.2<1>:ud    r3.3<0;1,0>:d
(W)     mov (1|M0)               a0.3<1>:ud    r3.5<0;1,0>:d
        mov (8|M0) r4.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r5.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r6.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r7.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r8.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r9.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r10.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r11.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r12.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r13.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r14.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r15.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r16.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r17.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r18.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r19.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r20.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r21.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r22.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r23.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r24.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r25.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r26.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r27.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r28.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r29.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r30.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r31.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r32.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r33.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r34.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r35.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r36.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r37.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r38.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r39.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r40.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r41.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r42.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r43.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r44.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r45.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r46.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r47.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r48.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r49.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r50.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r51.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r52.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r53.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r54.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r55.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r56.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r57.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r58.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r59.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r60.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r61.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r62.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r63.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r64.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r65.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r66.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r67.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r68.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r69.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r70.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r71.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r72.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r73.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r74.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r75.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r76.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r77.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r78.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r79.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r80.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r81.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r82.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r83.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r84.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r85.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r86.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r87.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r88.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r89.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r90.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r91.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r92.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r93.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r94.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r95.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r96.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r97.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r98.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r99.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r213.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r214.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r215.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r216.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r217.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r218.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r219.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r220.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r221.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r222.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r223.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r224.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r225.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r226.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r227.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r228.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r229.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r230.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r231.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r232.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r233.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r234.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r235.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r236.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r237.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r238.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r239.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r240.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r241.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r242.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r243.0<1>:f 0.0:f {Compacted}
        mov (8|M0) r244.0<1>:f 0.0:f {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:ud    r0.5<0;1,0>:ud  0:w
(W&f0.0) jmpi                                Lstore
// A pair a + 256*b times 257 leaves a and b in bytes 0 and 2.
// Insert these nibbles as FP16 mantissas at exponent 10, then subtract
// 1024 exactly to obtain the original integers in DPAS pair order.
(W) mov (1|M0) r254.0<1>:ud 0x000F000F:ud
(W) mov (1|M0) r254.1<1>:ud 0x64006400:ud
// Consume two 32-channel steps per iteration. K is a multiple of 256.
// The low half can mask the packed bytes directly, with no shift.
Lstep:
(W)     and (1|M0)               r253.4<1>:d   r0.6<0;1,0>:d   7:w
(W)     shr (1|M0)               r2.0<1>:ud    r0.6<0;1,0>:ud  3:w
(W)     mul (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     1152:w               {Compacted,I@1}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r253.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r253.0<0;1,0>:d  {Compacted,I@1}
(W)     shr (1|M0)               r2.2<1>:ud    r253.4<0;1,0>:ud  1:w               {I@5}
(W)     shl (1|M0)               r2.2<1>:d     r2.2<0;1,0>:d     8:w               {I@1}
(W)     add (1|M0)               r2.2<1>:d     r2.2<0;1,0>:d     128:w               {I@1}
(W)     shl (1|M0)               r2.3<1>:d     r0.6<0;1,0>:d   9:w
(W)     add (1|M0)               r2.3<1>:d     r2.3<0;1,0>:d     r0.7<0;1,0>:d  {I@1}
// Eight interleaved rows give a 128-byte header (d, dmin, packed
// scales/minima) followed by four 256-byte nibble panels.
// Header bytes 32 and 64 begin the scale and minimum words. For j < 4
// use their low six bits per byte. For j >= 4 their top two bits extend
// the low and high nibbles of the corresponding byte at offset 96.
// r2.2 is the byte offset to panel j/2. Even j uses the low nibble.
(W)     add (1|M0) r253.6<1>:ud r2.1<0;1,0>:ud r253.0<0;1,0>:ud
(W)     add (1|M0) r253.7<1>:ud r253.6<0;1,0>:ud r253.0<0;1,0>:ud {I@1}
        sync.nop null {I@1,Compacted}
// Give each send its own address until sync.allrd. The weight and
// activation addresses borrow the scale registers before decode.
(W)     mov (1|M0) r248.0<1>:d r2.0<0;1,0>:d
(W)     mov (1|M0) r249.0<1>:d r2.1<0;1,0>:d
(W)     mov (1|M0) r250.0<1>:d r253.6<0;1,0>:d
(W)     mov (1|M0) r251.0<1>:d r253.7<0;1,0>:d
(W)     send.ugm (1|M0) r197 r248 null:0 a0.1 0x2240E500 {ExBSO,A@1,$4}
(W)     send.ugm (1|M0) r201 r249 null:0 a0.1 0x2240E500 {ExBSO,$5}
(W)     send.ugm (1|M0) r205 r250 null:0 a0.1 0x2240E500 {ExBSO,$6}
(W)     send.ugm (1|M0) r209 r251 null:0 a0.1 0x2240E500 {ExBSO,$7}
(W)     add (1|M0) r188.0<1>:d r2.0<0;1,0>:d r2.2<0;1,0>:d {Compacted}
(W)     add (1|M0) r189.0<1>:d r2.1<0;1,0>:d r2.2<0;1,0>:d
(W)     add (1|M0) r190.0<1>:d r253.6<0;1,0>:d r2.2<0;1,0>:d
(W)     add (1|M0) r191.0<1>:d r253.7<0;1,0>:d r2.2<0;1,0>:d
(W)     send.ugm (1|M0) r100 r188 null:0 a0.1 0x2280F500 {ExBSO,A@1,$8}
(W)     send.ugm (1|M0) r116 r189 null:0 a0.1 0x2280F500 {ExBSO,$9}
(W)     send.ugm (1|M0) r132 r190 null:0 a0.1 0x2280F500 {ExBSO,$10}
(W)     send.ugm (1|M0) r148 r191 null:0 a0.1 0x2280F500 {ExBSO,$11}
(W)     mov (1|M0) r192.0<1>:d r2.3<0;1,0>:d {I@1}
(W)     add (1|M0) r193.0<1>:d r2.3<0;1,0>:d 256:w {Compacted}
(W)     send.ugm (1|M0) r164 r192 null:0 a0.0 0x2280F500 {ExBSO,A@2,$1}
(W)     send.ugm (1|M0) r172 r193 null:0 a0.0 0x2280F500 {ExBSO,A@1,$2}
(W)     add (1|M0)               r253.6<1>:d   r253.4<0;1,0>:d   -4:w
(W)     shl (1|M0)               r253.6<1>:d   r253.6<0;1,0>:d   3:w               {I@1}
(W)     add (1|M0)               r253.7<1>:d   r253.6<0;1,0>:d   6:w               {I@1}
(W)     shl (1|M0)               r2.3<1>:d     r253.4<0;1,0>:d   3:w
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r253.4<0;1,0>:ud  4:w
(W)     sync.allrd                           null
// Start each eight-row decode as soon as its header and panel arrive.
        sync.allwr ($4,$8)
(W&~f0.1) jmpi                               Lhigh0
        shr (8|M0)               r189.0<1>:ud  r198.0<1;1,0>:ud  r2.3<0;1,0>:d    {I@3}
        shr (8|M0)               r190.0<1>:ud  r199.0<1;1,0>:ud  r2.3<0;1,0>:d
        and (8|M0)               r189.0<1>:ud  r189.0<1;1,0>:ud  63:w               {I@2}
        and (8|M0)               r190.0<1>:ud  r190.0<1;1,0>:ud  63:w               {I@2}
(W)     jmpi                                 Lscaled0
Lhigh0:
        shr (8|M0)               r188.0<1>:ud  r200.0<1;1,0>:ud  r253.6<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  255:w               {I@1}
        and (8|M0)               r189.0<1>:ud  r188.0<1;1,0>:ud  15:w               {I@1}
        shr (8|M0)               r190.0<1>:ud  r188.0<1;1,0>:ud  4:w
        shr (8|M0)               r188.0<1>:ud  r198.0<1;1,0>:ud  r253.7<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r189.0<1>:ud  r189.0<1;1,0>:ud  r188.0<1;1,0>:ud {Compacted,I@1}
        shr (8|M0)               r188.0<1>:ud  r199.0<1;1,0>:ud  r253.7<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r190.0<1>:ud  r190.0<1;1,0>:ud  r188.0<1;1,0>:ud {Compacted,I@1}
Lscaled0:
        mov (8|M0)               r189.0<1>:f   r189.0<1;1,0>:ud                 {Compacted,I@5}
        mov (8|M0)               r190.0<1>:f   r190.0<1;1,0>:ud                 {Compacted,I@1}
        mov (8|M0)               r188.0<1>:f   r197.0<1;1,0>:hf
        mul (8|M0)               r189.0<1>:f   r189.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted,F@1}
        mov (8|M0)               r188.0<1>:f   -r197.8<1;1,0>:hf
        mul (8|M0)               r190.0<1>:f   r190.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted,F@1}
        sync.nop null {A@1,Compacted}
        and (8|M0) r108.0<1>:ud r100.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r109.0<1>:ud r101.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r110.0<1>:ud r102.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r111.0<1>:ud r103.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r112.0<1>:ud r104.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r113.0<1>:ud r105.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r114.0<1>:ud r106.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r115.0<1>:ud r107.0<1;1,0>:ud 0x0F0F0F0F:ud
        sync.nop null {I@1,Compacted}
        mul (8|M0) r100.0<1>:ud r108.0<2;1,0>:uw 257:uw
        mul (8|M0) r101.0<1>:ud r108.1<2;1,0>:uw 257:uw
        mul (8|M0) r102.0<1>:ud r109.0<2;1,0>:uw 257:uw
        mul (8|M0) r103.0<1>:ud r109.1<2;1,0>:uw 257:uw
        mul (8|M0) r104.0<1>:ud r110.0<2;1,0>:uw 257:uw
        mul (8|M0) r105.0<1>:ud r110.1<2;1,0>:uw 257:uw
        mul (8|M0) r106.0<1>:ud r111.0<2;1,0>:uw 257:uw
        mul (8|M0) r107.0<1>:ud r111.1<2;1,0>:uw 257:uw
        mul (8|M0) r108.0<1>:ud r112.0<2;1,0>:uw 257:uw
        mul (8|M0) r109.0<1>:ud r112.1<2;1,0>:uw 257:uw
        mul (8|M0) r110.0<1>:ud r113.0<2;1,0>:uw 257:uw
        mul (8|M0) r111.0<1>:ud r113.1<2;1,0>:uw 257:uw
        mul (8|M0) r112.0<1>:ud r114.0<2;1,0>:uw 257:uw
        mul (8|M0) r113.0<1>:ud r114.1<2;1,0>:uw 257:uw
        mul (8|M0) r114.0<1>:ud r115.0<2;1,0>:uw 257:uw
        mul (8|M0) r115.0<1>:ud r115.1<2;1,0>:uw 257:uw
        sync.nop null {I@1,Compacted}
        bfn.0xF8 (8|M0) r100.0<1>:ud r100.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r101.0<1>:ud r101.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r102.0<1>:ud r102.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r103.0<1>:ud r103.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r104.0<1>:ud r104.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r105.0<1>:ud r105.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r106.0<1>:ud r106.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r107.0<1>:ud r107.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r108.0<1>:ud r108.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r109.0<1>:ud r109.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r110.0<1>:ud r110.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r111.0<1>:ud r111.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r112.0<1>:ud r112.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r113.0<1>:ud r113.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r114.0<1>:ud r114.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r115.0<1>:ud r115.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        sync.nop null {I@1,Compacted}
        add (8|M0) r100.0<1>:hf r100.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r100.8<1>:hf r100.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.0<1>:hf r101.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.8<1>:hf r101.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.0<1>:hf r102.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.8<1>:hf r102.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.0<1>:hf r103.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.8<1>:hf r103.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.0<1>:hf r104.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.8<1>:hf r104.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.0<1>:hf r105.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.8<1>:hf r105.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.0<1>:hf r106.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.8<1>:hf r106.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.0<1>:hf r107.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.8<1>:hf r107.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.0<1>:hf r108.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.8<1>:hf r108.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.0<1>:hf r109.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.8<1>:hf r109.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.0<1>:hf r110.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.8<1>:hf r110.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.0<1>:hf r111.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.8<1>:hf r111.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r112.0<1>:hf r112.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r112.8<1>:hf r112.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r113.0<1>:hf r113.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r113.8<1>:hf r113.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r114.0<1>:hf r114.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r114.8<1>:hf r114.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r115.0<1>:hf r115.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r115.8<1>:hf r115.8<1;1,0>:hf -1024.0:hf
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r253.4<0;1,0>:ud  4:w
        sync.allwr ($5,$9)
(W&~f0.1) jmpi                               Lhigh1
        shr (8|M0)               r191.0<1>:ud  r202.0<1;1,0>:ud  r2.3<0;1,0>:d    {I@3}
        shr (8|M0)               r192.0<1>:ud  r203.0<1;1,0>:ud  r2.3<0;1,0>:d
        and (8|M0)               r191.0<1>:ud  r191.0<1;1,0>:ud  63:w               {I@2}
        and (8|M0)               r192.0<1>:ud  r192.0<1;1,0>:ud  63:w               {I@2}
(W)     jmpi                                 Lscaled1
Lhigh1:
        shr (8|M0)               r188.0<1>:ud  r204.0<1;1,0>:ud  r253.6<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  255:w               {I@1}
        and (8|M0)               r191.0<1>:ud  r188.0<1;1,0>:ud  15:w               {I@1}
        shr (8|M0)               r192.0<1>:ud  r188.0<1;1,0>:ud  4:w
        shr (8|M0)               r188.0<1>:ud  r202.0<1;1,0>:ud  r253.7<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r191.0<1>:ud  r191.0<1;1,0>:ud  r188.0<1;1,0>:ud {Compacted,I@1}
        shr (8|M0)               r188.0<1>:ud  r203.0<1;1,0>:ud  r253.7<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r192.0<1>:ud  r192.0<1;1,0>:ud  r188.0<1;1,0>:ud {Compacted,I@1}
Lscaled1:
        mov (8|M0)               r191.0<1>:f   r191.0<1;1,0>:ud                 {Compacted,I@5}
        mov (8|M0)               r192.0<1>:f   r192.0<1;1,0>:ud                 {Compacted,I@1}
        mov (8|M0)               r188.0<1>:f   r201.0<1;1,0>:hf
        mul (8|M0)               r191.0<1>:f   r191.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted,F@1}
        mov (8|M0)               r188.0<1>:f   -r201.8<1;1,0>:hf
        mul (8|M0)               r192.0<1>:f   r192.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted,F@1}
        sync.nop null {A@1,Compacted}
        and (8|M0) r124.0<1>:ud r116.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r125.0<1>:ud r117.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r126.0<1>:ud r118.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r127.0<1>:ud r119.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r128.0<1>:ud r120.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r129.0<1>:ud r121.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r130.0<1>:ud r122.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r131.0<1>:ud r123.0<1;1,0>:ud 0x0F0F0F0F:ud
        sync.nop null {I@1,Compacted}
        mul (8|M0) r116.0<1>:ud r124.0<2;1,0>:uw 257:uw
        mul (8|M0) r117.0<1>:ud r124.1<2;1,0>:uw 257:uw
        mul (8|M0) r118.0<1>:ud r125.0<2;1,0>:uw 257:uw
        mul (8|M0) r119.0<1>:ud r125.1<2;1,0>:uw 257:uw
        mul (8|M0) r120.0<1>:ud r126.0<2;1,0>:uw 257:uw
        mul (8|M0) r121.0<1>:ud r126.1<2;1,0>:uw 257:uw
        mul (8|M0) r122.0<1>:ud r127.0<2;1,0>:uw 257:uw
        mul (8|M0) r123.0<1>:ud r127.1<2;1,0>:uw 257:uw
        mul (8|M0) r124.0<1>:ud r128.0<2;1,0>:uw 257:uw
        mul (8|M0) r125.0<1>:ud r128.1<2;1,0>:uw 257:uw
        mul (8|M0) r126.0<1>:ud r129.0<2;1,0>:uw 257:uw
        mul (8|M0) r127.0<1>:ud r129.1<2;1,0>:uw 257:uw
        mul (8|M0) r128.0<1>:ud r130.0<2;1,0>:uw 257:uw
        mul (8|M0) r129.0<1>:ud r130.1<2;1,0>:uw 257:uw
        mul (8|M0) r130.0<1>:ud r131.0<2;1,0>:uw 257:uw
        mul (8|M0) r131.0<1>:ud r131.1<2;1,0>:uw 257:uw
        sync.nop null {I@1,Compacted}
        bfn.0xF8 (8|M0) r116.0<1>:ud r116.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r117.0<1>:ud r117.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r118.0<1>:ud r118.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r119.0<1>:ud r119.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r120.0<1>:ud r120.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r121.0<1>:ud r121.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r122.0<1>:ud r122.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r123.0<1>:ud r123.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r124.0<1>:ud r124.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r125.0<1>:ud r125.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r126.0<1>:ud r126.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r127.0<1>:ud r127.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r128.0<1>:ud r128.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r129.0<1>:ud r129.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r130.0<1>:ud r130.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r131.0<1>:ud r131.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        sync.nop null {I@1,Compacted}
        add (8|M0) r116.0<1>:hf r116.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r116.8<1>:hf r116.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r117.0<1>:hf r117.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r117.8<1>:hf r117.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r118.0<1>:hf r118.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r118.8<1>:hf r118.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r119.0<1>:hf r119.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r119.8<1>:hf r119.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r120.0<1>:hf r120.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r120.8<1>:hf r120.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r121.0<1>:hf r121.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r121.8<1>:hf r121.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r122.0<1>:hf r122.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r122.8<1>:hf r122.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r123.0<1>:hf r123.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r123.8<1>:hf r123.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r124.0<1>:hf r124.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r124.8<1>:hf r124.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r125.0<1>:hf r125.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r125.8<1>:hf r125.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r126.0<1>:hf r126.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r126.8<1>:hf r126.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r127.0<1>:hf r127.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r127.8<1>:hf r127.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r128.0<1>:hf r128.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r128.8<1>:hf r128.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r129.0<1>:hf r129.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r129.8<1>:hf r129.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r130.0<1>:hf r130.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r130.8<1>:hf r130.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r131.0<1>:hf r131.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r131.8<1>:hf r131.8<1;1,0>:hf -1024.0:hf
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r253.4<0;1,0>:ud  4:w
        sync.allwr ($6,$10)
(W&~f0.1) jmpi                               Lhigh2
        shr (8|M0)               r193.0<1>:ud  r206.0<1;1,0>:ud  r2.3<0;1,0>:d    {I@3}
        shr (8|M0)               r194.0<1>:ud  r207.0<1;1,0>:ud  r2.3<0;1,0>:d
        and (8|M0)               r193.0<1>:ud  r193.0<1;1,0>:ud  63:w               {I@2}
        and (8|M0)               r194.0<1>:ud  r194.0<1;1,0>:ud  63:w               {I@2}
(W)     jmpi                                 Lscaled2
Lhigh2:
        shr (8|M0)               r188.0<1>:ud  r208.0<1;1,0>:ud  r253.6<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  255:w               {I@1}
        and (8|M0)               r193.0<1>:ud  r188.0<1;1,0>:ud  15:w               {I@1}
        shr (8|M0)               r194.0<1>:ud  r188.0<1;1,0>:ud  4:w
        shr (8|M0)               r188.0<1>:ud  r206.0<1;1,0>:ud  r253.7<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r193.0<1>:ud  r193.0<1;1,0>:ud  r188.0<1;1,0>:ud {Compacted,I@1}
        shr (8|M0)               r188.0<1>:ud  r207.0<1;1,0>:ud  r253.7<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r194.0<1>:ud  r194.0<1;1,0>:ud  r188.0<1;1,0>:ud {Compacted,I@1}
Lscaled2:
        mov (8|M0)               r193.0<1>:f   r193.0<1;1,0>:ud                 {Compacted,I@5}
        mov (8|M0)               r194.0<1>:f   r194.0<1;1,0>:ud                 {Compacted,I@1}
        mov (8|M0)               r188.0<1>:f   r205.0<1;1,0>:hf
        mul (8|M0)               r193.0<1>:f   r193.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted,F@1}
        mov (8|M0)               r188.0<1>:f   -r205.8<1;1,0>:hf
        mul (8|M0)               r194.0<1>:f   r194.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted,F@1}
        sync.nop null {A@1,Compacted}
        and (8|M0) r140.0<1>:ud r132.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r141.0<1>:ud r133.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r142.0<1>:ud r134.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r143.0<1>:ud r135.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r144.0<1>:ud r136.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r145.0<1>:ud r137.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r146.0<1>:ud r138.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r147.0<1>:ud r139.0<1;1,0>:ud 0x0F0F0F0F:ud
        sync.nop null {I@1,Compacted}
        mul (8|M0) r132.0<1>:ud r140.0<2;1,0>:uw 257:uw
        mul (8|M0) r133.0<1>:ud r140.1<2;1,0>:uw 257:uw
        mul (8|M0) r134.0<1>:ud r141.0<2;1,0>:uw 257:uw
        mul (8|M0) r135.0<1>:ud r141.1<2;1,0>:uw 257:uw
        mul (8|M0) r136.0<1>:ud r142.0<2;1,0>:uw 257:uw
        mul (8|M0) r137.0<1>:ud r142.1<2;1,0>:uw 257:uw
        mul (8|M0) r138.0<1>:ud r143.0<2;1,0>:uw 257:uw
        mul (8|M0) r139.0<1>:ud r143.1<2;1,0>:uw 257:uw
        mul (8|M0) r140.0<1>:ud r144.0<2;1,0>:uw 257:uw
        mul (8|M0) r141.0<1>:ud r144.1<2;1,0>:uw 257:uw
        mul (8|M0) r142.0<1>:ud r145.0<2;1,0>:uw 257:uw
        mul (8|M0) r143.0<1>:ud r145.1<2;1,0>:uw 257:uw
        mul (8|M0) r144.0<1>:ud r146.0<2;1,0>:uw 257:uw
        mul (8|M0) r145.0<1>:ud r146.1<2;1,0>:uw 257:uw
        mul (8|M0) r146.0<1>:ud r147.0<2;1,0>:uw 257:uw
        mul (8|M0) r147.0<1>:ud r147.1<2;1,0>:uw 257:uw
        sync.nop null {I@1,Compacted}
        bfn.0xF8 (8|M0) r132.0<1>:ud r132.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r133.0<1>:ud r133.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r134.0<1>:ud r134.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r135.0<1>:ud r135.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r136.0<1>:ud r136.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r137.0<1>:ud r137.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r138.0<1>:ud r138.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r139.0<1>:ud r139.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r140.0<1>:ud r140.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r141.0<1>:ud r141.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r142.0<1>:ud r142.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r143.0<1>:ud r143.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r144.0<1>:ud r144.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r145.0<1>:ud r145.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r146.0<1>:ud r146.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r147.0<1>:ud r147.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        sync.nop null {I@1,Compacted}
        add (8|M0) r132.0<1>:hf r132.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r132.8<1>:hf r132.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r133.0<1>:hf r133.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r133.8<1>:hf r133.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r134.0<1>:hf r134.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r134.8<1>:hf r134.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r135.0<1>:hf r135.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r135.8<1>:hf r135.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r136.0<1>:hf r136.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r136.8<1>:hf r136.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r137.0<1>:hf r137.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r137.8<1>:hf r137.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r138.0<1>:hf r138.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r138.8<1>:hf r138.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r139.0<1>:hf r139.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r139.8<1>:hf r139.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r140.0<1>:hf r140.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r140.8<1>:hf r140.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r141.0<1>:hf r141.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r141.8<1>:hf r141.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r142.0<1>:hf r142.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r142.8<1>:hf r142.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r143.0<1>:hf r143.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r143.8<1>:hf r143.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r144.0<1>:hf r144.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r144.8<1>:hf r144.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r145.0<1>:hf r145.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r145.8<1>:hf r145.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r146.0<1>:hf r146.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r146.8<1>:hf r146.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r147.0<1>:hf r147.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r147.8<1>:hf r147.8<1;1,0>:hf -1024.0:hf
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r253.4<0;1,0>:ud  4:w
        sync.allwr ($7,$11)
(W&~f0.1) jmpi                               Lhigh3
        shr (8|M0)               r195.0<1>:ud  r210.0<1;1,0>:ud  r2.3<0;1,0>:d    {I@3}
        shr (8|M0)               r196.0<1>:ud  r211.0<1;1,0>:ud  r2.3<0;1,0>:d
        and (8|M0)               r195.0<1>:ud  r195.0<1;1,0>:ud  63:w               {I@2}
        and (8|M0)               r196.0<1>:ud  r196.0<1;1,0>:ud  63:w               {I@2}
(W)     jmpi                                 Lscaled3
Lhigh3:
        shr (8|M0)               r188.0<1>:ud  r212.0<1;1,0>:ud  r253.6<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  255:w               {I@1}
        and (8|M0)               r195.0<1>:ud  r188.0<1;1,0>:ud  15:w               {I@1}
        shr (8|M0)               r196.0<1>:ud  r188.0<1;1,0>:ud  4:w
        shr (8|M0)               r188.0<1>:ud  r210.0<1;1,0>:ud  r253.7<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r195.0<1>:ud  r195.0<1;1,0>:ud  r188.0<1;1,0>:ud {Compacted,I@1}
        shr (8|M0)               r188.0<1>:ud  r211.0<1;1,0>:ud  r253.7<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r196.0<1>:ud  r196.0<1;1,0>:ud  r188.0<1;1,0>:ud {Compacted,I@1}
Lscaled3:
        mov (8|M0)               r195.0<1>:f   r195.0<1;1,0>:ud                 {Compacted,I@5}
        mov (8|M0)               r196.0<1>:f   r196.0<1;1,0>:ud                 {Compacted,I@1}
        mov (8|M0)               r188.0<1>:f   r209.0<1;1,0>:hf
        mul (8|M0)               r195.0<1>:f   r195.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted,F@1}
        mov (8|M0)               r188.0<1>:f   -r209.8<1;1,0>:hf
        mul (8|M0)               r196.0<1>:f   r196.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted,F@1}
        sync.nop null {A@1,Compacted}
(W)     shl (1|M0) r253.6<1>:d r0.6<0;1,0>:d 9:w
(W)     add (1|M0) r253.6<1>:d r253.6<0;1,0>:d r0.7<0;1,0>:d {I@1}
(W)     cmp (1|M0) (gt)f0.1 null<1>:ud r0.4<0;1,0>:ud 1:ud
(W&~f0.1) jmpi LnoAct1
(W)     add (1|M0) r245.0<1>:d r253.6<0;1,0>:d r3.6<0;1,0>:d {I@1,Compacted}
(W)     add (1|M0) r255.0<1>:d r245.0<0;1,0>:d 256:w {I@1,Compacted}
(W)     mov (1|M0) r253.6<1>:d r245.0<0;1,0>:d {I@1}
(W)     send.ugm (1|M0) r197 r245 null:0 a0.0 0x2280F500 {ExBSO,A@2,$12}
(W)     send.ugm (1|M0) r205 r255 null:0 a0.0 0x2280F500 {ExBSO,A@1,$13}
        sync.allrd ($12,$13)
LnoAct1:
        sync.nop null {A@1,Compacted}
        and (8|M0) r156.0<1>:ud r148.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r157.0<1>:ud r149.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r158.0<1>:ud r150.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r159.0<1>:ud r151.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r160.0<1>:ud r152.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r161.0<1>:ud r153.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r162.0<1>:ud r154.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r163.0<1>:ud r155.0<1;1,0>:ud 0x0F0F0F0F:ud
        sync.nop null {I@1,Compacted}
        mul (8|M0) r148.0<1>:ud r156.0<2;1,0>:uw 257:uw
        mul (8|M0) r149.0<1>:ud r156.1<2;1,0>:uw 257:uw
        mul (8|M0) r150.0<1>:ud r157.0<2;1,0>:uw 257:uw
        mul (8|M0) r151.0<1>:ud r157.1<2;1,0>:uw 257:uw
        mul (8|M0) r152.0<1>:ud r158.0<2;1,0>:uw 257:uw
        mul (8|M0) r153.0<1>:ud r158.1<2;1,0>:uw 257:uw
        mul (8|M0) r154.0<1>:ud r159.0<2;1,0>:uw 257:uw
        mul (8|M0) r155.0<1>:ud r159.1<2;1,0>:uw 257:uw
        mul (8|M0) r156.0<1>:ud r160.0<2;1,0>:uw 257:uw
        mul (8|M0) r157.0<1>:ud r160.1<2;1,0>:uw 257:uw
        mul (8|M0) r158.0<1>:ud r161.0<2;1,0>:uw 257:uw
        mul (8|M0) r159.0<1>:ud r161.1<2;1,0>:uw 257:uw
        mul (8|M0) r160.0<1>:ud r162.0<2;1,0>:uw 257:uw
        mul (8|M0) r161.0<1>:ud r162.1<2;1,0>:uw 257:uw
        mul (8|M0) r162.0<1>:ud r163.0<2;1,0>:uw 257:uw
        mul (8|M0) r163.0<1>:ud r163.1<2;1,0>:uw 257:uw
        sync.nop null {I@1,Compacted}
        bfn.0xF8 (8|M0) r148.0<1>:ud r148.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r149.0<1>:ud r149.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r150.0<1>:ud r150.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r151.0<1>:ud r151.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r152.0<1>:ud r152.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r153.0<1>:ud r153.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r154.0<1>:ud r154.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r155.0<1>:ud r155.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r156.0<1>:ud r156.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r157.0<1>:ud r157.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r158.0<1>:ud r158.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r159.0<1>:ud r159.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r160.0<1>:ud r160.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r161.0<1>:ud r161.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r162.0<1>:ud r162.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r163.0<1>:ud r163.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        sync.nop null {I@1,Compacted}
        add (8|M0) r148.0<1>:hf r148.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r148.8<1>:hf r148.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r149.0<1>:hf r149.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r149.8<1>:hf r149.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r150.0<1>:hf r150.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r150.8<1>:hf r150.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r151.0<1>:hf r151.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r151.8<1>:hf r151.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r152.0<1>:hf r152.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r152.8<1>:hf r152.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r153.0<1>:hf r153.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r153.8<1>:hf r153.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r154.0<1>:hf r154.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r154.8<1>:hf r154.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r155.0<1>:hf r155.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r155.8<1>:hf r155.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r156.0<1>:hf r156.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r156.8<1>:hf r156.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r157.0<1>:hf r157.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r157.8<1>:hf r157.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r158.0<1>:hf r158.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r158.8<1>:hf r158.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r159.0<1>:hf r159.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r159.8<1>:hf r159.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r160.0<1>:hf r160.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r160.8<1>:hf r160.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r161.0<1>:hf r161.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r161.8<1>:hf r161.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r162.0<1>:hf r162.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r162.8<1>:hf r162.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r163.0<1>:hf r163.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r163.8<1>:hf r163.8<1;1,0>:hf -1024.0:hf
(W)     sync.nop null {A@1,Compacted}
// Reload a buffer two tiles ahead only after the sum DPAS has read it.
// Wait for the sends to consume their addresses before reusing them.
// Each row group receives its scale FMA followed by its minimum FMA.
// Route tile 0
        sync.allwr ($1,$2)
        dpas.8x8 (8|M0) r245:f null:f r100:hf r164.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r108:hf r172.0:hf {$0}
        dpas.8x8 (8|M0) r180:f null:f r116:hf r164.0:hf {$3}
        dpas.8x8 (8|M0) r180:f r180:f r124:hf r172.0:hf {$3}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r4.0<1>:f r4.0<1;0>:f r189.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r189.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r12.0<1>:f r12.0<1;0>:f r189.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r189.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r189.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f r189.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r189.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r32.0<1>:f r32.0<1;0>:f r189.0<1;0>:f r252.0<1>:f {Compacted}
        dpas.8x8 (8|M0) r245:f null:f r132:hf r164.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r140:hf r172.0:hf {$0}
        sync.nop null {$3.dst,Compacted}
        mad (8|M0) r5.0<1>:f r5.0<1;0>:f r191.0<1;0>:f r180.0<1>:f {A@1,Compacted}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r191.0<1;0>:f r181.0<1>:f {Compacted}
        mad (8|M0) r13.0<1>:f r13.0<1;0>:f r191.0<1;0>:f r182.0<1>:f {Compacted}
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r191.0<1;0>:f r183.0<1>:f {Compacted}
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r191.0<1;0>:f r184.0<1>:f {Compacted}
        mad (8|M0) r25.0<1>:f r25.0<1;0>:f r191.0<1;0>:f r185.0<1>:f {Compacted}
        mad (8|M0) r29.0<1>:f r29.0<1;0>:f r191.0<1;0>:f r186.0<1>:f {Compacted}
        mad (8|M0) r33.0<1>:f r33.0<1;0>:f r191.0<1;0>:f r187.0<1>:f {Compacted}
        dpas.8x8 (8|M0) r180:f null:f r148:hf r164.0:hf {$3}
        dpas.8x8 (8|M0) r180:f r180:f r156:hf r172.0:hf {$3}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r6.0<1>:f r6.0<1;0>:f r193.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r193.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r14.0<1>:f r14.0<1;0>:f r193.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r193.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r193.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r26.0<1>:f r26.0<1;0>:f r193.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r30.0<1>:f r30.0<1;0>:f r193.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r34.0<1>:f r34.0<1;0>:f r193.0<1;0>:f r252.0<1>:f {Compacted}
        sync.nop null {$3.dst,Compacted}
        mad (8|M0) r7.0<1>:f r7.0<1;0>:f r195.0<1;0>:f r180.0<1>:f {A@1,Compacted}
        mad (8|M0) r11.0<1>:f r11.0<1;0>:f r195.0<1;0>:f r181.0<1>:f {Compacted}
        mad (8|M0) r15.0<1>:f r15.0<1;0>:f r195.0<1;0>:f r182.0<1>:f {Compacted}
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r195.0<1;0>:f r183.0<1>:f {Compacted}
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r195.0<1;0>:f r184.0<1>:f {Compacted}
        mad (8|M0) r27.0<1>:f r27.0<1;0>:f r195.0<1;0>:f r185.0<1>:f {Compacted}
        mad (8|M0) r31.0<1>:f r31.0<1;0>:f r195.0<1;0>:f r186.0<1>:f {Compacted}
        mad (8|M0) r35.0<1>:f r35.0<1;0>:f r195.0<1;0>:f r187.0<1>:f {Compacted}
(W)     sync.nop null {A@1,Compacted}
(W)     mov (8|M0)               r180.0<1>:ud  0x3C003C00:ud
        mov (8|M0)               r181.0<1>:ud  r180.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r182.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r183.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r184.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r185.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r186.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r187.0<1>:ud  r180.0<1;1,0>:ud
(W)     sync.nop null {A@1,Compacted}
        dpas.8x8 (8|M0) r245:f null:f r180:hf r164.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r180:hf r172.0:hf {$0}
(W)     cmp (1|M0) (gt)f0.1 null<1>:ud r0.4<0;1,0>:ud 2:ud
(W&~f0.1) jmpi LnoAct2
(W)     add (1|M0) r188.0<1>:d r253.6<0;1,0>:d r3.6<0;1,0>:d {I@1,Compacted}
(W)     add (1|M0) r255.0<1>:d r188.0<0;1,0>:d 256:w {I@1,Compacted}
(W)     mov (1|M0) r253.6<1>:d r188.0<0;1,0>:d {I@1}
        sync.allrd ($0)
(W)     send.ugm (1|M0) r164 r188 null:0 a0.0 0x2280F500 {ExBSO,A@2,$1}
(W)     send.ugm (1|M0) r172 r255 null:0 a0.0 0x2280F500 {ExBSO,A@1,$2}
        sync.allrd ($1,$2)
LnoAct2:
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r4.0<1>:f r4.0<1;0>:f r190.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r190.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r12.0<1>:f r12.0<1;0>:f r190.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r190.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r190.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f r190.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r190.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r32.0<1>:f r32.0<1;0>:f r190.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r5.0<1>:f r5.0<1;0>:f r192.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r192.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r13.0<1>:f r13.0<1;0>:f r192.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r192.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r192.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r25.0<1>:f r25.0<1;0>:f r192.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r29.0<1>:f r29.0<1;0>:f r192.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r33.0<1>:f r33.0<1;0>:f r192.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r6.0<1>:f r6.0<1;0>:f r194.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r194.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r14.0<1>:f r14.0<1;0>:f r194.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r194.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r194.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r26.0<1>:f r26.0<1;0>:f r194.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r30.0<1>:f r30.0<1;0>:f r194.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r34.0<1>:f r34.0<1;0>:f r194.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r7.0<1>:f r7.0<1;0>:f r196.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r11.0<1>:f r11.0<1;0>:f r196.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r15.0<1>:f r15.0<1;0>:f r196.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r196.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r196.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r27.0<1>:f r27.0<1;0>:f r196.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r31.0<1>:f r31.0<1;0>:f r196.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r35.0<1>:f r35.0<1;0>:f r196.0<1;0>:f r252.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f0.1 null<1>:ud r0.4<0;1,0>:ud 1:ud
(W&~f0.1) jmpi LnextStep
// Route tile 1
        sync.allwr ($12,$13)
        dpas.8x8 (8|M0) r245:f null:f r100:hf r197.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r108:hf r205.0:hf {$0}
        dpas.8x8 (8|M0) r180:f null:f r116:hf r197.0:hf {$3}
        dpas.8x8 (8|M0) r180:f r180:f r124:hf r205.0:hf {$3}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r36.0<1>:f r36.0<1;0>:f r189.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r40.0<1>:f r40.0<1;0>:f r189.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r44.0<1>:f r44.0<1;0>:f r189.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r189.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r189.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r189.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r189.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r64.0<1>:f r64.0<1;0>:f r189.0<1;0>:f r252.0<1>:f {Compacted}
        dpas.8x8 (8|M0) r245:f null:f r132:hf r197.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r140:hf r205.0:hf {$0}
        sync.nop null {$3.dst,Compacted}
        mad (8|M0) r37.0<1>:f r37.0<1;0>:f r191.0<1;0>:f r180.0<1>:f {A@1,Compacted}
        mad (8|M0) r41.0<1>:f r41.0<1;0>:f r191.0<1;0>:f r181.0<1>:f {Compacted}
        mad (8|M0) r45.0<1>:f r45.0<1;0>:f r191.0<1;0>:f r182.0<1>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r191.0<1;0>:f r183.0<1>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r191.0<1;0>:f r184.0<1>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r191.0<1;0>:f r185.0<1>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r191.0<1;0>:f r186.0<1>:f {Compacted}
        mad (8|M0) r65.0<1>:f r65.0<1;0>:f r191.0<1;0>:f r187.0<1>:f {Compacted}
        dpas.8x8 (8|M0) r180:f null:f r148:hf r197.0:hf {$3}
        dpas.8x8 (8|M0) r180:f r180:f r156:hf r205.0:hf {$3}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r38.0<1>:f r38.0<1;0>:f r193.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r42.0<1>:f r42.0<1;0>:f r193.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r46.0<1>:f r46.0<1;0>:f r193.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r193.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r193.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r193.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r193.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r66.0<1>:f r66.0<1;0>:f r193.0<1;0>:f r252.0<1>:f {Compacted}
        sync.nop null {$3.dst,Compacted}
        mad (8|M0) r39.0<1>:f r39.0<1;0>:f r195.0<1;0>:f r180.0<1>:f {A@1,Compacted}
        mad (8|M0) r43.0<1>:f r43.0<1;0>:f r195.0<1;0>:f r181.0<1>:f {Compacted}
        mad (8|M0) r47.0<1>:f r47.0<1;0>:f r195.0<1;0>:f r182.0<1>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r195.0<1;0>:f r183.0<1>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r195.0<1;0>:f r184.0<1>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r195.0<1;0>:f r185.0<1>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r195.0<1;0>:f r186.0<1>:f {Compacted}
        mad (8|M0) r67.0<1>:f r67.0<1;0>:f r195.0<1;0>:f r187.0<1>:f {Compacted}
(W)     sync.nop null {A@1,Compacted}
(W)     mov (8|M0)               r180.0<1>:ud  0x3C003C00:ud
        mov (8|M0)               r181.0<1>:ud  r180.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r182.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r183.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r184.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r185.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r186.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r187.0<1>:ud  r180.0<1;1,0>:ud
(W)     sync.nop null {A@1,Compacted}
        dpas.8x8 (8|M0) r245:f null:f r180:hf r197.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r180:hf r205.0:hf {$0}
(W)     cmp (1|M0) (gt)f0.1 null<1>:ud r0.4<0;1,0>:ud 3:ud
(W&~f0.1) jmpi LnoAct3
(W)     add (1|M0) r188.0<1>:d r253.6<0;1,0>:d r3.6<0;1,0>:d {I@1,Compacted}
(W)     add (1|M0) r255.0<1>:d r188.0<0;1,0>:d 256:w {I@1,Compacted}
(W)     mov (1|M0) r253.6<1>:d r188.0<0;1,0>:d {I@1}
        sync.allrd ($0)
(W)     send.ugm (1|M0) r197 r188 null:0 a0.0 0x2280F500 {ExBSO,A@2,$12}
(W)     send.ugm (1|M0) r205 r255 null:0 a0.0 0x2280F500 {ExBSO,A@1,$13}
        sync.allrd ($12,$13)
LnoAct3:
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r36.0<1>:f r36.0<1;0>:f r190.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r40.0<1>:f r40.0<1;0>:f r190.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r44.0<1>:f r44.0<1;0>:f r190.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r190.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r190.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r190.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r190.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r64.0<1>:f r64.0<1;0>:f r190.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r37.0<1>:f r37.0<1;0>:f r192.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r41.0<1>:f r41.0<1;0>:f r192.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r45.0<1>:f r45.0<1;0>:f r192.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r192.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r192.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r192.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r192.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r65.0<1>:f r65.0<1;0>:f r192.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r38.0<1>:f r38.0<1;0>:f r194.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r42.0<1>:f r42.0<1;0>:f r194.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r46.0<1>:f r46.0<1;0>:f r194.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r194.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r194.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r194.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r194.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r66.0<1>:f r66.0<1;0>:f r194.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r39.0<1>:f r39.0<1;0>:f r196.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r43.0<1>:f r43.0<1;0>:f r196.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r47.0<1>:f r47.0<1;0>:f r196.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r196.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r196.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r196.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r196.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r67.0<1>:f r67.0<1;0>:f r196.0<1;0>:f r252.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f0.1 null<1>:ud r0.4<0;1,0>:ud 2:ud
(W&~f0.1) jmpi LnextStep
// Route tile 2
        sync.allwr ($1,$2)
        dpas.8x8 (8|M0) r245:f null:f r100:hf r164.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r108:hf r172.0:hf {$0}
        dpas.8x8 (8|M0) r180:f null:f r116:hf r164.0:hf {$3}
        dpas.8x8 (8|M0) r180:f r180:f r124:hf r172.0:hf {$3}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r68.0<1>:f r68.0<1;0>:f r189.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r72.0<1>:f r72.0<1;0>:f r189.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r76.0<1>:f r76.0<1;0>:f r189.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r80.0<1>:f r80.0<1;0>:f r189.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r84.0<1>:f r84.0<1;0>:f r189.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r88.0<1>:f r88.0<1;0>:f r189.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r92.0<1>:f r92.0<1;0>:f r189.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r189.0<1;0>:f r252.0<1>:f {Compacted}
        dpas.8x8 (8|M0) r245:f null:f r132:hf r164.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r140:hf r172.0:hf {$0}
        sync.nop null {$3.dst,Compacted}
        mad (8|M0) r69.0<1>:f r69.0<1;0>:f r191.0<1;0>:f r180.0<1>:f {A@1,Compacted}
        mad (8|M0) r73.0<1>:f r73.0<1;0>:f r191.0<1;0>:f r181.0<1>:f {Compacted}
        mad (8|M0) r77.0<1>:f r77.0<1;0>:f r191.0<1;0>:f r182.0<1>:f {Compacted}
        mad (8|M0) r81.0<1>:f r81.0<1;0>:f r191.0<1;0>:f r183.0<1>:f {Compacted}
        mad (8|M0) r85.0<1>:f r85.0<1;0>:f r191.0<1;0>:f r184.0<1>:f {Compacted}
        mad (8|M0) r89.0<1>:f r89.0<1;0>:f r191.0<1;0>:f r185.0<1>:f {Compacted}
        mad (8|M0) r93.0<1>:f r93.0<1;0>:f r191.0<1;0>:f r186.0<1>:f {Compacted}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r191.0<1;0>:f r187.0<1>:f {Compacted}
        dpas.8x8 (8|M0) r180:f null:f r148:hf r164.0:hf {$3}
        dpas.8x8 (8|M0) r180:f r180:f r156:hf r172.0:hf {$3}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r70.0<1>:f r70.0<1;0>:f r193.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r74.0<1>:f r74.0<1;0>:f r193.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r78.0<1>:f r78.0<1;0>:f r193.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r82.0<1>:f r82.0<1;0>:f r193.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r86.0<1>:f r86.0<1;0>:f r193.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r90.0<1>:f r90.0<1;0>:f r193.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r94.0<1>:f r94.0<1;0>:f r193.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r193.0<1;0>:f r252.0<1>:f {Compacted}
        sync.nop null {$3.dst,Compacted}
        mad (8|M0) r71.0<1>:f r71.0<1;0>:f r195.0<1;0>:f r180.0<1>:f {A@1,Compacted}
        mad (8|M0) r75.0<1>:f r75.0<1;0>:f r195.0<1;0>:f r181.0<1>:f {Compacted}
        mad (8|M0) r79.0<1>:f r79.0<1;0>:f r195.0<1;0>:f r182.0<1>:f {Compacted}
        mad (8|M0) r83.0<1>:f r83.0<1;0>:f r195.0<1;0>:f r183.0<1>:f {Compacted}
        mad (8|M0) r87.0<1>:f r87.0<1;0>:f r195.0<1;0>:f r184.0<1>:f {Compacted}
        mad (8|M0) r91.0<1>:f r91.0<1;0>:f r195.0<1;0>:f r185.0<1>:f {Compacted}
        mad (8|M0) r95.0<1>:f r95.0<1;0>:f r195.0<1;0>:f r186.0<1>:f {Compacted}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r195.0<1;0>:f r187.0<1>:f {Compacted}
(W)     sync.nop null {A@1,Compacted}
(W)     mov (8|M0)               r180.0<1>:ud  0x3C003C00:ud
        mov (8|M0)               r181.0<1>:ud  r180.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r182.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r183.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r184.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r185.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r186.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r187.0<1>:ud  r180.0<1;1,0>:ud
(W)     sync.nop null {A@1,Compacted}
        dpas.8x8 (8|M0) r245:f null:f r180:hf r164.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r180:hf r172.0:hf {$0}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r68.0<1>:f r68.0<1;0>:f r190.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r72.0<1>:f r72.0<1;0>:f r190.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r76.0<1>:f r76.0<1;0>:f r190.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r80.0<1>:f r80.0<1;0>:f r190.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r84.0<1>:f r84.0<1;0>:f r190.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r88.0<1>:f r88.0<1;0>:f r190.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r92.0<1>:f r92.0<1;0>:f r190.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r190.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r69.0<1>:f r69.0<1;0>:f r192.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r73.0<1>:f r73.0<1;0>:f r192.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r77.0<1>:f r77.0<1;0>:f r192.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r81.0<1>:f r81.0<1;0>:f r192.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r85.0<1>:f r85.0<1;0>:f r192.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r89.0<1>:f r89.0<1;0>:f r192.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r93.0<1>:f r93.0<1;0>:f r192.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r192.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r70.0<1>:f r70.0<1;0>:f r194.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r74.0<1>:f r74.0<1;0>:f r194.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r78.0<1>:f r78.0<1;0>:f r194.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r82.0<1>:f r82.0<1;0>:f r194.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r86.0<1>:f r86.0<1;0>:f r194.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r90.0<1>:f r90.0<1;0>:f r194.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r94.0<1>:f r94.0<1;0>:f r194.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r194.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r71.0<1>:f r71.0<1;0>:f r196.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r75.0<1>:f r75.0<1;0>:f r196.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r79.0<1>:f r79.0<1;0>:f r196.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r83.0<1>:f r83.0<1;0>:f r196.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r87.0<1>:f r87.0<1;0>:f r196.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r91.0<1>:f r91.0<1;0>:f r196.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r95.0<1>:f r95.0<1;0>:f r196.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r196.0<1;0>:f r252.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f0.1 null<1>:ud r0.4<0;1,0>:ud 3:ud
(W&~f0.1) jmpi LnextStep
// Route tile 3
        sync.allwr ($12,$13)
        dpas.8x8 (8|M0) r245:f null:f r100:hf r197.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r108:hf r205.0:hf {$0}
        dpas.8x8 (8|M0) r180:f null:f r116:hf r197.0:hf {$3}
        dpas.8x8 (8|M0) r180:f r180:f r124:hf r205.0:hf {$3}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r213.0<1>:f r213.0<1;0>:f r189.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r217.0<1>:f r217.0<1;0>:f r189.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r221.0<1>:f r221.0<1;0>:f r189.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r225.0<1>:f r225.0<1;0>:f r189.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r229.0<1>:f r229.0<1;0>:f r189.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r233.0<1>:f r233.0<1;0>:f r189.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r237.0<1>:f r237.0<1;0>:f r189.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r241.0<1>:f r241.0<1;0>:f r189.0<1;0>:f r252.0<1>:f {Compacted}
        dpas.8x8 (8|M0) r245:f null:f r132:hf r197.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r140:hf r205.0:hf {$0}
        sync.nop null {$3.dst,Compacted}
        mad (8|M0) r214.0<1>:f r214.0<1;0>:f r191.0<1;0>:f r180.0<1>:f {A@1,Compacted}
        mad (8|M0) r218.0<1>:f r218.0<1;0>:f r191.0<1;0>:f r181.0<1>:f {Compacted}
        mad (8|M0) r222.0<1>:f r222.0<1;0>:f r191.0<1;0>:f r182.0<1>:f {Compacted}
        mad (8|M0) r226.0<1>:f r226.0<1;0>:f r191.0<1;0>:f r183.0<1>:f {Compacted}
        mad (8|M0) r230.0<1>:f r230.0<1;0>:f r191.0<1;0>:f r184.0<1>:f {Compacted}
        mad (8|M0) r234.0<1>:f r234.0<1;0>:f r191.0<1;0>:f r185.0<1>:f {Compacted}
        mad (8|M0) r238.0<1>:f r238.0<1;0>:f r191.0<1;0>:f r186.0<1>:f {Compacted}
        mad (8|M0) r242.0<1>:f r242.0<1;0>:f r191.0<1;0>:f r187.0<1>:f {Compacted}
        dpas.8x8 (8|M0) r180:f null:f r148:hf r197.0:hf {$3}
        dpas.8x8 (8|M0) r180:f r180:f r156:hf r205.0:hf {$3}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r215.0<1>:f r215.0<1;0>:f r193.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r219.0<1>:f r219.0<1;0>:f r193.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r223.0<1>:f r223.0<1;0>:f r193.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r227.0<1>:f r227.0<1;0>:f r193.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r231.0<1>:f r231.0<1;0>:f r193.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r235.0<1>:f r235.0<1;0>:f r193.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r239.0<1>:f r239.0<1;0>:f r193.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r243.0<1>:f r243.0<1;0>:f r193.0<1;0>:f r252.0<1>:f {Compacted}
        sync.nop null {$3.dst,Compacted}
        mad (8|M0) r216.0<1>:f r216.0<1;0>:f r195.0<1;0>:f r180.0<1>:f {A@1,Compacted}
        mad (8|M0) r220.0<1>:f r220.0<1;0>:f r195.0<1;0>:f r181.0<1>:f {Compacted}
        mad (8|M0) r224.0<1>:f r224.0<1;0>:f r195.0<1;0>:f r182.0<1>:f {Compacted}
        mad (8|M0) r228.0<1>:f r228.0<1;0>:f r195.0<1;0>:f r183.0<1>:f {Compacted}
        mad (8|M0) r232.0<1>:f r232.0<1;0>:f r195.0<1;0>:f r184.0<1>:f {Compacted}
        mad (8|M0) r236.0<1>:f r236.0<1;0>:f r195.0<1;0>:f r185.0<1>:f {Compacted}
        mad (8|M0) r240.0<1>:f r240.0<1;0>:f r195.0<1;0>:f r186.0<1>:f {Compacted}
        mad (8|M0) r244.0<1>:f r244.0<1;0>:f r195.0<1;0>:f r187.0<1>:f {Compacted}
(W)     sync.nop null {A@1,Compacted}
(W)     mov (8|M0)               r180.0<1>:ud  0x3C003C00:ud
        mov (8|M0)               r181.0<1>:ud  r180.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r182.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r183.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r184.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r185.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r186.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r187.0<1>:ud  r180.0<1;1,0>:ud
(W)     sync.nop null {A@1,Compacted}
        dpas.8x8 (8|M0) r245:f null:f r180:hf r197.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r180:hf r205.0:hf {$0}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r213.0<1>:f r213.0<1;0>:f r190.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r217.0<1>:f r217.0<1;0>:f r190.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r221.0<1>:f r221.0<1;0>:f r190.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r225.0<1>:f r225.0<1;0>:f r190.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r229.0<1>:f r229.0<1;0>:f r190.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r233.0<1>:f r233.0<1;0>:f r190.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r237.0<1>:f r237.0<1;0>:f r190.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r241.0<1>:f r241.0<1;0>:f r190.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r214.0<1>:f r214.0<1;0>:f r192.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r218.0<1>:f r218.0<1;0>:f r192.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r222.0<1>:f r222.0<1;0>:f r192.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r226.0<1>:f r226.0<1;0>:f r192.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r230.0<1>:f r230.0<1;0>:f r192.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r234.0<1>:f r234.0<1;0>:f r192.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r238.0<1>:f r238.0<1;0>:f r192.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r242.0<1>:f r242.0<1;0>:f r192.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r215.0<1>:f r215.0<1;0>:f r194.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r219.0<1>:f r219.0<1;0>:f r194.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r223.0<1>:f r223.0<1;0>:f r194.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r227.0<1>:f r227.0<1;0>:f r194.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r231.0<1>:f r231.0<1;0>:f r194.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r235.0<1>:f r235.0<1;0>:f r194.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r239.0<1>:f r239.0<1;0>:f r194.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r243.0<1>:f r243.0<1;0>:f r194.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r216.0<1>:f r216.0<1;0>:f r196.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r220.0<1>:f r220.0<1;0>:f r196.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r224.0<1>:f r224.0<1;0>:f r196.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r228.0<1>:f r228.0<1;0>:f r196.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r232.0<1>:f r232.0<1;0>:f r196.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r236.0<1>:f r236.0<1;0>:f r196.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r240.0<1>:f r240.0<1;0>:f r196.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r244.0<1>:f r244.0<1;0>:f r196.0<1;0>:f r252.0<1>:f {Compacted}
LnextStep:
(W)     add (1|M0)               r0.6<1>:d   r0.6<0;1,0>:d   1:w
        sync.nop null {A@1,Compacted}
// The second step takes the high nibble of the same panel and the next
// scale and minimum. Preserve the FP32 update order for every output.
LoddStep:
(W)     and (1|M0)               r253.4<1>:d   r0.6<0;1,0>:d   7:w
(W)     shr (1|M0)               r2.0<1>:ud    r0.6<0;1,0>:ud  3:w
(W)     mul (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     1152:w               {Compacted,I@1}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r253.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r253.0<0;1,0>:d  {Compacted,I@1}
(W)     shr (1|M0)               r2.2<1>:ud    r253.4<0;1,0>:ud  1:w               {I@5}
(W)     shl (1|M0)               r2.2<1>:d     r2.2<0;1,0>:d     8:w               {I@1}
(W)     add (1|M0)               r2.2<1>:d     r2.2<0;1,0>:d     128:w               {I@1}
(W)     shl (1|M0)               r2.3<1>:d     r0.6<0;1,0>:d   9:w
(W)     add (1|M0)               r2.3<1>:d     r2.3<0;1,0>:d     r0.7<0;1,0>:d  {I@1}
// Eight interleaved rows give a 128-byte header (d, dmin, packed
// scales/minima) followed by four 256-byte nibble panels.
// Header bytes 32 and 64 begin the scale and minimum words. For j < 4
// use their low six bits per byte. For j >= 4 their top two bits extend
// the low and high nibbles of the corresponding byte at offset 96.
// r2.2 is the byte offset to panel j/2. Even j uses the low nibble.
(W)     add (1|M0) r253.6<1>:ud r2.1<0;1,0>:ud r253.0<0;1,0>:ud
(W)     add (1|M0) r253.7<1>:ud r253.6<0;1,0>:ud r253.0<0;1,0>:ud {I@1}
        sync.nop null {I@1,Compacted}
// Give each send its own address until sync.allrd. The weight and
// activation addresses borrow the scale registers before decode.
(W)     mov (1|M0) r248.0<1>:d r2.0<0;1,0>:d
(W)     mov (1|M0) r249.0<1>:d r2.1<0;1,0>:d
(W)     mov (1|M0) r250.0<1>:d r253.6<0;1,0>:d
(W)     mov (1|M0) r251.0<1>:d r253.7<0;1,0>:d
(W)     send.ugm (1|M0) r197 r248 null:0 a0.1 0x2240E500 {ExBSO,A@1,$4}
(W)     send.ugm (1|M0) r201 r249 null:0 a0.1 0x2240E500 {ExBSO,$5}
(W)     send.ugm (1|M0) r205 r250 null:0 a0.1 0x2240E500 {ExBSO,$6}
(W)     send.ugm (1|M0) r209 r251 null:0 a0.1 0x2240E500 {ExBSO,$7}
(W)     add (1|M0) r188.0<1>:d r2.0<0;1,0>:d r2.2<0;1,0>:d {Compacted}
(W)     add (1|M0) r189.0<1>:d r2.1<0;1,0>:d r2.2<0;1,0>:d
(W)     add (1|M0) r190.0<1>:d r253.6<0;1,0>:d r2.2<0;1,0>:d
(W)     add (1|M0) r191.0<1>:d r253.7<0;1,0>:d r2.2<0;1,0>:d
(W)     send.ugm (1|M0) r100 r188 null:0 a0.1 0x2280F500 {ExBSO,A@1,$8}
(W)     send.ugm (1|M0) r116 r189 null:0 a0.1 0x2280F500 {ExBSO,$9}
(W)     send.ugm (1|M0) r132 r190 null:0 a0.1 0x2280F500 {ExBSO,$10}
(W)     send.ugm (1|M0) r148 r191 null:0 a0.1 0x2280F500 {ExBSO,$11}
(W)     mov (1|M0) r192.0<1>:d r2.3<0;1,0>:d {I@1}
(W)     add (1|M0) r193.0<1>:d r2.3<0;1,0>:d 256:w {Compacted}
(W)     send.ugm (1|M0) r164 r192 null:0 a0.0 0x2280F500 {ExBSO,A@2,$1}
(W)     send.ugm (1|M0) r172 r193 null:0 a0.0 0x2280F500 {ExBSO,A@1,$2}
(W)     add (1|M0)               r253.6<1>:d   r253.4<0;1,0>:d   -4:w
(W)     shl (1|M0)               r253.6<1>:d   r253.6<0;1,0>:d   3:w               {I@1}
(W)     add (1|M0)               r253.7<1>:d   r253.6<0;1,0>:d   6:w               {I@1}
(W)     shl (1|M0)               r2.3<1>:d     r253.4<0;1,0>:d   3:w
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r253.4<0;1,0>:ud  4:w
(W)     sync.allrd                           null
// Start each eight-row decode as soon as its header and panel arrive.
        sync.allwr ($4,$8)
(W&~f0.1) jmpi                               LoddHigh0
        shr (8|M0)               r189.0<1>:ud  r198.0<1;1,0>:ud  r2.3<0;1,0>:d    {I@3}
        shr (8|M0)               r190.0<1>:ud  r199.0<1;1,0>:ud  r2.3<0;1,0>:d
        and (8|M0)               r189.0<1>:ud  r189.0<1;1,0>:ud  63:w               {I@2}
        and (8|M0)               r190.0<1>:ud  r190.0<1;1,0>:ud  63:w               {I@2}
(W)     jmpi                                 LoddScaled0
LoddHigh0:
        shr (8|M0)               r188.0<1>:ud  r200.0<1;1,0>:ud  r253.6<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  255:w               {I@1}
        and (8|M0)               r189.0<1>:ud  r188.0<1;1,0>:ud  15:w               {I@1}
        shr (8|M0)               r190.0<1>:ud  r188.0<1;1,0>:ud  4:w
        shr (8|M0)               r188.0<1>:ud  r198.0<1;1,0>:ud  r253.7<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r189.0<1>:ud  r189.0<1;1,0>:ud  r188.0<1;1,0>:ud {Compacted,I@1}
        shr (8|M0)               r188.0<1>:ud  r199.0<1;1,0>:ud  r253.7<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r190.0<1>:ud  r190.0<1;1,0>:ud  r188.0<1;1,0>:ud {Compacted,I@1}
LoddScaled0:
        mov (8|M0)               r189.0<1>:f   r189.0<1;1,0>:ud                 {Compacted,I@5}
        mov (8|M0)               r190.0<1>:f   r190.0<1;1,0>:ud                 {Compacted,I@1}
        mov (8|M0)               r188.0<1>:f   r197.0<1;1,0>:hf
        mul (8|M0)               r189.0<1>:f   r189.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted,F@1}
        mov (8|M0)               r188.0<1>:f   -r197.8<1;1,0>:hf
        mul (8|M0)               r190.0<1>:f   r190.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted,F@1}
        sync.nop null {A@1,Compacted}
        shr (8|M0) r108.0<1>:ud r100.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r109.0<1>:ud r101.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r110.0<1>:ud r102.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r111.0<1>:ud r103.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r112.0<1>:ud r104.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r113.0<1>:ud r105.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r114.0<1>:ud r106.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r115.0<1>:ud r107.0<1;1,0>:ud 4:ud {Compacted}
        sync.nop null {I@1,Compacted}
        and (8|M0) r108.0<1>:ud r108.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r109.0<1>:ud r109.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r110.0<1>:ud r110.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r111.0<1>:ud r111.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r112.0<1>:ud r112.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r113.0<1>:ud r113.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r114.0<1>:ud r114.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r115.0<1>:ud r115.0<1;1,0>:ud 0x0F0F0F0F:ud
        sync.nop null {I@1,Compacted}
        mul (8|M0) r100.0<1>:ud r108.0<2;1,0>:uw 257:uw
        mul (8|M0) r101.0<1>:ud r108.1<2;1,0>:uw 257:uw
        mul (8|M0) r102.0<1>:ud r109.0<2;1,0>:uw 257:uw
        mul (8|M0) r103.0<1>:ud r109.1<2;1,0>:uw 257:uw
        mul (8|M0) r104.0<1>:ud r110.0<2;1,0>:uw 257:uw
        mul (8|M0) r105.0<1>:ud r110.1<2;1,0>:uw 257:uw
        mul (8|M0) r106.0<1>:ud r111.0<2;1,0>:uw 257:uw
        mul (8|M0) r107.0<1>:ud r111.1<2;1,0>:uw 257:uw
        mul (8|M0) r108.0<1>:ud r112.0<2;1,0>:uw 257:uw
        mul (8|M0) r109.0<1>:ud r112.1<2;1,0>:uw 257:uw
        mul (8|M0) r110.0<1>:ud r113.0<2;1,0>:uw 257:uw
        mul (8|M0) r111.0<1>:ud r113.1<2;1,0>:uw 257:uw
        mul (8|M0) r112.0<1>:ud r114.0<2;1,0>:uw 257:uw
        mul (8|M0) r113.0<1>:ud r114.1<2;1,0>:uw 257:uw
        mul (8|M0) r114.0<1>:ud r115.0<2;1,0>:uw 257:uw
        mul (8|M0) r115.0<1>:ud r115.1<2;1,0>:uw 257:uw
        sync.nop null {I@1,Compacted}
        bfn.0xF8 (8|M0) r100.0<1>:ud r100.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r101.0<1>:ud r101.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r102.0<1>:ud r102.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r103.0<1>:ud r103.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r104.0<1>:ud r104.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r105.0<1>:ud r105.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r106.0<1>:ud r106.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r107.0<1>:ud r107.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r108.0<1>:ud r108.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r109.0<1>:ud r109.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r110.0<1>:ud r110.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r111.0<1>:ud r111.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r112.0<1>:ud r112.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r113.0<1>:ud r113.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r114.0<1>:ud r114.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r115.0<1>:ud r115.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        sync.nop null {I@1,Compacted}
        add (8|M0) r100.0<1>:hf r100.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r100.8<1>:hf r100.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.0<1>:hf r101.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r101.8<1>:hf r101.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.0<1>:hf r102.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r102.8<1>:hf r102.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.0<1>:hf r103.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r103.8<1>:hf r103.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.0<1>:hf r104.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r104.8<1>:hf r104.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.0<1>:hf r105.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r105.8<1>:hf r105.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.0<1>:hf r106.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r106.8<1>:hf r106.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.0<1>:hf r107.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r107.8<1>:hf r107.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.0<1>:hf r108.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r108.8<1>:hf r108.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.0<1>:hf r109.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r109.8<1>:hf r109.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.0<1>:hf r110.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r110.8<1>:hf r110.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.0<1>:hf r111.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r111.8<1>:hf r111.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r112.0<1>:hf r112.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r112.8<1>:hf r112.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r113.0<1>:hf r113.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r113.8<1>:hf r113.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r114.0<1>:hf r114.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r114.8<1>:hf r114.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r115.0<1>:hf r115.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r115.8<1>:hf r115.8<1;1,0>:hf -1024.0:hf
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r253.4<0;1,0>:ud  4:w
        sync.allwr ($5,$9)
(W&~f0.1) jmpi                               LoddHigh1
        shr (8|M0)               r191.0<1>:ud  r202.0<1;1,0>:ud  r2.3<0;1,0>:d    {I@3}
        shr (8|M0)               r192.0<1>:ud  r203.0<1;1,0>:ud  r2.3<0;1,0>:d
        and (8|M0)               r191.0<1>:ud  r191.0<1;1,0>:ud  63:w               {I@2}
        and (8|M0)               r192.0<1>:ud  r192.0<1;1,0>:ud  63:w               {I@2}
(W)     jmpi                                 LoddScaled1
LoddHigh1:
        shr (8|M0)               r188.0<1>:ud  r204.0<1;1,0>:ud  r253.6<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  255:w               {I@1}
        and (8|M0)               r191.0<1>:ud  r188.0<1;1,0>:ud  15:w               {I@1}
        shr (8|M0)               r192.0<1>:ud  r188.0<1;1,0>:ud  4:w
        shr (8|M0)               r188.0<1>:ud  r202.0<1;1,0>:ud  r253.7<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r191.0<1>:ud  r191.0<1;1,0>:ud  r188.0<1;1,0>:ud {Compacted,I@1}
        shr (8|M0)               r188.0<1>:ud  r203.0<1;1,0>:ud  r253.7<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r192.0<1>:ud  r192.0<1;1,0>:ud  r188.0<1;1,0>:ud {Compacted,I@1}
LoddScaled1:
        mov (8|M0)               r191.0<1>:f   r191.0<1;1,0>:ud                 {Compacted,I@5}
        mov (8|M0)               r192.0<1>:f   r192.0<1;1,0>:ud                 {Compacted,I@1}
        mov (8|M0)               r188.0<1>:f   r201.0<1;1,0>:hf
        mul (8|M0)               r191.0<1>:f   r191.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted,F@1}
        mov (8|M0)               r188.0<1>:f   -r201.8<1;1,0>:hf
        mul (8|M0)               r192.0<1>:f   r192.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted,F@1}
        sync.nop null {A@1,Compacted}
        shr (8|M0) r124.0<1>:ud r116.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r125.0<1>:ud r117.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r126.0<1>:ud r118.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r127.0<1>:ud r119.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r128.0<1>:ud r120.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r129.0<1>:ud r121.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r130.0<1>:ud r122.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r131.0<1>:ud r123.0<1;1,0>:ud 4:ud {Compacted}
        sync.nop null {I@1,Compacted}
        and (8|M0) r124.0<1>:ud r124.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r125.0<1>:ud r125.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r126.0<1>:ud r126.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r127.0<1>:ud r127.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r128.0<1>:ud r128.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r129.0<1>:ud r129.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r130.0<1>:ud r130.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r131.0<1>:ud r131.0<1;1,0>:ud 0x0F0F0F0F:ud
        sync.nop null {I@1,Compacted}
        mul (8|M0) r116.0<1>:ud r124.0<2;1,0>:uw 257:uw
        mul (8|M0) r117.0<1>:ud r124.1<2;1,0>:uw 257:uw
        mul (8|M0) r118.0<1>:ud r125.0<2;1,0>:uw 257:uw
        mul (8|M0) r119.0<1>:ud r125.1<2;1,0>:uw 257:uw
        mul (8|M0) r120.0<1>:ud r126.0<2;1,0>:uw 257:uw
        mul (8|M0) r121.0<1>:ud r126.1<2;1,0>:uw 257:uw
        mul (8|M0) r122.0<1>:ud r127.0<2;1,0>:uw 257:uw
        mul (8|M0) r123.0<1>:ud r127.1<2;1,0>:uw 257:uw
        mul (8|M0) r124.0<1>:ud r128.0<2;1,0>:uw 257:uw
        mul (8|M0) r125.0<1>:ud r128.1<2;1,0>:uw 257:uw
        mul (8|M0) r126.0<1>:ud r129.0<2;1,0>:uw 257:uw
        mul (8|M0) r127.0<1>:ud r129.1<2;1,0>:uw 257:uw
        mul (8|M0) r128.0<1>:ud r130.0<2;1,0>:uw 257:uw
        mul (8|M0) r129.0<1>:ud r130.1<2;1,0>:uw 257:uw
        mul (8|M0) r130.0<1>:ud r131.0<2;1,0>:uw 257:uw
        mul (8|M0) r131.0<1>:ud r131.1<2;1,0>:uw 257:uw
        sync.nop null {I@1,Compacted}
        bfn.0xF8 (8|M0) r116.0<1>:ud r116.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r117.0<1>:ud r117.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r118.0<1>:ud r118.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r119.0<1>:ud r119.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r120.0<1>:ud r120.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r121.0<1>:ud r121.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r122.0<1>:ud r122.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r123.0<1>:ud r123.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r124.0<1>:ud r124.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r125.0<1>:ud r125.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r126.0<1>:ud r126.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r127.0<1>:ud r127.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r128.0<1>:ud r128.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r129.0<1>:ud r129.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r130.0<1>:ud r130.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r131.0<1>:ud r131.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        sync.nop null {I@1,Compacted}
        add (8|M0) r116.0<1>:hf r116.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r116.8<1>:hf r116.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r117.0<1>:hf r117.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r117.8<1>:hf r117.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r118.0<1>:hf r118.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r118.8<1>:hf r118.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r119.0<1>:hf r119.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r119.8<1>:hf r119.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r120.0<1>:hf r120.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r120.8<1>:hf r120.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r121.0<1>:hf r121.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r121.8<1>:hf r121.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r122.0<1>:hf r122.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r122.8<1>:hf r122.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r123.0<1>:hf r123.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r123.8<1>:hf r123.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r124.0<1>:hf r124.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r124.8<1>:hf r124.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r125.0<1>:hf r125.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r125.8<1>:hf r125.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r126.0<1>:hf r126.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r126.8<1>:hf r126.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r127.0<1>:hf r127.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r127.8<1>:hf r127.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r128.0<1>:hf r128.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r128.8<1>:hf r128.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r129.0<1>:hf r129.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r129.8<1>:hf r129.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r130.0<1>:hf r130.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r130.8<1>:hf r130.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r131.0<1>:hf r131.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r131.8<1>:hf r131.8<1;1,0>:hf -1024.0:hf
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r253.4<0;1,0>:ud  4:w
        sync.allwr ($6,$10)
(W&~f0.1) jmpi                               LoddHigh2
        shr (8|M0)               r193.0<1>:ud  r206.0<1;1,0>:ud  r2.3<0;1,0>:d    {I@3}
        shr (8|M0)               r194.0<1>:ud  r207.0<1;1,0>:ud  r2.3<0;1,0>:d
        and (8|M0)               r193.0<1>:ud  r193.0<1;1,0>:ud  63:w               {I@2}
        and (8|M0)               r194.0<1>:ud  r194.0<1;1,0>:ud  63:w               {I@2}
(W)     jmpi                                 LoddScaled2
LoddHigh2:
        shr (8|M0)               r188.0<1>:ud  r208.0<1;1,0>:ud  r253.6<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  255:w               {I@1}
        and (8|M0)               r193.0<1>:ud  r188.0<1;1,0>:ud  15:w               {I@1}
        shr (8|M0)               r194.0<1>:ud  r188.0<1;1,0>:ud  4:w
        shr (8|M0)               r188.0<1>:ud  r206.0<1;1,0>:ud  r253.7<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r193.0<1>:ud  r193.0<1;1,0>:ud  r188.0<1;1,0>:ud {Compacted,I@1}
        shr (8|M0)               r188.0<1>:ud  r207.0<1;1,0>:ud  r253.7<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r194.0<1>:ud  r194.0<1;1,0>:ud  r188.0<1;1,0>:ud {Compacted,I@1}
LoddScaled2:
        mov (8|M0)               r193.0<1>:f   r193.0<1;1,0>:ud                 {Compacted,I@5}
        mov (8|M0)               r194.0<1>:f   r194.0<1;1,0>:ud                 {Compacted,I@1}
        mov (8|M0)               r188.0<1>:f   r205.0<1;1,0>:hf
        mul (8|M0)               r193.0<1>:f   r193.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted,F@1}
        mov (8|M0)               r188.0<1>:f   -r205.8<1;1,0>:hf
        mul (8|M0)               r194.0<1>:f   r194.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted,F@1}
        sync.nop null {A@1,Compacted}
        shr (8|M0) r140.0<1>:ud r132.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r141.0<1>:ud r133.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r142.0<1>:ud r134.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r143.0<1>:ud r135.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r144.0<1>:ud r136.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r145.0<1>:ud r137.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r146.0<1>:ud r138.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r147.0<1>:ud r139.0<1;1,0>:ud 4:ud {Compacted}
        sync.nop null {I@1,Compacted}
        and (8|M0) r140.0<1>:ud r140.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r141.0<1>:ud r141.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r142.0<1>:ud r142.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r143.0<1>:ud r143.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r144.0<1>:ud r144.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r145.0<1>:ud r145.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r146.0<1>:ud r146.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r147.0<1>:ud r147.0<1;1,0>:ud 0x0F0F0F0F:ud
        sync.nop null {I@1,Compacted}
        mul (8|M0) r132.0<1>:ud r140.0<2;1,0>:uw 257:uw
        mul (8|M0) r133.0<1>:ud r140.1<2;1,0>:uw 257:uw
        mul (8|M0) r134.0<1>:ud r141.0<2;1,0>:uw 257:uw
        mul (8|M0) r135.0<1>:ud r141.1<2;1,0>:uw 257:uw
        mul (8|M0) r136.0<1>:ud r142.0<2;1,0>:uw 257:uw
        mul (8|M0) r137.0<1>:ud r142.1<2;1,0>:uw 257:uw
        mul (8|M0) r138.0<1>:ud r143.0<2;1,0>:uw 257:uw
        mul (8|M0) r139.0<1>:ud r143.1<2;1,0>:uw 257:uw
        mul (8|M0) r140.0<1>:ud r144.0<2;1,0>:uw 257:uw
        mul (8|M0) r141.0<1>:ud r144.1<2;1,0>:uw 257:uw
        mul (8|M0) r142.0<1>:ud r145.0<2;1,0>:uw 257:uw
        mul (8|M0) r143.0<1>:ud r145.1<2;1,0>:uw 257:uw
        mul (8|M0) r144.0<1>:ud r146.0<2;1,0>:uw 257:uw
        mul (8|M0) r145.0<1>:ud r146.1<2;1,0>:uw 257:uw
        mul (8|M0) r146.0<1>:ud r147.0<2;1,0>:uw 257:uw
        mul (8|M0) r147.0<1>:ud r147.1<2;1,0>:uw 257:uw
        sync.nop null {I@1,Compacted}
        bfn.0xF8 (8|M0) r132.0<1>:ud r132.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r133.0<1>:ud r133.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r134.0<1>:ud r134.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r135.0<1>:ud r135.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r136.0<1>:ud r136.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r137.0<1>:ud r137.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r138.0<1>:ud r138.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r139.0<1>:ud r139.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r140.0<1>:ud r140.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r141.0<1>:ud r141.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r142.0<1>:ud r142.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r143.0<1>:ud r143.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r144.0<1>:ud r144.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r145.0<1>:ud r145.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r146.0<1>:ud r146.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r147.0<1>:ud r147.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        sync.nop null {I@1,Compacted}
        add (8|M0) r132.0<1>:hf r132.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r132.8<1>:hf r132.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r133.0<1>:hf r133.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r133.8<1>:hf r133.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r134.0<1>:hf r134.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r134.8<1>:hf r134.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r135.0<1>:hf r135.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r135.8<1>:hf r135.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r136.0<1>:hf r136.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r136.8<1>:hf r136.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r137.0<1>:hf r137.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r137.8<1>:hf r137.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r138.0<1>:hf r138.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r138.8<1>:hf r138.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r139.0<1>:hf r139.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r139.8<1>:hf r139.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r140.0<1>:hf r140.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r140.8<1>:hf r140.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r141.0<1>:hf r141.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r141.8<1>:hf r141.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r142.0<1>:hf r142.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r142.8<1>:hf r142.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r143.0<1>:hf r143.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r143.8<1>:hf r143.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r144.0<1>:hf r144.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r144.8<1>:hf r144.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r145.0<1>:hf r145.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r145.8<1>:hf r145.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r146.0<1>:hf r146.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r146.8<1>:hf r146.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r147.0<1>:hf r147.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r147.8<1>:hf r147.8<1;1,0>:hf -1024.0:hf
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r253.4<0;1,0>:ud  4:w
        sync.allwr ($7,$11)
(W&~f0.1) jmpi                               LoddHigh3
        shr (8|M0)               r195.0<1>:ud  r210.0<1;1,0>:ud  r2.3<0;1,0>:d    {I@3}
        shr (8|M0)               r196.0<1>:ud  r211.0<1;1,0>:ud  r2.3<0;1,0>:d
        and (8|M0)               r195.0<1>:ud  r195.0<1;1,0>:ud  63:w               {I@2}
        and (8|M0)               r196.0<1>:ud  r196.0<1;1,0>:ud  63:w               {I@2}
(W)     jmpi                                 LoddScaled3
LoddHigh3:
        shr (8|M0)               r188.0<1>:ud  r212.0<1;1,0>:ud  r253.6<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  255:w               {I@1}
        and (8|M0)               r195.0<1>:ud  r188.0<1;1,0>:ud  15:w               {I@1}
        shr (8|M0)               r196.0<1>:ud  r188.0<1;1,0>:ud  4:w
        shr (8|M0)               r188.0<1>:ud  r210.0<1;1,0>:ud  r253.7<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r195.0<1>:ud  r195.0<1;1,0>:ud  r188.0<1;1,0>:ud {Compacted,I@1}
        shr (8|M0)               r188.0<1>:ud  r211.0<1;1,0>:ud  r253.7<0;1,0>:d
        and (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r188.0<1>:ud  r188.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r196.0<1>:ud  r196.0<1;1,0>:ud  r188.0<1;1,0>:ud {Compacted,I@1}
LoddScaled3:
        mov (8|M0)               r195.0<1>:f   r195.0<1;1,0>:ud                 {Compacted,I@5}
        mov (8|M0)               r196.0<1>:f   r196.0<1;1,0>:ud                 {Compacted,I@1}
        mov (8|M0)               r188.0<1>:f   r209.0<1;1,0>:hf
        mul (8|M0)               r195.0<1>:f   r195.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted,F@1}
        mov (8|M0)               r188.0<1>:f   -r209.8<1;1,0>:hf
        mul (8|M0)               r196.0<1>:f   r196.0<1;1,0>:f   r188.0<1;1,0>:f  {Compacted,F@1}
        sync.nop null {A@1,Compacted}
(W)     shl (1|M0) r253.6<1>:d r0.6<0;1,0>:d 9:w
(W)     add (1|M0) r253.6<1>:d r253.6<0;1,0>:d r0.7<0;1,0>:d {I@1}
(W)     cmp (1|M0) (gt)f0.1 null<1>:ud r0.4<0;1,0>:ud 1:ud
(W&~f0.1) jmpi LoddNoAct1
(W)     add (1|M0) r245.0<1>:d r253.6<0;1,0>:d r3.6<0;1,0>:d {I@1,Compacted}
(W)     add (1|M0) r255.0<1>:d r245.0<0;1,0>:d 256:w {I@1,Compacted}
(W)     mov (1|M0) r253.6<1>:d r245.0<0;1,0>:d {I@1}
(W)     send.ugm (1|M0) r197 r245 null:0 a0.0 0x2280F500 {ExBSO,A@2,$12}
(W)     send.ugm (1|M0) r205 r255 null:0 a0.0 0x2280F500 {ExBSO,A@1,$13}
        sync.allrd ($12,$13)
LoddNoAct1:
        sync.nop null {A@1,Compacted}
        shr (8|M0) r156.0<1>:ud r148.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r157.0<1>:ud r149.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r158.0<1>:ud r150.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r159.0<1>:ud r151.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r160.0<1>:ud r152.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r161.0<1>:ud r153.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r162.0<1>:ud r154.0<1;1,0>:ud 4:ud {Compacted}
        shr (8|M0) r163.0<1>:ud r155.0<1;1,0>:ud 4:ud {Compacted}
        sync.nop null {I@1,Compacted}
        and (8|M0) r156.0<1>:ud r156.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r157.0<1>:ud r157.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r158.0<1>:ud r158.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r159.0<1>:ud r159.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r160.0<1>:ud r160.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r161.0<1>:ud r161.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r162.0<1>:ud r162.0<1;1,0>:ud 0x0F0F0F0F:ud
        and (8|M0) r163.0<1>:ud r163.0<1;1,0>:ud 0x0F0F0F0F:ud
        sync.nop null {I@1,Compacted}
        mul (8|M0) r148.0<1>:ud r156.0<2;1,0>:uw 257:uw
        mul (8|M0) r149.0<1>:ud r156.1<2;1,0>:uw 257:uw
        mul (8|M0) r150.0<1>:ud r157.0<2;1,0>:uw 257:uw
        mul (8|M0) r151.0<1>:ud r157.1<2;1,0>:uw 257:uw
        mul (8|M0) r152.0<1>:ud r158.0<2;1,0>:uw 257:uw
        mul (8|M0) r153.0<1>:ud r158.1<2;1,0>:uw 257:uw
        mul (8|M0) r154.0<1>:ud r159.0<2;1,0>:uw 257:uw
        mul (8|M0) r155.0<1>:ud r159.1<2;1,0>:uw 257:uw
        mul (8|M0) r156.0<1>:ud r160.0<2;1,0>:uw 257:uw
        mul (8|M0) r157.0<1>:ud r160.1<2;1,0>:uw 257:uw
        mul (8|M0) r158.0<1>:ud r161.0<2;1,0>:uw 257:uw
        mul (8|M0) r159.0<1>:ud r161.1<2;1,0>:uw 257:uw
        mul (8|M0) r160.0<1>:ud r162.0<2;1,0>:uw 257:uw
        mul (8|M0) r161.0<1>:ud r162.1<2;1,0>:uw 257:uw
        mul (8|M0) r162.0<1>:ud r163.0<2;1,0>:uw 257:uw
        mul (8|M0) r163.0<1>:ud r163.1<2;1,0>:uw 257:uw
        sync.nop null {I@1,Compacted}
        bfn.0xF8 (8|M0) r148.0<1>:ud r148.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r149.0<1>:ud r149.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r150.0<1>:ud r150.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r151.0<1>:ud r151.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r152.0<1>:ud r152.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r153.0<1>:ud r153.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r154.0<1>:ud r154.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r155.0<1>:ud r155.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r156.0<1>:ud r156.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r157.0<1>:ud r157.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r158.0<1>:ud r158.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r159.0<1>:ud r159.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r160.0<1>:ud r160.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r161.0<1>:ud r161.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r162.0<1>:ud r162.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        bfn.0xF8 (8|M0) r163.0<1>:ud r163.0<1;0>:ud r254.0<0;0>:ud r254.1<0>:ud
        sync.nop null {I@1,Compacted}
        add (8|M0) r148.0<1>:hf r148.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r148.8<1>:hf r148.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r149.0<1>:hf r149.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r149.8<1>:hf r149.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r150.0<1>:hf r150.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r150.8<1>:hf r150.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r151.0<1>:hf r151.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r151.8<1>:hf r151.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r152.0<1>:hf r152.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r152.8<1>:hf r152.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r153.0<1>:hf r153.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r153.8<1>:hf r153.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r154.0<1>:hf r154.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r154.8<1>:hf r154.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r155.0<1>:hf r155.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r155.8<1>:hf r155.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r156.0<1>:hf r156.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r156.8<1>:hf r156.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r157.0<1>:hf r157.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r157.8<1>:hf r157.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r158.0<1>:hf r158.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r158.8<1>:hf r158.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r159.0<1>:hf r159.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r159.8<1>:hf r159.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r160.0<1>:hf r160.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r160.8<1>:hf r160.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r161.0<1>:hf r161.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r161.8<1>:hf r161.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r162.0<1>:hf r162.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r162.8<1>:hf r162.8<1;1,0>:hf -1024.0:hf
        add (8|M0) r163.0<1>:hf r163.0<1;1,0>:hf -1024.0:hf
        add (8|M0) r163.8<1>:hf r163.8<1;1,0>:hf -1024.0:hf
(W)     sync.nop null {A@1,Compacted}
// Route tile 0
        sync.allwr ($1,$2)
        dpas.8x8 (8|M0) r245:f null:f r100:hf r164.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r108:hf r172.0:hf {$0}
        dpas.8x8 (8|M0) r180:f null:f r116:hf r164.0:hf {$3}
        dpas.8x8 (8|M0) r180:f r180:f r124:hf r172.0:hf {$3}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r4.0<1>:f r4.0<1;0>:f r189.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r189.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r12.0<1>:f r12.0<1;0>:f r189.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r189.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r189.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f r189.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r189.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r32.0<1>:f r32.0<1;0>:f r189.0<1;0>:f r252.0<1>:f {Compacted}
        dpas.8x8 (8|M0) r245:f null:f r132:hf r164.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r140:hf r172.0:hf {$0}
        sync.nop null {$3.dst,Compacted}
        mad (8|M0) r5.0<1>:f r5.0<1;0>:f r191.0<1;0>:f r180.0<1>:f {A@1,Compacted}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r191.0<1;0>:f r181.0<1>:f {Compacted}
        mad (8|M0) r13.0<1>:f r13.0<1;0>:f r191.0<1;0>:f r182.0<1>:f {Compacted}
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r191.0<1;0>:f r183.0<1>:f {Compacted}
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r191.0<1;0>:f r184.0<1>:f {Compacted}
        mad (8|M0) r25.0<1>:f r25.0<1;0>:f r191.0<1;0>:f r185.0<1>:f {Compacted}
        mad (8|M0) r29.0<1>:f r29.0<1;0>:f r191.0<1;0>:f r186.0<1>:f {Compacted}
        mad (8|M0) r33.0<1>:f r33.0<1;0>:f r191.0<1;0>:f r187.0<1>:f {Compacted}
        dpas.8x8 (8|M0) r180:f null:f r148:hf r164.0:hf {$3}
        dpas.8x8 (8|M0) r180:f r180:f r156:hf r172.0:hf {$3}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r6.0<1>:f r6.0<1;0>:f r193.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r193.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r14.0<1>:f r14.0<1;0>:f r193.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r193.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r193.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r26.0<1>:f r26.0<1;0>:f r193.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r30.0<1>:f r30.0<1;0>:f r193.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r34.0<1>:f r34.0<1;0>:f r193.0<1;0>:f r252.0<1>:f {Compacted}
        sync.nop null {$3.dst,Compacted}
        mad (8|M0) r7.0<1>:f r7.0<1;0>:f r195.0<1;0>:f r180.0<1>:f {A@1,Compacted}
        mad (8|M0) r11.0<1>:f r11.0<1;0>:f r195.0<1;0>:f r181.0<1>:f {Compacted}
        mad (8|M0) r15.0<1>:f r15.0<1;0>:f r195.0<1;0>:f r182.0<1>:f {Compacted}
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r195.0<1;0>:f r183.0<1>:f {Compacted}
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r195.0<1;0>:f r184.0<1>:f {Compacted}
        mad (8|M0) r27.0<1>:f r27.0<1;0>:f r195.0<1;0>:f r185.0<1>:f {Compacted}
        mad (8|M0) r31.0<1>:f r31.0<1;0>:f r195.0<1;0>:f r186.0<1>:f {Compacted}
        mad (8|M0) r35.0<1>:f r35.0<1;0>:f r195.0<1;0>:f r187.0<1>:f {Compacted}
(W)     sync.nop null {A@1,Compacted}
(W)     mov (8|M0)               r180.0<1>:ud  0x3C003C00:ud
        mov (8|M0)               r181.0<1>:ud  r180.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r182.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r183.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r184.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r185.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r186.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r187.0<1>:ud  r180.0<1;1,0>:ud
(W)     sync.nop null {A@1,Compacted}
        dpas.8x8 (8|M0) r245:f null:f r180:hf r164.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r180:hf r172.0:hf {$0}
(W)     cmp (1|M0) (gt)f0.1 null<1>:ud r0.4<0;1,0>:ud 2:ud
(W&~f0.1) jmpi LoddNoAct2
(W)     add (1|M0) r188.0<1>:d r253.6<0;1,0>:d r3.6<0;1,0>:d {I@1,Compacted}
(W)     add (1|M0) r255.0<1>:d r188.0<0;1,0>:d 256:w {I@1,Compacted}
(W)     mov (1|M0) r253.6<1>:d r188.0<0;1,0>:d {I@1}
        sync.allrd ($0)
(W)     send.ugm (1|M0) r164 r188 null:0 a0.0 0x2280F500 {ExBSO,A@2,$1}
(W)     send.ugm (1|M0) r172 r255 null:0 a0.0 0x2280F500 {ExBSO,A@1,$2}
        sync.allrd ($1,$2)
LoddNoAct2:
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r4.0<1>:f r4.0<1;0>:f r190.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r8.0<1>:f r8.0<1;0>:f r190.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r12.0<1>:f r12.0<1;0>:f r190.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r190.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r190.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f r190.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r190.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r32.0<1>:f r32.0<1;0>:f r190.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r5.0<1>:f r5.0<1;0>:f r192.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r9.0<1>:f r9.0<1;0>:f r192.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r13.0<1>:f r13.0<1;0>:f r192.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r192.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r192.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r25.0<1>:f r25.0<1;0>:f r192.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r29.0<1>:f r29.0<1;0>:f r192.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r33.0<1>:f r33.0<1;0>:f r192.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r6.0<1>:f r6.0<1;0>:f r194.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r10.0<1>:f r10.0<1;0>:f r194.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r14.0<1>:f r14.0<1;0>:f r194.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r194.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r194.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r26.0<1>:f r26.0<1;0>:f r194.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r30.0<1>:f r30.0<1;0>:f r194.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r34.0<1>:f r34.0<1;0>:f r194.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r7.0<1>:f r7.0<1;0>:f r196.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r11.0<1>:f r11.0<1;0>:f r196.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r15.0<1>:f r15.0<1;0>:f r196.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r196.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r196.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r27.0<1>:f r27.0<1;0>:f r196.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r31.0<1>:f r31.0<1;0>:f r196.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r35.0<1>:f r35.0<1;0>:f r196.0<1;0>:f r252.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f0.1 null<1>:ud r0.4<0;1,0>:ud 1:ud
(W&~f0.1) jmpi LoddNextStep
// Route tile 1
        sync.allwr ($12,$13)
        dpas.8x8 (8|M0) r245:f null:f r100:hf r197.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r108:hf r205.0:hf {$0}
        dpas.8x8 (8|M0) r180:f null:f r116:hf r197.0:hf {$3}
        dpas.8x8 (8|M0) r180:f r180:f r124:hf r205.0:hf {$3}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r36.0<1>:f r36.0<1;0>:f r189.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r40.0<1>:f r40.0<1;0>:f r189.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r44.0<1>:f r44.0<1;0>:f r189.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r189.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r189.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r189.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r189.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r64.0<1>:f r64.0<1;0>:f r189.0<1;0>:f r252.0<1>:f {Compacted}
        dpas.8x8 (8|M0) r245:f null:f r132:hf r197.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r140:hf r205.0:hf {$0}
        sync.nop null {$3.dst,Compacted}
        mad (8|M0) r37.0<1>:f r37.0<1;0>:f r191.0<1;0>:f r180.0<1>:f {A@1,Compacted}
        mad (8|M0) r41.0<1>:f r41.0<1;0>:f r191.0<1;0>:f r181.0<1>:f {Compacted}
        mad (8|M0) r45.0<1>:f r45.0<1;0>:f r191.0<1;0>:f r182.0<1>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r191.0<1;0>:f r183.0<1>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r191.0<1;0>:f r184.0<1>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r191.0<1;0>:f r185.0<1>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r191.0<1;0>:f r186.0<1>:f {Compacted}
        mad (8|M0) r65.0<1>:f r65.0<1;0>:f r191.0<1;0>:f r187.0<1>:f {Compacted}
        dpas.8x8 (8|M0) r180:f null:f r148:hf r197.0:hf {$3}
        dpas.8x8 (8|M0) r180:f r180:f r156:hf r205.0:hf {$3}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r38.0<1>:f r38.0<1;0>:f r193.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r42.0<1>:f r42.0<1;0>:f r193.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r46.0<1>:f r46.0<1;0>:f r193.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r193.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r193.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r193.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r193.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r66.0<1>:f r66.0<1;0>:f r193.0<1;0>:f r252.0<1>:f {Compacted}
        sync.nop null {$3.dst,Compacted}
        mad (8|M0) r39.0<1>:f r39.0<1;0>:f r195.0<1;0>:f r180.0<1>:f {A@1,Compacted}
        mad (8|M0) r43.0<1>:f r43.0<1;0>:f r195.0<1;0>:f r181.0<1>:f {Compacted}
        mad (8|M0) r47.0<1>:f r47.0<1;0>:f r195.0<1;0>:f r182.0<1>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r195.0<1;0>:f r183.0<1>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r195.0<1;0>:f r184.0<1>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r195.0<1;0>:f r185.0<1>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r195.0<1;0>:f r186.0<1>:f {Compacted}
        mad (8|M0) r67.0<1>:f r67.0<1;0>:f r195.0<1;0>:f r187.0<1>:f {Compacted}
(W)     sync.nop null {A@1,Compacted}
(W)     mov (8|M0)               r180.0<1>:ud  0x3C003C00:ud
        mov (8|M0)               r181.0<1>:ud  r180.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r182.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r183.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r184.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r185.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r186.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r187.0<1>:ud  r180.0<1;1,0>:ud
(W)     sync.nop null {A@1,Compacted}
        dpas.8x8 (8|M0) r245:f null:f r180:hf r197.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r180:hf r205.0:hf {$0}
(W)     cmp (1|M0) (gt)f0.1 null<1>:ud r0.4<0;1,0>:ud 3:ud
(W&~f0.1) jmpi LoddNoAct3
(W)     add (1|M0) r188.0<1>:d r253.6<0;1,0>:d r3.6<0;1,0>:d {I@1,Compacted}
(W)     add (1|M0) r255.0<1>:d r188.0<0;1,0>:d 256:w {I@1,Compacted}
(W)     mov (1|M0) r253.6<1>:d r188.0<0;1,0>:d {I@1}
        sync.allrd ($0)
(W)     send.ugm (1|M0) r197 r188 null:0 a0.0 0x2280F500 {ExBSO,A@2,$12}
(W)     send.ugm (1|M0) r205 r255 null:0 a0.0 0x2280F500 {ExBSO,A@1,$13}
        sync.allrd ($12,$13)
LoddNoAct3:
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r36.0<1>:f r36.0<1;0>:f r190.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r40.0<1>:f r40.0<1;0>:f r190.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r44.0<1>:f r44.0<1;0>:f r190.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r48.0<1>:f r48.0<1;0>:f r190.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r52.0<1>:f r52.0<1;0>:f r190.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r56.0<1>:f r56.0<1;0>:f r190.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r60.0<1>:f r60.0<1;0>:f r190.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r64.0<1>:f r64.0<1;0>:f r190.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r37.0<1>:f r37.0<1;0>:f r192.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r41.0<1>:f r41.0<1;0>:f r192.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r45.0<1>:f r45.0<1;0>:f r192.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r49.0<1>:f r49.0<1;0>:f r192.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r53.0<1>:f r53.0<1;0>:f r192.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r57.0<1>:f r57.0<1;0>:f r192.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r61.0<1>:f r61.0<1;0>:f r192.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r65.0<1>:f r65.0<1;0>:f r192.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r38.0<1>:f r38.0<1;0>:f r194.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r42.0<1>:f r42.0<1;0>:f r194.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r46.0<1>:f r46.0<1;0>:f r194.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r50.0<1>:f r50.0<1;0>:f r194.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r54.0<1>:f r54.0<1;0>:f r194.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r58.0<1>:f r58.0<1;0>:f r194.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r62.0<1>:f r62.0<1;0>:f r194.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r66.0<1>:f r66.0<1;0>:f r194.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r39.0<1>:f r39.0<1;0>:f r196.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r43.0<1>:f r43.0<1;0>:f r196.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r47.0<1>:f r47.0<1;0>:f r196.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r51.0<1>:f r51.0<1;0>:f r196.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r55.0<1>:f r55.0<1;0>:f r196.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r59.0<1>:f r59.0<1;0>:f r196.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r63.0<1>:f r63.0<1;0>:f r196.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r67.0<1>:f r67.0<1;0>:f r196.0<1;0>:f r252.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f0.1 null<1>:ud r0.4<0;1,0>:ud 2:ud
(W&~f0.1) jmpi LoddNextStep
// Route tile 2
        sync.allwr ($1,$2)
        dpas.8x8 (8|M0) r245:f null:f r100:hf r164.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r108:hf r172.0:hf {$0}
        dpas.8x8 (8|M0) r180:f null:f r116:hf r164.0:hf {$3}
        dpas.8x8 (8|M0) r180:f r180:f r124:hf r172.0:hf {$3}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r68.0<1>:f r68.0<1;0>:f r189.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r72.0<1>:f r72.0<1;0>:f r189.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r76.0<1>:f r76.0<1;0>:f r189.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r80.0<1>:f r80.0<1;0>:f r189.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r84.0<1>:f r84.0<1;0>:f r189.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r88.0<1>:f r88.0<1;0>:f r189.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r92.0<1>:f r92.0<1;0>:f r189.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r189.0<1;0>:f r252.0<1>:f {Compacted}
        dpas.8x8 (8|M0) r245:f null:f r132:hf r164.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r140:hf r172.0:hf {$0}
        sync.nop null {$3.dst,Compacted}
        mad (8|M0) r69.0<1>:f r69.0<1;0>:f r191.0<1;0>:f r180.0<1>:f {A@1,Compacted}
        mad (8|M0) r73.0<1>:f r73.0<1;0>:f r191.0<1;0>:f r181.0<1>:f {Compacted}
        mad (8|M0) r77.0<1>:f r77.0<1;0>:f r191.0<1;0>:f r182.0<1>:f {Compacted}
        mad (8|M0) r81.0<1>:f r81.0<1;0>:f r191.0<1;0>:f r183.0<1>:f {Compacted}
        mad (8|M0) r85.0<1>:f r85.0<1;0>:f r191.0<1;0>:f r184.0<1>:f {Compacted}
        mad (8|M0) r89.0<1>:f r89.0<1;0>:f r191.0<1;0>:f r185.0<1>:f {Compacted}
        mad (8|M0) r93.0<1>:f r93.0<1;0>:f r191.0<1;0>:f r186.0<1>:f {Compacted}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r191.0<1;0>:f r187.0<1>:f {Compacted}
        dpas.8x8 (8|M0) r180:f null:f r148:hf r164.0:hf {$3}
        dpas.8x8 (8|M0) r180:f r180:f r156:hf r172.0:hf {$3}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r70.0<1>:f r70.0<1;0>:f r193.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r74.0<1>:f r74.0<1;0>:f r193.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r78.0<1>:f r78.0<1;0>:f r193.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r82.0<1>:f r82.0<1;0>:f r193.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r86.0<1>:f r86.0<1;0>:f r193.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r90.0<1>:f r90.0<1;0>:f r193.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r94.0<1>:f r94.0<1;0>:f r193.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r193.0<1;0>:f r252.0<1>:f {Compacted}
        sync.nop null {$3.dst,Compacted}
        mad (8|M0) r71.0<1>:f r71.0<1;0>:f r195.0<1;0>:f r180.0<1>:f {A@1,Compacted}
        mad (8|M0) r75.0<1>:f r75.0<1;0>:f r195.0<1;0>:f r181.0<1>:f {Compacted}
        mad (8|M0) r79.0<1>:f r79.0<1;0>:f r195.0<1;0>:f r182.0<1>:f {Compacted}
        mad (8|M0) r83.0<1>:f r83.0<1;0>:f r195.0<1;0>:f r183.0<1>:f {Compacted}
        mad (8|M0) r87.0<1>:f r87.0<1;0>:f r195.0<1;0>:f r184.0<1>:f {Compacted}
        mad (8|M0) r91.0<1>:f r91.0<1;0>:f r195.0<1;0>:f r185.0<1>:f {Compacted}
        mad (8|M0) r95.0<1>:f r95.0<1;0>:f r195.0<1;0>:f r186.0<1>:f {Compacted}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r195.0<1;0>:f r187.0<1>:f {Compacted}
(W)     sync.nop null {A@1,Compacted}
(W)     mov (8|M0)               r180.0<1>:ud  0x3C003C00:ud
        mov (8|M0)               r181.0<1>:ud  r180.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r182.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r183.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r184.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r185.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r186.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r187.0<1>:ud  r180.0<1;1,0>:ud
(W)     sync.nop null {A@1,Compacted}
        dpas.8x8 (8|M0) r245:f null:f r180:hf r164.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r180:hf r172.0:hf {$0}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r68.0<1>:f r68.0<1;0>:f r190.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r72.0<1>:f r72.0<1;0>:f r190.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r76.0<1>:f r76.0<1;0>:f r190.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r80.0<1>:f r80.0<1;0>:f r190.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r84.0<1>:f r84.0<1;0>:f r190.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r88.0<1>:f r88.0<1;0>:f r190.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r92.0<1>:f r92.0<1;0>:f r190.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r96.0<1>:f r96.0<1;0>:f r190.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r69.0<1>:f r69.0<1;0>:f r192.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r73.0<1>:f r73.0<1;0>:f r192.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r77.0<1>:f r77.0<1;0>:f r192.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r81.0<1>:f r81.0<1;0>:f r192.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r85.0<1>:f r85.0<1;0>:f r192.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r89.0<1>:f r89.0<1;0>:f r192.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r93.0<1>:f r93.0<1;0>:f r192.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r97.0<1>:f r97.0<1;0>:f r192.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r70.0<1>:f r70.0<1;0>:f r194.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r74.0<1>:f r74.0<1;0>:f r194.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r78.0<1>:f r78.0<1;0>:f r194.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r82.0<1>:f r82.0<1;0>:f r194.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r86.0<1>:f r86.0<1;0>:f r194.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r90.0<1>:f r90.0<1;0>:f r194.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r94.0<1>:f r94.0<1;0>:f r194.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r98.0<1>:f r98.0<1;0>:f r194.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r71.0<1>:f r71.0<1;0>:f r196.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r75.0<1>:f r75.0<1;0>:f r196.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r79.0<1>:f r79.0<1;0>:f r196.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r83.0<1>:f r83.0<1;0>:f r196.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r87.0<1>:f r87.0<1;0>:f r196.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r91.0<1>:f r91.0<1;0>:f r196.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r95.0<1>:f r95.0<1;0>:f r196.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r99.0<1>:f r99.0<1;0>:f r196.0<1;0>:f r252.0<1>:f {Compacted}
(W)     cmp (1|M0) (gt)f0.1 null<1>:ud r0.4<0;1,0>:ud 3:ud
(W&~f0.1) jmpi LoddNextStep
// Route tile 3
        sync.allwr ($12,$13)
        dpas.8x8 (8|M0) r245:f null:f r100:hf r197.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r108:hf r205.0:hf {$0}
        dpas.8x8 (8|M0) r180:f null:f r116:hf r197.0:hf {$3}
        dpas.8x8 (8|M0) r180:f r180:f r124:hf r205.0:hf {$3}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r213.0<1>:f r213.0<1;0>:f r189.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r217.0<1>:f r217.0<1;0>:f r189.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r221.0<1>:f r221.0<1;0>:f r189.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r225.0<1>:f r225.0<1;0>:f r189.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r229.0<1>:f r229.0<1;0>:f r189.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r233.0<1>:f r233.0<1;0>:f r189.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r237.0<1>:f r237.0<1;0>:f r189.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r241.0<1>:f r241.0<1;0>:f r189.0<1;0>:f r252.0<1>:f {Compacted}
        dpas.8x8 (8|M0) r245:f null:f r132:hf r197.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r140:hf r205.0:hf {$0}
        sync.nop null {$3.dst,Compacted}
        mad (8|M0) r214.0<1>:f r214.0<1;0>:f r191.0<1;0>:f r180.0<1>:f {A@1,Compacted}
        mad (8|M0) r218.0<1>:f r218.0<1;0>:f r191.0<1;0>:f r181.0<1>:f {Compacted}
        mad (8|M0) r222.0<1>:f r222.0<1;0>:f r191.0<1;0>:f r182.0<1>:f {Compacted}
        mad (8|M0) r226.0<1>:f r226.0<1;0>:f r191.0<1;0>:f r183.0<1>:f {Compacted}
        mad (8|M0) r230.0<1>:f r230.0<1;0>:f r191.0<1;0>:f r184.0<1>:f {Compacted}
        mad (8|M0) r234.0<1>:f r234.0<1;0>:f r191.0<1;0>:f r185.0<1>:f {Compacted}
        mad (8|M0) r238.0<1>:f r238.0<1;0>:f r191.0<1;0>:f r186.0<1>:f {Compacted}
        mad (8|M0) r242.0<1>:f r242.0<1;0>:f r191.0<1;0>:f r187.0<1>:f {Compacted}
        dpas.8x8 (8|M0) r180:f null:f r148:hf r197.0:hf {$3}
        dpas.8x8 (8|M0) r180:f r180:f r156:hf r205.0:hf {$3}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r215.0<1>:f r215.0<1;0>:f r193.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r219.0<1>:f r219.0<1;0>:f r193.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r223.0<1>:f r223.0<1;0>:f r193.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r227.0<1>:f r227.0<1;0>:f r193.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r231.0<1>:f r231.0<1;0>:f r193.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r235.0<1>:f r235.0<1;0>:f r193.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r239.0<1>:f r239.0<1;0>:f r193.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r243.0<1>:f r243.0<1;0>:f r193.0<1;0>:f r252.0<1>:f {Compacted}
        sync.nop null {$3.dst,Compacted}
        mad (8|M0) r216.0<1>:f r216.0<1;0>:f r195.0<1;0>:f r180.0<1>:f {A@1,Compacted}
        mad (8|M0) r220.0<1>:f r220.0<1;0>:f r195.0<1;0>:f r181.0<1>:f {Compacted}
        mad (8|M0) r224.0<1>:f r224.0<1;0>:f r195.0<1;0>:f r182.0<1>:f {Compacted}
        mad (8|M0) r228.0<1>:f r228.0<1;0>:f r195.0<1;0>:f r183.0<1>:f {Compacted}
        mad (8|M0) r232.0<1>:f r232.0<1;0>:f r195.0<1;0>:f r184.0<1>:f {Compacted}
        mad (8|M0) r236.0<1>:f r236.0<1;0>:f r195.0<1;0>:f r185.0<1>:f {Compacted}
        mad (8|M0) r240.0<1>:f r240.0<1;0>:f r195.0<1;0>:f r186.0<1>:f {Compacted}
        mad (8|M0) r244.0<1>:f r244.0<1;0>:f r195.0<1;0>:f r187.0<1>:f {Compacted}
(W)     sync.nop null {A@1,Compacted}
(W)     mov (8|M0)               r180.0<1>:ud  0x3C003C00:ud
        mov (8|M0)               r181.0<1>:ud  r180.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r182.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r183.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r184.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r185.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r186.0<1>:ud  r180.0<1;1,0>:ud
        mov (8|M0)               r187.0<1>:ud  r180.0<1;1,0>:ud
(W)     sync.nop null {A@1,Compacted}
        dpas.8x8 (8|M0) r245:f null:f r180:hf r197.0:hf {$0}
        dpas.8x8 (8|M0) r245:f r245:f r180:hf r205.0:hf {$0}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r213.0<1>:f r213.0<1;0>:f r190.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r217.0<1>:f r217.0<1;0>:f r190.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r221.0<1>:f r221.0<1;0>:f r190.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r225.0<1>:f r225.0<1;0>:f r190.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r229.0<1>:f r229.0<1;0>:f r190.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r233.0<1>:f r233.0<1;0>:f r190.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r237.0<1>:f r237.0<1;0>:f r190.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r241.0<1>:f r241.0<1;0>:f r190.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r214.0<1>:f r214.0<1;0>:f r192.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r218.0<1>:f r218.0<1;0>:f r192.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r222.0<1>:f r222.0<1;0>:f r192.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r226.0<1>:f r226.0<1;0>:f r192.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r230.0<1>:f r230.0<1;0>:f r192.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r234.0<1>:f r234.0<1;0>:f r192.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r238.0<1>:f r238.0<1;0>:f r192.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r242.0<1>:f r242.0<1;0>:f r192.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r215.0<1>:f r215.0<1;0>:f r194.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r219.0<1>:f r219.0<1;0>:f r194.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r223.0<1>:f r223.0<1;0>:f r194.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r227.0<1>:f r227.0<1;0>:f r194.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r231.0<1>:f r231.0<1;0>:f r194.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r235.0<1>:f r235.0<1;0>:f r194.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r239.0<1>:f r239.0<1;0>:f r194.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r243.0<1>:f r243.0<1;0>:f r194.0<1;0>:f r252.0<1>:f {Compacted}
        mad (8|M0) r216.0<1>:f r216.0<1;0>:f r196.0<1;0>:f r245.0<1>:f {A@1,Compacted}
        mad (8|M0) r220.0<1>:f r220.0<1;0>:f r196.0<1;0>:f r246.0<1>:f {Compacted}
        mad (8|M0) r224.0<1>:f r224.0<1;0>:f r196.0<1;0>:f r247.0<1>:f {Compacted}
        mad (8|M0) r228.0<1>:f r228.0<1;0>:f r196.0<1;0>:f r248.0<1>:f {Compacted}
        mad (8|M0) r232.0<1>:f r232.0<1;0>:f r196.0<1;0>:f r249.0<1>:f {Compacted}
        mad (8|M0) r236.0<1>:f r236.0<1;0>:f r196.0<1;0>:f r250.0<1>:f {Compacted}
        mad (8|M0) r240.0<1>:f r240.0<1;0>:f r196.0<1;0>:f r251.0<1>:f {Compacted}
        mad (8|M0) r244.0<1>:f r244.0<1;0>:f r196.0<1;0>:f r252.0<1>:f {Compacted}
LoddNextStep:
(W)     add (1|M0)               r0.6<1>:d   r0.6<0;1,0>:d   1:w
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r0.6<0;1,0>:ud  r0.5<0;1,0>:ud {I@1}
(W&f0.0) jmpi                                Lstep
Lstore:
// Each tile has room for eight route IDs, including the partial final tile.
// A32 byte offset = (route * output width + first column) * 4.
// r253.6:uw and r253.7:uw are the low and high halves of that row stride.
(W)     sync.allrd null
(W)     sync.allwr null
(W)     sync.nop null {A@1,Compacted}
(W)     shl (1|M0) r2.2<1>:d r0.2<0;1,0>:d 2:w
(W)     add (1|M0) r2.0<1>:d r0.3<0;1,0>:d -r0.1<0;1,0>:d
// Store route tile 0
(W)     add (1|M0) r248.0<1>:d r253.2<0;1,0>:d 0:w {Compacted}
(W)     send.ugm (1|M0) r249 r248 null:0 a0.2 0x2210C500 {ExBSO,A@1,$0}
(W)     mul (8|M0) r108.0<1>:d r249.0<1;1,0>:d r253.6<0;1,0>:uw {$0.dst}
(W)     mul (8|M0) r109.0<1>:d r249.0<1;1,0>:d r253.7<0;1,0>:uw
(W)     shl (8|M0) r109.0<1>:d r109.0<1;1,0>:d 16:w {I@1,Compacted}
(W)     add (8|M0) r108.0<1>:d r108.0<1;1,0>:d r2.2<0;1,0>:d {I@3,Compacted}
(W)     add (8|M0) r110.0<1>:d r108.0<1;1,0>:d r109.0<1;1,0>:d {I@1,Compacted}
(W)     sync.nop null {I@1,Compacted}
(W)     mov (1|M0) r100.0<1>:ud r110.0<0;1,0>:ud
(W)     mov (1|M0) r101.0<1>:ud r110.1<0;1,0>:ud
(W)     mov (1|M0) r102.0<1>:ud r110.2<0;1,0>:ud
(W)     mov (1|M0) r103.0<1>:ud r110.3<0;1,0>:ud
(W)     mov (1|M0) r104.0<1>:ud r110.4<0;1,0>:ud
(W)     mov (1|M0) r105.0<1>:ud r110.5<0;1,0>:ud
(W)     mov (1|M0) r106.0<1>:ud r110.6<0;1,0>:ud
(W)     mov (1|M0) r107.0<1>:ud r110.7<0;1,0>:ud
(W)     sync.nop null {I@1,Compacted}
(W)     send.ugm (1|M0) null r100 r4:4 a0.3 0x2200D704 {ExBSO,$1}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 1:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r101 r8:4 a0.3 0x2200D704 {ExBSO,$2}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 2:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r102 r12:4 a0.3 0x2200D704 {ExBSO,$3}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 3:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r103 r16:4 a0.3 0x2200D704 {ExBSO,$4}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 4:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r104 r20:4 a0.3 0x2200D704 {ExBSO,$5}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 5:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r105 r24:4 a0.3 0x2200D704 {ExBSO,$6}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 6:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r106 r28:4 a0.3 0x2200D704 {ExBSO,$7}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 7:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r107 r32:4 a0.3 0x2200D704 {ExBSO,$8}
(W)     sync.allrd null
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 8:w
(W&~f1.0) jmpi LstoresDone
// Store route tile 1
(W)     add (1|M0) r248.0<1>:d r253.2<0;1,0>:d 32:w {Compacted}
(W)     send.ugm (1|M0) r249 r248 null:0 a0.2 0x2210C500 {ExBSO,A@1,$0}
(W)     mul (8|M0) r108.0<1>:d r249.0<1;1,0>:d r253.6<0;1,0>:uw {$0.dst}
(W)     mul (8|M0) r109.0<1>:d r249.0<1;1,0>:d r253.7<0;1,0>:uw
(W)     shl (8|M0) r109.0<1>:d r109.0<1;1,0>:d 16:w {I@1,Compacted}
(W)     add (8|M0) r108.0<1>:d r108.0<1;1,0>:d r2.2<0;1,0>:d {I@3,Compacted}
(W)     add (8|M0) r110.0<1>:d r108.0<1;1,0>:d r109.0<1;1,0>:d {I@1,Compacted}
(W)     sync.nop null {I@1,Compacted}
(W)     mov (1|M0) r100.0<1>:ud r110.0<0;1,0>:ud
(W)     mov (1|M0) r101.0<1>:ud r110.1<0;1,0>:ud
(W)     mov (1|M0) r102.0<1>:ud r110.2<0;1,0>:ud
(W)     mov (1|M0) r103.0<1>:ud r110.3<0;1,0>:ud
(W)     mov (1|M0) r104.0<1>:ud r110.4<0;1,0>:ud
(W)     mov (1|M0) r105.0<1>:ud r110.5<0;1,0>:ud
(W)     mov (1|M0) r106.0<1>:ud r110.6<0;1,0>:ud
(W)     mov (1|M0) r107.0<1>:ud r110.7<0;1,0>:ud
(W)     sync.nop null {I@1,Compacted}
(W)     send.ugm (1|M0) null r100 r36:4 a0.3 0x2200D704 {ExBSO,$1}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 9:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r101 r40:4 a0.3 0x2200D704 {ExBSO,$2}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 10:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r102 r44:4 a0.3 0x2200D704 {ExBSO,$3}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 11:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r103 r48:4 a0.3 0x2200D704 {ExBSO,$4}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 12:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r104 r52:4 a0.3 0x2200D704 {ExBSO,$5}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 13:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r105 r56:4 a0.3 0x2200D704 {ExBSO,$6}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 14:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r106 r60:4 a0.3 0x2200D704 {ExBSO,$7}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 15:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r107 r64:4 a0.3 0x2200D704 {ExBSO,$8}
(W)     sync.allrd null
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 16:w
(W&~f1.0) jmpi LstoresDone
// Store route tile 2
(W)     add (1|M0) r248.0<1>:d r253.2<0;1,0>:d 64:w {Compacted}
(W)     send.ugm (1|M0) r249 r248 null:0 a0.2 0x2210C500 {ExBSO,A@1,$0}
(W)     mul (8|M0) r108.0<1>:d r249.0<1;1,0>:d r253.6<0;1,0>:uw {$0.dst}
(W)     mul (8|M0) r109.0<1>:d r249.0<1;1,0>:d r253.7<0;1,0>:uw
(W)     shl (8|M0) r109.0<1>:d r109.0<1;1,0>:d 16:w {I@1,Compacted}
(W)     add (8|M0) r108.0<1>:d r108.0<1;1,0>:d r2.2<0;1,0>:d {I@3,Compacted}
(W)     add (8|M0) r110.0<1>:d r108.0<1;1,0>:d r109.0<1;1,0>:d {I@1,Compacted}
(W)     sync.nop null {I@1,Compacted}
(W)     mov (1|M0) r100.0<1>:ud r110.0<0;1,0>:ud
(W)     mov (1|M0) r101.0<1>:ud r110.1<0;1,0>:ud
(W)     mov (1|M0) r102.0<1>:ud r110.2<0;1,0>:ud
(W)     mov (1|M0) r103.0<1>:ud r110.3<0;1,0>:ud
(W)     mov (1|M0) r104.0<1>:ud r110.4<0;1,0>:ud
(W)     mov (1|M0) r105.0<1>:ud r110.5<0;1,0>:ud
(W)     mov (1|M0) r106.0<1>:ud r110.6<0;1,0>:ud
(W)     mov (1|M0) r107.0<1>:ud r110.7<0;1,0>:ud
(W)     sync.nop null {I@1,Compacted}
(W)     send.ugm (1|M0) null r100 r68:4 a0.3 0x2200D704 {ExBSO,$1}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 17:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r101 r72:4 a0.3 0x2200D704 {ExBSO,$2}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 18:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r102 r76:4 a0.3 0x2200D704 {ExBSO,$3}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 19:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r103 r80:4 a0.3 0x2200D704 {ExBSO,$4}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 20:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r104 r84:4 a0.3 0x2200D704 {ExBSO,$5}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 21:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r105 r88:4 a0.3 0x2200D704 {ExBSO,$6}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 22:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r106 r92:4 a0.3 0x2200D704 {ExBSO,$7}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 23:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r107 r96:4 a0.3 0x2200D704 {ExBSO,$8}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 24:w
(W&~f1.0) jmpi LstoresDone
// Store route tile 3
(W)     add (1|M0) r248.0<1>:d r253.2<0;1,0>:d 96:w {Compacted}
(W)     send.ugm (1|M0) r249 r248 null:0 a0.2 0x2210C500 {ExBSO,A@1,$0}
(W)     mul (8|M0) r108.0<1>:d r249.0<1;1,0>:d r253.6<0;1,0>:uw {$0.dst}
(W)     mul (8|M0) r109.0<1>:d r249.0<1;1,0>:d r253.7<0;1,0>:uw
(W)     shl (8|M0) r109.0<1>:d r109.0<1;1,0>:d 16:w {I@1,Compacted}
(W)     add (8|M0) r108.0<1>:d r108.0<1;1,0>:d r2.2<0;1,0>:d {I@3,Compacted}
(W)     add (8|M0) r110.0<1>:d r108.0<1;1,0>:d r109.0<1;1,0>:d {I@1,Compacted}
(W)     sync.nop null {I@1,Compacted}
(W)     mov (1|M0) r100.0<1>:ud r110.0<0;1,0>:ud
(W)     mov (1|M0) r101.0<1>:ud r110.1<0;1,0>:ud
(W)     mov (1|M0) r102.0<1>:ud r110.2<0;1,0>:ud
(W)     mov (1|M0) r103.0<1>:ud r110.3<0;1,0>:ud
(W)     mov (1|M0) r104.0<1>:ud r110.4<0;1,0>:ud
(W)     mov (1|M0) r105.0<1>:ud r110.5<0;1,0>:ud
(W)     mov (1|M0) r106.0<1>:ud r110.6<0;1,0>:ud
(W)     mov (1|M0) r107.0<1>:ud r110.7<0;1,0>:ud
(W)     sync.nop null {I@1,Compacted}
(W)     send.ugm (1|M0) null r100 r213:4 a0.3 0x2200D704 {ExBSO,$1}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 25:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r101 r217:4 a0.3 0x2200D704 {ExBSO,$2}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 26:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r102 r221:4 a0.3 0x2200D704 {ExBSO,$3}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 27:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r103 r225:4 a0.3 0x2200D704 {ExBSO,$4}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 28:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r104 r229:4 a0.3 0x2200D704 {ExBSO,$5}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 29:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r105 r233:4 a0.3 0x2200D704 {ExBSO,$6}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 30:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r106 r237:4 a0.3 0x2200D704 {ExBSO,$7}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 31:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r107 r241:4 a0.3 0x2200D704 {ExBSO,$8}
LstoresDone:
// All live routes in this chunk have been written. Reuse the accumulator
// registers only after the last store has consumed its payload.
(W)     sync.allrd null
(W)     sync.allwr null
(W)     add (1|M0) r0.1<1>:ud r0.1<0;1,0>:ud 64:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r0.1<0;1,0>:ud r0.3<0;1,0>:ud {I@1}
(W&f0.0) jmpi Lchunk
Ldone:
(W)     mov (8|M0)               r255.0<1>:f   r1.0<1;1,0>:f                    {Compacted}
(W)     sync.nop                             null                             {Compacted,F@1}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,$0} // wr:1+0, rd:0; end of thread
