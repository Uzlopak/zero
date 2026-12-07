// hc_up_q6k(x, weights, residual, w, norms, mixed, width): gate[s][c] = dot(Q6_K row s * width + c, x), one
// 256-value block per row, then mixed[c] = mean over s of residual[s][c] * norms[s] * w[s][c] * sigmoid(gate).
// SIMD8, the native width: sixteen subgroups per group, four per stream, eight rows each (two per loop step),
// 32 values of every stream per group; the gates meet in SLM. Baseline hc_up_q6k.cl.
// Registers: r4-r5 the arguments (x r4.0-1, weights r4.2-3 (copied to r45.4-5), residual r4.4-5, w r4.6-7,
// norms r5.0-1, mixed r5.2-3, width r5.4); r44 thread payload, r2.4 stream, r45.0 c0 = group * 32, r46.0 the
// subgroup's first value (8 * (subgroup % 4)), r45.2 stream * width + c0, r45.3 the stream's SLM row (128 bytes),
// r47 lane / 4 (the second scale of each 32 values), r88.0 r; x in r48-r80.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// The local ids and the arguments (indirect data, oword block reads).
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r44.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// Lane ids; stream = subgroup >> 2; c0; the addresses of x[h * 128 + p * 32 + 4 * lane].
        mov (8|M0)               r2.0<1>:w     0x76543210:v                               {A@1}
(W)     shr (1|M0)               r2.4<1>:ud    r44.8<0;1,0>:ub   2:w               {I@4}
        sync.nop                             null                             {Compacted,$1.dst}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:w     4:w               {I@2}
(W)     shl (1|M0)               r45.0<1>:d    r44.1<0;1,0>:d    5:w               {Compacted}
        addc (8|M0)              r6.0<1>:ud    r4.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     shl (1|M0)               r45.1<1>:d    r44.8<0;1,0>:ub   3:w              
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r4.0<0;1,0>:ud    0x80:ud              {AccWrEn}
        shr (8|M0)               r47.0<1>:ud   r2.0<1;1,0>:w     2:w              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r2.5<1>:ud    r9.0<0;1,0>:ud    r4.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r12.0<1>:ud   r4.0<0;1,0>:ud    0x100:ud              {AccWrEn}
        add (8|M0)               r32.1<2>:ud   r7.0<1;1,0>:ud    r4.1<0;1,0>:ud  
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r2.6<1>:ud    r13.0<0;1,0>:ud   r4.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r16.0<1>:ud   r4.0<0;1,0>:ud    0x180:ud              {AccWrEn}
        add (8|M0)               r34.1<2>:ud   r11.0<1;1,0>:ud   r2.5<0;1,0>:ud  
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r16.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r2.7<1>:ud    r17.0<0;1,0>:ud   r4.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r20.0<1>:ud   r4.0<0;1,0>:ud    0x200:ud              {AccWrEn}
        mov (8|M0)               r32.0<2>:d    r6.0<1;1,0>:d                   
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r20.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     add (1|M0)               r5.5<1>:ud    r21.0<0;1,0>:ud   r4.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r23.0<1>:ud   r4.0<0;1,0>:ud    0x280:ud              {AccWrEn}
        add (8|M0)               r36.1<2>:ud   r15.0<1;1,0>:ud   r2.6<0;1,0>:ud  
(W)     mov (1|M0)               r24.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r23.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r5.6<1>:ud    r24.0<0;1,0>:ud   r4.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r26.0<1>:ud   r4.0<0;1,0>:ud    0x300:ud              {AccWrEn}
        mov (8|M0)               r34.0<2>:d    r10.0<1;1,0>:d                  
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r26.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r5.7<1>:ud    r27.0<0;1,0>:ud   r4.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r29.0<1>:ud   r4.0<0;1,0>:ud    0x380:ud              {AccWrEn}
        add (8|M0)               r38.1<2>:ud   r19.0<1;1,0>:ud   r2.7<0;1,0>:ud  
(W)     mov (1|M0)               r30.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r29.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r23.0<1>:ud   r30.0<0;1,0>:ud   r4.1<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.4<0;1,0>:d     r5.8<0;1,0>:uw  
        add (8|M0)               r40.1<2>:ud   r22.0<1;1,0>:ud   r5.5<0;1,0>:ud  
        mov (8|M0)               r36.0<2>:d    r14.0<1;1,0>:d                  
        add (8|M0)               r30.1<2>:ud   r25.0<1;1,0>:ud   r5.6<0;1,0>:ud  
        add (8|M0)               r42.1<2>:ud   r28.0<1;1,0>:ud   r5.7<0;1,0>:ud  
        mov (8|M0)               r38.0<2>:d    r18.0<1;1,0>:d                  
        add (8|M0)               r6.1<2>:ud    r26.0<1;1,0>:ud   r23.0<0;1,0>:ud  {Compacted,I@7}
(W)     mach (1|M0)              r3.0<1>:d     r2.4<0;1,0>:d     r5.4<0;1,0>:d   
        mov (8|M0)               r40.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r30.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M0)               r42.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r6.0<2>:d     r20.0<1;1,0>:d                  
