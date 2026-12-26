// opcodes_lsc_typed: LSC's typed load_quad and store_quad on the same image as opcodes_typed. Intel's compiler does not
// emit them for this GPU. Written by hand; values in ../tool/messages.cpp.
//   b: r20 x, r21 the value to write, r23 y. Image handle at payload byte 48.
//   c: r40 load_quad.tgm, r41 dc1's read after store_quad.tgm, r42 dc1's read before both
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
(W)     mov (2|M0)               r2.0<1>:ud    r5.0<1;1,0>:ud                        {A@1}
(W)     mov (2|M0)               r3.0<1>:ud    r5.2<1;1,0>:ud                        {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    r5.4<0;1,0>:ud                        {A@1}
(W)     send.ugm (1|M0)          r20      r2      null:0  0x0            0x0240E580           {A@1,$0}
(W)     sync.allwr null
(W)     mov (16|M0)              r40.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:ud                        {A@1}
(W)     mov (8|M0)               r24.0<1>:ud   r20.0<1;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r25.0<1>:ud   r23.0<1;1,0>:ud                       {A@1}
// The write's second payload: y, then red, green, blue, alpha.
(W)     mov (8|M0)               r80.0<1>:ud   r23.0<1;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r81.0<1>:ud   r21.0<1;1,0>:ud                       {A@1}
(W)     mov (16|M0)              r82.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (8|M0)               r84.0<1>:ud   0x0:ud                                {A@1}
(W)     sync.nop null                                                                {A@1}

// The control first: dc1 reads the texels before any LSC typed message runs.
        send.dc1 (8|M0)          r42      r24     r25:1   a0.0        0x02115EFC           {ExBSO,A@1,$1}
(W)     sync.allwr null
        send.tgm (8|M0)          r40      r24     null:0  a0.0        0x24101502           {ExBSO,A@1,$2}
(W)     sync.allwr null
        send.tgm (8|M0)          null     r24     r21:1   a0.0        0x24001506           {ExBSO,A@1,$6}
(W)     sync.allrd null
(W)     send.tgm (1|M0)          r14      r127    null:0  0x0            0x0210141F           {$3}
(W)     mov (8|M0)               null<1>:ud    r14.0<1;1,0>:ud                       {$3.dst}
        send.dc1 (8|M0)          r41      r24     r25:1   a0.0        0x02115EFC           {ExBSO,A@1,$4}
(W)     sync.allwr null

(W)     send.ugm (1|M0)          null     r3      r40:4   0x0            0x0200E584           {A@1,$5}
(W)     sync.allwr null
(W)     sync.allrd null
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT}
L4000:
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
