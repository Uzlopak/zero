// attn_qsa: attn_g8 over the positions QSA keeps (source of truth; bootstrapped from ../attn_qsa.cl; see
// src/qwen4_qsa.hpp and ../attn_g8/). 8 query heads per KV head, width 256. Group x = KV head, y = a run of 64-key
// chunks of the token's cell list (attn_merge joins the runs), z = token of a run (decode runs z = 1); 128
// work-items = 16 subgroups. cells[token] (qsa_select, `width` dwords) = {count, positions ascending}; chunk by
// chunk the arithmetic is attn_g8's, so the list 0..position gives attn_g8's partials bit for bit. SIMD8,
// stateless 64-bit addressing, no scratch.
// SLM: query [8 heads][64 float4] at 0x0, coeff [64 keys][8 heads] at 0x2000, peak [8] at 0x2800, total [8] at
// 0x2820, keep [8] at 0x2840, cell [64] at 0x2860.
// Registers: arguments q4 r4.0-1, partials r4.2-3, keys r4.4-5, values r4.6-7, cells r5.0-1, width r5.2, kv_heads
// r5.3, runs (num_groups y) r5.5; r77 thread payload (r77.1 group x = kv, r77.8:ub subgroup); segment r78.0, token
// r78.1, kv r78.2 (kv * 8 in the epilogue); tid r88, lane r81 (lane * 16 r89), subgroup r78.6 (* 4 r78.5); f0.1
// lane == 0, f0.0 subgroup < 8 in the softmax. q4 row r18 / r17.5, partials row r79.0 / r78.3, cells row
// r80.0 / r79.1 (lo / hi); keys r78.4 / r79.3, values r79.2 / r79.5. count r87, chunks r17.6, per r17.4, chunk
// (begin) r86, end r78.7, from r79.6, here r79.4. SLM addresses: cell[tid] r85, peak/total/keep[subgroup]
// r84/r82/r83.
// Key loop: key i r80.1, its float4 index base r98, part r79.7; key float4 r16-r19; queries of heads 0..7 r22, r26,
// r30, r34, r38, r42, r46, r54 (4 each); scores r90-r97 (heads 0..7). Softmax: running max r104, new peak r5.0,
// old peak r4.0, sum r103 (r4.1 reduced). Value sums: r61-r76 across chunks (head h: r61 + 2h, r62 + 2h), in
// r125..r105 inside the value loop (head 0 r125/r124 .. head 7 r106/r105); coefficients r20.0-7, values r18-r19.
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
// send: cross-thread payload, argument bytes 32-63 (cells, width, kv_heads, runs), into r5.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r77.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (2|M0)               r78.0<1>:d    r77.6<1;1,0>:d                   {A@1}
// Token z: q4 advances by kv_heads * 8 * 64 float4, partials by kv_heads * 8 * runs * 258 floats, cells by width.
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r5.5<0;1,0>:d     0:w               {$2.dst}
(W)     mul (1|M0)               acc0.0<1>:ud  r78.1<0;1,0>:ud   r5.6<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r78.1<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn,$1.dst}
(W)     mov (1|M0)               r78.2<1>:d    r77.1<0;1,0>:d                  
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$0.dst}
(W)     shl (1|M0)               r9.2<1>:d     r3.0<0;1,0>:d     3:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.7<1>:d     r2.0<0;1,0>:d     13:w               {Compacted,I@2}
(W)     shl (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     3:w               {Compacted}
(W)     addc (1|M0)              r18.0<1>:ud   r5.7<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r9.1<1>:ud    r2.0<0;1,0>:ud    29:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r5.10<0;1,0>:uw  {I@4}
(W)     mach (1|M0)              r12.0<1>:ud   r9.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r6.1<1>:d     r3.0<0;1,0>:d     13:w               {Compacted}
(W)     shr (1|M0)               r6.0<1>:ud    r2.0<0;1,0>:ud    19:w              
(W)     or (1|M0)                r10.0<1>:d    r9.2<0;1,0>:d     r9.1<0;1,0>:d    {I@6}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r7.0<1>:d     r6.1<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r5.5<0;1,0>:ud    r10.0<0;1,0>:uw  {I@3}
(W)     mach (1|M0)              r6.0<1>:d     r5.5<0;1,0>:ud    r10.0<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   0x408:uw              {I@4}
(W)     add3 (1|M0)              r17.5<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r4.1<0>:ud       {I@4}
(W)     mach (1|M0)              r8.0<1>:ud    r11.0<0;1,0>:ud   0x408:ud              {AccWrEn}
(W)     add (1|M0)               r5.7<1>:d     r12.0<0;1,0>:d    r6.0<0;1,0>:d    {Compacted,I@4}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r13.0<1>:d    r5.7<0;1,0>:d     0x408:uw              {I@2}
(W)     addc (1|M0)              r79.0<1>:ud   r7.0<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r2.0<1>:d     r8.0<0;1,0>:d     r13.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r78.1<0;1,0>:d    r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r9.0<1>:d     r78.1<0;1,0>:d    r5.2<0;1,0>:d   
(W)     add3 (1|M0)              r78.3<1>:ud   r3.0<0;0>:ud      r2.0<0;0>:ud      r4.3<0>:ud       {I@3}
(W)     shl (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r9.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r80.0<1>:ud   r9.1<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (8|M0)               r17.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r80.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r79.1<1>:ud   r10.0<0;0>:ud     r6.0<0;0>:ud      r5.1<0>:ud       {I@1}
(W)     mov (1|M0)               r12.1<2>:f    r79.1<0;1,0>:f                   {Compacted,I@1}
// send: load cells[0] (the count) into r87; chunks = (count + 63) / 64.
(W)     send.ugm (1|M0)          r87      r12     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r2.0<1>:d     r87.0<0;1,0>:d    63:w               {Compacted,$3.dst}
(W)     shr (1|M0)               r17.6<1>:ud   r2.0<0;1,0>:ud    6:w               {I@1}
(~f1.1) goto (8|M0)                          L904                  L904                
// per = (chunks + runs - 1) / runs in 32 bits (float reciprocal and corrections; -1 when runs is 0).
L872:
(W)     mov (1|M0)               r17.4<1>:d    -1:w                              
        goto (8|M0)                          L904                  L1336                
L904:
        join (8|M0)                          L1336                                
L920:
(W)     add (1|M0)               r2.0<1>:d     r17.6<0;1,0>:d    r5.5<0;1,0>:d    {I@5}
(W)     add3 (1|M0)              r2.1<1>:d     r17.6<0;0>:d      r5.5<0;0>:d       -1:w              
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.7<1>:f     r5.5<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.0<1>:f     r5.7<0;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r3.2<1>:f     r2.1<0;1,0>:ud                   {I@2}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r6.0<1>:f     r8.0<0;0>:f       r3.3<0;0>:f       r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r2.2<1>:ud    r5.7<0;1,0>:f                   
(W)     mov (1|M0)               r9.0<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r6.1<1>:f     r3.2<0;1,0>:f     r6.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.5<0;1,0>:d     -r2.2<0;1,0>:d   {I@2}
(W)     add3 (1|M0)              r3.1<1>:d     r2.0<0;0>:d       -r9.0<0;0>:d      -1:w               {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r6.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r12.0<1>:f    r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r12.1<1>:f    r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r5.7<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r12.1<0;0>:f      r7.1<0;0>:f       -r12.0<0>:f     
(W)     add (1|M0)               r10.0<1>:f    r7.2<0;1,0>:f     r2.1<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r11.0<1>:f    r6.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.0<1>:ud    r11.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r8.1<1>:d     r8.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r8.1<0;1,0>:d     r5.10<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r9.0<1>:d     r8.1<0;1,0>:d     r5.5<0;1,0>:d   
(W)     add3 (1|M0)              r13.0<1>:d    r2.0<0;0>:d       -r9.0<0;0>:d      -1:w               {I@1}
(W)     cmp (1|M0)    (ge)f1.1   r16.0<1>:ud   r13.0<0;1,0>:ud   r5.5<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r17.4<1>:d    r8.0<0;0>:d       r7.0<0;0>:d       -r16.0<0>:d      {I@1}
L1336:
        join (8|M0)                          L1352                                
// begin = segment * per, end = min(chunks, begin + per); a run with begin < end goes on at L1696.
L1352:
(W)     mul (1|M0)               acc0.0<1>:d   r78.0<0;1,0>:d    r17.8<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r86.0<1>:d    r78.0<0;1,0>:d    r17.4<0;1,0>:d   {Compacted}
        mov (8|M0)               r88.0<1>:d    r1.0<1;1,0>:uw                  
(W)     add (1|M0)               r2.0<1>:d     r86.0<0;1,0>:d    r17.4<0;1,0>:d   {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r78.7<1>:ud   r17.6<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r86.0<0;1,0>:ud   r78.7<0;1,0>:ud  {I@1}
(f1.0)  goto (8|M0)                          L1696                  L1696                
// Empty run: work-items 0..7 store their head's peak (-inf) and total (0), then all exit (L12120).
L1440:
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.1) goto (8|M0)                          L1696                  L12120                
L1472:
(W)     shl (1|M0)               r2.0<1>:d     r78.2<0;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:d     256:w                              
        or (8|M0)                r8.0<1>:d     r2.0<0;1,0>:d     r88.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r14.0<1>:f    -inf:f                               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        mov (8|M0)               r15.0<1>:d    0:w                              
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r78.0<0;1,0>:d   {Compacted,I@2}
        mad (8|M0)               r9.0<1>:d     r3.0<0;0>:w       r8.0<1;0>:d       258:w               {I@1}
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r79.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r11.0<1>:ud   acc0.0<1;0>:ud    r78.3<0;0>:ud     r9.0<1>:ud       {I@3}
        mov (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
// send: store partials[(kv * 8 + tid) * runs + segment][256..257] = (-inf, 0).
        send.ugm (8|M0)          null     r12     r14:2   0x0            0x04001584           {A@1,$5} // wr:2+2, rd:0; store.ugm.d32x2.a64
        goto (8|M0)                          L1696                  L12120                
L1696:
        join (8|M0)                          L12120                                
// Setup: copy this KV head's eight queries (512 float4) to SLM, float4 tid, tid + 128, tid + 256, tid + 384.
L1712:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x200:uw             
(~f0.0) goto (8|M0)                          L2784                  L2784                
L1744:
(W)     shl (1|M0)               r5.0<1>:d     r78.2<0;1,0>:d    9:w               {Compacted}
        shl (8|M0)               r9.0<1>:w     r1.0<1;1,0>:w     4:w              
        or (8|M0)                r8.0<1>:d     r5.0<0;1,0>:d     r88.0<1;1,0>:d   {Compacted,I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x180:uw             
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r3.0<1>:ud    r18.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   r9.0<1;1,0>:uw                  
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r17.5<0;0>:ud     r8.0<1>:ud       {I@4}
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
// send: load q4[kv * 512 + tid] (d32x4) and store it to SLM query[tid]; the same for the three slices below.
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.slm (8|M0)          null     r16     r12:4   0x0            0x02003504           {$6} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f1.1) goto (8|M0)                          L2528                  L2528                
L1952:
        add (8|M0)               acc0.0<1>:d   r88.0<1;1,0>:d    128:w               {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw             
        or (8|M0)                r8.0<1>:d     acc0.0<1;1,0>:d   r5.0<0;1,0>:d   
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r18.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r17.5<0;0>:ud     r8.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$6.src}
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.slm (8|M0)          null     r2      r12:4   0x0            0x02003504           {$7} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f1.0) goto (8|M0)                          L2528                  L2528                
L2160:
        add (8|M0)               acc0.0<1>:d   r88.0<1;1,0>:d    256:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw             
        or (8|M0)                r8.0<1>:d     acc0.0<1;1,0>:d   r5.0<0;1,0>:d   
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w               {$7.src}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r18.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r17.5<0;0>:ud     r8.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.slm (8|M0)          null     r2      r12:4   0x0            0x02003504           {$8} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.1) goto (8|M0)                          L2528                  L2528                
L2360:
        add (8|M0)               acc0.0<1>:d   r88.0<1;1,0>:d    384:w               {Compacted}
        or (8|M0)                r8.0<1>:d     acc0.0<1;1,0>:d   r5.0<0;1,0>:d   
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   4:w               {$8.src}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r18.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r17.5<0;0>:ud     r8.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.slm (8|M0)          null     r2      r12:4   0x0            0x02003504           {$9} // wr:1+4, rd:0; store.slm.d32x4.a32
L2528:
        join (8|M0)                          L2784                                
// Work-items 0..7: peak = -inf, total = 0, keep = 1 for head tid.
L2544:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.0) goto (8|M0)                          L2784                  L2784                
L2576:
        sync.allrd                           ($8,$9)                
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     2:w               {$7.src}
        mov (8|M0)               r7.0<1>:f     -inf:f                               {Compacted}
        or (8|M0)                r3.0<1>:w     r2.0<1;1,0>:w     10240:w               {I@1}
        or (8|M0)                r8.0<1>:w     r2.0<1;1,0>:w     10272:w              
        or (8|M0)                r2.0<1>:w     r2.0<1;1,0>:w     10304:w              
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r12.0<1>:f    1.0:f                               {Compacted,$5.src}
        mov (8|M0)               r6.0<1>:ud    r3.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r11.0<1>:ud   r2.0<1;1,0>:uw                   {I@3}
// send: SLM stores of peak[tid], total[tid], keep[tid].
        send.slm (8|M0)          null     r6      r7:1    0x0            0x02000504           {A@3,$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r10:1   0x0            0x02000504           {A@2,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r12:1   0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
L2784:
        join (8|M0)                          L12120                                
L2800:
        sync.allrd                           ($7,$8,$9)                
// send: SLM fence, then the workgroup barrier (signal, wait). The value sums start at 0 (r61-r76).
(W)     send.slm (1|M0)          r2       r77     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r77.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r78.6<1>:d    r77.8<0;1,0>:ub                 
        shl (8|M0)               r85.0<1>:d    r88.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r81.0<1>:d    r17.0<1;1,0>:uw                 
(W)     shl (1|M0)               r78.5<1>:d    r78.6<0;1,0>:d    2:w               {I@3}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r17.0<1;1,0>:w    0:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:uw    r77.8<0;1,0>:ub   0x8:uw             
(W)     mov (1|M0)               r78.4<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r79.3<1>:d    r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r79.2<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r79.5<1>:d    r4.7<0;1,0>:d                   
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        add (8|M0)               r85.0<1>:d    r85.0<1;1,0>:d    10336:w               {I@7}
        shl (8|M0)               r89.0<1>:d    r81.0<1;1,0>:d    4:w               {Compacted,I@7}
(W)     or (1|M0)                r84.0<1>:d    r78.5<0;1,0>:d    10240:w               {I@7}
(W)     add (1|M0)               r83.0<1>:d    r78.5<0;1,0>:d    10304:w              
(W)     add (1|M0)               r82.0<1>:d    r78.5<0;1,0>:d    10272:w              
// Chunk loop: from = chunk * 64, here = min(64, count - from); work-items tid < here load the chunk's positions.
L3256:
(W)     shl (1|M0)               r79.6<1>:d    r86.0<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r80.2<1>:d    r87.0<0;1,0>:d    -r79.6<0;1,0>:d  {I@1}
(W)     sel (1|M0)    (lt)f0.0   r79.4<1>:ud   r80.2<0;1,0>:ud   0x40:uw              {I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r79.4<0;1,0>:ud   r88.0<1;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L3528                  L3528                
L3328:
        add3 (8|M0)              r8.0<1>:d     r79.6<0;0>:d      r88.0<1;0>:d      1:w              
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        sync.allrd                           ($1,$14)                
        addc (8|M0)              r3.0<1>:ud    r80.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r79.1<0;0>:ud     r8.0<1>:ud       {I@3}
        sync.allrd                           ($11,$12)                
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$15.src}
// send: load cells[1 + from + tid] into r9 and store it to SLM cell[tid].
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@1,$2} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$2.dst}
        send.slm (8|M0)          null     r85     r9:1    0x0            0x02000504           {$15} // wr:1+1, rd:0; store.slm.d32.a32
L3528:
        join (8|M0)                          L8928                                
L3544:
// send: SLM fence, then the workgroup barrier: the chunk's positions are in SLM.
(W)     send.slm (1|M0)          r2       r77     null:0  0x0            0x0210001F           {$3} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$14.src}
(W)     mov (2|M0)               r3.10<1>:ub   r77.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$3.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$4} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// Key loop: subgroup S scores keys i = S, S + 16, ... < here against all eight heads.
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r79.4<0;1,0>:ud   r78.6<0;1,0>:ud 
(~f1.0) goto (8|M0)                          L6432                  L6432                
L3672:
(W)     mov (1|M0)               r80.1<1>:d    r78.6<0;1,0>:d                  
// Key i: its position cell[i], the key row (cell * kv_heads + kv) * 64 float4 + lane; scores = 0.
L3688:
        sync.nop                             null                             {Compacted,$7.src}
