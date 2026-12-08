// moe_q4k_f16(words, weights, counts, order, starts, y, k, n, capacity): a batch's Q4_K expert down projections on
// the matrix engine, grouped by expert. Group (x, y, e): token tiles 3x .. 3x + 2 of expert e's list (8 entries
// each), rows 128y .. + 127 (subgroup s of 8: rows 128y + 16s .. + 15 as two row tiles of 8, lane = row). The
// weights are interleaved in groups of eight rows (see the baseline). Per 32 values of k it reads both row tiles'
// headers and nibbles, converts the nibbles to FP16 B operands once, then for each live token tile block-reads its
// A operands (lo, hi) and runs dpas against ones (the activations' sum) and against each row tile; the sums take
// prod * d * scale, then total * -dmin * min, as in the one-tile kernel. Part of the state lives in scratch.
// dpas operands: r113 / r104 = a tile's A lo / hi; r75 = ones (then a product); r43/r35 and r27/r19 = the B
// operands (lo, hi) of row tiles 0 and 1; r51 = total. Baseline ../moe_q4k_f16.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: the kernel arguments.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r83.0<1>:ud   r0.0<1;1,0>:ud                  
        sync.nop                             null                             {Compacted,$0.dst}
(W)     and (1|M0)               r2.7<1>:ud    r83.5<0;1,0>:ud   0xFFFFFC00:ud              {I@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r127.1<1>:d   r83.7<0;1,0>:d                   {A@1}
(W)     mul (1|M0)               r127.4<1>:d   r83.1<0;1,0>:d    24:w              
(W)     shl (1|M0)               r5.2<1>:d     r127.1<0;1,0>:d   2:w               {I@2}
(W)     shr (1|M0)               r127.2<1>:ud  r127.1<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r5.2<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r127.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r5.1<2>:ud    r127.0<0;0>:ud    r127.2<0;0>:ud    r1.5<0>:ud       {I@1}
// send: load counts[e], the length of expert e's list.
(W)     send.ugm (1|M0)          r78      r5      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (8|M0)               r77.0<1>:f    r78.0<1;1,0>:f                   {Compacted,$1.dst}
// send: spill to scratch.
(W)     send.dc0 (8|M0)          null     r83     r78:1   0x0            0x020F0000           {$2} // wr:1h+1, rd:0; hword scratch block write x1
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r127.4<0;1,0>:ud  r77.0<0;1,0>:ud  {F@1}
// A group past its expert's list leaves.
(~f0.0) goto (8|M0)                          L21656                  L21656                
L304:
(W)     addc (1|M0)              r3.0<1>:ud    r5.2<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r88.0<1>:d    r83.6<0;1,0>:d    7:w               {Compacted}
(W)     mov (1|M0)               r127.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r4.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r4.1<2>:ud    r127.0<0;0>:ud    r127.2<0;0>:ud    r2.1<0>:ud       {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r127.1<0;1,0>:ud  r2.12<0;1,0>:uw 
// send: load starts[e], the first tile of the list.
(W)     send.ugm (1|M0)          r3       r4      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mach (1|M0)              r77.0<1>:ud   r127.1<0;1,0>:ud  r2.6<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r89.0<1>:d    r83.8<0;1,0>:ub   4:w              
(W)     mov (1|M0)               r76.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (16|M0)              r118.0<1>:f   r88.0<1;1,0>:f                   {Compacted,I@2}
(W)     addc (1|M0)              r127.0<1>:ud  r76.0<0;1,0>:ud   r127.4<0;1,0>:ud {AccWrEn,I@1}
(W)     shr (1|M0)               r127.7<1>:ud  r2.4<0;1,0>:ud    5:w              
(W)     mov (1|M0)               r85.0<1>:f    r127.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r127.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     mov (8|M0)               r120.0<1>:f   r78.0<1;1,0>:f                   {Compacted}
(W)     add (1|M0)               r86.0<1>:ud   r127.0<0;1,0>:ud  r77.0<0;1,0>:ud  {Compacted,I@1}
(W)     shr (1|M0)               r127.0<1>:ud  r2.4<0;1,0>:ud    1:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r127.7<0;1,0>:d   0:w              
(W)     mov (1|M0)               r91.0<1>:d    r1.6<0;1,0>:d                   
(W)     mov (1|M0)               r84.0<1>:d    r1.7<0;1,0>:d                   
(W)     mov (1|M0)               r82.0<1>:f    r1.0<0;1,0>:f                    {Compacted}
(W)     add3 (1|M0)              r90.0<1>:d    r120.0<0;0>:d     -r127.4<0;0>:d    7:w               {F@2}
(W)     mov (1|M0)               r64.0<1>:d    r1.1<0;1,0>:d                   
// send: spill to scratch.
(W)     send.dc0 (16|M0)         null     r83     r88:4   0x0            0x020F2001           {A@2,$4} // wr:1h+4, rd:0; hword scratch block write x4
// send: spill to scratch.
(W)     send.dc0 (8|M0)          null     r83     r64:1   0x0            0x020F000B           {A@1,$5} // wr:1h+1, rd:0; hword scratch block write x1
(W)     add (1|M0)               r127.3<1>:d   r120.0<0;1,0>:d   -r127.4<0;1,0>:d
(W)     addc (1|M0)              r3.0<1>:ud    r3.0<0;1,0>:ud    r127.4<0;1,0>:ud {AccWrEn,$3.dst}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    r127.0<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r114.0<1>:ud  r3.0<0;1,0>:ud    r127.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r113.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r127.0<0;1,0>:ud  r4.0<0;1,0>:uw   {I@4}
(W)     mach (1|M0)              r127.0<1>:d   r127.0<0;1,0>:ud  r4.0<0;1,0>:d   
(W)     mov (1|M0)               r87.0<1>:f    r113.0<0;1,0>:f                  {Compacted,I@3}
(W)     add (1|M0)               r81.0<1>:d    r114.0<0;1,0>:d   r127.0<0;1,0>:d  {Compacted,I@1}
(W)     shr (1|M0)               r127.0<1>:ud  r2.4<0;1,0>:ud    8:w              
        sync.nop                             null                             {Compacted,F@1}
// send: spill to scratch.
(W)     send.dc0 (16|M0)         null     r83     r84:4   0x0            0x020F2005           {$6} // wr:1h+4, rd:0; hword scratch block write x4
(W)     mul (1|M0)               acc0.0<1>:ud  r127.0<0;1,0>:ud  0x480:uw              {I@1}
(W)     mach (1|M0)              r11.0<1>:ud   r127.0<0;1,0>:ud  0x480:ud              {AccWrEn}
(W)     add (1|M0)               r127.0<1>:d   r118.0<0;1,0>:d   r119.0<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r127.1<0;1,0>:ud  r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r46.0<1>:ud   r127.1<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r127.5<1>:ud  r10.0<0;1,0>:ud                  {I@3}
(W)     mov (1|M0)               r45.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r127.6<1>:d   r11.0<0;1,0>:d                  
(W)     addc (1|M0)              r3.0<1>:ud    r45.0<0;1,0>:ud   r127.0<0;1,0>:ud {AccWrEn,I@2}
// send: spill to scratch.
(W)     send.dc0 (16|M0)         null     r83     r81:2   0x0            0x020F1009           {$7} // wr:1h+2, rd:0; hword scratch block write x2
(W)     mov (1|M0)               r127.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r127.0<1>:ud  r127.0<0;1,0>:ud  r46.0<0;1,0>:ud  {Compacted,I@1}
(W)     shr (1|M0)               r127.1<1>:ud  r127.0<0;1,0>:ud  3:w               {I@1}
(W)     shl (1|M0)               r127.2<1>:d   r127.0<0;1,0>:d   29:w               {Compacted}
(W)     shr (1|M0)               r127.0<1>:ud  r3.0<0;1,0>:ud    3:w              
(W)     or (1|M0)                r127.0<1>:d   r127.0<0;1,0>:d   r127.2<0;1,0>:d  {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r127.0<0;1,0>:ud  r127.10<0;1,0>:uw {I@1}
(W)     mach (1|M0)              r103.0<1>:ud  r127.0<0;1,0>:ud  r127.5<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r102.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r127.0<0;1,0>:ud  r127.12<0;1,0>:uw
(W)     mach (1|M0)              r127.0<1>:d   r127.0<0;1,0>:ud  r127.6<0;1,0>:d 
(W)     mul (1|M0)               acc0.0<1>:d   r127.5<0;1,0>:ud  r127.2<0;1,0>:uw
(W)     add (1|M0)               r127.2<1>:d   r103.0<0;1,0>:d   r127.0<0;1,0>:d  {Compacted,I@2}
(W)     mach (1|M0)              r127.0<1>:d   r127.5<0;1,0>:ud  r127.1<0;1,0>:d 
(W)     addc (1|M0)              r79.0<1>:ud   r102.0<0;1,0>:ud  r1.2<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r127.1<1>:d   r127.2<0;1,0>:d   r127.0<0;1,0>:d  {I@2}
(W)     mov (1|M0)               r127.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r80.0<1>:ud   r127.0<0;0>:ud    r127.1<0;0>:ud    r1.3<0>:ud       {I@1}
// send: spill to scratch.
(W)     send.dc0 (16|M0)         null     r83     r79:2   0x0            0x020F100C           {A@1,$8} // wr:1h+2, rd:0; hword scratch block write x2
// Zero the sums of the three token tiles and two row tiles.
(~f1.1) goto (8|M0)                          L1816                  L1816                
L1224:
        mov (8|M0)               r11.0<1>:ud   0x0:ud                             
        mov (8|M0)               r12.0<1>:ud   0x0:ud                             
        mov (8|M0)               r13.0<1>:ud   0x0:ud                             
        mov (8|M0)               r14.0<1>:ud   0x0:ud                             
        mov (8|M0)               r15.0<1>:ud   0x0:ud                             
        mov (8|M0)               r16.0<1>:ud   0x0:ud                             
        mov (8|M0)               r17.0<1>:ud   0x0:ud                             
        mov (8|M0)               r18.0<1>:ud   0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r4.0<1>:ud    0x0:ud                             
        mov (8|M0)               r5.0<1>:ud    0x0:ud                             
        mov (8|M0)               r6.0<1>:ud    0x0:ud                             
        mov (8|M0)               r7.0<1>:ud    0x0:ud                             
        mov (8|M0)               r8.0<1>:ud    0x0:ud                             
        mov (8|M0)               r9.0<1>:ud    0x0:ud                             
        mov (8|M0)               r10.0<1>:ud   0x0:ud                             
        mov (8|M0)               r59.0<1>:ud   0x0:ud                             
        mov (8|M0)               r60.0<1>:ud   0x0:ud                             
        mov (8|M0)               r61.0<1>:ud   0x0:ud                             
        mov (8|M0)               r62.0<1>:ud   0x0:ud                             
        mov (8|M0)               r63.0<1>:ud   0x0:ud                             
        mov (8|M0)               r64.0<1>:ud   0x0:ud                              {$5.src}
        mov (8|M0)               r65.0<1>:ud   0x0:ud                             
        mov (8|M0)               r66.0<1>:ud   0x0:ud                             
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted,$6.src}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted,$4.src}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1816                  L10936                
L1816:
        join (8|M0)                          L10936                                
L1832:
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r114     r83     null:0  0x0            0x024C2000           {$9} // wr:1h+0, rd:4; hword scratch block read x4
(W)     shl (1|M0)               r28.0<1>:d    r2.4<0;1,0>:d     4:w               {Compacted}
(W)     shr (1|M0)               r29.0<1>:ud   r2.4<0;1,0>:ud    28:w              
(W)     shl (1|M0)               r30.0<1>:d    r2.4<0;1,0>:d     5:w               {Compacted}
(W)     shr (1|M0)               r31.0<1>:ud   r2.4<0;1,0>:ud    27:w              
(W)     mov (1|M0)               r127.2<1>:d   15:w                              
// send: spill to scratch.
(W)     send.dc0 (16|M0)         null     r83     r28:4   0x0            0x020F200E           {A@2,$10} // wr:1h+4, rd:0; hword scratch block write x4
        mov (8|M0)               r92.0<1>:ud   0x0:ud                              {F@7}
        mov (8|M0)               r93.0<1>:ud   0x0:ud                              {F@7}
        mov (8|M0)               r94.0<1>:ud   0x0:ud                              {F@6}
        mov (8|M0)               r95.0<1>:ud   0x0:ud                              {F@5}
        mov (8|M0)               r96.0<1>:ud   0x0:ud                              {F@4}
        mov (8|M0)               r97.0<1>:ud   0x0:ud                              {F@3}
        mov (8|M0)               r98.0<1>:ud   0x0:ud                              {F@2}
        mov (8|M0)               r99.0<1>:ud   0x0:ud                              {F@1}
        mov (8|M0)               r84.0<1>:ud   0x0:ud                              {$6.src}
        mov (8|M0)               r85.0<1>:ud   0x0:ud                             
        mov (8|M0)               r86.0<1>:ud   0x0:ud                             
        mov (8|M0)               r87.0<1>:ud   0x0:ud                             
        mov (8|M0)               r88.0<1>:ud   0x0:ud                              {$4.src}
        mov (8|M0)               r89.0<1>:ud   0x0:ud                             
        mov (8|M0)               r90.0<1>:ud   0x0:ud                             
        mov (8|M0)               r91.0<1>:ud   0x0:ud                             
        mov (8|M0)               r67.0<1>:ud   0x0:ud                             
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
(W)     shr (1|M0)               r19.0<1>:ud   r117.0<0;1,0>:ud  3:w               {$9.dst}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r19.0<0;1,0>:d    0:w               {I@1}
(W)     add3 (1|M0)              r19.0<1>:d    r114.0<0;0>:d     -r127.4<0;0>:d    7:w              
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted,$5.src}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r4.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r5.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r7.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r13.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r14.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r15.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r16.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r17.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r18.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r127.0<1>:d   0:w                              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r19.0<0;1,0>:ud   0xF:uw              {I@2}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r19.0<0;1,0>:ud   0x17:uw             
// Loop over k in steps of 32 values (sub-block j = step % 8 of block step / 8).
L2544:
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r112     r83     null:0  0x0            0x022C100C           {$3} // wr:1h+0, rd:2; hword scratch block read x2
(W)     shr (1|M0)               r126.0<1>:ud  r127.0<0;1,0>:ud  3:w               {I@3}
(W)     and (1|M0)               r115.2<1>:d   r127.0<0;1,0>:d   7:w               {Compacted,$14.dst}
(W)     mul (1|M0)               r115.0<1>:d   r126.0<0;1,0>:d   1152:w               {Compacted,I@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r115.2<0;1,0>:ud  0x4:uw              {I@2}
(W)     shl (1|M0)               r35.5<1>:d    r115.2<0;1,0>:d   3:w               {$4.dst}
(W)     shl (1|M0)               r124.0<1>:d   r115.2<0;1,0>:d   7:w               {Compacted}
(W)     add (1|M0)               r35.6<1>:d    r35.5<0;1,0>:d    -32:w               {I@2}
(W)     and (1|M0)               r35.4<1>:d    r124.0<0;1,0>:d   768:w               {Compacted,I@2}
(W)     addc (1|M0)              r40.0<1>:ud   r112.0<0;1,0>:ud  r115.0<0;1,0>:ud {AccWrEn,$3.dst}
(W)     mov (1|M0)               r125.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r116.0<1>:ud  r40.0<0;1,0>:ud   0x10:ud              {AccWrEn,I@2}
(W)     add (1|M0)               r35.7<1>:ud   r125.0<0;1,0>:ud  r113.0<0;1,0>:ud {Compacted,I@2}
(W)     mov (1|M0)               r122.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r117.0<1>:ud  r40.0<0;1,0>:ud   0x20:ud              {AccWrEn}
(W)     add (1|M0)               r125.1<2>:ud  r122.0<0;1,0>:ud  r35.7<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r120.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               r36.4<2>:d    r117.0<0;1,0>:d                  {I@3}
(W)     add (1|M0)               r36.5<2>:ud   r120.0<0;1,0>:ud  r35.7<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r125.0<2>:f   r116.0<0;1,0>:f                  {Compacted}
(W)     mov (2|M0)               r119.0<1>:ud  r36.4<1;1,0>:ud                  {I@1}
(W)     mov (1|M0)               r124.2<2>:d   r40.0<0;1,0>:d                  
// send: load the packed scale and minimum words of a row tile (uniform: lane l's word is element l).
(W)     send.ugm (1|M0)          r113     r119    null:0  0x0            0x0210C580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     addc (1|M0)              r119.0<1>:ud  r40.0<0;1,0>:ud   0x40:ud              {AccWrEn,$3.src}
(W)     mov (1|M0)               r124.3<2>:d   r35.7<0;1,0>:d                  
(W)     mov (1|M0)               r118.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted,$1.src}
(W)     addc (1|M0)              r122.0<1>:ud  r40.0<0;1,0>:ud   0x60:ud              {AccWrEn}
(W)     mov (1|M0)               r41.0<2>:f    r119.0<0;1,0>:f                  {Compacted,I@4}
(W)     mov (1|M0)               r116.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted,F@2}
(W)     add (1|M0)               r41.1<2>:ud   r118.0<0;1,0>:ud  r35.7<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r42.0<2>:f    r122.0<0;1,0>:f                  {Compacted,I@3}
(W)     add (1|M0)               r42.1<2>:ud   r116.0<0;1,0>:ud  r35.7<0;1,0>:ud  {I@2}
(W)     mov (2|M0)               r121.0<1>:f   r125.0<1;1,0>:f                  {Compacted}
(W)     mov (2|M0)               r123.0<1>:ud  r124.2<1;1,0>:ud                
(W)     mov (2|M0)               r117.0<1>:f   r41.0<1;1,0>:f                   {Compacted,A@3}
(W)     mov (2|M0)               r115.0<1>:f   r42.0<1;1,0>:f                   {Compacted,A@2}
// send: load d[8] or dmin[8] of a row tile (uniform; lane l's half is element l).
(W)     send.ugm (1|M0)          r35      r121    null:0  0x0            0x0210B580           {A@3,$4} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        sync.nop                             null                             {Compacted,I@1}
// send: load d[8] or dmin[8] of a row tile.
(W)     send.ugm (1|M0)          r36      r123    null:0  0x0            0x0210B580           {$2} // wr:1+0, rd:1; load.ugm.d32x4t.a64
// send: load a packed scale and minimum word of a row tile.
(W)     send.ugm (1|M0)          r112     r117    null:0  0x0            0x0210C580           {A@2,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// send: load a packed scale and minimum word of a row tile.
(W)     send.ugm (1|M0)          r39      r115    null:0  0x0            0x0210C580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Row tile 0's scale and minimum: sub-blocks 0..3 take 6 bits of the first two words, 4..7 add the third word.
(f1.0)  goto (8|M0)                          L3256                  L3256                
L3088:
        sync.nop                             null                             {Compacted,$4.dst}
        shr (8|M0)               acc0.0<1>:ud  r113.0<1;1,0>:ud  r35.6<0;1,0>:d   {$3.dst}
        shr (8|M0)               acc2.0<1>:ud  r112.0<1;1,0>:ud  r35.6<0;1,0>:d   {$5.dst}
        shr (8|M0)               r55.0<1>:ud   acc0.0<1;1,0>:ud  2:w               {$13.dst}
        shr (8|M0)               acc0.0<1>:ud  r39.0<1;1,0>:ud   r35.6<0;1,0>:d   {$6.dst}
        shr (8|M0)               r56.0<1>:ud   acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    48:w               {Compacted,I@3}
        and (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r38.0<1>:ud   acc0.0<1;0>:ud    r127.2<0;0>:ud    r55.0<1>:ud      {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r37.0<1>:ud   acc0.0<1;0>:ud    r127.2<0;0>:ud    r56.0<1>:ud      {I@3} // s0&s1|s2
        goto (8|M0)                          L3256                  L3336                
L3256:
        join (8|M0)                          L3336                                
L3272:
        sync.allwr                           ($4,$9)                
        shr (8|M0)               r114.0<1>:ud  r113.0<1;1,0>:ud  r35.5<0;1,0>:d   {$3.dst}
        shr (8|M0)               r113.0<1>:ud  r112.0<1;1,0>:ud  r35.5<0;1,0>:d   {$5.dst}
        and (8|M0)               r38.0<1>:d    r114.0<1;1,0>:d   63:w               {Compacted,I@2}
        and (8|M0)               r37.0<1>:d    r113.0<1;1,0>:d   63:w               {Compacted,I@2}
L3336:
        join (8|M0)                          L10936                                
L3352:
(W)     addc (1|M0)              r118.0<1>:ud  r40.0<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r112.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted,$5.dst}
(W)     addc (1|M0)              r120.0<1>:ud  r118.0<0;1,0>:ud  r35.4<0;1,0>:ud  {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r121.0<1>:ud  r112.0<0;1,0>:ud  r35.7<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r111.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r40.2<2>:d    r120.0<0;1,0>:d                  {I@3}
(W)     add (1|M0)               r40.3<2>:ud   r111.0<0;1,0>:ud  r121.0<0;1,0>:ud {Compacted,I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r45.0<1>:ud   r40.2<1;1,0>:ud                  {I@1}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     addc (1|M0)              r27.0<1>:ud   r45.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@1}
// send: block-read 128 bytes of a row tile's nibble words 8 (j / 2) .. + 7 (uniform).
(W)     send.ugm (1|M0)          r19      r45     null:0  0x0            0x0240E580           {$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r124.0<1>:ud  acc0.0<0;1,0>:ud  r45.1<0;1,0>:ud 
(W)     addc (1|M0)              r56.0<1>:ud   r40.0<0;1,0>:ud   r127.5<0;1,0>:ud {AccWrEn}
        sync.allrd                           ($0,$7)                
(W)     mov (1|M0)               r82.0<1>:f    r27.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r110.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r126.0<1>:ud  r56.0<0;1,0>:ud   0x10:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r52.4<1>:ud   r110.0<0;0>:ud    r35.7<0;0>:ud     r127.6<0>:ud     {I@2}
(W)     mov (1|M0)               r108.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r28.0<1>:ud   r56.0<0;1,0>:ud   0x20:ud              {AccWrEn,$10.src}
(W)     mov (1|M0)               r102.0<2>:f   r126.0<0;1,0>:f                  {Compacted,I@4}
(W)     mov (1|M0)               r106.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r29.0<1>:ud   r56.0<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     add (1|M0)               r102.1<2>:ud  r108.0<0;1,0>:ud  r52.4<0;1,0>:ud  {I@4}
(W)     mov (1|M0)               r104.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r30.0<1>:ud   r56.0<0;1,0>:ud   0x60:ud              {AccWrEn}
(W)     mov (2|M0)               r107.0<1>:f   r102.0<1;1,0>:f                  {Compacted,A@1}
(W)     mov (1|M0)               r102.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     mov (1|M0)               r57.0<2>:f    r56.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r57.1<2>:d    r52.4<0;1,0>:d                  
(W)     mov (1|M0)               r103.0<2>:f   r28.0<0;1,0>:f                   {Compacted,$9.src}
(W)     add (1|M0)               r103.1<2>:ud  r106.0<0;1,0>:ud  r52.4<0;1,0>:ud 
(W)     mov (1|M0)               r116.0<2>:f   r29.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r116.1<2>:ud  r104.0<0;1,0>:ud  r52.4<0;1,0>:ud  {I@5}
(W)     mov (1|M0)               r117.0<2>:f   r30.0<0;1,0>:f                   {Compacted,I@5}
(W)     add (1|M0)               r117.1<2>:ud  r102.0<0;1,0>:ud  r52.4<0;1,0>:ud  {I@4}
(W)     mov (1|M0)               r82.1<1>:ud   r124.0<0;1,0>:ud                
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (2|M0)               r109.0<1>:f   r57.0<1;1,0>:f                   {Compacted,A@4}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (2|M0)               r105.0<1>:f   r103.0<1;1,0>:f                  {Compacted,A@4}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (2|M0)               r101.0<1>:f   r117.0<1;1,0>:f                  {Compacted,A@2}
(W)     mov (2|M0)               r103.0<1>:f   r116.0<1;1,0>:f                  {Compacted}
// send: load d[8] or dmin[8] of a row tile.
(W)     send.ugm (1|M0)          r52      r107    null:0  0x0            0x0210B580           {$7} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        sync.nop                             null                             {Compacted,I@1}
// send: block-read 128 bytes of a row tile's nibble words.
(W)     send.ugm (1|M0)          r23      r82     null:0  0x0            0x0240E580           {$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
// send: load d[8] or dmin[8] of a row tile.
(W)     send.ugm (1|M0)          r55      r109    null:0  0x0            0x0210B580           {A@4,$13} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        sync.nop                             null                             {Compacted,$6.src}
// send: load a packed scale and minimum word of a row tile.
(W)     send.ugm (1|M0)          r115     r105    null:0  0x0            0x0210C580           {A@3,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// send: load a packed scale and minimum word of a row tile.
(W)     send.ugm (1|M0)          r43      r101    null:0  0x0            0x0210C580           {A@2,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// send: load a packed scale and minimum word of a row tile.
(W)     send.ugm (1|M0)          r114     r103    null:0  0x0            0x0210C580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Row tile 1's scale and minimum.
(f1.0)  goto (8|M0)                          L4168                  L4168                
L4008:
        shr (8|M0)               acc0.0<1>:ud  r115.0<1;1,0>:ud  r35.6<0;1,0>:d   {$14.dst}
        shr (8|M0)               acc2.0<1>:ud  r114.0<1;1,0>:ud  r35.6<0;1,0>:d   {$9.dst}
        shr (8|M0)               r58.0<1>:ud   acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r43.0<1;1,0>:ud   r35.6<0;1,0>:d   {$15.dst}
        shr (8|M0)               r57.0<1>:ud   acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r58.0<1>:d    r58.0<1;1,0>:d    48:w               {Compacted,I@3}
        and (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r54.0<1>:ud   acc0.0<1;0>:ud    r127.2<0;0>:ud    r58.0<1>:ud      {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r53.0<1>:ud   acc0.0<1;0>:ud    r127.2<0;0>:ud    r57.0<1>:ud      {I@3} // s0&s1|s2
        goto (8|M0)                          L4168                  L4240                
L4168:
        join (8|M0)                          L4240                                
L4184:
        shr (8|M0)               r100.0<1>:ud  r115.0<1;1,0>:ud  r35.5<0;1,0>:d   {$14.dst}
        sync.nop                             null                             {Compacted,$9.dst}
        shr (8|M0)               r82.0<1>:ud   r114.0<1;1,0>:ud  r35.5<0;1,0>:d   {$0.src}
        and (8|M0)               r54.0<1>:d    r100.0<1;1,0>:d   63:w               {Compacted,I@2}
        and (8|M0)               r53.0<1>:d    r82.0<1;1,0>:d    63:w               {Compacted,I@2}
L4240:
        join (8|M0)                          L10936                                
L4256:
(W)     addc (1|M0)              r125.0<1>:ud  r56.0<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r81.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
(W)     addc (1|M0)              r123.0<1>:ud  r125.0<0;1,0>:ud  r35.4<0;1,0>:ud  {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     add (1|M0)               r124.0<1>:ud  r81.0<0;1,0>:ud   r52.4<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r80.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$8.src}
(W)     mov (1|M0)               r56.0<2>:f    r123.0<0;1,0>:f                  {Compacted,I@3}
(W)     add (1|M0)               r56.1<2>:ud   r80.0<0;1,0>:ud   r124.0<0;1,0>:ud {Compacted,I@1}
(W)     mov (2|M0)               r46.0<1>:f    r56.0<1;1,0>:f                   {Compacted,A@1}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     addc (1|M0)              r39.0<1>:ud   r46.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@1}
// send: block-read 128 bytes of a row tile's nibble words.
(W)     send.ugm (1|M0)          r27      r46     null:0  0x0            0x0240E580           {$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r123.0<1>:ud  acc0.0<0;1,0>:ud  r46.1<0;1,0>:ud 
(W)     mov (1|M0)               r118.0<1>:f   r39.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r118.1<1>:ud  r123.0<0;1,0>:ud                 {I@1}
// send: block-read 128 bytes of a row tile's nibble words.
(W)     send.ugm (1|M0)          r31      r118    null:0  0x0            0x0240E580           {A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(f0.1)  goto (8|M0)                          L10880                  L10880                
// Unpack: the low or high nibbles of the words (j odd shifts by 4) to FP16, four values per word, into the
// B operands lo (values 0..15) and hi (16..31) of both row tiles.
L4464:
(W)     shl (1|M0)               r79.0<1>:d    r127.0<0;1,0>:d   2:w               {Compacted}
        mov (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:hf                 
(W)     and (1|M0)               r51.0<1>:d    r79.0<0;1,0>:d    4:w               {Compacted,I@1}
        mov (8|M0)               acc1.0<1>:f   r36.0<1;1,0>:hf                  {$2.dst}
        sync.allwr                           ($4,$12)                
        shr (8|M0)               r35.0<1>:ud   r19.0<1;1,0>:ud   r51.0<0;1,0>:d   {A@1}
        mov (8|M0)               r79.0<1>:f    r38.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r36.0<1>:ud   r20.0<1;1,0>:ud   r51.0<0;1,0>:d   {F@2}
        shr (8|M0)               r56.0<1>:ud   r25.0<1;1,0>:ud   r51.0<0;1,0>:d   {$0.dst}
        and (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    252645135:d               {I@3}
        shr (8|M0)               r119.0<1>:ud  r23.0<1;1,0>:ud   r51.0<0;1,0>:d  
        shr (8|M0)               r19.0<1>:ud   r26.0<1;1,0>:ud   r51.0<0;1,0>:d  
        sync.nop                             null                             {Compacted,$9.src}
        mul (8|M0)               r103.0<1>:f   acc1.0<1;1,0>:f   r79.0<1;1,0>:f   {Compacted,F@1}
        and (8|M0)               r82.0<1>:d    r56.0<1;1,0>:d    252645135:d               {I@4}
        mov (8|M0)               r38.0<4>:ub   r35.3<4;1,0>:ub                  {I@4}
        and (8|M0)               r79.0<1>:d    r36.0<1;1,0>:d    252645135:d               {F@1}
        mov (8|M0)               r77.0<1>:f    r37.0<1;1,0>:ud                  {Compacted}
        shr (8|M0)               r58.0<1>:ud   r21.0<1;1,0>:ud   r51.0<0;1,0>:d  
        shr (8|M0)               r105.0<1>:ud  r22.0<1;1,0>:ud   r51.0<0;1,0>:d   {$14.src}
        shr (8|M0)               r57.0<1>:ud   r24.0<1;1,0>:ud   r51.0<0;1,0>:d  
        mov (8|M0)               r40.0<4>:ub   r35.1<4;1,0>:ub                 
        mov (8|M0)               r39.0<4>:ub   r35.2<4;1,0>:ub                 
        and (8|M0)               r107.0<1>:d   r119.0<1;1,0>:d   252645135:d               {I@7}
        and (8|M0)               r80.0<1>:d    r19.0<1;1,0>:d    252645135:d               {I@7}
        mov (8|M0)               r116.0<2>:hf  r38.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r37.0<4>:ub   r79.1<4;1,0>:ub                  {A@2}
        mov (8|M0)               r119.0<4>:ub  r82.3<4;1,0>:ub                 
        mov (8|M0)               r120.0<4>:ub  r82.2<4;1,0>:ub                 
        mul (8|M0)               r102.0<1>:f   -acc0.0<1;1,0>:f  r77.0<1;1,0>:f   {Compacted}
        and (8|M0)               r78.0<1>:d    r58.0<1;1,0>:d    252645135:d               {I@7}
        mov (8|M0)               r117.0<2>:hf  r40.0<4;1,0>:ub                  {I@7}
        sync.nop                             null                             {Compacted,$14.dst}
        mov (8|M0)               r115.0<2>:hf  r37.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r104.0<2>:hf  r119.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r44.0<2>:hf   r39.0<4;1,0>:ub                 
        and (8|M0)               r77.0<1>:d    r105.0<1;1,0>:d   252645135:d               {F@5}
        mov (8|M0)               r44.1<2>:uw   r116.0<2;1,0>:uw                 {F@1}
        and (8|M0)               r105.0<1>:d   r57.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r116.0<4>:ub  r80.3<4;1,0>:ub                 
        mov (8|M0)               r75.0<1>:f    r53.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r43.0<2>:hf   r35.0<4;1,0>:ub                  {$15.dst}
        mov (8|M0)               r45.0<2>:hf   r79.0<4;1,0>:ub                 
        mov (8|M0)               r26.0<4>:ub   r78.1<4;1,0>:ub                  {I@5}
        mov (8|M0)               r40.0<2>:hf   r120.0<4;1,0>:ub                
        mov (8|M0)               r122.0<4>:ub  r105.3<4;1,0>:ub                 {I@3}
        mov (8|M0)               r100.0<2>:hf  r116.0<4;1,0>:ub                 {I@3}
        mov (8|M0)               r43.1<2>:uw   r117.0<2;1,0>:uw                 {F@4}
        mov (8|M0)               r45.1<2>:uw   r115.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r40.1<2>:uw   r104.0<2;1,0>:uw                 {F@2}
        mov (8|M0)               r117.0<4>:ub  r80.2<4;1,0>:ub                 
        mov (8|M0)               r115.0<1>:f   r54.0<1;1,0>:ud                  {Compacted,I@3}
        mov (8|M0)               acc0.0<1>:f   r52.0<1;1,0>:hf                 
        sync.nop                             null                             {Compacted,$11.dst}
        shr (8|M0)               r54.0<1>:ud   r27.0<1;1,0>:ud   r51.0<0;1,0>:d   {F@2}
        mov (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:hf                  {$13.dst}
        mov (8|M0)               r118.0<4>:ub  r80.1<4;1,0>:ub                  {$1.src}
        mov (8|M0)               r24.0<4>:ub   r78.3<4;1,0>:ub                 
        mov (8|M0)               r23.0<4>:ub   r77.1<4;1,0>:ub                 
        mov (8|M0)               r21.0<4>:ub   r77.3<4;1,0>:ub                 
        mov (8|M0)               r124.0<4>:ub  r105.1<4;1,0>:ub                
        mov (8|M0)               r123.0<4>:ub  r105.2<4;1,0>:ub                
        mov (8|M0)               r35.0<4>:ub   r79.3<4;1,0>:ub                 
        mov (8|M0)               r113.0<2>:hf  r26.0<4;1,0>:ub                  {$3.dst}
        mov (8|M0)               r106.0<2>:hf  r122.0<4;1,0>:ub                
        mov (8|M0)               r42.0<2>:hf   r117.0<4;1,0>:ub                 {I@7}
        shr (8|M0)               r55.0<1>:ud   r28.0<1;1,0>:ud   r51.0<0;1,0>:d   {F@4}
        and (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    252645135:d               {I@7}
        mov (8|M0)               r42.1<2>:uw   r100.0<2;1,0>:uw                 {F@1}
        mul (8|M0)               r100.0<1>:f   -acc0.0<1;1,0>:f  r75.0<1;1,0>:f   {Compacted,I@1}
        shr (8|M0)               r104.0<1>:ud  r29.0<1;1,0>:ud   r51.0<0;1,0>:d  
        mov (8|M0)               r36.0<4>:ub   r79.2<4;1,0>:ub                 
        mov (8|M0)               r20.0<4>:ub   r107.1<4;1,0>:ub                
        mov (8|M0)               r126.0<4>:ub  r107.2<4;1,0>:ub                
        mov (8|M0)               r125.0<4>:ub  r107.3<4;1,0>:ub                
        mov (8|M0)               r47.0<2>:hf   r78.0<4;1,0>:ub                 
        mov (8|M0)               r25.0<4>:ub   r78.2<4;1,0>:ub                 
        mov (8|M0)               r22.0<4>:ub   r77.2<4;1,0>:ub                 
        mov (8|M0)               r101.0<2>:hf  r118.0<4;1,0>:ub                
        mov (8|M0)               r112.0<2>:hf  r24.0<4;1,0>:ub                 
        mov (8|M0)               r111.0<2>:hf  r23.0<4;1,0>:ub                 
        mov (8|M0)               r110.0<2>:hf  r21.0<4;1,0>:ub                 
        mov (8|M0)               r38.0<2>:hf   r123.0<4;1,0>:ub                
        mov (8|M0)               r114.0<2>:hf  r35.0<4;1,0>:ub                  {$9.dst}
        and (8|M0)               r104.0<1>:d   r104.0<1;1,0>:d   252645135:d               {I@7}
        mov (8|M0)               r47.1<2>:uw   r113.0<2;1,0>:uw                 {F@7}
        mov (8|M0)               r38.1<2>:uw   r106.0<2;1,0>:uw                 {F@2}
        mov (8|M0)               r35.0<2>:hf   r107.0<4;1,0>:ub                
        mov (8|M0)               r113.0<4>:ub  r54.3<4;1,0>:ub                 
        and (8|M0)               r106.0<1>:d   r55.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r107.0<2>:hf  r124.0<4;1,0>:ub                 {A@7}
        shr (8|M0)               r19.0<1>:ud   r31.0<1;1,0>:ud   r51.0<0;1,0>:d   {$1.dst}
        mov (8|M0)               r41.0<2>:hf   r80.0<4;1,0>:ub                 
        mov (8|M0)               r49.0<2>:hf   r77.0<4;1,0>:ub                 
        mov (8|M0)               r37.0<2>:hf   r105.0<4;1,0>:ub                
        shr (8|M0)               r53.0<1>:ud   r32.0<1;1,0>:ud   r51.0<0;1,0>:d  
        mov (8|M0)               r46.0<2>:hf   r36.0<4;1,0>:ub                 
        mov (8|M0)               r109.0<2>:hf  r20.0<4;1,0>:ub                 
        mov (8|M0)               r108.0<2>:hf  r125.0<4;1,0>:ub                
        mov (8|M0)               r48.0<2>:hf   r25.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r50.0<2>:hf   r22.0<4;1,0>:ub                  {I@7}
        shr (8|M0)               r118.0<1>:ud  r30.0<1;1,0>:ud   r51.0<0;1,0>:d  
        mov (8|M0)               r81.0<2>:hf   r113.0<4;1,0>:ub                 {I@5}
        mov (8|M0)               r41.1<2>:uw   r101.0<2;1,0>:uw                 {F@7}
        mov (8|M0)               r49.1<2>:uw   r111.0<2;1,0>:uw                 {F@7}
        mov (8|M0)               r37.1<2>:uw   r107.0<2;1,0>:uw                 {F@7}
        mov (8|M0)               r46.1<2>:uw   r114.0<2;1,0>:uw                 {F@6}
        mov (8|M0)               r48.1<2>:uw   r112.0<2;1,0>:uw                 {F@3}
        mov (8|M0)               r50.1<2>:uw   r110.0<2;1,0>:uw                 {F@2}
        mul (8|M0)               r101.0<1>:f   acc1.0<1;1,0>:f   r115.0<1;1,0>:f  {Compacted,I@6}
        mov (8|M0)               r111.0<4>:ub  r106.2<4;1,0>:ub                
        mov (8|M0)               r107.0<4>:ub  r104.3<4;1,0>:ub                
        mov (8|M0)               r114.0<4>:ub  r54.2<4;1,0>:ub                 
        mov (8|M0)               r112.0<4>:ub  r106.1<4;1,0>:ub                
        mov (8|M0)               r110.0<4>:ub  r106.3<4;1,0>:ub                
        mov (8|M0)               r115.0<4>:ub  r54.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r121.0<4>:ub  r82.1<4;1,0>:ub                 
        mov (8|M0)               r39.0<2>:hf   r82.0<4;1,0>:ub                 
        mov (8|M0)               r36.0<2>:hf   r126.0<4;1,0>:ub                
        mov (8|M0)               r35.1<2>:uw   r109.0<2;1,0>:uw                
        mov (8|M0)               r30.0<2>:hf   r111.0<4;1,0>:ub                 {I@7}
        mov (8|M0)               r77.0<2>:hf   r107.0<4;1,0>:ub                 {I@7}
        mov (8|M0)               r28.0<2>:hf   r114.0<4;1,0>:ub                 {I@6}
        mov (8|M0)               r80.0<2>:hf   r112.0<4;1,0>:ub                 {I@5}
        mov (8|M0)               r79.0<2>:hf   r110.0<4;1,0>:ub                 {I@4}
        mov (8|M0)               r82.0<2>:hf   r115.0<4;1,0>:ub                 {A@2}
        mov (8|M0)               r36.1<2>:uw   r108.0<2;1,0>:uw                 {F@7}
        mov (8|M0)               r109.0<4>:ub  r104.1<4;1,0>:ub                
        and (8|M0)               r111.0<1>:d   r19.0<1;1,0>:d    252645135:d               {F@6}
        mov (8|M0)               r28.1<2>:uw   r81.0<2;1,0>:uw                  {F@4}
        and (8|M0)               r110.0<1>:d   r53.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r108.0<4>:ub  r104.2<4;1,0>:ub                
        and (8|M0)               r81.0<1>:d    r118.0<1;1,0>:d   252645135:d              
        shr (8|M0)               r52.0<1>:ud   r33.0<1;1,0>:ud   r51.0<0;1,0>:d  
        mov (8|M0)               r27.0<2>:hf   r54.0<4;1,0>:ub                 
        mov (8|M0)               r29.0<2>:hf   r106.0<4;1,0>:ub                
        mov (8|M0)               r105.0<2>:hf  r121.0<4;1,0>:ub                
        mov (8|M0)               r78.0<2>:hf   r109.0<4;1,0>:ub                 {I@7}
        mov (8|M0)               r32.0<2>:hf   r108.0<4;1,0>:ub                 {I@3}
        shr (8|M0)               r51.0<1>:ud   r34.0<1;1,0>:ud   r51.0<0;1,0>:d  
        mov (8|M0)               r27.1<2>:uw   r82.0<2;1,0>:uw                  {A@5}
        mov (8|M0)               r29.1<2>:uw   r80.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r106.0<4>:ub  r81.1<4;1,0>:ub                  {I@5}
        mov (8|M0)               r32.1<2>:uw   r77.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r82.0<4>:ub   r111.1<4;1,0>:ub                
        mov (8|M0)               r80.0<4>:ub   r111.3<4;1,0>:ub                
        mov (8|M0)               r77.0<4>:ub   r110.3<4;1,0>:ub                
        mov (8|M0)               r31.0<2>:hf   r104.0<4;1,0>:ub                
        mov (8|M0)               r30.1<2>:uw   r79.0<2;1,0>:uw                 
        mov (8|M0)               r33.0<2>:hf   r81.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r39.1<2>:uw   r105.0<2;1,0>:uw                
        and (8|M0)               r109.0<1>:d   r52.0<1;1,0>:d    252645135:d              
        and (8|M0)               r108.0<1>:d   r51.0<1;1,0>:d    252645135:d               {I@7}
        mov (8|M0)               r76.0<2>:hf   r106.0<4;1,0>:ub                 {I@7}
        mov (8|M0)               r58.0<2>:hf   r82.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r57.0<2>:hf   r80.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r31.1<2>:uw   r78.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r104.0<4>:ub  r81.3<4;1,0>:ub                 
        mov (8|M0)               r55.0<2>:hf   r77.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r79.0<4>:ub   r110.1<4;1,0>:ub                
        mov (8|M0)               r105.0<4>:ub  r81.2<4;1,0>:ub                 
        mov (8|M0)               r78.0<4>:ub   r110.2<4;1,0>:ub                
        mov (8|M0)               r81.0<4>:ub   r111.2<4;1,0>:ub                 {F@5}
        mov (8|M0)               r19.0<2>:hf   r111.0<4;1,0>:ub                
        mov (8|M0)               r33.1<2>:uw   r76.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r75.0<2>:hf   r104.0<4;1,0>:ub                 {I@6}
        mov (8|M0)               r56.0<2>:hf   r79.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r22.0<2>:hf   r78.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r19.1<2>:uw   r58.0<2;1,0>:uw                  {A@4}
        mov (8|M0)               r20.0<2>:hf   r81.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r76.0<4>:ub   r109.1<4;1,0>:ub                
        mov (8|M0)               r22.1<2>:uw   r55.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r58.0<4>:ub   r109.3<4;1,0>:ub                
        mov (8|M0)               r20.1<2>:uw   r57.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r55.0<4>:ub   r108.3<4;1,0>:ub                
        mov (8|M0)               r57.0<4>:ub   r108.1<4;1,0>:ub                
        mov (8|M0)               r21.0<2>:hf   r110.0<4;1,0>:ub                
        mov (8|M0)               r34.0<2>:hf   r105.0<4;1,0>:ub                
        mov (8|M0)               r54.0<2>:hf   r76.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r53.0<2>:hf   r58.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r51.0<2>:hf   r55.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r21.1<2>:uw   r56.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r52.0<2>:hf   r57.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r34.1<2>:uw   r75.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r56.0<4>:ub   r108.2<4;1,0>:ub                
        mov (8|M0)               r75.0<4>:ub   r109.2<4;1,0>:ub                
        mov (8|M0)               r23.0<2>:hf   r109.0<4;1,0>:ub                
        mov (8|M0)               r25.0<2>:hf   r108.0<4;1,0>:ub                
        mov (8|M0)               r26.0<2>:hf   r56.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r23.1<2>:uw   r54.0<2;1,0>:uw                  {A@3}
        mov (8|M0)               r24.0<2>:hf   r75.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r25.1<2>:uw   r52.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r26.1<2>:uw   r51.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r24.1<2>:uw   r53.0<2;1,0>:uw                  {F@1}
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r51      r83     null:0  0x0            0x024C2008           {A@1,$8} // wr:1h+0, rd:4; hword scratch block read x4
(W)     shl (1|M0)               r55.0<1>:d    r127.0<0;1,0>:d   7:w               {Compacted}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     addc (1|M0)              r55.0<1>:ud   r51.0<0;1,0>:ud   r55.0<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (8|M0)               r51.0<1>:f    r54.0<1;1,0>:f                   {Compacted,I@1}
(W)     mov (1|M0)               r58.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r77.0<1>:d    r55.0<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r58.0<1>:ud   r58.0<0;1,0>:ud   r52.0<0;1,0>:ud  {Compacted,I@2}
(W)     shr (1|M0)               r57.1<1>:ud   r55.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r75.0<1>:ud   r77.0<0;1,0>:ud   r53.0<0;1,0>:ud  {AccWrEn,I@3}
(W)     shl (1|M0)               r57.0<1>:d    r58.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     mov (1|M0)               r52.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r76.0<1>:d    r57.0<0;1,0>:d    r57.1<0;1,0>:d   {Compacted,I@2}
// send: spill to scratch.
(W)     send.dc0 (8|M0)          null     r83     r75:1   0x0            0x020F0012           {$10} // wr:1h+1, rd:0; hword scratch block write x1
(W)     add3 (1|M0)              r127.1<1>:ud  r52.0<0;0>:ud     r76.0<0;0>:ud     r51.0<0>:ud      {A@1}
(W)     mov (8|M0)               r51.0<1>:f    r75.0<1;1,0>:f                   {Compacted,I@1}
(W)     mov (1|M0)               r123.1<2>:f   r127.1<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r123.0<2>:f   r51.0<0;1,0>:f                   {Compacted,F@2}
(W)     mov (2|M0)               r77.0<1>:f    r123.0<1;1,0>:f                  {Compacted,F@1}
(W)     addc (1|M0)              r82.0<1>:ud   r77.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@1}
// Token tile 0: A lo and hi (two block reads each), dpas against ones and against each row tile.
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r113     r77     null:0  0x0            0x0240E580           {$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r122.0<1>:ud  acc0.0<0;1,0>:ud  r77.1<0;1,0>:ud 
(W)     addc (1|M0)              r79.0<1>:ud   r51.0<0;1,0>:ud   0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r53.0<1>:f    r82.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r53.1<1>:ud   r122.0<0;1,0>:ud                 {I@2}
(W)     mov (1|M0)               r56.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r117     r53     null:0  0x0            0x0240E580           {A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r51.0<2>:f    r79.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r51.1<2>:ud   r56.0<0;1,0>:ud   r127.1<0;1,0>:ud {I@1}
(W)     mov (2|M0)               r112.0<1>:f   r51.0<1;1,0>:f                   {Compacted,A@1}
(W)     addc (1|M0)              r122.0<1>:ud  r112.0<0;1,0>:ud  0x80:ud              {AccWrEn,F@1}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r104     r112    null:0  0x0            0x0240E580           {$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r121.0<1>:ud  acc0.0<0;1,0>:ud  r112.1<0;1,0>:ud
(W)     mov (1|M0)               r58.0<1>:f    r122.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r58.1<1>:ud   r121.0<0;1,0>:ud                 {I@1}
(W)     mov (8|M0)               r112.0<1>:f   7.826805e-03:f                               {$7.src}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r108     r58     null:0  0x0            0x0240E580           {A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.nop                             null                             {Compacted,$10.src}
        mov (8|M0)               r75.0<1>:f    r112.0<0;1,0>:f                  {Compacted,F@1}
        mov (8|M0)               r76.0<1>:d    r112.1<0;1,0>:d                 
        mov (8|M0)               r77.0<1>:d    r112.2<0;1,0>:d                  {$12.src}
        mov (8|M0)               r78.0<1>:d    r112.3<0;1,0>:d                 
        mov (8|M0)               r79.0<1>:d    r112.4<0;1,0>:d                 
        mov (8|M0)               r80.0<1>:d    r112.5<0;1,0>:d                 
        mov (8|M0)               r81.0<1>:d    r112.6<0;1,0>:d                 
        mov (8|M0)               r82.0<1>:d    r112.7<0;1,0>:d                 
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$0.src}
// dpas: total = A lo x ones.
        dpas.8x8 (8|M0)          r51:f         null:f            r75:hf            r113.0:hf        {$12}
        mov (8|M0)               r75.0<1>:f    r112.0<0;1,0>:f                  {Compacted,$12.src}
        mov (8|M0)               r76.0<1>:d    r112.1<0;1,0>:d                 
        mov (8|M0)               r77.0<1>:d    r112.2<0;1,0>:d                 
        mov (8|M0)               r78.0<1>:d    r112.3<0;1,0>:d                 
        mov (8|M0)               r79.0<1>:d    r112.4<0;1,0>:d                 
        mov (8|M0)               r80.0<1>:d    r112.5<0;1,0>:d                 
        mov (8|M0)               r81.0<1>:d    r112.6<0;1,0>:d                 
        mov (8|M0)               r82.0<1>:d    r112.7<0;1,0>:d                 
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$7,$12)                
// dpas: total += A hi x ones.
        dpas.8x8 (8|M0)          r51:f         r51:f             r75:hf            r104.0:hf        {Atomic}
// dpas: row tile 0, A lo x B lo.
        dpas.8x8 (8|M0)          r75:f         null:f            r43:hf            r113.0:hf        {$7}
// dpas: row tile 0, accumulate A hi x B hi; then sums += prod * scale, sums += total * offset.
        dpas.8x8 (8|M0)          r75:f         r75:f             r35:hf            r104.0:hf        {$7}
        mad (8|M0)               acc0.0<1>:f   r11.0<1;0>:f      r103.0<1;0>:f     r75.0<1>:f       {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   r12.0<1;0>:f      r103.0<1;0>:f     r76.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r13.0<1;0>:f      r103.0<1;0>:f     r77.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r14.0<1;0>:f      r103.0<1;0>:f     r78.0<1>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r15.0<1;0>:f      r103.0<1;0>:f     r79.0<1>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r16.0<1;0>:f      r103.0<1;0>:f     r80.0<1>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   r17.0<1;0>:f      r103.0<1;0>:f     r81.0<1>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    r18.0<1;0>:f      r103.0<1;0>:f     r82.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    acc0.0<1;0>:f     r102.0<1;0>:f     r51.0<1>:f      
        mad (8|M0)               r12.0<1>:f    acc1.0<1;0>:f     r102.0<1;0>:f     r52.0<1>:f      
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r102.0<1;0>:f     r53.0<1>:f      
        mad (8|M0)               r14.0<1>:f    acc3.0<1;0>:f     r102.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               r15.0<1>:f    r122.0<1;0>:f     r102.0<1;0>:f     r55.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r16.0<1>:f    r121.0<1;0>:f     r102.0<1;0>:f     r56.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r17.0<1>:f    r112.0<1;0>:f     r102.0<1;0>:f     r57.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r18.0<1>:f    r75.0<1;0>:f      r102.0<1;0>:f     r58.0<1>:f       {Compacted,F@7}
        sync.nop                             null                             {Compacted,F@1}
// dpas: row tile 1, A lo x B lo.
        dpas.8x8 (8|M0)          r75:f         null:f            r27:hf            r113.0:hf        {$9}
// dpas: row tile 1, accumulate A hi x B hi.
        dpas.8x8 (8|M0)          r75:f         r75:f             r19:hf            r104.0:hf        {$9}
        mad (8|M0)               acc0.0<1>:f   r3.0<1;0>:f       r101.0<1;0>:f     r75.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   r4.0<1;0>:f       r101.0<1;0>:f     r76.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r5.0<1;0>:f       r101.0<1;0>:f     r77.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r6.0<1;0>:f       r101.0<1;0>:f     r78.0<1>:f       {Compacted}
        mad (8|M0)               r113.0<1>:f   r7.0<1;0>:f       r101.0<1;0>:f     r79.0<1>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   r8.0<1;0>:f       r101.0<1;0>:f     r80.0<1>:f       {Compacted}
        mad (8|M0)               r111.0<1>:f   r9.0<1;0>:f       r101.0<1;0>:f     r81.0<1>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r10.0<1;0>:f      r101.0<1;0>:f     r82.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     acc0.0<1;0>:f     r100.0<1;0>:f     r51.0<1>:f      
        mad (8|M0)               r4.0<1>:f     acc1.0<1;0>:f     r100.0<1;0>:f     r52.0<1>:f      
        mad (8|M0)               r5.0<1>:f     acc2.0<1;0>:f     r100.0<1;0>:f     r53.0<1>:f      
        mad (8|M0)               r6.0<1>:f     acc3.0<1;0>:f     r100.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               r7.0<1>:f     r113.0<1;0>:f     r100.0<1;0>:f     r55.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r8.0<1>:f     r112.0<1;0>:f     r100.0<1;0>:f     r56.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r9.0<1>:f     r111.0<1;0>:f     r100.0<1;0>:f     r57.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r79.0<1;0>:f      r100.0<1;0>:f     r58.0<1>:f       {Compacted,F@7}
// Token tile 1 if live.
(~f0.0) goto (8|M0)                          L10880                  L10880                
L8648:
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r51      r83     null:0  0x0            0x022C100E           {A@7,$11} // wr:1h+0, rd:2; hword scratch block read x2
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r56      r83     null:0  0x0            0x021C0012           {A@3,$1} // wr:1h+0, rd:1; hword scratch block read x1
(W)     mov (8|M0)               r112.0<1>:f   7.826805e-03:f                              
        mov (8|M0)               r75.0<1>:f    r112.0<0;1,0>:f                  {Compacted,F@1}
        mov (8|M0)               r76.0<1>:d    r112.1<0;1,0>:d                 
        mov (8|M0)               r77.0<1>:d    r112.2<0;1,0>:d                 
        mov (8|M0)               r79.0<1>:d    r112.4<0;1,0>:d                 
        mov (8|M0)               r81.0<1>:d    r112.6<0;1,0>:d                 
        sync.nop                             null                             {Compacted,$1.dst}
(W)     addc (1|M0)              r105.0<1>:ud  r56.0<0;1,0>:ud   r51.0<0;1,0>:ud  {AccWrEn,$11.dst}
(W)     mov (1|M0)               r55.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r124.0<2>:f   r105.0<0;1,0>:f                  {Compacted,I@2}
(W)     add3 (1|M0)              r78.2<1>:ud   r55.0<0;0>:ud     r127.1<0;0>:ud    r52.0<0>:ud      {I@1}
(W)     mov (1|M0)               r124.1<2>:d   r78.2<0;1,0>:d                   {I@1}
(W)     mov (2|M0)               r78.0<1>:f    r124.0<1;1,0>:f                  {Compacted,A@1}
(W)     addc (1|M0)              r104.0<1>:ud  r78.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@1}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r113     r78     null:0  0x0            0x0240E580           {$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r54.0<1>:ud   acc0.0<0;1,0>:ud  r78.1<0;1,0>:ud 
(W)     addc (1|M0)              r80.0<1>:ud   r105.0<0;1,0>:ud  0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r55.0<1>:f    r104.0<0;1,0>:f                  {Compacted,I@3}
(W)     mov (1|M0)               r55.1<1>:ud   r54.0<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r54.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r117     r55     null:0  0x0            0x0240E580           {A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r126.0<2>:d   r80.0<0;1,0>:d                  
(W)     add (1|M0)               r126.1<2>:ud  r54.0<0;1,0>:ud   r78.2<0;1,0>:ud  {I@2}
        mov (8|M0)               r80.0<1>:d    r112.5<0;1,0>:d                 
(W)     mov (2|M0)               r82.0<1>:ud   r126.0<1;1,0>:ud                 {I@2}
        mov (8|M0)               r78.0<1>:d    r112.3<0;1,0>:d                  {$15.src}
(W)     addc (1|M0)              r121.0<1>:ud  r82.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@2}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r104     r82     null:0  0x0            0x0240E580           {$13} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r53.0<1>:ud   acc0.0<0;1,0>:ud  r82.1<0;1,0>:ud 
(W)     mov (1|M0)               r57.0<1>:ud   r121.0<0;1,0>:ud                 {I@2}
(W)     mov (1|M0)               r57.1<1>:ud   r53.0<0;1,0>:ud                  {I@2}
        mov (8|M0)               r82.0<1>:d    r112.7<0;1,0>:d                  {$13.src}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r108     r57     null:0  0x0            0x0240E580           {A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,$5.src}
        dpas.8x8 (8|M0)          r51:f         null:f            r75:hf            r113.0:hf        {$15}
        mov (8|M0)               r75.0<1>:d    r112.0<0;1,0>:d                  {$15.src}
        mov (8|M0)               r76.0<1>:d    r112.1<0;1,0>:d                 
        mov (8|M0)               r77.0<1>:d    r112.2<0;1,0>:d                 
        mov (8|M0)               r78.0<1>:d    r112.3<0;1,0>:d                 
        mov (8|M0)               r79.0<1>:d    r112.4<0;1,0>:d                 
        mov (8|M0)               r80.0<1>:d    r112.5<0;1,0>:d                 
        mov (8|M0)               r81.0<1>:d    r112.6<0;1,0>:d                 
        mov (8|M0)               r82.0<1>:d    r112.7<0;1,0>:d                 
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($5,$13,$15)                
        dpas.8x8 (8|M0)          r51:f         r51:f             r75:hf            r104.0:hf        {Atomic}
        dpas.8x8 (8|M0)          r75:f         null:f            r43:hf            r113.0:hf        {$13}
        dpas.8x8 (8|M0)          r75:f         r75:f             r35:hf            r104.0:hf        {$13}
        mad (8|M0)               acc0.0<1>:f   r59.0<1;0>:f      r103.0<1;0>:f     r75.0<1>:f       {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   r60.0<1;0>:f      r103.0<1;0>:f     r76.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r61.0<1;0>:f      r103.0<1;0>:f     r77.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r62.0<1;0>:f      r103.0<1;0>:f     r78.0<1>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r63.0<1;0>:f      r103.0<1;0>:f     r79.0<1>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r64.0<1;0>:f      r103.0<1;0>:f     r80.0<1>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   r65.0<1;0>:f      r103.0<1;0>:f     r81.0<1>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    r66.0<1;0>:f      r103.0<1;0>:f     r82.0<1>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    acc0.0<1;0>:f     r102.0<1;0>:f     r51.0<1>:f      
        mad (8|M0)               r60.0<1>:f    acc1.0<1;0>:f     r102.0<1;0>:f     r52.0<1>:f      
        mad (8|M0)               r61.0<1>:f    acc2.0<1;0>:f     r102.0<1;0>:f     r53.0<1>:f      
        mad (8|M0)               r62.0<1>:f    acc3.0<1;0>:f     r102.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               r63.0<1>:f    r122.0<1;0>:f     r102.0<1;0>:f     r55.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r64.0<1>:f    r121.0<1;0>:f     r102.0<1;0>:f     r56.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r65.0<1>:f    r112.0<1;0>:f     r102.0<1;0>:f     r57.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r66.0<1>:f    r75.0<1;0>:f      r102.0<1;0>:f     r58.0<1>:f       {Compacted,F@7}
        sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r75:f         null:f            r27:hf            r113.0:hf        {$8}
        dpas.8x8 (8|M0)          r75:f         r75:f             r19:hf            r104.0:hf        {$8}
        mad (8|M0)               acc0.0<1>:f   r67.0<1;0>:f      r101.0<1;0>:f     r75.0<1>:f       {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   r68.0<1;0>:f      r101.0<1;0>:f     r76.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r69.0<1;0>:f      r101.0<1;0>:f     r77.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r70.0<1;0>:f      r101.0<1;0>:f     r78.0<1>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r71.0<1;0>:f      r101.0<1;0>:f     r79.0<1>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r72.0<1;0>:f      r101.0<1;0>:f     r80.0<1>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   r73.0<1;0>:f      r101.0<1;0>:f     r81.0<1>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r74.0<1;0>:f      r101.0<1;0>:f     r82.0<1>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    acc0.0<1;0>:f     r100.0<1;0>:f     r51.0<1>:f      
        mad (8|M0)               r68.0<1>:f    acc1.0<1;0>:f     r100.0<1;0>:f     r52.0<1>:f      
        mad (8|M0)               r69.0<1>:f    acc2.0<1;0>:f     r100.0<1;0>:f     r53.0<1>:f      
        mad (8|M0)               r70.0<1>:f    acc3.0<1;0>:f     r100.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               r71.0<1>:f    r106.0<1;0>:f     r100.0<1;0>:f     r55.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r72.0<1>:f    r105.0<1;0>:f     r100.0<1;0>:f     r56.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r73.0<1>:f    r104.0<1;0>:f     r100.0<1;0>:f     r57.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r74.0<1>:f    r78.0<1;0>:f      r100.0<1;0>:f     r58.0<1>:f       {Compacted,F@7}
// Token tile 2 if live.
(~f1.1) goto (8|M0)                          L10880                  L10880                
L9768:
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r51      r83     null:0  0x0            0x022C1011           {A@7,$10} // wr:1h+0, rd:2; hword scratch block read x2
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r53      r83     null:0  0x0            0x021C0010           {A@6,$6} // wr:1h+0, rd:1; hword scratch block read x1
        sync.allwr                           ($6,$10)                
(W)     addc (1|M0)              r104.0<1>:ud  r52.0<0;1,0>:ud   r53.0<0;1,0>:ud  {AccWrEn,F@2}
(W)     mov (1|M0)               r53.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r122.0<2>:f   r104.0<0;1,0>:f                  {Compacted,I@2}
(W)     add3 (1|M0)              r76.2<1>:ud   r53.0<0;0>:ud     r127.1<0;0>:ud    r51.0<0>:ud      {I@1}
(W)     mov (1|M0)               r122.1<2>:d   r76.2<0;1,0>:d                   {I@1}
(W)     mov (2|M0)               r76.0<1>:f    r122.0<1;1,0>:f                  {Compacted,A@1}
(W)     addc (1|M0)              r81.0<1>:ud   r76.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@1}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r113     r76     null:0  0x0            0x0240E580           {$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r52.0<1>:ud   acc0.0<0;1,0>:ud  r76.1<0;1,0>:ud 
(W)     addc (1|M0)              r78.0<1>:ud   r104.0<0;1,0>:ud  0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r52.1<1>:ud   r52.0<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r52.0<1>:f    r81.0<0;1,0>:f                   {Compacted,I@1}
(W)     mov (1|M0)               r51.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r117     r52     null:0  0x0            0x0240E580           {$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r125.0<2>:f   r78.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r125.1<2>:ud  r51.0<0;1,0>:ud   r76.2<0;1,0>:ud  {I@1}
(W)     mov (2|M0)               r79.0<1>:f    r125.0<1;1,0>:f                  {Compacted,A@1}
(W)     addc (1|M0)              r112.0<1>:ud  r79.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@1}
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r104     r79     null:0  0x0            0x0240E580           {$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r51.0<1>:ud   acc0.0<0;1,0>:ud  r79.1<0;1,0>:ud 
(W)     mov (1|M0)               r56.0<1>:ud   r112.0<0;1,0>:ud                 {I@2}
(W)     mov (1|M0)               r56.1<1>:ud   r51.0<0;1,0>:ud                  {I@2}
(W)     mov (8|M0)               r112.0<1>:d   1006648320:d                              
// send: block-read 128 bytes of a token tile's A operand (uniform).
(W)     send.ugm (1|M0)          r108     r56     null:0  0x0            0x0240E580           {A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r75.0<1>:d    r112.0<0;1,0>:d                  {I@1}
        mov (8|M0)               r76.0<1>:d    r112.1<0;1,0>:d                  {$0.src}
        mov (8|M0)               r77.0<1>:d    r112.2<0;1,0>:d                 
        mov (8|M0)               r78.0<1>:d    r112.3<0;1,0>:d                 
        mov (8|M0)               r79.0<1>:d    r112.4<0;1,0>:d                  {$7.src}
        mov (8|M0)               r80.0<1>:d    r112.5<0;1,0>:d                 
        mov (8|M0)               r81.0<1>:d    r112.6<0;1,0>:d                 
        mov (8|M0)               r82.0<1>:d    r112.7<0;1,0>:d                 
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$9.src}
        dpas.8x8 (8|M0)          r51:f         null:f            r75:hf            r113.0:hf        {$0}
        mov (8|M0)               r75.0<1>:d    r112.0<0;1,0>:d                  {$0.src}
        mov (8|M0)               r76.0<1>:d    r112.1<0;1,0>:d                 
        mov (8|M0)               r77.0<1>:d    r112.2<0;1,0>:d                 
        mov (8|M0)               r78.0<1>:d    r112.3<0;1,0>:d                 
        mov (8|M0)               r79.0<1>:d    r112.4<0;1,0>:d                 
        mov (8|M0)               r80.0<1>:d    r112.5<0;1,0>:d                 
        mov (8|M0)               r81.0<1>:d    r112.6<0;1,0>:d                 
        mov (8|M0)               r82.0<1>:d    r112.7<0;1,0>:d                 
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$7,$9)                
        dpas.8x8 (8|M0)          r51:f         r51:f             r75:hf            r104.0:hf        {Atomic}
        dpas.8x8 (8|M0)          r75:f         null:f            r43:hf            r113.0:hf        {$7}
        sync.nop                             null                             {Compacted,$7.dst}
        dpas.8x8 (8|M0)          r75:f         r75:f             r35:hf            r104.0:hf        {Atomic}
        dpas.8x8 (8|M0)          r35:f         null:f            r27:hf            r113.0:hf        {$7}
        mad (8|M0)               acc0.0<1>:f   r84.0<1;0>:f      r103.0<1;0>:f     r75.0<1>:f       {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   r85.0<1;0>:f      r103.0<1;0>:f     r76.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r86.0<1;0>:f      r103.0<1;0>:f     r77.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r87.0<1;0>:f      r103.0<1;0>:f     r78.0<1>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r88.0<1;0>:f      r103.0<1;0>:f     r79.0<1>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r89.0<1;0>:f      r103.0<1;0>:f     r80.0<1>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   r90.0<1;0>:f      r103.0<1;0>:f     r81.0<1>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    r91.0<1;0>:f      r103.0<1;0>:f     r82.0<1>:f       {Compacted}
        dpas.8x8 (8|M0)          r35:f         r35:f             r19:hf            r104.0:hf        {$11}
        mad (8|M0)               r84.0<1>:f    acc0.0<1;0>:f     r102.0<1;0>:f     r51.0<1>:f      
        mad (8|M0)               r85.0<1>:f    acc1.0<1;0>:f     r102.0<1;0>:f     r52.0<1>:f      
        mad (8|M0)               r86.0<1>:f    acc2.0<1;0>:f     r102.0<1;0>:f     r53.0<1>:f      
        mad (8|M0)               r87.0<1>:f    acc3.0<1;0>:f     r102.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               r88.0<1>:f    r122.0<1;0>:f     r102.0<1;0>:f     r55.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r89.0<1>:f    r121.0<1;0>:f     r102.0<1;0>:f     r56.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r90.0<1>:f    r112.0<1;0>:f     r102.0<1;0>:f     r57.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r91.0<1>:f    r75.0<1;0>:f      r102.0<1;0>:f     r58.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r92.0<1;0>:f      r101.0<1;0>:f     r35.0<1>:f       {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   r93.0<1;0>:f      r101.0<1;0>:f     r36.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r94.0<1;0>:f      r101.0<1;0>:f     r37.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r95.0<1;0>:f      r101.0<1;0>:f     r38.0<1>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r96.0<1;0>:f      r101.0<1;0>:f     r39.0<1>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r97.0<1;0>:f      r101.0<1;0>:f     r40.0<1>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r98.0<1;0>:f      r101.0<1;0>:f     r41.0<1>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r99.0<1;0>:f      r101.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    acc0.0<1;0>:f     r100.0<1;0>:f     r51.0<1>:f      
        mad (8|M0)               r93.0<1>:f    acc1.0<1;0>:f     r100.0<1;0>:f     r52.0<1>:f      
        mad (8|M0)               r94.0<1>:f    acc2.0<1;0>:f     r100.0<1;0>:f     r53.0<1>:f      
        mad (8|M0)               r95.0<1>:f    acc3.0<1;0>:f     r100.0<1;0>:f     r54.0<1>:f      
        mad (8|M0)               r96.0<1>:f    r49.0<1;0>:f      r100.0<1;0>:f     r55.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r97.0<1>:f    r48.0<1;0>:f      r100.0<1;0>:f     r56.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r98.0<1>:f    r47.0<1;0>:f      r100.0<1;0>:f     r57.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r99.0<1>:f    r41.0<1;0>:f      r100.0<1;0>:f     r58.0<1>:f       {Compacted,F@7}
L10880:
        join (8|M0)                          L10936                                
L10896:
(W)     add (1|M0)               r127.0<1>:d   r127.0<0;1,0>:d   1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r127.0<0;1,0>:ud  r127.7<0;1,0>:ud {I@1}
// Next 32 values of k.
(f1.0)  goto.b (8|M0)                        L10936                  L2544                
L10936:
        join (8|M0)                          L21656                                
L10952:
// Store: per live token tile, the list's ids order[tile * 8 + lane], id i broadcast to all lanes outside
// the per-lane branches; then y[id * n + row] for each of the tile's live entries, row tile 0 then 1.
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r19      r83     null:0  0x0            0x021C0003           {$12} // wr:1h+0, rd:1; hword scratch block read x1
(W)     shr (1|M0)               r127.0<1>:ud  r19.0<0;1,0>:ud   3:w               {$12.dst}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r127.0<0;1,0>:d   0:w               {I@1}
(f1.0)  goto (8|M0)                          L21656                  L21656                
L11016:
        sync.nop                             null                             {Compacted,$13.src}
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r108     r83     null:0  0x0            0x024C2004           {$12} // wr:1h+0, rd:4; hword scratch block read x4
(W)     mov (8|M0)               r36.0<1>:w    0x76543210:v                               {$2.dst}
        sync.allrd                           ($7,$14)                
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r104     r83     null:0  0x0            0x024C2000           {$3} // wr:1h+0, rd:4; hword scratch block read x4
        mov (8|M0)               r19.0<1>:d    r36.0<1;1,0>:uw                  {I@1}
(W)     mov (1|M0)               r127.0<1>:f   r110.0<0;1,0>:f                  {Compacted,$12.dst}
        addc (8|M0)              r75.0<1>:ud   r127.0<0;1,0>:ud  r19.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r104.0<0;1,0>:d   r127.4<0;1,0>:d  {$3.dst}
        add (8|M0)               r126.0<1>:ud  acc0.0<1;1,0>:ud  r111.0<0;1,0>:ud
        shl (8|M0)               r20.0<1>:d    r75.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r75.0<1>:ud   r75.0<1;1,0>:ud   30:w              
        shl (8|M0)               r126.0<1>:d   r126.0<1;1,0>:d   2:w               {Compacted,I@3}
        addc (8|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   r108.0<0;1,0>:ud {AccWrEn,Compacted,I@3}
        or (8|M0)                r126.0<1>:d   r126.0<1;1,0>:d   r75.0<1;1,0>:d   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$0.dst}
        mov (8|M0)               r22.0<2>:d    r20.0<1;1,0>:d                   {I@2}
        add3 (8|M0)              r21.0<1>:ud   acc0.0<1;0>:ud    r126.0<1;0>:ud    r109.0<0>:ud     {I@2}
(W)     add (1|M0)               r127.0<1>:d   r105.0<0;1,0>:d   r106.0<0;1,0>:d  {Compacted}
        mov (8|M0)               r22.1<2>:d    r21.0<1;1,0>:d                   {I@2}
// send: load the token tile's list ids order[tile * 8 + lane].
        send.ugm (8|M0)          r116     r22     null:0  0x0            0x04100580           {A@1,$12} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r23.0<1>:d    r36.0<1;1,0>:uw                  {$12.src}
        add (8|M0)               r19.0<1>:d    r127.0<0;1,0>:d   r23.0<1;1,0>:d   {Compacted,I@1}
(W)     mov (4|M0)               r22.4<1>:d    r116.0<1;1,0>:d                  {$12.dst}
(W)     mov (4|M0)               r22.0<1>:d    r116.4<1;1,0>:d                 
(f0.1)  goto (8|M0)                          L14512                  L14512                
L11352:
(W)     mov (1|M0)               r127.0<1>:d   r2.2<0;1,0>:d                   
        shl (8|M0)               r24.0<1>:d    r19.0<1;1,0>:d    2:w               {Compacted,I@5}
(W)     mov (1|M0)               r127.1<1>:d   r2.3<0;1,0>:d                   
        shr (8|M0)               r26.0<1>:ud   r19.0<1;1,0>:ud   30:w              
        addc (8|M0)              r25.0<1>:ud   r24.0<1;1,0>:ud   r127.0<0;1,0>:ud {AccWrEn,Compacted,I@3}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r127.3<0;1,0>:ud  0x1:uw             
        add3 (8|M0)              r24.0<1>:ud   acc0.0<1;0>:ud    r26.0<1;0>:ud     r127.1<0>:ud     {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r22.4<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r27.0<1>:ud   r22.4<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,$11.dst}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.1<1>:d   r27.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r127.2<1>:d   r26.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.0<1>:ud  r26.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$4.dst}
        addc (8|M0)              r35.0<1>:ud   r25.0<1;1,0>:ud   r127.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.5<1>:d   r127.1<0;1,0>:d   r127.0<0;1,0>:d  {I@2}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$10.src}
        add3 (8|M0)              r26.1<2>:ud   r28.0<1;0>:ud     r24.0<1;0>:ud     r127.5<0>:ud     {I@1}
        mov (8|M0)               r26.0<2>:d    r35.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r26     r11:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L12952                  L12952                
L11624:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.5<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r50.0<1>:ud   r22.5<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r127.3<0;1,0>:d   2:w              
(W)     mov (1|M0)               r49.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.5<1>:d   r50.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.7<1>:d   r49.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.6<1>:ud  r49.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$1.dst}
        addc (8|M0)              r34.0<1>:ud   r25.0<1;1,0>:ud   r127.7<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.5<1>:d   r127.5<0;1,0>:d   r127.6<0;1,0>:d  {I@2}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r26.1<2>:ud   r28.0<1;0>:ud     r24.0<1;0>:ud     r127.5<0>:ud     {I@1}
        mov (8|M0)               r26.0<2>:d    r34.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r26     r12:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L12952                  L12952                
L11824:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.6<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r48.0<1>:ud   r22.6<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r127.3<0;1,0>:ud  0x3:uw             
(W)     mov (1|M0)               r47.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.5<1>:d   r48.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.7<1>:d   r47.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.6<1>:ud  r47.0<0;1,0>:ud   30:w              
        addc (8|M0)              r33.0<1>:ud   r25.0<1;1,0>:ud   r127.7<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.5<1>:d   r127.5<0;1,0>:d   r127.6<0;1,0>:d  {I@2}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r26.1<2>:ud   r28.0<1;0>:ud     r24.0<1;0>:ud     r127.5<0>:ud     {I@1}
        mov (8|M0)               r26.0<2>:d    r33.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r26     r13:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L12952                  L12952                
L12016:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.7<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r46.0<1>:ud   r22.7<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r127.3<0;1,0>:d   4:w              
(W)     mov (1|M0)               r45.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.5<1>:d   r46.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.7<1>:d   r45.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.6<1>:ud  r45.0<0;1,0>:ud   30:w              
        addc (8|M0)              r32.0<1>:ud   r25.0<1;1,0>:ud   r127.7<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.5<1>:d   r127.5<0;1,0>:d   r127.6<0;1,0>:d  {I@2}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r26.1<2>:ud   r28.0<1;0>:ud     r24.0<1;0>:ud     r127.5<0>:ud     {I@1}
        mov (8|M0)               r26.0<2>:d    r32.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r26     r14:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L12952                  L12952                
L12208:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.0<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r44.0<1>:ud   r22.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r127.3<0;1,0>:ud  0x5:uw             
(W)     mov (1|M0)               r43.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$15.dst}
(W)     shl (1|M0)               r127.5<1>:d   r44.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.7<1>:d   r43.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.6<1>:ud  r43.0<0;1,0>:ud   30:w              
        addc (8|M0)              r31.0<1>:ud   r25.0<1;1,0>:ud   r127.7<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.5<1>:d   r127.5<0;1,0>:d   r127.6<0;1,0>:d  {I@2}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r26.1<2>:ud   r28.0<1;0>:ud     r24.0<1;0>:ud     r127.5<0>:ud     {I@1}
        mov (8|M0)               r26.0<2>:d    r31.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r26     r15:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L12952                  L12952                
L12400:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.1<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r42.0<1>:ud   r22.1<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r127.3<0;1,0>:d   6:w              
(W)     mov (1|M0)               r41.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.5<1>:d   r42.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.7<1>:d   r41.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.6<1>:ud  r41.0<0;1,0>:ud   30:w              
        addc (8|M0)              r30.0<1>:ud   r25.0<1;1,0>:ud   r127.7<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.5<1>:d   r127.5<0;1,0>:d   r127.6<0;1,0>:d  {I@2}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r26.1<2>:ud   r28.0<1;0>:ud     r24.0<1;0>:ud     r127.5<0>:ud     {I@1}
        mov (8|M0)               r26.0<2>:d    r30.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r26     r16:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L12952                  L12952                
L12592:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.2<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r40.0<1>:ud   r22.2<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r127.3<0;1,0>:ud  0x7:uw             
(W)     mov (1|M0)               r39.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$6.dst}
(W)     shl (1|M0)               r127.5<1>:d   r40.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.7<1>:d   r39.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.6<1>:ud  r39.0<0;1,0>:ud   30:w              
        addc (8|M0)              r29.0<1>:ud   r25.0<1;1,0>:ud   r127.7<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.5<1>:d   r127.5<0;1,0>:d   r127.6<0;1,0>:d  {I@2}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r26.1<2>:ud   r28.0<1;0>:ud     r24.0<1;0>:ud     r127.5<0>:ud     {I@1}
        mov (8|M0)               r26.0<2>:d    r29.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r26     r17:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L12952                  L12952                
L12784:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.3<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r38.0<1>:ud   r22.3<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r37.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.5<1>:d   r38.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r127.7<1>:d   r37.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.6<1>:ud  r37.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$5.src}
        addc (8|M0)              r27.0<1>:ud   r25.0<1;1,0>:ud   r127.7<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.5<1>:d   r127.5<0;1,0>:d   r127.6<0;1,0>:d  {I@2}
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r120.1<2>:ud  r25.0<1;0>:ud     r24.0<1;0>:ud     r127.5<0>:ud     {I@1}
        mov (8|M0)               r120.0<2>:d   r27.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r120    r18:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
L12952:
        join (8|M0)                          L14512                                
L12968:
        sync.nop                             null                             {Compacted,$9.src}
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r102     r83     null:0  0x0            0x022C1001           {$13} // wr:1h+0, rd:2; hword scratch block read x2
(W)     or (1|M0)                r127.0<1>:d   r127.1<0;1,0>:d   r127.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r127.5<1>:d   r102.0<0;1,0>:d   r103.0<0;1,0>:d  {Compacted,$13.dst}
(W)     or (1|M0)                r127.5<1>:d   r127.5<0;1,0>:d   8:w               {I@1}
        sync.nop                             null                             {Compacted,$0.src}
        add (8|M0)               r11.0<1>:d    r127.5<0;1,0>:d   r23.0<1;1,0>:d   {Compacted,I@1}
(W)     mov (1|M0)               r127.5<1>:d   r2.2<0;1,0>:d                   
        shl (8|M0)               r124.0<1>:d   r11.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r12.0<1>:ud   r11.0<1;1,0>:ud   30:w               {$12.src}
        sync.nop                             null                             {Compacted,$4.src}
        addc (8|M0)              r13.0<1>:ud   r124.0<1;1,0>:ud  r127.5<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r127.5<1>:d   r2.3<0;1,0>:d                   
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r12.0<1;0>:ud     r127.5<0>:ud     {I@1}
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   r127.2<0;1,0>:ud {AccWrEn,Compacted,$1.src}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$2.src}
        sync.allrd                           ($7,$8)                
        add3 (8|M0)              r80.1<2>:ud   r14.0<1;0>:ud     r12.0<1;0>:ud     r127.0<0>:ud     {I@1}
        mov (8|M0)               r80.0<2>:d    r15.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r80     r3:1    0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L14512                  L14584                
L13224:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.5<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r119.0<1>:ud  r22.5<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r127.3<0;1,0>:d   2:w              
(W)     mov (1|M0)               r118.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted,$1.src}
(W)     shl (1|M0)               r127.0<1>:d   r119.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.2<1>:d   r118.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.1<1>:ud  r118.0<0;1,0>:ud  30:w              
        addc (8|M0)              r126.0<1>:ud  r13.0<1;1,0>:ud   r127.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r78.1<2>:ud   r14.0<1;0>:ud     r12.0<1;0>:ud     r127.0<0>:ud     {I@1}
        mov (8|M0)               r78.0<2>:d    r126.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r78     r4:1    0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L14512                  L14584                
L13408:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.6<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r117.0<1>:ud  r22.6<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,$5.src}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r127.3<0;1,0>:ud  0x3:uw             
(W)     mov (1|M0)               r116.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r117.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.2<1>:d   r116.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.1<1>:ud  r116.0<0;1,0>:ud  30:w              
        addc (8|M0)              r125.0<1>:ud  r13.0<1;1,0>:ud   r127.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r76.1<2>:ud   r14.0<1;0>:ud     r12.0<1;0>:ud     r127.0<0>:ud     {I@1}
        mov (8|M0)               r76.0<2>:d    r125.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r76     r5:1    0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L14512                  L14584                
L13584:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.7<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r112.0<1>:ud  r22.7<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,$5.dst}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r127.3<0;1,0>:d   4:w              
(W)     mov (1|M0)               r111.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r112.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.2<1>:d   r111.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.1<1>:ud  r111.0<0;1,0>:ud  30:w              
        sync.nop                             null                             {Compacted,$2.src}
        addc (8|M0)              r123.0<1>:ud  r13.0<1;1,0>:ud   r127.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r22.4<1>:d    r127.0<0;1,0>:d   r127.1<0;1,0>:d  {I@2}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r50.1<2>:ud   r23.0<1;0>:ud     r12.0<1;0>:ud     r22.4<0>:ud      {I@1}
        mov (8|M0)               r50.0<2>:d    r123.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r50     r6:1    0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L14512                  L14584                
L13776:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.0<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r110.0<1>:ud  r22.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r127.3<0;1,0>:ud  0x5:uw             
(W)     mov (1|M0)               r109.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r22.4<1>:d    r110.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.0<1>:d   r109.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r22.5<1>:ud   r109.0<0;1,0>:ud  30:w              
        addc (8|M0)              r122.0<1>:ud  r13.0<1;1,0>:ud   r127.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r22.4<1>:d    r22.4<0;1,0>:d    r22.5<0;1,0>:d   {I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r48.1<2>:ud   r14.0<1;0>:ud     r12.0<1;0>:ud     r22.4<0>:ud      {I@1}
        mov (8|M0)               r48.0<2>:d    r122.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r48     r7:1    0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L14512                  L14584                
L13960:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.1<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r108.0<1>:ud  r22.1<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r127.3<0;1,0>:d   6:w              
(W)     mov (1|M0)               r107.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r108.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.2<1>:d   r107.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.1<1>:ud  r107.0<0;1,0>:ud  30:w              
        sync.allrd                           ($4,$15)                
        addc (8|M0)              r121.0<1>:ud  r13.0<1;1,0>:ud   r127.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r22.4<1>:d    r127.0<0;1,0>:d   r127.1<0;1,0>:d  {I@2}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r46.1<2>:ud   r23.0<1;0>:ud     r12.0<1;0>:ud     r22.4<0>:ud      {I@1}
        mov (8|M0)               r46.0<2>:d    r121.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r46     r8:1    0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L14512                  L14584                
L14160:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.2<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r106.0<1>:ud  r22.2<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r127.3<0;1,0>:ud  0x7:uw             
(W)     mov (1|M0)               r105.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r22.4<1>:d    r106.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.0<1>:d   r105.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r22.5<1>:ud   r105.0<0;1,0>:ud  30:w              
        addc (8|M0)              r120.0<1>:ud  r13.0<1;1,0>:ud   r127.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r22.4<1>:d    r22.4<0;1,0>:d    r22.5<0;1,0>:d   {I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r44.1<2>:ud   r14.0<1;0>:ud     r12.0<1;0>:ud     r22.4<0>:ud      {I@1}
        mov (8|M0)               r44.0<2>:d    r120.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r44     r9:1    0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L14512                  L14584                
L14344:
(W)     mul (1|M0)               acc0.0<1>:ud  r22.3<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r81.0<1>:ud   r22.3<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,$8.src}
(W)     mov (1|M0)               r80.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r81.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r127.2<1>:d   r80.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.1<1>:ud  r80.0<0;1,0>:ud   30:w              
        addc (8|M0)              r112.0<1>:ud  r13.0<1;1,0>:ud   r127.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
        add3 (8|M0)              r38.1<2>:ud   r13.0<1;0>:ud     r12.0<1;0>:ud     r127.0<0>:ud     {I@1}
        mov (8|M0)               r38.0<2>:d    r112.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r38     r10:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
        goto (8|M0)                          L14512                  L14584                
L14512:
        join (8|M0)                          L14584                                
L14528:
        sync.nop                             null                             {Compacted,$15.src}
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r100     r83     null:0  0x0            0x022C1001           {$12} // wr:1h+0, rd:2; hword scratch block read x2
(W)     add (1|M0)               r127.0<1>:d   r100.0<0;1,0>:d   r101.0<0;1,0>:d  {Compacted,$12.dst}
(W)     or (1|M0)                r127.0<1>:d   r127.0<0;1,0>:d   8:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$0.src}
        add (8|M0)               r11.0<1>:d    r127.0<0;1,0>:d   r23.0<1;1,0>:d   {Compacted,I@1}
L14584:
        join (8|M0)                          L21656                                
L14600:
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r126     r83     null:0  0x0            0x021C0003           {$4} // wr:1h+0, rd:1; hword scratch block read x1
(W)     shr (1|M0)               r127.0<1>:ud  r126.0<0;1,0>:ud  3:w               {$4.dst}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r127.0<0;1,0>:d   1:w               {I@1}
(f1.0)  goto (8|M0)                          L21656                  L21656                
L14664:
        addc (8|M0)              r101.0<1>:ud  r20.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,$15.src}
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r125     r83     null:0  0x0            0x021C0000           {$2} // wr:1h+0, rd:1; hword scratch block read x1
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r127.5<1>:d   r127.4<0;1,0>:d   8:w              
        add (8|M0)               r24.1<2>:ud   r23.0<1;1,0>:ud   r21.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r24.0<2>:d    r101.0<1;1,0>:d                 
// send: load the token tile's list ids order[tile * 8 + lane].
        send.ugm (8|M0)          r75      r24     null:0  0x0            0x04100580           {A@1,$1} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r125.0<0;1,0>:d   r127.5<0;1,0>:d  {$2.dst}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (4|M0)               r3.0<1>:f     r75.0<1;1,0>:f                   {$8.src}
(W)     mov (4|M0)               r127.0<1>:d   r75.4<1;1,0>:d                  
(f0.1)  goto (8|M0)                          L18104                  L18104                
L14824:
(W)     mov (1|M0)               r3.4<1>:d     r2.2<0;1,0>:d                   
        shl (8|M0)               r109.0<1>:d   r19.0<1;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r127.6<1>:d   r2.3<0;1,0>:d                   
        shr (8|M0)               r110.0<1>:ud  r19.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$6.src}
        addc (8|M0)              r5.0<1>:ud    r109.0<1;1,0>:ud  r3.4<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     mov (8|M0)               r124.0<1>:f   r125.0<1;1,0>:f                  {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r110.0<1;0>:ud    r127.6<0>:ud     {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    r2.10<0;1,0>:uw  {F@2}
(W)     mach (1|M0)              r125.0<1>:ud  r3.0<0;1,0>:ud    r2.5<0;1,0>:ud   {AccWrEn,F@1}
(W)     add3 (1|M0)              r127.5<1>:d   r124.0<0;0>:d     -r127.4<0;0>:d    -8:w              
(W)     mov (1|M0)               r124.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r127.6<1>:d   r125.0<0;1,0>:d                  {I@3}
(W)     mov (1|M0)               r3.6<1>:ud    r124.0<0;1,0>:ud                 {I@2}
(W)     shl (1|M0)               r3.4<1>:d     r127.6<0;1,0>:d   2:w               {I@2}
(W)     shl (1|M0)               r3.7<1>:d     r3.6<0;1,0>:d     2:w               {I@2}
(W)     shr (1|M0)               r3.5<1>:ud    r3.6<0;1,0>:ud    30:w              
        addc (8|M0)              r111.0<1>:ud  r5.0<1;1,0>:ud    r3.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r127.5<0;1,0>:ud  0x1:uw             
(W)     or (1|M0)                r127.7<1>:d   r3.4<0;1,0>:d     r3.5<0;1,0>:d    {I@3}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        add3 (8|M0)              r54.1<2>:ud   r22.0<1;0>:ud     r4.0<1;0>:ud      r127.7<0>:ud     {I@1}
        mov (8|M0)               r54.0<2>:d    r111.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r54     r59:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L15368                  L15368                
L15184:
        addc (8|M0)              r44.0<1>:ud   r3.6<0;1,0>:ud    r11.0<1;1,0>:ud  {AccWrEn,Compacted,$3.src}
(W)     mov (1|M0)               r3.7<1>:d     r2.2<0;1,0>:d                   
        add (8|M0)               r123.0<1>:ud  acc0.0<1;1,0>:ud  r127.6<0;1,0>:ud {$2.src}
        shl (8|M0)               r61.0<1>:d    r44.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r44.0<1>:ud   r44.0<1;1,0>:ud   30:w              
        shl (8|M0)               r123.0<1>:d   r123.0<1;1,0>:d   2:w               {Compacted,I@3}
        addc (8|M0)              r100.0<1>:ud  r61.0<1;1,0>:ud   r3.7<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     mov (1|M0)               r127.6<1>:d   r2.3<0;1,0>:d                   
        or (8|M0)                r123.0<1>:d   r123.0<1;1,0>:d   r44.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$7.src}
        sync.nop                             null                             {Compacted,$7.dst}
        add3 (8|M0)              r52.1<2>:ud   r82.0<1;0>:ud     r123.0<1;0>:ud    r127.6<0>:ud     {I@1}
        mov (8|M0)               r52.0<2>:d    r100.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r52     r67:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
        goto (8|M0)                          L15368                  L18104                
L15368:
        join (8|M0)                          L18104                                
L15384:
(W)     mul (1|M0)               acc0.0<1>:ud  r3.1<0;1,0>:ud    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r101.0<1>:ud  r3.1<0;1,0>:ud    r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r127.5<0;1,0>:d   2:w              
(W)     mov (1|M0)               r100.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.6<1>:d   r101.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.7<1>:d   r100.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.7<1>:ud    r100.0<0;1,0>:ud  30:w              
        addc (8|M0)              r119.0<1>:ud  r5.0<1;1,0>:ud    r127.7<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r22.0<1>:d    r127.6<0;1,0>:d   r3.7<0;1,0>:d    {I@2}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$15.src}
        sync.allwr                           ($9,$14)                
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r114.1<2>:ud  r18.0<1;0>:ud     r4.0<1;0>:ud      r22.0<0>:ud      {I@1}
        mov (8|M0)               r114.0<2>:d   r119.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r114    r60:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L16688                  L16688                
L15592:
(W)     mul (1|M0)               acc0.0<1>:ud  r3.2<0;1,0>:ud    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r13.0<1>:ud   r3.2<0;1,0>:ud    r2.5<0;1,0>:ud   {AccWrEn,$4.src}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r127.5<0;1,0>:ud  0x3:uw             
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$12.src}
        sync.nop                             null                             {Compacted,$5.src}
(W)     shl (1|M0)               r17.0<1>:d    r13.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r18.0<1>:d    r12.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r17.1<1>:ud   r12.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$1.src}
        addc (8|M0)              r118.0<1>:ud  r5.0<1;1,0>:ud    r18.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r17.0<1>:d    r17.0<0;1,0>:d    r17.1<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$14.src}
        sync.allwr                           ($3,$5)                
        add3 (8|M0)              r112.1<2>:ud  r16.0<1;0>:ud     r4.0<1;0>:ud      r17.0<0>:ud      {I@1}
        mov (8|M0)               r112.0<2>:d   r118.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r112    r61:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L16688                  L16688                
L15800:
(W)     mul (1|M0)               acc0.0<1>:ud  r3.3<0;1,0>:ud    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r9.0<1>:ud    r3.3<0;1,0>:ud    r2.5<0;1,0>:ud   {AccWrEn,$3.src}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r127.5<0;1,0>:d   4:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$11.src}
        sync.nop                             null                             {Compacted,$1.src}
(W)     shl (1|M0)               r15.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r16.0<1>:d    r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r15.1<1>:ud   r8.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$5.src}
        addc (8|M0)              r117.0<1>:ud  r5.0<1;1,0>:ud    r16.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r15.0<1>:d    r15.0<0;1,0>:d    r15.1<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$2.src}
        add3 (8|M0)              r110.1<2>:ud  r14.0<1;0>:ud     r4.0<1;0>:ud      r15.0<0>:ud      {I@1}
        mov (8|M0)               r110.0<2>:d   r117.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r110    r62:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L16688                  L16688                
L15992:
(W)     mul (1|M0)               acc0.0<1>:ud  r127.0<0;1,0>:ud  r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r7.0<1>:ud    r127.0<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,$7.src}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r127.5<0;1,0>:ud  0x5:uw             
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$9.src}
(W)     shl (1|M0)               r13.0<1>:d    r7.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r14.0<1>:d    r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r13.1<1>:ud   r6.0<0;1,0>:ud    30:w              
        addc (8|M0)              r116.0<1>:ud  r5.0<1;1,0>:ud    r14.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r13.0<1>:d    r13.0<0;1,0>:d    r13.1<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r108.1<2>:ud  r12.0<1;0>:ud     r4.0<1;0>:ud      r13.0<0>:ud      {I@1}
        mov (8|M0)               r108.0<2>:d   r116.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r108    r63:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L16688                  L16688                
