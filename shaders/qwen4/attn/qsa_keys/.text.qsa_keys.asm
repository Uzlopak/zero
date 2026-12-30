// qsa_keys: QSA indexer keys and queries for a run of tokens (source of truth; bootstrapped from qsa_keys.cl;
// see src/reference/qsa.hpp). Grid x = token t of the run; 128 work-items = 16 subgroups, work-item i owning
// dimension i of the 128-wide heads. The raw key goes to keys[position]; rows: the four query heads (only when
// the token selects), then the pooled key of the block it completes; each row is RMS-normed (q_norm or k_norm)
// and its first `rope` dimensions rotated with the precise pow and sincos, which the compiler inlines from its
// math library (the long blocks below). SIMD8, stateless 64-bit addressing, no scratch.
// SLM: partial [2][16] at 0x0 (row parity b at b * 64), normed [2][128] at 0x80 (b at 0x80 + b * 512).
// Registers: arguments q r4.0-1 (r45.2 / r45.1 in the loop), k r4.2-3 (r42.3 / r42.2), keys r4.4-5 (r29.7 /
// r29.6; both until the loop), pooled r4.6-7, q_norm r5.0-1, k_norm r5.2-3, step r5.4-5, rope r5.6, blocks r5.7 (then
// rows); the constant-buffer base r6.0-1 (r24.3 / r24.2), which holds the math library's tables. r40 thread
// payload (r40.1 group x = t, r40.8:ub subgroup); i r41. step: first r24.0, tokens r24.1, epsilon r42.0, base
// r42.1; t r24.6, position r29.0, start r45.4. from r29.1 (then the row r), buffer r29.6, partner r104 (* 4
// r88), i * 4 r89 / r91 (hi r90), t * 512 r45.3, subgroup * 4 r46.3; the flag i < rope in r29.4:uw (bytes 8-9 of
// r29). frequency r43; row value v r65, normed x r62; angle r58, cos r69, sin r70. Pooled row address r30; the
// block's four raw keys r38, r36, r34, r32 (k for positions of this run, keys before it).
// Prologue: dispatch delivers argument bytes 0-31 in r1, kept in r4; then the payload reads.
L0:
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
// send: cross-thread payload: argument bytes 32-63 into r5, the constant-buffer base into r6.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r40.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2)                
(W)     mov (2|M0)               r2.0<1>:ud    r5.4<1;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r24.6<1>:d    r40.1<0;1,0>:d                   {I@3}
// send: load step[0..1] (first, tokens) into r24; t = group x; t >= tokens exits.
(W)     send.ugm (1|M0)          r24      r2      null:0  0x0            0x02109580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x2t.a64
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r24.6<0;1,0>:ud   r24.1<0;1,0>:ud  {$3.dst}
(~f1.0) goto (8|M0)                          L15224                  L15224                
// The raw key: keys[position * 128 + i] = k[t * 128 + i]. from = 0 when (position + 1) / 4 > blocks (the
// token selects), else 4; rows = 5 when (position + 1) % 4 == 0, else 4.
L392:
(W)     shl (1|M0)               r2.1<1>:d     r24.6<0;1,0>:d    7:w              
        mov (8|M0)               r41.0<1>:d    r1.0<1;1,0>:uw                  
(W)     add (1|M0)               r29.0<1>:d    r24.0<0;1,0>:d    r24.6<0;1,0>:d   {Compacted}
        add (8|M0)               r8.0<1>:d     r2.1<0;1,0>:d     r41.0<1;1,0>:d   {Compacted,I@2}
(W)     addc (1|M0)              r7.0<1>:ud    r5.4<0;1,0>:ud    0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r42.3<1>:d    r4.2<0;1,0>:d                   
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r42.2<1>:d    r4.3<0;1,0>:d                   
(W)     shl (1|M0)               r3.2<1>:d     r29.0<0;1,0>:d    7:w               {Compacted,$1.dst}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r102.0<1>:ud  r9.0<1;1,0>:ud    r42.3<0;1,0>:ud  {AccWrEn,Compacted,I@5}
(W)     add3 (1|M0)              r2.0<1>:d     r24.0<0;0>:d      r24.6<0;0>:d      1:w              
        add (8|M0)               r12.0<1>:d    r3.2<0;1,0>:d     r41.0<1;1,0>:d   {Compacted,I@5}
        add3 (8|M0)              r101.0<1>:ud  acc0.0<1;0>:ud    r8.0<1;0>:ud      r42.2<0>:ud      {I@4}
(W)     mov (1|M0)               r29.7<1>:d    r4.4<0;1,0>:d                   
        mov (8|M0)               r16.0<2>:d    r102.0<1;1,0>:d                  {I@5}
