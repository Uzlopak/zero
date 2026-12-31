// ngram_draft(history, out, params = {length, n, limit}): the draft tokens that followed the last earlier occurrence of
// the last n tokens. One group of 128; lane id = thread * 8 + lane. Source of truth.
// Search: lane id checks the positions q = p + 1 = n + id + 128k, clamped to length - 1, so that all threads run the
// same number of rounds (a clamped lane repeats one position, which changes nothing). best (r15) is the largest q that
// matched. Verify (lanes whose last token matched): j = 1 .. n - 1.
// Every loop copies what arrived aside and sends for the next round's at once, so a load is under way for a whole round.
// r1 args (history r1.0-1, out r1.2-3, params r1.4-5), r31: length-1, rounds, n-1, j.
L0:
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud
(W)     and (1|M0)               r3.0<1>:ud    r0.2<0;1,0>:ud    0xFF:ud
(W)     shl (1|M0)               r3.1<1>:ud    r3.0<0;1,0>:ud    3:w               {I@1}
(W)     mov (8|M0)               r4.0<1>:uw    0x76543210:uv
(W)     add (8|M0)               r4.0<1>:uw    r4.0<1;1,0>:uw    r3.2<0;1,0>:uw    {I@1}
(W)     mov (8|M0)               r5.0<1>:ud    r4.0<1;1,0>:uw                      {I@1}
// params: r6.0 = length, r6.1 = n, r6.2 = limit.
(W)     mov (2|M0)               r10.0<1>:ud   r1.4<1;1,0>:ud
(W)     send.ugm (1|M0)          r6       r10     null:0  0x0            0x0210A580           {A@1,$0} // load.ugm.d32x3t.a64
// SLM 0x10000000: the best q; 0x10000004: 64 - matched length. Thread 0 zeroes both.
(W)     mov (8|M0)               r44.0<1>:ud   0x10000000:ud
(W)     mov (8|M0)               r45.0<1>:ud   0x0:ud
(W)     cmp (8|M0)    (eq)f0.0   null<1>:ud    r3.0<0;1,0>:ud    0x0:ud            {I@3}
(f0.0)  send.slm (1|M0)          null     r44     r45:1   0x0            0x02009504           {A@1,$1} // store.slm.d32x2t.a32
(W)     send.slm (1|M0)          r8       r2      null:0  0x0            0x0210001F           {$2} // fence.slm.none.group
(W)     mov (1|M0)               r9.2<1>:ud    0x0:ud
(W)     mov (2|M0)               r9.10<1>:ub   r2.11<0;1,0>:ub
(W)     mov (8|M0)               null<1>:ud    r8.0<1;1,0>:ud                      {$2.dst}
(W)     send.gtwy (1|M0)         null     r9      null:0  0x0            0x02000004           {A@2,$2} // signal barrier
(W)     sync.bar                             null
        mov (8|M0)               r15.0<1>:ud   0x0:ud
