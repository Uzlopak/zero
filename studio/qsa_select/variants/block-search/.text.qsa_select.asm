// qsa_select: the cell list of each token of a run (source of truth; bootstrapped from ../qsa_select.cl; see
// src/reference/qsa.hpp qwen4_qsa_cells). Grid x = token; 128 work-items = 16 subgroups. A token that sees at most
// `blocks` blocks lists 0..position; otherwise an 8-bit most-significant-digit radix select (four passes) finds
// the key of the blocks-th largest score, and one pass in block order keeps every key above it and the first
// `remaining` equal to it, placed by one packed workgroup scan per 128 blocks; then the tail. Integer only, so the
// list equals the CPU's exactly. SIMD8, stateless 64-bit addressing, no scratch.
// SLM: histogram [2][256] at 0x0 (buffer b at b * 1024), found [2] at 0x800, sums [2][16] at 0x808 (chunk parity
// selects the 64-byte half). The compiler forms histogram addresses with bit 28 (0x10000000) set.
// Registers: arguments scores r4.0-1, cells r4.2-3, steps r4.4-5, blocks r4.6, stride r4.7, width r5.0; r16 thread
// payload (r16.1 group x = token, r16.8:ub subgroup); r18 local id (lane in the workgroup); position r17.0,
// visible r17.1, position + 1 r20.0; scores row r19.0 / r19.1, cells row r21.0 / r17.2 (lo / hi; r22 its
// address for lane 0). Radix: pass r21.4:d, buffer * 1024 r17.6, shift r17.5, mask r17.3, prefix r21.5,
// remaining r17.4, the flag lane < visible kept in r21.4:uw (bytes 8-9 of r21). Compaction: first r34.4, block
// r35, key r36, equal r34.5, taken r20.6, remaining r20.2, room r21.1, sums base r22.3, subgroup r20.3 (* 4
// r20.4), subgroup lane r39.
// Prologue: dispatch delivers argument bytes 0-31 in r1, kept in r4; then the payload reads.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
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
// send: cross-thread payload, argument bytes 32-63 (width), into r5.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r16.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// Token = group x: its step entry, scores row (token * stride) and cells row (token * width).
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r16.1<0;1,0>:d    2:w               {Compacted,A@1}
        mov (8|M0)               r18.0<1>:d    r1.0<1;1,0>:uw                  
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    30:w               {$1.dst}
(W)     addc (1|M0)              r6.0<1>:ud    r2.1<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r3.0<0;0>:ud      r4.5<0>:ud       {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r16.1<0;1,0>:d    r4.14<0;1,0>:uw 
// send: load steps[token * 4] (the position) into r17.0; visible = (position + 1) / 4.
(W)     send.ugm (1|M0)          r17      r8      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mach (1|M0)              r9.0<1>:d     r16.1<0;1,0>:d    r4.7<0;1,0>:d   
        sync.nop                             null                             {Compacted,$2.dst}
(W)     shl (1|M0)               r5.1<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r10.0<1>:ud   r9.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r19.0<1>:ud   r5.1<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r16.1<0;1,0>:d    r5.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r16.1<0;1,0>:d    r5.0<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r19.1<1>:ud   r2.0<0;0>:ud      r10.0<0;0>:ud     r4.1<0>:ud       {I@3}
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r21.0<1>:ud   r3.1<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r22.0<2>:f    r21.0<0;1,0>:f                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     add3 (1|M0)              r17.2<1>:ud   r7.0<0;0>:ud      r6.0<0;0>:ud      r4.3<0>:ud       {I@1}
(W)     mov (1|M0)               r22.1<2>:d    r17.2<0;1,0>:d                   {I@1}
(W)     add (1|M0)               r20.0<1>:d    r17.0<0;1,0>:d    1:w               {Compacted}
(W)     shr (1|M0)               r17.1<1>:ud   r20.0<0;1,0>:ud   2:w               {I@1}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.1<0;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
// visible > blocks: the token selects (L984). Otherwise every position: cells[1 + c] = c for c = lane, + 128
// <= position, and lane 0 writes the count position + 1.
(f1.1)  goto (8|M0)                          L984                  L984                
L688:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r17.0<0;1,0>:ud   r18.0<1;1,0>:ud 
(f1.0)  goto (8|M0)                          L896                  L896                
L720:
        mov (8|M0)               r23.0<1>:d    r18.0<1;1,0>:d                  
L736:
        add (8|M0)               r8.0<1>:d     r23.0<1;1,0>:d    1:w               {Compacted,I@1}
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r3.0<1>:ud    r21.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r17.2<0;0>:ud     r8.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
// send: store cells[1 + c] = c.
        send.ugm (8|M0)          null     r10     r23:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
        add (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    128:w               {Compacted,$4.src}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r23.0<1;1,0>:ud   r17.0<0;1,0>:ud  {I@1}
(~f0.1) goto.b (8|M0)                        L896                  L736                
L896:
        join (8|M0)                          L984                                
L912:
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f0.0) goto (8|M0)                          L984                  L6248                
L944:
        sync.nop                             null                             {Compacted,F@1}
// send: lane 0 stores cells[0] = position + 1.
(W)     send.ugm (1|M0)          null     r22     r20:1   0x0            0x02008584           {$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
        goto (8|M0)                          L984                  L6248                
L984:
        join (8|M0)                          L6248                                
// Selecting: clear histogram[0] (both halves of 256), then the workgroup barrier.
L1000:
        shl (8|M0)               r2.0<1>:d     r18.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r3.0<1>:d     0:w                              
        or (8|M0)                r26.0<1>:d    r2.0<1;1,0>:d     268435456:d               {I@2}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     268435968:d              
// send x2: SLM stores of histogram[0][lane] and histogram[0][lane + 128].
        send.slm (8|M0)          null     r26     r3:1    0x0            0x02000504           {A@2,$6} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r2      r3:1    0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
// send: SLM fence, then the workgroup barrier (signal, wait).
(W)     send.slm (1|M0)          r6       r16     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r7.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r7.10<1>:ub   r16.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r7      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// Count-loop bounds: the iterations b = lane, + 128 < visible, peeled into a remainder of trips % 4 (r24) and a
// loop unrolled four times. prefix = mask = 0, remaining = blocks, pass = 0.
        not (8|M0)               acc0.0<1>:d   r18.0<1;1,0>:d                  
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r17.1<0;1,0>:ud   r18.0<1;1,0>:ud 
        add (8|M0)               r8.0<1>:d     r17.1<0;1,0>:d    acc0.0<1;1,0>:d 
(W)     mov (2|M0)               r21.4<1>:d    0:w                              
        shr (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:ud    7:w               {I@2}
        and (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     384:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     1:w               {Compacted,I@2}
(W)     mov (1|M0)               r17.3<1>:d    0:w                              
(W)     mov (1|M0)               r17.4<1>:d    r4.6<0;1,0>:d                   
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r8.0<1;1,0>:ud    0x180:uw             
(W)     mov (1|M0)               r21.4<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r10.0<1;1,0>:d    384:w               {I@6}
        and (8|M0)               r24.0<1>:d    acc0.0<1;1,0>:d   3:w              
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w              
// Pass loop: buffer = pass & 1, shift = 24 - 8 pass. Clear histogram[buffer ^ 1] for the next pass (lane 0 last
// read it two passes back, before the previous pass's barriers).
L1376:
(W)     and (1|M0)               r2.0<1>:d     r21.4<0;1,0>:d    1:w               {Compacted,$7.src}
(W)     mov (1|M0)               f1.1<1>:uw    r21.4<0;1,0>:uw                  {I@5}
(W)     shl (1|M0)               r17.6<1>:d    r2.0<0;1,0>:d     10:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.1<1>:d     r21.4<0;1,0>:d    3:w              
(W)     xor (1|M0)               r5.1<1>:d     r17.6<0;1,0>:d    1024:w               {I@2}
        mov (8|M0)               r6.0<1>:d     0:w                              
        add (8|M0)               r3.0<1>:d     r26.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r7.0<1>:d     r26.0<1;0>:d      r5.1<0;0>:d       512:w               {$9.src}
// send x2: SLM stores of histogram[buffer ^ 1][lane] and [lane + 128].
        send.slm (8|M0)          null     r3      r6:1    0x0            0x02000504           {A@2,$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r7      r6:1    0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
(W)     add (1|M0)               r17.5<1>:d    -r2.1<0;1,0>:d    24:w              
(~f1.1) goto (8|M0)                          L3120                  L3120                
// Count: the key of scores[b] (NaN 0, else the bits without the sign); a key whose digits above `shift` match
// prefix increments histogram[buffer][(key >> shift) & 255]. First the remainder iterations (L1616).
L1544:
(W)     or (1|M0)                r19.2<1>:d    r17.6<0;1,0>:d    268435456:d              
(W)     mov (1|M0)               r17.7<1>:d    1020:w                              
(f1.0)  goto (8|M0)                          L2000                  L2000                
L1592:
        mov (8|M0)               r23.0<1>:f    r18.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r19.3<1>:d    0:w                              
L1616:
        sync.nop                             null                             {Compacted,$12.src}
        shl (8|M0)               r2.0<1>:d     r23.0<1;1,0>:d    2:w               {Compacted,F@1}
        shr (8|M0)               r8.0<1>:ud    r23.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$10.src}
        addc (8|M0)              r3.0<1>:ud    r19.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r19.1<0;0>:ud     r8.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
// send: load scores[b] into r9.
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@1,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f1.1   null<1>:f     r9.0<1;1,0>:f     r9.0<1;1,0>:f    {$13.dst}
        mov (8|M0)               r12.0<1>:f    (abs)r9.0<1;1,0>:f               {Compacted}
(~f1.1) sel (8|M0)               r25.0<1>:d    r12.0<1;1,0>:d    0:w               {F@1}
        and (8|M0)               r13.0<1>:d    r25.0<1;1,0>:d    r17.3<0;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r13.0<1;1,0>:d    r21.5<0;1,0>:d   {I@1}
(~f1.1) goto (8|M0)                          L1888                  L1888                
L1832:
        shr (8|M0)               r8.0<1>:ud    r25.0<1;1,0>:ud   r17.5<0;1,0>:d  
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r17.7<0;0>:ud     r19.2<0>:ud      {I@1} // s0&s1|s2
// send: SLM atomic increment of histogram[buffer][digit].
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$12} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L1888:
        join (8|M0)                          L1952                                
L1904:
(W)     add (1|M0)               r19.3<1>:d    r19.3<0;1,0>:d    1:w               {Compacted}
        add (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    128:w               {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r19.3<0;1,0>:d    r24.0<1;1,0>:d   {I@2}
(~f1.1) goto.b (8|M0)                        L1952                  L1616                
L1952:
        join (8|M0)                          L2000                                
L1968:
        mov (8|M0)               r27.0<1>:d    r23.0<1;1,0>:d                   {I@4}
        goto (8|M0)                          L2000                  L2032                
L2000:
        join (8|M0)                          L2032                                
L2016:
        mov (8|M0)               r27.0<1>:d    r18.0<1;1,0>:d                  
L2032:
        join (8|M0)                          L3120                                
L2048:
(f0.1)  goto (8|M0)                          L3120                  L3120                
// Then four iterations per trip (L2080), the same load, key and atomic increment each.
L2064:
        mov (8|M0)               r23.0<1>:d    r27.0<1;1,0>:d                   {I@3}
L2080:
        sync.allrd                           ($12,$14)                
        shl (8|M0)               r2.0<1>:d     r23.0<1;1,0>:d    2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r23.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$10.src}
        addc (8|M0)              r3.0<1>:ud    r19.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r19.1<0;0>:ud     r8.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
// send: load scores[b]; the atomic increment follows (send 196); likewise b + 128, + 256, + 384 below.
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@1,$15} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f1.1   null<1>:f     r9.0<1;1,0>:f     r9.0<1;1,0>:f    {$15.dst}
        mov (8|M0)               r12.0<1>:f    (abs)r9.0<1;1,0>:f               {Compacted}
(~f1.1) sel (8|M0)               r28.0<1>:d    r12.0<1;1,0>:d    0:w               {F@1}
        and (8|M0)               r13.0<1>:d    r28.0<1;1,0>:d    r17.3<0;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r13.0<1;1,0>:d    r21.5<0;1,0>:d   {I@1}
(~f1.1) goto (8|M0)                          L2360                  L2360                
L2304:
        shr (8|M0)               r8.0<1>:ud    r28.0<1;1,0>:ud   r17.5<0;1,0>:d  
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r17.7<0;0>:ud     r19.2<0>:ud      {I@1} // s0&s1|s2
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$0} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L2360:
        join (8|M0)                          L3120                                
L2376:
        asr (8|M0)               acc0.0<1>:d   r23.0<1;1,0>:d    31:w               {Compacted}
        shl (8|M0)               r2.0<1>:d     r23.0<1;1,0>:d    2:w               {Compacted,$0.src}
        shr (8|M0)               r3.0<1>:ud    r23.0<1;1,0>:ud   30:w              
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w              
        addc (8|M0)              r29.0<1>:ud   r19.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r30.0<1>:ud   acc0.0<1;0>:ud    r19.1<0;0>:ud     r8.0<1>:ud       {I@1}
        addc (8|M0)              r6.0<1>:ud    r29.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud    r30.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@1,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f1.1   null<1>:f     r9.0<1;1,0>:f     r9.0<1;1,0>:f    {$1.dst}
        mov (8|M0)               r12.0<1>:f    (abs)r9.0<1;1,0>:f               {Compacted}
(~f1.1) sel (8|M0)               r31.0<1>:d    r12.0<1;1,0>:d    0:w               {F@1}
        and (8|M0)               r13.0<1>:d    r31.0<1;1,0>:d    r17.3<0;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r13.0<1;1,0>:d    r21.5<0;1,0>:d   {I@1}
(~f1.1) goto (8|M0)                          L2648                  L2648                
L2592:
        shr (8|M0)               r8.0<1>:ud    r31.0<1;1,0>:ud   r17.5<0;1,0>:d  
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r17.7<0;0>:ud     r19.2<0>:ud      {I@1} // s0&s1|s2
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$2} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L2648:
        join (8|M0)                          L3120                                
L2664:
        addc (8|M0)              r2.0<1>:ud    r29.0<1;1,0>:ud   0x400:ud              {AccWrEn,Compacted,$2.src}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.1<2>:ud    r3.0<1;1,0>:ud    r30.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f1.1   null<1>:f     r8.0<1;1,0>:f     r8.0<1;1,0>:f    {$3.dst}
        mov (8|M0)               r9.0<1>:f     (abs)r8.0<1;1,0>:f               {Compacted}
(~f1.1) sel (8|M0)               r32.0<1>:d    r9.0<1;1,0>:d     0:w               {F@1}
        and (8|M0)               r10.0<1>:d    r32.0<1;1,0>:d    r17.3<0;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    r21.5<0;1,0>:d   {I@1}
(~f1.1) goto (8|M0)                          L2856                  L2856                
L2800:
        shr (8|M0)               r8.0<1>:ud    r32.0<1;1,0>:ud   r17.5<0;1,0>:d  
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r17.7<0;0>:ud     r19.2<0>:ud      {I@1} // s0&s1|s2
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$4} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L2856:
        join (8|M0)                          L3120                                
