// opcodes_math: exp, log, sqt, rsqt, inv, sin, cos, and the macro forms invm, rsqtm, madm (the steps of fdiv and of
// sqrtm). Written by hand; rows and CPU values in ../tool/scalar.cpp.
//   a: r16 x (positive), r17 y (not zero), r18 z (small whole numbers)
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

(W)     math.exp (8|M0)          r40.0<1>:f    r17.0<8;8,1>:f                                           {$1}
(W)     math.log (8|M0)          r41.0<1>:f    r16.0<8;8,1>:f                                           {$2}
(W)     math.sqt (8|M0)          r42.0<1>:f    r16.0<8;8,1>:f                                           {$3}
(W)     math.rsqt (8|M0)         r43.0<1>:f    r16.0<8;8,1>:f                                           {$4}
(W)     math.inv (8|M0)          r44.0<1>:f    r16.0<8;8,1>:f                                           {$5}
(W)     math.sin (8|M0)          r45.0<1>:f    r17.0<8;8,1>:f                                           {$6}
(W)     math.cos (8|M0)          r46.0<1>:f    r17.0<8;8,1>:f                                           {$7}
(W)     sync.allwr null
// The macro forms: a first approximation in an mme accumulator. r60 = 1.0.
(W)     mov (8|M0)               r60.0<1>:f    1.0:f                                                    {A@1}
(W)     sync.nop null                                                                                  {A@1}
(W)     math.invm (8|M0) (eo)f0.0 r47.mme0<1>:f r17.nomme<8;8,1>:f r60.nomme<8;8,1>:f                   {$8}
(W)     sync.allwr null
(W)     madm (8|M0)              r49.mme1<1>:f r18.nomme<1;0>:f  r16.nomme<1;0>:f  r47.mme0<1>:f        {A@1}
(W)     sync.nop null                                                                                  {A@1}
(W)     math.rsqtm (8|M0) (eo)f0.0 r48.mme2<1>:f r16.nomme<8;8,1>:f                                     {$9}
(W)     sync.nop null                                                                                  {A@1}
(W)     math.invm (8|M0) (eo)f0.1 r50.mme3<1>:f r17.nomme<8;8,1>:f r16.nomme<8;8,1>:f                   {$10}
(W)     sync.allwr null

// The width of math.exp: y and z at sixteen lanes, z at eight, y one lane at a time. The XORs must be zero.
(W)     math.exp (16|M0)         r52.0<1>:f    r17.0<8;8,1>:f                                           {$11}
(W)     math.exp (8|M0)          r54.0<1>:f    r18.0<8;8,1>:f                                           {$12}
(W)     math.exp (1|M0)          r55.0<1>:f    r17.0<0;1,0>:f                                           {$0}
(W)     math.exp (1|M0)          r55.1<1>:f    r17.1<0;1,0>:f                                           {$1}
(W)     math.exp (1|M0)          r55.2<1>:f    r17.2<0;1,0>:f                                           {$2}
(W)     math.exp (1|M0)          r55.3<1>:f    r17.3<0;1,0>:f                                           {$3}
(W)     math.exp (1|M0)          r55.4<1>:f    r17.4<0;1,0>:f                                           {$4}
(W)     math.exp (1|M0)          r55.5<1>:f    r17.5<0;1,0>:f                                           {$5}
(W)     math.exp (1|M0)          r55.6<1>:f    r17.6<0;1,0>:f                                           {$6}
(W)     math.exp (1|M0)          r55.7<1>:f    r17.7<0;1,0>:f                                           {$7}
(W)     sync.allwr null
(W)     xor (8|M0)               r56.0<1>:ud   r52.0<8;8,1>:ud   r40.0<8;8,1>:ud                        {A@1}
(W)     xor (8|M0)               r57.0<1>:ud   r53.0<8;8,1>:ud   r54.0<8;8,1>:ud                        {A@1}
(W)     xor (8|M0)               r58.0<1>:ud   r55.0<8;8,1>:ud   r40.0<8;8,1>:ud                        {A@1}

(W)     send.ugm (1|M0)          null     r3      r40:4   0x0            0x0200E584           {A@1,$0}
(W)     addc (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r6.1<1>:ud    r3.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r6      r44:4   0x0            0x0200E584           {A@1,$1}
(W)     addc (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r8.1<1>:ud    r6.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r48:4   0x0            0x0200E584           {A@1,$2}
(W)     addc (1|M0)              r9.0<1>:ud    r8.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r9.1<1>:ud    r8.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r9      r52:4   0x0            0x0200E584           {A@1,$3}
(W)     addc (1|M0)              r10.0<1>:ud   r9.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r10.1<1>:ud   r9.1<0;1,0>:ud    r7.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r10     r56:4   0x0            0x0200E584           {A@1,$4}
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