(W)     shl (1|M0)               r2.0<1>:d     r80.1<0;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     10336:w               {I@1}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$10.src}
// send: SLM load of cell[i] into r6.
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.6<0;1,0>:uw   {Compacted,$8.dst}
(W)     mach (1|M0)              r7.0<1>:d     r6.0<0;1,0>:d     r5.3<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r79.7<1>:d    0:w                              
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r5.7<1>:d     r7.0<0;1,0>:d     r78.2<0;1,0>:d   {I@2}
(W)     shl (1|M0)               r8.0<1>:d     r5.7<0;1,0>:d     6:w               {Compacted,I@1}
        or (8|M0)                r98.0<1>:d    r8.0<0;1,0>:d     r81.0<1;1,0>:d   {Compacted,I@1}
// Part loop (8 parts of 32 columns): lane L reads the key's float4 part * 8 + L and the same float4 of each query.
L3896:
(W)     shl (1|M0)               r2.0<1>:d     r79.7<0;1,0>:d    3:w               {Compacted}
(W)     shl (1|M0)               r5.7<1>:d     r79.7<0;1,0>:d    7:w              
        add (8|M0)               r8.0<1>:d     r98.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r5.7<0;1,0>:d     1024:w               {Compacted,I@2}
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r78.4<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.1<1>:d     r5.7<0;1,0>:d     2048:w              
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$5.src}
(W)     or (1|M0)                r7.2<1>:d     r5.7<0;1,0>:d     3072:w              
        sync.allrd                           ($11,$12)                
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r79.3<0>:ud      {I@2}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
(W)     or (1|M0)                r2.0<1>:d     r5.7<0;1,0>:d     4096:w              
// send: load the key float4 (d32x4) into r16-r19.
        send.ugm (8|M0)          r16      r10     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     or (1|M0)                r2.1<1>:d     r5.7<0;1,0>:d     5120:w              
