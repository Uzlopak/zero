// qsa_keys_nvfp4: QSA indexer keys and queries for a run of tokens, in the NVFP4 cache mode (source of truth;
// bootstrapped from ../qsa_keys_nvfp4.cl; see src/qwen4/reference/qwen4_qsa.hpp and qsa_keys, whose structure this keeps). Grid x =
// token t of the run; 128 work-items = 16 subgroups, work-item i owning dimension i of the 128-wide heads. The raw key
// goes to keys[position] (FP32); rows: the four query heads (only when the token selects), then the pooled key of the
// block it completes; each row is RMS-normed (q_norm or k_norm) and its first `rope` dimensions rotated with the
// precise pow and sincos, which the compiler inlines from its math library (the long blocks below). What differs from
// qsa_keys: the cos and sin of the two angles (the heads' position * frequency, the pooled key's start * frequency) are
// computed once, before the row loop, in a two-trip loop that holds the library's code once; the result is rounded to
// E4M3 (e4m3_encode: nearest, ties to even, saturating at 448, NaN 0x7F) once for both kinds of row. A query head goes
// back to q as the float of its E4M3 code, a pooled key to pooled[block * 128 + i] as the code byte.
// SIMD8, stateful 32-bit addressing (the arguments are surface-state offsets, loaded into a0.0 / a0.2 before each
// access; step[0..1] is read once through its 64-bit pointer first), no scratch.
// SLM: partial [2][16] at 0x0 (row parity b at b * 64), normed [2][128] at 0x80 (b at 0x80 + b * 512).
// Registers: step pointer r5.4-5, rope r5.6, blocks r5.7; surface offsets q r6.3, k r6.4, keys r6.5, pooled r6.6,
// q_norm r6.7, k_norm r7.0, step r7.1, the math library's constant table r7.2. r29 thread payload (r29.1 group x = t);
// i r32. step: first r34.0, tokens r34.1, epsilon r33.0, base r33.1; t r30.5, position r30.4, t * 128 r30.3,
// from r30.2 (then the row r), rows r30.1; partner r35, frequency r36. The sincos constants in r33, r37, r7 and r38
// (set before the angle loop); the angle index a in r37.6.
// Prologue: dispatch delivers per-thread ids in r1-r3 and the arguments in r5-r7 by the reads below.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x60:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
// Keep the first arguments in r4.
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
// send: cross-thread payload: the arguments (step pointer, rope, blocks, surface offsets) into r5-r6.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$2.src}
// send: cross-thread payload: the remaining surface offsets into r7.
(W)     send.dc0 (8|M0)          r7       r127    null:0  0x0            0x021842FD           {A@1,$3} // wr:1h+0, rd:1; oword aligned block read x2
// Keep the thread payload in r29; cr0 float-mode bits as the compiler sets them.
(W)     mov (8|M0)               r29.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2)                
// t = group x; send: load step[0..1] (first, tokens) into r34 (a 64-bit load); t >= tokens exits (L15360).
(W)     mov (2|M0)               r2.0<1>:ud    r5.4<1;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r30.5<1>:d    r29.1<0;1,0>:d                   {I@3}
(W)     send.ugm (1|M0)          r34      r2      null:0  0x0            0x02109580           {A@2,$4} // wr:1+0, rd:1; load.ugm.d32x2t.a64
        sync.nop                             null                             {Compacted,$4.dst}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r30.5<0;1,0>:ud   r34.1<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L15360                  L15360                
// position = first + t. Select flags: f1.1 = this token completes a block ((position & 3) == 3), f0.0 = it selects
// ((position + 1) / 4 > blocks); from = f0.0 ? 0 : 4 and rows = f1.1 ? 5 : 4 (r30.2, r30.1).
L432:
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r7.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r30.4<1>:d    r34.0<0;1,0>:d    r30.5<0;1,0>:d  
(W)     add3 (1|M0)              r3.2<1>:d     r34.0<0;0>:d      r30.5<0;0>:d      1:w               {$1.dst}
(W)     mov (1|M0)               r2.0<1>:ud    8:w                              
(W)     shl (1|M0)               r30.3<1>:d    r30.5<0;1,0>:d    7:w              
        mov (8|M0)               r32.0<1>:d    r1.0<1;1,0>:uw                  
(W)     and (1|M0)               r17.7<1>:d    r30.4<0;1,0>:d    3:w               {I@5}
(W)     shr (1|M0)               r33.6<1>:ud   r3.2<0;1,0>:ud    2:w               {I@5}
// send: load step[2..3] (epsilon, base) into r3 (kept in r33.0-1).
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22109500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:d   r30.3<0;1,0>:d    r32.0<1;1,0>:d  
(W)     cmp (1|M0)    (eq)f1.1   null<1>:d     r17.7<0;1,0>:d    3:w              
(W)     cmp (1|M0)    (gt)f0.0   null<1>:ud    r33.6<0;1,0>:ud   r5.7<0;1,0>:ud  
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:hf    0.0:hf                             
(W)     mov (1|M0)               r4.1<1>:hf    0x5:hf                             
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w              
(W&f0.0) sel (1|M0)              r5.0<2>:b     r4.0<0;1,0>:w     4:w               {F@2}
(W&f1.1) sel (1|M0)              r5.2<2>:b     r4.1<0;1,0>:w     4:w               {F@1}
// send: load k[t * 128 + i] into r4.
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     shl (1|M0)               r2.0<1>:d     r30.4<0;1,0>:d    7:w               {Compacted,$5.src}
(W)     mov (1|M0)               r30.2<1>:d    r5.0<0;1,0>:ub                  
(W)     mov (1|M0)               r30.1<1>:d    r5.2<0;1,0>:ub                  
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r32.0<1;1,0>:d   {I@4}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r30.2<0;1,0>:d    r30.1<0;1,0>:d   {I@3}
        shl (8|M0)               r31.0<1>:d    acc0.0<1;1,0>:d   2:w              
(W)     mov (2|M0)               r33.0<1>:f    r3.0<1;1,0>:f                    {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,I@1}
// send: store keys[position * 128 + i] = k (r4).
        send.ugm (8|M0)          null     r31     r4:1    a0.0        0x22000504           {ExBSO,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
// from == rows: no rows, exit before the pow.
(f0.0)  goto (8|M0)                          L15360                  L15360                
L896:
// half = rope / 2; partner = i < half ? i + half : i - half (r35); pair = i < half ? i : i - half. f1.0 = i < rope;
// lanes i >= rope get frequency 0.
(W)     shr (1|M0)               r2.0<1>:ud    r5.6<0;1,0>:ud    1:w              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.6<0;1,0>:ud    r32.0<1;1,0>:ud 
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    r32.0<1;1,0>:ud  {I@2}
        add (8|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r32.0<1;1,0>:d   {Compacted,F@1}
        add (8|M0)               r105.0<1>:d   r32.0<1;1,0>:d    -r2.0<0;1,0>:d   {Compacted}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.6<0;1,0>:ud    r32.0<1;1,0>:ud 
(W)     mov (1|M0)               r30.7<1>:f    -0.0:f                               {Compacted}
(W)     mov (1|M0)               r30.6<1>:f    0x7FFFFF:f                              
(W)     mov (1|M0)               r30.0<1>:uw   f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  sel (8|M0)               r35.0<1>:d    r3.0<1;1,0>:d     r105.0<1;1,0>:d  {I@3}
(f1.0)  goto (8|M0)                          L1064                  L1064                
L1040:
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1064                  L7504                
L1064:
        join (8|M0)                          L7504                                
// frequency = pow(base, -2 pair / rope) (r36): the exponent first (-2 pair as a float, divided by rope with the
// correctly rounded float division: math.inv and corrections).
L1080:
(W)     mov (1|M0)               f1.1<1>:uw    r30.0<0;1,0>:uw                  {I@5}
(W)     mov (1|M0)               r5.0<1>:f     r5.6<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r5.2<1>:f     0x4F800000:f                               {Compacted}
(W)     and (1|M0)    (eq)f0.1   r5.1<1>:d     r5.0<0;1,0>:d     2139095040:d               {F@2}
(f1.1)  sel (8|M0)               r2.0<1>:d     r32.0<1;1,0>:d    r105.0<1;1,0>:d 
        mov (8|M0)               r3.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@1}
(W)     and (1|M0)               r2.0<1>:d     r5.0<0;1,0>:d     8388607:d               {F@1}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r5.1<0;1,0>:ud    0x64000000:ud             
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<0;1,0>:d     0:w               {I@2}
(W&f0.1) sel (1|M0)              r6.0<1>:f     r5.2<0;1,0>:f     1.0:f              
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -2.0:f               {Compacted}
(W&~f1.0) sel (1|M0)             r7.3<1>:f     r6.0<0;1,0>:f     0x2F800000:f               {F@2}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r5.1<0;1,0>:d     0:w              
(W)     mul (1|M0)               r7.4<1>:f     r5.0<0;1,0>:f     r7.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r33.1<0;1,0>:d    -1065350751:d              
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r8.0<1>:f     r7.4<0;1,0>:f                    {$7}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r8.0<0;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.3<0;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r5.0<0;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r64.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r64.0<1;1,0>:d    987371264:d               {F@1}
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r64.0<1;1,0>:d    969974724:d              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r64.0<1;1,0>:d    998371128:d              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r64.0<1;1,0>:d    992228577:d              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r64.0<1;1,0>:d    1030953463:d              
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    0x9A1:uw             
(~f0.1) goto (8|M0)                          L1520                  L1520                
L1488:
        mov (8|M0)               r36.0<1>:f    0x3F7FFFFF:f                              
        goto (8|M0)                          L1520                  L7504                
L1520:
        join (8|M0)                          L7504                                
L1536:
        mov (8|M0)               r86.0<1>:f    (abs)r64.0<1;1,0>:f              {Compacted}
(W)     and (1|M0)               r4.1<1>:d     r33.1<0;1,0>:d    8323072:d               {$6.src}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r86.0<1;1,0>:ud   0x7F7FFFFF:ud              {F@1}
(W)     add (1|M0)               r5.0<1>:d     r4.1<0;1,0>:d     65536:d               {I@2}
(W)     add (1|M0)               r2.0<1>:d     r33.1<0;1,0>:d    2139095040:d              
(W)     mov (1|M0)               r6.0<1>:d     20:w                              
(W)     mov (1|M0)               a0.0<1>:ud    r7.2<0;1,0>:d                    {A@1}
(W)     shr (1|M0)               r8.0<1>:ud    r5.0<0;1,0>:ud    17:w               {I@4}
(~f0.1) cmp (8|M0)    (gt)f0.1   null<1>:d     r2.0<0;1,0>:d     -16777218:d               {I@4}
(W)     mad (1|M0)               r2.0<1>:ud    r6.0<0;0>:w       r8.0<0;0>:d       12:w               {I@2}
(W)     and (1|M0)               r33.5<1>:d    r33.1<0;1,0>:d    8388607:d              
// send: load a three-float log2 table entry (d32x3t) at const_table + 0x14 + 12 * index into r9.
(W)     send.ugm (1|M0)          r9       r2      null:0  a0.0        0x2210A500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32x3t.a32.bss[a0.0]
(W)     mov (1|M0)               r33.3<1>:d    1065353216:d                              
(W)     mov (1|M0)               r12.0<1>:d    1073725440:d                              
(W)     bfn.0xF8 (1|M0)          r3.1<1>:ud    r33.1<0;0>:ud     r30.6<0;0>:ud     r33.3<0>:ud      {I@2} // s0&s1|s2
(W)     bfn.0xE0 (1|M0)          r7.3<1>:ud    r33.5<0;0>:ud     r33.3<0;0>:ud     r12.0<0>:d       {I@2} // (s0|s1)&s2
(W)     shr (1|M0)               r33.4<1>:ud   r33.1<0;1,0>:ud   23:w              
(W)     add (1|M0)               r7.4<1>:f     r3.1<0;1,0>:f     -r7.3<0;1,0>:f   {A@2}
(W)     add (1|M0)               r3.2<1>:d     r33.4<0;1,0>:d    -127:w               {I@1}
(W)     add (1|M0)               r3.0<1>:d     r33.1<0;1,0>:d    1081999360:d              
(W)     mov (1|M0)               r4.0<1>:f     r3.2<0;1,0>:d                    {Compacted,I@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:d     r3.0<0;1,0>:d     2147221505:d               {I@1}
(W)     mul (1|M0)               r3.2<1>:f     r4.0<0;1,0>:f     0x3805FDF4:f               {F@1}
(W)     mul (1|M0)               r3.1<1>:f     r4.0<0;1,0>:f     0x3F317000:f              
(W)     mul (1|M0)               r9.3<1>:f     r9.2<0;1,0>:f     r7.3<0;1,0>:f    {$8.dst}
(W)     mul (1|M0)               r4.2<1>:f     r7.4<0;1,0>:f     r9.2<0;1,0>:f   
(W)     add (1|M0)               r10.3<1>:f    r9.3<0;1,0>:f     -1.0:f               {Compacted,F@2}
(W)     mov (2|M0)               r10.0<1>:ud   r9.0<1;1,0>:ud                  
(W)     add (1|M0)               r4.3<1>:f     r4.2<0;1,0>:f     r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r4.1<1>:f     r10.0<0;1,0>:f    r10.3<0;1,0>:f   {I@1}
(W)     mul (1|M0)               r4.4<1>:f     r4.3<0;1,0>:f     0.25:f               {F@2}
(W)     mul (1|M0)               r2.1<1>:f     r4.3<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     -r4.4<0;1,0>:f    0x3EAAAAAB:f               {F@2}
(W)     add (1|M0)               r8.2<1>:f     r3.2<0;1,0>:f     r10.1<0;1,0>:f  
(W)     mul (1|M0)               r6.0<1>:f     r4.3<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@2}
(W&~f1.0) sel (1|M0)             r7.4<1>:d     r4.2<0;1,0>:d     0:w              
(W)     add (1|M0)               r2.0<1>:f     r6.0<0;1,0>:f     -0.5:f               {Compacted,F@1}
(W)     add (1|M0)               r8.1<1>:f     r3.1<0;1,0>:f     r4.1<0;1,0>:f   
(W)     mul (1|M0)               r8.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@2}
(W&f1.0) sel (1|M0)              r5.0<1>:d     r4.2<0;1,0>:d     0:w              
(W)     add (1|M0)               r7.3<1>:f     r8.2<0;1,0>:f     r8.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r33.2<1>:f    r8.1<0;1,0>:f     r7.4<0;1,0>:f    {I@2}
(W)     add (1|M0)               r7.3<1>:f     r7.3<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,A@1}
        mul (8|M0)               acc0.0<1>:f   r64.0<1;1,0>:f    4097.0:f              