L16168:
(W)     mul (1|M0)               acc0.0<1>:ud  r127.1<0;1,0>:ud  r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r125.0<1>:ud  r127.1<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r127.5<0;1,0>:d   6:w              
(W)     mov (1|M0)               r124.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
(W)     shl (1|M0)               r10.0<1>:d    r125.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r12.0<1>:d    r124.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r10.1<1>:ud   r124.0<0;1,0>:ud  30:w              
        sync.nop                             null                             {Compacted,$15.src}
        addc (8|M0)              r115.0<1>:ud  r5.0<1;1,0>:ud    r12.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r10.0<1>:d    r10.0<0;1,0>:d    r10.1<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r106.1<2>:ud  r9.0<1;0>:ud      r4.0<1;0>:ud      r10.0<0>:ud      {I@1}
        mov (8|M0)               r106.0<2>:d   r115.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r106    r64:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L16688                  L16688                
L16360:
(W)     mul (1|M0)               acc0.0<1>:ud  r127.2<0;1,0>:ud  r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r123.0<1>:ud  r127.2<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,$2.src}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r127.5<0;1,0>:ud  0x7:uw             
(W)     mov (1|M0)               r122.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r8.0<1>:d     r123.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r9.0<1>:d     r122.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r8.1<1>:ud    r122.0<0;1,0>:ud  30:w              
        addc (8|M0)              r114.0<1>:ud  r5.0<1;1,0>:ud    r9.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r8.0<0;1,0>:d     r8.1<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r104.1<2>:ud  r7.0<1;0>:ud      r4.0<1;0>:ud      r8.0<0>:ud       {I@1}
        mov (8|M0)               r104.0<2>:d   r114.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r104    r65:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L16688                  L16688                
