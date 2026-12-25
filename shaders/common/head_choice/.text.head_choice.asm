// head_choice(best, result, mode), one thread a row (grid Y). The head's threads raise best[row] to key << 32 | ~id with an atomic maximum.
// mode 0, before the head: best[row] = 0. mode 1, after it: result[row * 16] = the id, or -1 when no logit was above -inf
// (key <= 0x00800000) or one was NaN or +inf (key 0xFFFFFFFF).
// r1 best.0-1 result.2-3 mode.4. r2.0 row.
L0:
(W)     mov (1|M0)               r2.0<1>:ud    r0.6<0;1,0>:ud
(W)     mov (8|M0)               r8.0<1>:ud    0:uw
(W)     shl (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    3:uw                  {I@2}
(W)     addc (1|M0)              r4.0<1>:ud    r1.0<0;1,0>:ud    r3.0<0;1,0>:ud        {AccWrEn,I@1}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                        {I@1}
(W)     add (1|M0)               r4.1<1>:ud    r5.0<0;1,0>:ud    r1.1<0;1,0>:ud        {I@1}
(W)     cmp (1|M0)    (ne)f0.0   null<1>:ud    r1.4<0;1,0>:ud    0:uw
(W&f0.0) jmpi                                LChoice
(W)     send.ugm (1|M0)          null     r4      r8:1    0x0            0x02009584           {A@1,$1} // store.ugm.d32x2t.a64
(W)     jmpi                                 LEnd
LChoice:
(W)     send.ugm (1|M0)          r7       r4      null:0  0x0            0x02109580           {A@1,$2} // load.ugm.d32x2t.a64
(W)     shl (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    6:uw                  {A@1}
(W)     addc (1|M0)              r6.0<1>:ud    r1.2<0;1,0>:ud    r3.0<0;1,0>:ud        {AccWrEn,I@1}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                        {I@1}
(W)     add (1|M0)               r6.1<1>:ud    r5.0<0;1,0>:ud    r1.3<0;1,0>:ud        {I@1}
        sync.nop                             null                             {$2.dst}
// key - 0x00800001 is below 0xFEFFFFFF for the keys of finite scores only.
(W)     add (1|M0)               r9.0<1>:ud    r7.1<0;1,0>:ud    0xFF7FFFFF:ud
(W)     not (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:ud
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r9.0<0;1,0>:ud    0xFEFFFFFF:ud         {I@2}
(W&~f0.0) mov (1|M0)             r8.0<1>:ud    0xFFFFFFFF:ud                           {A@1}
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$1} // store.ugm.d32x1t.a64
LEnd:
(W)     mov (8|M0)               r127.0<1>:ud  r0.0<1;1,0>:ud                          {A@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1}
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
