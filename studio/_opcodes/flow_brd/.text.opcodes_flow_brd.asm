// opcodes_flow_brd: `brd` and `brc` over + 100, taken by all, by no and by the odd lanes; slot 5: every lane runs
// again afterwards. Written by hand (tool/flow.cpp). Slot 4 runs after brd has turned the even lanes off:
// variants/brc_first measures brc alone, variants/brc_join and variants/join try a `join` behind each.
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
(W)     mov (8|M0)               r44.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (8|M0)               r45.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (8|M0)               r46.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (8|M0)               r47.0<1>:ud   0x0:ud                                {A@1}

// slot 0: brd by all
        mov (8|M0)               r40.0<1>:d    1:w                                     {A@1}
        brd (8|M0)               L1
        add (8|M0)               r40.0<1>:d    r40.0<8;8,1>:d    100:w                 {A@1}
L1:
// slot 1: brd by no lane
        mov (8|M0)               r41.0<1>:d    1:w                                     {A@1}
        cmp (8|M0) (gt)f0.0      null<1>:d     r16.0<8;8,1>:d    100:w                 {A@1}
(f0.0)  brd (8|M0)               L2
        add (8|M0)               r41.0<1>:d    r41.0<8;8,1>:d    100:w                 {A@1}
L2:
// slot 3: brc by all
        mov (8|M0)               r43.0<1>:d    1:w                                     {A@1}
        brc (8|M0)               L3            L3
        add (8|M0)               r43.0<1>:d    r43.0<8;8,1>:d    100:w                 {A@1}
L3:
// slot 2: brd by the odd lanes
        mov (8|M0)               r42.0<1>:d    1:w                                     {A@1}
        and (8|M0) (ne)f0.0      null<1>:ud    r16.0<8;8,1>:ud   1:uw                  {A@1}
(f0.0)  brd (8|M0)               L4
        add (8|M0)               r42.0<1>:d    r42.0<8;8,1>:d    100:w                 {A@1}
L4:
// slot 4: brc by the odd lanes
        mov (8|M0)               r44.0<1>:d    1:w                                     {A@1}
        and (8|M0) (ne)f0.0      null<1>:ud    r16.0<8;8,1>:ud   1:uw                  {A@1}
(f0.0)  brc (8|M0)               L5            L5
        add (8|M0)               r44.0<1>:d    r44.0<8;8,1>:d    100:w                 {A@1}
L5:
        mov (8|M0)               r45.0<1>:ud   1:uw                                    {A@1}

(W)     send.ugm (1|M0)          null     r3      r40:4   0x0            0x0200E584           {A@1,$0}
(W)     addc (1|M0)              r8.0<1>:ud    r3.0<0;1,0>:ud    0x80:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r8.1<1>:ud    r3.1<0;1,0>:ud    r9.0<0;1,0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r8      r44:4   0x0            0x0200E584           {A@1,$1}
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT}
        illegal
        illegal
        illegal
        illegal