L16536:
(W)     mul (1|M0)               acc0.0<1>:ud  r127.3<0;1,0>:ud  r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r121.0<1>:ud  r127.3<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,$4.src}
(W)     mov (1|M0)               r120.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r121.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shl (1|M0)               r7.0<1>:d     r120.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.1<1>:ud    r120.0<0;1,0>:ud  30:w              
        sync.nop                             null                             {Compacted,$13.src}
        addc (8|M0)              r113.0<1>:ud  r5.0<1;1,0>:ud    r7.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r6.0<0;1,0>:d     r6.1<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r100.1<2>:ud  r5.0<1;0>:ud      r4.0<1;0>:ud      r6.0<0>:ud       {I@1}
        mov (8|M0)               r100.0<2>:d   r113.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r100    r66:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
L16688:
        join (8|M0)                          L18104                                
L16704:
        shl (8|M0)               r81.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,$7.src}
(W)     mov (1|M0)               r7.0<1>:d     r2.2<0;1,0>:d                    {$7.src}
        shr (8|M0)               r106.0<1>:ud  r11.0<1;1,0>:ud   30:w               {$6.src}
(W)     mov (1|M0)               r6.0<1>:d     r2.3<0;1,0>:d                    {$9.src}
(W)     shl (1|M0)               r5.0<1>:d     r3.6<0;1,0>:d     2:w               {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        addc (8|M0)              r38.0<1>:ud   r81.0<1;1,0>:ud   r7.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
(W)     or (1|M0)                r4.0<1>:d     r3.4<0;1,0>:d     r3.5<0;1,0>:d   
        add3 (8|M0)              r40.0<1>:ud   acc0.0<1;0>:ud    r106.0<1;0>:ud    r6.0<0>:ud       {I@4}
        sync.nop                             null                             {Compacted,$10.src}
        addc (8|M0)              r108.0<1>:ud  r38.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r3.4<1>:d     r127.6<0;1,0>:d   r3.7<0;1,0>:d   
        mov (8|M0)               r107.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r80.0<1>:ud   r38.0<1;1,0>:ud   r127.7<0;1,0>:ud {AccWrEn,Compacted,$8.src}
        sync.nop                             null                             {Compacted,$15.dst}
        add3 (8|M0)              r42.1<2>:ud   r107.0<1;0>:ud    r40.0<1;0>:ud     r4.0<0>:ud       {I@2}
        mov (8|M0)               r79.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r42.0<2>:d    r108.0<1;1,0>:d                 
        add3 (8|M0)              r36.1<2>:ud   r79.0<1;0>:ud     r40.0<1;0>:ud     r3.4<0>:ud       {I@2}
        mov (8|M0)               r36.0<2>:d    r80.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r42     r67:1   0x0            0x04000584           {A@3,$11} // wr:2+1, rd:0; store.ugm.d32.a64
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r36     r68:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L18104                  L18104                
L16992:
(W)     mul (1|M0)               acc0.0<1>:ud  r3.2<0;1,0>:ud    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r37.0<1>:ud   r3.2<0;1,0>:ud    r2.5<0;1,0>:ud   {AccWrEn,$3.src}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r127.5<0;1,0>:ud  0x3:uw             
(W)     mov (1|M0)               r36.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.6<1>:d   r37.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r4.0<1>:d     r36.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.7<1>:ud  r36.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$15.src}
        addc (8|M0)              r60.0<1>:ud   r38.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r3.4<1>:d     r127.6<0;1,0>:d   r127.7<0;1,0>:d  {I@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allwr                           ($1,$4)                
        add3 (8|M0)              r34.1<2>:ud   r4.0<1;0>:ud      r40.0<1;0>:ud     r3.4<0>:ud       {I@1}
        mov (8|M0)               r34.0<2>:d    r60.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r34     r69:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L18104                  L18104                
L17200:
(W)     mul (1|M0)               acc0.0<1>:ud  r3.3<0;1,0>:ud    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r33.0<1>:ud   r3.3<0;1,0>:ud    r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r127.5<0;1,0>:d   4:w              
(W)     mov (1|M0)               r32.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.6<1>:d   r33.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r3.0<1>:d     r32.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.7<1>:ud  r32.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$14.src}
        addc (8|M0)              r59.0<1>:ud   r38.0<1;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.6<1>:d   r127.6<0;1,0>:d   r127.7<0;1,0>:d  {I@2}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r32.1<2>:ud   r3.0<1;0>:ud      r40.0<1;0>:ud     r127.6<0>:ud     {I@1}
        mov (8|M0)               r32.0<2>:d    r59.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r32     r70:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L18104                  L18104                