(W)     shr (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ud    2:w               {I@5}
        mov (8|M0)               r16.1<2>:d    r101.0<1;1,0>:d                  {I@4}
        shl (8|M0)               r2.0<1>:d     r12.0<1;1,0>:d    2:w               {Compacted}
(W)     and (1|M0)               r3.1<1>:d     r29.0<0;1,0>:d    3:w               {Compacted}
        addc (8|M0)              r100.0<1>:ud  r2.0<1;1,0>:ud    r29.7<0;1,0>:ud  {AccWrEn,Compacted,I@2}
// send: load k[t * 128 + i] into r2.
        send.ugm (8|M0)          r2       r16     null:0  0x0            0x04100580           {A@1,$4} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     cmp (1|M0)    (gt)f1.1   null<1>:ud    r3.0<0;1,0>:ud    r5.7<0;1,0>:ud  
(W)     cmp (1|M0)    (eq)f1.0   null<1>:d     r3.1<0;1,0>:d     3:w              
(W)     mov (1|M0)               r6.4<1>:hf    0.0:hf                             
(W)     mov (1|M0)               r6.5<1>:hf    0x5:hf                             
(W&f1.1) sel (1|M0)              r7.4<2>:b     r6.4<0;1,0>:w     4:w               {F@2}
(W&f1.0) sel (1|M0)              r7.6<2>:b     r6.5<0;1,0>:w     4:w               {F@1}
(W)     mov (1|M0)               r29.6<1>:d    r4.5<0;1,0>:d                   
        shr (8|M0)               acc2.0<1>:ud  r12.0<1;1,0>:ud   30:w              
(W)     mov (1|M0)               r29.1<1>:d    r7.4<0;1,0>:ub                   {I@4}
(W)     mov (1|M0)               r5.7<1>:d     r7.6<0;1,0>:ub                   {I@4}
        add3 (8|M0)              r99.0<1>:ud   acc0.0<1;0>:ud    acc2.0<1;0>:ud    r29.6<0>:ud      {I@4}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r29.1<0;1,0>:d    r5.7<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r14.0<2>:f    r7.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r14.1<2>:ud   r10.0<0;1,0>:ud   r5.5<0;1,0>:ud  
        mov (8|M0)               r8.0<2>:d     r100.0<1;1,0>:d                 
        mov (8|M0)               r8.1<2>:d     r99.0<1;1,0>:d                   {I@4}
// send: load step[2..3] (epsilon, base) into r42.
(W)     send.ugm (1|M0)          r42      r14     null:0  0x0            0x02109580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x2t.a64
// send: store keys[position * 128 + i].
        send.ugm (8|M0)          null     r8      r2:1    0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
// from == rows: no rows, exit before the pow.
(f1.1)  goto (8|M0)                          L15224                  L15224                
// half = rope / 2; partner = i < half ? i + half : i - half; pair = i < half ? i : i - half. f1.0 = i < rope;
// lanes i >= rope get frequency 0.
L976:
(W)     shr (1|M0)               r2.0<1>:ud    r5.6<0;1,0>:ud    1:w               {$4.src}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.6<0;1,0>:ud    r41.0<1;1,0>:ud 
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    r41.0<1;1,0>:ud  {I@2}
        add (8|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r41.0<1;1,0>:d   {Compacted}
        add (8|M0)               r95.0<1>:d    r41.0<1;1,0>:d    -r2.0<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               r29.4<1>:f    -0.0:f                               {Compacted}
(W)     mov (1|M0)               r29.3<1>:f    0x7FFFFF:f                              
(W)     mov (1|M0)               r29.4<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(f0.0)  sel (8|M0)               r104.0<1>:d   r3.0<1;1,0>:d     r95.0<1;1,0>:d   {I@2}
(f1.0)  goto (8|M0)                          L1128                  L1128                
L1104:
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1128                  L8296                
L1128:
        join (8|M0)                          L8296                                
// frequency = pow(base, -2 pair / rope): the exponent first, a correctly rounded float division (math.inv and
// corrections) into r64.
L1144:
(W)     mov (1|M0)               r6.2<1>:f     r5.6<0;1,0>:ud                  
(f0.0)  sel (8|M0)               r2.0<1>:d     r41.0<1;1,0>:d    r95.0<1;1,0>:d  
(W)     and (1|M0)    (eq)f0.1   r6.3<1>:d     r6.2<0;1,0>:d     2139095040:d               {F@1}
(W)     mov (1|M0)               r6.4<1>:f     0x4F800000:f                               {Compacted}
        mov (8|M0)               r3.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@2}
(W)     and (1|M0)               r2.0<1>:d     r6.2<0;1,0>:d     8388607:d               {F@1}
(W&f0.1) sel (1|M0)              r8.0<1>:f     r6.4<0;1,0>:f     1.0:f              
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r6.3<0;1,0>:ud    0x64000000:ud              {A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r2.0<0;1,0>:d     0:w               {I@2}
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -2.0:f               {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     add (1|M0)               r3.0<1>:d     r42.1<0;1,0>:d    -1065350751:d               {F@1}
(W&~f0.1) sel (1|M0)             r9.0<1>:f     r8.0<0;1,0>:f     0x2F800000:f              
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r6.3<0;1,0>:d     0:w              
(W)     mul (1|M0)               r9.1<1>:f     r6.2<0;1,0>:f     r9.0<0;1,0>:f    {F@1}
(W)     math.inv (1|M0)          r10.0<1>:f    r9.1<0;1,0>:f                    {@1,$6}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r10.0<0;1,0>:f    acc0.0<1;1,0>:f  {$6.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r9.0<0;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r6.2<0;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r64.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
// The library tests a few exponent bit patterns (with r3.0 < 0x9A1) and gives those 0x3F7FFFFF (L1544).
        cmp (8|M0)    (eq)f0.1   null<1>:d     r64.0<1;1,0>:d    987371264:d               {F@1}
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r64.0<1;1,0>:d    969974724:d              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r64.0<1;1,0>:d    998371128:d              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r64.0<1;1,0>:d    992228577:d              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r64.0<1;1,0>:d    1030953463:d              
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.0<0;1,0>:ud    0x9A1:uw             
(~f0.1) goto (8|M0)                          L1576                  L1576                
L1544:
        mov (8|M0)               r43.0<1>:f    0x3F7FFFFF:f                              
        goto (8|M0)                          L1576                  L8296                
L1576:
        join (8|M0)                          L8296                                
// The library's pow: classify |exponent| and base, then a table log2 of base indexed by its leading mantissa
// bits, ((base & 0x7F0000) + 0x10000) >> 17.
L1592:
        mov (8|M0)               r81.0<1>:f    (abs)r64.0<1;1,0>:f              {Compacted}
(W)     and (1|M0)               r6.3<1>:d     r42.1<0;1,0>:d    8323072:d              
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r81.0<1;1,0>:ud   0x7F7FFFFF:ud              {F@1}
(W)     add (1|M0)               r7.0<1>:d     r6.3<0;1,0>:d     65536:d               {I@2}
(W)     add (1|M0)               r2.0<1>:d     r42.1<0;1,0>:d    2139095040:d              
(W)     mov (1|M0)               r24.3<1>:d    r6.0<0;1,0>:d                   
(W)     shr (1|M0)               r8.0<1>:ud    r7.0<0;1,0>:ud    17:w               {I@3}
(~f0.1) cmp (8|M0)    (gt)f0.1   null<1>:d     r2.0<0;1,0>:d     -16777218:d               {I@3}
(W)     mul (1|M0)               r9.0<1>:d     r8.0<0;1,0>:d     12:w               {Compacted,I@2}
(W)     addc (1|M0)              r2.0<1>:ud    r24.3<0;1,0>:ud   0x14:ud              {AccWrEn}
(W)     mov (1|M0)               r24.2<1>:d    r6.1<0;1,0>:d                   
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r2.0<0;1,0>:ud    r9.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (1|M0)               r2.1<1>:ud    r10.0<0;1,0>:ud   r24.2<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r14.0<2>:d    r11.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r14.1<2>:ud   r12.0<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(W)     shr (1|M0)               r42.4<1>:ud   r42.1<0;1,0>:ud   23:w              
// send: load a three-float log2 table entry (d32x3t) at const_base + 0x14 + 12 * index into r13.
(W)     send.ugm (1|M0)          r13      r14     null:0  0x0            0x0218A580           {A@2,$7} // wr:1+0, rd:1; load.ugm.d32x3t.a64.ca.ca
(W)     and (1|M0)               r42.5<1>:d    r42.1<0;1,0>:d    8388607:d              
(W)     mov (1|M0)               r29.5<1>:d    1065353216:d                              
(W)     mov (1|M0)               r16.0<1>:d    1073725440:d                              
(W)     add (1|M0)               r3.2<1>:d     r42.4<0;1,0>:d    -127:w               {I@4}
(W)     bfn.0xF8 (1|M0)          r3.1<1>:ud    r42.1<0;0>:ud     r29.3<0;0>:ud     r29.5<0>:ud      {I@3} // s0&s1|s2
(W)     mov (1|M0)               r6.2<1>:f     r3.2<0;1,0>:d                    {I@2}
(W)     bfn.0xE0 (1|M0)          r3.2<1>:ud    r42.5<0;0>:ud     r29.5<0;0>:ud     r16.0<0>:d       {F@1} // (s0|s1)&s2
(W)     add (1|M0)               r3.0<1>:d     r42.1<0;1,0>:d    1081999360:d              
(W)     add (1|M0)               r6.3<1>:f     r3.1<0;1,0>:f     -r3.2<0;1,0>:f   {A@2}
(W)     mul (1|M0)               r3.1<1>:f     r6.2<0;1,0>:f     0x3805FDF4:f              
(W)     mul (1|M0)               r6.4<1>:f     r13.2<0;1,0>:f    r3.2<0;1,0>:f    {$7.dst}
(W)     mul (1|M0)               r7.2<1>:f     r6.3<0;1,0>:f     r13.2<0;1,0>:f   {F@3}
(W)     add (1|M0)               r7.0<1>:f     r6.4<0;1,0>:f     -1.0:f               {Compacted,F@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:d     r3.0<0;1,0>:d     2147221505:d               {I@1}
(W)     add (1|M0)               r8.0<1>:f     r7.2<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r11.1<1>:f    r6.2<0;1,0>:f     0x3F317000:f              
(W)     mul (1|M0)               r8.1<1>:f     r8.0<0;1,0>:f     0.25:f               {Compacted,F@2}
(W)     mul (1|M0)               r10.1<1>:f    r8.0<0;1,0>:f     r8.0<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r2.0<1>:f     -r8.1<0;1,0>:f    0x3EAAAAAB:f               {F@2}
(W)     add (1|M0)               r12.0<1>:f    r3.1<0;1,0>:f     r13.1<0;1,0>:f  
(W)     mul (1|M0)               r9.0<1>:f     r8.0<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r7.1<1>:f     r13.0<0;1,0>:f    r7.0<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r10.0<1>:f    r9.0<0;1,0>:f     -0.5:f               {Compacted,F@2}
(W&~f1.0) sel (1|M0)             r14.1<1>:d    r7.2<0;1,0>:d     0:w              
(W)     mul (1|M0)               r11.0<1>:f    r10.1<0;1,0>:f    r10.0<0;1,0>:f   {Compacted,F@1}
(W&f1.0) sel (1|M0)              r2.0<1>:d     r7.2<0;1,0>:d     0:w              
(W)     add (1|M0)               r3.2<1>:f     r11.1<0;1,0>:f    r7.1<0;1,0>:f   
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r11.0<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r24.7<1>:f    r3.2<0;1,0>:f     r14.1<0;1,0>:f   {A@2}
(W)     add (1|M0)               r24.5<1>:f    r14.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,A@1}
        mul (8|M0)               acc0.0<1>:f   r64.0<1;1,0>:f    4097.0:f              
(W)     add (1|M0)               r8.0<1>:f     r24.7<0;1,0>:f    r24.5<0;1,0>:f   {F@2}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r64.0<1;1,0>:f  {Compacted}
// r47, r50, r51 and r52 here and below, and r56 for r55: operands that shared a bank now lie in two.
(W)     mul (1|M0)               r50.1<1>:f    r8.0<0;1,0>:f     4097.0:f               {F@2}
        add (8|M0)               r85.0<1>:f    acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
(W)     add (1|M0)               r9.0<1>:f     r8.0<0;1,0>:f     r50.1<0;1,0>:f   {Compacted,F@2}
        add (8|M0)               r86.0<1>:f    r64.0<1;1,0>:f    -r85.0<1;1,0>:f  {Compacted,F@2}
(W)     add (1|M0)               r24.4<1>:f    r9.0<0;1,0>:f     -r50.1<0;1,0>:f  {F@2}
        mul (8|M0)               r93.0<1>:f    r85.0<1;1,0>:f    r24.4<0;1,0>:f   {Compacted,F@1}
        mov (8|M0)               r3.0<1>:f     (abs)r93.0<1;1,0>:f              {Compacted,F@1}
(~f0.1) cmp (8|M0)    (gt)f0.1   null<1>:ud    r3.0<1;1,0>:ud    0x42819F00:ud              {F@1}
(f0.1)  goto (8|M0)                          L2760                  L2760                
L2416:
        mul (8|M0)               acc0.0<1>:f   r93.0<1;1,0>:f    1.442695e+00:f              
(W)     add (1|M0)               r2.0<1>:f     r24.7<0;1,0>:f    -r24.4<0;1,0>:f 
        add (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   0x4B400000:f               {Compacted}
(W)     add (1|M0)               r3.0<1>:f     r24.5<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,A@2}
        add (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    0xCB400000:f               {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r86.0<1;1,0>:f    r24.4<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r86.0<1;1,0>:f    r3.0<0;1,0>:f    {Compacted,F@3}
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   0x3F317200:f              
        mul (8|M0)               r9.0<1>:f     r85.0<1;1,0>:f    r3.0<0;1,0>:f    {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0x35BFBE8E:f              
        add (8|M0)               acc2.0<1>:f   r93.0<1;1,0>:f    -acc3.0<1;1,0>:f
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
        add (8|M0)               r43.0<1>:d    r12.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,A@1}
        goto (8|M0)                          L2760                  L8296                
// Special operands (zero, infinite or NaN base or exponent, negative base, integral exponents) branch off here;
// their results come from small constant tables.
L2760:
        join (8|M0)                          L8296                                
L2776:
        add (8|M0)               r3.0<1>:d     r81.0<1;1,0>:d    -2139095040:d              
        shr (8|M0)               r2.0<1>:ud    r64.0<1;1,0>:ud   23:w              
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.0<1;1,0>:ud    0xC0000000:ud              {I@2}
(W)     and (1|M0)               r24.5<1>:d    r42.4<0;1,0>:d    255:w              
        and (8|M0)               r103.0<1>:d   r64.0<1;1,0>:d    8388607:d              
        and (8|M0)               r84.0<1>:d    r2.0<1;1,0>:d     255:w               {Compacted,I@4}
(~f1.1) goto (8|M0)                          L2928                  L2928                
L2880:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r6.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L2928                  L3256                
L2928:
        join (8|M0)                          L3256                                
L2944:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r81.0<1;1,0>:ud   0x4B7FFFFF:ud             
(~f1.0) goto (8|M0)                          L3024                  L3024                
L2976:
(W)     mov (1|M0)               r2.0<2>:b     2:w                              
        mov (8|M0)               r6.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L3024                  L3256                
L3024:
        join (8|M0)                          L3256                                
L3040:
        add (8|M0)               r2.0<1>:d     r81.0<1;1,0>:d    8388608:d              
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    23:w               {I@1}
        and (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     31:w               {Compacted,I@1}
        shl (8|M0)               r96.0<1>:d    r81.0<1;1,0>:d    acc0.0<1;1,0>:d 
        and (8|M0)    (eq)f0.1   null<1>:d     r96.0<1;1,0>:d    8388607:d               {I@1}
(f0.1)  goto (8|M0)                          L3176                  L3176                
L3128:
(W)     mov (1|M0)               r2.0<2>:b     0:w                              
        mov (8|M0)               r6.0<1>:b     r2.0<0;1,0>:b                    {I@1}
        goto (8|M0)                          L3176                  L3256                
L3176:
        join (8|M0)                          L3256                                
L3192:
        and (8|M0)    (eq)f1.1   null<1>:d     r96.0<1;1,0>:d    8388608:d              
(W)     mov (1|M0)               r2.0<1>:hf    0x2:hf                              {I@4}
(f1.1)  sel (8|M0)               r3.0<2>:b     r2.0<0;1,0>:w     1:w               {F@1}
        mov (8|M0)               r6.0<1>:b     r3.0<2;1,0>:b                    {I@1}
L3256:
        join (8|M0)                          L8296                                
L3272:
(W)     cmp (8|M0)    (ne)f1.1   null<1>:d     r24.5<0;1,0>:d    127:w              
(W)     and (1|M0)               r2.0<1>:d     r42.1<0;1,0>:d    -2139095041:d              
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r64.0<1;0>:ud     r29.3<0;0>:ud     r84.0<1>:ud      // s0&s1|s2
(W&~f1.1) cmp (8|M0)  (ne)f1.1   null<1>:d     r2.0<0;1,0>:d     0:w               {I@2}
(f1.1)  cmp (8|M0)    (ne)f1.1   null<1>:d     r3.0<1;1,0>:d     0:w               {I@2}
(f1.1)  goto (8|M0)                          L3416                  L3416                
L3368:
        add (8|M0)               r8.0<1>:f     r64.0<1;1,0>:f    r42.1<0;1,0>:f   {Compacted}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r29.5<0;0>:ud     r8.0<1;0>:ud      r29.4<0>:ud      {F@1} // s0|s1&s2
        mul (8|M0)               r43.0<1>:f    r2.0<1;1,0>:f     r2.0<1;1,0>:f    {Compacted,I@1}
        goto (8|M0)                          L3416                  L8296                
L3416:
        join (8|M0)                          L8296                                
L3432:
(W)     cmp (8|M0)    (ne)f1.0   null<1>:d     r24.5<0;1,0>:d    255:w              
        cmp (8|M0)    (ne)f0.1   null<1>:d     r84.0<1;1,0>:d    255:w              
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(W&~f1.0) cmp (8|M0)  (eq)f1.0   null<1>:d     r42.5<0;1,0>:d    0:w              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r103.0<1;1,0>:d   0:w              
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f0.1)  sel (8|M0)               r7.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(f1.1)  goto (8|M0)                          L3600                  L3600                
L3576:
        add (8|M0)               r43.0<1>:f    r64.0<1;1,0>:f    r42.1<0;1,0>:f   {Compacted}
        goto (8|M0)                          L3600                  L8296                
L3600:
        join (8|M0)                          L8296                                
L3616:
(W)     cmp (8|M0)    (ne)f1.0   null<1>:f     r42.1<0;1,0>:f    0.0:f              
(W)     shr (1|M0)               r24.7<1>:ud   r42.1<0;1,0>:ud   31:w              
        mov (8|M0)               r77.0<1>:d    r6.0<1;1,0>:ub                  
(f1.0)  goto (8|M0)                          L4136                  L4136                
L3680:
        and (8|M0)               r2.0<1>:d     r77.0<1;1,0>:d    r24.7<0;1,0>:d   {Compacted,I@2}
(W)     addc (1|M0)              r3.0<1>:ud    r24.3<0;1,0>:ud   0x968:ud              {AccWrEn}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r3.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:ud    r7.0<0;1,0>:ud    r24.2<0;1,0>:ud  {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:d     r64.0<1;1,0>:d    -1:w              
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r3.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
(W)     mul (1|M0)               r24.4<1>:f    r42.1<0;1,0>:f    r42.1<0;1,0>:f  
// send: per-lane load from const_base + 0x968 + 4 * (a selector bit) into r92.
        send.ugm (8|M0)          r92      r10     null:0  0x0            0x04180580           {A@1,$8} // wr:2+0, rd:1; load.ugm.d32.a64.ca.ca
(f0.1)  goto (8|M0)                          L4096                  L4096                
L3848:
(W)     and (1|M0)    (eq)f1.0   r2.0<1>:d     r24.4<0;1,0>:d    2139095040:d               {F@1}
(W)     and (1|M0)               r9.0<1>:d     r24.4<0;1,0>:d    8388607:d              
(W)     mov (1|M0)               r2.1<1>:ud    0x4F800000:ud                             
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r9.0<0;1,0>:d     0:w               {I@2}
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r2.0<0;1,0>:ud    0x64000000:ud             
(W&f1.0) sel (1|M0)              r3.0<1>:f     r2.1<0;1,0>:f     1.0:f               {I@3}
(W&~f0.1) cmp (8|M0)  (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     0:w              
(W&~f1.1) sel (1|M0)             r6.2<1>:f     r3.0<0;1,0>:f     0x2F800000:f               {F@1}
(W)     mul (1|M0)               r6.3<1>:f     r24.4<0;1,0>:f    r6.2<0;1,0>:f    {F@1}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r7.0<1>:f     r6.3<0;1,0>:f                    {$9}
        sync.nop                             null                             {Compacted,$8.dst}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r92.0<1;1,0>:f    r24.4<0;1,0>:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<0;1,0>:f     r92.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.2<0;1,0>:f    {Compacted}
(~f1.1) sel (8|M0)               r43.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L4096                  L8296                
L4096:
        join (8|M0)                          L4136                                
L4112:
        mul (8|M0)               r43.0<1>:f    r24.4<0;1,0>:f    r92.0<1;1,0>:f   {Compacted,$8.dst}
        goto (8|M0)                          L4136                  L8296                
L4136:
        join (8|M0)                          L8296                                
L4152:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r84.0<1;1,0>:d    255:w              
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(~f1.0) cmp (8|M0)    (ne)f1.0   null<1>:d     r77.0<1;1,0>:d    0:w              
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r42.1<0;1,0>:f    -1.0:f               {A@1}
(f1.0)  goto (8|M0)                          L8144                  L8144                
L4224:
        cmp (8|M0)    (ne)f1.0   null<1>:d     r84.0<1;1,0>:d    255:w               {F@1}
(f1.0)  cmp (8|M0)    (ne)f1.0   null<1>:d     r24.5<0;1,0>:d    255:w              
(f1.0)  goto (8|M0)                          L4760                  L4760                
L4272:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r24.5<0;1,0>:ud   0x7F:uw             
        cmp (8|M0)    (gt)f1.0   null<1>:d     r64.0<1;1,0>:d    -1:w              
(f0.1)  goto (8|M0)                          L4704                  L4704                
L4320:
(f1.0)  goto (8|M0)                          L4488                  L4488                
L4336:
        and (8|M0)               r2.0<1>:d     r77.0<1;1,0>:d    r24.7<0;1,0>:d   {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r24.3<0;1,0>:ud   0x984:ud              {AccWrEn}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r3.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:ud    r7.0<0;1,0>:ud    r24.2<0;1,0>:ud  {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r3.1<0;1,0>:ud   {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// send: per-lane load from const_base + 0x984 + 4 * (a selector bit) into r12.
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04180580           {A@1,$10} // wr:2+0, rd:1; load.ugm.d32.a64.ca.ca
        mov (8|M0)               r43.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$10.dst}
        goto (8|M0)                          L4488                  L8296                
L4488:
        join (8|M0)                          L4704                                
L4504:
        and (8|M0)               r8.0<1>:d     r77.0<1;1,0>:d    r24.7<0;1,0>:d   {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r24.3<0;1,0>:ud   0x968:ud              {AccWrEn}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$8.src}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r6.2<1>:ud    r10.0<0;1,0>:ud   r24.2<0;1,0>:ud  {I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
(W)     mul (1|M0)               r2.0<1>:f     r42.1<0;1,0>:f    r42.1<0;1,0>:f  
        add (8|M0)               r14.1<2>:ud   r12.0<1;1,0>:ud   r6.2<0;1,0>:ud   {I@1}
        mov (8|M0)               r14.0<2>:d    r11.0<1;1,0>:d                  
        mul (8|M0)               acc0.0<1>:f   r2.0<0;1,0>:f     r64.0<1;1,0>:f   {Compacted,F@1}
// send: per-lane load from const_base + 0x968 + 4 * (a selector bit) into r2.
        send.ugm (8|M0)          r2       r14     null:0  0x0            0x04180580           {A@1,$11} // wr:2+0, rd:1; load.ugm.d32.a64.ca.ca
(W)     cmp (8|M0)    (eq)f1.1   null<1>:f     (abs)r42.1<0;1,0>:f  inf:f           
(~f1.1) sel (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   inf:f              
        mul (8|M0)               r43.0<1>:f    acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$11.dst}
        goto (8|M0)                          L4704                  L8296                
L4704:
        join (8|M0)                          L4760                                
L4720:
        mul (8|M0)               acc0.0<1>:f   r64.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted}
(~f1.0) sel (8|M0)               r43.0<1>:f    acc0.0<1;1,0>:f   0.0:f              
        goto (8|M0)                          L4760                  L8296                
L4760:
        join (8|M0)                          L8144                                
L4776:
(W)     cmp (1|M0)    (gt)f0.1   r2.0<1>:f     r42.1<0;1,0>:f    0.0:f              
(W)     mov (1|M0)               r3.0<1>:d     -r2.0<0;1,0>:d                   {F@1}
        or (8|M0)     (eq)f1.0   null<1>:d     r77.0<1;1,0>:d    r3.0<0;1,0>:d    {I@1}
(~f1.0) goto (8|M0)                          L4864                  L4864                
L4840:
        mov (8|M0)               r43.0<1>:f    qnan(0x0):f                               {Compacted}
        goto (8|M0)                          L4864                  L8296                
L4864:
        join (8|M0)                          L8144                                
// The extended-precision path: log2 of |base| (scaled by 2^64 when subnormal) from table entries indexed by its
// mantissa, in two parts.
L4880:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r24.5<0;1,0>:d    0:w              
(W)     mul (1|M0)               r2.0<1>:f     (abs)r42.1<0;1,0>:f  0x5F800000:f            {Compacted}
        and (8|M0)               r3.0<1>:d     r77.0<1;1,0>:d    r24.7<0;1,0>:d   {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r24.3<0;1,0>:ud   0x968:ud              {AccWrEn}
(W&f0.1) sel (1|M0)              r8.0<1>:f     r2.0<0;1,0>:f     (abs)r42.1<0;1,0>:f {F@1}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     and (1|M0)               r6.2<1>:d     r8.0<0;1,0>:d     7864320:d               {F@1}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.1<1>:d     r6.2<0;1,0>:d     524288:d               {I@2}
        addc (8|M0)              r10.0<1>:ud   r7.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn,Compacted,$8.src}
(W)     shr (1|M0)               r8.1<1>:ud    r7.1<0;1,0>:ud    20:w               {I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r8.2<1>:d     r8.1<0;1,0>:d     2:w               {I@2}
(W)     addc (1|M0)              r12.0<1>:ud   r24.3<0;1,0>:ud   0x39C:ud              {AccWrEn}
(W)     mov (1|M0)               r25.1<1>:f    0x807FFFFF:f                              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r12.0<0;1,0>:ud   r8.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r9.1<1>:ud    r2.0<0;1,0>:ud    r24.2<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r13.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r16.1<2>:ud   r14.0<0;1,0>:ud   r9.1<0;1,0>:ud   {I@1}
(W)     bfn.0xF8 (1|M0)          r24.7<1>:ud   r8.0<0;0>:ud      r25.1<0;0>:ud     r29.5<0>:ud      {F@2} // s0&s1|s2
// send: load a table constant (d32x1t) at const_base + 0x39C + 4 * index into r26.
(W)     send.ugm (1|M0)          r26      r16     null:0  0x0            0x02188580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64.ca.ca
(W)     shl (1|M0)               r3.2<1>:d     r8.1<0;1,0>:d     3:w              
(W)     addc (1|M0)              r7.0<1>:ud    r24.3<0;1,0>:ud   0x3C0:ud              {AccWrEn}
(W)     mov (1|M0)               r6.4<1>:f     (abs)r8.0<0;1,0>:f               {Compacted}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r12.0<1>:ud   r7.0<0;1,0>:ud    r3.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.6<1>:hf    -qnan(0x1C0):hf                             
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r14.0<1>:ud   r24.3<0;1,0>:ud   0x408:ud              {AccWrEn}
(W)     mov (1|M0)               r22.0<2>:f    r12.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r3.0<1>:f     r26.0<0;1,0>:f    r24.7<0;1,0>:f   {Compacted,$12.dst}
(W)     add (1|M0)               r9.1<1>:ud    r15.0<0;1,0>:ud   r24.2<0;1,0>:ud  {I@1}
(W)     and (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     1966080:d               {F@1}
(W)     add (1|M0)               r2.4<1>:d     r6.4<0;1,0>:d     -1060634624:d              
(W)     add (1|M0)               r6.2<1>:d     r3.1<0;1,0>:d     131072:d               {I@2}
(W)     add (1|M0)               r3.1<1>:ud    r2.0<0;1,0>:ud    r24.2<0;1,0>:ud 
(W)     shr (1|M0)               r2.1<1>:ud    r6.2<0;1,0>:ud    18:w               {I@2}
(W)     add (1|M0)               r22.1<2>:ud   r13.0<0;1,0>:ud   r3.1<0;1,0>:ud   {I@2}
(W)     shl (1|M0)               r2.2<1>:d     r2.1<0;1,0>:d     2:w               {I@2}
(W)     shl (1|M0)               r6.3<1>:d     r2.1<0;1,0>:d     3:w              
(W)     addc (1|M0)              r16.0<1>:ud   r14.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     asr (1|M0)               r7.2<1>:d     r2.4<0;1,0>:d     23:w              
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r18.0<2>:f    r16.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r18.1<2>:ud   r17.0<0;1,0>:ud   r9.1<0;1,0>:ud   {I@1}
(W)     addc (1|M0)              r19.0<1>:ud   r24.3<0;1,0>:ud   0x42C:ud              {AccWrEn}
// send: load a table constant (d32x1t) at const_base + 0x42C + ... into r25.
(W)     send.ugm (1|M0)          r25      r18     null:0  0x0            0x02188580           {A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a64.ca.ca
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r14.0<1>:ud   r19.0<0;1,0>:ud   r6.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r16.0<1>:ud   r24.3<0;1,0>:ud   0x474:ud              {AccWrEn}
(W)     mov (1|M0)               r2.0<2>:f     r14.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r6.3<1>:ud    r17.0<0;1,0>:ud   r24.2<0;1,0>:ud  {I@1}
(W)     mul (1|M0)               r7.0<1>:f     r3.0<0;1,0>:f     r25.0<0;1,0>:f   {Compacted,$13.dst}
(W)     and (1|M0)               r6.2<1>:d     r7.0<0;1,0>:d     507904:d               {F@1}
(W)     add (1|M0)               r7.1<1>:d     r6.2<0;1,0>:d     16384:w               {I@1}
(W)     add (1|M0)               r6.2<1>:ud    r20.0<0;1,0>:ud   r24.2<0;1,0>:ud 
(W)     shr (1|M0)               r8.1<1>:ud    r7.1<0;1,0>:ud    15:w               {I@2}
// send: load two table constants (d32x2t) at const_base + 0x474 + ... into r20.
(W)     send.ugm (1|M0)          r20      r22     null:0  0x0            0x02189580           {A@2,$14} // wr:1+0, rd:1; load.ugm.d32x2t.a64.ca.ca
(W)     shl (1|M0)               r8.2<1>:d     r8.1<0;1,0>:d     2:w               {I@1}
(W)     shl (1|M0)               r3.2<1>:d     r8.1<0;1,0>:d     3:w              
(W)     addc (1|M0)              r3.0<1>:ud    r16.0<0;1,0>:ud   r8.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r2.1<2>:ud    r15.0<0;1,0>:ud   r6.2<0;1,0>:ud  
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r21.0<1>:ud   r24.3<0;1,0>:ud   0x4B8:ud              {AccWrEn}
(W)     mov (1|M0)               r16.0<2>:f    r3.0<0;1,0>:f                    {Compacted,I@4}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r23.0<1>:ud   r21.0<0;1,0>:ud   r3.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r16.1<2>:ud   r18.0<0;1,0>:ud   r6.3<0;1,0>:ud  
(W)     add (1|M0)               r2.2<1>:ud    r19.0<0;1,0>:ud   r24.2<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: load two table constants (d32x2t) at const_base + 0x4B8 + ... into r17; sends 475 and 479 read the
// neighbouring entries into r18 and r15.
(W)     send.ugm (1|M0)          r17      r2      null:0  0x0            0x02189580           {A@2,$15} // wr:1+0, rd:1; load.ugm.d32x2t.a64.ca.ca
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r18      r16     null:0  0x0            0x02188580           {$0} // wr:1+0, rd:1; load.ugm.d32x1t.a64.ca.ca
(W)     mov (1|M0)               r8.0<2>:f     r23.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r8.1<2>:ud    r12.0<0;1,0>:ud   r2.2<0;1,0>:ud   {I@1}
(W&f0.1) sel (1|M0)              r7.1<1>:d     r2.6<0;1,0>:w     0:w              
(W)     send.ugm (1|M0)          r15      r8      null:0  0x0            0x02189580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x2t.a64.ca.ca
(W)     add (1|M0)               r3.0<1>:d     r7.2<0;1,0>:d     r7.1<0;1,0>:d    {I@1}
(W)     add (1|M0)               r6.2<1>:ud    r9.0<0;1,0>:ud    r24.2<0;1,0>:ud 
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r15.7<1>:f    r3.0<0;1,0>:d                    {Compacted,I@2}
        add (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud   r6.2<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     add (1|M0)               r15.5<1>:f    r20.0<0;1,0>:f    r15.7<0;1,0>:f   {F@1}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$15.dst}
(W)     add (1|M0)               r15.4<1>:f    r15.5<0;1,0>:f    r17.0<0;1,0>:f   {F@1}
(W)     mul (1|M0)               r15.6<1>:f    r7.0<0;1,0>:f     r18.0<0;1,0>:f   {Compacted,$0.dst}
// send: per-lane load from the library's constant table into r8.
        send.ugm (8|M0)          r8       r12     null:0  0x0            0x04180580           {A@1,$2} // wr:2+0, rd:1; load.ugm.d32.a64.ca.ca
(W)     add (1|M0)               r15.2<1>:f    r15.6<0;1,0>:f    0xBFB88000:f               {F@1}
(W)     add (1|M0)               r15.3<1>:f    r15.4<0;1,0>:f    r15.0<0;1,0>:f  
(W)     add (1|M0)               r24.5<1>:f    r15.3<0;1,0>:f    r15.2<0;1,0>:f   {F@1}
(W)     shr (1|M0)               r2.0<1>:ud    r24.5<0;1,0>:ud   23:w               {F@1}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r98.0<1>:d    r3.0<0;1,0>:d     r84.0<1;1,0>:d   {Compacted,I@1}
        mov (8|M0)               r43.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r98.0<1;1,0>:ud   0x109:uw              {I@1}
(f0.1)  goto (8|M0)                          L6416                  L6416                
L6240:
        xor (8|M0)               r2.0<1>:d     r24.5<0;1,0>:d    r64.0<1;1,0>:d   {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r24.3<0;1,0>:ud   0x95C:ud              {AccWrEn}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    29:w               {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@2}
(W)     add (1|M0)               r3.1<1>:ud    r7.0<0;1,0>:ud    r24.2<0;1,0>:ud  {I@2}
        addc (8|M0)              r8.0<1>:ud    r3.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r3.1<0;1,0>:ud   {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// send: per-lane load from const_base + 0x95C + 4 * (a selector bit) into r12.
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04180580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64.ca.ca
        mul (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r43.0<1>:f    r43.0<1;1,0>:f    acc0.0<1;1,0>:f 
        goto (8|M0)                          L6416                  L8296                
// exp2 of exponent * log2(base): split into an integer part and a 1/128 fraction.
L6416:
        join (8|M0)                          L8144                                
L6432:
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r98.0<1;1,0>:ud   0xC0:uw             
(~f0.1) goto (8|M0)                          L8144                  L8296                
L6464:
(W)     mul (1|M0)               r11.0<1>:f    r26.0<0;1,0>:f    r25.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r2.0<1>:f     r15.7<0;1,0>:f    -r15.5<0;1,0>:f 
(W)     add (1|M0)               r3.1<1>:f     r15.5<0;1,0>:f    -r15.4<0;1,0>:f 
(W)     mul (1|M0)               r12.0<1>:f    r11.0<0;1,0>:f    r18.0<0;1,0>:f   {Compacted,F@3}
(W)     add (1|M0)               r3.0<1>:f     r20.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r6.2<1>:f     r17.0<0;1,0>:f    r3.1<0;1,0>:f    {F@3}
(W)     mul (1|M0)               r2.0<1>:f     r24.7<0;1,0>:f    4097.0:f              
(W)     mul (1|M0)               r12.3<1>:f    r12.0<0;1,0>:f    4097.0:f               {F@4}
(W)     add (1|M0)               r7.1<1>:f     r3.0<0;1,0>:f     r6.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r2.1<1>:f     r2.0<0;1,0>:f     -r24.7<0;1,0>:f  {F@3}
(W)     add (1|M0)               r3.0<1>:f     r12.3<0;1,0>:f    -r12.0<0;1,0>:f  {Compacted,F@3}
(W)     add (1|M0)               r6.3<1>:f     r15.4<0;1,0>:f    -r15.3<0;1,0>:f 
(W)     add (1|M0)               r12.1<1>:f    r2.0<0;1,0>:f     -r2.1<0;1,0>:f   {F@3}
(W)     add (1|M0)               r6.2<1>:f     r12.3<0;1,0>:f    -r3.0<0;1,0>:f   {F@3}
(W)     add (1|M0)               r7.0<1>:f     r15.0<0;1,0>:f    r6.3<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r12.2<1>:f    r24.7<0;1,0>:f    -r12.1<0;1,0>:f  {F@3}
(W)     mul (1|M0)               r6.4<1>:f     r12.1<0;1,0>:f    r6.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r6.3<1>:f     r12.0<0;1,0>:f    -r6.2<0;1,0>:f  
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@4}
(W)     add (1|M0)               r7.0<1>:f     r6.4<0;1,0>:f     -r15.6<0;1,0>:f  {F@3}
(W)     mul (1|M0)               r7.1<1>:f     r12.2<0;1,0>:f    r6.2<0;1,0>:f   
(W)     mul (1|M0)               r8.1<1>:f     r12.1<0;1,0>:f    r6.3<0;1,0>:f    {F@4}
(W)     add (1|M0)               r9.0<1>:f     r20.1<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@4}
(W)     add (1|M0)               r8.0<1>:f     r7.1<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@3}
(W)     mul (1|M0)               r2.0<1>:f     r12.2<0;1,0>:f    r6.3<0;1,0>:f   
(W)     add (1|M0)               r10.0<1>:f    r17.1<0;1,0>:f    r9.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r9.0<1>:f     r8.1<0;1,0>:f     r8.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r24.4<1>:f    r15.1<0;1,0>:f    r10.0<0;1,0>:f   {F@2}
(W)     add (1|M0)               r10.1<1>:f    r2.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r10.0<1>:f    r15.3<0;1,0>:f    -r24.5<0;1,0>:f 
(W)     add (1|M0)               r10.5<1>:f    r15.2<0;1,0>:f    r10.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r10.4<1>:f    r15.2<0;1,0>:f    r10.0<0;1,0>:f   {F@2}
(W)     mul (1|M0)               r3.0<1>:f     r10.5<0;1,0>:f    0x3DAB1EA1:f               {F@2}
(W)     add (1|M0)               r8.0<1>:f     r10.4<0;1,0>:f    r10.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r10.2<1>:f    -r3.0<0;1,0>:f    0x3E246F69:f               {F@2}
(W)     add (1|M0)               r2.0<1>:f     r24.4<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,F@2}
(W)     mul (1|M0)               r11.0<1>:f    r10.5<0;1,0>:f    r10.2<0;1,0>:f   {F@2}
(W)     add (1|M0)               r13.0<1>:f    r11.0<0;1,0>:f    0xBEB1C35D:f               {F@1}
(W)     mul (1|M0)               r7.0<1>:f     r10.5<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r14.0<1>:f    r7.0<0;1,0>:f     8.941205e-04:f               {F@1}
(W)     mul (1|M0)               r8.1<1>:f     r10.5<0;1,0>:f    r14.0<0;1,0>:f   {F@1}
(W)     add (1|M0)               r2.1<1>:f     r24.5<0;1,0>:f    r8.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r24.5<0;1,0>:f    -r2.1<0;1,0>:f  
(W)     mul (1|M0)               r9.1<1>:f     r6.3<0;1,0>:f     4097.0:f               {F@2}
(W)     add (1|M0)               r47.0<1>:f    r2.1<0;1,0>:f     -r6.3<0;1,0>:f
(W)     add (1|M0)               r7.0<1>:f     r9.1<0;1,0>:f     -r6.3<0;1,0>:f   {F@2}
(W)     add (1|M0)               r6.2<1>:f     r8.1<0;1,0>:f     r2.2<0;1,0>:f   
(W)     add (1|M0)               r11.0<1>:f    r9.1<0;1,0>:f     -r7.0<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r6.4<1>:f     r2.0<0;1,0>:f     r47.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r10.0<1>:f    r6.3<0;1,0>:f     -r11.0<0;1,0>:f  {Compacted,F@2}
        mul (8|M0)               r12.0<1>:f    r85.0<1;1,0>:f    r11.0<0;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r86.0<1;1,0>:f    r10.0<0;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   r85.0<1;1,0>:f    r10.0<0;1,0>:f   {Compacted}
        add (8|M0)               r3.0<1>:f     r12.0<1;1,0>:f    98304.0:f               {Compacted,F@3}
        mul (8|M0)               r8.0<1>:f     r86.0<1;1,0>:f    r11.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r9.0<1>:f     r6.2<0;1,0>:f     r6.4<0;1,0>:f   
        add (8|M0)               r13.0<1>:f    acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        shl (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     3:w               {Compacted,F@4}
        add (8|M0)               r15.0<1>:f    r3.0<1;1,0>:f     -98304.0:f               {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r24.3<0;1,0>:ud   0x540:ud              {AccWrEn,F@2}
        mul (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    r9.0<0;1,0>:f    {Compacted}
        add (8|M0)               acc2.0<1>:f   r8.0<1;1,0>:f     r13.0<1;1,0>:f   {Compacted}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    1016:w               {Compacted,I@2}
        add (8|M0)               r15.0<1>:f    r12.0<1;1,0>:f    -r15.0<1;1,0>:f  {Compacted,F@3}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@2}
        add (8|M0)               r2.0<1>:f     acc3.0<1;1,0>:f   acc2.0<1;1,0>:f 
        addc (8|M0)              r8.0<1>:ud    r11.0<0;1,0>:ud   r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        shl (8|M0)               r16.0<1>:d    r3.0<1;1,0>:d     10:w               {Compacted}
(W)     add (1|M0)               r6.2<1>:ud    r13.0<0;1,0>:ud   r24.2<0;1,0>:ud  {I@3}
        add (8|M0)               acc2.0<1>:f   r15.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        asr (8|M0)               r94.0<1>:d    r16.0<1;1,0>:d    17:w               {Compacted,I@3}
        add (8|M0)               r16.1<2>:ud   r2.0<1;1,0>:ud    r6.2<0;1,0>:ud   {I@2}
        mov (8|M0)               r16.0<2>:d    r8.0<1;1,0>:d                   
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   5.550411e-02:f              
// send: load the exp2 table pair (d32x2) at const_base + 0x540 + 8 * (fraction index & 127) into r78-r79.
        send.ugm (8|M0)          r78      r16     null:0  0x0            0x04281580           {A@1,$4} // wr:2+0, rd:2; load.ugm.d32x2.a64.ca.ca
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   2.402265e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   6.931472e-01:f              
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r78.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               r97.0<1>:f    acc0.0<1;1,0>:f   r79.0<1;1,0>:f   {Compacted}
        add (8|M0)               r76.0<1>:f    r78.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,F@1}
        shr (8|M0)               r3.0<1>:ud    r76.0<1;1,0>:ud   23:w               {F@1}
        and (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     255:w               {Compacted,I@1}
        add (8|M0)               r80.0<1>:d    acc0.0<1;1,0>:d   r94.0<1;1,0>:d  
        cmp (8|M0)    (lt)f1.1   null<1>:d     r80.0<1;1,0>:d    255:w               {I@1}
(f1.1)  goto (8|M0)                          L7600                  L7600                
L7576:
        mul (8|M0)               r43.0<1>:f    r43.0<1;1,0>:f    inf:f               {Compacted}
        goto (8|M0)                          L7600                  L8296                
// Overflow, underflow and sign fix-ups of the result.
L7600:
        join (8|M0)                          L8144                                
L7616:
        cmp (8|M0)    (gt)f1.0   null<1>:d     r80.0<1;1,0>:d    0:w              
(f1.0)  goto (8|M0)                          L8080                  L8080                
L7648:
        cmp (8|M0)    (gt)f0.1   null<1>:d     r80.0<1;1,0>:d    -10:w              
(f0.1)  goto (8|M0)                          L7840                  L7840                
L7680:
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r80.0<1;1,0>:ud   0xFFFFFFDF:ud             
(f1.1)  goto (8|M0)                          L7736                  L7736                
L7712:
        mul (8|M0)               r43.0<1>:f    r43.0<1;1,0>:f    0.0:f               {Compacted,F@1}
        goto (8|M0)                          L7736                  L8296                
L7736:
        join (8|M0)                          L7840                                
L7752:
        shl (8|M0)               r3.0<1>:d     r94.0<1;1,0>:d    23:w               {Compacted}
        mul (8|M0)               acc0.0<1>:f   r43.0<1;1,0>:f    5.421011e-20:f               {Compacted,F@1}
        add (8|M0)               acc2.0<1>:d   r3.0<1;1,0>:d     1602224128:d               {I@1}
        and (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        mul (8|M0)               r7.0<1>:f     r76.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r43.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L7840                  L8296                
L7840:
        join (8|M0)                          L8080                                
L7856:
        mul (8|M0)               acc0.0<1>:f   r76.0<1;1,0>:f    4097.0:f              
        shl (8|M0)               r7.0<1>:d     r94.0<1;1,0>:d    23:w               {Compacted,F@3}
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -r76.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc2.0<1>:d   r7.0<1;1,0>:d     1602224128:d               {I@1}
        add (8|M0)               r10.0<1>:f    r78.0<1;1,0>:f    -r76.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        and (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   2139095040:d              
        add (8|M0)               acc1.0<1>:f   r97.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r76.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mul (8|M0)               r9.0<1>:f     r43.0<1;1,0>:f    5.421011e-20:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     acc2.0<1;1,0>:f  {F@2}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r43.0<1>:f    acc0.0<1;1,0>:f   0.0:f               {Compacted}
        goto (8|M0)                          L8080                  L8296                
L8080:
        join (8|M0)                          L8144                                
L8096:
        shl (8|M0)               r8.0<1>:d     r80.0<1;1,0>:d    23:w               {Compacted}
        bfn.0xEA (8|M0)          r8.0<1>:ud    r8.0<1;0>:ud      r76.0<1;0>:ud     r25.1<0>:ud      {I@1} // s0|s1&s2
        mul (8|M0)               r43.0<1>:f    r43.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,A@1}
        goto (8|M0)                          L8144                  L8296                
L8144:
        join (8|M0)                          L8296                                
// A special result: per-lane load from const_base + 0x968 + 4 * (a selector bit) into r12.
L8160:
        shl (8|M0)               r2.0<1>:d     r77.0<1;1,0>:d    2:w               {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r24.3<0;1,0>:ud   0x968:ud              {AccWrEn}
        and (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r3.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
(W)     add (1|M0)               r3.1<1>:ud    r7.0<0;1,0>:ud    r24.2<0;1,0>:ud  {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r3.1<0;1,0>:ud   {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// send: load it into r12; frequency = r12.
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04180580           {A@1,$6} // wr:2+0, rd:1; load.ugm.d32.a64.ca.ca
        mov (8|M0)               r43.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$6.dst}
L8296:
        join (8|M0)                          L15224                                
// Loop setup: start = position - 3; the pooled row (start / 4 * 128 + i); the four raw key addresses of the
// block (k when the position is in this run, keys before it); the q row base; i * 4, partner * 4; the sincos
// constants in r4, r29.5, r29.7, r42.2, r42.4-7, r44, r45.0, r45.5-7 and r46.0-2.
L8312:
(W)     add3 (1|M0)              r45.4<1>:d    r24.0<0;0>:d      r24.6<0;0>:d      -3:w              
(W)     add3 (1|M0)              r6.2<1>:d     r29.0<0;0>:d      -r24.0<0;0>:d     -3:w              
(W)     shl (1|M0)               r2.0<1>:d     r45.4<0;1,0>:d    5:w               {Compacted,I@2}
(W)     shl (1|M0)               r9.0<1>:d     r6.2<0;1,0>:d     7:w               {Compacted,I@2}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     -128:w               {Compacted,I@2}
(W)     add3 (1|M0)              r6.3<1>:d     r29.0<0;0>:d      -r24.0<0;0>:d     -2:w              
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M0)               r10.0<1>:d    r3.0<0;1,0>:d     r41.0<1;1,0>:d   {Compacted,I@2}
(W)     shl (1|M0)               r14.0<1>:d    r45.4<0;1,0>:d    7:w               {Compacted,$5.src}
        shl (8|M0)               r7.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,I@2}
        add (8|M0)               r13.0<1>:d    r9.0<0;1,0>:d     r41.0<1;1,0>:d   {Compacted}
        addc (8|M0)              r8.0<1>:ud    r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r6.2<1>:d     r24.0<0;0>:d      r24.6<0;0>:d      -2:w              
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        add (8|M0)               r16.0<1>:d    r14.0<0;1,0>:d    r41.0<1;1,0>:d   {Compacted}
(W)     shl (1|M0)               r9.0<1>:d     r6.3<0;1,0>:d     7:w               {Compacted}
        shl (8|M0)               r11.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@6}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
(W)     add3 (1|M0)              r6.4<1>:d     r29.0<0;0>:d      -r24.0<0;0>:d     -1:w              
(W)     shl (1|M0)               r15.0<1>:d    r6.2<0;1,0>:d     7:w               {Compacted,I@7}
        shl (8|M0)               r7.0<1>:d     r16.0<1;1,0>:d    2:w               {Compacted,I@6}
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$5.dst}
        addc (8|M0)              r2.0<1>:ud    r11.0<1;1,0>:ud   r42.3<0;1,0>:ud  {AccWrEn,Compacted,I@6}
        add3 (8|M0)              r30.1<2>:ud   r12.0<1;0>:ud     r10.0<1;0>:ud     r4.7<0>:ud       {I@6}
        add (8|M0)               r12.0<1>:d    r9.0<0;1,0>:d     r41.0<1;1,0>:d   {Compacted}
(W)     add3 (1|M0)              r6.3<1>:d     r24.0<0;0>:d      r24.6<0;0>:d      -1:w              
        shr (8|M0)               r16.0<1>:ud   r16.0<1;1,0>:ud   30:w              
        add (8|M0)               r17.0<1>:d    r15.0<0;1,0>:d    r41.0<1;1,0>:d   {Compacted,I@7}
        add3 (8|M0)              r3.0<1>:ud    acc0.0<1;0>:ud    r13.0<1;0>:ud     r42.2<0>:ud      {I@7}
(W)     shl (1|M0)               r9.0<1>:d     r6.4<0;1,0>:d     7:w               {Compacted}
        shl (8|M0)               r11.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@6}
        addc (8|M0)              r10.0<1>:ud   r7.0<1;1,0>:ud    r29.7<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r30.0<2>:d    r8.0<1;1,0>:d                   
(W)     shl (1|M0)               r19.0<1>:d    r6.3<0;1,0>:d     7:w               {Compacted,I@7}
        shr (8|M0)               r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        add (8|M0)               r20.0<1>:d    r9.0<0;1,0>:d     r41.0<1;1,0>:d   {Compacted,I@6}
        shl (8|M0)               r7.0<1>:d     r17.0<1;1,0>:d    2:w               {Compacted}
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r16.0<1;0>:ud     r29.6<0>:ud     
        addc (8|M0)              r13.0<1>:ud   r11.0<1;1,0>:ud   r42.3<0;1,0>:ud  {AccWrEn,Compacted,I@7}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r45.4<0;1,0>:ud   r24.0<0;1,0>:ud 
        add (8|M0)               r21.0<1>:d    r19.0<0;1,0>:d    r41.0<1;1,0>:d   {Compacted,I@7}
        shr (8|M0)               acc2.0<1>:ud  r17.0<1;1,0>:ud   30:w              
        shl (8|M0)               r11.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted,I@7}
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r12.0<1;0>:ud     r42.2<0>:ud     
        addc (8|M0)              r16.0<1>:ud   r7.0<1;1,0>:ud    r29.7<0;1,0>:ud  {AccWrEn,Compacted,I@7}
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   30:w              
        shl (8|M0)               r7.0<1>:d     r21.0<1;1,0>:d    2:w               {Compacted,I@6}
        add3 (8|M0)              r18.0<1>:ud   acc0.0<1;0>:ud    acc2.0<1;0>:ud    r29.6<0>:ud     
        addc (8|M0)              r12.0<1>:ud   r11.0<1;1,0>:ud   r42.3<0;1,0>:ud  {AccWrEn,Compacted,I@6}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r6.2<0;1,0>:ud    r24.0<0;1,0>:ud 
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r6.3<0;1,0>:ud    r24.0<0;1,0>:ud 
(f1.1)  sel (8|M0)               r38.0<2>:d    r10.0<1;1,0>:d    r2.0<1;1,0>:d   
        shr (8|M0)               acc2.0<1>:ud  r21.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r15.0<1>:ud   acc0.0<1;0>:ud    r20.0<1;0>:ud     r42.2<0>:ud      {I@7}
(f1.1)  sel (8|M0)               r38.1<2>:d    r8.0<1;1,0>:d     r3.0<1;1,0>:d   
        addc (8|M0)              r17.0<1>:ud   r7.0<1;1,0>:ud    r29.7<0;1,0>:ud  {AccWrEn,Compacted,I@7}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r29.0<0;1,0>:ud   r24.0<0;1,0>:ud 
        mov (8|M0)               r2.0<1>:d     r1.0<1;1,0>:uw                  
        add3 (8|M0)              r22.0<1>:ud   acc0.0<1;0>:ud    acc2.0<1;0>:ud    r29.6<0>:ud     
(W)     shl (1|M0)               r45.3<1>:d    r24.6<0;1,0>:d    9:w              
(W)     shl (1|M0)               r46.3<1>:d    r40.8<0;1,0>:ub   2:w              
(W)     mov (1|M0)               r45.2<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r45.1<1>:f    r4.1<0;1,0>:f                    {Compacted}
        shl (8|M0)               r89.0<1>:d    r41.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r88.0<1>:d    r104.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               r45.0<1>:f    0x3E2AAAAB:f                              
(W)     mov (1|M0)               r29.5<1>:f    0.5:f                               {Compacted}
(W)     mov (1|M0)               r44.7<1>:f    8.333332e-03:f                              
(W)     mov (1|M0)               r44.6<1>:f    0xB95009D4:f                              
(W)     mov (1|M0)               r44.5<1>:f    2.725e-06:f                              
(W)     mov (1|M0)               r44.4<1>:f    1.589691e-10:f                              
(W)     mov (1|M0)               r44.3<1>:f    -2.505076e-08:f                              
(W)     mov (1|M0)               r46.2<1>:f    0x27C234C4:f                              
(W)     mov (1|M0)               r44.2<1>:f    0x33A22168:f                              
(W)     mov (1|M0)               r46.1<1>:f    0x3F22F983:f                              
(W)     mov (1|M0)               r44.1<1>:f    0x3D2AAAAB:f                              
(W)     mov (1|M0)               r44.0<1>:f    0xBAB60B60:f                              
(W)     mov (1|M0)               r4.5<1>:f     0xAD47D74E:f                              
(W)     mov (1|M0)               r4.4<1>:f     0x310F74F6:f                              
(W)     mov (1|M0)               r46.0<1>:f    0x800000:f                               {Compacted}
(W)     mov (1|M0)               r4.3<1>:f     -1.666666e-01:f                              
(W)     mov (1|M0)               r4.2<1>:f     0x3C08876A:f                              
(W)     mov (1|M0)               r42.7<1>:f    -5.126688e-12:f                              
(W)     mov (1|M0)               r42.6<1>:f    0xB4222000:f                              
(W)     mov (1|M0)               r42.5<1>:f    -9.675026e-04:f                              
(W)     mov (1|M0)               r42.4<1>:f    -3.140625e+00:f                              
(W)     mov (1|M0)               r45.7<1>:f    0.5:f                               {Compacted}
(W)     mov (1|M0)               r45.6<1>:f    0x3EA2F983:f                              
(W)     mov (1|M0)               r45.5<1>:f    0x4B400000:f                               {Compacted}
(W)     mov (1|M0)               r4.6<1>:f     0xB492923A:f                              
(W)     mov (1|M0)               r4.7<1>:f     2.48006e-05:f                              
(f1.0)  sel (8|M0)               r36.0<2>:d    r16.0<1;1,0>:d    r13.0<1;1,0>:d  
(W)     mov (1|M0)               r42.2<1>:f    0x3FC90FDA:f                              
(W)     mov (1|M0)               r29.7<1>:d    31:w                              
(f0.1)  sel (8|M0)               r34.0<2>:d    r17.0<1;1,0>:d    r12.0<1;1,0>:d   {I@7}
        shl (8|M0)               r91.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@7}
        shr (8|M0)               r90.0<1>:ud   r2.0<1;1,0>:ud    30:w              
(f1.1)  sel (8|M0)               r32.0<2>:d    r100.0<1;1,0>:d   r102.0<1;1,0>:d 
(W)     mov (1|M0)               r4.0<1>:f     0xB94FB7FF:f                               {I@7}
(W)     mov (1|M0)               r4.1<1>:f     0x362EDEF8:f                              
(f1.0)  sel (8|M0)               r36.1<2>:d    r18.0<1;1,0>:d    r14.0<1;1,0>:d  
(f0.1)  sel (8|M0)               r34.1<2>:d    r22.0<1;1,0>:d    r15.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r32.1<2>:d    r99.0<1;1,0>:d    r101.0<1;1,0>:d 
// Row loop r = from .. rows - 1 (uniform): buffer = r & 1; rows r < 4 are query heads, r = 4 the pooled key.
L9656:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r29.1<0;1,0>:ud   0x4:uw             
(W)     and (1|M0)               r29.6<1>:d    r29.1<0;1,0>:d    1:w              
(f0.1)  goto (8|M0)                          L9832                  L9832                
// Pooled key: the mean of the block's four raw keys, summed in order, then * 0.25.
L9704:
        sync.nop                             null                             {Compacted,$7.src}
// send x4: load the four raw keys (dimension i) into r2, r3, r7, r8.
        send.ugm (8|M0)          r2       r38     null:0  0x0            0x04100580           {A@7,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r3       r36     null:0  0x0            0x04100580           {A@6,$12} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r7       r34     null:0  0x0            0x04100580           {A@5,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r8       r32     null:0  0x0            0x04100580           {A@4,$14} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:f     0.0:f               {Compacted,$11.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$12.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$13.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$14.dst}
        mul (8|M0)               r65.0<1>:f    acc0.0<1;1,0>:f   0.25:f               {Compacted}
        goto (8|M0)                          L9832                  L9984                
L9832:
        join (8|M0)                          L9984                                
// Query head r: v = q[(t * 4 + r) * 128 + i].
L9848:
        sync.nop                             null                             {Compacted,$7.src}
(W)     shl (1|M0)               r2.0<1>:d     r29.1<0;1,0>:d    7:w               {Compacted,F@5}
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     r45.3<0;1,0>:d   {Compacted,A@1}
        add (8|M0)               r8.0<1>:d     r3.0<0;1,0>:d     r41.0<1;1,0>:d   {Compacted,A@1}
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    r45.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($8,$10)                
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r45.1<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r9.0<1;1,0>:d                   
// send: load q[(t * 4 + r) * 128 + i] into r65.
        send.ugm (8|M0)          r65      r10     null:0  0x0            0x04100580           {A@1,$15} // wr:2+0, rd:1; load.ugm.d32.a64
L9984:
        join (8|M0)                          L15224                                
// RMS norm: v * v summed over the 8 lanes; lane 0 stores it to partial[buffer][subgroup].
L10000:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$7.src}
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               r2.0<1>:f     r65.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,I@1}
        mov (8|M0)               r8.0<1>:w     0x76543210:v                              
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r8.0<1;1,0>:w     0:w               {I@2}
// A second copy, in r51, is added: r3 shares r2's bank. The first stays, as the barrier message below sends r3.
(W)     mov (4|M0)               r51.0<1>:ud   r2.4<1;1,0>:ud
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r51.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r6.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r6.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@1}
(~f1.0) goto (8|M0)                          L10192                  L10192                
L10160:
(W)     shl (1|M0)               r2.0<1>:d     r29.6<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r46.3<0;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@1}
// send: SLM store of partial[buffer][subgroup] (buffer * 64 + subgroup * 4).
(W)     send.slm (1|M0)          null     r3      r6:1    0x0            0x02008504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32x1t.a32
L10192:
        join (8|M0)                          L15224                                
L10208:
// send: SLM fence, then the workgroup barrier (signal, wait).
(W)     send.slm (1|M0)          r2       r40     null:0  0x0            0x0210001F           {$1} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$0.src}
(W)     mov (2|M0)               r3.10<1>:ub   r40.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$1.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$2} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// The weight row: q_norm for a head, k_norm for the pooled key.
(W&f0.1) sel (1|M0)              r6.3<1>:d     r5.0<0;1,0>:d     r5.2<0;1,0>:d   
(W&f0.1) sel (1|M0)              r8.4<1>:d     r5.1<0;1,0>:d     r5.3<0;1,0>:d   
        addc (8|M0)              r9.0<1>:ud    r91.0<1;1,0>:ud   r6.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     shl (1|M0)               r6.2<1>:d     r29.6<0;1,0>:d    6:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$10.src}
(W)     mov (1|M0)               r7.0<1>:ud    r6.2<0;1,0>:ud                   {I@2}
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r90.0<1;0>:ud     r8.4<0>:ud       {I@2}
        mov (8|M0)               r12.0<2>:d    r9.0<1;1,0>:d                   
// send: SLM block load of partial[buffer][0..3] (d32x4t) into r8.
(W)     send.slm (1|M0)          r8       r7      null:0  0x0            0x0210B500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32x4t.a32
        sync.nop                             null                             {Compacted,$2.src}
// send: load the weight q_norm[i] or k_norm[i] into r3.
        send.ugm (8|M0)          r3       r12     null:0  0x0            0x04100580           {A@1,$4} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     add (1|M0)               r11.0<1>:d    r6.2<0;1,0>:d     16:w               {Compacted,$8.src}
(W)     add (1|M0)               r7.0<1>:d     r6.2<0;1,0>:d     32:w               {Compacted,$3.src}
// send x3: SLM block loads of partial[buffer][4..7], [8..11] and [12..15] into r14, r16 and r12.
(W)     send.slm (1|M0)          r14      r11     null:0  0x0            0x0210B500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     send.slm (1|M0)          r16      r7      null:0  0x0            0x0210B500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32x4t.a32
(W)     add (1|M0)               r17.0<1>:d    r6.2<0;1,0>:d     48:w               {Compacted}
// total = the 16 partials in order; x = v * rsqrt(total / 128 + epsilon) * weight (r62).
(W)     add (1|M0)               r2.0<1>:f     r8.0<0;1,0>:f     0.0:f               {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.slm (1|M0)          r12      r17     null:0  0x0            0x0210B500           {$11} // wr:1+0, rd:1; load.slm.d32x4t.a32
        sync.nop                             null                             {Compacted,$5.src}
(W)     add (1|M0)               r11.1<1>:f    r2.0<0;1,0>:f     r8.1<0;1,0>:f    {F@1}
(W)     shl (1|M0)               r42.3<1>:d    r29.6<0;1,0>:d    9:w              
        sync.nop                             null                             {Compacted,$5.dst}
(W)     add (1|M0)               r14.4<1>:f    r11.1<0;1,0>:f    r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r52.0<1>:f    r14.4<0;1,0>:f    r8.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.3<1>:f     r52.0<0;1,0>:f    r14.0<0;1,0>:f   {Compacted,F@1}
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (1|M0)               r7.1<1>:f     r6.3<0;1,0>:f     r14.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r10.0<1>:f    r7.1<0;1,0>:f     r14.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r9.0<1>:f     r10.0<0;1,0>:f    r14.3<0;1,0>:f   {Compacted,F@1}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     add (1|M0)               r16.4<1>:f    r9.0<0;1,0>:f     r16.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r16.4<0;1,0>:f    r16.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r11.0<1>:f    r2.0<0;1,0>:f     r16.2<0;1,0>:f   {Compacted,F@1}
        add3 (8|M0)              r2.0<1>:d     r42.3<0;0>:d      r89.0<1;0>:d      128:w               {A@1}
(W)     add (1|M0)               r8.0<1>:f     r11.0<0;1,0>:f    r16.3<0;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     add (1|M0)               r12.4<1>:f    r8.0<0;1,0>:f     r12.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r52.0<1>:f    r12.4<0;1,0>:f    r12.1<0;1,0>:f   {F@1}
(W)     add (1|M0)               r15.0<1>:f    r52.0<0;1,0>:f    r12.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r18.0<1>:f    r15.0<0;1,0>:f    r12.3<0;1,0>:f   {Compacted,F@1}
(W)     mul (1|M0)               r7.0<1>:f     r18.0<0;1,0>:f    0.0078125:f               {Compacted,F@1}
(W)     add (1|M0)               r10.0<1>:f    r7.0<0;1,0>:f     r42.0<0;1,0>:f   {Compacted,F@1}
(W)     math.rsqt (1|M0)         r9.0<1>:f     r10.0<0;1,0>:f                   {@1,$12}
        mul (8|M0)               acc0.0<1>:f   r65.0<1;1,0>:f    r9.0<0;1,0>:f    {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$9.src}
        mul (8|M0)               r62.0<1>:f    acc0.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$4.dst}
// send: SLM store of normed[buffer][i] (0x80 + buffer * 512 + i * 4).
        send.slm (8|M0)          null     r2      r62:1   0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
// send: SLM fence, then the workgroup barrier: normed is complete. The rows alternate the buffers, so the loop
// needs no barrier at its end (a row writes the buffer the row two before read).
(W)     send.slm (1|M0)          r8       r40     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r11.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r11.10<1>:ub  r40.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r8.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r11     null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               f1.1<1>:uw    r29.4<0;1,0>:uw                 
// Lanes i >= rope keep x (L14960).
(~f1.1) goto (8|M0)                          L14960                  L14960                
// angle = frequency * (head ? position : start). |angle| > 10000 takes the Payne-Hanek reduction (L11416).
L10984:
(W&f0.1) sel (1|M0)              r2.0<1>:d     r29.0<0;1,0>:d    r45.4<0;1,0>:d   {$7.src}
(W)     mov (1|M0)               r3.0<1>:f     r2.0<0;1,0>:ud                   {Compacted,I@1}
        mul (8|M0)               r58.0<1>:f    r43.0<1;1,0>:f    r3.0<0;1,0>:f    {Compacted,F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:f     (abs)r58.0<1;1,0>:f  10000.0:f            {F@1}
        mov (8|M0)               r66.0<1>:f    (abs)r58.0<1;1,0>:f              {Compacted}
(f1.1)  goto (8|M0)                          L11416                  L11416                
// |angle| <= 10000: Cody-Waite reduction by pi/2 (the 1.5 * 2^23 rounding trick, pi/2 in three parts), then
// the sin and cos polynomials with the quadrant's signs into r70 and r69.
L11056:
        mad (8|M0)               r2.0<1>:f     r45.5<0;0>:f      (abs)r58.0<1;0>:f  r45.6<0>:f     
        add (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:f     0xCB400000:f               {Compacted,F@1}
        shl (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     31:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   (abs)r58.0<1;0>:f  acc0.0<1;0>:f    r42.4<0>:f      
        mad (8|M0)               r12.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r42.5<0>:f      
        bfn.0xEA (8|M0)          r2.0<1>:ud    r45.7<0;0>:ud     r12.0<1;0>:ud     r29.4<0>:ud      {F@1} // s0|s1&s2
        mad (8|M0)               acc1.0<1>:f   r12.0<1;0>:f      acc0.0<1;0>:f     r42.6<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,I@1}
        mad (8|M0)               r7.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r42.7<0>:f      
        mad (8|M0)               acc0.0<1>:f   (abs)r58.0<1;0>:f  acc2.0<1;0>:f    r42.4<0>:f      
        mul (8|M0)               r13.0<1>:f    r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r42.5<0>:f      
        mad (8|M0)               acc1.0<1>:f   r4.0<0;0>:f       r13.0<1;0>:f      r4.1<0>:f        {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r42.6<0>:f      
        mad (8|M0)               acc1.0<1>:f   r4.2<0;0>:f       acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r42.7<0>:f      
        mad (8|M0)               acc0.0<1>:f   r4.3<0;0>:f       acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        mul (8|M0)               r21.0<1>:f    r20.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,F@2}
        xor (8|M0)               r10.0<1>:d    r8.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted}
        mad (8|M0)               acc1.0<1>:f   r4.0<0;0>:f       r21.0<1;0>:f      r4.1<0>:f        {Compacted,F@1}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   r4.2<0;0>:f       acc1.0<1;0>:f     r21.0<1>:f       {Compacted}
        bfn.0x78 (8|M0)          acc2.0<1>:ud  r12.0<1;0>:ud     r29.4<0;0>:ud     r20.0<1>:ud      // (~s0|~s1)^~s2
        mad (8|M0)               r16.0<1>:f    r10.0<1;0>:f      acc0.0<1;0>:f     r10.0<1>:f       {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   r4.3<0;0>:f       acc1.0<1;0>:f     r21.0<1>:f       {Compacted}
        bfn.0x96 (8|M0)          r7.0<1>:ud    acc2.0<1;0>:ud    r8.0<1;0>:ud      r29.4<0>:ud      // s0^s1^s2
        mul (8|M0)               acc0.0<1>:f   r21.0<1;1,0>:f    acc0.0<1;1,0>:f 
        bfn.0x78 (8|M0)          r70.0<1>:ud   r58.0<1;0>:ud     r29.4<0;0>:ud     r16.0<1>:ud      {F@3} // (~s0|~s1)^~s2
        mad (8|M0)               r69.0<1>:f    r7.0<1;0>:f       acc0.0<1;0>:f     r7.0<1>:f        {Compacted,I@2}
        goto (8|M0)                          L11416                  L14872                
// Payne-Hanek: the bits of 2/pi held in registers, a multi-word product for the reduced angle and quadrant,
// then the same polynomials; an infinite or NaN angle gives NaN (L14832).
L11416:
        join (8|M0)                          L14872                                
L11432:
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r66.0<1;0>:ud     r29.3<0;0>:ud     r46.0<0>:ud      // s0&s1|s2
        shr (8|M0)               r8.0<1>:ud    r66.0<1;1,0>:ud   23:w              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x63AB:uw              {A@1}
        mach (8|M0)              r3.0<1>:d     r2.0<1;1,0>:d     -28220501:d              
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x63AB:uw             
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:ud    0xFE5163AB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x9041:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     1011060801:d              
(W)     mov (1|M0)               r6.4<1>:hf    -qnan(0x1E0):hf                             
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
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
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     -181084736:d              
        add (8|M0)               r16.0<1>:d    -r8.0<1;1,0>:d    24:w               {Compacted}
        addc (8|M0)              r19.0<1>:ud   r18.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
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
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     1313084713:d              
        addc (8|M0)              r23.0<1>:ud   r17.0<1;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r17.0<1>:d    r8.0<1;1,0>:d     -120:w               {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x1529:uw             
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:ud    0x4E441529:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     0x836E:uw             
        add (8|M0)               r18.0<1>:d    r9.0<1;1,0>:d     r24.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:d     -1560706194:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0x1F:uw             
        addc (8|M0)              r25.0<1>:ud   r18.0<1;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        and (8|M0)               r20.0<1>:d    r17.0<1;1,0>:d    31:w               {Compacted}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    0x836E:uw             
        mach (8|M0)              r13.0<1>:d    r2.0<1;1,0>:ud    0xA2F9836E:ud              {AccWrEn}
(f1.1)  sel (8|M0)               acc2.0<1>:d   r6.4<0;1,0>:w     0:w               {F@1}
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    r26.0<1;1,0>:d   {Compacted,I@2}
        add3 (8|M0)              r13.0<1>:d    acc2.0<1;0>:d     r8.0<1;0>:d       -120:w              
(f1.1)  sel (8|M0)               r27.0<1>:d    r19.0<1;1,0>:d    r21.0<1;1,0>:d  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r13.0<1;1,0>:ud   0x1F:uw              {I@2}
(f1.1)  sel (8|M0)               r28.0<1>:d    r15.0<1;1,0>:d    r19.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r18.0<1>:d    r3.0<1;1,0>:d     r10.0<1;1,0>:d  
(f1.1)  sel (8|M0)               r7.0<1>:d     r23.0<1;1,0>:d    r25.0<1;1,0>:d  
(f1.0)  sel (8|M0)               r19.0<1>:d    r6.4<0;1,0>:w     0:w              
(f1.1)  sel (8|M0)               r9.0<1>:d     r21.0<1;1,0>:d    r23.0<1;1,0>:d  
        add3 (8|M0)              r3.0<1>:d     r19.0<1;0>:d      acc2.0<1;0>:d     r17.0<1>:d       {I@2}
(f1.1)  sel (8|M0)               acc2.0<1>:d   r10.0<1;1,0>:d    r15.0<1;1,0>:d  
(f1.1)  mov (8|M0)               r14.0<1>:f    r25.0<1;1,0>:f                  
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r3.0<1;1,0>:ud    0x1F:uw              {A@1}
(f1.0)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(~f1.0) mov (8|M0)               r18.0<1>:d    acc2.0<1;1,0>:d                 
(f1.0)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                   
(f1.1)  sel (8|M0)               r10.0<1>:d    r6.4<0;1,0>:w     0:w              
(f1.0)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
        add3 (8|M0)              r10.0<1>:d    r10.0<1;0>:d      r19.0<1;0>:d      r13.0<1>:d       {I@1}
(f1.0)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
(f1.0)  mov (8|M0)               r28.0<1>:d    acc2.0<1;1,0>:d                  {F@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x1F:uw              {I@2}
(f1.1)  mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f                   
(f1.1)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                   
(f1.1)  mov (8|M0)               r9.0<1>:f     r27.0<1;1,0>:f                  
(f1.0)  sel (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     r14.0<1;1,0>:d   {F@2}
(f1.0)  sel (8|M0)               r15.0<1>:d    r6.4<0;1,0>:w     0:w              
(f1.0)  sel (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r7.0<1;1,0>:d    {F@1}
(~f1.1) mov (8|M0)               r18.0<1>:f    r28.0<1;1,0>:f                   {I@5}
(f1.1)  mov (8|M0)               r27.0<1>:f    r28.0<1;1,0>:f                  
        shl (8|M0)               r21.0<1>:d    r11.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r22.0<1>:ud   r12.0<1;1,0>:ud   r16.0<1;1,0>:d   {I@2}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r15.0<1;1,0>:d    -r10.0<1;1,0>:d  {F@1}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
(f1.0)  sel (8|M0)               r2.0<1>:d     r27.0<1;1,0>:d    r9.0<1;1,0>:d   
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
(f1.1)  sel (8|M0)               r7.0<1>:d     r11.0<1;1,0>:d    r21.0<1;1,0>:d   {I@3}
(f1.0)  sel (8|M0)               r3.0<1>:d     r18.0<1;1,0>:d    r27.0<1;1,0>:d  
        shr (8|M0)               r14.0<1>:ud   r2.0<1;1,0>:ud    r16.0<1;1,0>:d   {I@4}
        shr (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:ud    29:w               {I@3}
        shr (8|M0)               r16.0<1>:ud   r3.0<1;1,0>:ud    r16.0<1;1,0>:d   {I@3}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@3}
        and (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted,I@3}
(f1.1)  mov (8|M0)               r13.0<1>:f    r12.0<1;1,0>:f                   {I@2}
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r24.0<1>:d    -r3.0<1;1,0>:d                   {I@2}
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   30:w               {F@1}
        shl (8|M0)               r20.0<1>:d    r2.0<1;1,0>:d     r20.0<1;1,0>:d   {Compacted}
        bfn.0x1E (8|M0)          r14.0<1>:ud   r9.0<1;0>:ud      acc2.0<1;0>:ud    r24.0<1>:ud      {I@3} // (s0|s1)^s2
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
(f1.1)  mov (8|M0)               r20.0<1>:f    r2.0<1;1,0>:f                    {I@1}
        lzd (8|M0)               r2.0<1>:ud    r14.0<1;1,0>:ud                  {F@1}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r20.0<1;1,0>:ud   30:w              
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        bfn.0x78 (8|M0)          r15.0<1>:ud   r2.0<1;0>:ud      r29.7<0;0>:ud     r29.7<0>:ud      // (~s0|~s1)^~s2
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
(W)     mov (1|M0)               r17.0<1>:f    0.5:f                               {Compacted}
        lzd (8|M0)               r16.0<1>:ud   r14.0<1;1,0>:ud                  {I@1}
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    -r9.0<1;1,0>:d   {Compacted}
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    1:w               {Compacted,I@2}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r16.0<1;0>:ud     r29.7<0;0>:ud     r29.7<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   31:w              
        shr (8|M0)               r11.0<1>:ud   r8.0<1;1,0>:ud    r11.0<1;1,0>:d   {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    acc2.0<1;1,0>:d 
        add3 (8|M0)              acc2.0<1>:d   r2.0<1;0>:d       r16.0<1;0>:d      1:w              
        add3 (8|M0)              r21.0<1>:d    r13.0<1;0>:d      r10.0<1;0>:d      r17.0<0>:d       {F@1}
        or (8|M0)                r14.0<1>:d    r14.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r9.0<1>:f     -4.056482e+31:f                               {Compacted}
        shl (8|M0)               r19.0<1>:d    acc2.0<1;1,0>:d   23:w              
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    0x3FC90FDA:f               {A@1}
        shr (8|M0)               r14.0<1>:ud   r14.0<1;1,0>:ud   9:w              
(W)     mov (1|M0)               r13.0<1>:f    1.0:f                               {Compacted}
        mad (8|M0)               acc3.0<1>:f   -acc2.0<1;0>:f    r21.0<1;0>:f      r42.2<0>:f      
        add3 (8|M0)              r14.0<1>:d    r14.0<1;0>:d      -r19.0<1;0>:d     r9.0<0>:d        {A@1}
        shr (8|M0)               r2.0<1>:ud    r7.0<1;1,0>:ud    30:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r44.2<0>:f       {Compacted}
        add3 (8|M0)              r17.0<1>:d    r14.0<1;0>:d      r10.0<1;0>:d      r13.0<0>:d       {A@2}
        add (8|M0)               r60.0<1>:d    r3.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r42.2<0>:f       {Compacted,I@2}
        and (8|M0)    (eq)f1.0   null<1>:d     r60.0<1;1,0>:d    1:w               {I@1}
        add (8|M0)               r56.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f
        add (8|M0)               acc2.0<1>:f   r56.0<1;1,0>:f    -acc2.0<1;1,0>:f {F@1}
        mul (8|M0)               r54.0<1>:f    r56.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted}
        add (8|M0)               r59.0<1>:f    acc3.0<1;1,0>:f   -acc2.0<1;1,0>:f
(f1.0)  goto (8|M0)                          L13760                  L13760                
L13504:
        mad (8|M0)               acc0.0<1>:f   r4.4<0;0>:f       r54.0<1;0>:f      r4.5<0>:f        {F@2}
        mov (8|M0)               r3.0<1>:f     (abs)r56.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.6<0;0>:f       acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r4.7<0;0>:f       acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    0x3F480000:ud             
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@2}
        mad (8|M0)               acc0.0<1>:f   r44.0<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        add (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r44.1<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r59.0<1;1,0>:f    -r56.0<1;1,0>:f  {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                              {F@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r54.0<1;0>:f      r29.5<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r68.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        goto (8|M0)                          L13760                  L13896                
L13760:
        join (8|M0)                          L13896                                
L13776:
        mad (8|M0)               acc0.0<1>:f   r44.3<0;0>:f      r54.0<1;0>:f      r44.4<0>:f      
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r44.5<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r44.6<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r44.7<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r29.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r59.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r45.0<0>:f      
        add (8|M0)               r68.0<1>:f    r56.0<1;1,0>:f    -acc0.0<1;1,0>:f
L13896:
        join (8|M0)                          L14872                                
L13912:
        shl (8|M0)               r8.0<1>:d     r60.0<1;1,0>:d    30:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r66.0<1;1,0>:ud   0x7F7FFFFF:ud             
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r58.0<1;1,0>:f  2.0:f           
        bfn.0x78 (8|M0)          acc0.0<1>:ud  r8.0<1;0>:ud      r29.4<0;0>:ud     r58.0<1>:ud      {A@2} // (~s0|~s1)^~s2
        bfn.0x96 (8|M0)          r2.0<1>:ud    acc0.0<1;0>:ud    r68.0<1;0>:ud     r66.0<1>:ud      // s0^s1^s2
(~f1.0) sel (8|M0)               r70.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
(~f1.1) goto (8|M0)                          L14368                  L14368                
L14016:
        mad (8|M0)               acc0.0<1>:f   r29.5<0;0>:f      (abs)r58.0<1;0>:f  r46.1<0>:f     
        rndz (8|M0)              r8.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     0x3FC90FDA:f               {F@1}
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     0x33A22168:f              
        add (8|M0)               acc2.0<1>:f   (abs)r58.0<1;1,0>:f  -acc0.0<1;1,0>:f
        mad (8|M0)               r7.0<1>:f     -acc0.0<1;0>:f    r8.0<1;0>:f       r42.2<0>:f      
        add (8|M0)               acc3.0<1>:f   (abs)r58.0<1;1,0>:f  -acc2.0<1;1,0>:f
        mad (8|M0)               r11.0<1>:f    -acc1.0<1;0>:f    r8.0<1;0>:f       r44.2<0>:f      
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   -acc0.0<1;1,0>:f
        mul (8|M0)               acc3.0<1>:f   r8.0<1;1,0>:f     0x27C234C4:f              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -r7.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               r13.0<1>:f    -acc3.0<1;0>:f    r8.0<1;0>:f       r46.2<0>:f      
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mov (8|M0)               r60.0<1>:d    r8.0<1;1,0>:f                    {Compacted}
        add (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        mov (8|M0)               r59.0<1>:f    -r13.0<1;1,0>:f                  {Compacted,F@3}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -r11.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   -acc3.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc3.0<1;1,0>:f
        add (8|M0)               r56.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f
        mul (8|M0)               r54.0<1>:f    r56.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted,F@1}
L14368:
        join (8|M0)                          L14872                                
L14384:
        and (8|M0)    (eq)f1.1   null<1>:d     r60.0<1;1,0>:d    1:w               {I@2}
(f1.1)  goto (8|M0)                          L14560                  L14560                
L14416:
        mad (8|M0)               acc0.0<1>:f   r44.3<0;0>:f      r54.0<1;0>:f      r44.4<0>:f       {F@1}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r44.5<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r44.6<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r44.7<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    -acc1.0<1;1,0>:f {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r29.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r59.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r45.0<0>:f      
        add (8|M0)               acc0.0<1>:f   r56.0<1;1,0>:f    -acc0.0<1;1,0>:f
        mov (8|M0)               r67.0<1>:f    -acc0.0<1;1,0>:f                 {Compacted}
        goto (8|M0)                          L14560                  L14816                
L14560:
        join (8|M0)                          L14816                                
L14576:
        mov (8|M0)               r3.0<1>:f     (abs)r56.0<1;1,0>:f              {Compacted}
        mad (8|M0)               acc0.0<1>:f   r4.4<0;0>:f       r54.0<1;0>:f      r4.5<0>:f       
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     -1050253722:d               {F@2}
        mad (8|M0)               acc0.0<1>:f   r4.6<0;0>:f       acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0xAE6667:ud              {I@1}
        add (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     -16777216:d              
        mad (8|M0)               acc0.0<1>:f   r4.7<0;0>:f       acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r59.0<1;1,0>:f    -r56.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc0.0<1>:f   r44.0<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
(f1.1)  sel (8|M0)               r17.0<1>:f    r7.0<1;1,0>:f     0.0:f               {I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r3.0<1;1,0>:ud    0x3F480000:ud              {F@1}
        mad (8|M0)               acc0.0<1>:f   r44.1<0;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  mov (8|M0)               r17.0<1>:ud   0x3E900000:ud                             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   -r17.0<1;0>:f     r54.0<1;0>:f      r29.5<0>:f       {Compacted,I@1}
        add (8|M0)               acc2.0<1>:f   -r17.0<1;1,0>:f   1.0:f               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        add (8|M0)               r67.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
L14816:
        join (8|M0)                          L14872                                
L14832:
        shl (8|M0)               r8.0<1>:d     r60.0<1;1,0>:d    30:w               {Compacted}
        bfn.0x78 (8|M0)          r2.0<1>:ud    r8.0<1;0>:ud      r29.4<0;0>:ud     r67.0<1>:ud      {A@1} // (~s0|~s1)^~s2
(~f1.0) sel (8|M0)               r69.0<1>:f    r2.0<1;1,0>:f     qnan(0x0):f               {I@1}
L14872:
        join (8|M0)                          L14960                                
// result = x * cos + (i < half ? -normed[partner] : normed[partner]) * sin.
L14888:
        add3 (8|M0)              r2.0<1>:d     r42.3<0;0>:d      r88.0<1;0>:d      128:w               {F@1}
// send: SLM load of normed[buffer][partner] into r8.
        send.slm (8|M0)          r8       r2      null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
(f0.0)  mov (8|M0)               r8.0<1>:f     -r8.0<1;1,0>:f                   {$14.dst}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r70.0<1;1,0>:f   {Compacted,F@1}
        mad (8|M0)               r62.0<1>:f    acc0.0<1;0>:f     r69.0<1;0>:f      r62.0<1>:f      
L14960:
        join (8|M0)                          L15224                                
// The store: the pooled key, or the query head in place.
L14976:
(f0.1)  goto (8|M0)                          L15032                  L15032                
L14992:
        sync.nop                             null                             {Compacted,F@1}
// send: store pooled[start / 4 * 128 + i].
        send.ugm (8|M0)          null     r30     r62:1   0x0            0x04000584           {$9} // wr:2+1, rd:0; store.ugm.d32.a64
        goto (8|M0)                          L15032                  L15168                
L15032:
        join (8|M0)                          L15168                                
L15048:
(W)     shl (1|M0)               r2.0<1>:d     r29.1<0;1,0>:d    7:w               {Compacted,$7.src}
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     r45.3<0;1,0>:d   {Compacted,I@1}
        add (8|M0)               r8.0<1>:d     r3.0<0;1,0>:d     r41.0<1;1,0>:d   {Compacted,I@1}
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    r45.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r45.1<0>:ud      {I@1}
        mov (8|M0)               r10.0<2>:d    r9.0<1;1,0>:d                   
// send: store q[(t * 4 + r) * 128 + i].
        send.ugm (8|M0)          null     r10     r62:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
L15168:
        join (8|M0)                          L15224                                
// Next row while r < rows.
L15184:
(W)     add (1|M0)               r29.1<1>:d    r29.1<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r29.1<0;1,0>:ud   r5.7<0;1,0>:ud   {I@1}
(f1.1)  goto.b (8|M0)                        L15224                  L9656                
// End of thread.
L15224:
        join (8|M0)                          L15240                                
L15240:
(W)     mov (8|M0)               r127.0<1>:f   r40.0<1;1,0>:f                   {Compacted}
// send: end of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L15264:
(W)     mov (16|M0)              null<1>:ud    0x22DB3318:ud                             
(W)     mov (16|M0)              null<1>:ud    0x733160E:ud                             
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
