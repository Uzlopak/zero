// opcodes_flow_if: `if`, `else`, `endif`: diverging, nested, taken by no lane and by every lane. Written by hand
// (tool/flow.cpp).  if: JIP = first instruction of the else block, UIP = endif (both endif without else).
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
(W)     mov (8|M0)               r43.0<1>:ud   0x0:ud                                {A@1}

// slot 0: if / else
        cmp (8|M0) (lt)f0.0      null<1>:d     r16.0<8;8,1>:d    4:w                   {A@1}
(f0.0)  if (8|M0)                L1            L2
        add (8|M0)               r40.0<1>:d    r16.0<8;8,1>:d    1:w                   {A@1}
        else (8|M0)              L2            L2
L1:
        add (8|M0)               r40.0<1>:d    r16.0<8;8,1>:d    113:w                 {A@1}
L2:
        endif (8|M0)             L3
L3:
// slot 1: nested
        and (8|M0) (ne)f0.0      null<1>:ud    r16.0<8;8,1>:ud   1:uw                  {A@1}
(f0.0)  if (8|M0)                L5            L5
        mov (8|M0)               r41.0<1>:d    5:w                                     {A@1}
        cmp (8|M0) (lt)f0.1      null<1>:d     r16.0<8;8,1>:d    4:w                   {A@1}
(f0.1)  if (8|M0)                L4            L4
        add (8|M0)               r41.0<1>:d    r41.0<8;8,1>:d    3:w                   {A@1}
L4:
        endif (8|M0)             L5
L5:
        endif (8|M0)             L6
L6:
// slot 2: no lane takes the if
        cmp (8|M0) (gt)f0.0      null<1>:d     r16.0<8;8,1>:d    100:w                 {A@1}
(f0.0)  if (8|M0)                L7            L8
        mov (8|M0)               r42.0<1>:d    7:w                                     {A@1}
        else (8|M0)              L8            L8
L7:
        mov (8|M0)               r42.0<1>:d    9:w                                     {A@1}
L8:
        endif (8|M0)             L9
L9:
// slot 3: every lane takes it
        cmp (8|M0) (lt)f0.0      null<1>:d     r16.0<8;8,1>:d    100:w                 {A@1}
(f0.0)  if (8|M0)                L10           L11
        mov (8|M0)               r43.0<1>:d    8:w                                     {A@1}
        else (8|M0)              L11           L11
L10:
        mov (8|M0)               r43.0<1>:d    7:w                                     {A@1}
L11:
        endif (8|M0)             L12
L12:

(W)     send.ugm (1|M0)          null     r3      r40:4   0x0            0x0200E584           {A@1,$0}
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT}
        illegal
        illegal
        illegal
        illegal