L17392:
(W)     mul (1|M0)               acc0.0<1>:ud  r127.0<0;1,0>:ud  r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r31.0<1>:ud   r127.0<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,$10.src}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r127.5<0;1,0>:ud  0x5:uw             
(W)     mov (1|M0)               r30.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$11.dst}
(W)     shl (1|M0)               r127.6<1>:d   r31.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r3.0<1>:d     r30.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.7<1>:ud  r30.0<0;1,0>:ud   30:w              
        addc (8|M0)              r58.0<1>:ud   r38.0<1;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.6<1>:d   r127.6<0;1,0>:d   r127.7<0;1,0>:d  {I@2}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r30.1<2>:ud   r3.0<1;0>:ud      r40.0<1;0>:ud     r127.6<0>:ud     {I@1}
        mov (8|M0)               r30.0<2>:d    r58.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r30     r71:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L18104                  L18104                
L17576:
(W)     mul (1|M0)               acc0.0<1>:ud  r127.1<0;1,0>:ud  r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r29.0<1>:ud   r127.1<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r127.5<0;1,0>:d   6:w              
(W)     mov (1|M0)               r28.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.6<1>:d   r29.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r3.0<1>:d     r28.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.7<1>:ud  r28.0<0;1,0>:ud   30:w              
        addc (8|M0)              r57.0<1>:ud   r38.0<1;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.6<1>:d   r127.6<0;1,0>:d   r127.7<0;1,0>:d  {I@2}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r28.1<2>:ud   r3.0<1;0>:ud      r40.0<1;0>:ud     r127.6<0>:ud     {I@1}
        mov (8|M0)               r28.0<2>:d    r57.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r28     r72:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L18104                  L18104                