(W)     or (1|M0)                r2.2<1>:d     r5.7<0;1,0>:d     6144:w              
(W)     or (1|M0)                r2.3<1>:d     r5.7<0;1,0>:d     7168:w              
        add (8|M0)               r9.0<1>:d     r89.0<1;1,0>:d    r7.0<0;1,0>:d    {Compacted,$15.src}
        add (8|M0)               r3.0<1>:d     r89.0<1;1,0>:d    r5.7<0;1,0>:d    {Compacted}
        add (8|M0)               r8.0<1>:d     r89.0<1;1,0>:d    r7.1<0;1,0>:d    {Compacted}
        add (8|M0)               r6.0<1>:d     r89.0<1;1,0>:d    r7.2<0;1,0>:d    {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add (8|M0)               r10.0<1>:d    r89.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r11.0<1>:d    r89.0<1;1,0>:d    r2.1<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r12.0<1>:d    r89.0<1;1,0>:d    r2.2<0;1,0>:d    {Compacted,I@7}
        add (8|M0)               r13.0<1>:d    r89.0<1;1,0>:d    r2.3<0;1,0>:d    {Compacted,I@7}
// send x8: SLM loads of query[h][part * 8 + lane] for h = 0..7 (h * 1024 + part * 128 + lane * 16 bytes).
        send.slm (8|M0)          r26      r9      null:0  0x0            0x02403500           {A@7,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r22      r3      null:0  0x0            0x02403500           {A@7,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r30      r8      null:0  0x0            0x02403500           {A@6,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r34      r6      null:0  0x0            0x02403500           {A@5,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r38      r10     null:0  0x0            0x02403500           {A@4,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r42      r11     null:0  0x0            0x02403500           {A@3,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r46      r12     null:0  0x0            0x02403500           {A@2,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r54      r13     null:0  0x0            0x02403500           {A@1,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
// score[h] += dot(key, query[h]) for the eight heads; next part while part < 7.
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r79.7<0;1,0>:ud   0x7:uw             
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc2.0<1>:f   r19.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r2.0<1>:f     r19.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r3.0<1>:f     r19.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r9.0<1>:f     r19.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r8.0<1>:f     r19.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r36.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               r13.0<1>:f    r2.0<1;0>:f       r40.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    r3.0<1;0>:f       r44.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r50.0<1>:f    r9.0<1;0>:f       r48.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r58.0<1>:f    r8.0<1;0>:f       r56.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r23.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r27.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r35.0<1;0>:f      r17.0<1>:f      
        mad (8|M0)               r60.0<1>:f    r13.0<1;0>:f      r39.0<1;0>:f      r17.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r14.0<1>:f    r21.0<1;0>:f      r43.0<1;0>:f      r17.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r7.0<1>:f     r50.0<1;0>:f      r47.0<1;0>:f      r17.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r15.0<1>:f    r58.0<1;0>:f      r55.0<1;0>:f      r17.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r16.0<1>:f      
        mad (8|M0)               r9.0<1>:f     r60.0<1;0>:f      r38.0<1;0>:f      r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r14.0<1;0>:f      r42.0<1;0>:f      r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r7.0<1;0>:f       r46.0<1;0>:f      r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r12.0<1>:f    r15.0<1;0>:f      r54.0<1;0>:f      r16.0<1>:f       {Compacted,F@7}
        add (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    acc0.0<1;1,0>:f 
        add (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               r93.0<1>:f    r93.0<1;1,0>:f    acc3.0<1;1,0>:f 
        add (8|M0)               r94.0<1>:f    r94.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,F@7}
        add (8|M0)               r95.0<1>:f    r95.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r96.0<1>:f    r96.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r97.0<1>:f    r97.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,F@7}
(~f1.0) goto (8|M0)                          L4864                  L4864                
L4832:
(W)     add (1|M0)               r79.7<1>:d    r79.7<0;1,0>:d    1:w              
(W)     jmpi                                 L3896                                
L4864:
        join (8|M0)                          L6432                                
// Sum each head's score over the lanes; lane 0 scales it by 1/16 and stores coeff[i][h].
L4880:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r90.0<1;1,0>:ud                  {F@7}
(W)     shl (1|M0)               r5.0<1>:d     r80.1<0;1,0>:d    5:w               {Compacted}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.1<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5056                  L5056                
L5016:
(W)     mul (1|M0)               r2.0<1>:f     r5.1<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     8192:w              
// send: store coeff[i][0] (SLM 0x2000 + i * 32); the same for heads 1..7 below (+ 4 bytes each).
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5056:
        join (8|M0)                          L6432                                
L5072:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$9.src}
        mov (8|M0)               r2.0<1>:ud    r91.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.1<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5240                  L5240                
L5200:
(W)     mul (1|M0)               r2.0<1>:f     r5.1<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     8196:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5240:
        join (8|M0)                          L6432                                
L5256:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$13.src}
        mov (8|M0)               r2.0<1>:ud    r92.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.1<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5424                  L5424                
L5384:
(W)     mul (1|M0)               r2.0<1>:f     r5.1<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     8200:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5424:
        join (8|M0)                          L6432                                
L5440:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$2.src}
        mov (8|M0)               r2.0<1>:ud    r93.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.1<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5608                  L5608                
L5568:
(W)     mul (1|M0)               r2.0<1>:f     r5.1<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     8204:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5608:
        join (8|M0)                          L6432                                
L5624:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$3.src}
        mov (8|M0)               r2.0<1>:ud    r94.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.1<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5792                  L5792                
L5752:
(W)     mul (1|M0)               r2.0<1>:f     r5.1<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     8208:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5792:
        join (8|M0)                          L6432                                
L5808:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$8.src}
        mov (8|M0)               r2.0<1>:ud    r95.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.1<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L5976                  L5976                
L5936:
(W)     mul (1|M0)               r2.0<1>:f     r5.1<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     8212:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5976:
        join (8|M0)                          L6432                                
L5992:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$10.src}
        mov (8|M0)               r2.0<1>:ud    r96.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.1<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L6160                  L6160                
L6120:
(W)     mul (1|M0)               r2.0<1>:f     r5.1<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     8216:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6160:
        join (8|M0)                          L6432                                
L6176:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$11.src}
        mov (8|M0)               r2.0<1>:ud    r97.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.1<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L6344                  L6344                
L6304:
(W)     mul (1|M0)               r2.0<1>:f     r5.1<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     8220:w              
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6344:
        join (8|M0)                          L6432                                
// Next key: i += 16 while i < here.
L6360:
(W)     add (1|M0)               r5.0<1>:d     r80.1<0;1,0>:d    16:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r79.4<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L6432                  L6432                
L6400:
(W)     mov (1|M0)               r80.1<1>:d    r5.0<0;1,0>:d                   
(W)     jmpi                                 L3688                                
L6432:
        join (8|M0)                          L8928                                
// send: SLM fence, then the workgroup barrier: all scores of the chunk are written.
L6448:
        sync.allrd                           ($2,$3,$7,$8,$9,$10,$11,$13)                
(W)     send.slm (1|M0)          r2       r77     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$4.src}
(W)     mov (2|M0)               r3.10<1>:ub   r77.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// Subgroups 0..7, one per head (subgroup = head): the online softmax over the chunk.
(~f0.0) goto (8|M0)                          L7552                  L7552                
L6568:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r80.2<0;1,0>:ud   r81.0<1;1,0>:ud 
(f1.1)  goto (8|M0)                          L6624                  L6624                
L6600:
        mov (8|M0)               r104.0<1>:f   -inf:f                               {Compacted}
        goto (8|M0)                          L6624                  L6816                
L6624:
        join (8|M0)                          L6816                                
// Running max over coeff[i][head] for i = lane, + 8 < here (-inf when the lane has none).
L6640:
        mov (8|M0)               r99.0<1>:d    r81.0<1;1,0>:d                  
        mov (8|M0)               r104.0<1>:f   -inf:f                               {Compacted}
L6664:
        shl (8|M0)               r2.0<1>:d     r99.0<1;1,0>:d    5:w               {Compacted,I@1}
        add (8|M0)               r101.0<1>:d   r99.0<1;1,0>:d    8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r78.5<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r101.0<1;1,0>:ud  r79.4<0;1,0>:ud  {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        sync.nop                             null                             {Compacted,$6.src}
// send: SLM load of coeff[i][head] into r3.
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$12.dst}
        sel (8|M0)    (ge)f0.0   r104.0<1>:f   r104.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@1}
