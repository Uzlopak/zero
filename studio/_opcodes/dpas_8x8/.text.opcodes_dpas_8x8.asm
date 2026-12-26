// opcodes_dpas_8x8 and its copies dpas_1x8, dpas_2x8, dpas_4x8: six `dpas` forms at one systolic depth, the only lines
// that differ. The manual forbids depths below 8 on Alchemist. The GPU here ignores the field: the copies' `dpas.1x8`,
// `2x8` and `4x8` compute what `8x8` does. Written by hand; values in ../tool/matrix.cpp.
//   a (src1):  bytes 0-255 raw integer bits (r16..r23), 256-511 fp16 (r24..r31), 512-767 bf16 (r32..r39)
//   b (src2):  the same three blocks (r40, r48, r56)
//   c:         r64..r111, eight result rows a form, 0x5EED0040 where nothing was written
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1}
        nop
        nop
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2}

// r1 = address of a, r2 = of b, r3 = of c (lo, hi), r127 = thread header for the end message.
(W)     sync.allwr null
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (8|M0)               r127.0<1>:ud  r0.0<1;1,0>:ud                        {A@1}
(W)     mov (2|M0)               r1.0<1>:ud    r4.6<1;1,0>:ud
(W)     mov (2|M0)               r2.0<1>:ud    r5.0<1;1,0>:ud
(W)     mov (2|M0)               r3.0<1>:ud    r5.2<1;1,0>:ud

// a: six messages of 128 bytes into r16..r39.
(W)     send.ugm (1|M0)          r16      r1      null:0  0x0            0x0240E580           {A@1,$0}
(W)     addc (1|M0)              r112.0<1>:ud  r1.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r112.1<1>:ud  r1.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r20      r112    null:0  0x0            0x0240E580           {A@1,$1}
(W)     addc (1|M0)              r113.0<1>:ud  r112.0<0;1,0>:ud  0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r113.1<1>:ud  r112.1<0;1,0>:ud  r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r24      r113    null:0  0x0            0x0240E580           {A@1,$2}
(W)     addc (1|M0)              r114.0<1>:ud  r113.0<0;1,0>:ud  0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r114.1<1>:ud  r113.1<0;1,0>:ud  r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r28      r114    null:0  0x0            0x0240E580           {A@1,$3}
(W)     addc (1|M0)              r115.0<1>:ud  r114.0<0;1,0>:ud  0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r115.1<1>:ud  r114.1<0;1,0>:ud  r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r32      r115    null:0  0x0            0x0240E580           {A@1,$4}
(W)     addc (1|M0)              r116.0<1>:ud  r115.0<0;1,0>:ud  0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r116.1<1>:ud  r115.1<0;1,0>:ud  r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r36      r116    null:0  0x0            0x0240E580           {A@1,$5}

// b: likewise into r40..r63.
(W)     send.ugm (1|M0)          r40      r2      null:0  0x0            0x0240E580           {A@1,$6}
(W)     addc (1|M0)              r117.0<1>:ud  r2.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r117.1<1>:ud  r2.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r44      r117    null:0  0x0            0x0240E580           {A@1,$7}
(W)     addc (1|M0)              r118.0<1>:ud  r117.0<0;1,0>:ud  0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r118.1<1>:ud  r117.1<0;1,0>:ud  r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r48      r118    null:0  0x0            0x0240E580           {A@1,$8}
(W)     addc (1|M0)              r119.0<1>:ud  r118.0<0;1,0>:ud  0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r119.1<1>:ud  r118.1<0;1,0>:ud  r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r52      r119    null:0  0x0            0x0240E580           {A@1,$9}
(W)     addc (1|M0)              r120.0<1>:ud  r119.0<0;1,0>:ud  0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r120.1<1>:ud  r119.1<0;1,0>:ud  r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r56      r120    null:0  0x0            0x0240E580           {A@1,$10}
(W)     addc (1|M0)              r121.0<1>:ud  r120.0<0;1,0>:ud  0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r121.1<1>:ud  r120.1<0;1,0>:ud  r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r60      r121    null:0  0x0            0x0240E580           {A@1,$11}
(W)     sync.allwr null

