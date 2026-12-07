// moe_router_m(x, w, y, m, k, n, stride): y[t * stride + row] = dot(w[row], x[t]) in FP32 for m <= 4 tokens,
// the verify trunk's expert router and shared expert gate. moe_router_block's loop with the tokens inside it:
// one subgroup takes two rows and reads 128 values of each per trip, applied to every token, so each row is
// read once per call. Each lane sums values i = lane, lane + 16, ... in order and the subgroup reduces as
// moe_router_block does, so every token's result equals moe_router_block's bit for bit.
// SIMD16 on SIMD8 hardware ((16|M0) is two 8-wide halves), eight subgroups per group of 128. Source of truth
// (bootstrapped from ../moe_router_m.cl); stateless 64-bit addressing.
// Arguments (inferred from use): x r1.0-1 (advanced in place), w r1.2-3, y r1.4-5, m r1.6, k r1.7, n r2.0,
// stride r2.1. first r99.6 (first + 1 r99.1); the row pointers r99.2-3 and r99.4-5; i r101.1 / r99.0; the
// sums (two rows by four tokens) r82-r96.
L0:
// Prologue: the arguments by an oword block read.
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r98.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.2<1>:d     r98.1<0;1,0>:d    4:w               {A@1}
// first = group * 16 + subgroup * 2 (r99.6); the subgroup leaves if first >= n.
(W)     shl (1|M0)               r2.3<1>:d     r98.8<0;1,0>:ub   1:w              
(W)     add (1|M0)               r99.6<1>:d    r2.2<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r99.6<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(~f1.1) goto (16|M0)                         L8280                  L8280                
L192:
// Row addresses w + min(first + r, n - 1) * k * 4, clamped to the last row (only the stores are guarded);
// k < 128 skips the main loop.
(W)     add (1|M0)               r2.2<1>:d     r2.0<0;1,0>:d     -1:w               {Compacted}
(W)     or (1|M0)                r99.1<1>:d    r99.6<0;1,0>:d    1:w              
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r99.6<0;1,0>:ud   r2.2<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r9.0<1>:ud    r99.1<0;1,0>:ud   r2.2<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r1.7<0;1,0>:ud    0x80:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     mov (8|M0)               r100.0<1>:w   0x76543210:v                              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r12.0<1>:d    r10.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.0<1>:ud    r10.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r12.0<0;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add3 (1|M0)              r99.5<2>:ud   r8.0<0;0>:ud      r6.0<0;0>:ud      r1.3<0>:ud      
(W)     or (1|M0)                r4.0<1>:d     r3.1<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r99.4<2>:d    r7.0<0;1,0>:d                   
(W)     add (8|M0)               r100.8<1>:w   r100.0<1;1,0>:w   8:w              
(W)     mov (1|M0)               r99.2<2>:d    r5.0<0;1,0>:d                    {I@6}
(W)     add3 (1|M0)              r99.3<2>:ud   r6.0<0;0>:ud      r4.0<0;0>:ud      r1.3<0>:ud       {I@4}
(~f1.0) goto (16|M0)                         L720                  L720                
L592:
        mov (16|M0)              r88.0<1>:ud   0x0:ud                             
        mov (16|M0)              r84.0<1>:ud   0x0:ud                             
        mov (16|M0)              r94.0<1>:ud   0x0:ud                             
        mov (16|M0)              r90.0<1>:ud   0x0:ud                             
        mov (16|M0)              r86.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r82.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r92.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r96.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r99.0<1>:d    0:w                              
        goto (16|M0)                         L720                  L4248                
L720:
        join (16|M0)                         L4248                                
L736:
// Main-loop setup: the sums = 0; flags for m == 0 (kept in r102) and m > 1, 2, 3; k * 4 and k * 8, the
// distance between tokens' x (r101.4-7); i = 128 (r101.1).
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r1.6<0;1,0>:d     0:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0xC:uw             
(W)     mach (1|M0)              r4.0<1>:ud    r1.7<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r1.6<0;1,0>:ud    0x1:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r1.6<0;1,0>:ud    0x2:uw             
        mov (16|M0)              r96.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r94.0<1>:f    0.0:f                               {Compacted,I@7}
        mov (16|M0)              r92.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r90.0<1>:f    0.0:f                               {Compacted,I@7}
        mov (16|M0)              r88.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r86.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r84.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r82.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r102.0<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r1.6<0;1,0>:ud    0x3:uw             