(~f1.0) goto (8|M0)                          L6816                  L6816                
L6784:
        mov (8|M0)               r99.0<1>:d    r101.0<1;1,0>:d                 
(W)     jmpi                                 L6664                                
L6816:
        join (8|M0)                          L7552                                
// next = max(peak[head], the subgroup max).
L6832:
(W)     mov (8|M0)               r2.0<1>:ud    0xFF800000:ud                             
        mov (8|M0)               r2.0<1>:f     r104.0<1;1,0>:f                  {Compacted,A@1}
// send: SLM load of peak[head] into r4.
(W)     send.slm (1|M0)          r4       r84     null:0  0x0            0x02108500           {$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     sel (4|M0)    (ge)f0.0   r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r7.0<1>:ud    r6.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@1}
        sync.nop                             null                             {Compacted,$0.src}
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r8.0<0;1,0>:f     r8.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.0<1>:f     r4.0<0;1,0>:f     r5.7<0;1,0>:f    {F@1}
(f1.1)  goto (8|M0)                          L7040                  L7040                
L7016:
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L7040                  L7296                
L7040:
        join (8|M0)                          L7296                                
// coeff[i][head] = exp(coeff - next) (math.exp of x * log2 e) for i = lane, + 8; sum them.
L7056:
        mov (8|M0)               r100.0<1>:d   r81.0<1;1,0>:d                  
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
L7080:
        sync.nop                             null                             {Compacted,$9.src}
        shl (8|M0)               r2.0<1>:d     r100.0<1;1,0>:d   5:w               {Compacted,I@1}
        add (8|M0)               r102.0<1>:d   r100.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r78.5<0;1,0>:d   {I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r102.0<1;1,0>:ud  r79.4<0;1,0>:ud  {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
// send: SLM load of coeff[i][head] into r3.
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$15.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -r5.0<0;1,0>:f   {Compacted,F@3}
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r6.0<1>:f     r3.0<1;1,0>:f                    {@1,$4}
        sync.nop                             null                             {Compacted,$4.dst}
// send: SLM store of the weight to coeff[i][head].
        send.slm (8|M0)          null     r2      r6:1    0x0            0x02000504           {$9} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r103.0<1>:f   r103.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(~f1.1) goto (8|M0)                          L7296                  L7296                
L7264:
        mov (8|M0)               r100.0<1>:d   r102.0<1;1,0>:d                 
(W)     jmpi                                 L7080                                
L7296:
        join (8|M0)                          L7552                                
// Sum over the lanes; lane 0: keep = exp(peak - next), total = total * keep + sum, peak = next.
L7312:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$9.src}
        mov (8|M0)               r2.0<1>:ud    r103.0<1;1,0>:ud                 {F@1}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r4.1<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L7552                  L7552                
L7440:
(W)     add (1|M0)               r2.0<1>:f     r4.0<0;1,0>:f     -r5.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r6.0<1>:f     r3.0<0;1,0>:f                    {@1,$13}
// send: SLM store of keep[head].
(W)     send.slm (1|M0)          null     r83     r6:1    0x0            0x02008504           {$13} // wr:1+1, rd:0; store.slm.d32x1t.a32
// send: SLM load of total[head] into r8.
(W)     send.slm (1|M0)          r8       r82     null:0  0x0            0x02108500           {$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mad (1|M0)               r7.0<1>:f     r4.1<0;0>:f       r6.0<0;0>:f       r8.0<0>:f        {Compacted,$2.dst}
// send: SLM store of total[head].
(W)     send.slm (1|M0)          null     r82     r7:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
// send: SLM store of peak[head] = next.
(W)     send.slm (1|M0)          null     r84     r5:1    0x0            0x02008504           {$0} // wr:1+1, rd:0; store.slm.d32x1t.a32
L7552:
        join (8|M0)                          L8928                                
L7568:
        sync.nop                             null                             {Compacted,$9.src}
// send: SLM fence, then the workgroup barrier: the coefficients and keep are ready.
(W)     send.slm (1|M0)          r2       r77     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                              {$6.src}
(W)     mov (2|M0)               r3.10<1>:ub   r77.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (1|M0)               r6.0<1>:ud    0x2840:uw                              {$10.src}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r87.0<0;1,0>:d    r79.6<0;1,0>:d  
        sync.nop                             null                             {Compacted,$3.src}
// send: SLM block load of keep[0..7] into r7; the value sums of each head are scaled by it (into r125..r105).
(W)     send.slm (1|M0)          r7       r6      null:0  0x0            0x0210C500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mul (8|M0)               r125.0<1>:f   r61.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted,$11.dst}
        mul (8|M0)               r124.0<1>:f   r62.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r123.0<1>:f   r63.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r122.0<1>:f   r64.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r121.0<1>:f   r65.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r120.0<1>:f   r66.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r119.0<1>:f   r67.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r118.0<1>:f   r68.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r117.0<1>:f   r69.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r116.0<1>:f   r70.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r110.0<1>:f   r71.0<1;1,0>:f    r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r109.0<1>:f   r72.0<1;1,0>:f    r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r108.0<1>:f   r73.0<1;1,0>:f    r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r107.0<1>:f   r74.0<1;1,0>:f    r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r106.0<1>:f   r75.0<1;1,0>:f    r7.7<0;1,0>:f    {Compacted}
        mul (8|M0)               r105.0<1>:f   r76.0<1;1,0>:f    r7.7<0;1,0>:f    {Compacted}
(f1.0)  goto (8|M0)                          L8576                  L8576                
// Value loop over the chunk's keys i = 0..here - 1: work-item T owns channels 2T, 2T + 1 of every head.
L7880:
(W)     mov (1|M0)               r79.6<1>:d    0:w                              
L7896:
(W)     shl (1|M0)               r2.0<1>:d     r79.6<0;1,0>:d    2:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     10336:w               {I@1}
(W)     shl (1|M0)               r2.0<1>:d     r79.6<0;1,0>:d    5:w               {Compacted}
// send: SLM load of cell[i] into r6.
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     8192:w               {I@1}
(W)     add (1|M0)               r79.6<1>:d    r79.6<0;1,0>:d    1:w              
// send: SLM block load of coeff[i][0..7] into r20 (one uniform transaction).
(W)     send.slm (1|M0)          r20      r3      null:0  0x0            0x0210C500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r79.6<0;1,0>:ud   r79.4<0;1,0>:ud  {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r5.6<0;1,0>:uw   {Compacted,$7.dst}
(W)     mach (1|M0)              r7.0<1>:d     r6.0<0;1,0>:d     r5.3<0;1,0>:d    {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r5.7<1>:d     r7.0<0;1,0>:d     r78.2<0;1,0>:d   {I@1}
(W)     shl (1|M0)               r8.0<1>:d     r5.7<0;1,0>:d     7:w               {Compacted,I@1}
        sync.allrd                           ($11,$15)                
        add (8|M0)               r9.0<1>:d     r8.0<0;1,0>:d     r88.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r10.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted,I@1}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    29:w              
        sync.nop                             null                             {Compacted,$12.src}
        addc (8|M0)              r11.0<1>:ud   r10.0<1;1,0>:ud   r79.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$5.src}
        add3 (8|M0)              r12.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r79.5<0>:ud      {I@1}
        mov (8|M0)               r12.0<2>:d    r11.0<1;1,0>:d                  
// send: load values[(cell * kv_heads + kv) * 128 + tid] (float2, d32x2) into r18-r19; sum[h] += coeff[i][h] * value.
        send.ugm (8|M0)          r18      r12     null:0  0x0            0x04201580           {A@1,$15} // wr:2+0, rd:2; load.ugm.d32x2.a64
        sync.nop                             null                             {Compacted,$15.dst}
        mad (8|M0)               r125.0<1>:f   r125.0<1;0>:f     r18.0<1;0>:f      r20.0<0>:f       {Compacted,$12.dst}
        mad (8|M0)               r124.0<1>:f   r124.0<1;0>:f     r19.0<1;0>:f      r20.0<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r123.0<1;0>:f     r18.0<1;0>:f      r20.1<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r122.0<1;0>:f     r19.0<1;0>:f      r20.1<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r121.0<1;0>:f     r18.0<1;0>:f      r20.2<0>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r120.0<1;0>:f     r19.0<1;0>:f      r20.2<0>:f       {Compacted}
        mad (8|M0)               r119.0<1>:f   r119.0<1;0>:f     r18.0<1;0>:f      r20.3<0>:f       {Compacted}
        mad (8|M0)               r118.0<1>:f   r118.0<1;0>:f     r19.0<1;0>:f      r20.3<0>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   r117.0<1;0>:f     r18.0<1;0>:f      r20.4<0>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   r116.0<1;0>:f     r19.0<1;0>:f      r20.4<0>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   r110.0<1;0>:f     r18.0<1;0>:f      r20.5<0>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     r19.0<1;0>:f      r20.5<0>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     r18.0<1;0>:f      r20.6<0>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r107.0<1;0>:f     r19.0<1;0>:f      r20.6<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     r18.0<1;0>:f      r20.7<0>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     r19.0<1;0>:f      r20.7<0>:f       {Compacted}
(f1.1)  goto.b (8|M0)                        L8352                  L7896                
L8352:
        join (8|M0)                          L8576                                
L8368:
        mov (8|M0)               r61.0<1>:ud   r125.0<1;1,0>:ud                
        mov (8|M0)               r62.0<1>:ud   r124.0<1;1,0>:ud                
        mov (8|M0)               r63.0<1>:ud   r123.0<1;1,0>:ud                
        mov (8|M0)               r64.0<1>:ud   r122.0<1;1,0>:ud                
        mov (8|M0)               r65.0<1>:ud   r121.0<1;1,0>:ud                
        mov (8|M0)               r66.0<1>:ud   r120.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r67.0<1>:ud   r119.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r68.0<1>:ud   r118.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r69.0<1>:f    r117.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r70.0<1>:f    r116.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r71.0<1>:f    r110.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r72.0<1>:f    r109.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r73.0<1>:f    r108.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r74.0<1>:f    r107.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r75.0<1>:f    r106.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r76.0<1>:f    r105.0<1;1,0>:f                  {Compacted,F@7}
        goto (8|M0)                          L8576                  L8784                
L8576:
        join (8|M0)                          L8784                                
L8592:
        mov (8|M0)               r61.0<1>:ud   r125.0<1;1,0>:ud                
        mov (8|M0)               r62.0<1>:ud   r124.0<1;1,0>:ud                
        mov (8|M0)               r63.0<1>:ud   r123.0<1;1,0>:ud                
        mov (8|M0)               r64.0<1>:ud   r122.0<1;1,0>:ud                
        mov (8|M0)               r65.0<1>:ud   r121.0<1;1,0>:ud                
        mov (8|M0)               r66.0<1>:ud   r120.0<1;1,0>:ud                
        mov (8|M0)               r67.0<1>:ud   r119.0<1;1,0>:ud                
        mov (8|M0)               r68.0<1>:ud   r118.0<1;1,0>:ud                
        mov (8|M0)               r69.0<1>:f    r117.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r70.0<1>:f    r116.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r71.0<1>:f    r110.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r72.0<1>:f    r109.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r73.0<1>:f    r108.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r74.0<1>:f    r107.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r75.0<1>:f    r106.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r76.0<1>:f    r105.0<1;1,0>:f                  {Compacted}
L8784:
        join (8|M0)                          L8928                                
// send: SLM fence, then the workgroup barrier before the next chunk overwrites cell and coeff; next chunk while
// chunk < end.
L8800:
(W)     send.slm (1|M0)          r2       r77     null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$10.src}
(W)     mov (2|M0)               r3.10<1>:ub   r77.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$4.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r86.0<1>:d    r86.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r86.0<0;1,0>:ud   r78.7<0;1,0>:ud  {I@1}
(f1.0)  goto.b (8|M0)                        L8928                  L3256                
L8928:
        join (8|M0)                          L12120                                
