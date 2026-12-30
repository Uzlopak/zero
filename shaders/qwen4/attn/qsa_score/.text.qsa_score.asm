// qsa_score: QSA block scores for each token of a run (source of truth; bootstrapped from qsa_score.cl; see
// src/reference/qsa.hpp and src/layers/attn.hpp). SIMD8, workgroup of 128 (16 subgroups); grid x = groups striding
// over the blocks, z = token. For a token at position p that selects (visible = (p + 1) / 4 > blocks):
// scores[token * stride + b] = sum over the 4 heads of max(q_h . pooled_b, 0) for every b < visible. Subgroup s of
// group g takes blocks b = g * 16 + s, then + num_groups * 16. Lane l holds the float4 columns l, l + 8, l + 16,
// l + 24 of each head (q is [token][4 heads][32 float4]) and reads the same columns of the block's pooled key, so a
// key read is 128 contiguous bytes across the lanes. Stateless 64-bit addressing; no SLM.
// Registers: arguments q r1.0-1, pooled r1.2-3, scores r1.4-5, steps r1.6-7, blocks r2.0, stride r2.1,
// num_groups(0) r2.2; r107 thread payload (r107.1 group x, r107.7 group z, r107.8:ub subgroup); token r36.4;
// lane ids r36.0:w (r111 as dwords). visible r108.0, scores r108.1 (low) and r108.3 (high), b r108.2, pooled
// r108.5 (low) and r108.4 (high), b step r109 (num_groups * 16), token * stride r110; f1.1 lane == 0.
// Query float4 (h, c) for head h, column group c, i = h * 4 + c: r103 - 4 * i .. +3 (x, y, z, w), i.e. head 0 in
// r91-r106, head 1 r75-r90, head 2 r59-r74, head 3 r43-r58. Per block: keys c = 0..3 in r18, r24, r30, r36 (4 each);
// per-lane head sums part[0..3] in r12, r7, r4, r8; subgroup sums of heads 0..3 in r11.1, r11.0, r108.7, r108.6.
// Prologue: dispatch delivers argument bytes 0-31 in r1; the rest of the cross-thread payload is read below.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: cross-thread payload, argument bytes 32-63 (blocks, stride, num_groups), into r2.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r107.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r36.4<1>:d    r107.7<0;1,0>:d                  {A@1}
// The token's step entry: steps + token * 16 bytes (64-bit address in r6).
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.5<1>:d     r36.4<0;1,0>:d    2:w               {I@1}
(W)     shl (1|M0)               r2.6<1>:d     r2.5<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r3.0<1>:ud    r2.5<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r2.6<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r5.0<0;0>:ud      r3.0<0;0>:ud      r1.7<0>:ud       {I@1}
// send: load steps[token * 4] (its position) into r7.
(W)     send.ugm (1|M0)          r7       r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// visible = (position + 1) / 4; a token that sees no more than `blocks` blocks does not select: end at L3728.
(W)     add (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     1:w               {Compacted,$1.dst}
(W)     shr (1|M0)               r108.0<1>:ud  r8.0<0;1,0>:ud    2:w               {I@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r108.0<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L3728                  L3728                
// Addresses of the token's 16 query float4: q + (token * 128 + lane) * 16, then + 0x80 per column group (8
// float4), into lo/hi pairs r110/r109, r113/r112, ... r38/r37; first block b = group x * 16 + subgroup (r108.2).
L288:
(W)     mov (8|M0)               r36.0<1>:w    0x76543210:v                              
(W)     shl (1|M0)               r2.5<1>:d     r36.4<0;1,0>:d    7:w              
        mov (8|M0)               r3.0<1>:d     r36.0<1;1,0>:uw                  {I@2}
(W)     mov (1|M0)               r108.1<1>:d   r1.4<0;1,0>:d                   
        addc (8|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     shl (1|M0)               r2.5<1>:d     r107.1<0;1,0>:d   4:w              
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@2}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   4:w              
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        addc (8|M0)              r110.0<1>:ud  r5.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@2}
(W)     add (1|M0)               r108.2<1>:d   r107.8<0;1,0>:ub  r2.5<0;1,0>:d   
        add3 (8|M0)              r109.0<1>:ud  acc0.0<1;0>:ud    r6.0<1;0>:ud      r1.1<0>:ud       {I@2}
        addc (8|M0)              r113.0<1>:ud  r110.0<1;1,0>:ud  0x80:ud              {AccWrEn,Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r108.2<0;1,0>:ud  r108.0<0;1,0>:ud {I@3}
        add (8|M0)               r112.0<1>:ud  acc0.0<1;1,0>:ud  r109.0<1;1,0>:ud {I@3}
        addc (8|M0)              r115.0<1>:ud  r110.0<1;1,0>:ud  0x100:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r108.3<1>:d   r1.5<0;1,0>:d                   
        add (8|M0)               r114.0<1>:ud  acc0.0<1;1,0>:ud  r109.0<1;1,0>:ud
        addc (8|M0)              r117.0<1>:ud  r110.0<1;1,0>:ud  0x180:ud              {AccWrEn,Compacted}
        add (8|M0)               r116.0<1>:ud  acc0.0<1;1,0>:ud  r109.0<1;1,0>:ud
        addc (8|M0)              r119.0<1>:ud  r110.0<1;1,0>:ud  0x200:ud              {AccWrEn,Compacted}
        add (8|M0)               r118.0<1>:ud  acc0.0<1;1,0>:ud  r109.0<1;1,0>:ud
        addc (8|M0)              r121.0<1>:ud  r110.0<1;1,0>:ud  0x280:ud              {AccWrEn,Compacted}
        add (8|M0)               r120.0<1>:ud  acc0.0<1;1,0>:ud  r109.0<1;1,0>:ud
        addc (8|M0)              r123.0<1>:ud  r110.0<1;1,0>:ud  0x300:ud              {AccWrEn,Compacted}
        add (8|M0)               r122.0<1>:ud  acc0.0<1;1,0>:ud  r109.0<1;1,0>:ud
        addc (8|M0)              r125.0<1>:ud  r110.0<1;1,0>:ud  0x380:ud              {AccWrEn,Compacted}
        add (8|M0)               r124.0<1>:ud  acc0.0<1;1,0>:ud  r109.0<1;1,0>:ud
        addc (8|M0)              r127.0<1>:ud  r110.0<1;1,0>:ud  0x400:ud              {AccWrEn,Compacted}
        add (8|M0)               r126.0<1>:ud  acc0.0<1;1,0>:ud  r109.0<1;1,0>:ud
        addc (8|M0)              r24.0<1>:ud   r110.0<1;1,0>:ud  0x480:ud              {AccWrEn,Compacted}
        add (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud  r109.0<1;1,0>:ud
        addc (8|M0)              r27.0<1>:ud   r110.0<1;1,0>:ud  0x500:ud              {AccWrEn,Compacted}
        add (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud  r109.0<1;1,0>:ud
        addc (8|M0)              r29.0<1>:ud   r110.0<1;1,0>:ud  0x580:ud              {AccWrEn,Compacted}
        add (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud  r109.0<1;1,0>:ud
        addc (8|M0)              r31.0<1>:ud   r110.0<1;1,0>:ud  0x600:ud              {AccWrEn,Compacted}
        add (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud  r109.0<1;1,0>:ud
        addc (8|M0)              r33.0<1>:ud   r110.0<1;1,0>:ud  0x680:ud              {AccWrEn,Compacted}
        add (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud  r109.0<1;1,0>:ud
        addc (8|M0)              r35.0<1>:ud   r110.0<1;1,0>:ud  0x700:ud              {AccWrEn,Compacted}
        add (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud  r109.0<1;1,0>:ud
        addc (8|M0)              r38.0<1>:ud   r110.0<1;1,0>:ud  0x780:ud              {AccWrEn,Compacted}
        add (8|M0)               r37.0<1>:ud   acc0.0<1;1,0>:ud  r109.0<1;1,0>:ud
// No block for this subgroup (b >= visible): end.
(~f0.1) goto (8|M0)                          L3728                  L3728                
// Interleave the 16 query addresses into 64-bit (lo, hi) pairs r4 .. r34 for the loads.
L872:
        mov (8|M0)               r4.0<2>:d     r110.0<1;1,0>:d                 
        mov (8|M0)               r6.0<2>:d     r113.0<1;1,0>:d                 
        mov (8|M0)               r8.0<2>:d     r115.0<1;1,0>:d                 
        mov (8|M0)               r10.0<2>:d    r117.0<1;1,0>:d                 
        mov (8|M0)               r12.0<2>:d    r119.0<1;1,0>:d                 
        mov (8|M0)               r14.0<2>:d    r121.0<1;1,0>:d                 
        mov (8|M0)               r16.0<2>:d    r123.0<1;1,0>:d                 
        mov (8|M0)               r18.0<2>:d    r125.0<1;1,0>:d                 
        mov (8|M0)               r20.0<2>:d    r127.0<1;1,0>:d                 
        mov (8|M0)               r22.0<2>:d    r24.0<1;1,0>:d                  
        mov (8|M0)               r4.1<2>:d     r109.0<1;1,0>:d                 
        mov (8|M0)               r6.1<2>:d     r112.0<1;1,0>:d                 
        mov (8|M0)               r8.1<2>:d     r114.0<1;1,0>:d                 
        mov (8|M0)               r10.1<2>:d    r116.0<1;1,0>:d                 
        mov (8|M0)               r12.1<2>:d    r118.0<1;1,0>:d                 
        mov (8|M0)               r14.1<2>:d    r120.0<1;1,0>:d                 
        mov (8|M0)               r16.1<2>:d    r122.0<1;1,0>:d                 
        mov (8|M0)               r18.1<2>:d    r124.0<1;1,0>:d                 
        mov (8|M0)               r20.1<2>:d    r126.0<1;1,0>:d                 
        mov (8|M0)               r22.1<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r24.0<2>:d    r27.0<1;1,0>:d                  
        mov (8|M0)               r24.1<2>:d    r26.0<1;1,0>:d                  
        mov (8|M0)               r26.0<2>:d    r29.0<1;1,0>:d                  
        mov (8|M0)               r26.1<2>:d    r28.0<1;1,0>:d                  
        mov (8|M0)               r28.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M0)               r28.1<2>:d    r30.0<1;1,0>:d                  
        mov (8|M0)               r30.0<2>:d    r33.0<1;1,0>:d                  
        mov (8|M0)               r30.1<2>:d    r32.0<1;1,0>:d                  
        mov (8|M0)               r32.0<2>:d    r35.0<1;1,0>:d                  
        mov (8|M0)               r32.1<2>:d    r34.0<1;1,0>:d                  
        mov (8|M0)               r34.0<2>:d    r38.0<1;1,0>:d                  
        mov (8|M0)               r34.1<2>:d    r37.0<1;1,0>:d                  
// token * stride (mul + mach) into r110, for the score index.
(W)     mul (1|M0)               acc0.0<1>:d   r36.4<0;1,0>:d    r2.2<0;1,0>:uw  
// send x16: load the query float4 (h, c) = q[token][h * 32 + c * 8 + lane] for h, c = 0..3 (d32x4, the four
// components in four registers), into r103, r99, ... r43 (see the register map); kept for the whole loop.
        send.ugm (8|M0)          r103     r4      null:0  0x0            0x04403580           {$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r99      r6      null:0  0x0            0x04403580           {$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r95      r8      null:0  0x0            0x04403580           {$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r91      r10     null:0  0x0            0x04403580           {$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r87      r12     null:0  0x0            0x04403580           {$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r83      r14     null:0  0x0            0x04403580           {$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r79      r16     null:0  0x0            0x04403580           {$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r75      r18     null:0  0x0            0x04403580           {$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r71      r20     null:0  0x0            0x04403580           {$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r67      r22     null:0  0x0            0x04403580           {$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r63      r24     null:0  0x0            0x04403580           {$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r59      r26     null:0  0x0            0x04403580           {A@7,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r55      r28     null:0  0x0            0x04403580           {A@7,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r51      r30     null:0  0x0            0x04403580           {A@6,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r47      r32     null:0  0x0            0x04403580           {A@4,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r43      r34     null:0  0x0            0x04403580           {A@2,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
// f1.1 = (lane == 0): lane 0 stores the score.
        cmp (8|M0)    (eq)f1.1   null<1>:w     r36.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r108.5<1>:d   r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r108.4<1>:d   r1.3<0;1,0>:d                   
        mov (8|M0)               r111.0<1>:d   r36.0<1;1,0>:uw                 
(W)     shl (1|M0)               r109.0<1>:d   r2.2<0;1,0>:d     4:w               {Compacted}
(W)     mach (1|M0)              r110.0<1>:d   r36.4<0;1,0>:d    r2.1<0;1,0>:d   
// Block loop: b = r108.2. The four float4 key columns of block b: pooled + ((b * 32 + lane) + c * 8) * 16.
L1744:
(W)     shl (1|M0)               r2.5<1>:d     r108.2<0;1,0>:d   5:w              
        or (8|M0)                r3.0<1>:d     r2.5<0;1,0>:d     r111.0<1;1,0>:d  {Compacted,I@1}
        sync.nop                             null                             {Compacted,$2.src}
        shl (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@1}
        add (8|M0)               r5.0<1>:d     r3.0<1;1,0>:d     8:w               {Compacted}
        add (8|M0)               r8.0<1>:d     r3.0<1;1,0>:d     16:w               {Compacted,$4.src}
        sync.nop                             null                             {Compacted,$3.src}
        addc (8|M0)              r6.0<1>:ud    r4.0<1;1,0>:ud    r108.5<0;1,0>:ud {AccWrEn,Compacted,I@3}
        shl (8|M0)               r7.0<1>:d     r5.0<1;1,0>:d     4:w               {Compacted,I@3}
        shr (8|M0)               r9.0<1>:ud    r3.0<1;1,0>:ud    28:w              
// Banks: this address goes to r116 (r13 shares one with r108), and below the c = 2 load to r120-r123 and three
// temporaries to r112, r114 and r115, so that no two operands of a float instruction share a bank.
        add (8|M0)               r116.0<1>:d   r3.0<1;1,0>:d     24:w               {Compacted,$6.src}
        shl (8|M0)               r12.0<1>:d    r8.0<1;1,0>:d     4:w               {Compacted,I@5}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$5.src}
        addc (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    r108.5<0;1,0>:ud {AccWrEn,Compacted,I@5}
        shr (8|M0)               r5.0<1>:ud    r5.0<1;1,0>:ud    28:w              
        sync.nop                             null                             {Compacted,$8.src}
        shl (8|M0)               r17.0<1>:d    r116.0<1;1,0>:d   4:w               {Compacted,I@5}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r14.1<2>:ud   r10.0<1;0>:ud     r9.0<1;0>:ud      r108.4<0>:ud     {I@4}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r6.0<1;1,0>:d                   
        addc (8|M0)              r4.0<1>:ud    r12.0<1;1,0>:ud   r108.5<0;1,0>:ud {AccWrEn,Compacted}
// send: load pooled[b * 32 + lane] (key columns 0..7, c = 0) into r18-r21.
        send.ugm (8|M0)          r18      r14     null:0  0x0            0x04403580           {A@2,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        add3 (8|M0)              r22.1<2>:ud   r16.0<1;0>:ud     r5.0<1;0>:ud      r108.4<0>:ud     {$11.src}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r11.0<1;1,0>:d                  
        addc (8|M0)              r3.0<1>:ud    r17.0<1;1,0>:ud   r108.5<0;1,0>:ud {AccWrEn,Compacted}
// send: load pooled[b * 32 + 8 + lane] (c = 1) into r24-r27.
        send.ugm (8|M0)          r24      r22     null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        shr (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  28:w
        add3 (8|M0)              r28.1<2>:ud   r7.0<1;0>:ud      r8.0<1;0>:ud      r108.4<0>:ud     {$14.src}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r28.0<2>:d    r4.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r34.1<2>:ud   r6.0<1;0>:ud      r116.0<1;0>:ud    r108.4<0>:ud     {I@2}
// send: load pooled[b * 32 + 16 + lane] (c = 2) into r120-r123.
        send.ugm (8|M0)          r120     r28     null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r34.0<2>:d    r3.0<1;1,0>:d                   
// send: load pooled[b * 32 + 24 + lane] (c = 3) into r36-r39.
        send.ugm (8|M0)          r36      r34     null:0  0x0            0x04403580           {A@1,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$3.dst}
// part[h] += dot(key_c, query_(h, c)) for c = 0..3, the four heads side by side in acc0-acc3 (dot as w, z, y, x;
// part starts at 0.0: add 0.0 below).
        mul (8|M0)               acc0.0<1>:f   r21.0<1;1,0>:f    r106.0<1;1,0>:f  {Compacted,$2.dst}
        mul (8|M0)               acc1.0<1>:f   r21.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc3.0<1>:f   r21.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r105.0<1;0>:f     r20.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r89.0<1;0>:f      r20.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r73.0<1;0>:f      r20.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r57.0<1;0>:f      r20.0<1>:f      
        mul (8|M0)               r14.0<1>:f    r27.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted,$6.dst}
        mul (8|M0)               r15.0<1>:f    r27.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r6.0<1>:f     r27.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r3.0<1>:f     r27.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r104.0<1;0>:f     r19.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r88.0<1;0>:f      r19.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r72.0<1;0>:f      r19.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r56.0<1;0>:f      r19.0<1>:f      
        mad (8|M0)               r112.0<1>:f   r14.0<1;0>:f      r101.0<1;0>:f     r26.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r9.0<1>:f     r15.0<1;0>:f      r85.0<1;0>:f      r26.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r6.0<1;0>:f       r69.0<1;0>:f      r26.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r11.0<1>:f    r3.0<1;0>:f       r53.0<1;0>:f      r26.0<1>:f       {Compacted,F@7}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               r23.0<1>:f    r123.0<1;1,0>:f   r98.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r28.0<1>:f    r123.0<1;1,0>:f   r82.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r29.0<1>:f    r123.0<1;1,0>:f   r66.0<1;1,0>:f   {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$4.src}
        mul (8|M0)               r34.0<1>:f    r123.0<1;1,0>:f   r50.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r103.0<1;0>:f     r18.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r87.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r71.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r55.0<1;0>:f      r18.0<1>:f      
        mad (8|M0)               r14.0<1>:f    r112.0<1;0>:f     r100.0<1;0>:f     r25.0<1>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r9.0<1;0>:f       r84.0<1;0>:f      r25.0<1>:f       {Compacted}
        mad (8|M0)               r6.0<1>:f     r10.0<1;0>:f      r68.0<1;0>:f      r25.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r11.0<1;0>:f      r52.0<1;0>:f      r25.0<1>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r23.0<1;0>:f      r97.0<1;0>:f      r122.0<1>:f      {Compacted}
        mad (8|M0)               r40.0<1>:f    r28.0<1;0>:f      r81.0<1;0>:f      r122.0<1>:f      {Compacted}
        mad (8|M0)               r41.0<1>:f    r29.0<1;0>:f      r65.0<1;0>:f      r122.0<1>:f      {Compacted}
        mad (8|M0)               r42.0<1>:f    r34.0<1;0>:f      r49.0<1;0>:f      r122.0<1>:f      {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               r13.0<1>:f    r39.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r16.0<1>:f    r39.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r17.0<1>:f    r39.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r18.0<1>:f    r39.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,$1.dst}
        add (8|M0)               r5.0<1>:f     acc0.0<1;1,0>:f   0.0:f               {Compacted}
        add (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   0.0:f               {Compacted}
        add (8|M0)               r10.0<1>:f    acc2.0<1;1,0>:f   0.0:f               {Compacted}
        add (8|M0)               r11.0<1>:f    acc3.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   r14.0<1;0>:f      r99.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r15.0<1;0>:f      r83.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r6.0<1;0>:f       r67.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r3.0<1;0>:f       r51.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (8|M0)               r23.0<1>:f    r35.0<1;0>:f      r96.0<1;0>:f      r121.0<1>:f      {Compacted}
        mad (8|M0)               r28.0<1>:f    r40.0<1;0>:f      r80.0<1;0>:f      r121.0<1>:f      {Compacted}
        mad (8|M0)               r29.0<1>:f    r41.0<1;0>:f      r64.0<1;0>:f      r121.0<1>:f      {Compacted}
        mad (8|M0)               r34.0<1>:f    r42.0<1;0>:f      r48.0<1;0>:f      r121.0<1>:f      {Compacted}
        mad (8|M0)               r12.0<1>:f    r13.0<1;0>:f      r93.0<1;0>:f      r38.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r16.0<1;0>:f      r77.0<1;0>:f      r38.0<1>:f       {Compacted}
        mad (8|M0)               r114.0<1>:f   r17.0<1;0>:f      r61.0<1;0>:f      r38.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r18.0<1;0>:f      r45.0<1;0>:f      r38.0<1>:f       {Compacted}
        add (8|M0)               r14.0<1>:f    r5.0<1;1,0>:f     acc0.0<1;1,0>:f 
        add (8|M0)               r15.0<1>:f    r9.0<1;1,0>:f     acc1.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r10.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               r3.0<1>:f     r11.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r23.0<1;0>:f      r95.0<1;0>:f      r120.0<1>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   r28.0<1;0>:f      r79.0<1;0>:f      r120.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r29.0<1;0>:f      r63.0<1;0>:f      r120.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r34.0<1;0>:f      r47.0<1;0>:f      r120.0<1>:f      {Compacted}
        mad (8|M0)               r13.0<1>:f    r12.0<1;0>:f      r92.0<1;0>:f      r37.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r7.0<1;0>:f       r76.0<1;0>:f      r37.0<1>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r114.0<1;0>:f     r60.0<1;0>:f      r37.0<1>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r8.0<1;0>:f       r44.0<1;0>:f      r37.0<1>:f       {Compacted}
        add (8|M0)               r5.0<1>:f     r14.0<1;1,0>:f    acc0.0<1;1,0>:f 
        add (8|M0)               r9.0<1>:f     r15.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r10.0<1>:f    r6.0<1;1,0>:f     acc2.0<1;1,0>:f 
        add (8|M0)               r11.0<1>:f    r3.0<1;1,0>:f     acc3.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r13.0<1;0>:f      r91.0<1;0>:f      r36.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r16.0<1;0>:f      r75.0<1;0>:f      r36.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r17.0<1;0>:f      r59.0<1;0>:f      r36.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r18.0<1;0>:f      r43.0<1;0>:f      r36.0<1>:f       {Compacted,F@7}
// part[0..3] complete per lane in r12, r7, r4, r8.
(W)     mov (8|M0)               r12.0<1>:ud   0x0:ud                             
(W)     mov (8|M0)               r7.0<1>:ud    0x0:ud                             
(W)     mov (8|M0)               r4.0<1>:ud    0x0:ud                             
(W)     mov (8|M0)               r8.0<1>:ud    0x0:ud                             
        add (8|M0)               r12.0<1>:f    r5.0<1;1,0>:f     acc0.0<1;1,0>:f  {A@4}
        add (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f     acc1.0<1;1,0>:f  {A@3}
        add (8|M0)               r4.0<1>:f     r10.0<1;1,0>:f    acc2.0<1;1,0>:f  {A@2}
        add (8|M0)               r8.0<1>:f     r11.0<1;1,0>:f    acc3.0<1;1,0>:f  {A@1}
// sub_group_reduce_add of the four parts: lanes 4-7 onto 0-3, then pairs, then the last pair.
(W)     mov (4|M0)               r3.0<1>:ud    r12.4<1;1,0>:ud                  {F@4}
(W)     mov (4|M0)               r115.0<1>:ud  r7.4<1;1,0>:ud                   {F@3}
(W)     mov (4|M0)               r13.0<1>:ud   r4.4<1;1,0>:ud                   {F@2}
(W)     mov (4|M0)               r14.0<1>:ud   r8.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r15.0<1>:f    r12.0<1;1,0>:f    r3.0<1;1,0>:f    {I@4}
(W)     add (4|M0)               r16.0<1>:f    r7.0<1;1,0>:f     r115.0<1;1,0>:f  {I@3}
(W)     add (4|M0)               r17.0<1>:f    r4.0<1;1,0>:f     r13.0<1;1,0>:f   {I@2}
(W)     add (4|M0)               r18.0<1>:f    r8.0<1;1,0>:f     r14.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r2.5<1>:f     r15.0<0;1,0>:f    r15.2<0;1,0>:f   {F@4}
(W)     add (1|M0)               r2.6<1>:f     r15.1<0;1,0>:f    r15.3<0;1,0>:f  
(W)     add (1|M0)               r5.0<1>:f     r16.0<0;1,0>:f    r16.2<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r5.1<1>:f     r16.1<0;1,0>:f    r16.3<0;1,0>:f  
(W)     add (1|M0)               r5.2<1>:f     r17.0<0;1,0>:f    r17.2<0;1,0>:f   {F@6}
(W)     add (1|M0)               r5.3<1>:f     r17.1<0;1,0>:f    r17.3<0;1,0>:f  
(W)     add (1|M0)               r5.4<1>:f     r18.0<0;1,0>:f    r18.2<0;1,0>:f   {F@7}
(W)     add (1|M0)               r5.5<1>:f     r18.1<0;1,0>:f    r18.3<0;1,0>:f  
(W)     add (1|M0)               r11.1<1>:f    r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@7}
(W)     add (1|M0)               r11.0<1>:f    r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@6}
(W)     add (1|M0)               r108.7<1>:f   r5.2<0;1,0>:f     r5.3<0;1,0>:f    {F@5}
(W)     add (1|M0)               r108.6<1>:f   r5.4<0;1,0>:f     r5.5<0;1,0>:f    {F@4}
// Lanes other than 0 skip the store.
(~f1.1) goto (8|M0)                          L3664                  L3664                
// Lane 0: score = max(s0, 0) + max(s1, 0) + max(s2, 0) + max(s3, 0) from 0.0 (sel.ge: NaN counts as 0); its
// address scores + (token * stride + b) * 4.
L3432:
(W)     sel (1|M0)    (ge)f0.0   r2.5<1>:f     r11.1<0;1,0>:f    0.0:f               {F@4}
(W)     addc (1|M0)              r7.0<1>:ud    r110.0<0;1,0>:ud  r108.2<0;1,0>:ud {AccWrEn}
(W)     sel (1|M0)    (ge)f0.0   r3.1<1>:f     r11.0<0;1,0>:f    0.0:f               {F@4}
(W)     add (1|M0)               r3.0<1>:f     r2.5<0;1,0>:f     0.0:f               {Compacted,F@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     sel (1|M0)    (ge)f0.0   r4.1<1>:f     r108.7<0;1,0>:f   0.0:f              
(W)     shr (1|M0)               r6.2<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     add (1|M0)               r4.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@2}
(W)     shl (1|M0)               r6.3<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     addc (1|M0)              r9.0<1>:ud    r6.1<0;1,0>:ud    r108.1<0;1,0>:ud {AccWrEn,I@3}
(W)     sel (1|M0)    (ge)f0.0   r5.1<1>:f     r108.6<0;1,0>:f   0.0:f              
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {Compacted,F@2}
(W)     or (1|M0)                r2.5<1>:d     r6.3<0;1,0>:d     r6.2<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@2}
(W)     add3 (1|M0)              r10.1<2>:ud   r3.0<0;0>:ud      r2.5<0;0>:ud      r108.3<0>:ud     {I@1}
// send: store the score to scores[token * stride + b].
(W)     send.ugm (1|M0)          null     r10     r6:1    0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L3664:
        join (8|M0)                          L3728                                
// Next block: b += num_groups * 16 while b < visible.
L3680:
(W)     add (1|M0)               r108.2<1>:d   r109.0<0;1,0>:d   r108.2<0;1,0>:d 
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r108.2<0;1,0>:ud  r108.0<0;1,0>:ud {I@1}
(f0.0)  goto.b (8|M0)                        L3728                  L1744                
L3728:
        join (8|M0)                          L3744                                
// End of thread.
L3744:
(W)     mov (8|M0)               r127.0<1>:f   r107.0<1;1,0>:f                  {Compacted}
// send: end of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3768:
(W)     mov (16|M0)              null<1>:ud    0x89D3090E:ud                             
(W)     mov (16|M0)              null<1>:ud    0x3CD90A08:ud                             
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