L17760:
(W)     mul (1|M0)               acc0.0<1>:ud  r127.2<0;1,0>:ud  r2.10<0;1,0>:uw 
        sync.allrd                           ($1,$2,$4,$5,$12,$14)                
(W)     mach (1|M0)              r27.0<1>:ud   r127.2<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,$0.src}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r127.5<0;1,0>:ud  0x7:uw             
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.6<1>:d   r27.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r3.0<1>:d     r26.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.7<1>:ud  r26.0<0;1,0>:ud   30:w              
        addc (8|M0)              r56.0<1>:ud   r38.0<1;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.6<1>:d   r127.6<0;1,0>:d   r127.7<0;1,0>:d  {I@2}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r26.1<2>:ud   r3.0<1;0>:ud      r40.0<1;0>:ud     r127.6<0>:ud     {I@1}
        mov (8|M0)               r26.0<2>:d    r56.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r26     r73:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L18104                  L18104                
L17960:
(W)     mul (1|M0)               acc0.0<1>:ud  r127.3<0;1,0>:ud  r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r25.0<1>:ud   r127.3<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r24.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.0<1>:d   r25.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r127.2<1>:d   r24.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.1<1>:ud  r24.0<0;1,0>:ud   30:w              
        addc (8|M0)              r22.0<1>:ud   r38.0<1;1,0>:ud   r127.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.0<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r118.1<2>:ud  r4.0<1;0>:ud      r40.0<1;0>:ud     r127.0<0>:ud     {I@1}
        mov (8|M0)               r118.0<2>:d   r22.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r118    r74:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