// Write the partials: for head h, its 256 sums at partials[(kv * 8 + h) * runs + segment][2 tid .. 2 tid + 1], and
// work-item h adds peak[h] and total[h] at 256..257.
L8944:
        mov (8|M0)               r8.0<1>:d     r1.0<1;1,0>:uw                  
(W)     shl (1|M0)               r78.2<1>:d    r78.2<0;1,0>:d    3:w              
        sync.allrd                           ($2,$3,$7,$8,$9,$10,$11,$13)                
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     3:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    29:w              
        addc (8|M0)              r127.0<1>:ud  r79.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
        add3 (8|M0)              r126.0<1>:ud  acc0.0<1;0>:ud    r78.3<0;0>:ud     r8.0<1>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r78.2<0;1,0>:d    r5.10<0;1,0>:uw 
        sync.allrd                           ($1,$4,$6)                
(W)     mach (1|M0)              r3.0<1>:d     r78.2<0;1,0>:d    r5.5<0;1,0>:d    {$14.src}
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r78.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               r78.4<1>:d    r5.7<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r78.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r9.0<1>:ud    r78.4<0;1,0>:ud   30:w               {$15.src}
        addc (8|M0)              r7.0<1>:ud    r127.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($5,$12)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r126.0<1;0>:ud    r9.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