// load.ugm.d32x4 (eight): a[h][p], x[h * 128 + p * 32 + 4 * lane .. + 3], loaded once for every row.
        send.ugm (8|M0)          r72      r32     null:0  0x0            0x04403580           {$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r48      r34     null:0  0x0            0x04403580           {$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r60      r36     null:0  0x0            0x04403580           {A@7,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r56      r38     null:0  0x0            0x04403580           {A@7,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r64      r40     null:0  0x0            0x04403580           {A@4,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r52      r30     null:0  0x0            0x04403580           {A@3,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r68      r42     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r80      r6      null:0  0x0            0x04403580           {A@1,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r45.4<1>:d    r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r45.5<1>:d    r4.3<0;1,0>:d                   
// Loop set-up: the constants 24, 48 and 15, r = 0, the lane-0 flag; scale byte offsets per lane (lane / 4 + 2k).
(W)     mov (1|M0)               r46.1<1>:d    24:w                              
(W)     mov (1|M0)               r45.6<1>:d    48:w                              
(W)     mov (1|M0)               r45.7<1>:d    15:w                              
(W)     mov (1|M0)               r46.2<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r88.0<1>:d    0:w                              
        cmp (8|M0)    (eq)f0.1   null<1>:w     r2.0<1;1,0>:w     0:w              
(W)     shl (1|M0)               r45.3<1>:d    r2.4<0;1,0>:d     7:w              
(W)     and (1|M0)               r46.0<1>:d    r45.1<0;1,0>:d    24:w               {Compacted}
        add (8|M0)               r76.0<1>:d    r47.0<1;1,0>:d    4:w               {Compacted}
        add (8|M0)               r77.0<1>:d    r47.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r78.0<1>:d    r47.0<1;1,0>:d    6:w               {Compacted}
        or (8|M0)                r79.0<1>:d    r47.0<1;1,0>:d    8:w               {Compacted}
        add (8|M0)               r84.0<1>:d    r47.0<1;1,0>:d    12:w               {Compacted}
        add (8|M0)               r85.0<1>:d    r47.0<1;1,0>:d    10:w               {Compacted}
        add (8|M0)               r86.0<1>:d    r47.0<1;1,0>:d    14:w               {Compacted}
(W)     add (1|M0)               r45.2<1>:d    r3.0<0;1,0>:d     r45.0<0;1,0>:d   {Compacted}
// Per pair of rows, the first: row = stream * width + c0 + first + r; block = weights + row * 212.
L1440:
(W)     add3 (1|M0)              r2.0<1>:d     r45.2<0;0>:d      r46.0<0;0>:d      r88.0<0>:d       {I@1}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xD4:uw              {I@2}
(W)     mach (1|M0)              r9.0<1>:ud    r2.0<0;1,0>:ud    0xD4:ud              {AccWrEn}
        add (8|M0)               a0.0<1>:uw    r47.0<2;1,0>:uw   0xAE0:uw              {A@1}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r8.0<0;1,0>:ud    r45.4<0;1,0>:ud  {AccWrEn,I@1}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$10.src}
(W)     addc (1|M0)              r7.0<1>:ud    r3.0<0;1,0>:ud    0xD0:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r3.1<1>:ud    r6.0<0;0>:ud      r9.0<0;0>:ud      r45.5<0>:ud      {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r3.0<0;1,0>:ud    0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r3.4<2>:d     r3.0<0;1,0>:d                   
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r11.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r3.3<2>:ud    r12.0<0;1,0>:ud   r3.1<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r3.5<2>:d     r3.1<0;1,0>:d                   
(W)     mov (2|M0)               r2.0<1>:ud    r3.2<1;1,0>:ud                   {I@2}
(W)     mov (2|M0)               r15.0<1>:ud   r3.4<1;1,0>:ud                   {I@2}
// load.ugm.d32x16t: the 64 high-bit bytes as sixteen words, r13-r14: lane l takes word l of each (bytes 4l..4l+3
// of the 32 for half 0, then half 1), bits 2p of byte i for value 4l + i + 32p of the half.
(W)     send.ugm (1|M0)          r13      r2      null:0  0x0            0x0220D580           {A@2,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// load.ugm.d32x32t: the 128 nibble bytes, r16-r19: lane l takes word 8i + l of r16 + i (i = 0..3: half i >> 1,
// part i & 1), bytes 4l..4l+3 for values 32 * part + 4l.. (low nibbles) and 32 * (part + 2) + 4l.. (high).
// Each row of the two loads is one contiguous 32-byte read.
(W)     send.ugm (1|M0)          r16      r15     null:0  0x0            0x0240E580           {A@1,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r20.0<1>:ud   r3.0<0;1,0>:ud    0xC0:ud              {AccWrEn}
(W)     mov (1|M0)               r22.0<2>:f    r7.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r24.0<2>:f    r20.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r24.1<2>:ud   r21.0<0;1,0>:ud   r3.1<0;1,0>:ud   {I@1}
(W)     add (1|M0)               r22.1<2>:ud   r10.0<0;1,0>:ud   r3.1<0;1,0>:ud  
// load.ugm.d32x4t: the 16 int8 scales, the same for every lane (r87).
(W)     send.ugm (1|M0)          r87      r24     null:0  0x0            0x0210B580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x4t.a64
// load.ugm.d16u32: d (half) at 208.
(W)     send.ugm (1|M0)          r10      r22     null:0  0x0            0x04100B80           {A@1,$15} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Per lane: the four nibbles and their two high bits joined (bfn s0 & 15 | s1), minus 32, converted; each
// sub-block's scale picked per lane from r87 through a0 (byte h * 8 + 2p + lane / 4), times d; dot with
// a[h][p] folded into the sum (mad).
        shr (8|M0)               r12.0<1>:ud   r13.0<1;1,0>:ud   20:w               {$12.dst}
        shr (8|M0)               r9.0<1>:ud    r13.0<1;1,0>:ud   12:w              
        shr (8|M0)               acc0.0<1>:ud  r16.0<1;1,0>:ud   24:w               {$13.dst}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@3}
        shr (8|M0)               r8.0<1>:ud    r13.0<1;1,0>:ud   4:w              
        shr (8|M0)               acc2.0<1>:ud  r16.0<1;1,0>:ud   16:w              
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r45.7<0;0>:ud     r12.0<1>:ud      {I@4} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r16.0<1;1,0>:ud   8:w              
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc2.0<1;0>:ud    r45.7<0;0>:ud     r9.0<1>:ud       {I@4} // s0&s1|s2
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r45.7<0;0>:ud     r8.0<1>:ud       {I@3} // s0&s1|s2
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     -32:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r22.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@3}
        shl (8|M0)               r6.0<1>:d     r13.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r20.0<1>:b    r[a0.0]<1,0>:b                   {$14.dst}
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     -32:w               {Compacted,I@4}
        mov (8|M0)               r21.0<1>:f    r9.0<1;1,0>:d                    {Compacted,I@4}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               acc0.0<1>:f   r75.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,F@2}
        shr (8|M0)               r29.0<1>:ud   r13.0<1;1,0>:ud   16:w              
        shr (8|M0)               r26.0<1>:ud   r16.0<1;1,0>:ud   28:w              
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted,I@5}
        mov (8|M0)               r24.0<4>:ub   r20.0<1;1,0>:ub                  {I@5}
        mov (8|M0)               r25.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r21.0<1>:f       {F@3}
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   24:w              
        shr (8|M0)               r23.0<1>:ud   r16.0<1;1,0>:ud   20:w              
        shr (8|M0)               r12.0<1>:ud   r13.0<1;1,0>:ud   8:w              
        and (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r16.0<1;0>:ud     r45.7<0;0>:ud     r6.0<1>:ud       {I@6} // s0&s1|s2
        mad (8|M0)               r15.0<1>:f    acc0.0<1;0>:f     r73.0<1;0>:f      r25.0<1>:f       {F@2}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r26.0<1;0>:ud     acc2.0<1;0>:ud    r45.6<0>:ud      // s0|s1&s2
        shr (8|M0)               acc2.0<1>:ud  r16.0<1;1,0>:ud   12:w              
(W)     mov (1|M0)               r5.5<1>:f     r10.0<0;1,0>:hf                  {$15.dst}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        mov (8|M0)               r11.0<1>:f    r24.0<4;1,0>:b                   {I@7}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@6}
        bfn.0xF8 (8|M0)          r29.0<1>:ud   r23.0<1;0>:ud     r45.7<0;0>:ud     r29.0<1>:ud      {I@6} // s0&s1|s2
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     -32:w               {Compacted,I@6}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     -32:w               {Compacted,I@6}
        add (8|M0)               a0.0<1>:uw    r76.0<2;1,0>:uw   0xAE0:uw              {A@1}
        shr (8|M0)               acc0.0<1>:ud  r16.0<1;1,0>:ud   4:w               {A@3}
        and (8|M0)               r8.0<1>:d     r13.0<1;1,0>:d    48:w               {Compacted}
        mul (8|M0)               r27.0<1>:f    r5.5<0;1,0>:f     r11.0<1;1,0>:f   {Compacted,F@1}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc2.0<1;0>:ud    r45.7<0;0>:ud     r12.0<1>:ud      {I@7} // s0&s1|s2
        add (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (8|M0)               r28.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@7}
        mov (8|M0)               r11.0<1>:f    r2.0<1;1,0>:d                    {Compacted,I@6}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r45.7<0;0>:ud     r8.0<1>:ud       {I@3} // s0&s1|s2
        mov (8|M0)               r10.0<1>:b    r[a0.0]<1,0>:b                  
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r21.0<1>:f    r29.0<1;1,0>:d                   {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   r15.0<1;0>:f      r72.0<1;0>:f      r28.0<1>:f       {Compacted,A@3}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc1.0<1>:f   r63.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,F@3}
        shr (8|M0)               r29.0<1>:ud   r13.0<1;1,0>:ud   22:w               {F@3}
        shr (8|M0)               acc2.0<1>:ud  r17.0<1;1,0>:ud   24:w              
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     -32:w               {Compacted}
        mov (8|M0)               r24.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@4}
        shr (8|M0)               r28.0<1>:ud   r13.0<1;1,0>:ud   14:w               {F@3}
        mad (8|M0)               acc0.0<1>:f   r46.2<0;0>:f      acc0.0<1;0>:f     r27.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r21.0<1>:f      
        and (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    48:w               {Compacted,I@4}
        mov (8|M0)               r9.0<4>:ub    r10.0<1;1,0>:ub                 
        shr (8|M0)               r25.0<1>:ud   r13.0<1;1,0>:ud   6:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        mov (8|M0)               r20.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@6}
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@5}
        shr (8|M0)               r11.0<1>:ud   r17.0<1;1,0>:ud   16:w               {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r61.0<1;0>:f      r24.0<1>:f       {F@4}
        bfn.0xF8 (8|M0)          r29.0<1>:ud   acc2.0<1;0>:ud    r45.7<0;0>:ud     r29.0<1>:ud      {I@6} // s0&s1|s2
        mov (8|M0)               r7.0<1>:f     r9.0<4;1,0>:b                    {I@6}
        add (8|M0)               a0.0<1>:uw    r77.0<2;1,0>:uw   0xAE0:uw              {A@1}
        shl (8|M0)               r22.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r17.0<1;1,0>:ud   8:w              
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r28.0<1>:ud   r11.0<1;0>:ud     r45.7<0;0>:ud     r28.0<1>:ud      {I@6} // s0&s1|s2
        mad (8|M0)               r36.0<1>:f    acc1.0<1;0>:f     r60.0<1;0>:f      r20.0<1>:f       {F@3}
        add (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    -32:w               {Compacted,I@6}
        mul (8|M0)               acc1.0<1>:f   r5.5<0;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    48:w               {Compacted,I@5}
        mov (8|M0)               r8.0<1>:b     r[a0.0]<1,0>:b                  
        bfn.0xF8 (8|M0)          r25.0<1>:ud   acc2.0<1;0>:ud    r45.7<0;0>:ud     r25.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mad (8|M0)               r3.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r36.0<1>:f       {F@2}
        mov (8|M0)               r2.0<1>:f     r29.0<1;1,0>:d                   {Compacted,I@5}
        shr (8|M0)               r32.0<1>:ud   r13.0<1;1,0>:ud   26:w              
        shr (8|M0)               r27.0<1>:ud   r17.0<1;1,0>:ud   28:w              
        bfn.0xF8 (8|M0)          r22.0<1>:ud   r17.0<1;0>:ud     r45.7<0;0>:ud     r22.0<1>:ud      {I@6} // s0&s1|s2
        add (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mov (8|M0)               r9.0<1>:f     r28.0<1;1,0>:d                   {Compacted,I@5}
        mov (8|M0)               r6.0<4>:ub    r8.0<1;1,0>:ub                  
        shr (8|M0)               r29.0<1>:ud   r13.0<1;1,0>:ud   18:w               {F@2}
        mul (8|M0)               acc2.0<1>:f   r51.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$4.dst}
        shr (8|M0)               r24.0<1>:ud   r13.0<1;1,0>:ud   10:w              
        shr (8|M0)               r15.0<1>:ud   r17.0<1;1,0>:ud   20:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (8|M0)               r12.0<1>:f    r25.0<1;1,0>:d                   {Compacted,I@7}
        mov (8|M0)               r11.0<1>:f    r6.0<4;1,0>:b                    {I@6}
        and (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    48:w               {Compacted,I@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r9.0<1>:f        {F@4}
        add (8|M0)               a0.0<1>:uw    r78.0<2;1,0>:uw   0xAE0:uw              {A@1}
        bfn.0xEA (8|M0)          r6.0<1>:ud    r27.0<1;0>:ud     r32.0<1;0>:ud     r45.6<0>:ud      {F@2} // s0|s1&s2
        shr (8|M0)               r21.0<1>:ud   r13.0<1;1,0>:ud   2:w              
        shr (8|M0)               r7.0<1>:ud    r17.0<1;1,0>:ud   12:w              
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    48:w               {Compacted,I@7}
        mov (8|M0)               r20.0<1>:f    r22.0<1;1,0>:d                   {Compacted,I@7}
        bfn.0xF8 (8|M0)          r29.0<1>:ud   r15.0<1;0>:ud     r45.7<0;0>:ud     r29.0<1>:ud      {I@6} // s0&s1|s2
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r49.0<1;0>:f      r12.0<1>:f      
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     -32:w               {Compacted,I@5}
        shr (8|M0)               acc0.0<1>:ud  r17.0<1;1,0>:ud   4:w              
        mul (8|M0)               r30.0<1>:f    r5.5<0;1,0>:f     r11.0<1;1,0>:f   {Compacted,$8.src}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    48:w               {Compacted,I@6}
        mov (8|M0)               r9.0<1>:b     r[a0.0]<1,0>:b                   {F@4}
        bfn.0xF8 (8|M0)          r24.0<1>:ud   r7.0<1;0>:ud      r45.7<0;0>:ud     r24.0<1>:ud      {I@6} // s0&s1|s2
        add (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    -32:w               {Compacted,I@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r20.0<1>:f       {F@3}
        mov (8|M0)               r10.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@6}
        bfn.0xF8 (8|M0)          r21.0<1>:ud   acc0.0<1;0>:ud    r45.7<0;0>:ud     r21.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (8|M0)               r12.0<1>:f    r29.0<1;1,0>:d                   {Compacted,I@3}
        mad (8|M0)               acc0.0<1>:f   r3.0<1;0>:f       acc2.0<1;0>:f     r30.0<1>:f       {Compacted,A@2}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc1.0<1>:f   r59.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@3}
        shr (8|M0)               r29.0<1>:ud   r14.0<1;1,0>:ud   20:w               {F@3}
        mov (8|M0)               r3.0<4>:ub    r9.0<1;1,0>:ub                   {F@2}
        shr (8|M0)               r32.0<1>:ud   r14.0<1;1,0>:ud   12:w              
        add (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    -32:w               {Compacted}
        mov (8|M0)               r8.0<1>:f     r24.0<1;1,0>:d                   {Compacted,I@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r12.0<1>:f      
        and (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    48:w               {Compacted,I@4}
        mov (8|M0)               r11.0<1>:f    r3.0<4;1,0>:b                    {I@4}
        shr (8|M0)               acc2.0<1>:ud  r18.0<1;1,0>:ud   24:w              
        shr (8|M0)               r28.0<1>:ud   r14.0<1;1,0>:ud   4:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    48:w               {Compacted,I@6}
        mov (8|M0)               r20.0<1>:f    r21.0<1;1,0>:d                   {Compacted,I@6}
        shr (8|M0)               r10.0<1>:ud   r18.0<1;1,0>:ud   16:w               {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r57.0<1;0>:f      r8.0<1>:f        {F@4}
        bfn.0xF8 (8|M0)          r29.0<1>:ud   acc2.0<1;0>:ud    r45.7<0;0>:ud     r29.0<1>:ud      {I@6} // s0&s1|s2
        add (8|M0)               a0.0<1>:uw    r79.0<2;1,0>:uw   0xAE0:uw              {A@1}
        shl (8|M0)               r25.0<1>:d    r14.0<1;1,0>:d    4:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r18.0<1;1,0>:ud   8:w              
        mul (8|M0)               r6.0<1>:f     r5.5<0;1,0>:f     r11.0<1;1,0>:f   {Compacted,F@3}
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r10.0<1;0>:ud     r45.7<0;0>:ud     r32.0<1>:ud      {I@6} // s0&s1|s2
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r56.0<1;0>:f      r20.0<1>:f       {F@3}
        add (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    -32:w               {Compacted,I@6}
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    48:w               {Compacted,I@5}
        mov (8|M0)               r8.0<1>:b     r[a0.0]<1,0>:b                   {F@3}
        bfn.0xF8 (8|M0)          r28.0<1>:ud   acc2.0<1;0>:ud    r45.7<0;0>:ud     r28.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r6.0<1>:f        {F@2}
        mov (8|M0)               r2.0<1>:f     r29.0<1;1,0>:d                   {Compacted,I@5}
        shr (8|M0)               acc2.0<1>:ud  r18.0<1;1,0>:ud   28:w              
        shr (8|M0)               r24.0<1>:ud   r14.0<1;1,0>:ud   16:w              
        bfn.0xF8 (8|M0)          r25.0<1>:ud   r18.0<1;0>:ud     r45.7<0;0>:ud     r25.0<1>:ud      {I@6} // s0&s1|s2
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mov (8|M0)               r9.0<1>:f     r32.0<1;1,0>:d                   {Compacted,I@5}
        mov (8|M0)               r6.0<4>:ub    r8.0<1;1,0>:ub                   {F@3}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc1.0<1>:f   r67.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,F@2}
        shr (8|M0)               r8.0<1>:ud    r14.0<1;1,0>:ud   24:w              
        shr (8|M0)               r21.0<1>:ud   r14.0<1;1,0>:ud   8:w              
        shr (8|M0)               r15.0<1>:ud   r18.0<1;1,0>:ud   20:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    48:w               {Compacted,I@7}
        add (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (8|M0)               r12.0<1>:f    r28.0<1;1,0>:d                   {Compacted,I@7}
        mov (8|M0)               r3.0<1>:f     r6.0<4;1,0>:b                    {I@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r66.0<1;0>:f      r9.0<1>:f        {F@4}
        add (8|M0)               a0.0<1>:uw    r84.0<2;1,0>:uw   0xAE0:uw              {A@1}
        bfn.0xEA (8|M0)          r6.0<1>:ud    acc2.0<1;0>:ud    r8.0<1;0>:ud      r45.6<0>:ud      {A@2} // s0|s1&s2
        shr (8|M0)               acc2.0<1>:ud  r18.0<1;1,0>:ud   12:w              
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r24.0<1>:ud   r15.0<1;0>:ud     r45.7<0;0>:ud     r24.0<1>:ud      {I@6} // s0&s1|s2
        mov (8|M0)               r20.0<1>:f    r25.0<1;1,0>:d                   {Compacted,I@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r65.0<1;0>:f      r12.0<1>:f      
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     -32:w               {Compacted,I@4}
        shr (8|M0)               r23.0<1>:ud   r18.0<1;1,0>:ud   4:w              
        and (8|M0)               r29.0<1>:d    r14.0<1;1,0>:d    48:w               {Compacted}
        mul (8|M0)               r27.0<1>:f    r5.5<0;1,0>:f     r3.0<1;1,0>:f    {Compacted}
        bfn.0xF8 (8|M0)          r21.0<1>:ud   acc2.0<1;0>:ud    r45.7<0;0>:ud     r21.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r64.0<1;0>:f      r20.0<1>:f       {F@3}
        mov (8|M0)               r10.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@5}
        mov (8|M0)               r3.0<1>:b     r[a0.0]<1,0>:b                   {F@3}
        bfn.0xF8 (8|M0)          r29.0<1>:ud   r23.0<1;0>:ud     r45.7<0;0>:ud     r29.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r9.0<1>:f     r24.0<1;1,0>:d                   {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r27.0<1>:f      
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               acc1.0<1>:f   r71.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@3}
        shr (8|M0)               r24.0<1>:ud   r14.0<1;1,0>:ud   22:w               {F@3}
        mov (8|M0)               r7.0<4>:ub    r3.0<1;1,0>:ub                   {I@4}
        add (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r12.0<1>:f    r21.0<1;1,0>:d                   {Compacted,I@4}
        shr (8|M0)               r32.0<1>:ud   r14.0<1;1,0>:ud   14:w              
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r70.0<1;0>:f      r9.0<1>:f       
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    48:w               {Compacted,I@4}
        mov (8|M0)               r8.0<1>:f     r7.0<4;1,0>:b                    {I@4}
        shr (8|M0)               acc2.0<1>:ud  r19.0<1;1,0>:ud   24:w              
        shr (8|M0)               r28.0<1>:ud   r14.0<1;1,0>:ud   6:w              
        mov (8|M0)               r20.0<1>:f    r29.0<1;1,0>:d                   {Compacted,I@5}
        shr (8|M0)               r10.0<1>:ud   r19.0<1;1,0>:ud   16:w               {F@5}
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    48:w               {Compacted,I@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r69.0<1;0>:f      r12.0<1>:f       {F@4}
        bfn.0xF8 (8|M0)          r24.0<1>:ud   acc2.0<1;0>:ud    r45.7<0;0>:ud     r24.0<1>:ud      {I@5} // s0&s1|s2
        shr (8|M0)               acc2.0<1>:ud  r19.0<1;1,0>:ud   8:w              
        mul (8|M0)               r6.0<1>:f     r5.5<0;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@3}
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r10.0<1;0>:ud     r45.7<0;0>:ud     r32.0<1>:ud      {I@4} // s0&s1|s2
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r68.0<1;0>:f      r20.0<1>:f       {F@3}
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    -32:w               {Compacted,I@4}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        bfn.0xF8 (8|M0)          r28.0<1>:ud   acc2.0<1;0>:ud    r45.7<0;0>:ud     r28.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r6.0<1>:f        {F@2}
        add (8|M0)               a0.0<1>:uw    r85.0<2;1,0>:uw   0xAE0:uw              {A@1}
        mov (8|M0)               r2.0<1>:f     r24.0<1;1,0>:d                   {Compacted,I@5}
        shl (8|M0)               r25.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r12.0<1>:f    r32.0<1;1,0>:d                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,F@2}
        shr (8|M0)               acc2.0<1>:ud  r19.0<1;1,0>:ud   28:w              
        shr (8|M0)               r29.0<1>:ud   r14.0<1;1,0>:ud   26:w              
        shr (8|M0)               r24.0<1>:ud   r14.0<1;1,0>:ud   18:w              
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    48:w               {Compacted,I@5}
        mov (8|M0)               r8.0<1>:b     r[a0.0]<1,0>:b                  
        mov (8|M0)               r16.0<1>:f    r28.0<1;1,0>:d                   {Compacted,I@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r12.0<1>:f       {F@3}
        shr (8|M0)               r21.0<1>:ud   r14.0<1;1,0>:ud   10:w              
        shr (8|M0)               r15.0<1>:ud   r19.0<1;1,0>:ud   20:w              
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r25.0<1>:ud   r19.0<1;0>:ud     r45.7<0;0>:ud     r25.0<1>:ud      {I@5} // s0&s1|s2
        mov (8|M0)               r6.0<4>:ub    r8.0<1;1,0>:ub                   {I@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r16.0<1>:f       {F@2}
        bfn.0xEA (8|M0)          r3.0<1>:ud    acc2.0<1;0>:ud    r29.0<1;0>:ud     r45.6<0>:ud      // s0|s1&s2
        shr (8|M0)               acc2.0<1>:ud  r19.0<1;1,0>:ud   12:w              
        shr (8|M0)               r20.0<1>:ud   r14.0<1;1,0>:ud   2:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r24.0<1>:ud   r15.0<1;0>:ud     r45.7<0;0>:ud     r24.0<1>:ud      {I@7} // s0&s1|s2
        add (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (8|M0)               r7.0<1>:f     r6.0<4;1,0>:b                    {I@7}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     -32:w               {Compacted,I@7}
        add (8|M0)               a0.0<1>:uw    r86.0<2;1,0>:uw   0xAE0:uw              {A@1}
        shr (8|M0)               r11.0<1>:ud   r19.0<1;1,0>:ud   4:w              
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r21.0<1>:ud   acc2.0<1;0>:ud    r45.7<0;0>:ud     r21.0<1>:ud      {I@7} // s0&s1|s2
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (8|M0)               r17.0<1>:f    r25.0<1;1,0>:d                   {Compacted,I@7}
        mul (8|M0)               r18.0<1>:f    r5.5<0;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mov (8|M0)               r7.0<1>:f     r3.0<1;1,0>:d                    {Compacted,I@6}
        bfn.0xF8 (8|M0)          r20.0<1>:ud   r11.0<1;0>:ud     r45.7<0;0>:ud     r20.0<1>:ud      {I@3} // s0&s1|s2
        mov (8|M0)               r6.0<1>:b     r[a0.0]<1,0>:b                  
        add (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r12.0<1>:f    r24.0<1;1,0>:d                   {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r17.0<1>:f       {F@4}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               acc2.0<1>:f   r83.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,F@3}
        add (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r18.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r82.0<1;0>:f      r12.0<1>:f       {F@4}
        mov (8|M0)               r8.0<4>:ub    r6.0<1;1,0>:ub                   {I@3}
        mov (8|M0)               r9.0<1>:f     r21.0<1;1,0>:d                   {Compacted,I@3}
        mov (8|M0)               r13.0<1>:f    r20.0<1;1,0>:d                   {Compacted,I@2}
        mov (8|M0)               r11.0<1>:f    r8.0<4;1,0>:b                    {I@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r81.0<1;0>:f      r9.0<1>:f        {F@3}
        mul (8|M0)               r15.0<1>:f    r5.5<0;1,0>:f     r11.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r80.0<1;0>:f      r13.0<1>:f      
(W)     mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted}
        mad (8|M0)               r3.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r15.0<1>:f       {F@3}
// sub_group_reduce_add: the eight lanes' sums halved in place to one value in r89.
(W)     mov (4|M0)               r16.0<1>:ud   r3.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r6.0<1>:f     r3.0<1;1,0>:f     r16.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r89.0<1>:f    r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
// Lane 0 alone stores.
(~f0.1) goto (8|M0)                          L5456                  L5456                
L5408:
// store.slm.d32x1t: gates[stream][first + r] at stream * 128 + (first + r) * 4.
(W)     bfn.0xF8 (1|M0)          r2.0<1>:ud    r45.1<0;0>:ud     r46.1<0;0>:ud     r88.0<0>:ud      // s0&s1|s2
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r45.3<0;1,0>:d    r3.0<0;1,0>:d    {Compacted,I@1}
(W)     send.slm (1|M0)          null     r6      r89:1   0x0            0x02008504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32x1t.a32
L5456:
        join (8|M0)                          L9504                                
// The second row of the pair, as the first (sum r91).
L5472:
(W)     or (1|M0)                r88.1<1>:d    r88.0<0;1,0>:d    1:w               {Compacted}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
(W)     add3 (1|M0)              r2.0<1>:d     r45.2<0;0>:d      r46.0<0;0>:d      r88.1<0>:d       {I@2}
        add (8|M0)               a0.0<1>:uw    r47.0<2;1,0>:uw   0xB40:uw              {A@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xD4:uw              {I@2}
(W)     mach (1|M0)              r9.0<1>:ud    r2.0<0;1,0>:ud    0xD4:ud              {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r8.0<0;1,0>:ud    r45.4<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$0.src}
(W)     addc (1|M0)              r7.0<1>:ud    r3.0<0;1,0>:ud    0xD0:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r3.1<1>:ud    r6.0<0;0>:ud      r9.0<0;0>:ud      r45.5<0>:ud      {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r3.0<0;1,0>:ud    0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r3.4<2>:d     r3.0<0;1,0>:d                   
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r11.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r3.3<2>:ud    r12.0<0;1,0>:ud   r3.1<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r3.5<2>:d     r3.1<0;1,0>:d                   
(W)     mov (2|M0)               r2.0<1>:ud    r3.2<1;1,0>:ud                   {I@2}
(W)     mov (2|M0)               r15.0<1>:ud   r3.4<1;1,0>:ud                   {I@2}
(W)     send.ugm (1|M0)          r13      r2      null:0  0x0            0x0220D580           {A@2,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r16      r15     null:0  0x0            0x0240E580           {A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r20.0<1>:ud   r3.0<0;1,0>:ud    0xC0:ud              {AccWrEn}
(W)     mov (1|M0)               r22.0<2>:f    r7.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r24.0<2>:f    r20.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r24.1<2>:ud   r21.0<0;1,0>:ud   r3.1<0;1,0>:ud   {I@1}
(W)     add (1|M0)               r22.1<2>:ud   r10.0<0;1,0>:ud   r3.1<0;1,0>:ud  
(W)     send.ugm (1|M0)          r90      r24     null:0  0x0            0x0210B580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     send.ugm (1|M0)          r10      r22     null:0  0x0            0x04100B80           {A@1,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
        shr (8|M0)               r12.0<1>:ud   r13.0<1;1,0>:ud   20:w               {$1.dst}
        shr (8|M0)               r9.0<1>:ud    r13.0<1;1,0>:ud   12:w              
        shr (8|M0)               acc0.0<1>:ud  r16.0<1;1,0>:ud   24:w               {$2.dst}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@3}
        shr (8|M0)               r8.0<1>:ud    r13.0<1;1,0>:ud   4:w              
        shr (8|M0)               acc2.0<1>:ud  r16.0<1;1,0>:ud   16:w              
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc0.0<1;0>:ud    r45.7<0;0>:ud     r12.0<1>:ud      {I@4} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r16.0<1;1,0>:ud   8:w              
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc2.0<1;0>:ud    r45.7<0;0>:ud     r9.0<1>:ud       {I@4} // s0&s1|s2
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,I@4}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r45.7<0;0>:ud     r8.0<1>:ud       {I@3} // s0&s1|s2
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     -32:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r22.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@3}
        shl (8|M0)               r6.0<1>:d     r13.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r20.0<1>:b    r[a0.0]<1,0>:b                   {$3.dst}
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     -32:w               {Compacted,I@4}
        mov (8|M0)               r21.0<1>:f    r9.0<1;1,0>:d                    {Compacted,I@4}
        mul (8|M0)               acc0.0<1>:f   r75.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,F@2}
        shr (8|M0)               r29.0<1>:ud   r13.0<1;1,0>:ud   16:w              
        shr (8|M0)               r26.0<1>:ud   r16.0<1;1,0>:ud   28:w              
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted,I@5}
        mov (8|M0)               r24.0<4>:ub   r20.0<1;1,0>:ub                  {I@5}
        mov (8|M0)               r25.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r21.0<1>:f       {F@3}
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   24:w              
        shr (8|M0)               r23.0<1>:ud   r16.0<1;1,0>:ud   20:w              
        shr (8|M0)               r12.0<1>:ud   r13.0<1;1,0>:ud   8:w              
        and (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r16.0<1;0>:ud     r45.7<0;0>:ud     r6.0<1>:ud       {I@6} // s0&s1|s2
        mad (8|M0)               r15.0<1>:f    acc0.0<1;0>:f     r73.0<1;0>:f      r25.0<1>:f       {F@2}
        bfn.0xEA (8|M0)          r2.0<1>:ud    r26.0<1;0>:ud     acc2.0<1;0>:ud    r45.6<0>:ud      // s0|s1&s2
        shr (8|M0)               acc2.0<1>:ud  r16.0<1;1,0>:ud   12:w              
(W)     mov (1|M0)               r5.5<1>:f     r10.0<0;1,0>:hf                  {$4.dst}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        mov (8|M0)               r11.0<1>:f    r24.0<4;1,0>:b                   {I@7}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@6}
        bfn.0xF8 (8|M0)          r29.0<1>:ud   r23.0<1;0>:ud     r45.7<0;0>:ud     r29.0<1>:ud      {I@6} // s0&s1|s2
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     -32:w               {Compacted,I@6}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     -32:w               {Compacted,I@6}
        add (8|M0)               a0.0<1>:uw    r76.0<2;1,0>:uw   0xB40:uw              {A@1}
        shr (8|M0)               acc0.0<1>:ud  r16.0<1;1,0>:ud   4:w               {A@3}
        and (8|M0)               r8.0<1>:d     r13.0<1;1,0>:d    48:w               {Compacted}
        mul (8|M0)               r27.0<1>:f    r5.5<0;1,0>:f     r11.0<1;1,0>:f   {Compacted,F@1}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   acc2.0<1;0>:ud    r45.7<0;0>:ud     r12.0<1>:ud      {I@7} // s0&s1|s2
        add (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (8|M0)               r28.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@7}
        mov (8|M0)               r11.0<1>:f    r2.0<1;1,0>:d                    {Compacted,I@6}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r45.7<0;0>:ud     r8.0<1>:ud       {I@3} // s0&s1|s2
        mov (8|M0)               r10.0<1>:b    r[a0.0]<1,0>:b                  
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r21.0<1>:f    r29.0<1;1,0>:d                   {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   r15.0<1;0>:f      r72.0<1;0>:f      r28.0<1>:f       {Compacted,A@3}
        mul (8|M0)               acc1.0<1>:f   r63.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,F@3}
        shr (8|M0)               r29.0<1>:ud   r13.0<1;1,0>:ud   22:w               {F@3}
        shr (8|M0)               acc2.0<1>:ud  r17.0<1;1,0>:ud   24:w              
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     -32:w               {Compacted}
        mov (8|M0)               r24.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@4}
        shr (8|M0)               r28.0<1>:ud   r13.0<1;1,0>:ud   14:w               {F@3}
        mad (8|M0)               acc0.0<1>:f   r46.2<0;0>:f      acc0.0<1;0>:f     r27.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r21.0<1>:f      
        and (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    48:w               {Compacted,I@4}
        mov (8|M0)               r9.0<4>:ub    r10.0<1;1,0>:ub                 
        shr (8|M0)               r25.0<1>:ud   r13.0<1;1,0>:ud   6:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        mov (8|M0)               r20.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@6}
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@5}
        shr (8|M0)               r11.0<1>:ud   r17.0<1;1,0>:ud   16:w               {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r61.0<1;0>:f      r24.0<1>:f       {F@4}
        bfn.0xF8 (8|M0)          r29.0<1>:ud   acc2.0<1;0>:ud    r45.7<0;0>:ud     r29.0<1>:ud      {I@6} // s0&s1|s2
        mov (8|M0)               r7.0<1>:f     r9.0<4;1,0>:b                    {I@6}
        add (8|M0)               a0.0<1>:uw    r77.0<2;1,0>:uw   0xB40:uw              {A@1}
        shl (8|M0)               r22.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r17.0<1;1,0>:ud   8:w              
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r28.0<1>:ud   r11.0<1;0>:ud     r45.7<0;0>:ud     r28.0<1>:ud      {I@6} // s0&s1|s2
        mad (8|M0)               r36.0<1>:f    acc1.0<1;0>:f     r60.0<1;0>:f      r20.0<1>:f       {F@3}
        add (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    -32:w               {Compacted,I@6}
        mul (8|M0)               acc1.0<1>:f   r5.5<0;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    48:w               {Compacted,I@5}
        mov (8|M0)               r8.0<1>:b     r[a0.0]<1,0>:b                  
        bfn.0xF8 (8|M0)          r25.0<1>:ud   acc2.0<1;0>:ud    r45.7<0;0>:ud     r25.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mad (8|M0)               r3.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r36.0<1>:f       {F@2}
        mov (8|M0)               r2.0<1>:f     r29.0<1;1,0>:d                   {Compacted,I@5}
        shr (8|M0)               r32.0<1>:ud   r13.0<1;1,0>:ud   26:w              
        shr (8|M0)               r27.0<1>:ud   r17.0<1;1,0>:ud   28:w              
        bfn.0xF8 (8|M0)          r22.0<1>:ud   r17.0<1;0>:ud     r45.7<0;0>:ud     r22.0<1>:ud      {I@6} // s0&s1|s2
        add (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mov (8|M0)               r9.0<1>:f     r28.0<1;1,0>:d                   {Compacted,I@5}
        mov (8|M0)               r6.0<4>:ub    r8.0<1;1,0>:ub                  
        shr (8|M0)               r29.0<1>:ud   r13.0<1;1,0>:ud   18:w               {F@2}
        mul (8|M0)               acc2.0<1>:f   r51.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted}
        shr (8|M0)               r24.0<1>:ud   r13.0<1;1,0>:ud   10:w              
        shr (8|M0)               r15.0<1>:ud   r17.0<1;1,0>:ud   20:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (8|M0)               r12.0<1>:f    r25.0<1;1,0>:d                   {Compacted,I@7}
        mov (8|M0)               r11.0<1>:f    r6.0<4;1,0>:b                    {I@6}
        and (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    48:w               {Compacted,I@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r9.0<1>:f        {F@4}
        add (8|M0)               a0.0<1>:uw    r78.0<2;1,0>:uw   0xB40:uw              {A@1}
        bfn.0xEA (8|M0)          r6.0<1>:ud    r27.0<1;0>:ud     r32.0<1;0>:ud     r45.6<0>:ud      {F@2} // s0|s1&s2
        shr (8|M0)               r21.0<1>:ud   r13.0<1;1,0>:ud   2:w              
        shr (8|M0)               r7.0<1>:ud    r17.0<1;1,0>:ud   12:w              
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    48:w               {Compacted,I@7}
        mov (8|M0)               r20.0<1>:f    r22.0<1;1,0>:d                   {Compacted,I@7}
        bfn.0xF8 (8|M0)          r29.0<1>:ud   r15.0<1;0>:ud     r45.7<0;0>:ud     r29.0<1>:ud      {I@6} // s0&s1|s2
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r49.0<1;0>:f      r12.0<1>:f      
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     -32:w               {Compacted,I@5}
        shr (8|M0)               acc0.0<1>:ud  r17.0<1;1,0>:ud   4:w              
        mul (8|M0)               r30.0<1>:f    r5.5<0;1,0>:f     r11.0<1;1,0>:f   {Compacted}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    48:w               {Compacted,I@6}
        mov (8|M0)               r9.0<1>:b     r[a0.0]<1,0>:b                   {F@4}
        bfn.0xF8 (8|M0)          r24.0<1>:ud   r7.0<1;0>:ud      r45.7<0;0>:ud     r24.0<1>:ud      {I@6} // s0&s1|s2
        add (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    -32:w               {Compacted,I@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r20.0<1>:f       {F@3}
        mov (8|M0)               r10.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@6}
        bfn.0xF8 (8|M0)          r21.0<1>:ud   acc0.0<1;0>:ud    r45.7<0;0>:ud     r21.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (8|M0)               r12.0<1>:f    r29.0<1;1,0>:d                   {Compacted,I@3}
        mad (8|M0)               acc0.0<1>:f   r3.0<1;0>:f       acc2.0<1;0>:f     r30.0<1>:f       {Compacted,A@2}
        mul (8|M0)               acc1.0<1>:f   r59.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@3}
        shr (8|M0)               r29.0<1>:ud   r14.0<1;1,0>:ud   20:w               {F@3}
        mov (8|M0)               r3.0<4>:ub    r9.0<1;1,0>:ub                   {F@2}
        shr (8|M0)               r32.0<1>:ud   r14.0<1;1,0>:ud   12:w              
        add (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    -32:w               {Compacted}
        mov (8|M0)               r8.0<1>:f     r24.0<1;1,0>:d                   {Compacted,I@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r12.0<1>:f      
        and (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    48:w               {Compacted,I@4}
        mov (8|M0)               r11.0<1>:f    r3.0<4;1,0>:b                    {I@4}
        shr (8|M0)               acc2.0<1>:ud  r18.0<1;1,0>:ud   24:w              
        shr (8|M0)               r28.0<1>:ud   r14.0<1;1,0>:ud   4:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    48:w               {Compacted,I@6}
        mov (8|M0)               r20.0<1>:f    r21.0<1;1,0>:d                   {Compacted,I@6}
        shr (8|M0)               r10.0<1>:ud   r18.0<1;1,0>:ud   16:w               {F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r57.0<1;0>:f      r8.0<1>:f        {F@4}
        bfn.0xF8 (8|M0)          r29.0<1>:ud   acc2.0<1;0>:ud    r45.7<0;0>:ud     r29.0<1>:ud      {I@6} // s0&s1|s2
        add (8|M0)               a0.0<1>:uw    r79.0<2;1,0>:uw   0xB40:uw              {A@1}
        shl (8|M0)               r25.0<1>:d    r14.0<1;1,0>:d    4:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r18.0<1;1,0>:ud   8:w              
        mul (8|M0)               r6.0<1>:f     r5.5<0;1,0>:f     r11.0<1;1,0>:f   {Compacted,F@3}
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r10.0<1;0>:ud     r45.7<0;0>:ud     r32.0<1>:ud      {I@6} // s0&s1|s2
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r56.0<1;0>:f      r20.0<1>:f       {F@3}
        add (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    -32:w               {Compacted,I@6}
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    48:w               {Compacted,I@5}
        mov (8|M0)               r8.0<1>:b     r[a0.0]<1,0>:b                   {F@3}
        bfn.0xF8 (8|M0)          r28.0<1>:ud   acc2.0<1;0>:ud    r45.7<0;0>:ud     r28.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r6.0<1>:f        {F@2}
        mov (8|M0)               r2.0<1>:f     r29.0<1;1,0>:d                   {Compacted,I@5}
        shr (8|M0)               acc2.0<1>:ud  r18.0<1;1,0>:ud   28:w              
        shr (8|M0)               r24.0<1>:ud   r14.0<1;1,0>:ud   16:w              
        bfn.0xF8 (8|M0)          r25.0<1>:ud   r18.0<1;0>:ud     r45.7<0;0>:ud     r25.0<1>:ud      {I@6} // s0&s1|s2
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mov (8|M0)               r9.0<1>:f     r32.0<1;1,0>:d                   {Compacted,I@5}
        mov (8|M0)               r6.0<4>:ub    r8.0<1;1,0>:ub                   {F@3}
        mul (8|M0)               acc1.0<1>:f   r67.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,F@2}
        shr (8|M0)               r8.0<1>:ud    r14.0<1;1,0>:ud   24:w              
        shr (8|M0)               r21.0<1>:ud   r14.0<1;1,0>:ud   8:w              
        shr (8|M0)               r15.0<1>:ud   r18.0<1;1,0>:ud   20:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    48:w               {Compacted,I@7}
        add (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (8|M0)               r12.0<1>:f    r28.0<1;1,0>:d                   {Compacted,I@7}
        mov (8|M0)               r3.0<1>:f     r6.0<4;1,0>:b                    {I@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r66.0<1;0>:f      r9.0<1>:f        {F@4}
        add (8|M0)               a0.0<1>:uw    r84.0<2;1,0>:uw   0xB40:uw              {A@1}
        bfn.0xEA (8|M0)          r6.0<1>:ud    acc2.0<1;0>:ud    r8.0<1;0>:ud      r45.6<0>:ud      {A@2} // s0|s1&s2
        shr (8|M0)               acc2.0<1>:ud  r18.0<1;1,0>:ud   12:w              
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r24.0<1>:ud   r15.0<1;0>:ud     r45.7<0;0>:ud     r24.0<1>:ud      {I@6} // s0&s1|s2
        mov (8|M0)               r20.0<1>:f    r25.0<1;1,0>:d                   {Compacted,I@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r65.0<1;0>:f      r12.0<1>:f      
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     -32:w               {Compacted,I@4}
        shr (8|M0)               r23.0<1>:ud   r18.0<1;1,0>:ud   4:w              
        and (8|M0)               r29.0<1>:d    r14.0<1;1,0>:d    48:w               {Compacted}
        mul (8|M0)               r27.0<1>:f    r5.5<0;1,0>:f     r3.0<1;1,0>:f    {Compacted}
        bfn.0xF8 (8|M0)          r21.0<1>:ud   acc2.0<1;0>:ud    r45.7<0;0>:ud     r21.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r64.0<1;0>:f      r20.0<1>:f       {F@3}
        mov (8|M0)               r10.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@5}
        mov (8|M0)               r3.0<1>:b     r[a0.0]<1,0>:b                   {F@3}
        bfn.0xF8 (8|M0)          r29.0<1>:ud   r23.0<1;0>:ud     r45.7<0;0>:ud     r29.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r9.0<1>:f     r24.0<1;1,0>:d                   {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r27.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r71.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@3}
        shr (8|M0)               r24.0<1>:ud   r14.0<1;1,0>:ud   22:w               {F@3}
        mov (8|M0)               r7.0<4>:ub    r3.0<1;1,0>:ub                   {I@4}
        add (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r12.0<1>:f    r21.0<1;1,0>:d                   {Compacted,I@4}
        shr (8|M0)               r32.0<1>:ud   r14.0<1;1,0>:ud   14:w              
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r70.0<1;0>:f      r9.0<1>:f       
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    48:w               {Compacted,I@4}
        mov (8|M0)               r8.0<1>:f     r7.0<4;1,0>:b                    {I@4}
        shr (8|M0)               acc2.0<1>:ud  r19.0<1;1,0>:ud   24:w              
        shr (8|M0)               r28.0<1>:ud   r14.0<1;1,0>:ud   6:w              
        mov (8|M0)               r20.0<1>:f    r29.0<1;1,0>:d                   {Compacted,I@5}
        shr (8|M0)               r10.0<1>:ud   r19.0<1;1,0>:ud   16:w               {F@5}
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    48:w               {Compacted,I@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r69.0<1;0>:f      r12.0<1>:f       {F@4}
        bfn.0xF8 (8|M0)          r24.0<1>:ud   acc2.0<1;0>:ud    r45.7<0;0>:ud     r24.0<1>:ud      {I@5} // s0&s1|s2
        shr (8|M0)               acc2.0<1>:ud  r19.0<1;1,0>:ud   8:w              
        mul (8|M0)               r6.0<1>:f     r5.5<0;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@3}
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r10.0<1;0>:ud     r45.7<0;0>:ud     r32.0<1>:ud      {I@4} // s0&s1|s2
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r68.0<1;0>:f      r20.0<1>:f       {F@3}
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    -32:w               {Compacted,I@4}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        bfn.0xF8 (8|M0)          r28.0<1>:ud   acc2.0<1;0>:ud    r45.7<0;0>:ud     r28.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r6.0<1>:f        {F@2}
        add (8|M0)               a0.0<1>:uw    r85.0<2;1,0>:uw   0xB40:uw              {A@1}
        mov (8|M0)               r2.0<1>:f     r24.0<1;1,0>:d                   {Compacted,I@5}
        shl (8|M0)               r25.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r12.0<1>:f    r32.0<1;1,0>:d                   {Compacted,I@4}
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,F@2}
        shr (8|M0)               acc2.0<1>:ud  r19.0<1;1,0>:ud   28:w              
        shr (8|M0)               r29.0<1>:ud   r14.0<1;1,0>:ud   26:w              
        shr (8|M0)               r24.0<1>:ud   r14.0<1;1,0>:ud   18:w              
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    48:w               {Compacted,I@5}
        mov (8|M0)               r8.0<1>:b     r[a0.0]<1,0>:b                  
        mov (8|M0)               r16.0<1>:f    r28.0<1;1,0>:d                   {Compacted,I@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r12.0<1>:f       {F@3}
        shr (8|M0)               r21.0<1>:ud   r14.0<1;1,0>:ud   10:w              
        shr (8|M0)               r15.0<1>:ud   r19.0<1;1,0>:ud   20:w              
        and (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (8|M0)          r25.0<1>:ud   r19.0<1;0>:ud     r45.7<0;0>:ud     r25.0<1>:ud      {I@5} // s0&s1|s2
        mov (8|M0)               r6.0<4>:ub    r8.0<1;1,0>:ub                   {I@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r53.0<1;0>:f      r16.0<1>:f       {F@2}
        bfn.0xEA (8|M0)          r3.0<1>:ud    acc2.0<1;0>:ud    r29.0<1;0>:ud     r45.6<0>:ud      // s0|s1&s2
        shr (8|M0)               acc2.0<1>:ud  r19.0<1;1,0>:ud   12:w              
        shr (8|M0)               r20.0<1>:ud   r14.0<1;1,0>:ud   2:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r24.0<1>:ud   r15.0<1;0>:ud     r45.7<0;0>:ud     r24.0<1>:ud      {I@7} // s0&s1|s2
        add (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (8|M0)               r7.0<1>:f     r6.0<4;1,0>:b                    {I@7}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     -32:w               {Compacted,I@7}
        add (8|M0)               a0.0<1>:uw    r86.0<2;1,0>:uw   0xB40:uw              {A@1}
        shr (8|M0)               r11.0<1>:ud   r19.0<1;1,0>:ud   4:w              
        and (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r21.0<1>:ud   acc2.0<1;0>:ud    r45.7<0;0>:ud     r21.0<1>:ud      {I@7} // s0&s1|s2
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (8|M0)               r17.0<1>:f    r25.0<1;1,0>:d                   {Compacted,I@7}
        mul (8|M0)               r18.0<1>:f    r5.5<0;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@2}
        mov (8|M0)               r7.0<1>:f     r3.0<1;1,0>:d                    {Compacted,I@6}
        bfn.0xF8 (8|M0)          r20.0<1>:ud   r11.0<1;0>:ud     r45.7<0;0>:ud     r20.0<1>:ud      {I@3} // s0&s1|s2
        mov (8|M0)               r6.0<1>:b     r[a0.0]<1,0>:b                  
        add (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r12.0<1>:f    r24.0<1;1,0>:d                   {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r52.0<1;0>:f      r17.0<1>:f       {F@4}
        mul (8|M0)               acc2.0<1>:f   r83.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,F@3}
        add (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r18.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r82.0<1;0>:f      r12.0<1>:f       {F@4}
        mov (8|M0)               r8.0<4>:ub    r6.0<1;1,0>:ub                   {I@3}
        mov (8|M0)               r9.0<1>:f     r21.0<1;1,0>:d                   {Compacted,I@3}
        mov (8|M0)               r13.0<1>:f    r20.0<1;1,0>:d                   {Compacted,I@2}
        mov (8|M0)               r11.0<1>:f    r8.0<4;1,0>:b                    {I@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r81.0<1;0>:f      r9.0<1>:f        {F@3}
        mul (8|M0)               r15.0<1>:f    r5.5<0;1,0>:f     r11.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r80.0<1;0>:f      r13.0<1>:f      
(W)     mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted}
        mad (8|M0)               r3.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r15.0<1>:f       {F@3}
(W)     mov (4|M0)               r16.0<1>:ud   r3.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r6.0<1>:f     r3.0<1;1,0>:f     r16.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r91.0<1>:f    r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L9432                  L9432                
L9384:
(W)     bfn.0xF8 (1|M0)          r2.0<1>:ud    r45.1<0;0>:ud     r46.1<0;0>:ud     r88.1<0>:ud      // s0&s1|s2
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r45.3<0;1,0>:d    r3.0<0;1,0>:d    {Compacted,I@1}
(W)     send.slm (1|M0)          null     r6      r91:1   0x0            0x02008504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L9432:
        join (8|M0)                          L9504                                
L9448:
// Loop while r + 1 < 7; r += 2.
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r88.1<0;1,0>:ud   0x7:uw             
(~f0.0) goto (8|M0)                          L9504                  L9504                
L9480:
(W)     add (1|M0)               r88.0<1>:d    r88.0<0;1,0>:d    2:w               {Compacted}
(W)     jmpi                                 L1440                                
L9504:
        join (8|M0)                          L9520                                
L9520:
// SLM fence and workgroup barrier: every subgroup's gates are written.
(W)     send.slm (1|M0)          r2       r44     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r44.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// Items 0..31 mix value c = c0 + id; the rest leave.
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x20:uw             
(~f1.1) goto (8|M0)                          L12536                  L12536                
// load.slm.d32 of gates[s][id] for the four streams, load.ugm.d32 of residual[s][c] and w[s][c], the norms
// (load.ugm.d32x4t, uniform); sigmoid as 1 / (1 + exp(-gate)) with exp clamped at +-105 and the IEEE division
// sequence.
L9640:
        or (8|M0)                r8.0<1>:d     r45.0<0;1,0>:d    r1.0<1;1,0>:uw  
(W)     shl (1|M0)               r5.5<1>:d     r5.4<0;1,0>:d     1:w              
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        add (8|M0)               r10.0<1>:d    r5.4<0;1,0>:d     r8.0<1;1,0>:d    {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (8|M0)               r9.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$0.src}
        addc (8|M0)              r7.0<1>:ud    r2.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        shl (8|M0)               r26.0<1>:w    r1.0<1;1,0>:w     2:w              
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@5}
        add (8|M0)               r13.0<1>:d    r5.5<0;1,0>:d     r8.0<1;1,0>:d    {Compacted}
        shr (8|M0)               r18.0<1>:ud   r8.0<1;1,0>:ud    30:w              
        mad (8|M0)               r22.0<1>:d    r8.0<1;0>:d       r5.4<0;0>:d       3:w              
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.0<1>:ud    r26.0<1;1,0>:uw                  {I@7}
        addc (8|M0)              r15.0<1>:ud   r9.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        shl (8|M0)               r16.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@7}
        shr (8|M0)               r34.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r32.1<2>:ud   r14.0<1;0>:ud     r10.0<1;0>:ud     r4.5<0>:ud       {I@5}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        or (8|M0)                r13.0<1>:d    r26.0<1;1,0>:uw   128:w              
        mov (8|M0)               r32.0<2>:d    r12.0<1;1,0>:d                  
        send.slm (8|M0)          r12      r8      null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        addc (8|M0)              r19.0<1>:ud   r16.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r36.1<2>:ud   r17.0<1;0>:ud     r10.0<1;0>:ud     r4.7<0>:ud      
        mov (8|M0)               r36.0<2>:d    r15.0<1;1,0>:d                  
        send.slm (8|M0)          r15      r13     null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r17.0<1>:d    r26.0<1;1,0>:uw   256:w              
        add3 (8|M0)              r20.1<2>:ud   r6.0<1;0>:ud      r18.0<1;0>:ud     r4.5<0>:ud      
        shl (8|M0)               r9.0<1>:d     r22.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r20.0<2>:d    r3.0<1;1,0>:d                   
        addc (8|M0)              r25.0<1>:ud   r16.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        send.slm (8|M0)          r8       r17     null:0  0x0            0x02100500           {A@6,$9} // wr:1+0, rd:1; load.slm.d32.a32
        send.ugm (8|M0)          r27      r20     null:0  0x0            0x04100580           {A@2,$10} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (2|M0)               r23.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r20.1<2>:ud   r24.0<1;0>:ud     r34.0<1;0>:ud     r4.5<0>:ud       {$10.src}
        addc (8|M0)              r3.0<1>:ud    r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r20.0<2>:d    r19.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r28      r23     null:0  0x0            0x0210B580           {$12} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        sync.nop                             null                             {Compacted,$12.src}
        send.ugm (8|M0)          r23      r20     null:0  0x0            0x04100580           {A@1,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r30.1<2>:ud   r11.0<1;0>:ud     r18.0<1;0>:ud     r4.7<0>:ud      
        shr (8|M0)               r22.0<1>:ud   r22.0<1;1,0>:ud   30:w              
        mul (8|M0)               acc2.0<1>:f   r12.0<1;1,0>:f    -1.442695e+00:f               {$7.dst}
        mov (8|M0)               r30.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r9.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        or (8|M0)                r20.0<1>:d    r26.0<1;1,0>:uw   384:w               {$13.src}
        send.ugm (8|M0)          r29      r32     null:0  0x0            0x04100580           {$14} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r16      r30     null:0  0x0            0x04100580           {A@4,$15} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (1|M0)               r5.5<1>:f     0xBF317200:f                              
        mul (8|M0)               acc3.0<1>:f   r15.0<1;1,0>:f    -1.442695e+00:f               {$8.dst}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r32.1<2>:ud   r7.0<1;0>:ud      r22.0<1;0>:ud     r4.5<0>:ud       {I@4}
        add3 (8|M0)              r30.1<2>:ud   r6.0<1;0>:ud      r34.0<1;0>:ud     r4.7<0>:ud       {$15.src}
        mov (8|M0)               r32.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r30.0<2>:d    r25.0<1;1,0>:d                  
        rndz (8|M0)              r3.0<1>:f     acc2.0<1;1,0>:f                  {Compacted,I@2}
        send.slm (8|M0)          r7       r20     null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r9       r30     null:0  0x0            0x04100580           {$1} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (1|M0)               r5.6<1>:f     0xB5BFBE8E:f                              
        add3 (8|M0)              r38.1<2>:ud   r10.0<1;0>:ud     r22.0<1;0>:ud     r4.7<0>:ud      
        mad (8|M0)               acc0.0<1>:f   -r12.0<1;0>:f     r3.0<1;0>:f       r5.5<0>:f        {Compacted,F@2}
        rndz (8|M0)              r30.0<1>:f    acc3.0<1;1,0>:f                  {Compacted,$1.src}
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     -1.442695e+00:f               {$9.dst}
        mov (8|M0)               r38.0<2>:d    r11.0<1;1,0>:d                  
        mad (8|M0)               acc2.0<1>:f   -r15.0<1;0>:f     r30.0<1;0>:f      r5.5<0>:f        {Compacted,F@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r5.6<0>:f        {Compacted}
        rndz (8|M0)              r22.0<1>:f    acc1.0<1;1,0>:f                  {Compacted,I@2}
        send.ugm (8|M0)          r14      r36     null:0  0x0            0x04100580           {$2} // wr:2+0, rd:1; load.ugm.d32.a64
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r5.6<0>:f        {Compacted}
        mul (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f               {I@1}
        mad (8|M0)               acc0.0<1>:f   -r8.0<1;0>:f      r22.0<1;0>:f      r5.5<0>:f        {Compacted,F@3}
        send.ugm (8|M0)          r19      r32     null:0  0x0            0x04100580           {$3} // wr:2+0, rd:1; load.ugm.d32.a64
        math.exp (8|M0)          r21.0<1>:f    r3.0<1;1,0>:f                    {$4}
        mul (8|M0)               acc2.0<1>:f   r7.0<1;1,0>:f     -1.442695e+00:f               {$0.dst}
        mul (8|M0)               r20.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,$3.src}
        math.exp (8|M0)          r32.0<1>:f    r11.0<1;1,0>:f                   {@4,$5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r5.6<0>:f        {Compacted}
        send.ugm (8|M0)          r6       r38     null:0  0x0            0x04100580           {$6} // wr:2+0, rd:1; load.ugm.d32.a64
        cmp (8|M0)    (gt)f1.1   null<1>:f     r12.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r33.0<1>:f    r30.0<1;1,0>:f                   {$7}
        rndz (8|M0)              r31.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        math.exp (8|M0)          r10.0<1>:f    r20.0<1;1,0>:f                   {@4,$8}
        mul (8|M0)               r13.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f0.1   null<1>:f     r12.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f1.0   null<1>:f     r15.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r17.0<1>:f    r22.0<1;1,0>:f                   {$9}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc0.0<1>:f   r21.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   -r7.0<1;0>:f      r31.0<1;0>:f      r5.5<0>:f        {Compacted,F@5}
        math.exp (8|M0)          r25.0<1>:f    r13.0<1;1,0>:f                   {@5,$11}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r8.0<1;1,0>:f     105.0:f              
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc2.0<1>:f   r33.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r21.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r31.0<1;0>:f      r5.6<0>:f        {Compacted}
(f1.1)  mov (8|M0)               r21.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.1   null<1>:f     r15.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc1.0<1>:f   r17.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$9.dst}
        add (8|M0)               r33.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r34.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
(~f0.1) sel (8|M0)               r13.0<1>:f    r21.0<1;1,0>:f    inf:f               {F@5}
(f1.0)  mov (8|M0)               r33.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r8.0<1;1,0>:f     -105.0:f              
        math.exp (8|M0)          r3.0<1>:f     r31.0<1;1,0>:f                   {$0}
        add (8|M0)               r17.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r11.0<1>:f    r34.0<1;1,0>:f                   {@5,$4}
(~f1.1) sel (8|M0)               r10.0<1>:f    r33.0<1;1,0>:f    inf:f               {F@3}
(f0.0)  mov (8|M0)               r17.0<1>:f    1.0:f                              
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r13.0<1;1,0>:d    2139095040:d               {F@2}
(W)     mov (1|M0)               r5.6<1>:f     0x4F800000:f                               {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r7.0<1;1,0>:f     105.0:f              
(~f1.0) sel (8|M0)               r15.0<1>:f    r17.0<1;1,0>:f    inf:f               {F@3}
        and (8|M0)    (eq)f1.0   r20.0<1>:d    r10.0<1;1,0>:d    2139095040:d               {F@1}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r11.0<1;1,0>:f   {Compacted,$0.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:f     r7.0<1;1,0>:f     -105.0:f              
(f1.1)  sel (8|M0)               r11.0<1>:f    r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {A@1}
        add (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r5.10<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(f0.1)  mov (8|M0)               r3.0<1>:f     1.0:f                              
(f1.1)  mov (8|M0)               r11.0<1>:f    0x2F800000:f                              
(~f0.0) sel (8|M0)               r8.0<1>:f     r3.0<1;1,0>:f     inf:f               {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r5.10<0;1,0>:uw                  {A@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted,F@1}
(W)     mov (1|M0)               r5.11<1>:hf   0x1:hf                             
        cmp (8|M0)    (eq)f1.0   null<1>:d     r20.0<1;1,0>:d    0:w              
(f1.1)  sel (8|M0)               r22.0<1>:f    r5.6<0;1,0>:f     1.0:f              
(f0.0)  sel (8|M0)               r7.0<1>:uw    r5.11<0;1,0>:uw   0x0:uw              {F@2}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r20.0<1;1,0>:ud   0x64000000:ud              {F@1}
        and (8|M0)    (eq)f0.0   r17.0<1>:d    r15.0<1;1,0>:d    2139095040:d              
        and (8|M0)    (eq)f0.1   null<1>:d     r13.0<1;1,0>:d    8388607:d              
(W)     mov (1|M0)               r3.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.0)  sel (8|M0)               r12.0<1>:uw   r5.11<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f1.0   r24.0<1>:d    r8.0<1;1,0>:d     2139095040:d              
(f1.1)  mov (8|M0)               r22.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f0.1)  sel (8|M0)               r21.0<1>:uw   r5.11<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    8388607:d              
(W)     mov (1|M0)               r3.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        and (8|M0)    (eq)f1.0   null<1>:d     r15.0<1;1,0>:d    8388607:d              
(f0.0)  sel (8|M0)               r30.0<1>:f    r5.6<0;1,0>:f     1.0:f              
(f1.1)  mov (8|M0)               r30.0<1>:f    0x2F800000:f                              
(W)     mov (1|M0)               f1.1<1>:uw    r3.1<0;1,0>:uw                   {A@1}
(f0.1)  sel (8|M0)               r25.0<1>:uw   r5.11<0;1,0>:uw   0x0:uw             
(f1.0)  sel (8|M0)               r32.0<1>:uw   r5.11<0;1,0>:uw   0x0:uw             
        cmp (8|M0)    (eq)f0.1   null<1>:d     r17.0<1;1,0>:d    0:w              
        and (8|M0)    (eq)f1.0   null<1>:d     r8.0<1;1,0>:d     8388607:d              
        or (8|M0)     (ne)f0.0   null<1>:uw    r7.0<1;1,0>:uw    r21.0<1;1,0>:uw 
(f1.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f               {I@1}
(W)     mov (1|M0)               f1.1<1>:uw    r3.0<0;1,0>:uw                   {F@1}
        or (8|M0)     (ne)f1.1   null<1>:uw    r12.0<1;1,0>:uw   r25.0<1;1,0>:uw 
(f0.1)  sel (8|M0)               r31.0<1>:uw   r5.11<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               r3.2<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r24.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r3.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r3.2<0;1,0>:uw                   {I@3}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r24.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               r3.3<1>:uw    f0.1<0;1,0>:uw                  
        mul (8|M0)               r26.0<1>:f    r13.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
(f1.1)  sel (8|M0)               r24.0<1>:uw   r5.11<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               f1.1<1>:uw    r3.3<0;1,0>:uw                   {I@2}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc0.0<1>:f   r27.0<1;1,0>:f    r28.0<0;1,0>:f   {Compacted,$10.dst}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        or (8|M0)     (ne)f0.1   null<1>:uw    r31.0<1;1,0>:uw   r32.0<1;1,0>:uw 
(f1.0)  sel (8|M0)               r27.0<1>:uw   r5.11<0;1,0>:uw   0x0:uw              {F@1}
        mul (8|M0)               r33.0<1>:f    r10.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r29.0<1;1,0>:f    r28.1<0;1,0>:f   {Compacted,$14.dst}
        math.inv (8|M0)          r26.0<1>:f    r26.0<1;1,0>:f                   {$5}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,$15.dst}
(f1.1)  mov (8|M0)               r7.0<1>:f     0x2F800000:f                              
        or (8|M0)     (ne)f1.0   null<1>:uw    r27.0<1;1,0>:uw   r24.0<1;1,0>:uw  {I@1}
(W)     not (1|M0)               f1.1<1>:uw    r3.0<0;1,0>:uw                   {F@1}
        mul (8|M0)               r34.0<1>:f    r15.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r33.0<1>:f    r33.0<1;1,0>:f                   {$7}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               acc2.0<1>:f   r23.0<1;1,0>:f    r28.2<0;1,0>:f   {Compacted,$13.dst}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r13.0<1;1,0>:f  
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    acc0.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               r20.0<1>:f    r8.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    r28.3<0;1,0>:f   {Compacted,$3.dst}
        math.inv (8|M0)          r34.0<1>:f    r34.0<1;1,0>:f                   {@7,$8}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r10.0<1;1,0>:f   {I@3}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$1.dst}
        mul (8|M0)               acc1.0<1>:f   r33.0<1;1,0>:f    acc1.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               r26.0<1>:f    acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r20.0<1>:f    r20.0<1;1,0>:f                   {@6,$9}
        mul (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,$6.dst}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc2.0<1;1,0>:f   r15.0<1;1,0>:f   {I@2}
(f0.0)  mov (8|M0)               r26.0<1>:f    1.0:f                              
        mul (8|M0)               acc2.0<1>:f   r34.0<1;1,0>:f    acc2.0<1;1,0>:f  {$8.dst}
        mul (8|M0)               r33.0<1>:f    acc1.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {I@1}
// The four streams' products summed, times 0.25.
        add (8|M0)               acc1.0<1>:f   r26.0<1;1,0>:f    0.0:f               {Compacted,F@4}
(f1.1)  mov (8|M0)               r33.0<1>:f    1.0:f                              
        mul (8|M0)               r20.0<1>:f    r20.0<1;1,0>:f    acc0.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               r34.0<1>:f    acc2.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted}
        add (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted,F@3}
(f0.1)  mov (8|M0)               r34.0<1>:f    1.0:f                              
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,Compacted,A@2}
        mul (8|M0)               r20.0<1>:f    r20.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     r34.0<1;1,0>:f   {Compacted,F@2}
(f1.0)  mov (8|M0)               r20.0<1>:f    1.0:f                              
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,A@1}
        add3 (8|M0)              r14.1<2>:ud   r6.0<1;0>:ud      r18.0<1;0>:ud     r5.3<0>:ud      
        mul (8|M0)               r20.0<1>:f    acc0.0<1;1,0>:f   0.25:f               {Compacted}
        mov (8|M0)               r14.0<2>:d    r3.0<1;1,0>:d                   
// store.ugm.d32: mixed[c].
        send.ugm (8|M0)          null     r14     r20:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
L12536:
        join (8|M0)                          L12552                                
L12552:
// End of thread.
(W)     mov (8|M0)               r127.0<1>:f   r44.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L12576:
(W)     mov (16|M0)              null<1>:ud    0x5F91C5FA:ud                             
(W)     mov (16|M0)              null<1>:ud    0x65E9C7DA:ud                             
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
