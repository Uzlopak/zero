// mtp_gate: granit's draft-length rule for Qwen4's MTP chain (source of truth; bootstrapped from ../mtp_gate.cl;
// see src/qwen4/speculation/qwen4_ze_draft_gate.hpp and src/qwen4/speculation/qwen4_draft_rule.hpp). SIMD8, workgroup of 128 (16 subgroups); one
// kernel for two passes chosen by the uniform argument `mode`:
// - mode 0 partial: workgroup g sums exp(v - peak) over rows g * 1024 .. min(g * 1024 + 1024, n), v = exact[row],
//   or screen[row] where the exact logit is -inf (not rescored); peak = exact[best[0]] (0 when best[0] < 0).
//   Lane 0 stores the workgroup's total to partials[g].
// - mode 1 decide (one workgroup): the lanes sum partials[0 .. tiles); lane 0 resets kept and stopped at draft 0
//   and, unless the chain has stopped, stores p = 1 / total as probability[draft], multiplies the rates of
//   probability[0 .. draft] (rate[bin(p)], 0 for NaN) and sets kept = draft + 1 when best[0] >= 0 and the
//   product reaches the threshold, else stopped = 1. After a second barrier lanes 0..63 write their launch slot's
//   three dwords of `arguments` (16-byte stride): the slot's grids when not stopped, else zero.
// Both passes reduce the lanes' sums eight lanes at a time, then the 16 subgroup totals through SLM in subgroup
// order. state = {kept, stopped, threshold, unused, probability[4], rate[8]} as dwords; SLM: totals[16] at 0,
// stopped at 0x40. Stateless 64-bit addressing.
// Registers: arguments screen r4.0-1, exact r4.2-3, best r4.4-5, partials r4.6-7, state r5.0-1, arguments
// r5.2-3, grids r5.4-5, draft r5.6, n r5.7, mode r6.0; r37 thread payload (r37.1 group id, r37.8:ub subgroup);
// r39 lane (local id); f0.0 mode == 0 throughout; group r38.0; per-lane sum r40.
// mode 1 partials: tiles r38.1, partials r38.2-3, t r41 (next r42).
// mode 0: pick r43.0, peak r44, first r38.4, end r38.5, exact r38.6-7, screen r43.1-2, row r45 (byte offset:
//   low r46, high r48), v r47.
// Reduction: subgroup sum r49, total r50 (lane 0).
// Decide (lane 0): state r43.3-4, &state[1] r52, i r43.5, chance r43.6, p_i r51, rate word 8 + bin r43.28:b,
//   rate r53. Arguments: third grid dword r54.
L0:
// Prologue block reads: local ids, then the arguments. Dispatch delivers argument bytes 0-31 in r1; r4 keeps them.
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// send: per-thread payload (local ids x, y) into r1-r2.
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
// send: per-thread payload (local id z) into r3.
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: cross-thread payload, argument bytes 32-95 (state, arguments, grids, draft, n, mode), into r5-r6.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r37.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
// f0.0 = (mode == 0), uniform; mode 0 jumps to its tile sum at L704.
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r6.0<0;1,0>:d     0:w               {A@1}
(W)     mov (1|M0)               r38.0<1>:d    r37.1<0;1,0>:d                   {I@3}
        mov (8|M0)               r39.0<1>:d    r1.0<1;1,0>:uw                   {$0.dst}
(f0.0)  goto (8|M0)                          L688                  L688                
// mode 1: sum = partials[t] over t = lane, lane + 128, ... < tiles = (n + 1023) / 1024; lanes without a tile keep
// 0 and wait at L1400.
L368:
(W)     add (1|M0)               r2.0<1>:d     r5.7<0;1,0>:d     1023:w               {Compacted}
(W)     shr (1|M0)               r38.1<1>:ud   r2.0<0;1,0>:ud    10:w               {I@1}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r38.1<0;1,0>:ud   r39.0<1;1,0>:ud  {I@1}
(f0.1)  goto (8|M0)                          L448                  L448                
L424:
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L448                  L1400                
L448:
        join (8|M0)                          L688                                