// send: store head 0's two channels (r61-r62); the same pattern repeats for heads 1..7 (r63 .. r75).
        send.ugm (8|M0)          null     r12     r61:2   0x0            0x04001584           {A@1,$9} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.1) goto (8|M0)                          L9440                  L9440                
L9256:
(W)     mov (1|M0)               r3.0<1>:ud    0x2820:uw                             
(W)     add (1|M0)               r2.0<1>:d     r78.4<0;1,0>:d    256:w               {Compacted}
// send: SLM loads of total[0] and peak[0] (work-item 0).
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2800:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$10.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r78.3<0;0>:ud     r5.7<0>:ud       {I@1}
// send: store (peak, total) of head 0 to partials[...][256..257].
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L9440:
        join (8|M0)                          L12120                                
L9456:
(W)     add (1|M0)               r2.0<1>:d     r78.2<0;1,0>:d    1:w               {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r78.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               r78.4<1>:d    r5.7<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r78.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r78.4<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r127.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($9,$12)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r126.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r63:2   0x0            0x04001584           {A@1,$13} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.0) goto (8|M0)                          L9824                  L9824                
L9640:
(W)     mov (1|M0)               r3.0<1>:ud    0x2824:uw                             
(W)     add (1|M0)               r2.0<1>:d     r78.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2804:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$14.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r78.3<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L9824:
        join (8|M0)                          L12120                                
