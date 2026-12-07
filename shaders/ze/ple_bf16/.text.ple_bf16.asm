// ple_bf16(x, w, y, k, n): y[row] = dot(w[row], x) for a BF16 matrix, the engram key and value projections.
// SIMD8, the native width: one subgroup of 8 takes rows first and first + 1, sixteen subgroups, 32 rows per
// group. Rows are read in 64-value chunks of 128 bytes; lane l takes words l, l + 8, l + 16, l + 24 (word w:
// values 2w, 2w + 1). Baseline ple_bf16.cl.
// Registers: r1 the arguments (x r1.0-1, w r1.2-3, y r1.4-5, k r1.6, n r1.7); r21 thread payload; r37.0 first,
// r37.2 first + 1, r37.4 chunks = k / 64, r37.6 c; r58/r37.1 and r59/r37.3 the two row addresses
// (w + min(row, n - 1) * k * 2); r55 lane ids, r66 2 * lane; sums r62 (first row), r63 (second).
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r21.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// first = group * 32 + subgroup * 2; the subgroup leaves if first >= n.
(W)     shl (1|M0)               r2.0<1>:d     r21.1<0;1,0>:d    5:w               {Compacted,A@1}
(W)     shl (1|M0)               r3.0<1>:d     r21.8<0;1,0>:ub   1:w              
(W)     add (1|M0)               r37.0<1>:d    r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r37.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L2120                  L2120                
L144:
// Row addresses, clamped to the last row (only the stores are guarded); chunks = k >> 6.
(W)     add (1|M0)               r2.0<1>:d     r1.7<0;1,0>:d     -1:w               {Compacted}
(W)     or (1|M0)                r37.2<1>:d    r37.0<0;1,0>:d    1:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r37.0<0;1,0>:ud   r2.0<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r12.0<1>:ud   r37.2<0;1,0>:ud   r2.0<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    r1.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r37.4<1>:ud   r1.6<0;1,0>:ud    6:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r8.0<1>:d     r5.0<0;1,0>:d     1:w               {Compacted,I@3}
(W)     shl (1|M0)               r6.0<1>:d     r4.0<0;1,0>:d     1:w               {Compacted,I@2}
// No chunks: zero sums.
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r37.4<0;1,0>:d    0:w              
(W)     addc (1|M0)              r58.0<1>:ud   r6.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r7.0<1>:ud    r4.0<0;1,0>:ud    31:w              
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r12.0<0;1,0>:ud   r1.12<0;1,0>:uw 
(W)     mach (1|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r10.0<1>:d    r8.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@4}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r17.0<1>:d    r14.0<0;1,0>:d    1:w               {Compacted,I@3}
(W)     shl (1|M0)               r15.0<1>:d    r13.0<0;1,0>:d    1:w               {Compacted,I@2}
(W)     shr (1|M0)               r16.0<1>:ud   r13.0<0;1,0>:ud   31:w              
(W)     addc (1|M0)              r59.0<1>:ud   r15.0<0;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r18.0<1>:d    r17.0<0;1,0>:d    r16.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (8|M0)               r55.0<1>:w    0x76543210:v                              
(W)     add3 (1|M0)              r37.1<1>:ud   r11.0<0;0>:ud     r10.0<0;0>:ud     r1.3<0>:ud      
(W)     add3 (1|M0)              r37.3<1>:ud   r19.0<0;0>:ud     r18.0<0;0>:ud     r1.3<0>:ud       {I@3}
(~f0.1) goto (8|M0)                          L536                  L536                
L496:
        mov (8|M0)               r62.0<1>:ud   0x0:ud                             
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L536                  L1640                
L536:
        join (8|M0)                          L1640                                
L552:
// Loop set-up: 2 * lane, x, c = 0.
        shl (8|M0)               r2.0<1>:w     r55.0<1;1,0>:w    1:w               {I@7}
(W)     mov (1|M0)               r37.5<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r55.4<1>:d    r1.1<0;1,0>:d                   
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted,I@6}
(W)     mov (1|M0)               r37.6<1>:d    0:w                              
        mov (8|M0)               r66.0<1>:d    r2.0<1;1,0>:uw                   {I@4}
