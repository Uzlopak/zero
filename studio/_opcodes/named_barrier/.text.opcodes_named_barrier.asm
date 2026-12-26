// opcodes_named_barrier: eight threads in pairs on barriers of their own. Written by hand; ../tool/messages.cpp.
// The pairs are (t, t ^ 2): threads 2n and 2n+1 run fused and must behave alike, so partners come from two fused pairs.
// Phase 1: thread t writes 0x100 + t (late where t & 2), signals its pair's barrier 0..3 (two producers and consumers),
// waits, and reads its partner's word. Were the id ignored, the early threads 0 and 1 would release each other and read
// the poison. Phase 2: barriers 4..7, the late thread a producer only (it writes 0x200 + t and does not wait), the
// early one a consumer only.
// The header's third dword: id | type << 14 | producers << 16 | consumers << 24.
//   c: at 64 t, eight lanes of phase 1's word, then of phase 2's (the producer: 0x300 + t)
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
(W)     mov (2|M0)               r3.0<1>:ud    r5.2<1;1,0>:ud                        {A@1}
// r120 = t, r121 = its word, r122 = the partner's, r123 = the poison, r124 = the value, r125 = the loop turns,
// r126 = the pair. f1.0 = t is odd.
(W)     and (1|M0)               r120.0<1>:ud  r0.2<0;1,0>:ud    0xFF:ud             {A@1}
(W)     shl (1|M0)               r121.0<1>:ud  r120.0<0;1,0>:ud  0x2:uw              {A@1}
(W)     xor (1|M0)               r122.0<1>:ud  r121.0<0;1,0>:ud  0x8:uw              {A@1}
(W)     add (1|M0)               r123.0<1>:ud  r120.0<0;1,0>:ud  0xDEAD0000:ud       {A@1}
(W)     add (1|M0)               r124.0<1>:ud  r120.0<0;1,0>:ud  0x100:uw            {A@1}
(W)     and (1|M0)               r125.0<1>:ud  r120.0<0;1,0>:ud  0x2:ud              {A@1}
(W)     cmp (1|M0)   (eq)f1.0    null<1>:ud    r125.0<0;1,0>:ud  0x2:ud              {A@1}
(W)     shl (1|M0)               r125.0<1>:ud  r125.0<0;1,0>:ud  0x12:uw             {A@1}
// r126 = the pair of t and t ^ 2: 0..3.
(W)     shr (1|M0)               r126.0<1>:ud  r120.0<0;1,0>:ud  0x1:uw              {A@1}
(W)     and (1|M0)               r126.0<1>:ud  r126.0<0;1,0>:ud  0x2:ud              {A@1}
(W)     and (1|M0)               r89.0<1>:ud   r120.0<0;1,0>:ud  0x1:ud              {A@1}
(W)     or (1|M0)                r126.0<1>:ud  r126.0<0;1,0>:ud  r89.0<0;1,0>:ud    {A@1}

// Phase 1.
(W)     sync.nop null                                                                {A@1}
(W)     send.slm (1|M0)          null     r121    r123:1  0x0            0x02008504           {$0}
(W)     send.slm (1|M0)          r80      r127    null:0  0x0            0x0210001F           {$1}
(W)     mov (8|M0)               null<1>:ud    r80.0<1;1,0>:ud                       {$1.dst}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L400:
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f0.0    null<1>:ud    r30.0<0;1,0>:ud   r125.0<0;1,0>:ud    {A@1}
(W&f0.0) while (1|M0)                          L400
(W)     send.slm (1|M0)          null     r121    r124:1  0x0            0x02008504           {$2}
(W)     send.slm (1|M0)          r81      r127    null:0  0x0            0x0210001F           {$3}
(W)     mov (8|M0)               r84.0<1>:ud   0x0:ud                                {A@1}
(W)     add (1|M0)               r84.2<1>:ud   r126.0<0;1,0>:ud  0x02020000:ud       {A@1}
(W)     mov (8|M0)               null<1>:ud    r81.0<1;1,0>:ud                       {$3.dst}
(W)     sync.nop null                                                                {A@1}
(W)     send.gtwy (1|M0)         null     r84     null:0  0x0            0x02000004           {A@1,$4}
(W)     sync.bar null
(W)     send.slm (1|M0)          r40      r122    null:0  0x0            0x02108500           {$5}
(W)     sync.allwr null