L464:
(W)     mov (1|M0)               r38.2<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r38.3<1>:d    r4.7<0;1,0>:d                   
        mov (8|M0)               r41.0<1>:f    r39.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
L512:
        shl (8|M0)               r2.0<1>:d     r41.0<1;1,0>:d    2:w               {Compacted,F@2}
        shr (8|M0)               r8.0<1>:ud    r41.0<1;1,0>:ud   30:w              
        addc (8|M0)              r9.0<1>:ud    r2.0<1;1,0>:ud    r38.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (8|M0)               r42.0<1>:d    r41.0<1;1,0>:d    128:w               {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r42.0<1;1,0>:ud   r38.1<0;1,0>:ud  {I@2}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r38.3<0>:ud      {I@2}
        mov (8|M0)               r15.0<2>:d    r9.0<1;1,0>:d                   
// send: partials[t] (one float per lane) into r17.
        send.ugm (8|M0)          r17      r15     null:0  0x0            0x04100580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,F@1}
(~f1.1) goto (8|M0)                          L688                  L1400                
L656:
        mov (8|M0)               r41.0<1>:d    r42.0<1;1,0>:d                  
(W)     jmpi                                 L512                                
L688:
        join (8|M0)                          L1400                                
// mode 0: pick = best[0]; peak = exact[pick], or 0 when pick < 0.
L704:
(W)     mov (2|M0)               r2.0<1>:ud    r4.4<1;1,0>:ud                  
(W)     shl (1|M0)               r38.4<1>:d    r38.0<0;1,0>:d    10:w               {Compacted}
// send: best[0] (one dword) into r43.
(W)     send.ugm (1|M0)          r43      r2      null:0  0x0            0x02108580           {A@2,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f1.0   null<1>:d     r43.0<0;1,0>:d    0:w               {$4.dst}
(~f1.0) goto (8|M0)                          L800                  L800                
L776:
(W)     mov (1|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L800                  L904                
L800:
        join (8|M0)                          L904                                
L816:
(W)     shl (1|M0)               r2.0<1>:d     r43.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r8.0<1>:ud    r43.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r9.0<1>:ud    r2.0<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r4.3<0>:ud       {I@1}
// send: exact[pick] into r44.
(W)     send.ugm (1|M0)          r44      r12     null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
L904:
        join (8|M0)                          L1400                                
// first = group * 1024, end = min(first + 1024, n), row = first + lane; lanes without a row keep 0 and wait at L1400.
L920:
(W)     add (1|M0)               r2.0<1>:d     r38.4<0;1,0>:d    1024:w               {Compacted}
        add (8|M0)               r45.0<1>:d    r38.4<0;1,0>:d    r39.0<1;1,0>:d   {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r38.5<1>:ud   r2.0<0;1,0>:ud    r5.7<0;1,0>:ud   {I@2}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r45.0<1;1,0>:ud   r38.5<0;1,0>:ud  {I@1}
(f0.1)  goto (8|M0)                          L1008                  L1008                
L984:
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1008                  L1400                
L1008:
        join (8|M0)                          L1400                                
L1024:
(W)     mov (1|M0)               r38.6<1>:d    r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r38.7<1>:d    r4.3<0;1,0>:d                   
(W)     mov (1|M0)               r43.1<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r43.2<1>:d    r4.1<0;1,0>:d                   
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
// Row loop, stride 128: v = exact[row]; where v == -inf, v = screen[row]; sum += exp2((v - peak) * log2(e)).
L1096:
        shl (8|M0)               r46.0<1>:d    r45.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r48.0<1>:ud   r45.0<1;1,0>:ud   30:w              
        addc (8|M0)              r2.0<1>:ud    r46.0<1;1,0>:ud   r38.6<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r9.1<2>:ud    r8.0<1;0>:ud      r48.0<1;0>:ud     r38.7<0>:ud      {I@1}
        mov (8|M0)               r9.0<2>:d     r2.0<1;1,0>:d                   
// send: exact[row] (one float per lane) into r47.
        send.ugm (8|M0)          r47      r9      null:0  0x0            0x04100580           {A@1,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (eq)f1.1   null<1>:f     r47.0<1;1,0>:f    -inf:f               {$6.dst}
(~f1.1) goto (8|M0)                          L1280                  L1280                
L1216:
        addc (8|M0)              r2.0<1>:ud    r46.0<1;1,0>:ud   r43.1<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r9.1<2>:ud    r8.0<1;0>:ud      r48.0<1;0>:ud     r43.2<0>:ud      {I@1}
        mov (8|M0)               r9.0<2>:d     r2.0<1;1,0>:d                   
// send: screen[row] into r47, for the lanes whose exact logit is -inf.
        send.ugm (8|M0)          r47      r9      null:0  0x0            0x04100580           {A@1,$7} // wr:2+0, rd:1; load.ugm.d32.a64
L1280:
        join (8|M0)                          L1400                                
L1296:
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               acc0.0<1>:f   r47.0<1;1,0>:f    -r44.0<0;1,0>:f  {Compacted,$5.dst}
        add (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    128:w               {Compacted}
        mul (8|M0)               r2.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r45.0<1;1,0>:ud   r38.5<0;1,0>:ud  {I@1}
        sync.nop                             null                             {Compacted,F@1}
// math.exp is exp2 (native_exp2).
        math.exp (8|M0)          r3.0<1>:f     r2.0<1;1,0>:f                    {$1}
        add (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
(f1.0)  goto.b (8|M0)                        L1400                  L1096                
L1400:
        join (8|M0)                          L1416                                
// Both modes: the subgroup's sum (lanes 0-3 plus 4-7, then pairs) into r49 (sub_group_reduce_add); the
// subgroup's lane 0 stores it to totals[subgroup].
L1416:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:f     r40.0<1;1,0>:f                   {Compacted,A@1}
        mov (8|M0)               r9.0<1>:w     0x76543210:v                               {$7.src}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r9.0<1;1,0>:w     0:w               {I@2}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r8.1<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r49.0<1>:f    r8.0<0;1,0>:f     r8.1<0;1,0>:f    {Compacted,F@1}
(~f0.1) goto (8|M0)                          L1592                  L1592                
L1560:
(W)     shl (1|M0)               r2.0<1>:d     r37.8<0;1,0>:ub   2:w              
// send: SLM store of r49 to totals[subgroup] (byte 4 * subgroup).
(W)     send.slm (1|M0)          null     r2      r49:1   0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1592:
        join (8|M0)                          L1608                                
L1608:
        sync.nop                             null                             {Compacted,$8.src}
// send: SLM fence (group scope) before the barrier.
(W)     send.slm (1|M0)          r2       r37     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r37.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$9.dst}
// send: signal the workgroup barrier (gateway); sync.bar waits for all 16 subgroups.
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// Only the workgroup's lane 0 (local id 0) goes on: total = totals[0] + ... + totals[15], in order.
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f1.1) goto (8|M0)                          L3680                  L3680                
L1736:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw                             
(W)     mov (1|M0)               r11.0<1>:ud   0x20:uw                             
        sync.nop                             null                             {Compacted,$10.src}
// send: SLM load of totals[0..7] into r3.
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32x8t.a32
// send: SLM load of totals[8..15] into r13.
(W)     send.slm (1|M0)          r13      r11     null:0  0x0            0x0210C500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r6.1<1>:f     r3.0<0;1,0>:f     0.0:f               {Compacted,$11.dst}
(W)     add (1|M0)               r7.0<1>:f     r6.1<0;1,0>:f     r3.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r3.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r9.0<1>:f     r8.0<0;1,0>:f     r3.3<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     r3.4<0;1,0>:f    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$5.src}
(W)     add (1|M0)               r12.0<1>:f    r10.0<0;1,0>:f    r3.5<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r3.6<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r15.0<1>:f    r14.0<0;1,0>:f    r3.7<0;1,0>:f    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     add (1|M0)               r16.0<1>:f    r15.0<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r17.0<1>:f    r16.0<0;1,0>:f    r13.1<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r18.0<1>:f    r17.0<0;1,0>:f    r13.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r19.0<1>:f    r18.0<0;1,0>:f    r13.3<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r20.0<1>:f    r19.0<0;1,0>:f    r13.4<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r21.0<1>:f    r20.0<0;1,0>:f    r13.5<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r22.0<1>:f    r21.0<0;1,0>:f    r13.6<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r50.0<1>:f    r22.0<0;1,0>:f    r13.7<0;1,0>:f   {Compacted,F@1}
// mode 0 stores its total at L4664.
(f0.0)  goto (8|M0)                          L3680                  L4648                
// mode 1 decide, lane 0: draft == 0 resets kept and stopped (L2136); otherwise a stopped chain (state[1] != 0)
// skips the decision (to L3576).
L1976:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.6<0;1,0>:d     0:w              
(f1.0)  goto (8|M0)                          L2120                  L2120                
L2008:
(W)     addc (1|M0)              r2.0<1>:ud    r5.0<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r52.0<2>:f    r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r52.1<2>:ud   r3.0<0;1,0>:ud    r5.1<0;1,0>:ud   {I@1}
// send: state[1] (stopped) into r7.
(W)     send.ugm (1|M0)          r7       r52     null:0  0x0            0x02108580           {A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r7.0<0;1,0>:d     0:w               {$13.dst}
(~f0.1) goto (8|M0)                          L2120                  L3560                
L2104:
        goto (8|M0)                          L2120                  L2224                
L2120:
        join (8|M0)                          L2224                                
L2136:
(W)     addc (1|M0)              r2.0<1>:ud    r5.0<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     mov (2|M0)               r7.0<1>:d     0:w                              
(W)     mov (2|M0)               r8.0<1>:f     r5.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// send: state[0..1] = 0, 0 (kept, stopped), one two-dword store.
(W)     send.ugm (1|M0)          null     r8      r7:1    0x0            0x02009584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x2t.a64
(W)     mov (1|M0)               r52.0<2>:f    r2.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r52.1<2>:ud   r3.0<0;1,0>:ud    r5.1<0;1,0>:ud   {I@1}
L2224:
        join (8|M0)                          L3560                                
// p = 1 / total (math.inv), stored as probability[draft] = state[4 + draft]; chance = 1, i = 0.
L2240:
(W)     add (1|M0)               r3.0<1>:d     r5.6<0;1,0>:d     4:w               {Compacted}
(W)     mov (1|M0)               r43.3<1>:d    r5.0<0;1,0>:d                   
(W)     shl (1|M0)               r6.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r2.0<1>:f     r50.0<0;1,0>:f                   {$15}
(W)     addc (1|M0)              r9.0<1>:ud    r6.1<0;1,0>:ud    r43.3<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r43.4<1>:d    r5.1<0;1,0>:d                   
(W)     shr (1|M0)               r8.0<1>:ud    r3.0<0;1,0>:ud    30:w               {$14.src}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@4}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r43.4<0>:ud      {I@1}
(W)     mov (1|M0)               r43.5<1>:d    0:w                              
// send: store p to state[4 + draft].
(W)     send.ugm (1|M0)          null     r12     r2:1    0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(W)     mov (1|M0)               r43.6<1>:f    1.0:f                               {Compacted}
// Loop i = 0 .. draft: p_i = state[4 + i]; rate = 0 for NaN, else state[8 + bin(p_i)], the bins split at 0.3,
// 0.5, 0.7, 0.8, 0.9, 0.95, 0.99 (r43.28:b = 8 + bin); chance *= rate.
L2416:
        sync.nop                             null                             {Compacted,$15.src}
(W)     add (1|M0)               r2.0<1>:d     r43.5<0;1,0>:d    4:w               {Compacted,I@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r9.0<1>:ud    r3.0<0;1,0>:ud    r43.3<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r43.4<0>:ud      {I@1}
// send: probability[i] = state[4 + i] into r51.
(W)     send.ugm (1|M0)          r51      r12     null:0  0x0            0x02108580           {A@1,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (ne)f1.1   null<1>:f     r51.0<0;1,0>:f    r51.0<0;1,0>:f   {$0.dst}
(~f1.1) goto (8|M0)                          L2576                  L2576                
L2552:
(W)     mov (1|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L2576                  L3192                
L2576:
        join (8|M0)                          L3192                                
L2592:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:f     r51.0<0;1,0>:f    0.3:f              
(~f1.0) goto (8|M0)                          L2656                  L2656                
L2624:
(W)     mov (1|M0)               r43.28<2>:b   8:w                              
        goto (8|M0)                          L2656                  L3072                
L2656:
        join (8|M0)                          L3072                                
L2672:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:f     r51.0<0;1,0>:f    0.5:f              
(~f0.1) goto (8|M0)                          L2736                  L2736                
L2704:
(W)     mov (1|M0)               r43.28<2>:b   9:w                              
        goto (8|M0)                          L2736                  L3072                
L2736:
        join (8|M0)                          L3072                                
L2752:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:f     r51.0<0;1,0>:f    0.7:f               {I@7}
(~f1.1) goto (8|M0)                          L2816                  L2816                
L2784:
(W)     mov (1|M0)               r43.28<2>:b   10:w                              
        goto (8|M0)                          L2816                  L3072                
L2816:
        join (8|M0)                          L3072                                
L2832:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:f     r51.0<0;1,0>:f    0.8:f              
(~f1.0) goto (8|M0)                          L2896                  L2896                
L2864:
(W)     mov (1|M0)               r43.28<2>:b   11:w                              
        goto (8|M0)                          L2896                  L3072                
L2896:
        join (8|M0)                          L3072                                
L2912:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:f     r51.0<0;1,0>:f    0.9:f              
(~f0.1) goto (8|M0)                          L2976                  L2976                
L2944:
(W)     mov (1|M0)               r43.28<2>:b   12:w                              
        goto (8|M0)                          L2976                  L3072                
L2976:
        join (8|M0)                          L3072                                
L2992:
(W)     cmp (1|M0)    (lt)f1.0   null<1>:f     r51.0<0;1,0>:f    0.99:f               {I@7}
(W)     mov (1|M0)               r2.0<1>:w     14:w                              
(W)     cmp (1|M0)    (lt)f1.1   null<1>:f     r51.0<0;1,0>:f    0.95:f              
(W&f1.0) sel (1|M0)              r3.0<2>:b     r2.0<0;1,0>:w     15:w               {I@1}
(W&~f1.1) sel (1|M0)             r43.28<2>:b   r3.0<0;1,0>:b     13:w               {I@1}
L3072:
        join (8|M0)                          L3192                                
L3088:
(W)     mov (1|M0)               r2.0<1>:d     r43.28<0;1,0>:ub                 {I@2}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r9.0<1>:ud    r3.0<0;1,0>:ud    r43.3<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r43.4<0>:ud      {I@1}
// send: rate[bin] = state[8 + bin] into r53.
(W)     send.ugm (1|M0)          r53      r12     null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
L3192:
        join (8|M0)                          L3272                                
L3208:
(W)     add (1|M0)               r43.5<1>:d    r43.5<0;1,0>:d    1:w              
(W)     mul (1|M0)               r43.6<1>:f    r43.6<0;1,0>:f    r53.0<0;1,0>:f   {$1.dst}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r43.5<0;1,0>:ud   r5.6<0;1,0>:ud   {I@1}
(~f1.0) goto.b (8|M0)                        L3272                  L2416                
L3272:
        join (8|M0)                          L3560                                
// The draft stays when best[0] >= 0 and chance >= threshold: kept = draft + 1 (L3528); else stopped = 1 (L3464).
L3288:
(W)     mov (2|M0)               r2.0<1>:ud    r4.4<1;1,0>:ud                  
// send: best[0] into r3.
(W)     send.ugm (1|M0)          r3       r2      null:0  0x0            0x02108580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (gt)f0.1   null<1>:d     r3.0<0;1,0>:d     -1:w               {$2.dst}
(~f0.1) goto (8|M0)                          L3448                  L3448                
L3352:
(W)     addc (1|M0)              r2.0<1>:ud    r43.3<0;1,0>:ud   0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r3.0<0;1,0>:ud    r43.4<0;1,0>:ud  {I@1}
// send: threshold = state[2] into r9.
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (ge)f1.1   null<1>:f     r43.6<0;1,0>:f    r9.0<0;1,0>:f    {$3.dst}
(f1.1)  goto (8|M0)                          L3448                  L3512                
L3448:
        join (8|M0)                          L3512                                
L3464:
(W)     mov (1|M0)               r2.0<1>:d     1:w                              
// send: state[1] = 1 (stopped).
(W)     send.ugm (1|M0)          null     r52     r2:1    0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
        goto (8|M0)                          L3512                  L3560                
L3512:
        join (8|M0)                          L3560                                
L3528:
(W)     add (1|M0)               r2.0<1>:d     r5.6<0;1,0>:d     1:w               {Compacted,$4.src}
(W)     mov (2|M0)               r3.0<1>:f     r5.0<1;1,0>:f                    {Compacted}
// send: state[0] = draft + 1 (kept).
(W)     send.ugm (1|M0)          null     r3      r2:1    0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L3560:
        join (8|M0)                          L3680                                
// Every decision, stopped or not: the workgroup's stopped = state[1], through SLM after a fence.
L3576:
        sync.allrd                           ($4,$6)                
// send: state[1] into r2.
(W)     send.ugm (1|M0)          r2       r52     null:0  0x0            0x02108580           {$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r3.0<1>:ud    0x40:uw                             
// send: SLM store of stopped at 0x40.
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$14.src}
// send: SLM fence (group scope).
(W)     send.slm (1|M0)          r7       r37     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r7.0<1;1,0>:ud                   {$8.dst}
L3680:
        join (8|M0)                          L4648                                
// mode 0: every lane but 0 ends here (lane 0 stores at L4664); mode 1 takes the second barrier.
L3696:
(f0.0)  goto (8|M0)                          L4648                  L4792                
L3712:
        sync.allrd                           ($4,$6,$7)                
// send: SLM fence before the barrier.
(W)     send.slm (1|M0)          r2       r37     null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$10.src}
(W)     mov (2|M0)               r3.10<1>:ub   r37.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$9.dst}
// send: signal the workgroup barrier; sync.bar waits.
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// Lanes 0..63, one launch slot each (16-byte stride): a stopped chain writes zeros (L3920), otherwise the slot's
// grids (L4088); both store the third dword at L4512.
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw             
(~f1.0) goto (8|M0)                          L4648                  L4792                
L3848:
(W)     mov (1|M0)               r2.0<1>:ud    0x40:uw                             
        sync.nop                             null                             {Compacted,$11.src}
// send: SLM load of stopped into r3.
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r3.0<0;1,0>:d     0:w               {$12.dst}
(f0.1)  goto (8|M0)                          L4072                  L4072                
L3920:
        shl (8|M0)               r2.0<1>:d     r39.0<1;1,0>:d    4:w               {Compacted}
(W)     mov (2|M0)               r10.0<1>:d    0:w                              
        addc (8|M0)              r3.0<1>:ud    r5.2<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r11.0<1>:f    r10.0<0;1,0>:f                   {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$14.src}
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r12.0<1>:d    r10.1<0;1,0>:d                   {$5.src}
        add (8|M0)               r8.1<2>:ud    r7.0<1;1,0>:ud    r5.3<0;1,0>:ud   {I@2}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r54.0<1>:d    0:w                              
// send: arguments[4 * lane + 0 .. 1] = 0, 0 (two dwords per lane); r54 = 0 for the third.
        send.ugm (8|M0)          null     r8      r11:2   0x0            0x04001584           {A@1,$13} // wr:2+2, rd:0; store.ugm.d32x2.a64
        goto (8|M0)                          L4072                  L4496                
L4072:
        join (8|M0)                          L4496                                
L4088:
        shl (8|M0)               r2.0<1>:d     r39.0<1;1,0>:d    4:w               {Compacted}
        addc (8|M0)              r3.0<1>:ud    r5.4<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$14.src}
(W)     addc (1|M0)              r8.0<1>:ud    r5.4<0;1,0>:ud    0x4:ud              {AccWrEn,$13.src}
        add (8|M0)               r14.1<2>:ud   r7.0<1;1,0>:ud    r5.5<0;1,0>:ud   {I@2}
        mov (8|M0)               r14.0<2>:d    r3.0<1;1,0>:d                   
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// send: grids[4 * lane] (one dword per lane) into r18.
        send.ugm (8|M0)          r18      r14     null:0  0x0            0x04100580           {A@2,$15} // wr:2+0, rd:1; load.ugm.d32.a64
        addc (8|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted}
(W)     add (1|M0)               r26.0<1>:ud   r9.0<0;1,0>:ud    r5.5<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        addc (8|M0)              r12.0<1>:ud   r5.2<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,$5.src}
        add (8|M0)               r29.1<2>:ud   r11.0<1;1,0>:ud   r26.0<0;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r29.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M0)               r16.1<2>:ud   r13.0<1;1,0>:ud   r5.3<0;1,0>:ud   {I@2}
        mov (8|M0)               r16.0<2>:d    r12.0<1;1,0>:d                  
(W)     addc (1|M0)              r19.0<1>:ud   r5.4<0;1,0>:ud    0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r21.0<1>:ud   r19.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r34.0<1>:ud   r20.0<0;1,0>:ud   r5.5<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r23.0<1>:ud   r5.2<0;1,0>:ud    0x4:ud              {AccWrEn}
        add (8|M0)               r35.1<2>:ud   r22.0<1;1,0>:ud   r34.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r24.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r25.0<1>:ud   r23.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r27.0<1>:ud   r24.0<0;1,0>:ud   r5.3<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r35.0<2>:d    r21.0<1;1,0>:d                  
        add (8|M0)               r31.1<2>:ud   r28.0<1;1,0>:ud   r27.0<0;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r31.0<2>:d    r25.0<1;1,0>:d                  
// send: arguments[4 * lane] = r18.
        send.ugm (8|M0)          null     r16     r18:1   0x0            0x04000584           {$15} // wr:2+1, rd:0; store.ugm.d32.a64
// send: grids[4 * lane + 1] into r33.
        send.ugm (8|M0)          r33      r29     null:0  0x0            0x04100580           {$0} // wr:2+0, rd:1; load.ugm.d32.a64
// send: arguments[4 * lane + 1] = r33.
        send.ugm (8|M0)          null     r31     r33:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
// send: grids[4 * lane + 2] into r54.
        send.ugm (8|M0)          r54      r35     null:0  0x0            0x04100580           {$2} // wr:2+0, rd:1; load.ugm.d32.a64
L4496:
        join (8|M0)                          L4648                                
L4512:
        shl (8|M0)               r2.0<1>:d     r39.0<1;1,0>:d    4:w               {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r5.2<0;1,0>:ud    0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$14.src}
        sync.nop                             null                             {Compacted,$13.src}
        addc (8|M0)              r9.0<1>:ud    r3.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:ud    r5.3<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$5)                
        add (8|M0)               r11.1<2>:ud   r10.0<1;1,0>:ud   r8.0<0;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r11.0<2>:d    r9.0<1;1,0>:d                   