// Per chunk c: the addresses of x[64c + 16i + 2 * lane] (i = 0..3), and of both rows' chunk (+ 128c bytes).
L648:
(W)     shl (1|M0)               r2.0<1>:d     r37.6<0;1,0>:d    6:w               {Compacted,I@2}
(W)     shl (1|M0)               r11.0<1>:d    r37.6<0;1,0>:d    5:w               {Compacted}
        addc (8|M0)              r3.0<1>:ud    r66.0<1;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     shl (1|M0)               r14.0<1>:d    r11.0<0;1,0>:d    2:w               {Compacted,I@2}
        shl (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r4.0<1;1,0>:ud    r37.5<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        or (8|M0)                r5.0<1>:d     r5.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
(W)     shr (1|M0)               r20.0<1>:ud   r11.0<0;1,0>:ud   30:w              
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r5.0<1;0>:ud      r55.4<0>:ud      {I@2}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r35.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r6.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        mov (8|M0)               r35.1<2>:d    r7.0<1;1,0>:d                    {I@5}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r6.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
// load.ugm.d32x2: a[0] = x[64c + 2 * lane .. + 1].
        send.ugm (8|M0)          r38      r35     null:0  0x0            0x04201580           {A@3,$0} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r16.0<1>:ud   r58.0<0;1,0>:ud   r14.0<0;1,0>:ud  {AccWrEn}
        add (8|M0)               r40.1<2>:ud   r9.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted}
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r19.0<1>:ud   r59.0<0;1,0>:ud   r14.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r23.0<2>:f    r16.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r23.1<2>:ud   r18.0<0;0>:ud     r37.1<0;0>:ud     r20.0<0>:ud      {I@3}
(W)     mov (1|M0)               r24.0<2>:f    r19.0<0;1,0>:f                   {Compacted,I@3}
(W)     add3 (1|M0)              r24.1<2>:ud   r22.0<0;0>:ud     r37.3<0;0>:ud     r20.0<0>:ud      {I@2}
(W)     mov (2|M0)               r25.0<1>:f    r23.0<1;1,0>:f                   {Compacted,A@2}
(W)     mov (2|M0)               r26.0<1>:f    r24.0<1;1,0>:f                   {Compacted,A@1}
// load.ugm.d32x32t (both rows): the chunk's 32 words, r27-r30 and r31-r34; lane l gets word l + 8i in
// register i, so each row of the read is one contiguous 32-byte row across the lanes.
(W)     send.ugm (1|M0)          r27      r25     null:0  0x0            0x0240E580           {A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r31      r26     null:0  0x0            0x0240E580           {A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r40.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r44.1<2>:ud   r12.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
// load.ugm.d32x2 (three): a[1], a[2], a[3] at x + 16i.
        send.ugm (8|M0)          r42      r40     null:0  0x0            0x04201580           {A@2,$3} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mov (8|M0)               r44.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M0)               r48.1<2>:ud   r15.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        send.ugm (8|M0)          r46      r44     null:0  0x0            0x04201580           {A@2,$4} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mov (8|M0)               r48.0<2>:d    r13.0<1;1,0>:d                  
// c += 1; loop while c < chunks.
(W)     add (1|M0)               r37.6<1>:d    r37.6<0;1,0>:d    1:w              
        send.ugm (8|M0)          r50      r48     null:0  0x0            0x04201580           {A@2,$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r37.6<0;1,0>:ud   r37.4<0;1,0>:ud  {I@1}
// BF16 to FP32: the low value shifted into the high half (shl 16), the high value masked (and 0xFFFF0000);
// each multiplied by its x value and added into the row's sum (mad), low then high for i = 0..3.
        shl (8|M0)               r52.0<1>:d    r27.0<1;1,0>:d    16:w               {Compacted,$1.dst}
        shl (8|M0)               r53.0<1>:d    r31.0<1;1,0>:d    16:w               {Compacted,$2.dst}
        and (8|M0)               r56.0<1>:d    r27.0<1;1,0>:d    -65536:d              
        and (8|M0)               r60.0<1>:d    r31.0<1;1,0>:d    -65536:d              
        sync.nop                             null                             {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   r62.0<1;0>:f      r38.0<1;0>:f      r52.0<1>:f       {Compacted,I@4}
        mad (8|M0)               acc1.0<1>:f   r63.0<1;0>:f      r38.0<1;0>:f      r53.0<1>:f       {Compacted,I@3}
        shl (8|M0)               r64.0<1>:d    r28.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r68.0<1>:d    r32.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r39.0<1;0>:f      r56.0<1>:f       {I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r60.0<1>:f       {I@3}
        and (8|M0)               r76.0<1>:d    r28.0<1;1,0>:d    -65536:d              
        and (8|M0)               r80.0<1>:d    r32.0<1;1,0>:d    -65536:d              
        sync.nop                             null                             {Compacted,$3.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r64.0<1>:f       {I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r68.0<1>:f       {I@3}
        shl (8|M0)               r84.0<1>:d    r29.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r88.0<1>:d    r33.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r43.0<1;0>:f      r76.0<1>:f       {I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r80.0<1>:f       {I@3}
        and (8|M0)               r92.0<1>:d    r29.0<1;1,0>:d    -65536:d              
        and (8|M0)               r96.0<1>:d    r33.0<1;1,0>:d    -65536:d              
        sync.nop                             null                             {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r84.0<1>:f       {I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r88.0<1>:f       {I@3}
        shl (8|M0)               r100.0<1>:d   r30.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r104.0<1>:d   r34.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r47.0<1;0>:f      r92.0<1>:f       {I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r96.0<1>:f       {I@3}
        and (8|M0)               r108.0<1>:d   r30.0<1;1,0>:d    -65536:d              
        and (8|M0)               r4.0<1>:d     r34.0<1;1,0>:d    -65536:d              
        sync.nop                             null                             {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r100.0<1>:f      {I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r104.0<1>:f      {I@3}
        mad (8|M0)               r62.0<1>:f    acc0.0<1;0>:f     r51.0<1;0>:f      r108.0<1>:f      {I@2}
        mad (8|M0)               r63.0<1>:f    acc1.0<1;0>:f     r51.0<1;0>:f      r4.0<1>:f        {I@1}
// Next chunk.
(f1.1)  goto.b (8|M0)                        L1640                  L648                
L1640:
        join (8|M0)                          L2120                                
L1656:
// First row: sub_group_reduce_add of r62 (halved in place to r70).
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r62.0<1;1,0>:ud                  {F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r55.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r70.0<1>:f    r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@1}
// Lane 0 alone stores.
(~f0.0) goto (8|M0)                          L1872                  L1872                
L1784:
(W)     shl (1|M0)               r2.0<1>:d     r37.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r4.0<1>:ud    r37.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,A@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r1.5<0>:ud       {I@1}
// store.ugm.d32x1t: y[first].
(W)     send.ugm (1|M0)          null     r8      r70:1   0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L1872:
        join (8|M0)                          L2120                                
L1888:
// Second row: the same reduction of r63 (r72), stored by lane 0 if first + 1 < n.
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r37.2<0;1,0>:ud   r1.7<0;1,0>:ud  
        mov (8|M0)               r2.0<1>:f     r63.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:w     r55.0<1;1,0>:w    0:w              
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r72.0<1>:f    r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (8|M0)                          L2120                  L2120                
L2024:
(W)     shl (1|M0)               r2.0<1>:d     r37.2<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r4.0<1>:ud    r37.2<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,A@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r1.5<0>:ud       {I@1}
// store.ugm.d32x1t: y[first + 1].
(W)     send.ugm (1|M0)          null     r8      r72:1   0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L2120:
        join (8|M0)                          L2136                                
L2136:
(W)     mov (8|M0)               r127.0<1>:f   r21.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2160:
(W)     mov (16|M0)              null<1>:ud    0x2DF6934B:ud                             
(W)     mov (16|M0)              null<1>:ud    0x26550EF3:ud                             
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
