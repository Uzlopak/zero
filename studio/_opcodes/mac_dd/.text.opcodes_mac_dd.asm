// opcodes_mac_dd: what `mac :d <- :d, :d` multiplies. acc0 is 0x20000000+0x100*lane, the second source r17 with bit 16
// or bit 17 set, the first r16 with high bits. r43 is acc0 afterwards. Written by hand; the rules in ../tool/region.cpp.
//   a: r16 x, r17 y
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
(W)     mov (8|M0)               r45.0<1>:uw   0x76543210:uv                         {A@1}
(W)     mov (8|M0)               r44.0<1>:d    r45.0<8;8,1>:uw                       {A@1}
(W)     shl (8|M0)               r44.0<1>:d    r44.0<8;8,1>:d    8:uw                  {A@1}
(W)     add (8|M0)               r44.0<1>:d    r44.0<8;8,1>:d    0x20000000:d          {A@1}
(W)     mov (8|M0)               acc0.0<1>:d   r44.0<8;8,1>:d                        {A@1}
(W)     or (8|M0)                r46.0<1>:ud   r17.0<8;8,1>:ud   0x00010000:ud         {A@1}
(W)     or (8|M0)                r47.0<1>:ud   r17.0<8;8,1>:ud   0x00020000:ud         {A@1}
(W)     or (8|M0)                r48.0<1>:ud   r16.0<8;8,1>:ud   0x5A000000:ud         {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     mac (8|M0)               r40.0<1>:d    r16.0<8;8,1>:d    r46.0<8;8,1>:d        {A@1}
(W)     mac (8|M0)               r41.0<1>:d    r16.0<8;8,1>:d    r47.0<8;8,1>:d        {A@1}
(W)     mac (8|M0)               r42.0<1>:d    r48.0<8;8,1>:d    r46.0<8;8,1>:d        {A@1}
(W)     mov (8|M0)               r43.0<1>:d    acc0.0<8;8,1>:d                       {A@1}
(W)     sync.allwr null
(W)     sync.nop null                                                                {A@1}
(W)     send.ugm (1|M0)          null     r3      r40:4   0x0            0x0200E584           {A@1,$0}
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT}
        illegal
        illegal
        illegal
        illegal