L18104:
        join (8|M0)                          L21656                                
L18120:
        sync.nop                             null                             {Compacted,$2.src}
// send: reload spilled state from scratch.
(W)     send.dc0 (16|M0)         r123     r83     null:0  0x0            0x021C0000           {$5} // wr:1h+0, rd:1; hword scratch block read x1
(W)     add3 (1|M0)              r127.0<1>:d   r123.0<0;0>:d     -r127.4<0;0>:d    7:w               {$5.dst}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r127.0<0;1,0>:ud  0x17:uw              {I@1}
(~f0.0) goto (8|M0)                          L21656                  L21656                
L18192:
        addc (8|M0)              r8.0<1>:ud    r20.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted,$11.src}
(W)     add (1|M0)               r127.5<1>:d   r127.4<0;1,0>:d   16:w              
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mov (8|M0)               r122.0<1>:f   r123.0<1;1,0>:f                  {Compacted}
        sync.allwr                           ($9,$14)                
        sync.allrd                           ($6,$15)                
        add (8|M0)               r114.1<2>:ud  r3.0<1;1,0>:ud    r21.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r114.0<2>:d   r8.0<1;1,0>:d                   
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r122.0<0;1,0>:d   r127.5<0;1,0>:d  {F@1}
// send: load the token tile's list ids order[tile * 8 + lane].
        send.ugm (8|M0)          r54      r114    null:0  0x0            0x04100580           {A@2,$15} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (4|M0)               r3.0<1>:f     r54.0<1;1,0>:f                   {$15.dst}
