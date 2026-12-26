// opcodes_rounding: rnde, rndu, rndd, rndz, frc. Written by hand; rows and CPU values in ../tool/scalar.cpp.
//   a: r16 x (halves of both signs), r17 y (large, small and whole values)
//   c: result register r40+slot at byte 32*slot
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

(W)     sync.allwr null
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (8|M0)               r127.0<1>:ud  r0.0<1;1,0>:ud                        {A@1}
(W)     mov (2|M0)               r1.0<1>:ud    r4.6<1;1,0>:ud
(W)     mov (2|M0)               r3.0<1>:ud    r5.2<1;1,0>:ud
(W)     send.ugm (1|M0)          r16      r1      null:0  0x0            0x0240E580           {A@1,$0}
(W)     sync.allwr null

(W)     rnde (8|M0)              r40.0<1>:f    r16.0<8;8,1>:f                                           {A@1}
(W)     rndu (8|M0)              r41.0<1>:f    r16.0<8;8,1>:f                                           {A@1}
(W)     rndd (8|M0)              r42.0<1>:f    r16.0<8;8,1>:f                                           {A@1}
(W)     rndz (8|M0)              r43.0<1>:f    r16.0<8;8,1>:f                                           {A@1}
(W)     frc (8|M0)               r44.0<1>:f    r16.0<8;8,1>:f                                           {A@1}
(W)     rnde (8|M0)              r45.0<1>:f    r17.0<8;8,1>:f                                           {A@1}
(W)     rndu (8|M0)              r46.0<1>:f    r17.0<8;8,1>:f                                           {A@1}
(W)     rndd (8|M0)              r47.0<1>:f    r17.0<8;8,1>:f                                           {A@1}
(W)     rndz (8|M0)              r48.0<1>:f    r17.0<8;8,1>:f                                           {A@1}
(W)     frc (8|M0)               r49.0<1>:f    r17.0<8;8,1>:f                                           {A@1}

(W)     send.ugm (1|M0)          null     r3      r40:4   0x0            0x0200E584           {A@1,$0}
(W)     addc (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r6.1<1>:ud    r3.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r44:4   0x0            0x0200E584           {A@1,$1}
(W)     addc (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r8.1<1>:ud    r6.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r48:4   0x0            0x0200E584           {A@1,$2}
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