L9840:
(W)     add (1|M0)               r2.0<1>:d     r78.2<0;1,0>:d    2:w               {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r78.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               r78.4<1>:d    r5.7<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r78.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r78.4<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r127.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$13)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r126.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r65:2   0x0            0x04001584           {A@1,$1} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.1) goto (8|M0)                          L10208                  L10208                
L10024:
(W)     mov (1|M0)               r3.0<1>:ud    0x2828:uw                             
(W)     add (1|M0)               r2.0<1>:d     r78.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2808:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$2.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r78.3<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L10208:
        join (8|M0)                          L12120                                
L10224:
(W)     add (1|M0)               r2.0<1>:d     r78.2<0;1,0>:d    3:w               {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     3:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r78.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               r78.4<1>:d    r5.7<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r78.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r78.4<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r127.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$4)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r126.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r67:2   0x0            0x04001584           {A@1,$5} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.0) goto (8|M0)                          L10592                  L10592                
L10408:
(W)     mov (1|M0)               r3.0<1>:ud    0x282C:uw                             
(W)     add (1|M0)               r2.0<1>:d     r78.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x280C:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$6.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r78.3<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L10592:
        join (8|M0)                          L12120                                
L10608:
(W)     add (1|M0)               r2.0<1>:d     r78.2<0;1,0>:d    4:w               {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     4:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r78.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               r78.4<1>:d    r5.7<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r78.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r78.4<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r127.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($5,$8)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r126.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r69:2   0x0            0x04001584           {A@1,$9} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.1) goto (8|M0)                          L10976                  L10976                
L10792:
(W)     mov (1|M0)               r3.0<1>:ud    0x2830:uw                             
(W)     add (1|M0)               r2.0<1>:d     r78.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2810:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$10.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r78.3<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L10976:
        join (8|M0)                          L12120                                