(W)     add (1|M0)               r31.0<1>:ud   r6.0<0;1,0>:ud    -1:w              {$0.dst}
(W)     add (1|M0)               r31.2<1>:ud   r6.1<0;1,0>:ud    -1:w
// Nothing to search unless n >= 1 and length > n.
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r6.0<0;1,0>:ud    r6.1<0;1,0>:ud    {I@1}
(W&f0.1) cmp (8|M0)   (ne)f0.1   null<1>:ud    r6.1<0;1,0>:ud    0x0:ud            {I@1}
(W&~f0.1) jmpi                               L_EMPTY
// The address of K0 = history[length - 1] (r11), and in between rounds (r31.1) = (length - n + 127) / 128.
(W)     shl (1|M0)               r7.2<1>:ud    r31.0<0;1,0>:ud   2:w
(W)     add (1|M0)               r31.1<1>:ud   r6.0<0;1,0>:ud    -r6.1<0;1,0>:ud
(W)     addc (1|M0)              r7.0<1>:ud    r7.2<0;1,0>:ud    r1.0<0;1,0>:ud    {AccWrEn,I@2}
(W)     add (1|M0)               r31.1<1>:ud   r31.1<0;1,0>:ud   127:w             {I@2}
(W)     mov (1|M0)               r55.0<1>:ud   acc0.0<0;1,0>:ud                    {I@2}
(W)     shr (1|M0)               r31.1<1>:ud   r31.1<0;1,0>:ud   7:w               {I@2}
(W)     add (1|M0)               r7.1<1>:ud    r55.0<0;1,0>:ud   r1.1<0;1,0>:ud    {I@2}
(W)     send.ugm (1|M0)          r11      r7      null:0  0x0            0x02108580           {A@1,$3} // load.ugm.d32x1t.a64
// The first round: q = n + id (r12), clamped (r14); its tokens history[q - 1] into r20. Then the second's address.
        add (8|M0)               r12.0<1>:ud   r5.0<1;1,0>:ud    r6.1<0;1,0>:ud
        sel (8|M0)    (lt)f0.0   r14.0<1>:ud   r12.0<1;1,0>:ud   r31.0<0;1,0>:ud   {I@1}
        add (8|M0)               r18.0<1>:ud   r14.0<1;1,0>:ud   -1:w              {I@1}
        shl (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   2:w               {I@1}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r1.0<0;1,0>:ud    {AccWrEn,I@1}
        mov (8|M0)               r16.0<2>:ud   r19.0<1;1,0>:ud                     {I@1}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                    {I@2}
        add (8|M0)               r16.1<2>:ud   r18.0<1;1,0>:ud   r1.1<0;1,0>:ud    {I@1}
        send.ugm (8|M0)          r20      r16     null:0  0x0            0x04180580           {A@1,$4} // load.ugm.d32.a64.ca.ca
        add (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   128:w
        sel (8|M0)    (lt)f0.0   r25.0<1>:ud   r12.0<1;1,0>:ud   r31.0<0;1,0>:ud   {I@1}
        add (8|M0)               r18.0<1>:ud   r25.0<1;1,0>:ud   -1:w              {I@1}
        shl (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   2:w               {I@1}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r1.0<0;1,0>:ud    {AccWrEn,I@1}
        sync.nop                             null                             {$4.src}
        mov (8|M0)               r16.0<2>:ud   r19.0<1;1,0>:ud                     {I@1}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                    {I@2}
        add (8|M0)               r16.1<2>:ud   r18.0<1;1,0>:ud   r1.1<0;1,0>:ud    {I@1}
        sync.nop                             null                             {$3.dst}
L_ROUND:
// This round: q (r13), tokens history[q - 1] (r24). Send for the next round's, work out the one after's address.
        mov (8|M0)               r24.0<1>:ud   r20.0<1;1,0>:ud                     {$4.dst}
        send.ugm (8|M0)          r20      r16     null:0  0x0            0x04180580           {A@1,$4} // load.ugm.d32.a64
        mov (8|M0)               r13.0<1>:ud   r14.0<1;1,0>:ud
        mov (8|M0)               r14.0<1>:ud   r25.0<1;1,0>:ud                     {I@1}
        add (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   128:w
        sel (8|M0)    (lt)f0.0   r25.0<1>:ud   r12.0<1;1,0>:ud   r31.0<0;1,0>:ud   {I@1}
        add (8|M0)               r18.0<1>:ud   r25.0<1;1,0>:ud   -1:w              {I@1}
        shl (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   2:w               {I@1}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r1.0<0;1,0>:ud    {AccWrEn,I@1}
        sync.nop                             null                             {$4.src}
        mov (8|M0)               r16.0<2>:ud   r19.0<1;1,0>:ud                     {I@1}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                    {I@2}
        add (8|M0)               r16.1<2>:ud   r18.0<1;1,0>:ud   r1.1<0;1,0>:ud    {I@1}
(W)     mov (1|M0)               r31.3<1>:ud   0x1:ud
        cmp (8|M0)    (eq)f0.0   null<1>:ud    r24.0<1;1,0>:ud   r11.0<0;1,0>:ud   {I@7}
(~f0.0) goto (8|M0)                          L_SKIP                L_SKIP
(W)     cmp (8|M0)    (eq)f1.0   null<1>:ud    r6.1<0;1,0>:ud    0x1:ud
(f1.0)  goto (8|M0)                          L_FOUND               L_FOUND
// j = 1: history[q - 2] into r40 ($6), history[length - 2] into r42 ($7); addresses r46 and r48.
        add (8|M0)               r18.0<1>:ud   r13.0<1;1,0>:ud   -2:w
        shl (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   2:w               {I@1}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r1.0<0;1,0>:ud    {AccWrEn,I@1}
        mov (8|M0)               r46.0<2>:ud   r19.0<1;1,0>:ud                     {I@1}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                    {I@2}
        add (8|M0)               r46.1<2>:ud   r18.0<1;1,0>:ud   r1.1<0;1,0>:ud    {I@1}
        send.ugm (8|M0)          r40      r46     null:0  0x0            0x04180580           {A@1,$6} // load.ugm.d32.a64
(W)     add (1|M0)               r54.0<1>:ud   r31.0<0;1,0>:ud   -1:w
(W)     shl (1|M0)               r54.0<1>:ud   r54.0<0;1,0>:ud   2:w               {I@1}
(W)     addc (1|M0)              r57.0<1>:ud   r54.0<0;1,0>:ud   r1.0<0;1,0>:ud    {AccWrEn,I@1}
(W)     mov (1|M0)               r55.0<1>:ud   acc0.0<0;1,0>:ud                    {I@1}
(W)     mov (8|M0)               r48.0<2>:ud   r57.0<0;1,0>:ud                     {I@2}
(W)     add (1|M0)               r55.0<1>:ud   r55.0<0;1,0>:ud   r1.1<0;1,0>:ud    {I@2}
(W)     mov (8|M0)               r48.1<2>:ud   r55.0<0;1,0>:ud                     {I@1}
        send.ugm (8|M0)          r42      r48     null:0  0x0            0x04180580           {A@1,$7} // load.ugm.d32.a64
// The addresses for j = 2, clamped to the buffer's start (the load may be for one past the last j).
        add (8|M0)               r18.0<1>:d    r13.0<1;1,0>:d    -3:w
(W)     add (1|M0)               r54.0<1>:d    r31.0<0;1,0>:d    -2:w
        sel (8|M0)    (ge)f1.0   r18.0<1>:d    r18.0<1;1,0>:d    0:w               {I@2}
(W)     sel (1|M0)    (ge)f1.0   r54.0<1>:d    r54.0<0;1,0>:d    0:w               {I@2}
        shl (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   2:w               {I@2}
(W)     shl (1|M0)               r54.0<1>:ud   r54.0<0;1,0>:ud   2:w               {I@2}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r1.0<0;1,0>:ud    {AccWrEn,I@2}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                    {I@1}
(W)     addc (1|M0)              r57.0<1>:ud   r54.0<0;1,0>:ud   r1.0<0;1,0>:ud    {AccWrEn,I@3}
        sync.nop                             null                             {$6.src}
        mov (8|M0)               r46.0<2>:ud   r19.0<1;1,0>:ud                     {I@3}
        add (8|M0)               r46.1<2>:ud   r18.0<1;1,0>:ud   r1.1<0;1,0>:ud    {I@3}
(W)     mov (1|M0)               r55.0<1>:ud   acc0.0<0;1,0>:ud                    {I@3}
        sync.nop                             null                             {$7.src}
(W)     mov (8|M0)               r48.0<2>:ud   r57.0<0;1,0>:ud                     {I@4}
(W)     add (1|M0)               r55.0<1>:ud   r55.0<0;1,0>:ud   r1.1<0;1,0>:ud    {I@2}
(W)     mov (8|M0)               r48.1<2>:ud   r55.0<0;1,0>:ud                     {I@1}
L_VERIFY:
// Compare j (r41, r43), send for j + 1, work out the addresses for j + 2.
        mov (8|M0)               r41.0<1>:ud   r40.0<1;1,0>:ud                     {$6.dst}
        mov (8|M0)               r43.0<1>:ud   r42.0<1;1,0>:ud                     {$7.dst}
        send.ugm (8|M0)          r40      r46     null:0  0x0            0x04180580           {A@1,$6} // load.ugm.d32.a64
        send.ugm (8|M0)          r42      r48     null:0  0x0            0x04180580           {A@1,$7} // load.ugm.d32.a64
// The two addresses, and in between: go on while a lane still matches and j + 1 < n.
        add3 (8|M0)              r18.0<1>:d    r13.0<1;0>:d      -r31.3<0;0>:d     -3:w              {I@7}
(W)     add3 (1|M0)              r54.0<1>:d    r31.0<0;0>:d      -r31.3<0;0>:d     -2:w
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:ud    r41.0<1;1,0>:ud   r43.0<1;1,0>:ud   {I@3}
(W)     add (1|M0)               r31.3<1>:ud   r31.3<0;1,0>:ud   1:w
        sel (8|M0)    (ge)f1.0   r18.0<1>:d    r18.0<1;1,0>:d    0:w               {I@4}
(W)     sel (1|M0)    (ge)f1.0   r54.0<1>:d    r54.0<0;1,0>:d    0:w               {I@4}
(W)     mov (1|M0)               r31.5<1>:uw   f0.0<0;1,0>:uw                      {I@4}
        shl (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   2:w               {I@3}
(W)     shl (1|M0)               r54.0<1>:ud   r54.0<0;1,0>:ud   2:w               {I@3}
(W)     and (8|M0)    (ne)f1.0   null<1>:uw    r31.5<0;1,0>:uw   0xFF:uw           {I@3}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r1.0<0;1,0>:ud    {AccWrEn,I@3}
(W&f1.0) cmp (8|M0)   (lt)f1.0   null<1>:ud    r31.3<0;1,0>:ud   r6.1<0;1,0>:ud    {I@2}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                    {I@2}
(W)     addc (1|M0)              r57.0<1>:ud   r54.0<0;1,0>:ud   r1.0<0;1,0>:ud    {AccWrEn,I@5}
        sync.nop                             null                             {$6.src}
        mov (8|M0)               r46.0<2>:ud   r19.0<1;1,0>:ud                     {I@4}
        add (8|M0)               r46.1<2>:ud   r18.0<1;1,0>:ud   r1.1<0;1,0>:ud    {I@3}
(W)     mov (1|M0)               r55.0<1>:ud   acc0.0<0;1,0>:ud                    {I@3}
        sync.nop                             null                             {$7.src}
(W)     mov (8|M0)               r48.0<2>:ud   r57.0<0;1,0>:ud                     {I@4}
(W)     add (1|M0)               r55.0<1>:ud   r55.0<0;1,0>:ud   r1.1<0;1,0>:ud    {I@2}
(W)     mov (8|M0)               r48.1<2>:ud   r55.0<0;1,0>:ud                     {I@1}
(f1.0)  while (8|M0)                         L_VERIFY
L_FOUND:
        join (8|M0)                          L_SKIP
L_SKIP:
        join (8|M0)                          L_NOSEARCH
(f0.0)  mov (8|M0)               r15.0<1>:ud   r13.0<1;1,0>:ud                     {I@7}
(W)     add (1|M0)               r31.1<1>:ud   r31.1<0;1,0>:ud   -1:w
(W)     cmp (8|M0)    (ne)f1.1   null<1>:ud    r31.1<0;1,0>:ud   0x0:ud            {I@1}
(W&f1.1) jmpi                                L_ROUND
        sync.allwr                           null
L_NOSEARCH:
        join (8|M0)                          L_REDUCE
L_REDUCE:
// The lanes' best into one atomic a thread.
(W)     sel (4|M0)    (ge)f0.0   r32.0<1>:ud   r15.0<1;1,0>:ud   r15.4<1;1,0>:ud   {I@1}
(W)     sel (2|M0)    (ge)f0.0   r32.4<1>:ud   r32.0<1;1,0>:ud   r32.2<1;1,0>:ud   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r33.0<1>:ud   r32.4<0;1,0>:ud   r32.5<0;1,0>:ud   {I@1}
(W)     send.slm (1|M0)          null     r44     r33:1   0x0            0x02000511           {A@1,$8} // atomic_umax.slm.d32.a32
(W)     send.slm (1|M0)          r8       r2      null:0  0x0            0x0210001F           {$9} // fence.slm.none.group
(W)     mov (1|M0)               r9.2<1>:ud    0x0:ud
(W)     mov (2|M0)               r9.10<1>:ub   r2.11<0;1,0>:ub
(W)     mov (8|M0)               null<1>:ud    r8.0<1;1,0>:ud                      {$9.dst}
(W)     send.gtwy (1|M0)         null     r9      null:0  0x0            0x02000004           {A@2,$9} // signal barrier
(W)     sync.bar                             null
// The draft, the whole group: best = p + 1 (r34), count = min(limit, length - best) (r35).
(W)     send.slm (1|M0)          r34      r44     null:0  0x0            0x02108500           {A@1,$10} // load.slm.d32x1t.a32
(W)     mov (1|M0)               r35.0<1>:ud   0x0:ud
// No match: nothing left but {0, 0}, so the group ends here.
(W)     cmp (8|M0)    (ne)f0.1   null<1>:ud    r34.0<0;1,0>:ud   0x0:ud            {$10.dst}
(W&~f0.1) jmpi                               L_EMPTY
// A match that starts within the first 7 tokens (best <= 7, f1.1): thread 0's lanes j = 0 .. 7 include the first
// failing j, so its own max is the group's. No matched atomic, no second barrier.
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r34.0<0;1,0>:ud   0x8:ud
(W)     add (1|M0)               r35.1<1>:ud   r6.0<0;1,0>:ud    -r34.0<0;1,0>:ud
(W)     add (1|M0)               r35.2<1>:ud   r34.0<0;1,0>:ud   -1:w
(W)     sel (1|M0)    (lt)f0.0   r35.0<1>:ud   r6.2<0;1,0>:ud    r35.1<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r35.3<1>:ud   r35.2<0;1,0>:ud   63:uw             {I@2}
// Matched length: lane id takes j = id. It fails past p, or where history[p - j] differs from history[length - 1 - j];
// matched = the first failing j below 64, else 64: 64 - max(64 - j).
        sel (8|M0)    (lt)f0.0   r60.0<1>:ud   r5.0<1;1,0>:ud    r35.3<0;1,0>:ud   {I@1}
        add (8|M0)               r18.0<1>:d    -r60.0<1;1,0>:d   r35.2<0;1,0>:d    {I@1}
        shl (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   2:w               {I@1}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r1.0<0;1,0>:ud    {AccWrEn,I@1}
        mov (8|M0)               r62.0<2>:ud   r19.0<1;1,0>:ud                     {I@1}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                    {I@2}
        add (8|M0)               r62.1<2>:ud   r18.0<1;1,0>:ud   r1.1<0;1,0>:ud    {I@1}
        send.ugm (8|M0)          r61      r62     null:0  0x0            0x04180580           {A@1,$11} // load.ugm.d32.a64
        add (8|M0)               r18.0<1>:d    -r60.0<1;1,0>:d   r31.0<0;1,0>:d
        shl (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   2:w               {I@1}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r1.0<0;1,0>:ud    {AccWrEn,I@1}
        mov (8|M0)               r64.0<2>:ud   r19.0<1;1,0>:ud                     {I@1}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                    {I@2}
        add (8|M0)               r64.1<2>:ud   r18.0<1;1,0>:ud   r1.1<0;1,0>:ud    {I@1}
        send.ugm (8|M0)          r66      r64     null:0  0x0            0x04180580           {A@1,$12} // load.ugm.d32.a64
        add (8|M0)               r67.0<1>:d    -r5.0<1;1,0>:d    64:w
        sel (8|M0)    (ge)f0.0   r67.0<1>:d    r67.0<1;1,0>:d    0:w               {I@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<1;1,0>:ud    r34.0<0;1,0>:ud
        sync.nop                             null                             {$11.dst}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:ud    r61.0<1;1,0>:ud   r66.0<1;1,0>:ud   {$12.dst}
(f0.0)  mov (8|M0)               r67.0<1>:d    0:w                                 {I@2}
(W)     sel (4|M0)    (ge)f0.0   r68.0<1>:d    r67.0<1;1,0>:d    r67.4<1;1,0>:d    {I@1}
(W)     sel (2|M0)    (ge)f0.0   r68.4<1>:d    r68.0<1;1,0>:d    r68.2<1;1,0>:d    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r69.0<1>:d    r68.4<0;1,0>:d    r68.5<0;1,0>:d    {I@1}
(W)     mov (8|M0)               r56.0<1>:ud   0x10000004:ud
(W&~f1.1) send.slm (1|M0)        null     r56     r69:1   0x0            0x02000511           {A@1,$13} // atomic_umax.slm.d32.a32
// The draft tokens: lane id takes i = id + 128k, clamped to count - 1 (a clamped lane writes the last one again).
// history[p + 1 + i] = history[best + i] goes to out[2 + i]. Only threads with a first lane below count take part:
// all lanes of the others are duplicates (and there is none to take part for count 0).
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r35.0<0;1,0>:ud
(~f0.1) goto (8|M0)                          L_NOCOPY              L_NOCOPY
(W)     add (1|M0)               r35.4<1>:ud   r35.0<0;1,0>:ud   -1:w
(W)     add (1|M0)               r35.5<1>:ud   r35.0<0;1,0>:ud   127:w
(W)     shr (1|M0)               r35.6<1>:ud   r35.5<0;1,0>:ud   7:w               {I@1}
        mov (8|M0)               r70.0<1>:ud   r5.0<1;1,0>:ud
        sel (8|M0)    (lt)f0.0   r71.0<1>:ud   r70.0<1;1,0>:ud   r35.4<0;1,0>:ud   {I@1}
        add (8|M0)               r18.0<1>:ud   r71.0<1;1,0>:ud   r34.0<0;1,0>:ud   {I@1}
        shl (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   2:w               {I@1}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r1.0<0;1,0>:ud    {AccWrEn,I@1}
        mov (8|M0)               r72.0<2>:ud   r19.0<1;1,0>:ud                     {I@1}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                    {I@2}
        add (8|M0)               r72.1<2>:ud   r18.0<1;1,0>:ud   r1.1<0;1,0>:ud    {I@1}
        send.ugm (8|M0)          r74      r72     null:0  0x0            0x04180580           {A@1,$5} // load.ugm.d32.a64
// The target of these tokens, and the source address of the next i.
        add (8|M0)               r18.0<1>:ud   r71.0<1;1,0>:ud   2:w
        add (8|M0)               r70.0<1>:ud   r70.0<1;1,0>:ud   128:w
        shl (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   2:w               {I@2}
        sel (8|M0)    (lt)f0.0   r71.0<1>:ud   r70.0<1;1,0>:ud   r35.4<0;1,0>:ud   {I@2}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r1.2<0;1,0>:ud    {AccWrEn,I@2}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                    {I@1}
        mov (8|M0)               r76.0<2>:ud   r19.0<1;1,0>:ud                     {I@2}
        add (8|M0)               r76.1<2>:ud   r18.0<1;1,0>:ud   r1.3<0;1,0>:ud    {I@2}
// At most 128 tokens (every call of zero): one round, so no next source and no load for it.
(W)     cmp (8|M0)    (eq)f1.0   null<1>:ud    r35.6<0;1,0>:ud   0x1:ud
(W&f1.0) jmpi                                L_LAST
        add (8|M0)               r18.0<1>:ud   r71.0<1;1,0>:ud   r34.0<0;1,0>:ud   {I@5}
        shl (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   2:w               {I@1}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r1.0<0;1,0>:ud    {AccWrEn,I@1}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                    {I@1}
        sync.nop                             null                             {$5.src}
        mov (8|M0)               r72.0<2>:ud   r19.0<1;1,0>:ud                     {I@2}
        add (8|M0)               r72.1<2>:ud   r18.0<1;1,0>:ud   r1.1<0;1,0>:ud    {I@2}
L_COPY:
// Store the tokens (r78) at r80, send for the next ones, work out their target and the source after.
        sync.nop                             null                             {$14.src}
        mov (8|M0)               r78.0<1>:ud   r74.0<1;1,0>:ud                     {$5.dst}
(W)     mov (16|M0)              r80.0<1>:ud   r76.0<1;1,0>:ud
        send.ugm (8|M0)          r74      r72     null:0  0x0            0x04180580           {A@1,$5} // load.ugm.d32.a64
        send.ugm (8|M0)          null     r80     r78:1   0x0            0x04040584           {A@1,$14} // store.ugm.d32.a64.uc.wb
        add (8|M0)               r18.0<1>:ud   r71.0<1;1,0>:ud   2:w
        add (8|M0)               r70.0<1>:ud   r70.0<1;1,0>:ud   128:w
        shl (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   2:w               {I@2}
        sel (8|M0)    (lt)f0.0   r71.0<1>:ud   r70.0<1;1,0>:ud   r35.4<0;1,0>:ud   {I@2}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r1.2<0;1,0>:ud    {AccWrEn,I@2}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                    {I@1}
        mov (8|M0)               r76.0<2>:ud   r19.0<1;1,0>:ud                     {I@2}
        add (8|M0)               r76.1<2>:ud   r18.0<1;1,0>:ud   r1.3<0;1,0>:ud    {I@2}
        add (8|M0)               r18.0<1>:ud   r71.0<1;1,0>:ud   r34.0<0;1,0>:ud   {I@5}
        shl (8|M0)               r18.0<1>:ud   r18.0<1;1,0>:ud   2:w               {I@1}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r1.0<0;1,0>:ud    {AccWrEn,I@1}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                    {I@1}
        sync.nop                             null                             {$5.src}
        mov (8|M0)               r72.0<2>:ud   r19.0<1;1,0>:ud                     {I@2}
        add (8|M0)               r72.1<2>:ud   r18.0<1;1,0>:ud   r1.1<0;1,0>:ud    {I@2}
(W)     add (1|M0)               r35.6<1>:ud   r35.6<0;1,0>:ud   -1:w
(W)     cmp (8|M0)    (ne)f1.0   null<1>:ud    r35.6<0;1,0>:ud   0x0:ud            {I@1}
(W&f1.0) jmpi                                L_COPY
(W)     jmpi                                 L_NOCOPY
// The one round: store what arrived.
L_LAST:
        mov (8|M0)               r78.0<1>:ud   r74.0<1;1,0>:ud                     {$5.dst}
(W)     mov (16|M0)              r80.0<1>:ud   r76.0<1;1,0>:ud                     {A@1}
        send.ugm (8|M0)          null     r80     r78:1   0x0            0x04040584           {A@1,$14} // store.ugm.d32.a64.uc.wb
L_NOCOPY:
        join (8|M0)                          L_NONE
L_NONE:
        join (8|M0)                          L_STORE
L_STORE:
(W)     mov (1|M0)               r36.0<1>:ud   r69.0<0;1,0>:ud
        sync.allwr                           null                                  {I@1}
(W&f1.1) jmpi                                L_WRITE
(W)     send.slm (1|M0)          r8       r2      null:0  0x0            0x0210001F           {$15} // fence.slm.none.group
(W)     mov (1|M0)               r9.2<1>:ud    0x0:ud
(W)     mov (2|M0)               r9.10<1>:ub   r2.11<0;1,0>:ub
(W)     mov (8|M0)               null<1>:ud    r8.0<1;1,0>:ud                      {$15.dst}
(W)     send.gtwy (1|M0)         null     r9      null:0  0x0            0x02000004           {A@2,$15} // signal barrier
(W)     sync.bar                             null
(W)     mov (8|M0)               r56.0<1>:ud   0x10000004:ud
(W)     send.slm (1|M0)          r36      r56     null:0  0x0            0x02108500           {A@1,$1} // load.slm.d32x1t.a32
// out = {count, matched}: thread 0 stores them.
L_WRITE:
(W)     mov (1|M0)               r37.0<1>:ud   r35.0<0;1,0>:ud
(W)     add (1|M0)               r37.1<1>:d    -r36.0<0;1,0>:d   64:w              {$1.dst}
(W)     mov (2|M0)               r38.0<1>:ud   r1.2<1;1,0>:ud
(W)     cmp (8|M0)    (eq)f0.0   null<1>:ud    r3.0<0;1,0>:ud    0x0:ud
(f0.0)  send.ugm (1|M0)          null     r38     r37:1   0x0            0x02009584           {A@1,$0} // store.ugm.d32x2t.a64
(W)     mov (8|M0)               r127.0<1>:ud  r2.0<1;1,0>:ud
        sync.allrd                           null
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // end of thread
// Nothing to search, or no match; the same for every thread: thread 0 stores {0, 0}, and all end here.
L_EMPTY:
(W)     mov (2|M0)               r37.0<1>:ud   0x0:ud
(W)     mov (2|M0)               r38.0<1>:ud   r1.2<1;1,0>:ud
(W)     cmp (8|M0)    (eq)f0.0   null<1>:ud    r3.0<0;1,0>:ud    0x0:ud
(f0.0)  send.ugm (1|M0)          null     r38     r37:1   0x0            0x02009584           {A@1,$0} // store.ugm.d32x2t.a64
(W)     mov (8|M0)               r127.0<1>:ud  r2.0<1;1,0>:ud
        sync.allrd                           null
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // end of thread
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
        illegal