(W)     mov (4|M0)               r127.0<1>:d   r54.4<1;1,0>:d                  
(f1.1)  goto (8|M0)                          L21656                  L21656                
L18368:
(W)     mov (1|M0)               r3.6<1>:d     r2.2<0;1,0>:d                   
        shl (8|M0)               r7.0<1>:d     r19.0<1;1,0>:d    2:w               {Compacted,$7.src}
(W)     mov (1|M0)               r127.6<1>:d   r2.3<0;1,0>:d                   
        shr (8|M0)               r6.0<1>:ud    r19.0<1;1,0>:ud   30:w               {$9.src}
        sync.nop                             null                             {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$0.src}
        addc (8|M0)              r34.0<1>:ud   r7.0<1;1,0>:ud    r3.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (8|M0)               r121.0<1>:f   r122.0<1;1,0>:f                  {Compacted,$4.src}
        sync.nop                             null                             {Compacted,$4.dst}
        add3 (8|M0)              r35.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r127.6<0>:ud     {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    r2.10<0;1,0>:uw  {F@2}
(W)     add3 (1|M0)              r127.4<1>:d   r121.0<0;0>:d     -r127.4<0;0>:d    -16:w               {F@1}
(W)     mach (1|M0)              r121.0<1>:ud  r3.0<0;1,0>:ud    r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r127.4<0;1,0>:ud  0x1:uw              {I@2}
(W)     mov (1|M0)               r120.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.5<1>:d     r121.0<0;1,0>:d                  {I@3}
(W)     mov (1|M0)               r3.4<1>:ud    r120.0<0;1,0>:ud                 {I@2}
(W)     shl (1|M0)               r127.5<1>:d   r3.5<0;1,0>:d     2:w               {I@2}
(W)     shl (1|M0)               r24.0<1>:d    r3.4<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r24.1<1>:ud   r3.4<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$12.src}
        addc (8|M0)              r12.0<1>:ud   r34.0<1;1,0>:ud   r24.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r25.0<1>:d    r127.5<0;1,0>:d   r24.1<0;1,0>:d   {I@2}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$6.src}
        add3 (8|M0)              r124.1<2>:ud  r5.0<1;0>:ud      r35.0<1;0>:ud     r25.0<0>:ud      {I@1}
        mov (8|M0)               r124.0<2>:d   r12.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r124    r84:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L18896                  L18896                