// All eight meet (barrier 0) before phase 2.
(W)     mov (8|M0)               r85.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (2|M0)               r85.10<1>:ub  r127.11<0;1,0>:ub                     {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.gtwy (1|M0)         null     r85     null:0  0x0            0x02000004           {A@1,$6}
(W)     sync.bar null

// Phase 2: words at 64 + 4 t. r86 = the header.
(W)     add (1|M0)               r121.0<1>:ud  r121.0<0;1,0>:ud  0x40:uw             {A@1}
(W)     add (1|M0)               r122.0<1>:ud  r122.0<0;1,0>:ud  0x40:uw             {A@1}
(W)     add (1|M0)               r124.0<1>:ud  r124.0<0;1,0>:ud  0x100:uw            {A@1}
(W)     mov (8|M0)               r86.0<1>:ud   0x0:ud                                {A@1}
(W)     add (1|M0)               r86.2<1>:ud   r126.0<0;1,0>:ud  0x01018004:ud       {A@1}
(W&f1.0) add (1|M0)              r86.2<1>:ud   r126.0<0;1,0>:ud  0x01014004:ud       {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.slm (1|M0)          null     r121    r123:1  0x0            0x02008504           {$7}
(W)     send.slm (1|M0)          r80      r127    null:0  0x0            0x0210001F           {$8}
(W)     mov (8|M0)               null<1>:ud    r80.0<1;1,0>:ud                       {$8.dst}
(W)     mov (1|M0)               r30.0<1>:ud   0x0:ud                                {A@1}
L800:
(W)     add (1|M0)               r30.0<1>:ud   r30.0<0;1,0>:ud   0x1:uw              {A@1}
(W)     cmp (1|M0)   (lt)f0.0    null<1>:ud    r30.0<0;1,0>:ud   r125.0<0;1,0>:ud    {A@1}
(W&f0.0) while (1|M0)                          L800
(W)     send.slm (1|M0)          null     r121    r124:1  0x0            0x02008504           {$9}
(W)     send.slm (1|M0)          r81      r127    null:0  0x0            0x0210001F           {$10}
(W)     mov (8|M0)               null<1>:ud    r81.0<1;1,0>:ud                       {$10.dst}
(W)     add (1|M0)               r41.0<1>:ud   r120.0<0;1,0>:ud  0x300:uw            {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.gtwy (1|M0)         null     r86     null:0  0x0            0x02000004           {A@1,$11}
(W&f1.0) jmpi                                   L900
(W)     sync.bar null
(W)     send.slm (1|M0)          r41      r122    null:0  0x0            0x02108500           {$12}
L900:
(W)     sync.allwr null

(W)     mov (8|M0)               r42.0<1>:ud   r40.0<0;1,0>:ud                       {A@1}
(W)     mov (8|M0)               r43.0<1>:ud   r41.0<0;1,0>:ud                       {A@1}
(W)     shl (1|M0)               r90.0<1>:ud   r120.0<0;1,0>:ud  0x6:uw              {A@1}
(W)     addc (1|M0)              r91.0<1>:ud   r3.0<0;1,0>:ud    r90.0<0;1,0>:ud     {AccWrEn,A@1}
(W)     mov (1|M0)               r92.0<1>:ud   acc0.0<0;1,0>:ud                      {A@1}
(W)     add (1|M0)               r91.1<1>:ud   r3.1<0;1,0>:ud    r92.0<0;1,0>:ud     {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.ugm (1|M0)          null     r91     r42:2   0x0            0x0200D584           {$13}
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
