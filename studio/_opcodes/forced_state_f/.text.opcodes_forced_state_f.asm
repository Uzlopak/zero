// opcodes_forced_state_f: forced_state with a float accumulator, 500000.0+lane. Written by hand; values in
// ../tool/forced.cpp.
//   a: r16 x, r17 y, r18 z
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
(W)     mov (8|M0)               r40.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (8|M0)               r41.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (8|M0)               r42.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (8|M0)               r43.0<1>:ud   r16.0<1;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r45.0<1>:uw   0x76543210:uv                         {A@1}
// Through dwords: a float destination reads a packed word source at a dword stride.
(W)     mov (8|M0)               r46.0<1>:d    r45.0<8;8,1>:uw                       {A@1}
(W)     mov (8|M0)               r44.0<1>:f    r46.0<8;8,1>:d                        {A@1}
(W)     add (8|M0)               r44.0<1>:f    r44.0<8;8,1>:f    0x48F42400:f          {A@1}
(W)     mov (8|M0)               acc0.0<1>:f   r44.0<8;8,1>:f                        {A@1}
(W)     mov (1|M0)               f0.0<1>:ud    0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}

// The placeholder.
(W)     mov (8|M0)               r40.0<1>:ud   0x5EED0001:ud

(W)     mov (8|M0)               r41.0<1>:f    acc0.0<8;8,1>:f                       {A@1}
(W)     mov (1|M0)               r42.0<1>:ud   f0.0<0;1,0>:ud                        {A@1}
(W)     sync.allwr null
(W)     sync.nop null                                                                {A@1}
(W)     send.ugm (1|M0)          null     r3      r40:4   0x0            0x0200E584           {A@1,$0}
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT}
        illegal
        illegal
        illegal
        illegal