// send: arguments[4 * lane + 2] = r54.
        send.ugm (8|M0)          null     r11     r54:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
        goto (8|M0)                          L4648                  L4792                
L4648:
        join (8|M0)                          L4792                                
// mode 0, lane 0: partials[group] = total.
L4664:
        sync.allrd                           ($6,$7)                
(W)     shl (1|M0)               r2.0<1>:d     r38.0<0;1,0>:d    2:w               {Compacted,$4.src}
        sync.nop                             null                             {Compacted,$13.src}
(W)     shr (1|M0)               r8.0<1>:ud    r38.0<0;1,0>:ud   30:w               {$14.src}
(W)     addc (1|M0)              r9.0<1>:ud    r2.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$2,$5)                
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r8.0<0;0>:ud      r4.7<0>:ud       {I@1}
// send: store total (r50) to partials[group].
(W)     send.ugm (1|M0)          null     r12     r50:1   0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4792:
        join (8|M0)                          L4808                                
L4808:
(W)     mov (8|M0)               r127.0<1>:f   r37.0<1;1,0>:f                   {Compacted}
// send: end of thread (gateway, EOT).
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Padding after the kernel; never executed.
L4832:
(W)     mov (16|M0)              null<1>:ud    0xD319E8A7:ud                             
(W)     mov (16|M0)              null<1>:ud    0x510E32B5:ud                             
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
        illegal                