L2872:
        addc (8|M0)              r2.0<1>:ud    r29.0<1;1,0>:ud   0x600:ud              {AccWrEn,Compacted,$4.src}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.1<2>:ud    r3.0<1;1,0>:ud    r30.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r2.0<1;1,0>:d                   
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100580           {A@1,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f1.1   null<1>:f     r8.0<1;1,0>:f     r8.0<1;1,0>:f    {$7.dst}
        mov (8|M0)               r9.0<1>:f     (abs)r8.0<1;1,0>:f               {Compacted}
(~f1.1) sel (8|M0)               r33.0<1>:d    r9.0<1;1,0>:d     0:w               {F@1}
        and (8|M0)               r10.0<1>:d    r33.0<1;1,0>:d    r17.3<0;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    r21.5<0;1,0>:d   {I@1}
(~f1.1) goto (8|M0)                          L3064                  L3064                
L3008:
        shr (8|M0)               r8.0<1>:ud    r33.0<1;1,0>:ud   r17.5<0;1,0>:d  
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r17.7<0;0>:ud     r19.2<0>:ud      {I@1} // s0&s1|s2
        send.slm (8|M0)          null     r2      null:0  0x0            0x02000508           {A@1,$14} // wr:1+0, rd:0; atomic_iinc.slm.d32.a32
L3064:
        join (8|M0)                          L3120                                
L3080:
        add (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    512:w               {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r23.0<1;1,0>:ud   r17.1<0;1,0>:ud  {I@1}
(f1.1)  goto.b (8|M0)                        L3120                  L2080                
L3120:
        join (8|M0)                          L3880                                
// Barrier: the histogram is complete.
L3136:
        sync.allrd                           ($0,$2,$4,$12,$14)                
// send: SLM fence, then the workgroup barrier.
(W)     send.slm (1|M0)          r2       r16     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$10.src}
(W)     mov (2|M0)               r3.10<1>:ub   r16.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L3560                  L3560                
// Lane 0: found = {digit, remaining - above}, the highest digit whose bins from it up hold at least `remaining` keys.
L3256:
// Lane 0 searches alone, with every instruction (W). The 256 bins come in 8 messages of 32: group g (bins 32g..32g+31)
// in r(64+4g)..r(67+4g). The digit is the highest one whose bins from it up hold at least `remaining` keys; suffix
// sums find it without a loop: the group (8 sums), then the register of 8 bins (4 sums), then the lane.
(W)     or (1|M0)                r96.0<1>:ud   r17.6<0;1,0>:ud   268435456:ud
(W)     add (1|M0)               r97.0<1>:ud   r96.0<0;1,0>:ud   128:uw              {I@1}
(W)     add (1|M0)               r98.0<1>:ud   r96.0<0;1,0>:ud   256:uw
(W)     add (1|M0)               r99.0<1>:ud   r96.0<0;1,0>:ud   384:uw
(W)     add (1|M0)               r100.0<1>:ud  r96.0<0;1,0>:ud   512:uw
(W)     add (1|M0)               r101.0<1>:ud  r96.0<0;1,0>:ud   640:uw
(W)     add (1|M0)               r102.0<1>:ud  r96.0<0;1,0>:ud   768:uw
(W)     add (1|M0)               r103.0<1>:ud  r96.0<0;1,0>:ud   896:uw
(W)     send.slm (1|M0)          r64      r96     null:0  0x0            0x0240E500           {A@1,$0} // load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r68      r97     null:0  0x0            0x0240E500           {$1}
(W)     send.slm (1|M0)          r72      r98     null:0  0x0            0x0240E500           {$2}
(W)     send.slm (1|M0)          r76      r99     null:0  0x0            0x0240E500           {$3}
(W)     send.slm (1|M0)          r80      r100    null:0  0x0            0x0240E500           {$4}
(W)     send.slm (1|M0)          r84      r101    null:0  0x0            0x0240E500           {$5}
(W)     send.slm (1|M0)          r88      r102    null:0  0x0            0x0240E500           {$6}
(W)     send.slm (1|M0)          r92      r103    null:0  0x0            0x0240E500           {$7}
        sync.allwr                           ($0,$1,$2,$3,$4,$5,$6,$7)
// Pair sums: group g in r(104+2g) and r(105+2g).
(W)     add (8|M0)               r104.0<1>:d   r64.0<1;1,0>:d    r65.0<1;1,0>:d
(W)     add (8|M0)               r105.0<1>:d   r66.0<1;1,0>:d    r67.0<1;1,0>:d
(W)     add (8|M0)               r106.0<1>:d   r68.0<1;1,0>:d    r69.0<1;1,0>:d
(W)     add (8|M0)               r107.0<1>:d   r70.0<1;1,0>:d    r71.0<1;1,0>:d
(W)     add (8|M0)               r108.0<1>:d   r72.0<1;1,0>:d    r73.0<1;1,0>:d
(W)     add (8|M0)               r109.0<1>:d   r74.0<1;1,0>:d    r75.0<1;1,0>:d
(W)     add (8|M0)               r110.0<1>:d   r76.0<1;1,0>:d    r77.0<1;1,0>:d
(W)     add (8|M0)               r111.0<1>:d   r78.0<1;1,0>:d    r79.0<1;1,0>:d
(W)     add (8|M0)               r112.0<1>:d   r80.0<1;1,0>:d    r81.0<1;1,0>:d
(W)     add (8|M0)               r113.0<1>:d   r82.0<1;1,0>:d    r83.0<1;1,0>:d
(W)     add (8|M0)               r114.0<1>:d   r84.0<1;1,0>:d    r85.0<1;1,0>:d
(W)     add (8|M0)               r115.0<1>:d   r86.0<1;1,0>:d    r87.0<1;1,0>:d
(W)     add (8|M0)               r116.0<1>:d   r88.0<1;1,0>:d    r89.0<1;1,0>:d
(W)     add (8|M0)               r117.0<1>:d   r90.0<1;1,0>:d    r91.0<1;1,0>:d
(W)     add (8|M0)               r118.0<1>:d   r92.0<1;1,0>:d    r93.0<1;1,0>:d
(W)     add (8|M0)               r119.0<1>:d   r94.0<1;1,0>:d    r95.0<1;1,0>:d
(W)     add (8|M0)               r104.0<1>:d   r104.0<1;1,0>:d   r105.0<1;1,0>:d    {I@7}
(W)     add (8|M0)               r106.0<1>:d   r106.0<1;1,0>:d   r107.0<1;1,0>:d    {I@7}
(W)     add (8|M0)               r108.0<1>:d   r108.0<1;1,0>:d   r109.0<1;1,0>:d    {I@7}
(W)     add (8|M0)               r110.0<1>:d   r110.0<1;1,0>:d   r111.0<1;1,0>:d    {I@7}
(W)     add (8|M0)               r112.0<1>:d   r112.0<1;1,0>:d   r113.0<1;1,0>:d    {I@7}
(W)     add (8|M0)               r114.0<1>:d   r114.0<1;1,0>:d   r115.0<1;1,0>:d    {I@7}
(W)     add (8|M0)               r116.0<1>:d   r116.0<1;1,0>:d   r117.0<1;1,0>:d    {I@7}
(W)     add (8|M0)               r118.0<1>:d   r118.0<1;1,0>:d   r119.0<1;1,0>:d    {I@7}
// Lanes of each group register summed: G[g] in r120.g. The sums above are 8 instructions back, too far for a distance.
        sync.nop                             null                             {A@1}
(W)     add (4|M0)               r105.0<1>:d   r104.0<1;1,0>:d   r104.4<1;1,0>:d
(W)     add (4|M0)               r107.0<1>:d   r106.0<1;1,0>:d   r106.4<1;1,0>:d
(W)     add (4|M0)               r109.0<1>:d   r108.0<1;1,0>:d   r108.4<1;1,0>:d
(W)     add (4|M0)               r111.0<1>:d   r110.0<1;1,0>:d   r110.4<1;1,0>:d
(W)     add (4|M0)               r113.0<1>:d   r112.0<1;1,0>:d   r112.4<1;1,0>:d
(W)     add (4|M0)               r115.0<1>:d   r114.0<1;1,0>:d   r114.4<1;1,0>:d
(W)     add (4|M0)               r117.0<1>:d   r116.0<1;1,0>:d   r116.4<1;1,0>:d
(W)     add (4|M0)               r119.0<1>:d   r118.0<1;1,0>:d   r118.4<1;1,0>:d
(W)     add (2|M0)               r105.0<1>:d   r105.0<1;1,0>:d   r105.2<1;1,0>:d    {I@7}
(W)     add (2|M0)               r107.0<1>:d   r107.0<1;1,0>:d   r107.2<1;1,0>:d    {I@7}
(W)     add (2|M0)               r109.0<1>:d   r109.0<1;1,0>:d   r109.2<1;1,0>:d    {I@7}
(W)     add (2|M0)               r111.0<1>:d   r111.0<1;1,0>:d   r111.2<1;1,0>:d    {I@7}
(W)     add (2|M0)               r113.0<1>:d   r113.0<1;1,0>:d   r113.2<1;1,0>:d    {I@7}
(W)     add (2|M0)               r115.0<1>:d   r115.0<1;1,0>:d   r115.2<1;1,0>:d    {I@7}
(W)     add (2|M0)               r117.0<1>:d   r117.0<1;1,0>:d   r117.2<1;1,0>:d    {I@7}
(W)     add (2|M0)               r119.0<1>:d   r119.0<1;1,0>:d   r119.2<1;1,0>:d    {I@7}
(W)     add (1|M0)               r120.0<1>:d   r105.0<0;1,0>:d   r105.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r120.1<1>:d   r107.0<0;1,0>:d   r107.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r120.2<1>:d   r109.0<0;1,0>:d   r109.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r120.3<1>:d   r111.0<0;1,0>:d   r111.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r120.4<1>:d   r113.0<0;1,0>:d   r113.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r120.5<1>:d   r115.0<0;1,0>:d   r115.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r120.6<1>:d   r117.0<0;1,0>:d   r117.1<0;1,0>:d    {I@7}
(W)     add (1|M0)               r120.7<1>:d   r119.0<0;1,0>:d   r119.1<0;1,0>:d    {I@7}
// Suffix sums S[g] = G[g] + ... + G[7] into r122, with S[8] = 0 in r123.0.
(W)     add (4|M0)               r121.0<1>:d   r120.0<2;1,0>:d   r120.1<2;1,0>:d    {I@1}
(W)     add (1|M0)               r121.2<1>:d   r121.2<0;1,0>:d   r121.3<0;1,0>:d    {I@1}
(W)     add (1|M0)               r121.1<1>:d   r121.1<0;1,0>:d   r121.2<0;1,0>:d    {I@1}
(W)     add (1|M0)               r121.0<1>:d   r121.0<0;1,0>:d   r121.1<0;1,0>:d    {I@1}
(W)     mov (4|M0)               r122.0<2>:d   r121.0<1;1,0>:d                      {I@1}
(W)     add (4|M0)               r122.1<2>:d   r121.0<1;1,0>:d   -r120.0<2;1,0>:d   {I@2}
(W)     mov (8|M0)               r123.0<1>:d   0:w
(W)     mov (1|M0)               f1.1<1>:uw    0x0:uw
(W)     cmp (8|M0)    (ge)f1.1   null<1>:d     r122.0<1;1,0>:d   r17.4<0;1,0>:d     {I@3}
// c = the number of groups with S[g] >= remaining; group c - 1 holds the digit, A = S[c] keys lie above it.
(W)     cbit (1|M0)              r117.0<1>:ud  f1.1<0;1,0>:uw                        {A@1}
(W)     shl (1|M0)               r124.1<1>:ud  r117.0<0;1,0>:ud  2:w                {I@1}
(W)     add (1|M0)               a0.0<1>:uw    r124.2<0;1,0>:uw  3904:uw            {I@1}
(W)     shl (1|M0)               r124.3<1>:ud  r117.0<0;1,0>:ud  7:w
(W)     add (1|M0)               a0.1<1>:uw    r124.6<0;1,0>:uw  1920:uw            {I@1}
(W)     mov (1|M0)               r125.0<1>:d   r[a0.0,0]<0;1,0>:d                   {A@1}
// need = remaining - A keys of the group's 32 bins: its registers into r104..r107, their sums R[0..3].
(W)     add (1|M0)               r125.1<1>:d   r17.4<0;1,0>:d    -r125.0<0;1,0>:d   {I@1}
(W)     mov (8|M0)               r104.0<1>:d   r[a0.1,0]<1;1,0>:d                   {A@1}
(W)     mov (8|M0)               r105.0<1>:d   r[a0.1,32]<1;1,0>:d
(W)     mov (8|M0)               r106.0<1>:d   r[a0.1,64]<1;1,0>:d
(W)     mov (8|M0)               r107.0<1>:d   r[a0.1,96]<1;1,0>:d
(W)     add (4|M0)               r108.0<1>:d   r104.0<1;1,0>:d   r104.4<1;1,0>:d    {A@1}
(W)     add (4|M0)               r109.0<1>:d   r105.0<1;1,0>:d   r105.4<1;1,0>:d
(W)     add (4|M0)               r110.0<1>:d   r106.0<1;1,0>:d   r106.4<1;1,0>:d
(W)     add (4|M0)               r111.0<1>:d   r107.0<1;1,0>:d   r107.4<1;1,0>:d
(W)     add (2|M0)               r108.0<1>:d   r108.0<1;1,0>:d   r108.2<1;1,0>:d    {I@3}
(W)     add (2|M0)               r109.0<1>:d   r109.0<1;1,0>:d   r109.2<1;1,0>:d    {I@3}
(W)     add (2|M0)               r110.0<1>:d   r110.0<1;1,0>:d   r110.2<1;1,0>:d    {I@3}
(W)     add (2|M0)               r111.0<1>:d   r111.0<1;1,0>:d   r111.2<1;1,0>:d    {I@3}
(W)     add (1|M0)               r112.0<1>:d   r108.0<0;1,0>:d   r108.1<0;1,0>:d    {I@4}
(W)     add (1|M0)               r112.1<1>:d   r109.0<0;1,0>:d   r109.1<0;1,0>:d    {I@4}
(W)     add (1|M0)               r112.2<1>:d   r110.0<0;1,0>:d   r110.1<0;1,0>:d    {I@4}
(W)     add (1|M0)               r112.3<1>:d   r111.0<0;1,0>:d   r111.1<0;1,0>:d    {I@4}
// T[j] = R[j] + ... + R[3] in r112.j, T[4] = 0; c2 = the number with T[j] >= need, register c2 - 1, A' = T[c2].
(W)     add (1|M0)               r112.2<1>:d   r112.2<0;1,0>:d   r112.3<0;1,0>:d    {I@1}
(W)     add (1|M0)               r112.1<1>:d   r112.1<0;1,0>:d   r112.2<0;1,0>:d    {I@1}
(W)     add (1|M0)               r112.0<1>:d   r112.0<0;1,0>:d   r112.1<0;1,0>:d    {I@1}
(W)     mov (1|M0)               r112.4<1>:d   0:w
(W)     mov (1|M0)               f1.1<1>:uw    0x0:uw
(W)     cmp (4|M0)    (ge)f1.1   null<1>:d     r112.0<1;1,0>:d   r125.1<0;1,0>:d    {I@3}
(W)     cbit (1|M0)              r117.1<1>:ud  f1.1<0;1,0>:uw                        {A@1}
(W)     shl (1|M0)               r124.1<1>:ud  r117.1<0;1,0>:ud  2:w                {I@1}
(W)     add (1|M0)               a0.2<1>:uw    r124.2<0;1,0>:uw  3584:uw            {I@1}
(W)     shl (1|M0)               r124.3<1>:ud  r117.1<0;1,0>:ud  5:w
(W)     add (1|M0)               a0.3<1>:uw    r124.6<0;1,0>:uw  3296:uw            {I@1}
(W)     mov (1|M0)               r125.2<1>:d   r[a0.2,0]<0;1,0>:d                   {A@1}
(W)     add (1|M0)               r125.3<1>:d   r125.1<0;1,0>:d   -r125.2<0;1,0>:d   {I@1}
(W)     mov (8|M0)               r113.0<1>:d   r[a0.3,0]<1;1,0>:d                   {A@1}
// The same over the 8 bins of that register: suffix sums into r114 (S[8] = 0 in r115.0), lane c3 - 1 is the digit.
(W)     add (4|M0)               r116.0<1>:d   r113.0<2;1,0>:d   r113.1<2;1,0>:d    {I@1}
(W)     add (1|M0)               r116.2<1>:d   r116.2<0;1,0>:d   r116.3<0;1,0>:d    {I@1}
(W)     add (1|M0)               r116.1<1>:d   r116.1<0;1,0>:d   r116.2<0;1,0>:d    {I@1}
(W)     add (1|M0)               r116.0<1>:d   r116.0<0;1,0>:d   r116.1<0;1,0>:d    {I@1}
(W)     mov (4|M0)               r114.0<2>:d   r116.0<1;1,0>:d                      {I@1}
(W)     add (4|M0)               r114.1<2>:d   r116.0<1;1,0>:d   -r113.0<2;1,0>:d   {I@2}
(W)     mov (8|M0)               r115.0<1>:d   0:w
(W)     mov (1|M0)               f1.1<1>:uw    0x0:uw
(W)     cmp (8|M0)    (ge)f1.1   null<1>:d     r114.0<1;1,0>:d   r125.3<0;1,0>:d    {I@3}
(W)     cbit (1|M0)              r117.2<1>:ud  f1.1<0;1,0>:uw                        {A@1}
(W)     shl (1|M0)               r124.1<1>:ud  r117.2<0;1,0>:ud  2:w                {I@1}
(W)     add (1|M0)               a0.4<1>:uw    r124.2<0;1,0>:uw  3648:uw            {I@1}
(W)     shl (1|M0)               r124.4<1>:ud  r117.0<0;1,0>:ud  5:w
(W)     shl (1|M0)               r124.5<1>:ud  r117.1<0;1,0>:ud  3:w
(W)     mov (1|M0)               r125.4<1>:d   r[a0.4,0]<0;1,0>:d                   {A@1}
// digit = 32 (c - 1) + 8 (c2 - 1) + (c3 - 1) in r19.5, above = A + A' + A'' in r20.1.
(W)     add3 (1|M0)              r19.5<1>:d    r124.4<0;0>:d     r124.5<0;0>:d     r117.2<0>:d      {A@1}
(W)     add (1|M0)               r19.5<1>:d    r19.5<0;1,0>:d    -41:w              {I@1}
(W)     add3 (1|M0)              r20.1<1>:d    r125.0<0;0>:d     r125.2<0;0>:d     r125.4<0>:d      {A@1}
L3488:
(W)     add (1|M0)               r2.1<1>:d     r17.4<0;1,0>:d    -r20.1<0;1,0>:d 
(W)     mov (1|M0)               r2.0<1>:d     r19.5<0;1,0>:d                   {I@5}
(W)     mov (1|M0)               r3.0<1>:ud    0x800:uw                             
(W)     mov (2|M0)               r6.0<1>:f     r2.0<1;1,0>:f                    {Compacted,A@2}
// send: SLM store of found[0..1] (0x800).
(W)     send.slm (1|M0)          null     r3      r6:1    0x0            0x02009504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32x2t.a32
L3560:
        join (8|M0)                          L3880                                
// Barrier: found is published. No barrier closes the pass: lane 0 rewrites found only after the next pass's
// first barrier, which every work-item reaches after reading it here.
L3576:
// send: SLM fence, then the workgroup barrier.
(W)     send.slm (1|M0)          r2       r16     null:0  0x0            0x0210001F           {$1} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$9.src}
(W)     mov (2|M0)               r3.10<1>:ub   r16.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$1.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$3} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r6.0<1>:ud    0x800:uw                              {$11.src}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r21.4<0;1,0>:ud   0x3:uw             
// send: SLM load of found[0..1] into r34; prefix |= digit << shift, remaining = found[1]; while pass < 3:
// mask |= 255 << shift and the next pass.
(W)     send.slm (1|M0)          r34      r6      null:0  0x0            0x02109500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x2t.a32
(W)     shl (1|M0)               r5.1<1>:d     r34.0<0;1,0>:d    r17.5<0;1,0>:d   {$7.dst}
(W)     mov (1|M0)               r20.2<1>:d    r34.1<0;1,0>:d                   {$5.src}
(W)     or (1|M0)                r21.5<1>:d    r21.5<0;1,0>:d    r5.1<0;1,0>:d    {I@2}
(~f1.1) goto (8|M0)                          L3880                  L3880                
L3784:
(W)     mov (1|M0)               r2.0<1>:hf    0xFF:hf                             
(W)     add (1|M0)               r21.4<1>:d    r21.4<0;1,0>:d    1:w              
        sync.nop                             null                             {Compacted,$3.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:w     r17.5<0;1,0>:d   {F@1}
(W)     mov (1|M0)               r17.4<1>:d    r34.1<0;1,0>:d                  
(W)     or (1|M0)                r17.3<1>:d    r17.3<0;1,0>:d    r3.0<0;1,0>:d    {Compacted,I@2}
(W)     jmpi                                 L1376                                
L3880:
        join (8|M0)                          L6248                                
// Compaction: chunks first = 0, 128, ... < visible; taken = equal = 0.
L3896:
(W)     mov (1|M0)               r20.3<1>:d    r16.8<0;1,0>:ub                  {$5.src}
(W)     mov (1|M0)               r20.5<1>:d    64:w                              
(W)     mov (1|M0)               r22.2<1>:d    2056:w                              
(W)     mov (2|M0)               r34.4<1>:d    0:w                              
(W)     mov (1|M0)               r20.6<1>:d    0:w                              
(W)     shl (1|M0)               r20.4<1>:d    r20.3<0;1,0>:d    2:w               {I@5}
// Block b = first + lane; its key when b < visible, else 0.
L3992:
        add (8|M0)               r35.0<1>:d    r34.4<0;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@3}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r35.0<1;1,0>:ud   r17.1<0;1,0>:ud  {I@1}
