// moe_top(all_logits, all_routes, experts, used), hand-written: the used largest of experts <= 256 logits (lower index
// wins a tie) and their renormalized softmax weights, one thread a token. Same output bits as ../moe_top.
// - experts == 256 loads with 4 block messages, other counts with 32 clamped gathers (values past the end -inf).
//   NaNs become -inf: neither is ever chosen.
// - M[j] is the largest value of register j (8 logits). A round takes the largest M, the first register holding it and
//   its first such lane, sets that value to -inf and recomputes its M: about 30 instructions a round.
// - The weights are the compiler's exp(v - v0), 16 at once, summed in rank order, and its division sequence.
// Registers: values r32-r63, M r64-r67, chosen values V r14-r15, indices I r16-r17, round k r26.0.
// Arguments inline in r1: logits r1.0-1, routes r1.2-3, experts r1.4, used r1.5. Token = group x (r0.1).
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw            {A@1}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:ud    r1.5<0;1,0>:ud    0x0:ud              {A@1}
(W&f0.0) jmpi                                  LEND
// Logits row = logits + token * experts * 4, routes row = routes + token * used * 8, 64-bit by hand.
(W)     mul (1|M0)               r2.0<1>:ud    r0.1<0;1,0>:ud    r1.8<0;1,0>:uw      {A@1}
(W)     mul (1|M0)               r2.1<1>:ud    r0.1<0;1,0>:ud    r1.10<0;1,0>:uw
(W)     shr (1|M0)               r2.2<1>:ud    r2.0<0;1,0>:ud    30:w                {I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r2.1<0;1,0>:ud    29:w                {I@2}
(W)     shl (1|M0)               r2.0<1>:ud    r2.0<0;1,0>:ud    2:w                 {I@1}
(W)     shl (1|M0)               r2.1<1>:ud    r2.1<0;1,0>:ud    3:w                 {I@1}
// A carry is read into element 0 of a register, then added.
(W)     addc (1|M0)              r3.0<1>:ud    r1.0<0;1,0>:ud    r2.0<0;1,0>:ud      {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     addc (1|M0)              r4.0<1>:ud    r1.2<0;1,0>:ud    r2.1<0;1,0>:ud      {AccWrEn,I@1}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add3 (1|M0)              r3.1<1>:ud    r8.0<0;0>:ud      r1.1<0;0>:ud      r2.2<0>:ud      {I@3}
(W)     add3 (1|M0)              r4.1<1>:ud    r9.0<0;0>:ud      r1.3<0;0>:ud      r2.3<0>:ud      {I@2}
(W)     cmp (8|M0)    (ne)f0.0   null<1>:ud    r1.4<0;1,0>:ud    256:ud
(W&f0.0) jmpi                                  LGENERAL
// 256 logits in 4 block loads of 64.
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    0x100:ud            {AccWrEn,A@1}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     addc (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0x200:ud            {AccWrEn}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     addc (1|M0)              r7.0<1>:ud    r3.0<0;1,0>:ud    0x300:ud            {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r5.1<1>:ud    r8.0<0;1,0>:ud    r3.1<0;1,0>:ud      {I@5}
(W)     add (1|M0)               r6.1<1>:ud    r9.0<0;1,0>:ud    r3.1<0;1,0>:ud      {I@4}
(W)     add (1|M0)               r7.1<1>:ud    r10.0<0;1,0>:ud   r3.1<0;1,0>:ud      {I@3}
(W)     send.ugm (1|M0)          r32      r3      null:0  0x0            0x0280F580           {A@1,$0} // load.ugm.d32x64t.a64
(W)     send.ugm (1|M0)          r40      r5      null:0  0x0            0x0280F580           {$1}
(W)     send.ugm (1|M0)          r48      r6      null:0  0x0            0x0280F580           {$2}
(W)     send.ugm (1|M0)          r56      r7      null:0  0x0            0x0280F580           {$3}
        sync.allwr                           ($0,$1,$2,$3)
(W)     jmpi                                  LCLEAN
// Any other count: lane l of register n loads logit min(8n + l, experts - 1), -inf at or past experts.
LGENERAL:
(W)     mov (8|M0)               r9.0<1>:uw    0x76543210:v
(W)     mov (8|M0)               r10.0<1>:ud   r9.0<1;1,0>:uw                        {A@1}
(W)     add (1|M0)               r8.0<1>:ud    r1.4<0;1,0>:ud    -1:d                {A@1}
(W)     mov (1|M0)               a0.0<1>:uw    0x400:uw
LGATHER:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.0<1;1,0>:ud   r1.4<0;1,0>:ud      {A@1}
(W)     sel (8|M0)    (lt)f0.1   r11.0<1>:ud   r10.0<1;1,0>:ud   r8.0<0;1,0>:ud
(W)     shl (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   2:w                 {I@1}
(W)     addc (8|M0)              r12.0<1>:ud   r3.0<0;1,0>:ud    r11.0<1;1,0>:ud     {AccWrEn,I@1}
(W)     mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                      {I@1}
(W)     add (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   r3.1<0;1,0>:ud      {I@1}
(W)     mov (8|M0)               r18.0<2>:ud   r12.0<1;1,0>:ud                       {I@3}
(W)     mov (8|M0)               r18.1<2>:ud   r13.0<1;1,0>:ud                       {I@2}
(W)     send.ugm (8|M0)          r20      r18     null:0  0x0            0x04100580           {A@1,$4} // load.ugm.d32.a64
(W&f0.0) sel (8|M0)              r21.0<1>:f    r20.0<1;1,0>:f    -inf:f              {$4.dst}
(W)     mov (8|M0)               r[a0.0,0]<1>:f r21.0<1;1,0>:f                       {A@1}
(W)     add (1|M0)               a0.0<1>:uw    a0.0<0;1,0>:uw    32:uw               {A@1}
(W)     add (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   8:w
(W)     cmp (1|M0)    (lt)f1.0   null<1>:ud    r10.0<0;1,0>:ud   256:ud              {I@1}
(W&f1.0) jmpi                                  LGATHER
        sync.nop                             null                             {A@1}
LCLEAN:
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r32.0<1;1,0>:f    r32.0<1;1,0>:f      {A@1}
(W&~f0.0) mov (16|M0)            r32.0<1>:f    -inf:f
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r34.0<1;1,0>:f    r34.0<1;1,0>:f
(W&~f0.0) mov (16|M0)            r34.0<1>:f    -inf:f
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r36.0<1;1,0>:f    r36.0<1;1,0>:f
(W&~f0.0) mov (16|M0)            r36.0<1>:f    -inf:f
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r38.0<1;1,0>:f    r38.0<1;1,0>:f
(W&~f0.0) mov (16|M0)            r38.0<1>:f    -inf:f
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r40.0<1;1,0>:f    r40.0<1;1,0>:f
(W&~f0.0) mov (16|M0)            r40.0<1>:f    -inf:f
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r42.0<1;1,0>:f    r42.0<1;1,0>:f
(W&~f0.0) mov (16|M0)            r42.0<1>:f    -inf:f
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r44.0<1;1,0>:f    r44.0<1;1,0>:f
(W&~f0.0) mov (16|M0)            r44.0<1>:f    -inf:f
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r46.0<1;1,0>:f    r46.0<1;1,0>:f
(W&~f0.0) mov (16|M0)            r46.0<1>:f    -inf:f
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r48.0<1;1,0>:f    r48.0<1;1,0>:f
(W&~f0.0) mov (16|M0)            r48.0<1>:f    -inf:f
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r50.0<1;1,0>:f    r50.0<1;1,0>:f
(W&~f0.0) mov (16|M0)            r50.0<1>:f    -inf:f
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r52.0<1;1,0>:f    r52.0<1;1,0>:f
(W&~f0.0) mov (16|M0)            r52.0<1>:f    -inf:f
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r54.0<1;1,0>:f    r54.0<1;1,0>:f
(W&~f0.0) mov (16|M0)            r54.0<1>:f    -inf:f
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r56.0<1;1,0>:f    r56.0<1;1,0>:f
(W&~f0.0) mov (16|M0)            r56.0<1>:f    -inf:f
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r58.0<1;1,0>:f    r58.0<1;1,0>:f
(W&~f0.0) mov (16|M0)            r58.0<1>:f    -inf:f
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r60.0<1;1,0>:f    r60.0<1;1,0>:f
(W&~f0.0) mov (16|M0)            r60.0<1>:f    -inf:f
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r62.0<1;1,0>:f    r62.0<1;1,0>:f
(W&~f0.0) mov (16|M0)            r62.0<1>:f    -inf:f
// M[j] = the largest of register 32 + j, eight registers (one M register) at a time.
(W)     sel (4|M0)    (ge)f0.0   r68.0<1>:f    r32.0<1;1,0>:f    r32.4<1;1,0>:f      {A@1}
(W)     sel (4|M0)    (ge)f0.0   r69.0<1>:f    r33.0<1;1,0>:f    r33.4<1;1,0>:f
(W)     sel (4|M0)    (ge)f0.0   r70.0<1>:f    r34.0<1;1,0>:f    r34.4<1;1,0>:f
(W)     sel (4|M0)    (ge)f0.0   r71.0<1>:f    r35.0<1;1,0>:f    r35.4<1;1,0>:f
(W)     sel (2|M0)    (ge)f0.0   r68.0<1>:f    r68.0<1;1,0>:f    r68.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r69.0<1>:f    r69.0<1;1,0>:f    r69.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r70.0<1>:f    r70.0<1;1,0>:f    r70.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r71.0<1>:f    r71.0<1;1,0>:f    r71.2<1;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r64.0<1>:f    r68.0<0;1,0>:f    r68.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r64.1<1>:f    r69.0<0;1,0>:f    r69.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r64.2<1>:f    r70.0<0;1,0>:f    r70.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r64.3<1>:f    r71.0<0;1,0>:f    r71.1<0;1,0>:f      {F@4}
(W)     sel (4|M0)    (ge)f0.0   r68.0<1>:f    r36.0<1;1,0>:f    r36.4<1;1,0>:f      {F@4}
(W)     sel (4|M0)    (ge)f0.0   r69.0<1>:f    r37.0<1;1,0>:f    r37.4<1;1,0>:f
(W)     sel (4|M0)    (ge)f0.0   r70.0<1>:f    r38.0<1;1,0>:f    r38.4<1;1,0>:f
(W)     sel (4|M0)    (ge)f0.0   r71.0<1>:f    r39.0<1;1,0>:f    r39.4<1;1,0>:f
(W)     sel (2|M0)    (ge)f0.0   r68.0<1>:f    r68.0<1;1,0>:f    r68.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r69.0<1>:f    r69.0<1;1,0>:f    r69.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r70.0<1>:f    r70.0<1;1,0>:f    r70.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r71.0<1>:f    r71.0<1;1,0>:f    r71.2<1;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r64.4<1>:f    r68.0<0;1,0>:f    r68.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r64.5<1>:f    r69.0<0;1,0>:f    r69.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r64.6<1>:f    r70.0<0;1,0>:f    r70.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r64.7<1>:f    r71.0<0;1,0>:f    r71.1<0;1,0>:f      {F@4}
(W)     sel (4|M0)    (ge)f0.0   r68.0<1>:f    r40.0<1;1,0>:f    r40.4<1;1,0>:f      {F@4}
(W)     sel (4|M0)    (ge)f0.0   r69.0<1>:f    r41.0<1;1,0>:f    r41.4<1;1,0>:f
(W)     sel (4|M0)    (ge)f0.0   r70.0<1>:f    r42.0<1;1,0>:f    r42.4<1;1,0>:f
(W)     sel (4|M0)    (ge)f0.0   r71.0<1>:f    r43.0<1;1,0>:f    r43.4<1;1,0>:f
(W)     sel (2|M0)    (ge)f0.0   r68.0<1>:f    r68.0<1;1,0>:f    r68.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r69.0<1>:f    r69.0<1;1,0>:f    r69.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r70.0<1>:f    r70.0<1;1,0>:f    r70.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r71.0<1>:f    r71.0<1;1,0>:f    r71.2<1;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r65.0<1>:f    r68.0<0;1,0>:f    r68.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r65.1<1>:f    r69.0<0;1,0>:f    r69.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r65.2<1>:f    r70.0<0;1,0>:f    r70.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r65.3<1>:f    r71.0<0;1,0>:f    r71.1<0;1,0>:f      {F@4}
(W)     sel (4|M0)    (ge)f0.0   r68.0<1>:f    r44.0<1;1,0>:f    r44.4<1;1,0>:f      {F@4}
(W)     sel (4|M0)    (ge)f0.0   r69.0<1>:f    r45.0<1;1,0>:f    r45.4<1;1,0>:f
(W)     sel (4|M0)    (ge)f0.0   r70.0<1>:f    r46.0<1;1,0>:f    r46.4<1;1,0>:f
(W)     sel (4|M0)    (ge)f0.0   r71.0<1>:f    r47.0<1;1,0>:f    r47.4<1;1,0>:f
(W)     sel (2|M0)    (ge)f0.0   r68.0<1>:f    r68.0<1;1,0>:f    r68.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r69.0<1>:f    r69.0<1;1,0>:f    r69.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r70.0<1>:f    r70.0<1;1,0>:f    r70.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r71.0<1>:f    r71.0<1;1,0>:f    r71.2<1;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r65.4<1>:f    r68.0<0;1,0>:f    r68.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r65.5<1>:f    r69.0<0;1,0>:f    r69.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r65.6<1>:f    r70.0<0;1,0>:f    r70.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r65.7<1>:f    r71.0<0;1,0>:f    r71.1<0;1,0>:f      {F@4}
(W)     sel (4|M0)    (ge)f0.0   r68.0<1>:f    r48.0<1;1,0>:f    r48.4<1;1,0>:f      {F@4}
(W)     sel (4|M0)    (ge)f0.0   r69.0<1>:f    r49.0<1;1,0>:f    r49.4<1;1,0>:f
(W)     sel (4|M0)    (ge)f0.0   r70.0<1>:f    r50.0<1;1,0>:f    r50.4<1;1,0>:f
(W)     sel (4|M0)    (ge)f0.0   r71.0<1>:f    r51.0<1;1,0>:f    r51.4<1;1,0>:f
(W)     sel (2|M0)    (ge)f0.0   r68.0<1>:f    r68.0<1;1,0>:f    r68.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r69.0<1>:f    r69.0<1;1,0>:f    r69.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r70.0<1>:f    r70.0<1;1,0>:f    r70.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r71.0<1>:f    r71.0<1;1,0>:f    r71.2<1;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r66.0<1>:f    r68.0<0;1,0>:f    r68.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r66.1<1>:f    r69.0<0;1,0>:f    r69.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r66.2<1>:f    r70.0<0;1,0>:f    r70.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r66.3<1>:f    r71.0<0;1,0>:f    r71.1<0;1,0>:f      {F@4}
(W)     sel (4|M0)    (ge)f0.0   r68.0<1>:f    r52.0<1;1,0>:f    r52.4<1;1,0>:f      {F@4}
(W)     sel (4|M0)    (ge)f0.0   r69.0<1>:f    r53.0<1;1,0>:f    r53.4<1;1,0>:f
(W)     sel (4|M0)    (ge)f0.0   r70.0<1>:f    r54.0<1;1,0>:f    r54.4<1;1,0>:f
(W)     sel (4|M0)    (ge)f0.0   r71.0<1>:f    r55.0<1;1,0>:f    r55.4<1;1,0>:f
(W)     sel (2|M0)    (ge)f0.0   r68.0<1>:f    r68.0<1;1,0>:f    r68.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r69.0<1>:f    r69.0<1;1,0>:f    r69.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r70.0<1>:f    r70.0<1;1,0>:f    r70.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r71.0<1>:f    r71.0<1;1,0>:f    r71.2<1;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r66.4<1>:f    r68.0<0;1,0>:f    r68.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r66.5<1>:f    r69.0<0;1,0>:f    r69.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r66.6<1>:f    r70.0<0;1,0>:f    r70.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r66.7<1>:f    r71.0<0;1,0>:f    r71.1<0;1,0>:f      {F@4}
(W)     sel (4|M0)    (ge)f0.0   r68.0<1>:f    r56.0<1;1,0>:f    r56.4<1;1,0>:f      {F@4}
(W)     sel (4|M0)    (ge)f0.0   r69.0<1>:f    r57.0<1;1,0>:f    r57.4<1;1,0>:f
(W)     sel (4|M0)    (ge)f0.0   r70.0<1>:f    r58.0<1;1,0>:f    r58.4<1;1,0>:f
(W)     sel (4|M0)    (ge)f0.0   r71.0<1>:f    r59.0<1;1,0>:f    r59.4<1;1,0>:f
(W)     sel (2|M0)    (ge)f0.0   r68.0<1>:f    r68.0<1;1,0>:f    r68.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r69.0<1>:f    r69.0<1;1,0>:f    r69.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r70.0<1>:f    r70.0<1;1,0>:f    r70.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r71.0<1>:f    r71.0<1;1,0>:f    r71.2<1;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r67.0<1>:f    r68.0<0;1,0>:f    r68.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r67.1<1>:f    r69.0<0;1,0>:f    r69.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r67.2<1>:f    r70.0<0;1,0>:f    r70.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r67.3<1>:f    r71.0<0;1,0>:f    r71.1<0;1,0>:f      {F@4}
(W)     sel (4|M0)    (ge)f0.0   r68.0<1>:f    r60.0<1;1,0>:f    r60.4<1;1,0>:f      {F@4}
(W)     sel (4|M0)    (ge)f0.0   r69.0<1>:f    r61.0<1;1,0>:f    r61.4<1;1,0>:f
(W)     sel (4|M0)    (ge)f0.0   r70.0<1>:f    r62.0<1;1,0>:f    r62.4<1;1,0>:f
(W)     sel (4|M0)    (ge)f0.0   r71.0<1>:f    r63.0<1;1,0>:f    r63.4<1;1,0>:f
(W)     sel (2|M0)    (ge)f0.0   r68.0<1>:f    r68.0<1;1,0>:f    r68.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r69.0<1>:f    r69.0<1;1,0>:f    r69.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r70.0<1>:f    r70.0<1;1,0>:f    r70.2<1;1,0>:f      {F@4}
(W)     sel (2|M0)    (ge)f0.0   r71.0<1>:f    r71.0<1;1,0>:f    r71.2<1;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r67.4<1>:f    r68.0<0;1,0>:f    r68.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r67.5<1>:f    r69.0<0;1,0>:f    r69.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r67.6<1>:f    r70.0<0;1,0>:f    r70.1<0;1,0>:f      {F@4}
(W)     sel (1|M0)    (ge)f0.0   r67.7<1>:f    r71.0<0;1,0>:f    r71.1<0;1,0>:f      {F@4}
(W)     mov (16|M0)              r14.0<1>:f    -inf:f
(W)     mov (16|M0)              r16.0<1>:ud   0x0:ud
(W)     mov (1|M0)               a0.3<1>:uw    0x200:uw
(W)     mov (1|M0)               a0.4<1>:uw    0x1C0:uw
(W)     mov (1|M0)               r26.0<1>:ud   0x0:ud
// One round a slot: g = the largest M.
LROUND:
(W)     sel (8|M0)    (ge)f0.0   r20.0<1>:f    r64.0<1;1,0>:f    r65.0<1;1,0>:f      {A@1}
(W)     sel (8|M0)    (ge)f0.0   r21.0<1>:f    r66.0<1;1,0>:f    r67.0<1;1,0>:f
(W)     sel (8|M0)    (ge)f0.0   r20.0<1>:f    r20.0<1;1,0>:f    r21.0<1;1,0>:f      {F@1}
(W)     sel (4|M0)    (ge)f0.0   r20.0<1>:f    r20.0<1;1,0>:f    r20.4<1;1,0>:f      {F@1}
(W)     sel (2|M0)    (ge)f0.0   r20.0<1>:f    r20.0<1;1,0>:f    r20.2<1;1,0>:f      {F@1}
(W)     sel (1|M0)    (ge)f0.0   r22.0<1>:f    r20.0<0;1,0>:f    r20.1<0;1,0>:f      {F@1}
// j = the first register whose max is g.
(W)     cmp (16|M0)   (eq)f0.0   null<1>:f     r64.0<1;1,0>:f    r22.0<0;1,0>:f      {F@1}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:f     r66.0<1;1,0>:f    r22.0<0;1,0>:f
(W)     mov (1|M0)               r23.0<1>:uw   f0.0<0;1,0>:uw                        {A@1}
(W)     mov (1|M0)               r23.1<1>:uw   f0.1<0;1,0>:uw                        {A@1}
(W)     fbl (1|M0)               r23.1<1>:ud   r23.0<0;1,0>:ud                       {I@1}
(W)     shl (1|M0)               r23.2<1>:ud   r23.1<0;1,0>:ud   5:w                 {I@1}
(W)     add (1|M0)               a0.0<1>:uw    r23.4<0;1,0>:uw   0x400:uw            {I@1}
// Its first lane holding g: l. index = 8j + l.
(W)     cmp (8|M0)    (eq)f1.0   null<1>:f     r[a0.0,0]<1;1,0>:f   r22.0<0;1,0>:f   {A@1}
(W)     mov (1|M0)               r23.3<1>:ud   f1.0<0;1,0>:uw                        {A@1}
(W)     fbl (1|M0)               r23.4<1>:ud   r23.3<0;1,0>:ud                       {I@1}
(W)     shl (1|M0)               r23.5<1>:ud   r23.1<0;1,0>:ud   3:w
(W)     add (1|M0)               r23.5<1>:ud   r23.5<0;1,0>:ud   r23.4<0;1,0>:ud     {I@1}
// value[index] = -inf, then M[j] again.
(W)     shl (1|M0)               r23.6<1>:ud   r23.5<0;1,0>:ud   2:w                 {I@1}
(W)     add (1|M0)               a0.1<1>:uw    r23.12<0;1,0>:uw  0x400:uw            {I@1}
(W)     mov (1|M0)               r[a0.1,0]<1>:f -inf:f                               {A@1}
(W)     mov (8|M0)               r24.0<1>:f    r[a0.0,0]<1;1,0>:f                    {A@1}
(W)     sel (4|M0)    (ge)f0.0   r25.0<1>:f    r24.0<1;1,0>:f    r24.4<1;1,0>:f      {A@1}
(W)     sel (2|M0)    (ge)f0.0   r25.0<1>:f    r25.0<1;1,0>:f    r25.2<1;1,0>:f      {F@1}
(W)     sel (1|M0)    (ge)f0.0   r25.0<1>:f    r25.0<0;1,0>:f    r25.1<0;1,0>:f      {F@1}
(W)     shl (1|M0)               r23.7<1>:ud   r23.1<0;1,0>:ud   2:w
(W)     add (1|M0)               a0.2<1>:uw    r23.14<0;1,0>:uw  0x800:uw            {I@1}
(W)     mov (1|M0)               r[a0.2,0]<1>:f r25.0<0;1,0>:f                       {A@1}
// Slot k: index and value; no logit left (g = -inf) gives index 0xFFFFFFFF.
(W)     cmp (1|M0)    (eq)f1.0   null<1>:f     r22.0<0;1,0>:f    -inf:f
(W&f1.0) mov (1|M0)              r23.5<1>:ud   0xFFFFFFFF:ud                         {A@1}
(W)     mov (1|M0)               r[a0.3,0]<1>:ud r23.5<0;1,0>:ud                     {A@1}
(W)     mov (1|M0)               r[a0.4,0]<1>:f  r22.0<0;1,0>:f                      {A@1}
(W)     add (1|M0)               a0.3<1>:uw    a0.3<0;1,0>:uw    4:uw                {A@1}
(W)     add (1|M0)               a0.4<1>:uw    a0.4<0;1,0>:uw    4:uw                {A@1}
(W)     add (1|M0)               r26.0<1>:ud   r26.0<0;1,0>:ud   1:w
(W)     cmp (1|M0)    (lt)f1.1   null<1>:ud    r26.0<0;1,0>:ud   r1.5<0;1,0>:ud      {I@1}
(W&f1.1) jmpi                                  LROUND
// The weights: exp(v - v0) as the compiler computes it, 16 at once; lanes past used add 0 to the total.
(W)     add (16|M0)              r28.0<1>:f    r14.0<1;1,0>:f    -r14.0<0;1,0>:f     {A@1}
(W)     mov (16|M0)              r36.0<1>:f    0xBF317200:f
(W)     mov (16|M0)              r42.0<1>:f    0xB5BFBE8E:f
(W)     mul (16|M0)              r30.0<1>:f    r28.0<1;1,0>:f    1.442695e+00:f      {F@3}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:f     r28.0<1;1,0>:f    -105.0:f
(W)     cmp (16|M0)   (gt)f0.1   null<1>:f     r28.0<1;1,0>:f    105.0:f
(W)     rndz (16|M0)             r34.0<1>:f    r30.0<1;1,0>:f                        {F@3}
(W)     math.exp (16|M0)         r38.0<1>:f    r34.0<1;1,0>:f                        {@1,$5}
(W)     mad (16|M0)              r40.0<1>:f    r28.0<1;0>:f      r36.0<1;0>:f      r34.0<1>:f   {A@1}
(W)     mad (16|M0)              r40.0<1>:f    r40.0<1;0>:f      r42.0<1;0>:f      r34.0<1>:f   {F@1}
(W)     mul (16|M0)              r44.0<1>:f    r40.0<1;1,0>:f    1.442695e+00:f      {F@1}
(W)     math.exp (16|M0)         r46.0<1>:f    r44.0<1;1,0>:f                        {@1,$6}
        sync.nop                             null                             {$6.dst}
(W)     mul (16|M0)              r48.0<1>:f    r38.0<1;1,0>:f    r46.0<1;1,0>:f      {$5.dst}
(W&~f0.0) sel (16|M0)            r48.0<1>:f    r48.0<1;1,0>:f    0.0:f               {F@1}
(W&~f0.1) sel (16|M0)            r48.0<1>:f    r48.0<1;1,0>:f    inf:f               {F@1}
(W)     mov (8|M0)               r9.0<1>:w     0x76543210:v
(W)     add (8|M0)               r9.8<1>:w     r9.0<1;1,0>:w     8:w                 {I@1}
(W)     mov (16|M0)              r10.0<1>:d    r9.0<1;1,0>:uw                        {I@1}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   r1.5<0;1,0>:ud      {I@1}
(W&~f1.0) mov (16|M0)            r48.0<1>:f    0.0:f                                 {F@1}
// total = w0 + w1 + ... + w15 in rank order.
(W)     add (1|M0)               r50.0<1>:f    r48.0<0;1,0>:f    r48.1<0;1,0>:f      {F@1}
(W)     add (1|M0)               r50.0<1>:f    r50.0<0;1,0>:f    r48.2<0;1,0>:f      {F@1}
(W)     add (1|M0)               r50.0<1>:f    r50.0<0;1,0>:f    r48.3<0;1,0>:f      {F@1}
(W)     add (1|M0)               r50.0<1>:f    r50.0<0;1,0>:f    r48.4<0;1,0>:f      {F@1}
(W)     add (1|M0)               r50.0<1>:f    r50.0<0;1,0>:f    r48.5<0;1,0>:f      {F@1}
(W)     add (1|M0)               r50.0<1>:f    r50.0<0;1,0>:f    r48.6<0;1,0>:f      {F@1}
(W)     add (1|M0)               r50.0<1>:f    r50.0<0;1,0>:f    r48.7<0;1,0>:f      {F@1}
(W)     add (1|M0)               r50.0<1>:f    r50.0<0;1,0>:f    r49.0<0;1,0>:f      {F@1}
(W)     add (1|M0)               r50.0<1>:f    r50.0<0;1,0>:f    r49.1<0;1,0>:f      {F@1}
(W)     add (1|M0)               r50.0<1>:f    r50.0<0;1,0>:f    r49.2<0;1,0>:f      {F@1}
(W)     add (1|M0)               r50.0<1>:f    r50.0<0;1,0>:f    r49.3<0;1,0>:f      {F@1}
(W)     add (1|M0)               r50.0<1>:f    r50.0<0;1,0>:f    r49.4<0;1,0>:f      {F@1}
(W)     add (1|M0)               r50.0<1>:f    r50.0<0;1,0>:f    r49.5<0;1,0>:f      {F@1}
(W)     add (1|M0)               r50.0<1>:f    r50.0<0;1,0>:f    r49.6<0;1,0>:f      {F@1}
(W)     add (1|M0)               r50.0<1>:f    r50.0<0;1,0>:f    r49.7<0;1,0>:f      {F@1}
// The compiler's w / total.
(W)     and (1|M0)    (eq)f1.0   r50.5<1>:d    r50.0<0;1,0>:d    2139095040:d        {A@1}
(W)     mov (1|M0)               r50.1<1>:f    0x4F800000:f
(W&f1.0) sel (1|M0)              r50.1<1>:f    r50.1<0;1,0>:f    1.0:f               {F@1}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r50.5<0;1,0>:ud   0x64000000:ud       {A@1}
(W&~f1.0) sel (1|M0)             r50.4<1>:f    r50.1<0;1,0>:f    0x2F800000:f        {F@1}
(W)     mul (1|M0)               r50.1<1>:f    r50.0<0;1,0>:f    r50.4<0;1,0>:f      {F@1}
(W)     math.inv (1|M0)          r50.1<1>:f    r50.1<0;1,0>:f                        {@1,$7}
(W)     mul (16|M0)              acc0.0<1>:f   r50.1<0;1,0>:f    r48.0<1;1,0>:f      {$7.dst}
(W)     and (1|M0)               r50.1<1>:d    r50.0<0;1,0>:d    8388607:d           {A@1}
(W)     mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r50.4<0;1,0>:f
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r50.1<0;1,0>:d    0:w                 {I@1}
(W&~f0.1) cmp (16|M0) (eq)f0.1   null<1>:d     r50.5<0;1,0>:d    0:w
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw
(W&f0.0) cmp (16|M0)  (eq)f0.0   null<1>:f     r48.0<1;1,0>:f    r50.0<0;1,0>:f      {A@1}
(W&~f0.0) sel (16|M0)            r52.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {A@1}
// Lanes below used store the index and the weight: routes[k] and routes[used + k].
(W)     shl (16|M0)              r54.0<1>:ud   r10.0<1;1,0>:ud   2:w                 {I@1}
(W)     shl (1|M0)               r50.6<1>:ud   r1.5<0;1,0>:ud    2:w
(W)     addc (8|M0)              r56.0<1>:ud   r4.0<0;1,0>:ud    r54.0<1;1,0>:ud     {AccWrEn,I@2}
(W)     mov (8|M0)               r57.0<1>:ud   acc0.0<1;1,0>:ud                      {I@1}
(W)     addc (8|M0)              r58.0<1>:ud   r4.0<0;1,0>:ud    r55.0<1;1,0>:ud     {AccWrEn}
(W)     mov (8|M0)               r59.0<1>:ud   acc0.0<1;1,0>:ud                      {I@1}
(W)     add (8|M0)               r57.0<1>:ud   r57.0<1;1,0>:ud   r4.1<0;1,0>:ud      {I@3}
(W)     add (8|M0)               r59.0<1>:ud   r59.0<1;1,0>:ud   r4.1<0;1,0>:ud      {I@2}
(W)     mov (8|M0)               r60.0<2>:ud   r56.0<1;1,0>:ud                       {I@2}
(W)     mov (8|M0)               r60.1<2>:ud   r57.0<1;1,0>:ud                       {I@2}
(W)     mov (8|M0)               r62.0<2>:ud   r58.0<1;1,0>:ud
(W)     mov (8|M0)               r62.1<2>:ud   r59.0<1;1,0>:ud                       {I@3}
(W)     addc (1|M0)              r5.0<1>:ud    r4.0<0;1,0>:ud    r50.6<0;1,0>:ud     {AccWrEn,A@1}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                      {I@1}
(W)     add (1|M0)               r5.1<1>:ud    r8.0<0;1,0>:ud    r4.1<0;1,0>:ud      {I@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   r1.5<0;1,0>:ud
(f1.1)  send.ugm (16|M0)         null     r60     r16:2   0x0            0x08000584           {A@1,$8} // store.ugm.d32.a64
(W)     addc (8|M0)              r64.0<1>:ud   r5.0<0;1,0>:ud    r54.0<1;1,0>:ud     {AccWrEn,I@1}
(W)     mov (8|M0)               r65.0<1>:ud   acc0.0<1;1,0>:ud                      {I@1}
(W)     addc (8|M0)              r66.0<1>:ud   r5.0<0;1,0>:ud    r55.0<1;1,0>:ud     {AccWrEn}
(W)     mov (8|M0)               r67.0<1>:ud   acc0.0<1;1,0>:ud                      {I@1}
(W)     add (8|M0)               r65.0<1>:ud   r65.0<1;1,0>:ud   r5.1<0;1,0>:ud      {I@3}
(W)     add (8|M0)               r67.0<1>:ud   r67.0<1;1,0>:ud   r5.1<0;1,0>:ud      {I@2}
(W)     mov (8|M0)               r68.0<2>:ud   r64.0<1;1,0>:ud                       {I@2}
(W)     mov (8|M0)               r68.1<2>:ud   r65.0<1;1,0>:ud                       {I@2}
(W)     mov (8|M0)               r70.0<2>:ud   r66.0<1;1,0>:ud
(W)     mov (8|M0)               r70.1<2>:ud   r67.0<1;1,0>:ud                       {I@3}
(f1.1)  send.ugm (16|M0)         null     r68     r52:2   0x0            0x08000584           {A@1,$9} // store.ugm.d32.a64
LEND:
(W)     mov (8|M0)               r127.0<1>:ud  r0.0<1;1,0>:ud                        {A@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1}
L1:
(W)     mov (16|M0)              null<1>:ud    0x324B7CCF:ud
(W)     mov (16|M0)              null<1>:ud    0xF73F8A53:ud
(W)     mov (16|M0)              null<1>:ud    0x0:ud
(W)     mov (16|M0)              null<1>:ud    0x1:ud
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