L10992:
(W)     add (1|M0)               r2.0<1>:d     r78.2<0;1,0>:d    5:w               {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     5:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r78.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               r78.4<1>:d    r5.7<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r78.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r78.4<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r127.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($9,$12)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r126.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r71:2   0x0            0x04001584           {A@1,$13} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.0) goto (8|M0)                          L11360                  L11360                
L11176:
(W)     mov (1|M0)               r3.0<1>:ud    0x2834:uw                             
(W)     add (1|M0)               r2.0<1>:d     r78.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2814:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$14.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r78.3<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L11360:
        join (8|M0)                          L12120                                
L11376:
(W)     add (1|M0)               r2.0<1>:d     r78.2<0;1,0>:d    6:w               {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     6:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r78.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               r78.4<1>:d    r5.7<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r6.0<1>:d     r78.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r78.4<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r127.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$13)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r126.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r73:2   0x0            0x04001584           {A@1,$1} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.1) goto (8|M0)                          L11744                  L11744                
L11560:
(W)     mov (1|M0)               r3.0<1>:ud    0x2838:uw                             
(W)     add (1|M0)               r2.0<1>:d     r78.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2818:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$2.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r78.3<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L11744:
        join (8|M0)                          L12120                                
L11760:
(W)     add (1|M0)               r2.0<1>:d     r78.2<0;1,0>:d    7:w               {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     7:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r3.0<0;1,0>:d     r78.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               r78.0<1>:d    r5.7<0;1,0>:d     258:w               {Compacted,I@1}
(W)     shl (1|M0)               r6.0<1>:d     r78.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r78.0<0;1,0>:ud   30:w              
        addc (8|M0)              r7.0<1>:ud    r127.0<1;1,0>:ud  r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$4)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r126.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r12     r75:2   0x0            0x04001584           {A@1,$5} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.0) goto (8|M0)                          L12120                  L12120                
L11936:
(W)     mov (1|M0)               r3.0<1>:ud    0x283C:uw                             
(W)     add (1|M0)               r2.0<1>:d     r78.0<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x281C:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r79.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$6.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r78.3<0;0>:ud     r5.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x2t.a64
// End of thread.
L12120:
        join (8|M0)                          L12136                                
L12136:
(W)     mov (8|M0)               r127.0<1>:f   r77.0<1;1,0>:f                   {Compacted}
// send: end of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L12160:
(W)     mov (16|M0)              null<1>:ud    0x7ED5201D:ud                             
(W)     mov (16|M0)              null<1>:ud    0x8B32349F:ud                             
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
