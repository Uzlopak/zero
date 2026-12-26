// opcodes_split_barrier: as opcodes_barrier, but the signal and the wait have SLM messages between them: thread t
// writes 0x100 + t, signals, writes again, waits, and reads thread t + 1's word. Written by hand; values in ../tool/messages.cpp.
//   c: each thread's neighbour word, eight lanes, at 64 t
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
// r120 = t, r121 = its word, r122 = the neighbour's, r123 = the poison, r124 = the value, r125 = the loop turns.
(W)     and (1|M0)               r120.0<1>:ud  r0.2<0;1,0>:ud    0xFF:ud             {A@1}
(W)     shl (1|M0)               r121.0<1>:ud  r120.0<0;1,0>:ud  0x2:uw              {A@1}
(W)     add (1|M0)               r122.0<1>:ud  r120.0<0;1,0>:ud  0x2:uw              {A@1}
(W)     and (1|M0)               r122.0<1>:ud  r122.0<0;1,0>:ud  0x7:ud              {A@1}
(W)     add (1|M0)               r123.0<1>:ud  r120.0<0;1,0>:ud  0xDEAD0000:ud       {A@1}
(W)     shl (1|M0)               r122.0<1>:ud  r122.0<0;1,0>:ud  0x2:uw              {A@1}
(W)     add (1|M0)               r124.0<1>:ud  r120.0<0;1,0>:ud  0x100:uw            {A@1}
(W)     shr (1|M0)               r125.0<1>:ud  r120.0<0;1,0>:ud  0x1:uw              {A@1}
(W)     shl (1|M0)               r125.0<1>:ud  r125.0<0;1,0>:ud  0x11:uw             {A@1}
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
(W)     mov (2|M0)               r84.10<1>:ub  r127.11<0;1,0>:ub                     {A@1}
(W)     mov (8|M0)               null<1>:ud    r81.0<1;1,0>:ud                       {$3.dst}
(W)     sync.nop null                                                                {A@1}
(W)     send.gtwy (1|M0)         null     r84     null:0  0x0            0x02000004           {A@1,$4}
// Signalled: other messages run before this thread waits.
(W)     add (1|M0)               r126.0<1>:ud  r121.0<0;1,0>:ud  0x20:uw             {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.slm (1|M0)          null     r126    r124:1  0x0            0x02008504           {$7}
(W)     send.slm (1|M0)          r82      r127    null:0  0x0            0x0210001F           {$8}
(W)     mov (8|M0)               null<1>:ud    r82.0<1;1,0>:ud                       {$8.dst}
(W)     sync.bar null

(W)     send.slm (1|M0)          r40      r122    null:0  0x0            0x02108500           {$5}
(W)     sync.allwr null
(W)     mov (8|M0)               r41.0<1>:ud   r40.0<0;1,0>:ud                       {A@1}
(W)     shl (1|M0)               r90.0<1>:ud   r120.0<0;1,0>:ud  0x6:uw              {A@1}
(W)     addc (1|M0)              r91.0<1>:ud   r3.0<0;1,0>:ud    r90.0<0;1,0>:ud     {AccWrEn,A@1}
(W)     mov (1|M0)               r92.0<1>:ud   acc0.0<0;1,0>:ud                      {A@1}
(W)     add (1|M0)               r91.1<1>:ud   r3.1<0;1,0>:ud    r92.0<0;1,0>:ud     {A@1}
(W)     sync.nop null                                                                {A@1}
(W)     send.ugm (1|M0)          null     r91     r41:1   0x0            0x0200C584           {$6}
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
