// opcodes_bits: bit fields, counts, scans and rotates. Written by hand; rows and CPU values in ../tool/scalar.cpp.
//   a: r16 x, r17 y, r18 z, r19 w (z and w are field widths and offsets)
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

// slots 0-2: bfn codes; 3-4 bfe; 5-6 bfi1, bfi2; 7-12 reverse, counts, scans; 13-14 rotates.
(W)     bfn.0xF8 (8|M0)          r40.0<1>:ud   r16.0<1;0>:ud     r17.0<1;0>:ud     r18.0<1>:ud          {A@1}
(W)     bfn.0x96 (8|M0)          r41.0<1>:ud   r16.0<1;0>:ud     r17.0<1;0>:ud     r18.0<1>:ud          {A@1}
(W)     bfn.0xD8 (8|M0)          r42.0<1>:ud   r16.0<1;0>:ud     r17.0<1;0>:ud     r18.0<1>:ud          {A@1}
(W)     bfe (8|M0)               r43.0<1>:ud   r18.0<1;0>:ud     r19.0<1;0>:ud     r16.0<1>:ud          {A@1}
(W)     bfe (8|M0)               r44.0<1>:d    r18.0<1;0>:d      r19.0<1;0>:d      r16.0<1>:d           {A@1}
(W)     bfi1 (8|M0)              r45.0<1>:ud   r18.0<8;8,1>:ud   r19.0<8;8,1>:ud                        {A@1}
(W)     bfi2 (8|M0)              r46.0<1>:ud   r45.0<1;0>:ud     r16.0<1;0>:ud     r17.0<1>:ud          {A@1}
(W)     bfrev (8|M0)             r47.0<1>:ud   r16.0<8;8,1>:ud                                          {A@1}
(W)     cbit (8|M0)              r48.0<1>:ud   r16.0<8;8,1>:ud                                          {A@1}
(W)     fbh (8|M0)               r49.0<1>:ud   r16.0<8;8,1>:ud                                          {A@1}
(W)     fbh (8|M0)               r50.0<1>:d    r16.0<8;8,1>:d                                           {A@1}
(W)     fbl (8|M0)               r51.0<1>:ud   r16.0<8;8,1>:ud                                          {A@1}
(W)     lzd (8|M0)               r52.0<1>:ud   r16.0<8;8,1>:ud                                          {A@1}
(W)     rol (8|M0)               r53.0<1>:ud   r16.0<8;8,1>:ud   r19.0<8;8,1>:ud                        {A@1}
(W)     ror (8|M0)               r54.0<1>:ud   r16.0<8;8,1>:ud   r19.0<8;8,1>:ud                        {A@1}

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