// What a `dpas` that writes nothing leaves.
(W)     mov (16|M0)              r64.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r66.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r68.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r70.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r72.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r74.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r76.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r78.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r80.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r82.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r84.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r86.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r88.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r90.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r92.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r94.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r96.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r98.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r100.0<1>:ud  0x5EED0040:ud
(W)     mov (16|M0)              r102.0<1>:ud  0x5EED0040:ud
(W)     mov (16|M0)              r104.0<1>:ud  0x5EED0040:ud
(W)     mov (16|M0)              r106.0<1>:ud  0x5EED0040:ud
(W)     mov (16|M0)              r108.0<1>:ud  0x5EED0040:ud
(W)     mov (16|M0)              r110.0<1>:ud  0x5EED0040:ud
(W)     sync.nop null                                                                {A@1}

// b*b, ub*u4, s4*s4, hf*hf, bf*bf, u2*b
(W)     dpas.8x8 (8|M0)          r64:d    null:d  r16:b    r40.0:b     {$0}
(W)     dpas.8x8 (8|M0)          r72:d    null:d  r16:ub   r40.0:u4    {$1}
(W)     dpas.8x8 (8|M0)          r80:d    null:d  r16:s4   r40.0:s4    {$2}
(W)     dpas.8x8 (8|M0)          r88:f    null:f  r24:hf   r48.0:hf    {$3}
(W)     dpas.8x8 (8|M0)          r96:f    null:f  r32:bf   r56.0:bf    {$4}
(W)     dpas.8x8 (8|M0)          r104:d   null:d  r16:u2   r40.0:b     {$5}
(W)     sync.allwr null

// Results, twelve messages of 4 registers.
(W)     send.ugm (1|M0)          null     r3      r64:4   0x0            0x0200E584           {A@1,$0}
(W)     addc (1|M0)              r122.0<1>:ud  r3.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r122.1<1>:ud  r3.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r122    r68:4   0x0            0x0200E584           {A@1,$1}
(W)     addc (1|M0)              r123.0<1>:ud  r122.0<0;1,0>:ud  0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r123.1<1>:ud  r122.1<0;1,0>:ud  r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r123    r72:4   0x0            0x0200E584           {A@1,$2}
(W)     addc (1|M0)              r124.0<1>:ud  r123.0<0;1,0>:ud  0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r124.1<1>:ud  r123.1<0;1,0>:ud  r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r124    r76:4   0x0            0x0200E584           {A@1,$3}
(W)     addc (1|M0)              r125.0<1>:ud  r124.0<0;1,0>:ud  0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r125.1<1>:ud  r124.1<0;1,0>:ud  r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r125    r80:4   0x0            0x0200E584           {A@1,$4}
(W)     addc (1|M0)              r126.0<1>:ud  r125.0<0;1,0>:ud  0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r126.1<1>:ud  r125.1<0;1,0>:ud  r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r126    r84:4   0x0            0x0200E584           {A@1,$5}
(W)     addc (1|M0)              r6.0<1>:ud    r126.0<0;1,0>:ud  0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r6.1<1>:ud    r126.1<0;1,0>:ud  r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r88:4   0x0            0x0200E584           {A@1,$6}
(W)     addc (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r8.1<1>:ud    r6.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r92:4   0x0            0x0200E584           {A@1,$7}
(W)     addc (1|M0)              r9.0<1>:ud    r8.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r9.1<1>:ud    r8.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r9      r96:4   0x0            0x0200E584           {A@1,$8}
(W)     addc (1|M0)              r10.0<1>:ud   r9.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r10.1<1>:ud   r9.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r100:4  0x0            0x0200E584           {A@1,$9}
(W)     addc (1|M0)              r11.0<1>:ud   r10.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r11.1<1>:ud   r10.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r11     r104:4  0x0            0x0200E584           {A@1,$10}
(W)     addc (1|M0)              r12.0<1>:ud   r11.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r12.1<1>:ud   r11.1<0;1,0>:ud   r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r108:4  0x0            0x0200E584           {A@1,$11}
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT}
L568:
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