(f0.1)  goto (8|M0)                          L4064                  L4064                
L4032:
        mov (8|M0)               r36.0<1>:d    0:w                              
        goto (8|M0)                          L4064                  L4280                
L4064:
        join (8|M0)                          L4280                                
L4080:
        sync.allrd                           ($0,$2,$4,$14)                
        shl (8|M0)               r2.0<1>:d     r35.0<1;1,0>:d    2:w               {Compacted,$12.src}
        shr (8|M0)               r8.0<1>:ud    r35.0<1;1,0>:ud   30:w              
        sync.allrd                           ($3,$9,$10,$15)                
        addc (8|M0)              r3.0<1>:ud    r19.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r19.1<0;0>:ud     r8.0<1>:ud       {I@3}
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
// send: load scores[b] into r9.
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@1,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (ne)f1.1   null<1>:f     r9.0<1;1,0>:f     r9.0<1;1,0>:f    {$13.dst}
        mov (8|M0)               r12.0<1>:f    (abs)r9.0<1;1,0>:f               {Compacted}
(~f1.1) sel (8|M0)               r36.0<1>:d    r12.0<1;1,0>:d    0:w               {F@1}
L4280:
        join (8|M0)                          L5880                                
// x = above prefix ? 0x10000 : 0 | equal to prefix ? 1 : 0 (b < visible); the subgroup exclusive scan of x (r37)
// and its sum (r38). Counts per chunk stay below 2^16, so the halves never carry into each other.
L4296:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r36.0<1;1,0>:ud   r21.5<0;1,0>:ud  {I@2}
        sync.allrd                           ($0,$2,$4,$14)                
