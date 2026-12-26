// opcodes_forced_dpas: one `dpas.8x8` of signed bytes, whose type fields scripts/studio_opcodes_dpas.sh rewrites to the
// codes without a name. May hang the GPU then. Written by hand; values in ../tool/matrix.cpp.
//   a (src1):  r16..r23, a word a lane at depth 0
//   b (src2):  r24..r31, row r its weight at depth 0
//   c:         bytes 0-255 the eight result rows (r64..r71, 0x5EED0040 where nothing was written), 256-287 a copy of x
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

// a into r16..r23, b into r24..r31, 128 bytes a message.
(W)     send.ugm (1|M0)          r16      r1      null:0  0x0            0x0240E580           {A@1,$0}
(W)     addc (1|M0)              r6.0<1>:ud    r1.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r6.1<1>:ud    r1.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r20      r6      null:0  0x0            0x0240E580           {A@1,$1}
(W)     send.ugm (1|M0)          r24      r2      null:0  0x0            0x0240E580           {A@1,$2}
(W)     addc (1|M0)              r8.0<1>:ud    r2.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r8.1<1>:ud    r2.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          r28      r8      null:0  0x0            0x0240E580           {A@1,$3}
(W)     sync.allwr null

// What an instruction that writes nothing leaves, then the copy of x, then the one `dpas`.
(W)     mov (16|M0)              r64.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r66.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r68.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r70.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r72.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r74.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r76.0<1>:ud   0x5EED0040:ud
(W)     mov (16|M0)              r78.0<1>:ud   0x5EED0040:ud
(W)     mov (8|M0)               r80.0<1>:ud   r16.0<1;1,0>:ud
(W)     mov (8|M0)               r81.0<1>:ud   0x0:ud
(W)     mov (8|M0)               r82.0<1>:ud   0x0:ud
(W)     mov (8|M0)               r83.0<1>:ud   0x0:ud
(W)     sync.nop null                                                                {A@1}
(W)     dpas.8x8 (8|M0)          r64:d    null:d  r16:b    r24.0:b     {$4}
(W)     sync.allwr null

(W)     send.ugm (1|M0)          null     r3      r64:4   0x0            0x0200E584           {A@1,$0}
(W)     addc (1|M0)              r9.0<1>:ud    r3.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r9.1<1>:ud    r3.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r9      r68:4   0x0            0x0200E584           {A@1,$1}
(W)     addc (1|M0)              r10.0<1>:ud   r9.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r10.1<1>:ud   r9.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r80:4   0x0            0x0200E584           {A@1,$2}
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