(W)     shl (1|M0)               r101.7<1>:d   r1.7<0;1,0>:d     2:w              
(W)     shr (1|M0)               r101.6<1>:ud  r1.7<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r101.5<1>:d   r1.7<0;1,0>:d     3:w              
(W)     shr (1|M0)               r101.4<1>:ud  r1.7<0;1,0>:ud    29:w              
(W)     mov (1|M0)               r101.1<1>:d   128:w                              
(W)     mov (1|M0)               r101.2<1>:d   r4.0<0;1,0>:d                    {I@7}
(W)     mov (1|M0)               r101.3<1>:ud  r3.0<0;1,0>:ud                   {I@7}
L1016:
// Main loop, 128 values per row per trip (k / 128 trips). load.ugm.d32x32t: 32 dwords of a row (a quarter of its
// 128 values); with the seven reads below, both rows' 128 values (b[0], b[1]). The row pointers advance by 512.
(W)     mov (2|M0)               r3.0<1>:ud    r99.4<1;1,0>:ud                 
(W)     mov (2|M0)               r11.0<1>:ud   r99.2<1;1,0>:ud                  {$7.src}
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@2}
(W)     send.ugm (1|M0)          r66      r3      null:0  0x0            0x0240E580           {$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud  r3.1<0;1,0>:ud  
(W)     addc (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0x100:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (1|M0)               r20.0<1>:f    r4.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud  r3.1<0;1,0>:ud  
(W)     addc (1|M0)              r8.0<1>:ud    r3.0<0;1,0>:ud    0x180:ud              {AccWrEn}
(W)     mov (1|M0)               r20.1<1>:ud   r5.0<0;1,0>:ud                   {I@4}
(W)     add (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud  r3.1<0;1,0>:ud  
(W)     addc (1|M0)              r10.0<1>:ud   r99.4<0;1,0>:ud   0x200:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r21.0<1>:f    r6.0<0;1,0>:f                    {Compacted,I@6}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r21.1<1>:ud   r7.0<0;1,0>:ud                   {I@7}
(W)     add (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud  r11.1<0;1,0>:ud 
(W)     addc (1|M0)              r15.0<1>:ud   r11.0<0;1,0>:ud   0x100:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r22.0<1>:f    r8.0<0;1,0>:f                    {Compacted,I@7}
(W)     add (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud  r11.1<0;1,0>:ud 
(W)     addc (1|M0)              r17.0<1>:ud   r11.0<0;1,0>:ud   0x180:ud              {AccWrEn}
(W)     mov (1|M0)               r22.1<1>:ud   r9.0<0;1,0>:ud                   {I@7}
(W)     add (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud  r11.1<0;1,0>:ud 
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r23.0<1>:f    r13.0<0;1,0>:f                   {Compacted,I@7}
(W)     mov (1|M0)               r23.1<1>:ud   r14.0<0;1,0>:ud                  {I@6}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r24.0<1>:f    r15.0<0;1,0>:f                   {Compacted,I@6}
(W)     mov (1|M0)               r24.1<1>:ud   r16.0<0;1,0>:ud                  {I@5}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (1|M0)               r25.0<1>:f    r17.0<0;1,0>:f                   {Compacted,I@5}
(W)     mov (1|M0)               r25.1<1>:ud   r18.0<0;1,0>:ud                  {I@3}
(W)     send.ugm (1|M0)          r50      r11     null:0  0x0            0x0240E580           {$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.nop                             null                             {Compacted,F@6}
(W)     send.ugm (1|M0)          r70      r20     null:0  0x0            0x0240E580           {$5} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.nop                             null                             {Compacted,F@5}
(W)     send.ugm (1|M0)          r74      r21     null:0  0x0            0x0240E580           {$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.nop                             null                             {Compacted,F@4}
(W)     send.ugm (1|M0)          r78      r22     null:0  0x0            0x0240E580           {$6} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r54      r23     null:0  0x0            0x0240E580           {A@3,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r58      r24     null:0  0x0            0x0240E580           {A@2,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r62      r25     null:0  0x0            0x0240E580           {A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               f1.1<1>:uw    r102.0<0;1,0>:uw                
(W)     addc (1|M0)              r19.0<1>:ud   r99.2<0;1,0>:ud   0x200:ud              {AccWrEn}
(W)     mov (1|M0)               r99.4<2>:d    r10.0<0;1,0>:d                  
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r99.5<2>:ud   r12.0<0;1,0>:ud   r99.5<0;1,0>:ud 
(W)     mov (1|M0)               r99.2<2>:d    r19.0<0;1,0>:d                   {I@4}
(W)     add (1|M0)               r99.3<2>:ud   r5.0<0;1,0>:ud    r99.3<0;1,0>:ud  {I@3}
(f1.1)  goto (16|M0)                         L4080                  L4080                
// Token 0 (m >= 1): load.ugm.d32x32t x[0][i .. i + 127] in four 32-dword block reads, then the fma chains in
// order, eight steps per row and lane.
L1728:
(W)     mov (2|M0)               r3.0<1>:ud    r1.0<1;1,0>:ud                   {$3.src}
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r5       r3      null:0  0x0            0x0240E580           {$9} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud  r3.1<0;1,0>:ud   {$1.src}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r22.0<1>:ud   r4.0<0;1,0>:ud                   {I@2}
(W)     addc (1|M0)              r23.0<1>:ud   r3.0<0;1,0>:ud    0x100:ud              {AccWrEn,$8.src}
(W)     mov (1|M0)               r22.1<1>:ud   r21.0<0;1,0>:ud                  {I@3}
(W)     add (1|M0)               r24.0<1>:ud   acc0.0<0;1,0>:ud  r3.1<0;1,0>:ud   {$4.src}
        sync.nop                             null                             {Compacted,$7.src}
(W)     send.ugm (1|M0)          r9       r22     null:0  0x0            0x0240E580           {A@2,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r25.0<1>:ud   r23.0<0;1,0>:ud                  {$2.src}
(W)     addc (1|M0)              r26.0<1>:ud   r3.0<0;1,0>:ud    0x180:ud              {AccWrEn}
(W)     mov (1|M0)               r25.1<1>:ud   r24.0<0;1,0>:ud                  {I@3}
(W)     add (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud  r3.1<0;1,0>:ud  
(W)     send.ugm (1|M0)          r13      r25     null:0  0x0            0x0240E580           {A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r28.0<1>:ud   r26.0<0;1,0>:ud                 
(W)     mov (1|M0)               r28.1<1>:ud   r27.0<0;1,0>:ud                  {I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.ugm (1|M0)          r17      r28     null:0  0x0            0x0240E580           {A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.nop                             null                             {Compacted,$9.dst}
        mad (16|M0)              acc0.0<1>:f   r82.0<1;0>:f      r5.0<1;0>:f       r66.0<1>:f       {Compacted,$3.dst}
        mad (16|M0)              acc2.0<1>:f   r84.0<1;0>:f      r5.0<1;0>:f       r50.0<1>:f       {Compacted,$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r68.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r7.0<1;0>:f       r52.0<1>:f      
        sync.nop                             null                             {Compacted,$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r70.0<1>:f       {$5.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r54.0<1>:f       {$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r72.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r56.0<1>:f      
        sync.nop                             null                             {Compacted,$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r74.0<1>:f       {$1.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r13.0<1;0>:f      r58.0<1>:f       {$4.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r76.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r60.0<1>:f      
        sync.nop                             null                             {Compacted,$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r78.0<1>:f       {$6.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r62.0<1>:f       {$2.dst}
        mad (16|M0)              r82.0<1>:f    acc0.0<1;0>:f     r19.0<1;0>:f      r80.0<1>:f      
        mad (16|M0)              r84.0<1>:f    acc2.0<1;0>:f     r19.0<1;0>:f      r64.0<1>:f      
(~f1.0) goto (16|M0)                         L4080                  L4080                
// Token 1 (m > 1): the same on x + k.
L2312:
(W)     mov (1|M0)               r101.0<1>:d   r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r99.7<1>:d    r1.1<0;1,0>:d                   
(W)     addc (1|M0)              r3.0<1>:ud    r101.7<0;1,0>:ud  r101.0<0;1,0>:ud {AccWrEn,A@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.2<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.3<2>:ud    r4.0<0;0>:ud      r101.6<0;0>:ud    r99.7<0>:ud      {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r2.2<1;1,0>:ud                   {I@1}
(W)     addc (1|M0)              r6.0<1>:ud    r5.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r7       r5      null:0  0x0            0x0240E580           {$13} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud  r5.1<0;1,0>:ud  
(W)     mov (1|M0)               r24.0<1>:ud   r6.0<0;1,0>:ud                   {I@2}
(W)     addc (1|M0)              r25.0<1>:ud   r5.0<0;1,0>:ud    0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r24.1<1>:ud   r23.0<0;1,0>:ud                  {I@3}
(W)     add (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud  r5.1<0;1,0>:ud  
(W)     send.ugm (1|M0)          r11      r24     null:0  0x0            0x0240E580           {A@2,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r27.0<1>:ud   r25.0<0;1,0>:ud                 
(W)     addc (1|M0)              r3.0<1>:ud    r5.0<0;1,0>:ud    0x180:ud              {AccWrEn}
(W)     mov (1|M0)               r27.1<1>:ud   r26.0<0;1,0>:ud                  {I@3}
(W)     add (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud  r5.1<0;1,0>:ud  
(W)     send.ugm (1|M0)          r15      r27     null:0  0x0            0x0240E580           {A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r28.0<1>:ud   r3.0<0;1,0>:ud                  
(W)     mov (1|M0)               r28.1<1>:ud   r4.0<0;1,0>:ud                   {I@2}
(W)     send.ugm (1|M0)          r19      r28     null:0  0x0            0x0240E580           {A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mad (16|M0)              acc0.0<1>:f   r86.0<1;0>:f      r7.0<1;0>:f       r66.0<1>:f       {Compacted,$13.dst}
        mad (16|M0)              acc2.0<1>:f   r88.0<1;0>:f      r7.0<1;0>:f       r50.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r68.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r52.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r70.0<1>:f       {$14.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r72.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r13.0<1;0>:f      r56.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r74.0<1>:f       {$15.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r76.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r60.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r19.0<1;0>:f      r78.0<1>:f       {$0.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r19.0<1;0>:f      r62.0<1>:f      
        mad (16|M0)              r86.0<1>:f    acc0.0<1;0>:f     r21.0<1;0>:f      r80.0<1>:f      
        mad (16|M0)              r88.0<1>:f    acc2.0<1;0>:f     r21.0<1;0>:f      r64.0<1>:f      
(~f0.1) goto (16|M0)                         L4080                  L4080                
// Token 2 (m > 2): x + 2k.
L2928:
(W)     addc (1|M0)              r3.0<1>:ud    r101.5<0;1,0>:ud  r101.0<0;1,0>:ud {AccWrEn,A@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.2<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.3<2>:ud    r4.0<0;0>:ud      r101.4<0;0>:ud    r99.7<0>:ud      {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r2.2<1;1,0>:ud                   {I@1}
(W)     addc (1|M0)              r6.0<1>:ud    r5.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r7       r5      null:0  0x0            0x0240E580           {$9} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud  r5.1<0;1,0>:ud  
(W)     mov (1|M0)               r24.0<1>:ud   r6.0<0;1,0>:ud                   {I@2}
(W)     addc (1|M0)              r25.0<1>:ud   r5.0<0;1,0>:ud    0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r24.1<1>:ud   r23.0<0;1,0>:ud                  {I@3}
(W)     add (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud  r5.1<0;1,0>:ud  
(W)     send.ugm (1|M0)          r11      r24     null:0  0x0            0x0240E580           {A@2,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r27.0<1>:ud   r25.0<0;1,0>:ud                 
(W)     addc (1|M0)              r3.0<1>:ud    r5.0<0;1,0>:ud    0x180:ud              {AccWrEn}
(W)     mov (1|M0)               r27.1<1>:ud   r26.0<0;1,0>:ud                  {I@3}
(W)     add (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud  r5.1<0;1,0>:ud  
(W)     send.ugm (1|M0)          r15      r27     null:0  0x0            0x0240E580           {A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r28.0<1>:ud   r3.0<0;1,0>:ud                  
(W)     mov (1|M0)               r28.1<1>:ud   r4.0<0;1,0>:ud                   {I@2}
(W)     send.ugm (1|M0)          r19      r28     null:0  0x0            0x0240E580           {A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mad (16|M0)              acc0.0<1>:f   r90.0<1;0>:f      r7.0<1;0>:f       r66.0<1>:f       {Compacted,$9.dst}
        mad (16|M0)              acc2.0<1>:f   r92.0<1;0>:f      r7.0<1;0>:f       r50.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r68.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r52.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r70.0<1>:f       {$10.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r72.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r13.0<1;0>:f      r56.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r74.0<1>:f       {$11.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r76.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r60.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r19.0<1;0>:f      r78.0<1>:f       {$12.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r19.0<1;0>:f      r62.0<1>:f      
        mad (16|M0)              r90.0<1>:f    acc0.0<1;0>:f     r21.0<1;0>:f      r80.0<1>:f      
        mad (16|M0)              r92.0<1>:f    acc2.0<1;0>:f     r21.0<1;0>:f      r64.0<1>:f      
(~f0.0) goto (16|M0)                         L4080                  L4080                
// Token 3 (m > 3): x + 3k.
L3512:
(W)     addc (1|M0)              r3.0<1>:ud    r101.3<0;1,0>:ud  r101.0<0;1,0>:ud {AccWrEn,A@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.2<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.3<2>:ud    r4.0<0;0>:ud      r101.2<0;0>:ud    r99.7<0>:ud      {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r2.2<1;1,0>:ud                   {I@1}
(W)     addc (1|M0)              r6.0<1>:ud    r5.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
(W)     send.ugm (1|M0)          r7       r5      null:0  0x0            0x0240E580           {$13} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud  r5.1<0;1,0>:ud  
(W)     mov (1|M0)               r24.0<1>:ud   r6.0<0;1,0>:ud                   {I@2}
(W)     addc (1|M0)              r25.0<1>:ud   r5.0<0;1,0>:ud    0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r24.1<1>:ud   r23.0<0;1,0>:ud                  {I@3}
(W)     add (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud  r5.1<0;1,0>:ud  
(W)     send.ugm (1|M0)          r11      r24     null:0  0x0            0x0240E580           {A@2,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r27.0<1>:ud   r25.0<0;1,0>:ud                 
(W)     addc (1|M0)              r3.0<1>:ud    r5.0<0;1,0>:ud    0x180:ud              {AccWrEn}
(W)     mov (1|M0)               r27.1<1>:ud   r26.0<0;1,0>:ud                  {I@3}
(W)     add (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud  r5.1<0;1,0>:ud  
(W)     send.ugm (1|M0)          r15      r27     null:0  0x0            0x0240E580           {A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r28.0<1>:ud   r3.0<0;1,0>:ud                  
(W)     mov (1|M0)               r28.1<1>:ud   r4.0<0;1,0>:ud                   {I@2}
(W)     send.ugm (1|M0)          r19      r28     null:0  0x0            0x0240E580           {A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mad (16|M0)              acc0.0<1>:f   r94.0<1;0>:f      r7.0<1;0>:f       r66.0<1>:f       {Compacted,$13.dst}
        mad (16|M0)              acc2.0<1>:f   r96.0<1;0>:f      r7.0<1;0>:f       r50.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r68.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r9.0<1;0>:f       r52.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r70.0<1>:f       {$14.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r72.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r13.0<1;0>:f      r56.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r74.0<1>:f       {$15.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r76.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r60.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r19.0<1;0>:f      r78.0<1>:f       {$0.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r19.0<1;0>:f      r62.0<1>:f      
        mad (16|M0)              r94.0<1>:f    acc0.0<1;0>:f     r21.0<1;0>:f      r80.0<1>:f      
        mad (16|M0)              r96.0<1>:f    acc2.0<1;0>:f     r21.0<1;0>:f      r64.0<1>:f      
L4080:
        join (16|M0)                         L4248                                
// Next 128 values: x += 512 bytes, i += 128; loop while i + 128 <= k.
L4096:
(W)     add (1|M0)               r2.2<1>:d     r101.1<0;1,0>:d   128:w              
        sync.nop                             null                             {Compacted,$3.src}
(W)     addc (1|M0)              r3.0<1>:ud    r1.0<0;1,0>:ud    0x200:ud              {AccWrEn,A@2}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r2.2<0;1,0>:ud    r1.7<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r99.0<1>:d    r101.1<0;1,0>:d                 
(W)     mov (1|M0)               r1.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@4}
(W)     add (1|M0)               r1.1<2>:ud    r4.0<0;1,0>:ud    r1.1<0;1,0>:ud   {I@2}
(f1.1)  goto (16|M0)                         L4248                  L4248                
L4216:
(W)     mov (1|M0)               r101.1<1>:d   r2.2<0;1,0>:d                   
(W)     jmpi                                 L1016                                
L4248:
        join (16|M0)                         L8280                                
// Remainder loop (k not a multiple of 128), 16 values per trip, while i < k.
L4264:
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r99.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@6}
(~f0.1) goto (16|M0)                         L6088                  L6088                
L4296:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r1.6<0;1,0>:d     0:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0xC:uw             
(W)     mach (1|M0)              r4.0<1>:ud    r1.7<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r1.6<0;1,0>:ud    0x1:uw             
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r1.6<0;1,0>:ud    0x2:uw             
        mov (16|M0)              r102.0<1>:ud  r96.0<1;1,0>:ud                 
        mov (16|M0)              r116.0<1>:f   r94.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r114.0<1>:f   r92.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r112.0<1>:f   r90.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r110.0<1>:f   r88.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r108.0<1>:f   r86.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r106.0<1>:f   r84.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r104.0<1>:f   r82.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r18.14<1>:uw  f0.1<0;1,0>:uw                   {Compacted}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r1.6<0;1,0>:ud    0x3:uw             
(W)     shl (1|M0)               r18.6<1>:d    r1.7<0;1,0>:d     2:w              
(W)     shr (1|M0)               r18.5<1>:ud   r1.7<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r18.4<1>:d    r1.7<0;1,0>:d     3:w              
(W)     shr (1|M0)               r18.3<1>:ud   r1.7<0;1,0>:ud    29:w              
(W)     mov (1|M0)               r18.1<1>:d    r4.0<0;1,0>:d                    {I@7}
(W)     mov (1|M0)               r18.2<1>:ud   r3.0<0;1,0>:ud                   {I@7}
L4584:
// load.ugm.d32x16t: 16 dwords of each row.
(W)     mov (2|M0)               r6.0<1>:ud    r99.4<1;1,0>:ud                  {$9.src}
(W)     mov (2|M0)               r7.0<1>:ud    r99.2<1;1,0>:ud                  {$10.src}
(W)     send.ugm (1|M0)          r16      r6      null:0  0x0            0x0220D580           {A@2,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r14      r7      null:0  0x0            0x0220D580           {A@1,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     addc (1|M0)              r3.0<1>:ud    r99.4<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     mov (1|M0)               f0.0<1>:uw    r18.14<0;1,0>:uw                
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r99.2<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r99.4<2>:d    r3.0<0;1,0>:d                    {I@4}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r99.5<2>:ud   r4.0<0;1,0>:ud    r99.5<0;1,0>:ud  {I@4}
(W)     mov (1|M0)               r99.2<2>:d    r5.0<0;1,0>:d                    {I@4}
(W)     add (1|M0)               r99.3<2>:ud   r8.0<0;1,0>:ud    r99.3<0;1,0>:ud  {I@3}
(~f0.0) goto (16|M0)                         L4912                  L4912                
L4792:
        mov (16|M0)              r12.0<1>:ud   r102.0<1;1,0>:ud                
        sync.nop                             null                             {Compacted,$7.src}
        mov (16|M0)              r10.0<1>:ud   r116.0<1;1,0>:ud                 {F@7}
        mov (16|M0)              r8.0<1>:ud    r114.0<1;1,0>:ud                 {F@6}
        mov (16|M0)              r126.0<1>:ud  r112.0<1;1,0>:ud                 {F@5}
        mov (16|M0)              r124.0<1>:f   r110.0<1;1,0>:f                  {Compacted,F@4}
        mov (16|M0)              r122.0<1>:f   r108.0<1;1,0>:f                  {Compacted,F@4}
        mov (16|M0)              r120.0<1>:f   r106.0<1;1,0>:f                  {Compacted,F@4}
        mov (16|M0)              r118.0<1>:f   r104.0<1;1,0>:f                  {Compacted,F@4}
        goto (16|M0)                         L4912                  L5848                
L4912:
        join (16|M0)                         L5848                                
// Each token in turn (m > 0, 1, 2, 3): load.ugm.d32x16t 16 dwords of its x, one fma per row.
L4928:
(W)     mov (2|M0)               r3.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.ugm (1|M0)          r4       r3      null:0  0x0            0x0220D580           {A@1,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,$11.dst}
        mad (16|M0)              r82.0<1>:f    r104.0<1;0>:f     r4.0<1;0>:f       r16.0<1>:f       {Compacted,$9.dst}
        mad (16|M0)              r84.0<1>:f    r106.0<1;0>:f     r4.0<1;0>:f       r14.0<1>:f       {Compacted,$10.dst}
(f1.1)  goto (16|M0)                         L5112                  L5112                
L5000:
        mov (16|M0)              r12.0<1>:ud   r102.0<1;1,0>:ud                
        mov (16|M0)              r10.0<1>:ud   r116.0<1;1,0>:ud                 {$7.src}
        mov (16|M0)              r8.0<1>:ud    r114.0<1;1,0>:ud                
        mov (16|M0)              r126.0<1>:ud  r112.0<1;1,0>:ud                
        mov (16|M0)              r124.0<1>:f   r110.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r122.0<1>:f   r108.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r120.0<1>:f   r84.0<1;1,0>:f                   {Compacted,F@3}
        mov (16|M0)              r118.0<1>:f   r82.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L5112                  L5848                
L5112:
        join (16|M0)                         L5848                                
L5128:
(W)     mov (1|M0)               r18.0<1>:f    r1.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r99.7<1>:d    r1.1<0;1,0>:d                   
(W)     addc (1|M0)              r3.0<1>:ud    r18.6<0;1,0>:ud   r18.0<0;1,0>:ud  {AccWrEn,F@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.2<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.3<2>:ud    r4.0<0;0>:ud      r18.5<0;0>:ud     r99.7<0>:ud      {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r2.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          r6       r5      null:0  0x0            0x0220D580           {A@1,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mad (16|M0)              r86.0<1>:f    r108.0<1;0>:f     r6.0<1;0>:f       r16.0<1>:f       {Compacted,$12.dst}
        mad (16|M0)              r88.0<1>:f    r110.0<1;0>:f     r6.0<1;0>:f       r14.0<1>:f       {Compacted}
(f1.0)  goto (16|M0)                         L5384                  L5384                
L5272:
        mov (16|M0)              r12.0<1>:ud   r102.0<1;1,0>:ud                
        mov (16|M0)              r10.0<1>:ud   r116.0<1;1,0>:ud                 {$7.src}
        mov (16|M0)              r8.0<1>:ud    r114.0<1;1,0>:ud                
        mov (16|M0)              r126.0<1>:ud  r112.0<1;1,0>:ud                
        mov (16|M0)              r124.0<1>:f   r88.0<1;1,0>:f                   {Compacted,F@1}
        mov (16|M0)              r122.0<1>:f   r86.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r120.0<1>:f   r84.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r118.0<1>:f   r82.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L5384                  L5848                
L5384:
        join (16|M0)                         L5848                                
L5400:
(W)     addc (1|M0)              r3.0<1>:ud    r18.4<0;1,0>:ud   r18.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.2<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.3<2>:ud    r4.0<0;0>:ud      r18.3<0;0>:ud     r99.7<0>:ud      {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r2.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          r6       r5      null:0  0x0            0x0220D580           {A@1,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mad (16|M0)              r90.0<1>:f    r112.0<1;0>:f     r6.0<1;0>:f       r16.0<1>:f       {Compacted,$13.dst}
        mad (16|M0)              r92.0<1>:f    r114.0<1;0>:f     r6.0<1;0>:f       r14.0<1>:f       {Compacted}
(f0.1)  goto (16|M0)                         L5632                  L5632                
L5520:
        mov (16|M0)              r12.0<1>:ud   r102.0<1;1,0>:ud                
        mov (16|M0)              r10.0<1>:ud   r116.0<1;1,0>:ud                 {$7.src}
        mov (16|M0)              r8.0<1>:ud    r92.0<1;1,0>:ud                  {F@1}
        mov (16|M0)              r126.0<1>:ud  r90.0<1;1,0>:ud                 
        mov (16|M0)              r124.0<1>:f   r88.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r122.0<1>:f   r86.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r120.0<1>:f   r84.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r118.0<1>:f   r82.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L5632                  L5848                
L5632:
        join (16|M0)                         L5848                                
L5648:
(W)     addc (1|M0)              r3.0<1>:ud    r18.2<0;1,0>:ud   r18.0<0;1,0>:ud  {AccWrEn}
        mov (16|M0)              r8.0<1>:ud    r92.0<1;1,0>:ud                 
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.2<2>:d     r3.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r2.3<2>:ud    r4.0<0;0>:ud      r18.1<0;0>:ud     r99.7<0>:ud      {I@2}
        mov (16|M0)              r126.0<1>:ud  r90.0<1;1,0>:ud                 
(W)     mov (2|M0)               r5.0<1>:ud    r2.2<1;1,0>:ud                   {I@2}
        mov (16|M0)              r124.0<1>:ud  r88.0<1;1,0>:ud                  {F@4}
(W)     send.ugm (1|M0)          r6       r5      null:0  0x0            0x0220D580           {A@2,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (16|M0)              r122.0<1>:ud  r86.0<1;1,0>:ud                  {F@3}
        mov (16|M0)              r120.0<1>:f   r84.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r118.0<1>:f   r82.0<1;1,0>:f                   {Compacted}
        mad (16|M0)              r94.0<1>:f    r116.0<1;0>:f     r6.0<1;0>:f       r16.0<1>:f       {Compacted,$14.dst}
        mad (16|M0)              r96.0<1>:f    r102.0<1;0>:f     r6.0<1;0>:f       r14.0<1>:f       {Compacted}
        mov (16|M0)              r12.0<1>:f    r96.0<1;1,0>:f                   {Compacted,F@1}
        mov (16|M0)              r10.0<1>:f    r94.0<1;1,0>:f                   {Compacted,$7.src}
L5848:
        join (16|M0)                         L6088                                
// Next 16 values.
L5864:
(W)     add (1|M0)               r99.0<1>:d    r99.0<0;1,0>:d    16:w               {Compacted}
(W)     addc (1|M0)              r4.0<1>:ud    r1.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r99.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.2<1>:ud    r3.0<0;1,0>:ud    r1.1<0;1,0>:ud   {I@1}
(~f0.0) goto (16|M0)                         L6088                  L6088                
L5944:
        mov (16|M0)              r102.0<1>:ud  r12.0<1;1,0>:ud                  {F@2}
        mov (16|M0)              r116.0<1>:ud  r10.0<1;1,0>:ud                  {F@1}
        mov (16|M0)              r114.0<1>:ud  r8.0<1;1,0>:ud                  
        mov (16|M0)              r112.0<1>:ud  r126.0<1;1,0>:ud                
        mov (16|M0)              r110.0<1>:f   r124.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r108.0<1>:f   r122.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r106.0<1>:f   r120.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r104.0<1>:f   r118.0<1;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r1.0<2>:d     r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r1.1<2>:d     r2.2<0;1,0>:d                    {I@7}
(W)     jmpi                                 L4584                                
L6088:
        join (16|M0)                         L8280                                
// Epilogue, per token t < m and row r: the subgroup sum (the halves, then the eight lanes, pairwise as
// moe_router_block reduces), and lane 0 stores y[t * stride + first + r] (store.ugm.d32x1t); a second row
// past n is not stored.
L6104:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r1.6<0;1,0>:d     0:w              
(f0.1)  goto (16|M0)                         L8280                  L8280                
L6136:
(W)     mov (16|M0)              r4.0<1>:ud    0x0:ud                             
        mov (16|M0)              r4.0<1>:f     r82.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (8|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r2.2<1>:d     r99.6<0;1,0>:d    2:w              
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r100.0<1;1,0>:w   0:w              
        sync.nop                             null                             {Compacted,$7.src}
(W)     addc (1|M0)              r11.0<1>:ud   r2.2<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r2.3<1>:ud    r99.6<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$3.src}
(W)     add (1|M0)               r8.4<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r8.5<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add3 (1|M0)              r99.0<1>:ud   r3.0<0;0>:ud      r2.3<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r6.0<1>:f     r8.4<0;1,0>:f     r8.5<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L6416                  L6416                
L6376:
(W)     mov (1|M0)               r4.0<2>:f     r11.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r99.0<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6416:
        join (16|M0)                         L8280                                
L6432:
// Token 0, row first + 1.
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$15.src}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r99.1<0;1,0>:ud   r2.0<0;1,0>:ud  
        cmp (16|M0)   (eq)f0.0   null<1>:w     r100.0<1;1,0>:w   0:w              
        mov (16|M0)              r3.0<1>:f     r84.0<1;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L6712                  L6712                
L6656:
(W)     addc (1|M0)              r3.0<1>:ud    r11.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r99.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r12:1   0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6712:
        join (16|M0)                         L8280                                
L6728:
// Token 1 (m > 1), rows first and first + 1.
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r1.6<0;1,0>:d     1:w              
(f1.1)  goto (16|M0)                         L8280                  L8280                
L6760:
(W)     mov (16|M0)              r4.0<1>:ud    0x0:ud                             
        mov (16|M0)              r4.0<1>:f     r86.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (8|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r2.2<1>:d     r2.1<0;1,0>:d     2:w              
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r100.0<1;1,0>:w   0:w              
(W)     addc (1|M0)              r9.0<1>:ud    r11.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r2.3<1>:ud    r2.1<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r8.4<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r8.5<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add3 (1|M0)              r11.1<1>:ud   r3.0<0;0>:ud      r99.0<0;0>:ud     r2.3<0>:ud       {I@1}
(W)     add (1|M0)               r2.0<1>:f     r8.4<0;1,0>:f     r8.5<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L7024                  L7024                
L6984:
(W)     mov (1|M0)               r4.0<2>:f     r9.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r11.1<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r2:1    0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7024:
        join (16|M0)                         L8280                                
L7040:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$11.src}
        mov (16|M0)              r3.0<1>:ud    r88.0<1;1,0>:ud                 
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L7240                  L7240                
L7176:
(W)     addc (1|M0)              r3.0<1>:ud    r9.0<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r11.1<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r2:1    0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7240:
        join (16|M0)                         L8280                                
L7256:
// Token 2 (m > 2).
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r1.6<0;1,0>:ud    0x2:uw             
(~f0.1) goto (16|M0)                         L8280                  L8280                
L7288:
(W)     mov (16|M0)              r4.0<1>:ud    0x0:ud                             
        mov (16|M0)              r4.0<1>:f     r90.0<1;1,0>:f                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$12.src}
(W)     add (8|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r2.2<1>:d     r2.1<0;1,0>:d     3:w              
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r100.0<1;1,0>:w   0:w              
(W)     addc (1|M0)              r9.0<1>:ud    r11.0<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r2.3<1>:ud    r2.1<0;1,0>:ud    29:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r8.4<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r8.5<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add3 (1|M0)              r11.1<1>:ud   r3.0<0;0>:ud      r99.0<0;0>:ud     r2.3<0>:ud       {I@1}
(W)     add (1|M0)               r2.0<1>:f     r8.4<0;1,0>:f     r8.5<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L7552                  L7552                
L7512:
(W)     mov (1|M0)               r4.0<2>:f     r9.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r11.1<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r2:1    0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7552:
        join (16|M0)                         L8280                                
L7568:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$13.src}
        mov (16|M0)              r3.0<1>:ud    r92.0<1;1,0>:ud                 
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L7768                  L7768                
L7704:
(W)     addc (1|M0)              r3.0<1>:ud    r9.0<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r11.1<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r2:1    0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7768:
        join (16|M0)                         L8280                                
L7784:
// Token 3 (m > 3).
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r1.6<0;1,0>:d     3:w              
(f1.0)  goto (16|M0)                         L8280                  L8280                
L7816:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$14.src}
        mov (16|M0)              r6.0<1>:f     r94.0<1;1,0>:f                   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    0xC:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.1<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r100.0<1;1,0>:w   0:w              
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(W)     addc (1|M0)              r12.0<1>:ud   r11.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r2.2<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r2.3<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f  
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add3 (1|M0)              r11.0<1>:ud   r5.0<0;0>:ud      r99.0<0;0>:ud     r4.0<0>:ud       {I@1}
(~f0.1) goto (16|M0)                         L8072                  L8072                
L8032:
(W)     mov (1|M0)               r4.0<2>:f     r12.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r4.1<2>:d     r11.0<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r2:1    0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8072:
        join (16|M0)                         L8280                                
L8088:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$15.src}
        mov (16|M0)              r3.0<1>:ud    r96.0<1;1,0>:ud                 
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.2<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L8280                  L8280                
L8224:
(W)     addc (1|M0)              r3.0<1>:ud    r12.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r11.0<0;1,0>:ud  {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r6      r2:1    0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
// Exit: the thread ends.
L8280:
        join (16|M0)                         L8296                                
L8296:
(W)     mov (8|M0)               r127.0<1>:f   r98.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L8320:
(W)     mov (16|M0)              null<1>:ud    0xFF4748F5:ud                             
(W)     mov (16|M0)              null<1>:ud    0xB203343:ud                             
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
