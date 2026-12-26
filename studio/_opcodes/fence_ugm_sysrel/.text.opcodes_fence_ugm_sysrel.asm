// opcodes_fence_ugm_none: fence.ugm.none at scopes group local tile gpu sysrel, each waited for. ../tool/messages.cpp.
//   c: r40 the number of fences that returned, r41 the first words of a.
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
(W)     mov (2|M0)               r1.0<1>:ud    r4.6<1;1,0>:ud                        {A@1}
(W)     mov (2|M0)               r3.0<1>:ud    r5.2<1;1,0>:ud                        {A@1}
(W)     send.ugm (1|M0)          r16      r1      null:0  0x0            0x0240E580           {A@1,$0}
(W)     sync.allwr null
(W)     mov (16|M0)              r40.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r42.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (8|M0)               r41.0<1>:ud   r16.0<1;1,0>:ud                       {A@1}
(W)     sync.nop null                                                                {A@1}

// Scope sysrel: the operations none evict invalidate discard clean flushl3.
(W)     send.ugm (1|M0)          r80      r127    null:0  0x0            0x02100A1F           {$0}
(W)     add (8|M0)               r40.0<1>:ud   r40.0<1;1,0>:ud   0x1:uw             {A@1}
(W)     mov (8|M0)               null<1>:ud    r80.0<1;1,0>:ud                       {$0.dst}
(W)     send.ugm (1|M0)          r80      r127    null:0  0x0            0x02101A1F           {A@1,$1}
(W)     add (8|M0)               r40.0<1>:ud   r40.0<1;1,0>:ud   0x1:uw             {A@1}
(W)     mov (8|M0)               null<1>:ud    r80.0<1;1,0>:ud                       {$1.dst}
(W)     send.ugm (1|M0)          r80      r127    null:0  0x0            0x02102A1F           {A@1,$2}
(W)     add (8|M0)               r40.0<1>:ud   r40.0<1;1,0>:ud   0x1:uw             {A@1}
(W)     mov (8|M0)               null<1>:ud    r80.0<1;1,0>:ud                       {$2.dst}
(W)     send.ugm (1|M0)          r80      r127    null:0  0x0            0x02103A1F           {A@1,$3}
(W)     add (8|M0)               r40.0<1>:ud   r40.0<1;1,0>:ud   0x1:uw             {A@1}
(W)     mov (8|M0)               null<1>:ud    r80.0<1;1,0>:ud                       {$3.dst}
(W)     send.ugm (1|M0)          r80      r127    null:0  0x0            0x02104A1F           {A@1,$4}
(W)     add (8|M0)               r40.0<1>:ud   r40.0<1;1,0>:ud   0x1:uw             {A@1}
(W)     mov (8|M0)               null<1>:ud    r80.0<1;1,0>:ud                       {$4.dst}
(W)     send.ugm (1|M0)          r80      r127    null:0  0x0            0x02105A1F           {A@1,$5}
(W)     add (8|M0)               r40.0<1>:ud   r40.0<1;1,0>:ud   0x1:uw             {A@1}
(W)     mov (8|M0)               null<1>:ud    r80.0<1;1,0>:ud                       {$5.dst}

(W)     sync.allwr null
(W)     send.ugm (1|M0)          null     r3      r40:4   0x0            0x0200E584           {A@1,$0}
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