(W)     add (1|M0)               r6.0<1>:f     r33.2<0;1,0>:f    r7.3<0;1,0>:f    {F@2}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r64.0<1;1,0>:f  {Compacted}
(W)     mul (1|M0)               r2.0<1>:f     r6.0<0;1,0>:f     4097.0:f               {F@2}
        add (8|M0)               r89.0<1>:f    acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
(W)     add (1|M0)               r2.1<1>:f     r6.0<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@2}
        add (8|M0)               r101.0<1>:f   r64.0<1;1,0>:f    -r89.0<1;1,0>:f  {Compacted,F@2}
(W)     add (1|M0)               r7.1<1>:f     r2.1<0;1,0>:f     -r2.0<0;1,0>:f   {Compacted,F@2}
        mul (8|M0)               r104.0<1>:f   r89.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r3.0<1>:f     (abs)r104.0<1;1,0>:f             {Compacted,F@1}
(~f0.1) cmp (8|M0)    (gt)f0.1   null<1>:ud    r3.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(f0.1)  goto (8|M0)                          L2656                  L2656                
L2312:
        mul (8|M0)               acc0.0<1>:f   r104.0<1;1,0>:f   1.442695e+00:f              
(W)     add (1|M0)               r2.0<1>:f     r33.2<0;1,0>:f    -r7.1<0;1,0>:f  
        add (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
(W)     add (1|M0)               r3.0<1>:f     r7.3<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,A@2}
        add (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r101.0<1;1,0>:f   r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r101.0<1;1,0>:f   r3.0<0;1,0>:f    {Compacted,F@3}
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   0x3F317200:f              
        mul (8|M0)               r9.0<1>:f     r89.0<1;1,0>:f    r3.0<0;1,0>:f    {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc2.0<1>:f   r104.0<1;1,0>:f   -acc3.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     acc1.0<1;1,0>:f  {F@4}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   -acc0.0<1;1,0>:f
        shl (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    23:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   0x3C07D9FE:f              
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3D2B8392:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3E2AACAC:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   0x3EFFFF34:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   9.999999e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               r36.0<1>:d    r12.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L2656                  L7504                
L2656:
        join (8|M0)                          L7504                                
// Special operands (zero, infinite or NaN base or exponent, negative base, integral exponents) branch off here; their
// results come from small constant tables.
L2672:
        add (8|M0)               r3.0<1>:d     r86.0<1;1,0>:d    -2139095040:d              
        shr (8|M0)               r2.0<1>:ud    r64.0<1;1,0>:ud   23:w              
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<1;1,0>:ud    0xC0000000:ud              {I@2}
(W)     and (1|M0)               r33.2<1>:d    r33.4<0;1,0>:d    255:w              
        and (8|M0)               r109.0<1>:d   r64.0<1;1,0>:d    8388607:d              
        and (8|M0)               r88.0<1>:d    r2.0<1;1,0>:d     255:w               {Compacted,I@4}
(~f0.1) goto (8|M0)                          L2824                  L2824                
L2776:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r8.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L2824                  L3152                
L2824:
        join (8|M0)                          L3152                                
L2840:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r86.0<1;1,0>:ud   0x4B7FFFFF:ud             
(~f1.1) goto (8|M0)                          L2920                  L2920                
L2872:
(W)     mov (1|M0)               r2.0<2>:b     2:w                              
        mov (8|M0)               r8.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L2920                  L3152                
L2920:
        join (8|M0)                          L3152                                
L2936:
        add (8|M0)               r2.0<1>:d     r86.0<1;1,0>:d    8388608:d              
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    23:w               {I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     31:w               {Compacted,I@1}
        shl (8|M0)               r106.0<1>:d   r86.0<1;1,0>:d    acc0.0<1;1,0>:d 
        and (8|M0)    (eq)f1.0   null<1>:d     r106.0<1;1,0>:d   8388607:d               {I@1}
(f1.0)  goto (8|M0)                          L3072                  L3072                
L3024:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r8.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L3072                  L3152                
L3072:
        join (8|M0)                          L3152                                
L3088:
        and (8|M0)    (eq)f1.1   null<1>:d     r106.0<1;1,0>:d   8388608:d              
(W)     mov (1|M0)               r2.0<1>:hf    0x2:hf                              {I@4}
(f1.1)  sel (8|M0)               r3.0<2>:b     r2.0<0;1,0>:w     1:w               {F@1}
        mov (8|M0)               r8.0<1>:b     r3.0<2;1,0>:b                    {I@1}
L3152:
        join (8|M0)                          L7504                                
L3168:
(W)     cmp (8|M0)    (ne)f1.1   null<1>:d     r33.2<0;1,0>:d    127:w              
(W)     and (1|M0)               r2.0<1>:d     r33.1<0;1,0>:d    -2139095041:d              
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r64.0<1;0>:ud     r30.6<0;0>:ud     r88.0<1>:ud      // s0&s1|s2
(W&~f1.1) cmp (8|M0)  (ne)f1.1   null<1>:d     r2.0<0;1,0>:d     0:w               {I@2}
(f1.1)  cmp (8|M0)    (ne)f1.1   null<1>:d     r3.0<1;1,0>:d     0:w               {I@2}
(f1.1)  goto (8|M0)                          L3312                  L3312                
L3264:
        add (8|M0)               r4.0<1>:f     r64.0<1;1,0>:f    r33.1<0;1,0>:f   {Compacted}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r33.3<0;0>:ud     r4.0<1;0>:ud      r30.7<0>:ud      {F@1} // s0|s1&s2
        mul (8|M0)               r36.0<1>:f    r2.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,I@1}
        goto (8|M0)                          L3312                  L7504                
L3312:
        join (8|M0)                          L7504                                
L3328:
(W)     cmp (8|M0)    (ne)f1.0   null<1>:d     r33.2<0;1,0>:d    255:w              
        cmp (8|M0)    (ne)f0.1   null<1>:d     r88.0<1;1,0>:d    255:w              
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(W&~f1.0) cmp (8|M0)  (eq)f1.0   null<1>:d     r33.5<0;1,0>:d    0:w              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r109.0<1;1,0>:d   0:w              
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f0.1)  sel (8|M0)               r4.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r4.0<1;1,0>:uw   {I@1}
(f0.1)  goto (8|M0)                          L3496                  L3496                
L3472:
        add (8|M0)               r36.0<1>:f    r64.0<1;1,0>:f    r33.1<0;1,0>:f   {Compacted}
        goto (8|M0)                          L3496                  L7504                
L3496:
        join (8|M0)                          L7504                                
L3512:
(W)     cmp (8|M0)    (ne)f1.1   null<1>:f     r33.1<0;1,0>:f    0.0:f              
(W)     shr (1|M0)               r17.3<1>:ud   r33.1<0;1,0>:ud   31:w              
        mov (8|M0)               r82.0<1>:d    r8.0<1;1,0>:ub                  
(f1.1)  goto (8|M0)                          L3992                  L3992                
L3576:
        and (8|M0)               acc0.0<1>:d   r82.0<1;1,0>:d    r17.3<0;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r7.2<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        cmp (8|M0)    (gt)f1.0   null<1>:d     r64.0<1;1,0>:d    -1:w              
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@2}
(W)     mul (1|M0)               r7.1<1>:f     r33.1<0;1,0>:f    r33.1<0;1,0>:f  
        sync.nop                             null                             {Compacted,I@1}
// send: per-lane load from the library's constant table into r103.
        send.ugm (8|M0)          r103     r2      null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L3952                  L3952                
L3712:
        sync.nop                             null                             {Compacted,$9.src}
(W)     and (1|M0)    (eq)f1.0   r2.0<1>:d     r7.1<0;1,0>:d     2139095040:d               {F@1}
(W)     mov (1|M0)               r2.1<1>:ud    0x4F800000:ud                             
(W)     and (1|M0)               r6.0<1>:d     r7.1<0;1,0>:d     8388607:d              
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x64000000:ud              {I@3}
(W&f1.0) sel (1|M0)              r3.0<1>:f     r2.1<0;1,0>:f     1.0:f               {I@3}
(W&~f0.1) sel (1|M0)             r4.0<1>:f     r3.0<0;1,0>:f     0x2F800000:f               {F@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r6.0<0;1,0>:d     0:w               {A@1}
(W)     mul (1|M0)               r4.1<1>:f     r7.1<0;1,0>:f     r4.0<0;1,0>:f    {Compacted}
(W)     math.inv (1|M0)          r5.0<1>:f     r4.1<0;1,0>:f                    {@1,$10}
(W&~f0.1) cmp (8|M0)  (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     0:w              
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               acc0.0<1>:f   r5.0<0;1,0>:f     r103.0<1;1,0>:f  {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<0;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r103.0<1;1,0>:f   r7.1<0;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r36.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L3952                  L7504                
L3952:
        join (8|M0)                          L3992                                
L3968:
        mul (8|M0)               r36.0<1>:f    r7.1<0;1,0>:f     r103.0<1;1,0>:f  {Compacted,$9.dst}
        goto (8|M0)                          L3992                  L7504                
L3992:
        join (8|M0)                          L7504                                
L4008:
        cmp (8|M0)    (ne)f1.1   null<1>:d     r88.0<1;1,0>:d    255:w               {A@2}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(~f1.0) cmp (8|M0)    (ne)f1.0   null<1>:d     r82.0<1;1,0>:d    0:w              
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r33.1<0;1,0>:f    -1.0:f               {A@1}
(f1.0)  goto (8|M0)                          L7424                  L7424                
L4080:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r88.0<1;1,0>:d    255:w               {F@1}
(f1.0)  cmp (8|M0)    (ne)f1.0   null<1>:d     r33.2<0;1,0>:d    255:w              
(f1.0)  goto (8|M0)                          L4552                  L4552                
L4128:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r33.2<0;1,0>:ud   0x7F:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:d     r64.0<1;1,0>:d    -1:w              
(f1.0)  goto (8|M0)                          L4496                  L4496                
L4176:
(f1.1)  goto (8|M0)                          L4288                  L4288                
L4192:
        and (8|M0)               acc0.0<1>:d   r82.0<1;1,0>:d    r17.3<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r7.2<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2436:w               {I@1}
// send: per-lane load from the constant table into r36.
        send.ugm (8|M0)          r36      r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        goto (8|M0)                          L4288                  L7504                
L4288:
        join (8|M0)                          L4496                                
L4304:
        and (8|M0)               acc0.0<1>:d   r82.0<1;1,0>:d    r17.3<0;1,0>:d  
(W)     mov (1|M0)               a0.0<1>:ud    r7.2<0;1,0>:d                    {A@1}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:f     (abs)r33.1<0;1,0>:f  inf:f           
        or (8|M0)                r4.0<1>:d     r4.0<1;1,0>:d     2408:w               {I@1}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mul (1|M0)               r2.0<1>:f     r33.1<0;1,0>:f    r33.1<0;1,0>:f   {$9.src}
        sync.nop                             null                             {Compacted,I@1}
// send: per-lane load from the constant table into r8.
        send.ugm (8|M0)          r8       r4      null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r64.0<1;1,0>:f   {Compacted,F@1}
(f0.1)  mov (8|M0)               r3.0<1>:f     inf:f                              
        sync.allwr                           ($11,$12)                
        mul (8|M0)               r36.0<1>:f    r3.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@1}
        goto (8|M0)                          L4496                  L7504                
L4496:
        join (8|M0)                          L4552                                
L4512:
        mul (8|M0)               acc0.0<1>:f   r64.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted}
(~f1.1) sel (8|M0)               r36.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {$11.dst}
        goto (8|M0)                          L4552                  L7504                
L4552:
        join (8|M0)                          L7424                                
L4568:
        sync.nop                             null                             {Compacted,$11.src}
(W)     cmp (1|M0)    (gt)f0.1   r2.0<1>:f     r33.1<0;1,0>:f    0.0:f               {$9.src}
(W)     mov (1|M0)               r3.0<1>:d     -r2.0<0;1,0>:d                   {F@1}
        or (8|M0)     (eq)f1.1   null<1>:d     r82.0<1;1,0>:d    r3.0<0;1,0>:d    {I@1}
(~f1.1) goto (8|M0)                          L4664                  L4664                
L4640:
        mov (8|M0)               r36.0<1>:f    qnan(0x0):f                               {Compacted,$11.dst}
        goto (8|M0)                          L4664                  L7504                
L4664:
        join (8|M0)                          L7424                                
// The extended-precision path: log2 of |base| (scaled by 2^64 when subnormal) from table entries indexed by its
// mantissa, in two parts.
L4680:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r33.2<0;1,0>:d    0:w              
(W)     mul (1|M0)               r2.0<1>:f     (abs)r33.1<0;1,0>:f  0x5F800000:f            {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.2<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r17.6<1>:f    0x807FFFFF:f                              
(W&f1.1) sel (1|M0)              r4.0<1>:f     r2.0<0;1,0>:f     (abs)r33.1<0;1,0>:f {F@2}
(W)     and (1|M0)               r3.0<1>:d     r4.0<0;1,0>:d     7864320:d               {F@1}
(W)     bfn.0xF8 (1|M0)          r17.2<1>:ud   r4.0<0;0>:ud      r17.6<0;0>:ud     r33.3<0>:ud      // s0&s1|s2
(W)     add (1|M0)               r4.1<1>:d     r3.0<0;1,0>:d     524288:d               {I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r4.1<0;1,0>:ud    20:w               {I@1}
(W)     shl (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:ud    r5.1<0;1,0>:d     924:w               {I@1}
// send: load a table constant (d32x1t) into r8.
(W)     send.ugm (1|M0)          r8       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     shl (1|M0)               r6.0<1>:d     r5.0<0;1,0>:d     3:w               {Compacted,$13.src}
(W)     mov (1|M0)               r5.0<1>:f     (abs)r4.0<0;1,0>:f               {Compacted,I@1}
(W)     mov (1|M0)               r17.5<1>:f    r8.0<0;1,0>:f                    {Compacted,$13.dst}
(W)     add (1|M0)               r8.0<1>:ud    r6.0<0;1,0>:d     960:w               {F@1}
(W)     mul (1|M0)               r7.3<1>:f     r17.5<0;1,0>:f    r17.2<0;1,0>:f  
        sync.nop                             null                             {Compacted,I@1}
// send: load two table constants (d32x2t) into r11.
(W)     send.ugm (1|M0)          r11      r8      null:0  a0.0        0x22109500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     and (1|M0)               r2.0<1>:d     r7.3<0;1,0>:d     1966080:d               {F@1}
(W)     add (1|M0)               r7.4<1>:d     r2.0<0;1,0>:d     131072:d               {I@1}
(W)     shr (1|M0)               r3.0<1>:ud    r7.4<0;1,0>:ud    18:w               {I@1}
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r2.0<1>:d     r3.0<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r9.0<1>:ud    r3.1<0;1,0>:d     1032:w               {I@2}
(W)     add (1|M0)               r12.0<1>:ud   r2.0<0;1,0>:d     1068:w               {I@2}
// send: load a table constant (d32x1t) into r10.
(W)     send.ugm (1|M0)          r10      r9      null:0  a0.0        0x22108500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r3.0<1>:d     r5.0<0;1,0>:d     -1060634624:d              
(W)     mov (2|M0)               r17.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$14.dst}
(W)     mov (1|M0)               r17.4<1>:f    r10.0<0;1,0>:f                   {Compacted,$15.dst}
// send: load two table constants (d32x2t) into r10.
(W)     send.ugm (1|M0)          r10      r12     null:0  a0.0        0x22109500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W)     mul (1|M0)               r4.1<1>:f     r7.3<0;1,0>:f     r17.4<0;1,0>:f  
(W)     asr (1|M0)               r7.3<1>:d     r3.0<0;1,0>:d     23:w               {Compacted,A@1}
(W)     and (1|M0)               r4.2<1>:d     r4.1<0;1,0>:d     507904:d              
(W)     add (1|M0)               r5.1<1>:d     r4.2<0;1,0>:d     16384:w               {I@1}
(W)     shr (1|M0)               r6.1<1>:ud    r5.1<0;1,0>:ud    15:w               {I@1}
(W)     mov (1|M0)               r5.2<1>:hf    -qnan(0x1C0):hf                              {I@1}
(W)     shl (1|M0)               r2.1<1>:d     r6.1<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r6.1<0;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r13.0<1>:ud   r2.1<0;1,0>:d     1140:w               {I@2}
(W)     add (1|M0)               r15.0<1>:ud   r9.0<0;1,0>:d     1208:w               {I@2}
// send: load a table constant (d32x1t) into r14.
(W)     send.ugm (1|M0)          r14      r13     null:0  a0.0        0x22108500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
// send: load two table constants (d32x2t) into r16.
(W)     send.ugm (1|M0)          r16      r15     null:0  a0.0        0x22109500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32x2t.a32.bss[a0.0]
(W&f1.1) sel (1|M0)              r3.1<1>:d     r5.2<0;1,0>:w     0:w               {F@1}
(W)     add (1|M0)               r8.0<1>:d     r7.3<0;1,0>:d     r3.1<0;1,0>:d    {I@1}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (1|M0)               r15.2<1>:f    r8.0<0;1,0>:d                    {Compacted,I@1}
        and (8|M0)               acc0.0<1>:d   r82.0<1;1,0>:d    r17.3<0;1,0>:d  
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (1|M0)               r13.5<1>:f    r17.0<0;1,0>:f    r15.2<0;1,0>:f   {F@1}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w              
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     2408:w               {I@1}
// send: per-lane load from the constant table into r36.
        send.ugm (8|M0)          r36      r8      null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (2|M0)               r15.0<1>:f    r10.0<1;1,0>:f                   {Compacted,$0.dst}
(W)     add (1|M0)               r13.4<1>:f    r13.5<0;1,0>:f    r15.0<0;1,0>:f   {F@1}
(W)     mov (1|M0)               r13.7<1>:f    r14.0<0;1,0>:f                   {Compacted,$1.dst}
(W)     mov (2|M0)               r13.0<1>:f    r16.0<1;1,0>:f                   {Compacted,$2.dst}
(W)     mul (1|M0)               r13.6<1>:f    r4.1<0;1,0>:f     r13.7<0;1,0>:f   {F@2}
(W)     add (1|M0)               r13.3<1>:f    r13.4<0;1,0>:f    r13.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r13.2<1>:f    r13.6<0;1,0>:f    0xBFB88000:f               {F@2}
(W)     add (1|M0)               r33.5<1>:f    r13.3<0;1,0>:f    r13.2<0;1,0>:f   {F@1}
(W)     shr (1|M0)               r2.0<1>:ud    r33.5<0;1,0>:ud   23:w               {F@1}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r108.0<1>:d   r3.0<0;1,0>:d     r88.0<1;1,0>:d   {Compacted,I@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r108.0<1;1,0>:ud  0x109:uw              {I@1}
(f0.1)  goto (8|M0)                          L5688                  L5688                
L5568:
        xor (8|M0)               r2.0<1>:d     r33.5<0;1,0>:d    r64.0<1;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r7.2<0;1,0>:d                    {A@1}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    29:w               {I@2}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     4:w               {Compacted,I@1}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2396:w              
// send: per-lane load from the constant table into r3.
        send.ugm (8|M0)          r3       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    acc0.0<1;1,0>:f  {$11.dst}
        goto (8|M0)                          L5688                  L7504                
L5688:
        join (8|M0)                          L7424                                
L5704:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r108.0<1;1,0>:ud  0xC0:uw             
(~f1.0) goto (8|M0)                          L7424                  L7504                
L5736:
(W)     mul (1|M0)               r9.0<1>:f     r17.5<0;1,0>:f    r17.4<0;1,0>:f  
(W)     add (1|M0)               r2.0<1>:f     r15.2<0;1,0>:f    -r13.5<0;1,0>:f 
// exp2 of exponent * log2(base): split into an integer part and a 1/128 fraction.
(W)     add (1|M0)               r3.1<1>:f     r13.5<0;1,0>:f    -r13.4<0;1,0>:f 
(W)     mul (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     r13.7<0;1,0>:f   {Compacted,F@3}
(W)     add (1|M0)               r3.0<1>:f     r17.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r4.0<1>:f     r15.0<0;1,0>:f    r3.1<0;1,0>:f    {Compacted,F@3}
(W)     mul (1|M0)               r2.0<1>:f     r17.2<0;1,0>:f    4097.0:f              
(W)     mul (1|M0)               r10.3<1>:f    r10.0<0;1,0>:f    4097.0:f               {F@4}
(W)     add (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r2.1<1>:f     r2.0<0;1,0>:f     -r17.2<0;1,0>:f  {F@3}
(W)     add (1|M0)               r3.0<1>:f     r10.3<0;1,0>:f    -r10.0<0;1,0>:f  {Compacted,F@3}
(W)     add (1|M0)               r4.1<1>:f     r13.4<0;1,0>:f    -r13.3<0;1,0>:f 
(W)     add (1|M0)               r10.1<1>:f    r2.0<0;1,0>:f     -r2.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r4.0<1>:f     r10.3<0;1,0>:f    -r3.0<0;1,0>:f   {Compacted,F@3}
(W)     add (1|M0)               r5.0<1>:f     r13.0<0;1,0>:f    r4.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r10.2<1>:f    r17.2<0;1,0>:f    -r10.1<0;1,0>:f  {F@3}
(W)     mul (1|M0)               r4.2<1>:f     r10.1<0;1,0>:f    r4.0<0;1,0>:f    {F@3}
(W)     add (1|M0)               r4.1<1>:f     r10.0<0;1,0>:f    -r4.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r6.0<1>:f     r5.1<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@4}
(W)     add (1|M0)               r5.0<1>:f     r4.2<0;1,0>:f     -r13.6<0;1,0>:f  {F@3}
(W)     mul (1|M0)               r5.1<1>:f     r10.2<0;1,0>:f    r4.0<0;1,0>:f   
(W)     mul (1|M0)               r6.1<1>:f     r10.1<0;1,0>:f    r4.1<0;1,0>:f    {F@4}
(W)     add (1|M0)               r7.3<1>:f     r17.1<0;1,0>:f    r6.0<0;1,0>:f    {F@4}
(W)     add (1|M0)               r6.0<1>:f     r5.1<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@3}
(W)     mul (1|M0)               r2.0<1>:f     r10.2<0;1,0>:f    r4.1<0;1,0>:f   
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r8.0<1>:f     r15.1<0;1,0>:f    r7.3<0;1,0>:f    {F@3}
(W)     add (1|M0)               r7.3<1>:f     r6.1<0;1,0>:f     r6.0<0;1,0>:f    {F@3}
(W)     add (1|M0)               r33.4<1>:f    r13.1<0;1,0>:f    r8.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.1<1>:f     r2.0<0;1,0>:f     r7.3<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.0<1>:f     r13.3<0;1,0>:f    -r33.5<0;1,0>:f 
(W)     add (1|M0)               r8.5<1>:f     r13.2<0;1,0>:f    r8.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.4<1>:f     r13.2<0;1,0>:f    r8.0<0;1,0>:f    {F@2}
(W)     mul (1|M0)               r3.0<1>:f     r8.5<0;1,0>:f     0x3DAB1EA1:f               {F@2}
(W)     add (1|M0)               r6.0<1>:f     r8.4<0;1,0>:f     r8.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.2<1>:f     -r3.0<0;1,0>:f    0x3E246F69:f               {F@2}
(W)     add (1|M0)               r2.0<1>:f     r33.4<0;1,0>:f    r6.0<0;1,0>:f    {Compacted,F@2}
(W)     mul (1|M0)               r9.0<1>:f     r8.5<0;1,0>:f     r8.2<0;1,0>:f    {F@2}
(W)     mov (1|M0)               a0.0<1>:ud    r7.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r11.0<1>:f    r9.0<0;1,0>:f     0xBEB1C35D:f               {F@1}
(W)     mul (1|M0)               r5.0<1>:f     r8.5<0;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r12.0<1>:f    r5.0<0;1,0>:f     8.941205e-04:f               {F@1}
(W)     mul (1|M0)               r6.1<1>:f     r8.5<0;1,0>:f     r12.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r2.1<1>:f     r33.5<0;1,0>:f    r6.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.1<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r33.5<0;1,0>:f    -r2.1<0;1,0>:f  
(W)     mul (1|M0)               r7.4<1>:f     r4.1<0;1,0>:f     4097.0:f               {F@2}
(W)     add (1|M0)               r3.0<1>:f     r2.1<0;1,0>:f     -r4.1<0;1,0>:f  
(W)     add (1|M0)               r5.0<1>:f     r7.4<0;1,0>:f     -r4.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r4.2<1>:f     r2.0<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r9.0<1>:f     r7.4<0;1,0>:f     -r5.0<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r4.0<1>:f     r6.1<0;1,0>:f     r2.2<0;1,0>:f   
        mul (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    r9.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r8.0<1>:f     r4.1<0;1,0>:f     -r9.0<0;1,0>:f   {Compacted}
        add (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   98304.0:f               {Compacted}
        mul (8|M0)               acc1.0<1>:f   r101.0<1;1,0>:f   r8.0<0;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   r89.0<1;1,0>:f    r8.0<0;1,0>:f    {Compacted}
        shl (8|M0)               r8.0<1>:d     r3.0<1;1,0>:d     3:w               {Compacted,A@1}
        mul (8|M0)               r13.0<1>:f    r101.0<1;1,0>:f   r9.0<0;1,0>:f    {Compacted}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1016:w               {Compacted,I@1}
(W)     add (1|M0)               r7.3<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f   
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     1344:w               {Compacted,I@1}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        sync.nop                             null                             {Compacted,I@1}
// send: load the exp2 table pair (d32x2) at const_table + 0x540 + 8 * (fraction index & 127) into r83-r84.
        send.ugm (8|M0)          r83      r8      null:0  a0.0        0x22201500           {ExBSO,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        add (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     -98304.0:f               {Compacted}
        mul (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted,F@3}
        add (8|M0)               acc1.0<1>:f   r13.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        shl (8|M0)               r15.0<1>:d    r3.0<1;1,0>:d     10:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        asr (8|M0)               r102.0<1>:d   r15.0<1;1,0>:d    17:w               {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   5.550411e-02:f              
        add (8|M0)               r4.0<1>:f     acc1.0<1;1,0>:f   2.402265e-01:f              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r4.0<1>:f     acc1.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r83.0<1;1,0>:f   {Compacted,$5.dst}
        add (8|M0)               r107.0<1>:f   acc0.0<1;1,0>:f   r84.0<1;1,0>:f   {Compacted}
        add (8|M0)               r81.0<1>:f    r83.0<1;1,0>:f    r107.0<1;1,0>:f  {Compacted,F@1}
        shr (8|M0)               r2.0<1>:ud    r81.0<1;1,0>:ud   23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r85.0<1>:d    acc0.0<1;1,0>:d   r102.0<1;1,0>:d 
// Overflow, underflow and sign fixes of the result.
        cmp (8|M0)    (lt)f0.1   null<1>:d     r85.0<1;1,0>:d    255:w               {I@1}
(f0.1)  goto (8|M0)                          L6856                  L6856                
L6832:
        mul (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    inf:f               {Compacted,$11.dst}
        goto (8|M0)                          L6856                  L7504                
L6856:
        join (8|M0)                          L7424                                
L6872:
        cmp (8|M0)    (gt)f1.1   null<1>:d     r85.0<1;1,0>:d    0:w              
(f1.1)  goto (8|M0)                          L7352                  L7352                
L6904:
        cmp (8|M0)    (gt)f1.0   null<1>:d     r85.0<1;1,0>:d    -10:w              
(f1.0)  goto (8|M0)                          L7112                  L7112                
L6936:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r85.0<1;1,0>:ud   0xFFFFFFDF:ud             
(f0.1)  goto (8|M0)                          L7000                  L7000                
L6968:
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    0.0:f               {Compacted,F@1}
        goto (8|M0)                          L7000                  L7504                
L7000:
        join (8|M0)                          L7112                                
L7016:
        shl (8|M0)               r3.0<1>:d     r102.0<1;1,0>:d   23:w               {Compacted}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   r36.0<1;1,0>:f    5.421011e-20:f               {Compacted,F@1}
        add (8|M0)               acc2.0<1>:d   r3.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               r4.0<1>:f     r81.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r36.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L7112                  L7504                
L7112:
        join (8|M0)                          L7352                                
L7128:
        mul (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    4097.0:f              
        shl (8|M0)               r4.0<1>:d     r102.0<1;1,0>:d   23:w               {Compacted,F@3}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r81.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc2.0<1>:d   r4.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r10.0<1>:f    r83.0<1;1,0>:f    -r81.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r107.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               r9.0<1>:f     r36.0<1;1,0>:f    5.421011e-20:f               {Compacted,$11.dst}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     acc2.0<1;1,0>:f  {F@2}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r36.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L7352                  L7504                
L7352:
        join (8|M0)                          L7424                                
L7368:
        shl (8|M0)               r4.0<1>:d     r85.0<1;1,0>:d    23:w               {Compacted,F@4}
        bfn.0xEA (8|M0)          r4.0<1>:ud    r4.0<1;0>:ud      r81.0<1;0>:ud     r17.6<0>:ud      {I@1} // s0|s1&s2
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L7424                  L7504                
L7424:
        join (8|M0)                          L7504                                
L7440:
        sync.nop                             null                             {Compacted,$11.src}
        shl (8|M0)               r2.0<1>:d     r82.0<1;1,0>:d    2:w               {Compacted,$9.src}
(W)     mov (1|M0)               a0.0<1>:ud    r7.2<0;1,0>:d                    {A@1}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     2408:w               {I@2}
// send: load the special result (per-lane table load) into r36; frequency = r36.
        send.ugm (8|M0)          r36      r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
L7504:
// The sincos constants (Cody-Waite and polynomial coefficients, 1.5 * 2^23, 2/pi) into scalar registers.
        join (8|M0)                          L15360                                
L7520:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.6<0;1,0>:ud    r32.0<1;1,0>:ud 
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r33.6<0;1,0>:ud   r5.7<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                              {$9.src}
(W)     add3 (1|M0)              r37.6<1>:d    r34.0<0;0>:d      r30.5<0;0>:d      -3:w              
(W)     mov (1|M0)               r38.10<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(f0.0)  sel (8|M0)               r4.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {I@3}
(W)     mov (1|M0)               f0.1<1>:uw    r38.10<0;1,0>:uw                 {I@2}
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r37.5<1>:ud   0x3E2AAAAB:ud                             
(W)     mov (1|M0)               r7.1<1>:ud    0x3F000000:ud                             
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:d     r17.7<0;1,0>:d    3:w              
(W)     mov (1|M0)               r37.4<1>:ud   0x3C088887:ud                             
(W)     mov (1|M0)               r37.3<1>:ud   0xB95009D4:ud                             
(W)     mov (1|M0)               r37.2<1>:ud   0x3636DF25:ud                             
(W)     mov (1|M0)               r37.1<1>:ud   0x2F2EC9D3:ud                             
(W)     mov (1|M0)               r37.0<1>:ud   0xB2D72F34:ud                             
(W)     mov (1|M0)               r38.4<1>:ud   0x27C234C4:ud                             
(W)     mov (1|M0)               r34.7<1>:f    0x33A22168:f                              
(W)     mov (1|M0)               r7.4<1>:f     0x3FC90FDA:f                              
(W)     mov (1|M0)               r38.3<1>:f    0x3F22F983:f                              
(W)     mov (1|M0)               r34.6<1>:f    0x3D2AAAAB:f                              
(W)     mov (1|M0)               r34.5<1>:f    0xBAB60B60:f                              
(W)     mov (1|M0)               r34.4<1>:f    2.48006e-05:f                              
(W)     mov (1|M0)               r34.3<1>:f    0xB492923A:f                              
(W)     mov (1|M0)               r34.2<1>:f    0xAD47D74E:f                              
(W)     mov (1|M0)               r33.7<1>:f    0x310F74F6:f                              
(W)     mov (1|M0)               r7.2<1>:d     31:w                              
(W)     mov (1|M0)               r38.2<1>:d    8388608:d                              
(W)     mov (1|M0)               r33.5<1>:f    0x3C08876A:f                              
(W)     mov (1|M0)               r33.4<1>:f    0x362EDEF8:f                              
(W)     mov (1|M0)               r33.3<1>:f    0xB94FB7FF:f                              
(W)     mov (1|M0)               r33.2<1>:f    -5.126688e-12:f                              
(W)     mov (1|M0)               r7.7<1>:f     0xB4222000:f                              
(W)     mov (1|M0)               r7.6<1>:f     -9.675026e-04:f                              
(W)     mov (1|M0)               r7.5<1>:f     -3.140625e+00:f                              
(W)     mov (1|M0)               r38.1<1>:d    1056964608:d                              
(W)     mov (1|M0)               r38.0<1>:f    0x3EA2F983:f                              
(W)     mov (1|M0)               r37.7<1>:f    0x4B400000:f                               {Compacted}
(W)     mov (1|M0)               r7.3<1>:d     0:w                              
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r33.6<1>:f    -1.666666e-01:f                              
        and (8|M0)    (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r4.0<1;1,0>:uw  
(W)     mov (1|M0)               r38.10<1>:uw  f0.1<0;1,0>:uw                  
// Angle loop, a = 0 (the heads, angle = position * frequency; only if the token selects) then a = 1 (the pooled key,
// angle = start * frequency; only if it completes a block); lanes i >= rope skip. The library's sincos is inlined once.
L8224:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r7.3<0;1,0>:d     0:w               {I@3}
(f0.1)  goto (8|M0)                          L8320                  L8320                
L8256:
(W)     mov (1|M0)               f0.0<1>:uw    r38.10<0;1,0>:uw                 {I@3}
(~f0.0) goto (8|M0)                          L8320                  L12384                
L8288:
(W)     mov (1|M0)               r5.0<1>:d     r37.6<0;1,0>:d                  
        goto (8|M0)                          L8320                  L8368                
L8320:
        join (8|M0)                          L8368                                
L8336:
(~f1.1) goto (8|M0)                          L8368                  L12328                
L8352:
(W)     mov (1|M0)               r5.0<1>:d     r30.4<0;1,0>:d                  
L8368:
        join (8|M0)                          L12328                                
L8384:
(W)     mov (1|M0)               r2.0<1>:f     r5.0<0;1,0>:ud                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r58.0<1>:f    r36.0<1;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@1}
        cmp (8|M0)    (gt)f0.0   null<1>:f     (abs)r58.0<1;1,0>:f  10000.0:f            {F@1}
        mov (8|M0)               r66.0<1>:f    (abs)r58.0<1;1,0>:f              {Compacted}
(f0.0)  goto (8|M0)                          L8824                  L8824                
// |angle| <= 10000: Cody-Waite reduction by pi/2 (the 1.5 * 2^23 rounding trick, pi/2 in three parts), then the sin and
// cos polynomials with the quadrant's signs.
L8448:
        mad (8|M0)               r2.0<1>:f     r37.7<0;0>:f      (abs)r58.0<1;0>:f  r38.0<0>:f     
        add (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:f     0xCB400000:f               {Compacted,F@1}
        shl (8|M0)               r4.0<1>:d     r2.0<1;1,0>:d     31:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   (abs)r58.0<1;0>:f  acc0.0<1;0>:f    r7.5<0>:f       
        mad (8|M0)               r12.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r7.6<0>:f       
        bfn.0xEA (8|M0)          r2.0<1>:ud    r38.1<0;0>:ud     r12.0<1;0>:ud     r30.7<0>:ud      {F@1} // s0|s1&s2
        mad (8|M0)               acc1.0<1>:f   r12.0<1;0>:f      acc0.0<1;0>:f     r7.7<0>:f        {Compacted}
        add (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,I@1}
        mad (8|M0)               r9.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r33.2<0>:f      
        mad (8|M0)               acc0.0<1>:f   (abs)r58.0<1;0>:f  acc2.0<1;0>:f    r7.5<0>:f       
        mul (8|M0)               r13.0<1>:f    r9.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r7.6<0>:f       
        mad (8|M0)               acc1.0<1>:f   r33.3<0;0>:f      r13.0<1;0>:f      r33.4<0>:f       {F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r7.7<0>:f       
        xor (8|M0)               r10.0<1>:d    r4.0<1;1,0>:d     r9.0<1;1,0>:d    {Compacted}
        mad (8|M0)               r20.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r33.2<0>:f      
        mad (8|M0)               acc0.0<1>:f   r33.5<0;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        mul (8|M0)               r9.0<1>:f     r20.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,A@1}
        mad (8|M0)               acc0.0<1>:f   r33.6<0;0>:f      acc0.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r33.3<0;0>:f      r9.0<1;0>:f       r33.4<0>:f       {F@2}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r33.5<0;0>:f      acc1.0<1;0>:f     r9.0<1>:f        {Compacted}
        bfn.0x78 (8|M0)          acc2.0<1>:ud  r12.0<1;0>:ud     r30.7<0;0>:ud     r20.0<1>:ud      // (~s0|~s1)^~s2
        mad (8|M0)               r16.0<1>:f    r10.0<1;0>:f      acc0.0<1;0>:f     r10.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r33.6<0;0>:f      acc1.0<1;0>:f     r9.0<1>:f        {Compacted}
        bfn.0x96 (8|M0)          r18.0<1>:ud   acc2.0<1;0>:ud    r4.0<1;0>:ud      r30.7<0>:ud      // s0^s1^s2
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        bfn.0x78 (8|M0)          r70.0<1>:ud   r58.0<1;0>:ud     r30.7<0;0>:ud     r16.0<1>:ud      {F@3} // (~s0|~s1)^~s2
        mad (8|M0)               r69.0<1>:f    r18.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted,I@2}
        goto (8|M0)                          L8824                  L12248                
L8824:
        join (8|M0)                          L12248                                
// |angle| > 10000: Payne-Hanek: the bits of 2/pi held in registers, a multi-word product for the reduced angle and
// quadrant, then the same polynomials; an infinite or NaN angle gives NaN.
L8840:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r66.0<1;0>:ud     r30.6<0;0>:ud     r38.2<0>:ud      // s0&s1|s2
        shr (8|M0)               r4.0<1>:ud    r66.0<1;1,0>:ud   23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {A@1}
        mach (8|M0)              r3.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r8.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1011060801:d              
(W)     mov (1|M0)               r5.0<1>:hf    -qnan(0x1E0):hf                             
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9041:uw             
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:ud    0x3C439041:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9599:uw             
        add (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -614296167:d              
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x9599:uw             
        mach (8|M0)              r17.0<1>:d    r2.0<1;1,0>:ud    0xDB629599:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0xDDC0:uw             
        add (8|M0)               r18.0<1>:d    r17.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r8.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r16.0<1>:d    -r4.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    31:w               {Compacted,I@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0xDDC0:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0xF534DDC0:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x57D1:uw             
        add (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:d     -64530479:d              
        addc (8|M0)              r21.0<1>:ud   r12.0<1;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x57D1:uw             
        mach (8|M0)              r14.0<1>:d    r2.0<1;1,0>:ud    0xFC2757D1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x1529:uw             
        add (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r8.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r23.0<1>:ud   r17.0<1;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r8.0<1>:d     r4.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d     r24.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r8.0<1;1,0>:ud    0x1F:uw             
        addc (8|M0)              r25.0<1>:ud   r18.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        and (8|M0)               r20.0<1>:d    r8.0<1;1,0>:d     31:w               {Compacted}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f0.0)  sel (8|M0)               acc2.0<1>:d   r5.0<0;1,0>:w     0:w               {F@1}
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r26.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r13.0<1>:d    acc2.0<1;0>:d     r4.0<1;0>:d       -120:w              
(f0.0)  sel (8|M0)               r27.0<1>:d    r19.0<1;1,0>:d    r21.0<1;1,0>:d  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r13.0<1;1,0>:ud   0x1F:uw              {I@2}
(f0.0)  sel (8|M0)               r28.0<1>:d    r15.0<1;1,0>:d    r19.0<1;1,0>:d  
(f0.0)  sel (8|M0)               r18.0<1>:d    r3.0<1;1,0>:d     r10.0<1;1,0>:d  
(f0.0)  sel (8|M0)               r17.0<1>:d    r23.0<1;1,0>:d    r25.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r19.0<1>:d    r5.0<0;1,0>:w     0:w              
(f0.0)  sel (8|M0)               r9.0<1>:d     r21.0<1;1,0>:d    r23.0<1;1,0>:d  
        add3 (8|M0)              r3.0<1>:d     r19.0<1;0>:d      acc2.0<1;0>:d     r8.0<1>:d        {I@2}
(f0.0)  sel (8|M0)               acc2.0<1>:d   r10.0<1;1,0>:d    r15.0<1;1,0>:d  
(f0.0)  mov (8|M0)               r14.0<1>:f    r25.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r3.0<1;1,0>:ud    0x1F:uw              {A@1}
(f1.0)  mov (8|M0)               r14.0<1>:f    r17.0<1;1,0>:f                  
(~f1.0) mov (8|M0)               r18.0<1>:d    acc2.0<1;1,0>:d                 
(f1.0)  mov (8|M0)               r17.0<1>:f    r9.0<1;1,0>:f                   
(f0.0)  sel (8|M0)               r10.0<1>:d    r5.0<0;1,0>:w     0:w              
(f1.0)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
        add3 (8|M0)              r10.0<1>:d    r10.0<1;0>:d      r19.0<1;0>:d      r13.0<1>:d       {I@1}
(f1.0)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r28.0<1>:d    acc2.0<1;1,0>:d                  {F@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x1F:uw              {I@2}
(f0.0)  mov (8|M0)               r14.0<1>:f    r17.0<1;1,0>:f                  
(f0.0)  mov (8|M0)               r17.0<1>:f    r9.0<1;1,0>:f                   
(f0.0)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(f1.0)  sel (8|M0)               r11.0<1>:d    r17.0<1;1,0>:d    r14.0<1;1,0>:d   {F@2}
(f1.0)  sel (8|M0)               r15.0<1>:d    r5.0<0;1,0>:w     0:w              
(f1.0)  sel (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r17.0<1;1,0>:d   {F@1}
(~f0.0) mov (8|M0)               r18.0<1>:f    r28.0<1;1,0>:f                   {I@5}
(f0.0)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r16.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r15.0<1;1,0>:d    -r10.0<1;1,0>:d  {F@1}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
(f1.0)  sel (8|M0)               r2.0<1>:d     r27.0<1;1,0>:d    r9.0<1;1,0>:d   
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
(f0.0)  sel (8|M0)               r4.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@3}
(f1.0)  sel (8|M0)               r3.0<1>:d     r18.0<1;1,0>:d    r27.0<1;1,0>:d  
        shr (8|M0)               r14.0<1>:ud   r2.0<1;1,0>:ud    r16.0<1;1,0>:d   {I@4}
        shr (8|M0)               r8.0<1>:ud    r4.0<1;1,0>:ud    29:w               {I@3}
        shr (8|M0)               r16.0<1>:ud   r3.0<1;1,0>:ud    r16.0<1;1,0>:d   {I@3}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@3}
        and (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted,I@3}
(f0.0)  mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:f                   {I@2}
        shl (8|M0)               r9.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r24.0<1>:d    -r3.0<1;1,0>:d                   {I@2}
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r14.0<1>:ud   r9.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@3} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
(f0.0)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r14.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r15.0<1>:ud   r2.0<1;0>:ud      r7.2<0;0>:ud      r7.2<0>:ud       // (~s0|~s1)^~s2
        bfn.0x1E (8|M0)          r11.0<1>:ud   r13.0<1;0>:ud     acc2.0<1;0>:ud    r24.0<1>:ud      {I@5} // (s0|s1)^s2
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    31:w               {Compacted,I@4}
        xor (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted,I@4}
        shr (8|M0)               r16.0<1>:ud   r11.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    acc2.0<1;1,0>:d 
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   r15.0<1;1,0>:d   {I@4}
        shl (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     31:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@4}
        or (8|M0)                r8.0<1>:d     r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r13.0<1>:ud   r14.0<1;1,0>:ud   9:w               {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    23:w               {Compacted}
        shr (8|M0)               r18.0<1>:ud   r8.0<1;1,0>:ud    9:w               {I@3}
        shl (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     23:w               {Compacted}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r5.0<1>:f     0.5:f                               {Compacted}
        lzd (8|M0)               r16.0<1>:ud   r14.0<1;1,0>:ud                  {I@1}
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    -r9.0<1;1,0>:d   {Compacted}
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r7.2<0;0>:ud      r7.2<0>:ud       // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              acc2.0<1>:d   r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        add3 (8|M0)              r17.0<1>:d    r13.0<1;0>:d      r10.0<1;0>:d      r5.0<0>:d        {F@1}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@3}
        shl (8|M0)               r19.0<1>:d    acc2.0<1;1,0>:d   23:w              
(W)     mov (1|M0)               r5.0<1>:f     -4.056482e+31:f                               {Compacted,I@3}
        mul (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    0x3FC90FDA:f               {I@1}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   9:w              
(W)     mov (1|M0)               r9.0<1>:f     1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r17.0<1;0>:f      r7.4<0>:f       
        add3 (8|M0)              r14.0<1>:d    r14.0<1;0>:d      -r19.0<1;0>:d     r5.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r34.7<0>:f       {Compacted}
        add3 (8|M0)              r13.0<1>:d    r14.0<1;0>:d      r10.0<1;0>:d      r9.0<0>:d        {A@2}
        add (8|M0)               r62.0<1>:d    r3.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r13.0<1;0>:f      r7.4<0>:f        {Compacted,I@2}
        and (8|M0)    (eq)f1.0   null<1>:d     r62.0<1;1,0>:d    1:w               {I@1}
        add (8|M0)               r55.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               acc2.0<1>:f   r55.0<1;1,0>:f    -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r54.0<1>:f    r55.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        add (8|M0)               r60.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.0)  goto (8|M0)                          L11168                  L11168                
L10912:
        mad (8|M0)               acc0.0<1>:f   r33.7<0;0>:f      r54.0<1;0>:f      r34.2<0>:f       {F@2}
        mov (8|M0)               r3.0<1>:f     (abs)r55.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r34.3<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        add (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r34.4<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r11.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r34.5<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r34.6<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r60.0<1;1,0>:f    -r55.0<1;1,0>:f  {Compacted}
(f0.0)  sel (8|M0)               r16.0<1>:f    r10.0<1;1,0>:f    0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  mov (8|M0)               r16.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r16.0<1;0>:f     r54.0<1;0>:f      r7.1<0>:f        {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r16.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r76.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L11168                  L11296                
L11168:
        join (8|M0)                          L11296                                
L11184:
        mad (8|M0)               acc0.0<1>:f   r37.0<0;0>:f      r54.0<1;0>:f      r37.1<0>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r37.2<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r37.3<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r37.4<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r7.1<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r60.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r37.5<0>:f      
        add (8|M0)               r76.0<1>:f    r55.0<1;1,0>:f    -acc0.0<1;1,0>:f
L11296:
        join (8|M0)                          L12248                                
L11312:
        shl (8|M0)               r4.0<1>:d     r62.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r66.0<1;1,0>:ud   0x7F7FFFFF:ud             
        cmp (8|M0)    (lt)f0.0   null<1>:f     (abs)r58.0<1;1,0>:f  2.0:f            {Compacted}
        bfn.0x78 (8|M0)          acc0.0<1>:ud  r4.0<1;0>:ud      r30.7<0;0>:ud     r58.0<1>:ud      {A@2} // (~s0|~s1)^~s2
        bfn.0x96 (8|M0)          r2.0<1>:ud    acc0.0<1;0>:ud    r76.0<1;0>:ud     r66.0<1>:ud      // s0^s1^s2
(~f1.0) sel (8|M0)               r70.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
(~f0.0) goto (8|M0)                          L11760                  L11760                
L11408:
        mad (8|M0)               acc0.0<1>:f   r7.1<0;0>:f       (abs)r58.0<1;0>:f  r38.3<0>:f     
        rndz (8|M0)              r4.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r4.0<1;1,0>:f     0x3FC90FDA:f               {F@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     0x33A22168:f              
        add (8|M0)               acc2.0<1>:f   (abs)r58.0<1;1,0>:f  -acc0.0<1;1,0>:f
        mad (8|M0)               r3.0<1>:f     -acc0.0<1;0>:f    r4.0<1;0>:f       r7.4<0>:f       
        add (8|M0)               acc3.0<1>:f   (abs)r58.0<1;1,0>:f  -acc2.0<1;1,0>:f
        mad (8|M0)               r12.0<1>:f    -acc1.0<1;0>:f    r4.0<1;0>:f       r34.7<0>:f      
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   -acc0.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r4.0<1;1,0>:f     0x27C234C4:f              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -r3.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               r14.0<1>:f    -acc3.0<1;0>:f    r4.0<1;0>:f       r38.4<0>:f      
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mov (8|M0)               r62.0<1>:d    r4.0<1;1,0>:f                    {Compacted}
        add (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        mov (8|M0)               r60.0<1>:f    -r14.0<1;1,0>:f                  {Compacted,F@3}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -r12.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -acc3.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc3.0<1;1,0>:f
        add (8|M0)               r55.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               r54.0<1>:f    r55.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,F@1}
L11760:
        join (8|M0)                          L12248                                
L11776:
        and (8|M0)    (eq)f0.0   null<1>:d     r62.0<1;1,0>:d    1:w               {Compacted,I@2}
(f0.0)  goto (8|M0)                          L11936                  L11936                
L11800:
        mad (8|M0)               acc0.0<1>:f   r37.0<0;0>:f      r54.0<1;0>:f      r37.1<0>:f       {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r37.2<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r37.3<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r37.4<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r7.1<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r60.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r37.5<0>:f      
        add (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r75.0<1>:f    -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L11936                  L12192                
L11936:
        join (8|M0)                          L12192                                
L11952:
        mov (8|M0)               r3.0<1>:f     (abs)r55.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r33.7<0;0>:f      r54.0<1;0>:f      r34.2<0>:f      
        add (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r34.3<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r11.0<1;1,0>:ud   0xAE6667:ud              {I@1}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r34.4<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r60.0<1;1,0>:f    -r55.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc0.0<1>:f   r34.5<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
(f0.0)  sel (8|M0)               r16.0<1>:f    r10.0<1;1,0>:f    0.0:f               {I@1}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r3.0<1;1,0>:ud    0x3F480000:ud              {F@1}
        mad (8|M0)               acc0.0<1>:f   r34.6<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.0)  mov (8|M0)               r16.0<1>:ud   0x3E900000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r16.0<1;0>:f     r54.0<1;0>:f      r7.1<0>:f        {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r16.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r75.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L12192:
        join (8|M0)                          L12248                                
L12208:
        shl (8|M0)               r4.0<1>:d     r62.0<1;1,0>:d    30:w               {Compacted}
        bfn.0x78 (8|M0)          r2.0<1>:ud    r4.0<1;0>:ud      r30.7<0;0>:ud     r75.0<1>:ud      {A@1} // (~s0|~s1)^~s2
(~f1.0) sel (8|M0)               r69.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L12248:
        join (8|M0)                          L12328                                
L12264:
(f0.1)  mov (8|M0)               r77.0<1>:ud   r69.0<1;1,0>:ud                  {F@1}
(f0.1)  mov (8|M0)               r78.0<1>:ud   r70.0<1;1,0>:ud                 
(~f0.1) mov (8|M0)               r79.0<1>:f    r69.0<1;1,0>:f                  
(~f0.1) mov (8|M0)               r80.0<1>:f    r70.0<1;1,0>:f                  
L12328:
        join (8|M0)                          L12384                                
L12344:
(~f0.1) goto (8|M0)                          L12384                  L12384                
L12360:
(W)     add (1|M0)               r7.3<1>:d     r7.3<0;1,0>:d     1:w               {Compacted}
// Next angle.
(W)     jmpi                                 L8224                                
// Row loop setup: start = position - 3; the pooled key's raw key indices (k: at - first clamped to 0, keys: at) and the
// loads' byte offsets for the four positions of the block; the pooled row's byte offset start / 4 * 128 + i.
L12384:
        join (8|M0)                          L15360                                
L12400:
(W)     add3 (1|M0)              r3.0<1>:d     r30.4<0;0>:d      -r34.0<0;0>:d     -3:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r37.6<0;1,0>:ud   r34.0<0;1,0>:ud 
(W)     shl (1|M0)               r2.0<1>:d     r37.6<0;1,0>:d    5:w               {Compacted}
(W)     add3 (1|M0)              r9.0<1>:d     r34.0<0;0>:d      r30.5<0;0>:d      -2:w              
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     7:w               {Compacted,I@4}
(W)     and (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     -128:w               {Compacted,I@3}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r9.0<0;1,0>:ud    r34.0<0;1,0>:ud  {A@1}
(W&~f1.1) sel (1|M0)             r6.0<1>:d     r5.0<0;1,0>:d     0:w               {I@3}
(W)     add3 (1|M0)              r2.0<1>:d     r30.4<0;0>:d      -r34.0<0;0>:d     -2:w              
        add3 (8|M0)              r100.0<1>:d   r6.2<0;0>:d       r4.0<0;0>:d       r32.0<1>:d       {I@4}
        add (8|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r32.0<1;1,0>:d   {I@3}
(W)     shl (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@3}
(W)     add3 (1|M0)              r6.0<1>:d     r34.0<0;0>:d      r30.5<0;0>:d      -1:w              
        shl (8|M0)               r68.0<1>:d    r32.0<1;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r7.3<1>:d     r37.6<0;1,0>:d    9:w              
(W)     add3 (1|M0)              r6.1<1>:d     r30.4<0;0>:d      -r34.0<0;0>:d     -1:w              
(W)     mov (1|M0)               r33.4<1>:uw   f0.1<0;1,0>:uw                  
(W&~f0.1) sel (1|M0)             r3.0<1>:d     r4.0<0;1,0>:d     0:w               {I@6}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r6.0<0;1,0>:ud    r34.0<0;1,0>:ud  {I@6}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r30.4<0;1,0>:ud   r34.0<0;1,0>:ud 
        add (8|M0)               r98.0<1>:d    r7.3<0;1,0>:d     r68.0<1;1,0>:d   {Compacted,I@6}
(W)     shl (1|M0)               r7.3<1>:d     r6.1<0;1,0>:d     7:w               {I@6}
        add (8|M0)               r10.0<1>:d    r3.0<0;1,0>:d     r32.0<1;1,0>:d   {Compacted,I@5}
(W&~f1.0) sel (1|M0)             r2.0<1>:d     r7.3<0;1,0>:d     0:w               {I@2}
(W&~f0.1) sel (1|M0)             r3.0<1>:d     r30.3<0;1,0>:d    0:w              
(W)     shl (1|M0)               r5.0<1>:d     r9.0<0;1,0>:d     9:w               {Compacted}
        shl (8|M0)               r99.0<1>:d    acc0.0<1;1,0>:d   2:w              
(W)     shl (1|M0)               r4.0<1>:d     r6.0<0;1,0>:d     9:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r32.0<1;1,0>:d   {I@4}
        add (8|M0)               acc2.0<1>:d   r2.0<0;1,0>:d     r32.0<1;1,0>:d  
(W)     shl (1|M0)               r30.6<1>:d    r30.5<0;1,0>:d    9:w              
(W)     shl (1|M0)               r30.7<1>:d    r29.8<0;1,0>:ub   2:w              
        shl (8|M0)               r92.0<1>:d    r35.0<1;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r33.5<1>:uw   f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               r30.4<1>:d    128:w                              
        shl (8|M0)               r97.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r96.0<1>:d    r5.0<0;1,0>:d     r68.0<1;1,0>:d   {Compacted,I@7}
        add (8|M0)               r94.0<1>:d    r4.0<0;1,0>:d     r68.0<1;1,0>:d   {Compacted,I@7}
        shl (8|M0)               r93.0<1>:d    acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r95.0<1>:d    acc2.0<1;1,0>:d   2:w              
// Row loop r = from .. rows - 1 (uniform): buffer = r & 1; rows r < 4 are query heads, r = 4 the pooled key.
L12936:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r30.2<0;1,0>:ud   0x4:uw             
(W)     and (1|M0)               r30.3<1>:d    r30.2<0;1,0>:d    1:w              
(f0.0)  goto (8|M0)                          L13360                  L13360                
// Pooled key: the mean of the block's four raw keys, summed in order, then * 0.25. Each position is loaded from both
// k (this run) and keys (before it) and the right one selected by value, so each load keeps its own surface (a select
// between two pointers would be a stateless load).
L12984:
(W)     mov (1|M0)               a0.2<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r33.5<0;1,0>:uw                 
        sync.nop                             null                             {Compacted,$8.src}
// send x8: loads of k (a0.2) and keys (a0.0) for the four positions, into r2/r3, r4/r8, r9/r10, r11/r12.
        send.ugm (8|M0)          r2       r99     null:0  a0.2        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r3       r98     null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r4       r97     null:0  a0.2        0x22100500           {ExBSO,A@7,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r8       r96     null:0  a0.0        0x22100500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r9       r95     null:0  a0.2        0x22100500           {ExBSO,A@7,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r10      r94     null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r11      r93     null:0  a0.2        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r12      r31     null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.dst}
// sel: the run's key (k) when position >= first, else the earlier one; summed in order (m = 0..3) then * 0.25.
(f1.1)  sel (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r2.0<1;1,0>:f    {$10.dst}
(W)     mov (1|M0)               f1.1<1>:uw    r33.4<0;1,0>:uw                  {F@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,$0.dst}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r10.0<1;1,0>:f    r9.0<1;1,0>:f    {$15.dst}
        sync.nop                             null                             {Compacted,$14.dst}
(f1.1)  sel (8|M0)               acc2.0<1>:f   r8.0<1;1,0>:f     r4.0<1;1,0>:f    {$13.dst}
        sync.nop                             null                             {Compacted,$2.dst}
(f0.1)  sel (8|M0)               acc3.0<1>:f   r12.0<1;1,0>:f    r11.0<1;1,0>:f   {$1.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mul (8|M0)               r63.0<1>:f    acc0.0<1;1,0>:f   0.25:f               {Compacted}
        goto (8|M0)                          L13360                  L13472                
// Query head r: v = q[(t * 4 + r) * 128 + i], index (r << 7 | t << 9) + i.
L13360:
        join (8|M0)                          L13472                                
L13376:
        sync.nop                             null                             {Compacted,$7.src}
(W)     shl (1|M0)               r2.0<1>:d     r30.2<0;1,0>:d    7:w               {Compacted,$8.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     r30.6<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r32.0<1;1,0>:d   {A@1}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
// send: load q[(t * 4 + r) * 128 + i] into r63.
        send.ugm (8|M0)          r63      r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
L13472:
        join (8|M0)                          L15360                                
// RMS norm: v * v summed over the 8 lanes (SIMD4 adds then scalar adds); lane 0 stores it to partial[buffer][subgroup].
L13488:
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$8.src}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               r2.0<1>:f     r63.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted,I@1}
        mov (8|M0)               r5.0<1>:w     0x76543210:v                              
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r5.0<1;1,0>:w     0:w               {I@2}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r4.0<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L13696                  L13696                
L13664:
(W)     shl (1|M0)               r2.0<1>:d     r30.3<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r30.7<0;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@1}
// send: SLM store of partial[buffer][subgroup] (buffer * 64 + subgroup * 4).
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L13696:
        join (8|M0)                          L15360                                
// send: SLM fence, then the workgroup barrier (signal, wait).
L13712:
(W)     send.slm (1|M0)          r2       r29     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$5.src}
(W)     mov (2|M0)               r3.10<1>:ub   r29.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// The weights: q_norm[i] (r6.7) and k_norm[i] (r7.0) both loaded, the row's selected by value (f0.0 = head).
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r4.0<1>:d     r30.3<0;1,0>:d    6:w               {Compacted}
(W)     mov (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f                    {Compacted,I@1}
// send: load q_norm[i] into r9.
        send.ugm (8|M0)          r9       r68     null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,F@1}
        sync.nop                             null                             {Compacted,$11.src}
// send: SLM block load of partial[buffer][0..3] (d32x4t).
(W)     send.slm (1|M0)          r8       r5      null:0  0x0            0x0210B500           {$13} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     add (1|M0)               r6.0<1>:d     r4.0<0;1,0>:d     16:w               {Compacted}
(W)     add (1|M0)               r12.0<1>:d    r4.0<0;1,0>:d     32:w               {Compacted}
// send: load k_norm[i] into r10.
        send.ugm (8|M0)          r10      r68     null:0  a0.0        0x22100500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// send x3: SLM block loads of the other partials [4..7], [8..11], [12..15] (lines 1129, 1130, 1134).
(W)     send.slm (1|M0)          r11      r6      null:0  0x0            0x0210B500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     send.slm (1|M0)          r13      r12     null:0  0x0            0x0210B500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     add (1|M0)               r16.0<1>:d    r4.0<0;1,0>:d     48:w               {Compacted}
(W)     add (1|M0)               r2.0<1>:f     r8.0<0;1,0>:f     0.0:f               {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r17      r16     null:0  0x0            0x0210B500           {$1} // wr:1+0, rd:1; load.slm.d32x4t.a32
// total = the 16 partials in order; x = v * rsqrt(total / 128 + epsilon) * weight (r59); math.rsqt at 1157.
(W)     add (1|M0)               r4.1<1>:f     r2.0<0;1,0>:f     r8.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r3.0<1>:f     r4.1<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.3<1>:f     r3.0<0;1,0>:f     r8.3<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     add (1|M0)               r11.4<1>:f    r7.3<0;1,0>:f     r11.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r5.0<1>:f     r11.4<0;1,0>:f    r11.1<0;1,0>:f   {F@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     add (1|M0)               r13.4<1>:f    r5.0<0;1,0>:f     r11.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r14.0<1>:f    r13.4<0;1,0>:f    r11.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r15.0<1>:f    r14.0<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r15.0<0;1,0>:f    r13.1<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:f     r2.0<0;1,0>:f     r13.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:f     r6.0<0;1,0>:f     r13.3<0;1,0>:f   {Compacted,F@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     add (1|M0)               r7.3<1>:f     r3.0<0;1,0>:f     r17.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r8.0<1>:f     r7.3<0;1,0>:f     r17.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r17.4<1>:f    r8.0<0;1,0>:f     r17.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r18.0<1>:f    r17.4<0;1,0>:f    r17.3<0;1,0>:f   {F@1}
(W)     mul (1|M0)               r5.0<1>:f     r18.0<0;1,0>:f    0.0078125:f               {Compacted,F@1}
(W)     add (1|M0)               r11.0<1>:f    r5.0<0;1,0>:f     r33.0<0;1,0>:f   {Compacted,F@1}
(W)     shl (1|M0)               r5.0<1>:d     r30.3<0;1,0>:d    9:w               {Compacted,F@1}
(W)     math.rsqt (1|M0)         r12.0<1>:f    r11.0<0;1,0>:f                   {$2}
        mul (8|M0)               acc0.0<1>:f   r63.0<1;1,0>:f    r12.0<0;1,0>:f   {Compacted,$2.dst}
        add3 (8|M0)              r2.0<1>:d     r5.0<0;0>:d       r68.0<1;0>:d      128:w               {I@1}
        sync.nop                             null                             {Compacted,$14.dst}
(f0.0)  sel (8|M0)               r14.0<1>:f    r9.0<1;1,0>:f     r10.0<1;1,0>:f   {$12.dst}
        mul (8|M0)               r59.0<1>:f    acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@1}
// send: SLM store of normed[buffer][i] (0x80 + buffer * 512 + i * 4).
        send.slm (8|M0)          null     r2      r59:1   0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
// send: SLM fence, then the workgroup barrier: normed is complete. The rows alternate the buffers, so the loop needs no
// barrier at its end (a row writes the buffer the row two before read).
(W)     send.slm (1|M0)          r3       r29     null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r8.2<1>:ud    0x0:ud                             
(W)     mov (2|M0)               r8.10<1>:ub   r29.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$4.dst}
(W)     send.gtwy (1|M0)         null     r8      null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r5.6<0;1,0>:ud    r32.0<1;1,0>:ud 
(~f1.1) goto (8|M0)                          L14600                  L14600                
L14472:
        add3 (8|M0)              r2.0<1>:d     r5.0<0;0>:d       r92.0<1;0>:d      128:w               {$8.src}
(W)     mov (1|M0)               f1.1<1>:uw    r30.0<0;1,0>:uw                 
// send: SLM load of normed[buffer][partner].
        send.slm (8|M0)          r10      r2      null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
// result = x * cos + (i < half ? -normed[partner] : normed[partner]) * sin (r59): the cos and sin of the row's kind
// (heads or pooled key) selected from the angle loop's results; lanes i >= rope keep x.
(f0.0)  sel (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    r80.0<1;1,0>:f  
(f0.0)  sel (8|M0)               acc1.0<1>:f   r77.0<1;1,0>:f    r79.0<1;1,0>:f  
(f1.1)  mov (8|M0)               r10.0<1>:f    -r10.0<1;1,0>:f                  {$6.dst}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@1}
        mad (8|M0)               r59.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r59.0<1>:f      
// Round the result to E4M3 (e4m3_encode of r59, once for both kinds of row): sign byte >> 24 & 128; |x| (r61); above
// 0x7F800000 is NaN (code 127); |x| < 0x3C800000 (2^-6) is subnormal, code = rnde(|x| * 512); else the mantissa
// rounds to nearest even by adding 0x7FFFF + bit 20 and the rebias -(120 << 23), >> 20, min 0x7E; the sign ORs in
// (bfn s0&s1|s2).
L14600:
        join (8|M0)                          L15360                                
L14616:
        mov (8|M0)               r61.0<1>:f    (abs)r59.0<1;1,0>:f              {Compacted,F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r61.0<1;1,0>:ud   0x7F800000:ud              {F@1}
(~f1.1) goto (8|M0)                          L14688                  L14688                
L14656:
        mov (8|M0)               r71.0<1>:d    127:w                              
        goto (8|M0)                          L14688                  L14936                
L14688:
        join (8|M0)                          L14936                                
L14704:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r61.0<1;1,0>:ud   0x3C800000:ud             
(f1.1)  goto (8|M0)                          L14840                  L14840                
L14736:
        shr (8|M0)               r2.0<1>:ud    r61.0<1;1,0>:ud   20:w               {$8.src}
(W)     mov (1|M0)               r4.0<1>:f     0xC407FFFF:f                              
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     1:w               {Compacted,I@1}
        add3 (8|M0)              r3.0<1>:d     acc0.0<1;0>:d     r61.0<1;0>:d      r4.0<0>:d        {F@1}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    20:w               {I@1}
        sel (8|M0)    (lt)f0.0   r74.0<1>:ud   r3.0<1;1,0>:ud    0x7E:uw              {I@1}
        goto (8|M0)                          L14840                  L14888                
L14840:
        join (8|M0)                          L14888                                
L14856:
        mul (8|M0)               acc0.0<1>:f   (abs)r59.0<1;1,0>:f  512.0:f            {Compacted}
        rnde (8|M0)              r3.0<1>:f     acc0.0<1;1,0>:f                  {Compacted,I@3}
        mov (8|M0)               r74.0<1>:ud   r3.0<1;1,0>:f                    {F@1}
L14888:
        join (8|M0)                          L14936                                
L14904:
        shr (8|M0)               acc0.0<1>:ud  r59.0<1;1,0>:ud   24:w              
        bfn.0xF8 (8|M0)          r71.0<1>:ud   acc0.0<1;0>:ud    r30.4<0;0>:ud     r74.0<1>:ud      {I@3} // s0&s1|s2
L14936:
        join (8|M0)                          L15360                                
L14952:
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r8.0<1>:b     r71.0<4;1,0>:b                   {I@2}
// A head (f0.0) goes to the q store at L15064; the pooled key
// falls through to the byte store.
(f0.0)  goto (8|M0)                          L15064                  L15064                
L14992:
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r2.0<1>:ud    r8.0<1;1,0>:ub                   {I@3}
// send: store one byte (d8u32) of the code at pooled[start / 4 * 128 + i].
        send.ugm (8|M0)          null     r100    r2:1    a0.0        0x22000904           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d8u32.a32.bss[a0.0]
        goto (8|M0)                          L15064                  L15296                
// e4m3_value of the code: (code & 127) << 20 as a float's bits, * 2^120 (1.329228e+36); negated when the sign bit is
// set; NaN when the low 7 bits are 127. Store address q + ((t * 4 + r) * 128 + i) * 4.
L15064:
        join (8|M0)                          L15296                                
L15080:
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r2.0<1>:d     r8.0<1;1,0>:ub                   {$8.src}
        and (8|M0)               r4.0<2>:b     r8.0<1;1,0>:b     127:w              
(W)     shl (1|M0)               r5.0<1>:d     r30.2<0;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     20:w               {Compacted,I@3}
        cmp (8|M0)    (lt)f1.1   null<1>:w     r8.0<1;1,0>:b     0:w              
        cmp (8|M0)    (eq)f0.0   null<1>:w     r4.0<2;1,0>:ub    127:w               {I@4}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r30.6<0;1,0>:d   {Compacted,I@4}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     133169152:d               {I@4}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r32.0<1;1,0>:d   {I@3}
        mul (8|M0)               r3.0<1>:f     r2.0<1;1,0>:f     1.329228e+36:f               {Compacted,I@3}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w              
(f1.1)  mov (8|M0)               r3.0<1>:f     -r3.0<1;1,0>:f                   {F@1}
(f0.0)  mov (8|M0)               r3.0<1>:f     qnan(0x3FFFFF):f                              
// send: store q[(t * 4 + r) * 128 + i] = the E4M3 value (a float).
        send.ugm (8|M0)          null     r8      r3:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15296:
        join (8|M0)                          L15360                                
L15312:
(W)     add (1|M0)               r30.2<1>:d    r30.2<0;1,0>:d    1:w              
// Next row while r < rows.
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r30.2<0;1,0>:ud   r30.1<0;1,0>:ud  {I@1}
(f1.1)  goto.b (8|M0)                        L15360                  L12936                
// End of thread.
L15360:
        join (8|M0)                          L15376                                
L15376:
(W)     mov (8|M0)               r127.0<1>:f   r29.0<1;1,0>:f                   {Compacted,$3.src}
// send: end of thread (EOT).
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Padding after the end of the kernel (illegal instructions, a hash of the binary): never executed.
L15400:
(W)     mov (16|M0)              null<1>:ud    0x4A86186D:ud                             
(W)     mov (16|M0)              null<1>:ud    0xFDD7AFD5:ud                             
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
