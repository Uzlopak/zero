// opcodes_flow_jmpi: `jmpi`, the jump of the whole thread: taken, not taken, and backward 4 times. Written by hand
// (tool/flow.cpp).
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
(W)     mov (8|M0)               r40.0<1>:d    1:w                                     {A@1}
(W)     mov (8|M0)               r41.0<1>:d    1:w                                     {A@1}
(W)     mov (8|M0)               r42.0<1>:d    0:w                                     {A@1}

// slot 0: taken
(W)     jmpi                                   L1
(W)     add (8|M0)               r40.0<1>:d    r40.0<8;8,1>:d    100:w                 {A@1}
L1:
// slot 1: not taken, no lane 0 has x > 100
(W)     cmp (8|M0) (gt)f0.0      null<1>:d     r16.0<8;8,1>:d    100:w                 {A@1}
(W&f0.0) jmpi                                  L2
(W)     add (8|M0)               r41.0<1>:d    r41.0<8;8,1>:d    100:w                 {A@1}
L2:
// slot 2: count to 5
L3:
(W)     add (8|M0)               r42.0<1>:d    r42.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.1      null<1>:d     r42.0<8;8,1>:d    5:w                   {A@1}
(W&f0.1) jmpi                                  L3

(W)     send.ugm (1|M0)          null     r3      r40:4   0x0            0x0200E584           {A@1,$0}
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT}
        illegal
        illegal
        illegal
        illegal
