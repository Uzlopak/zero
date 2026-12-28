// opcodes_slm_a16: SLM gathers with 16-bit addresses, 16 packed words in one register. Written by hand;
// ../tool/messages.cpp. a: r16..r19 (32 words), b: r20 lanes 0..7, r23 lanes 8..15. The words of a are stored at
// SLM byte 0 and 0x1F80. c: r40 the gather by 32-bit addresses (the control), r42 and r44 the same words by
// 16-bit ones, r46 the addresses moe_iq4xs_joint would form from index bytes.
// THIS KERNEL RESET THE GPU (engine reset after a job timeout, 2026-12-28). Its only message that no shipped kernel
// sends is load.slm.d32.a16 (0x02200480), so that is the likely cause, not isolated. Do not run it again.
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
(W)     mov (2|M0)               r2.0<1>:ud    r5.0<1;1,0>:ud                        {A@1}
(W)     mov (2|M0)               r3.0<1>:ud    r5.2<1;1,0>:ud                        {A@1}
(W)     send.ugm (1|M0)          r16      r1      null:0  0x0            0x0240E580           {A@1,$0}
(W)     send.ugm (1|M0)          r20      r2      null:0  0x0            0x0240E580           {A@1,$1}
(W)     sync.allwr null

// The table: a at byte 0 and at byte 0x1F80 of the 8 KB.
(W)     mov (8|M0)               r48.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (8|M0)               r49.0<1>:ud   0x1F80:ud                             {A@1}
(W)     send.slm (1|M0)          null     r48     r16:4   0x0            0x0200E504           {A@1,$2}
(W)     send.slm (1|M0)          null     r49     r16:4   0x0            0x0200E504           {A@1,$3}
(W)     sync.allrd ($2,$3)
(W)     send.slm (1|M0)          r80      r127    null:0  0x0            0x0210001F           {$4}
(W)     mov (8|M0)               null<1>:ud    r80.0<1;1,0>:ud                       {$4.dst}

// Zero the result registers, so that a message that does nothing shows.
(W)     mov (16|M0)              r40.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r42.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r44.0<1>:ud   0x0:ud                                {A@1}
(W)     mov (16|M0)              r46.0<1>:ud   0x0:ud                                {A@1}

// Byte addresses of the 16 lanes: 32-bit in r60:r61, the same as packed words in r62, those plus 0x1F80 in r63.
(W)     shl (8|M0)               r60.0<1>:ud   r20.0<1;1,0>:ud   0x2:uw              {A@1}
(W)     add (8|M0)               r61.0<1>:ud   r23.0<1;1,0>:ud   0x10:uw             {A@1}
(W)     shl (8|M0)               r61.0<1>:ud   r61.0<1;1,0>:ud   0x2:uw              {A@1}
(W)     mov (8|M0)               r62.0<1>:uw   r60.0<2;1,0>:uw                       {A@1}
(W)     mov (8|M0)               r62.8<1>:uw   r61.0<2;1,0>:uw                       {A@1}
(W)     add (16|M0)              r63.0<1>:uw   r62.0<1;1,0>:uw   0x1F80:uw           {A@1}

// The control with 32-bit addresses, then the same words with 16-bit ones.
(W)     send.slm (16|M0)         r40      r60     null:0  0x0            0x04200500           {A@1,$5}
(W)     send.slm (16|M0)         r42      r62     null:0  0x0            0x02200480           {A@1,$6}
(W)     send.slm (16|M0)         r44      r63     null:0  0x0            0x02200480           {A@1,$7}

// Bytes 0 and 2 of r16's dwords, times 32, plus 4 * (lane & 7), as words.
(W)     shl (16|M0)              r52.0<1>:uw   r16.0<2;8,4>:ub   5:w                 {A@1}
(W)     mov (8|M0)               r54.0<1>:uw   0x76543210:v                          {A@1}
(W)     shl (8|M0)               r54.0<1>:uw   r54.0<1;1,0>:uw   0x2:uw              {A@1}
(W)     add (16|M0)              r52.0<1>:uw   r52.0<1;1,0>:uw   r54.0<0;8,1>:uw     {A@1}
(W)     mov (16|M0)              r46.0<1>:ud   r52.0<1;1,0>:uw                       {A@1}

(W)     sync.allwr ($5,$6,$7)
(W)     send.ugm (1|M0)          null     r3      r40:4   0x0            0x0200E584           {A@1,$8}
(W)     sync.allrd ($8)
(W)     mov (1|M0)               r56.0<1>:ud   0x80:ud                               {A@1}
(W)     addc (1|M0)              r3.0<1>:ud    r3.0<0;1,0>:ud    r56.0<0;1,0>:ud     {AccWrEn,A@1}
(W)     mov (8|M0)               r57.0<1>:ud   acc0.0<1;1,0>:ud                      {A@1}
(W)     add (1|M0)               r3.1<1>:ud    r3.1<0;1,0>:ud    r57.0<0;1,0>:ud     {A@1}
(W)     send.ugm (1|M0)          null     r3      r44:4   0x0            0x0200E584           {A@1,$9}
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