(W)     mov (1|M0)               r2.0<1>:f     9.18355e-41:f                               {$12.src}
(W)     mov (1|M0)               r5.2<1>:hf    0x1:hf                             
(W)     mov (8|M0)               r7.0<1>:d     0:w                               {$11.src}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r35.0<1;1,0>:ud   r17.1<0;1,0>:ud 
(W)     mov (1|M0)               r9.0<1>:d     0:w                               {$8.src}
(W)     mov (8|M0)               r39.0<1>:w    0x76543210:v                              
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r36.0<1;1,0>:ud   r21.5<0;1,0>:ud 
(f1.0)  sel (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     0:w               {F@2}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r36.0<1;1,0>:d    r21.5<0;1,0>:d  
(W)     mov (8|M0)               r2.0<1>:d     0:w                              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r36.0<1;1,0>:d    r21.5<0;1,0>:d  
(W)     shr (1|M0)               r8.0<1>:ud    r34.4<0;1,0>:ud   1:w              
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r35.0<1;1,0>:ud   r17.1<0;1,0>:ud 
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r35.0<1;1,0>:ud   r17.1<0;1,0>:ud 
(W)     bfn.0xF8 (1|M0)          r22.3<1>:ud   r8.0<0;0>:ud      r20.5<0;0>:ud     r22.2<0>:ud      {I@3} // s0&s1|s2
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r35.0<1;1,0>:ud   r17.1<0;1,0>:ud 
(f1.0)  sel (8|M0)               acc2.0<1>:d   r5.2<0;1,0>:w     0:w               {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r39.0<1;1,0>:w    0:w              
        or (8|M0)                r7.0<1>:d     acc0.0<1;1,0>:d   acc2.0<1;1,0>:d 
(W)     mov (4|M0)               r9.1<1>:d     r7.0<1;1,0>:d                    {I@1}
(W)     mov (2|M0)               r9.5<1>:d     r7.4<1;1,0>:d                   
(W)     mov (1|M0)               r9.7<1>:d     r7.6<0;1,0>:d                   
        mov (8|M0)               r2.0<1>:f     r7.0<1;1,0>:f                    {Compacted}
(W)     add (4|M0)               r9.1<2>:d     r9.0<2;1,0>:d     r9.1<2;1,0>:d    {I@1}
        sync.allrd                           ($3,$9,$10,$15)                
(W)     add (4|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r2.4<1;1,0>:d    {F@1}
(W)     add (2|M0)               r9.2<4>:d     r9.2<4;1,0>:d     r9.1<4;1,0>:d    {I@2}
(W)     add (2|M0)               r5.1<1>:d     r3.0<1;1,0>:d     r3.2<1;1,0>:d    {I@2}
(W)     add (2|M0)               r9.3<4>:d     r9.3<4;1,0>:d     r9.1<4;1,0>:d    {I@2}
(W)     add (1|M0)               r38.0<1>:d    r5.1<0;1,0>:d     r5.2<0;1,0>:d    {I@2}
(W)     add (4|M0)               r9.4<1>:d     r9.3<0;1,0>:d     r9.4<1;1,0>:d    {I@2}
        mov (8|M0)               r37.0<1>:f    r9.0<1;1,0>:f                    {Compacted,I@1}
(~f1.0) goto (8|M0)                          L4872                  L4872                
// Lane 0 of each subgroup: sums[parity][subgroup] = its sum.
L4840:
(W)     add (1|M0)               r2.0<1>:d     r22.3<0;1,0>:d    r20.4<0;1,0>:d  
// send: SLM store of sums[parity][subgroup].
(W)     send.slm (1|M0)          null     r2      r38:1   0x0            0x02008504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4872:
        join (8|M0)                          L5880                                
// Barrier: the 16 sums are in. Two chunks alternate the halves of sums, so no second barrier is needed.
L4888:
        sync.nop                             null                             {Compacted,$1.src}
// send: SLM fence, then the workgroup barrier.
(W)     send.slm (1|M0)          r2       r16     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r16.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        shl (8|M0)               r8.0<1>:d     r39.0<1;1,0>:uw   2:w              
        add (8|M0)               r11.0<1>:d    r39.0<1;1,0>:uw   8:w              
        add (8|M0)               r6.0<1>:d     r22.3<0;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r7.0<1>:d     r22.3<0;0>:d      r8.0<1;0>:d       32:w              
// send x2: SLM loads of sums[parity][lane] and sums[parity][lane + 8] (lane within the subgroup).
        send.slm (8|M0)          r9       r6      null:0  0x0            0x02100500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r10      r7      null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
// total = the subgroup sum of both (r20.7); before = inner + the subgroup sum of those with index < subgroup
// (r40), a per-lane select; equal_before = before & 0xffff (r41); room = remaining - equal, or 0 once equal
// reached remaining.
        cmp (8|M0)    (lt)f1.0   r12.0<1>:ud   r39.0<1;1,0>:uw   r20.3<0;1,0>:ud 
        cmp (8|M0)    (lt)f1.0   r2.0<1>:ud    r11.0<1;1,0>:ud   r20.3<0;1,0>:ud 
(W)     mov (8|M0)               r13.0<1>:d    0:w                              
(W)     mov (8|M0)               r3.0<1>:d     0:w                               {$7.src}
(W)     add (1|M0)               r6.0<1>:d     r20.2<0;1,0>:d    -r34.5<0;1,0>:d  {$13.src}
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               r13.0<1>:d    r9.0<1;1,0>:d     r10.0<1;1,0>:d   {Compacted,$13.dst}
        and (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     r12.0<1;1,0>:d   {I@6}
        and (8|M0)               acc2.0<1>:d   r10.0<1;1,0>:d    r2.0<1;1,0>:d    {I@6}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:ud    r6.0<0;1,0>:ud    r20.2<0;1,0>:ud  {I@4}
        add (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   acc2.0<1;1,0>:d 
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                              {I@3}
(W)     add (4|M0)               r5.1<1>:d     r3.0<1;1,0>:d     r3.4<1;1,0>:d    {I@1}
(W&~f1.0) sel (1|M0)             r21.1<1>:d    r6.0<0;1,0>:d     0:w              
(W)     add (2|M0)               r8.0<1>:d     r5.1<1;1,0>:d     r5.3<1;1,0>:d    {I@2}
(f1.1)  sel (8|M0)               r9.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(W)     add (1|M0)               r6.1<1>:d     r8.0<0;1,0>:d     r8.1<0;1,0>:d    {I@2}
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        add (8|M0)               r40.0<1>:d    r37.0<1;1,0>:d    r6.1<0;1,0>:d    {Compacted,I@2}
(W)     add (4|M0)               r3.4<1>:d     r13.0<1;1,0>:d    r13.4<1;1,0>:d  
        and (8|M0)               r41.0<1>:d    r40.0<1;1,0>:d    0xFFFF:uw              {I@2}
(W)     add (2|M0)               r5.1<1>:d     r3.4<1;1,0>:d     r3.6<1;1,0>:d    {I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r41.0<1;1,0>:ud   r21.1<0;1,0>:ud  {I@2}
(W)     add (1|M0)               r20.7<1>:d    r5.1<0;1,0>:d     r5.2<0;1,0>:d    {I@2}
(f1.0)  sel (8|M0)               r7.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.0   null<1>:uw    r7.0<1;1,0>:uw    r9.0<1;1,0>:uw   {I@1}
(f1.0)  sel (8|M0)               r10.0<1>:uw   r2.0<0;1,0>:uw    0x0:uw             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r10.0<1;1,0>:uw  {I@1}
// Kept (above, or equal with equal_before < room): at = taken + (before >> 16) + min(equal_before, room).
(~f1.1) goto (8|M0)                          L5720                  L5720                
L5512:
        shr (8|M0)               r2.0<1>:ud    r40.0<1;1,0>:ud   16:w              
        sel (8|M0)    (lt)f0.0   r8.0<1>:ud    r41.0<1;1,0>:ud   r21.1<0;1,0>:ud  {Compacted}
        shl (8|M0)               r9.0<1>:d     r35.0<1;1,0>:d    2:w               {Compacted}
        add3 (8|M0)              acc0.0<1>:d   r20.6<0;0>:d      r2.0<1;0>:d       r8.0<1>:d        {I@2}
        add (8|M0)               r10.0<1>:d    r9.0<1;1,0>:d     1:w               {Compacted,I@2}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted}
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted,I@2}
        add (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r21.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r13.0<1>:ud   acc0.0<1;0>:ud    r17.2<0;0>:ud     r8.0<1>:ud       {I@3}
        mov (8|M0)               r14.1<2>:ud   r13.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r14.0<2>:d    r6.0<1;1,0>:d                   
// send: store cells[1 + 4 at .. 4 at + 3] = 4 b .. 4 b + 3 (d32x4 per lane).
        send.ugm (8|M0)          null     r14     r9:4    0x0            0x04003584           {A@1,$8} // wr:2+4, rd:0; store.ugm.d32x4.a64
L5720:
        join (8|M0)                          L5880                                
// Next chunk: taken += (total >> 16) + min(total & 0xffff, room), equal += total & 0xffff.
L5736:
(W)     add (1|M0)               r34.4<1>:d    r34.4<0;1,0>:d    128:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r34.4<0;1,0>:ud   r17.1<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L5880                  L5880                
L5784:
(W)     and (1|M0)               r2.1<1>:d     r20.7<0;1,0>:d    0xFFFF:uw             
(W)     shr (1|M0)               r2.0<1>:ud    r20.7<0;1,0>:ud   16:w              
(W)     sel (1|M0)    (lt)f0.0   r5.1<1>:ud    r2.1<0;1,0>:ud    r21.1<0;1,0>:ud  {I@2}
(W)     add (1|M0)               r34.5<1>:d    r34.5<0;1,0>:d    r20.14<0;1,0>:uw
(W)     add3 (1|M0)              r20.6<1>:d    r20.6<0;0>:d      r2.0<0;0>:d       r5.1<0>:d        {I@2}
(W)     jmpi                                 L3992                                
L5880:
        join (8|M0)                          L6248                                
// The tail: tail = (position + 1) & ~3; lane L with tail + L <= position writes cells[1 + 4 blocks + L].
L5896:
(W)     and (1|M0)               r22.4<1>:d    r20.0<0;1,0>:d    -4:w               {Compacted}
        add (8|M0)               r42.0<1>:d    r22.4<0;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r42.0<1;1,0>:ud   r17.0<0;1,0>:ud  {I@1}
(f0.1)  goto (8|M0)                          L6136                  L6136                
L5944:
(W)     shl (1|M0)               r5.1<1>:d     r4.6<0;1,0>:d     2:w              
        add3 (8|M0)              r8.0<1>:d     r5.1<0;0>:d       r18.0<1;0>:d      1:w               {I@1}
        sync.allrd                           ($0,$1,$2,$4,$12,$14)                
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        sync.allrd                           ($3,$9,$10,$15)                
        addc (8|M0)              r3.0<1>:ud    r21.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r17.2<0;0>:ud     r8.0<1>:ud       {I@3}
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
// send: store cells[1 + 4 blocks + lane] = tail + lane.
        send.ugm (8|M0)          null     r10     r42:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
L6136:
        join (8|M0)                          L6248                                
// Lane 0: the count, 4 blocks + position + 1 - tail.
L6152:
(~f0.0) goto (8|M0)                          L6248                  L6248                
L6168:
        sync.allrd                           ($0,$1,$2,$4,$14)                
(W)     shl (1|M0)               r2.0<1>:d     r4.6<0;1,0>:d     2:w               {Compacted,$12.src}
(W)     add (1|M0)               r5.1<1>:d     r2.0<0;1,0>:d     r17.0<0;1,0>:d   {Compacted,I@1}
        sync.allrd                           ($11,$15)                
(W)     add3 (1|M0)              r6.0<1>:d     r5.1<0;0>:d       -r22.4<0;0>:d     1:w               {I@1}
// send: store cells[0].
(W)     send.ugm (1|M0)          null     r22     r6:1    0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6248:
        join (8|M0)                          L6264                                
// End of thread.
L6264:
(W)     mov (8|M0)               r127.0<1>:f   r16.0<1;1,0>:f                   {Compacted}
// send: end of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6288:
(W)     mov (16|M0)              null<1>:ud    0xD477A40A:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC6843784:ud                             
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
        illegal                