L18736:
        addc (8|M0)              r122.0<1>:ud  r3.4<0;1,0>:ud    r11.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud  r3.5<0;1,0>:ud   {$11.src}
        sync.nop                             null                             {Compacted,$13.src}
        shl (8|M0)               r124.0<1>:d   r122.0<1;1,0>:d   2:w               {Compacted,I@2}
        shr (8|M0)               r122.0<1>:ud  r122.0<1;1,0>:ud  30:w              
        shl (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    2:w               {Compacted,I@3}
        addc (8|M0)              r5.0<1>:ud    r124.0<1;1,0>:ud  r3.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r42.0<1>:d    r42.0<1;1,0>:d    r122.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$10.src}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r116.1<2>:ud  r4.0<1;0>:ud      r42.0<1;0>:ud     r127.6<0>:ud     {I@1}
        mov (8|M0)               r116.0<2>:d   r5.0<1;1,0>:d                   
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r116    r92:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
        goto (8|M0)                          L18896                  L21656                
L18896:
        join (8|M0)                          L21656                                
L18912:
(W)     mul (1|M0)               acc0.0<1>:ud  r3.1<0;1,0>:ud    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r9.0<1>:ud    r3.1<0;1,0>:ud    r2.5<0;1,0>:ud   {AccWrEn,$3.src}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r127.4<0;1,0>:d   2:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.5<1>:d   r9.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r3.4<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r25.1<1>:ud   r8.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$0.src}
        addc (8|M0)              r10.0<1>:ud   r34.0<1;1,0>:ud   r3.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.7<1>:d   r127.5<0;1,0>:d   r25.1<0;1,0>:d   {I@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$10.src}
        add3 (8|M0)              r122.1<2>:ud  r4.0<1;0>:ud      r35.0<1;0>:ud     r127.7<0>:ud     {I@1}
        mov (8|M0)               r122.0<2>:d   r10.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r122    r85:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L20256                  L20256                
L19104:
(W)     mul (1|M0)               acc0.0<1>:ud  r3.2<0;1,0>:ud    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r23.0<1>:ud   r3.2<0;1,0>:ud    r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r127.4<0;1,0>:ud  0x3:uw             
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.5<1>:d   r23.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r45.0<1>:d    r22.0<0;1,0>:d    2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     shr (1|M0)               r31.0<1>:ud   r22.0<0;1,0>:ud   30:w               {$10.src}
        addc (8|M0)              r18.0<1>:ud   r34.0<1;1,0>:ud   r45.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r44.0<1>:d    r127.5<0;1,0>:d   r31.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($5,$14)                
        add3 (8|M0)              r16.1<2>:ud   r4.0<1;0>:ud      r35.0<1;0>:ud     r44.0<0>:ud      {I@1}
        mov (8|M0)               r16.0<2>:d    r18.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r16     r86:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L20256                  L20256                
L19304:
(W)     mul (1|M0)               acc0.0<1>:ud  r3.3<0;1,0>:ud    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r21.0<1>:ud   r3.3<0;1,0>:ud    r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r127.4<0;1,0>:d   4:w              
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.5<1>:d   r21.0<0;1,0>:d    2:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,$11.src}
(W)     shl (1|M0)               r43.0<1>:d    r20.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r30.0<1>:ud   r20.0<0;1,0>:ud   30:w               {$11.dst}
        sync.nop                             null                             {Compacted,$6.src}
        addc (8|M0)              r16.0<1>:ud   r34.0<1;1,0>:ud   r43.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r42.0<1>:d    r127.5<0;1,0>:d   r30.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$2)                
        add3 (8|M0)              r14.1<2>:ud   r4.0<1;0>:ud      r35.0<1;0>:ud     r42.0<0>:ud      {I@1}
        mov (8|M0)               r14.0<2>:d    r16.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r14     r87:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L20256                  L20256                
L19520:
(W)     mul (1|M0)               acc0.0<1>:ud  r127.0<0;1,0>:ud  r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r19.0<1>:ud   r127.0<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r127.4<0;1,0>:ud  0x5:uw             
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.5<1>:d   r19.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r41.0<1>:d    r18.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r29.0<1>:ud   r18.0<0;1,0>:ud   30:w               {$2.src}
        sync.nop                             null                             {Compacted,$9.src}
        addc (8|M0)              r15.0<1>:ud   r34.0<1;1,0>:ud   r41.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r40.0<1>:d    r127.5<0;1,0>:d   r29.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r12.1<2>:ud   r4.0<1;0>:ud      r35.0<1;0>:ud     r40.0<0>:ud      {I@1}
        mov (8|M0)               r12.0<2>:d    r15.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r12     r88:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L20256                  L20256                
L19712:
(W)     mul (1|M0)               acc0.0<1>:ud  r127.1<0;1,0>:ud  r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r17.0<1>:ud   r127.1<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r127.4<0;1,0>:d   6:w              
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.5<1>:d   r17.0<0;1,0>:d    2:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     shl (1|M0)               r39.0<1>:d    r16.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r28.0<1>:ud   r16.0<0;1,0>:ud   30:w              
        addc (8|M0)              r14.0<1>:ud   r34.0<1;1,0>:ud   r39.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r38.0<1>:d    r127.5<0;1,0>:d   r28.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r8.1<2>:ud    r4.0<1;0>:ud      r35.0<1;0>:ud     r38.0<0>:ud      {I@1}
        mov (8|M0)               r8.0<2>:d     r14.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r8      r89:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L20256                  L20256                
L19896:
(W)     mul (1|M0)               acc0.0<1>:ud  r127.2<0;1,0>:ud  r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r15.0<1>:ud   r127.2<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r127.4<0;1,0>:ud  0x7:uw             
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.5<1>:d   r15.0<0;1,0>:d    2:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$3.src}
(W)     shl (1|M0)               r37.0<1>:d    r14.0<0;1,0>:d    2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$1.src}
(W)     shr (1|M0)               r27.0<1>:ud   r14.0<0;1,0>:ud   30:w               {$0.src}
        sync.nop                             null                             {Compacted,$7.src}
        addc (8|M0)              r13.0<1>:ud   r34.0<1;1,0>:ud   r37.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r36.0<1>:d    r127.5<0;1,0>:d   r27.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r6.1<2>:ud    r4.0<1;0>:ud      r35.0<1;0>:ud     r36.0<0>:ud      {I@1}
        mov (8|M0)               r6.0<2>:d     r13.0<1;1,0>:d                  
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r6      r90:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L20256                  L20256                
L20096:
(W)     mul (1|M0)               acc0.0<1>:ud  r127.3<0;1,0>:ud  r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r13.0<1>:ud   r127.3<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.5<1>:d   r13.0<0;1,0>:d    2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     shl (1|M0)               r33.0<1>:d    r12.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r26.0<1>:ud   r12.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$11.src}
        addc (8|M0)              r9.0<1>:ud    r34.0<1;1,0>:ud   r33.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r32.0<1>:d    r127.5<0;1,0>:d   r26.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$3.src}
        add3 (8|M0)              r120.1<2>:ud  r6.0<1;0>:ud      r35.0<1;0>:ud     r32.0<0>:ud      {I@1}
        mov (8|M0)               r120.0<2>:d   r9.0<1;1,0>:d                   
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r120    r91:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
L20256:
        join (8|M0)                          L21656                                
L20272:
        shl (8|M0)               r4.0<1>:d     r11.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r126.0<1>:ud  r11.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$3.src}
        addc (8|M0)              r6.0<1>:ud    r4.0<1;1,0>:ud    r3.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r126.0<1;0>:ud    r127.6<0>:ud     {I@2}
        sync.nop                             null                             {Compacted,$13.src}
        addc (8|M0)              r125.0<1>:ud  r6.0<1;1,0>:ud    r24.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r123.0<1>:ud  r6.0<1;1,0>:ud    r3.4<0;1,0>:ud   {AccWrEn,Compacted,$10.src}
        sync.allrd                           ($7,$8)                
        add3 (8|M0)              r80.1<2>:ud   r5.0<1;0>:ud      r7.0<1;0>:ud      r25.0<0>:ud      {I@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r80.0<2>:d    r125.0<1;1,0>:d                 
        add3 (8|M0)              r68.1<2>:ud   r4.0<1;0>:ud      r7.0<1;0>:ud      r127.7<0>:ud     {I@2}
        mov (8|M0)               r68.0<2>:d    r123.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r80     r92:1   0x0            0x04000584           {A@3,$12} // wr:2+1, rd:0; store.ugm.d32.a64
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r68     r93:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L21656                  L21656                
L20496:
(W)     mul (1|M0)               acc0.0<1>:ud  r3.2<0;1,0>:ud    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r5.0<1>:ud    r3.2<0;1,0>:ud    r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r127.4<0;1,0>:ud  0x3:uw             
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.5<1>:d   r5.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r3.5<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.4<1>:ud    r4.0<0;1,0>:ud    30:w              
        addc (8|M0)              r122.0<1>:ud  r6.0<1;1,0>:ud    r3.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.5<1>:d   r127.5<0;1,0>:d   r3.4<0;1,0>:d    {I@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($5,$7,$11)                
        add3 (8|M0)              r66.1<2>:ud   r4.0<1;0>:ud      r7.0<1;0>:ud      r127.5<0>:ud     {I@1}
        mov (8|M0)               r66.0<2>:d    r122.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r66     r94:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L21656                  L21656                
L20696:
(W)     mul (1|M0)               acc0.0<1>:ud  r3.3<0;1,0>:ud    r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r125.0<1>:ud  r3.3<0;1,0>:ud    r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r127.4<0;1,0>:d   4:w              
(W)     mov (1|M0)               r124.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.5<1>:d   r125.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.7<1>:d   r124.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.6<1>:ud  r124.0<0;1,0>:ud  30:w              
        sync.nop                             null                             {Compacted,$0.src}
        addc (8|M0)              r121.0<1>:ud  r6.0<1;1,0>:ud    r127.7<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.5<1>:d   r127.5<0;1,0>:d   r127.6<0;1,0>:d  {I@2}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($5,$6,$9)                
        add3 (8|M0)              r64.1<2>:ud   r3.0<1;0>:ud      r7.0<1;0>:ud      r127.5<0>:ud     {I@1}
        mov (8|M0)               r64.0<2>:d    r121.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r64     r95:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L21656                  L21656                
L20904:
(W)     mul (1|M0)               acc0.0<1>:ud  r127.0<0;1,0>:ud  r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r123.0<1>:ud  r127.0<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r127.4<0;1,0>:ud  0x5:uw             
(W)     mov (1|M0)               r122.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.5<1>:d   r123.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.7<1>:d   r122.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.6<1>:ud  r122.0<0;1,0>:ud  30:w              
        addc (8|M0)              r120.0<1>:ud  r6.0<1;1,0>:ud    r127.7<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.5<1>:d   r127.5<0;1,0>:d   r127.6<0;1,0>:d  {I@2}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($8,$10)                
        add3 (8|M0)              r62.1<2>:ud   r3.0<1;0>:ud      r7.0<1;0>:ud      r127.5<0>:ud     {I@1}
        mov (8|M0)               r62.0<2>:d    r120.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r62     r96:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L21656                  L21656                
L21104:
(W)     mul (1|M0)               acc0.0<1>:ud  r127.1<0;1,0>:ud  r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r121.0<1>:ud  r127.1<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r127.4<0;1,0>:d   6:w              
(W)     mov (1|M0)               r120.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.5<1>:d   r121.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.7<1>:d   r120.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.6<1>:ud  r120.0<0;1,0>:ud  30:w              
        sync.nop                             null                             {Compacted,$14.src}
        addc (8|M0)              r119.0<1>:ud  r6.0<1;1,0>:ud    r127.7<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.5<1>:d   r127.5<0;1,0>:d   r127.6<0;1,0>:d  {I@2}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r60.1<2>:ud   r3.0<1;0>:ud      r7.0<1;0>:ud      r127.5<0>:ud     {I@1}
        mov (8|M0)               r60.0<2>:d    r119.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r60     r97:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L21656                  L21656                
L21304:
(W)     mul (1|M0)               acc0.0<1>:ud  r127.2<0;1,0>:ud  r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r119.0<1>:ud  r127.2<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r127.4<0;1,0>:ud  0x7:uw             
(W)     mov (1|M0)               r118.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r127.5<1>:d   r119.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shl (1|M0)               r127.7<1>:d   r118.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r127.6<1>:ud  r118.0<0;1,0>:ud  30:w              
        addc (8|M0)              r118.0<1>:ud  r6.0<1;1,0>:ud    r127.7<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r127.5<1>:d   r127.5<0;1,0>:d   r127.6<0;1,0>:d  {I@2}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r58.1<2>:ud   r3.0<1;0>:ud      r7.0<1;0>:ud      r127.5<0>:ud     {I@1}
        mov (8|M0)               r58.0<2>:d    r118.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r58     r98:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L21656                  L21656                
L21496:
(W)     mul (1|M0)               acc0.0<1>:ud  r127.3<0;1,0>:ud  r2.10<0;1,0>:uw 
        sync.nop                             null                             {Compacted,$8.src}
(W)     mach (1|M0)              r117.0<1>:ud  r127.3<0;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,$5.src}
(W)     mov (1|M0)               r116.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r126.0<1>:d   r117.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shl (1|M0)               r126.2<1>:d   r116.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r126.1<1>:ud  r116.0<0;1,0>:ud  30:w              
        addc (8|M0)              r117.0<1>:ud  r6.0<1;1,0>:ud    r126.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r4.0<1>:d     r126.0<0;1,0>:d   r126.1<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r125.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.dst}
        add3 (8|M0)              r42.1<2>:ud   r125.0<1;0>:ud    r7.0<1;0>:ud      r4.0<0>:ud       {I@1}
        mov (8|M0)               r42.0<2>:d    r117.0<1;1,0>:d                 
// send: store y[id * n + row] for one entry of the tile (one row per lane).
        send.ugm (8|M0)          null     r42     r99:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
L21656:
        join (8|M0)                          L21672                                
L21672:
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (8|M0)               r112.0<1>:f   r83.0<1;1,0>:f                   {Compacted,$5.dst}
// send: end of thread.
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L21704:
(W)     mov (16|M0)              null<1>:ud    0x8CB4848B:ud                             
(W)     mov (16|M0)              null<1>:ud    0xAD0FA518:ud                             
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
