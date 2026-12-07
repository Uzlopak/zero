// moe_q4k_f16(words, weights, counts, order, starts, y, k, n, capacity): grouped Q4_K expert down projections on
// FP16 activations tiled per list (moe_tile_f16, from entry starts[expert]), weights interleaved by eight rows.
// SIMD8; eight list entries and 16 rows (two column tiles) per thread. Per block of 256 values the headers are
// read once, then its eight 32-value sub-blocks run unrolled. Baseline moe_q4k_f16.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Load the arguments.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r72.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r91.0<1>:d    r72.7<0;1,0>:d                   {A@1}
(W)     shl (1|M0)               r2.7<1>:d     r72.6<0;1,0>:d    7:w               {$0.dst}
(W)     shl (1|M0)               r91.3<1>:d    r91.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r91.2<1>:ud   r91.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r91.3<0;1,0>:ud   r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r3.0<1>:d     r72.8<0;1,0>:ub   4:w              
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r6.1<2>:ud    r5.0<0;0>:ud      r91.2<0;0>:ud     r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r91.1<1>:d    r2.7<0;1,0>:d     r3.0<0;1,0>:d   
// Load counts[expert], one dword.
(W)     send.ugm (1|M0)          r102     r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r91.1<0;1,0>:ud   r2.5<0;1,0>:ud   {I@1}
(W)     shl (1|M0)               r82.7<1>:d    r72.1<0;1,0>:d    3:w              
        sync.nop                             null                             {Compacted,$1.dst}
(W&f0.1) cmp (8|M0)   (lt)f0.1   null<1>:ud    r82.7<0;1,0>:ud   r102.0<0;1,0>:ud {I@1}
// A group past the list or past n stops.
(~f0.1) goto (8|M0)                          L41640                  L41640                
L320:
(W)     mul (1|M0)               acc0.0<1>:ud  r91.0<0;1,0>:ud   r2.12<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r91.0<0;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r82.4<1>:d    r102.0<0;1,0>:d   -r82.7<0;1,0>:d 
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r2.7<1>:ud    r82.4<0;1,0>:ud   0x8:uw              {I@2}
(W)     addc (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    r82.7<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)    (eq)f0.0   r5.0<1>:d     r2.7<0;1,0>:d     -1:w               {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r2.14<1>:hf   0.0:hf                              {I@3}
(W)     add (1|M0)               r5.1<1>:ud    r7.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@2}
(W)     shr (1|M0)               r5.3<1>:ud    r6.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r10.0<1>:ud   r5.2<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@3}
(W&f0.0) sel (1|M0)              r3.0<1>:d     r2.14<0;1,0>:w    4:w               {F@1}
(W)     shl (1|M0)               r8.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted,I@4}
(W)     sel (1|M0)    (lt)f0.0   r5.1<1>:ud    r5.0<0;1,0>:ud    0x2:uw             
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r2.7<1>:ud    r5.0<0;1,0>:ud    0x3:uw             
(W)     or (1|M0)                r9.0<1>:d     r8.0<0;1,0>:d     r5.3<0;1,0>:d    {Compacted,I@4}
(W)     addc (1|M0)              r4.0<1>:ud    r10.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r7.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted,I@5}
(W)     add3 (1|M0)              r10.1<1>:ud   r11.0<0;0>:ud     r9.0<0;0>:ud      r1.7<0>:ud       {I@3}
(W)     shl (1|M0)               r3.0<1>:d     r2.7<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r5.1<1>:ud    r5.0<0;1,0>:ud    0x4:uw             
(W)     addc (1|M0)              r8.0<1>:ud    r10.0<0;1,0>:ud   r7.0<0;1,0>:ud   {AccWrEn,I@5}
(W)     sel (1|M0)    (lt)f0.0   r2.7<1>:ud    r5.0<0;1,0>:ud    0x5:uw             
(W)     add (1|M0)               r14.1<2>:ud   r6.0<0;1,0>:ud    r10.1<0;1,0>:ud  {I@4}
(W)     shl (1|M0)               r7.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted,I@4}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r10.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r14.0<2>:f    r4.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r12.1<2>:f    r10.1<0;1,0>:f                   {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r5.1<1>:ud    r5.0<0;1,0>:ud    0x6:uw             
(W)     add (1|M0)               r16.1<2>:ud   r9.0<0;1,0>:ud    r10.1<0;1,0>:ud  {I@3}
(W)     shl (1|M0)               r3.0<1>:d     r2.7<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@2}
(W)     addc (1|M0)              r9.0<1>:ud    r10.0<0;1,0>:ud   r7.0<0;1,0>:ud   {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
// Load ids[i] = list entry min(i, live - 1), kept for the stores, or starts[expert]: one dword.
(W)     send.ugm (1|M0)          r110     r12     null:0  0x0            0x02108580           {$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r16.0<2>:f    r8.0<0;1,0>:f                    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r2.7<1>:ud    r5.0<0;1,0>:ud    0x7:uw             
(W)     shl (1|M0)               r7.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted,I@6}
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r12.1<2>:ud   r4.0<0;1,0>:ud    r10.1<0;1,0>:ud  {I@4}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     addc (1|M0)              r4.0<1>:ud    r10.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn}
// Load ids[i] = list entry min(i, live - 1), kept for the stores, or starts[expert]: one dword.
(W)     send.ugm (1|M0)          r109     r14     null:0  0x0            0x02108580           {$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r12.0<2>:f    r6.0<0;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r2.7<0;1,0>:d     2:w               {Compacted,I@5}
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r14.1<2>:ud   r8.0<0;1,0>:ud    r10.1<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     addc (1|M0)              r8.0<1>:ud    r10.0<0;1,0>:ud   r7.0<0;1,0>:ud   {AccWrEn}
// Load ids[i] = list entry min(i, live - 1), kept for the stores, or starts[expert]: one dword.
(W)     send.ugm (1|M0)          r108     r16     null:0  0x0            0x02108580           {$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r14.0<2>:f    r9.0<0;1,0>:f                    {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r16.1<2>:ud   r6.0<0;1,0>:ud    r10.1<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     addc (1|M0)              r6.0<1>:ud    r10.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r16.0<2>:f    r4.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     addc (1|M0)              r7.0<1>:ud    r91.3<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
// Load ids[i] = list entry min(i, live - 1), kept for the stores, or starts[expert]: one dword.
(W)     send.ugm (1|M0)          r105     r16     null:0  0x0            0x02108580           {A@5,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (1|M0)               r16.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r16.1<2>:ud   r11.0<0;0>:ud     r91.2<0;0>:ud     r2.1<0>:ud       {I@1}
// Load ids[i] = list entry min(i, live - 1), kept for the stores, or starts[expert]: one dword.
(W)     send.ugm (1|M0)          r107     r12     null:0  0x0            0x02108580           {$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,$6.src}
// Load ids[i] = list entry min(i, live - 1), kept for the stores, or starts[expert]: one dword.
(W)     send.ugm (1|M0)          r8       r16     null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// Load ids[i] = list entry min(i, live - 1), kept for the stores, or starts[expert]: one dword.
(W)     send.ugm (1|M0)          r106     r14     null:0  0x0            0x02108580           {$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r12.1<2>:ud   r9.0<0;1,0>:ud    r10.1<0;1,0>:ud 
(W)     add (1|M0)               r14.1<2>:ud   r4.0<0;1,0>:ud    r10.1<0;1,0>:ud  {$8.src}
(W)     mov (1|M0)               r14.0<2>:f    r6.0<0;1,0>:f                    {Compacted}
// Load ids[i] = list entry min(i, live - 1), kept for the stores, or starts[expert]: one dword.
(W)     send.ugm (1|M0)          r104     r12     null:0  0x0            0x02108580           {A@2,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// Load ids[i] = list entry min(i, live - 1), kept for the stores, or starts[expert]: one dword.
(W)     send.ugm (1|M0)          r103     r14     null:0  0x0            0x02108580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shr (1|M0)               r2.7<1>:ud    r2.4<0;1,0>:ud    1:w              
(W)     shr (1|M0)               r82.6<1>:ud   r2.4<0;1,0>:ud    8:w              
(W)     mov (8|M0)               r93.0<1>:w    0x76543210:v                              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r82.6<0;1,0>:d    0:w               {I@2}
(W)     addc (1|M0)              r5.0<1>:ud    r8.0<0;1,0>:ud    r82.7<0;1,0>:ud  {AccWrEn,$7.dst}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r5.0<0;1,0>:ud    r2.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r5.0<0;1,0>:ud    r2.7<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.7<0;1,0>:ud    r9.0<0;1,0>:uw   {I@4}
(W)     shl (1|M0)               r10.1<1>:d    r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mach (1|M0)              r6.0<1>:d     r2.7<0;1,0>:ud    r9.0<0;1,0>:d   
        sync.nop                             null                             {Compacted,$10.src}
(W)     addc (1|M0)              r14.0<1>:ud   r10.1<0;1,0>:ud   r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r10.0<1>:d    r4.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r82.6<0;1,0>:ud   0x480:uw             
(W)     shr (1|M0)               r7.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r7.1<1>:d     r10.0<0;1,0>:d    2:w               {Compacted,I@4}
(W)     mach (1|M0)              r13.0<1>:ud   r82.6<0;1,0>:ud   0x480:ud              {AccWrEn}
(W)     or (1|M0)                r8.0<1>:d     r7.1<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$9.src}
(W)     mov (1|M0)               r93.5<1>:d    r13.0<0;1,0>:d                   {I@3}
(W)     add3 (1|M0)              r82.1<1>:ud   r11.0<0;0>:ud     r8.0<0;0>:ud      r1.1<0>:ud       {I@3}
(W)     mov (1|M0)               r93.4<1>:ud   r12.0<0;1,0>:ud                  {I@3}
(~f1.1) goto (8|M0)                          L1824                  L1824                
L1616:
        mov (8|M0)               r90.0<1>:ud   0x0:ud                             
        mov (8|M0)               r89.0<1>:ud   0x0:ud                             
        mov (8|M0)               r88.0<1>:ud   0x0:ud                             
        mov (8|M0)               r87.0<1>:ud   0x0:ud                             
        mov (8|M0)               r86.0<1>:ud   0x0:ud                             
        mov (8|M0)               r85.0<1>:ud   0x0:ud                             
        mov (8|M0)               r84.0<1>:ud   0x0:ud                             
        mov (8|M0)               r83.0<1>:ud   0x0:ud                             
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1824                  L38432                
L1824:
        join (8|M0)                          L38432                                
L1840:
(W)     mul (1|M0)               acc0.0<1>:ud  r91.0<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r91.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r91.3<1>:d    r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r91.2<1>:d    r1.3<0;1,0>:d                   
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r91.1<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r82.2<1>:d    15:w                              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud    3:w               {I@3}
(W)     add (1|M0)               r2.7<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r82.5<1>:d    48:w                              
(W)     shl (1|M0)               r5.2<1>:d     r2.7<0;1,0>:d     29:w               {I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r2.7<0;1,0>:ud    3:w              
(W)     or (1|M0)                r8.0<1>:d     r7.0<0;1,0>:d     r5.2<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r8.0<0;1,0>:ud    r93.8<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    r93.4<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:ud    r93.10<0;1,0>:uw
(W)     mach (1|M0)              r11.0<1>:d    r8.0<0;1,0>:ud    r93.5<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r93.4<0;1,0>:ud   r5.2<0;1,0>:uw  
(W)     add (1|M0)               r8.1<1>:d     r10.0<0;1,0>:d    r11.0<0;1,0>:d   {Compacted,I@2}
(W)     mach (1|M0)              r11.0<1>:d    r93.4<0;1,0>:ud   r5.1<0;1,0>:d   
(W)     addc (1|M0)              r3.0<1>:ud    r8.0<0;1,0>:ud    0x1:ud              {AccWrEn}
(W)     mov (1|M0)               r91.7<1>:ud   r9.0<0;1,0>:ud                  
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    r93.8<0;1,0>:uw  {I@3}
(W)     mach (1|M0)              r7.0<1>:ud    r3.0<0;1,0>:ud    r93.4<0;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r2.7<1>:ud    r4.0<0;1,0>:ud    r5.1<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:ud    r93.10<0;1,0>:uw
(W)     mach (1|M0)              r9.0<1>:d     r3.0<0;1,0>:ud    r93.5<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r93.4<0;1,0>:ud   r2.14<0;1,0>:uw  {I@4}
(W)     or (1|M0)                r8.0<1>:d     r91.1<0;1,0>:d    8:w               {Compacted}
(W)     add (1|M0)               r9.1<1>:d     r7.0<0;1,0>:d     r9.0<0;1,0>:d    {Compacted,I@3}
(W)     mach (1|M0)              r9.0<1>:d     r93.4<0;1,0>:ud   r2.7<0;1,0>:d   
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r82.3<1>:d    0:w                              
(W)     mov (1|M0)               r82.0<1>:f    r14.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r91.6<1>:d    r8.1<0;1,0>:d     r11.0<0;1,0>:d  
(W)     mov (1|M0)               r91.5<1>:ud   r6.0<0;1,0>:ud                  
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r8.0<0;1,0>:ud    r2.5<0;1,0>:ud   {I@6}
(W)     add (1|M0)               r91.4<1>:d    r9.1<0;1,0>:d     r9.0<0;1,0>:d    {I@5}
// Loop over the k / 256 blocks: the eight rows' headers once, then the eight sub-blocks unrolled: the tile's A operands and their sums, then per column tile its nibbles and products.
L2536:
(W)     mul (1|M0)               r2.7<1>:d     r82.3<0;1,0>:d    1152:w               {I@5}
(W)     mov (1|M0)               r3.0<2>:f     r82.0<0;1,0>:f                   {Compacted,F@1}
(W)     addc (1|M0)              r4.0<1>:ud    r91.3<0;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r3.1<2>:f     r82.1<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r92.0<1>:ud   r4.0<0;1,0>:ud    r91.7<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r3.2<1>:ud    r5.0<0;1,0>:ud    r91.2<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r92.0<0;1,0>:ud   0x10:ud              {AccWrEn,I@3}
(W)     add3 (1|M0)              r2.1<1>:ud    r6.0<0;0>:ud      r3.2<0;0>:ud      r91.6<0>:ud      {I@2}
(W)     mov (1|M0)               r3.4<2>:d     r92.0<0;1,0>:d                  
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.5<2>:d     r2.1<0;1,0>:d                    {I@3}
(W)     mov (1|M0)               r4.2<2>:d     r9.0<0;1,0>:d                   
(W)     addc (1|M0)              r12.0<1>:ud   r92.0<0;1,0>:ud   0x20:ud              {AccWrEn}
(W)     add (1|M0)               r4.3<2>:ud    r10.0<0;1,0>:ud   r2.1<0;1,0>:ud   {I@4}
(W)     mov (2|M0)               r7.0<1>:ud    r3.4<1;1,0>:ud                   {I@4}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// Block read, once per block: the eight rows' f16 d or dmin (16 bytes).
(W)     send.ugm (1|M0)          r8       r7      null:0  0x0            0x0210B580           {A@2,$14} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (2|M0)               r5.0<1>:ud    r4.2<1;1,0>:ud                  
(W)     addc (1|M0)              r7.0<1>:ud    r92.0<0;1,0>:ud   0x40:ud              {AccWrEn,$14.src}
// Block read, once per block: the eight rows' f16 d or dmin (16 bytes).
(W)     send.ugm (1|M0)          r11      r5      null:0  0x0            0x0210B580           {A@2,$15} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r92.0<0;1,0>:ud   0x60:ud              {AccWrEn,$15.src}
(W)     mov (1|M0)               r8.4<2>:d     r12.0<0;1,0>:d                   {$14.dst}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r91.0<1>:ud   r4.0<0;1,0>:ud    r91.5<0;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r8.5<2>:ud    r6.0<0;1,0>:ud    r2.1<0;1,0>:ud  
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.4<2>:d     r7.0<0;1,0>:d                    {I@7}
(W)     add3 (1|M0)              r2.0<1>:ud    r12.0<0;0>:ud     r3.2<0;0>:ud      r91.4<0>:ud      {I@2}
(W)     add (1|M0)               r3.5<2>:ud    r14.0<0;1,0>:ud   r2.1<0;1,0>:ud  
(W)     add (1|M0)               r4.3<2>:ud    r10.0<0;1,0>:ud   r2.1<0;1,0>:ud  
(W)     mov (2|M0)               r13.0<1>:ud   r8.4<1;1,0>:ud                  
(W)     mov (1|M0)               r7.0<2>:f     r91.0<0;1,0>:f                   {Compacted,I@5}
(W)     mov (1|M0)               r7.1<2>:d     r2.0<0;1,0>:d                    {I@4}
(W)     addc (1|M0)              r10.0<1>:ud   r91.0<0;1,0>:ud   0x10:ud              {AccWrEn}
// Block read, once per block: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r81      r13     null:0  0x0            0x0210C580           {A@3,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r4.2<2>:d     r5.0<0;1,0>:d                   
(W)     mov (2|M0)               r9.0<1>:ud    r3.4<1;1,0>:ud                  
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (2|M0)               r13.0<1>:f    r7.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// Block read, once per block: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r80      r9      null:0  0x0            0x0210C580           {A@2,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,F@1}
        sync.nop                             null                             {Compacted,$1.src}
// Block read, once per block: the eight rows' f16 d or dmin (16 bytes).
(W)     send.ugm (1|M0)          r9       r13     null:0  0x0            0x0210B580           {$7} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (1|M0)               r8.4<2>:d     r10.0<0;1,0>:d                  
(W)     add (1|M0)               r8.5<2>:ud    r5.0<0;1,0>:ud    r2.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (2|M0)               r6.0<1>:ud    r4.2<1;1,0>:ud                  
(W)     mov (2|M0)               r4.0<1>:ud    r8.4<1;1,0>:ud                   {I@2}
// Block read, once per block: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r79      r6      null:0  0x0            0x0210C580           {A@2,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,$14.src}
// Block read, once per block: the eight rows' f16 d or dmin (16 bytes).
(W)     send.ugm (1|M0)          r6       r4      null:0  0x0            0x0210B580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     addc (1|M0)              r12.0<1>:ud   r91.0<0;1,0>:ud   0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r12.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r3.3<2>:ud    r14.0<0;1,0>:ud   r2.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (2|M0)               r7.0<1>:ud    r3.2<1;1,0>:ud                   {I@1}
// Block read, once per block: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r76      r7      null:0  0x0            0x0210C580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (2|M0)               r7.0<1>:f     r3.0<1;1,0>:f                    {Compacted,$12.src}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r64      r7      null:0  0x0            0x0240E580           {A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r73.0<1>:f    r8.0<1;1,0>:hf                  
        mov (8|M0)               r78.0<1>:f    r9.0<1;1,0>:hf                   {$7.dst}
(W)     addc (1|M0)              r9.0<1>:ud    r91.0<0;1,0>:ud   0x40:ud              {AccWrEn,F@1}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r4.0<1>:ud    r91.0<0;1,0>:ud   0x60:ud              {AccWrEn,$2.src}
(W)     add (1|M0)               r9.3<2>:ud    r5.0<0;1,0>:ud    r2.0<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r77.0<1>:f    r6.0<1;1,0>:hf                   {$2.dst}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     addc (1|M0)              r5.0<1>:ud    r7.0<0;1,0>:ud    0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r9.2<2>:d     r9.0<0;1,0>:d                   
(W)     add (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud  r7.1<0;1,0>:ud  
(W)     mov (1|M0)               r9.0<1>:f     r5.0<0;1,0>:f                    {Compacted,A@2}
(W)     mov (1|M0)               r9.1<1>:ud    r13.0<0;1,0>:ud                  {I@1}
(W)     mov (2|M0)               r10.0<1>:ud   r9.2<1;1,0>:ud                  
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r68      r9      null:0  0x0            0x0240E580           {A@1,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
// Block read, once per block: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r75      r10     null:0  0x0            0x0210C580           {A@1,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     addc (1|M0)              r10.0<1>:ud   r82.0<0;1,0>:ud   0x100:ud              {AccWrEn,$13.src}
(W)     add (1|M0)               r4.3<2>:ud    r6.0<0;1,0>:ud    r2.0<0;1,0>:ud   {Compacted}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.4<2>:d     r10.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r8.5<2>:ud    r6.0<0;1,0>:ud    r82.1<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r4.2<2>:d     r4.0<0;1,0>:d                   
(W)     mov (2|M0)               r4.0<1>:ud    r8.4<1;1,0>:ud                   {I@2}
(W)     mov (2|M0)               r12.0<1>:ud   r4.2<1;1,0>:ud                   {I@2}
(W)     addc (1|M0)              r3.0<1>:ud    r4.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@2}
// Block read, once per block: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r74      r12     null:0  0x0            0x0210C580           {A@2,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     add (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud  r4.1<0;1,0>:ud   {$11.src}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (1|M0)               r7.0<1>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r7.1<1>:ud    r12.0<0;1,0>:ud                  {I@1}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r56      r4      null:0  0x0            0x0240E580           {$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r60      r7      null:0  0x0            0x0240E580           {A@1,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (8|M0)               r5.0<1>:f     7.826805e-03:f                              
        and (8|M0)               r3.0<1>:d     r81.0<1;1,0>:d    63:w               {Compacted,$0.dst}
        mov (8|M0)               r13.0<1>:f    r5.0<0;1,0>:f                    {Compacted,F@1}
        mov (8|M0)               r29.0<1>:f    r5.0<0;1,0>:f                    {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r92.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@1}
        mov (8|M0)               r14.0<1>:d    r5.1<0;1,0>:d                   
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.6<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r2.7<2>:ud    r6.0<0;1,0>:ud    r2.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r15.0<1>:d    r5.2<0;1,0>:d                   
        mov (8|M0)               r16.0<1>:d    r5.3<0;1,0>:d                   
        mov (8|M0)               r17.0<1>:d    r5.4<0;1,0>:d                   
        mov (8|M0)               r18.0<1>:d    r5.5<0;1,0>:d                   
        mov (8|M0)               r19.0<1>:d    r5.6<0;1,0>:d                   
        mov (8|M0)               r20.0<1>:d    r5.7<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (2|M0)               r7.0<1>:ud    r2.6<1;1,0>:ud                   {I@7}
        mov (8|M0)               r30.0<1>:d    r5.1<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$7.src}
(W)     addc (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@2}
        mov (8|M0)               r31.0<1>:d    r5.2<0;1,0>:d                   
(W)     add (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud  r7.1<0;1,0>:ud  
        mov (8|M0)               r32.0<1>:d    r5.3<0;1,0>:d                   
        mov (8|M0)               r33.0<1>:d    r5.4<0;1,0>:d                   
        mov (8|M0)               r34.0<1>:d    r5.5<0;1,0>:d                   
        mov (8|M0)               r35.0<1>:d    r5.6<0;1,0>:d                   
        mov (8|M0)               r36.0<1>:d    r5.7<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$4.src}
        and (8|M0)               r4.0<1>:d     r80.0<1;1,0>:d    63:w               {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$7.dst}
// DPAS: the low 16 activations by ones.
        dpas.8x8 (8|M0)          r21:f         null:f            r13:hf            r64.0:hf         {$3}
        sync.nop                             null                             {Compacted,$3.src}
// Block read, column tile 0: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r12      r7      null:0  0x0            0x0240E580           {$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r20.1<1>:ud   r10.0<0;1,0>:ud                  {I@7}
(W)     mov (1|M0)               r20.0<1>:f    r9.0<0;1,0>:f                    {Compacted}
// Block read, column tile 0: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r16      r20     null:0  0x0            0x0240E580           {A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.allwr                           ($3,$5)                
// DPAS: the high 16 by ones, accumulated: each entry's activation sum, for the minimum.
        dpas.8x8 (8|M0)          r21:f         r21:f             r29:hf            r56.0:hf         {$4}
        mov (8|M0)               r101.0<1>:f   r21.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (8|M0)               r100.0<1>:f   r22.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r99.0<1>:f    r23.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r98.0<1>:f    r24.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r97.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r96.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r95.0<1>:f    r27.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r94.0<1>:f    r28.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$0.dst}
        and (8|M0)               r21.0<1>:d    r12.0<1;1,0>:d    252645135:d               {F@7}
        and (8|M0)               r9.0<1>:d     r13.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r30.0<4>:ub   r21.1<4;1,0>:ub                  {I@2}
        mov (8|M0)               r31.0<4>:ub   r21.3<4;1,0>:ub                 
        mov (8|M0)               r6.0<2>:hf    r30.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r22.0<2>:hf   r21.0<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r21.2<4;1,0>:ub                 
        mov (8|M0)               r7.0<2>:hf    r31.0<4;1,0>:ub                  {I@2}
        and (8|M0)               r21.0<1>:d    r14.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r10.0<4>:ub   r9.1<4;1,0>:ub                  
        mov (8|M0)               r22.1<2>:uw   r6.0<2;1,0>:uw                  
        mov (8|M0)               r6.0<4>:ub    r9.3<4;1,0>:ub                  
        mov (8|M0)               r23.0<2>:hf   r5.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r23.1<2>:uw   r7.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r7.0<4>:ub    r21.1<4;1,0>:ub                  {I@5}
        mov (8|M0)               r30.0<4>:ub   r9.2<4;1,0>:ub                  
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r20.0<2>:hf   r10.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r5.0<2>:hf    r6.0<4;1,0>:ub                   {I@4}
        and (8|M0)               r6.0<1>:d     r15.0<1;1,0>:d    252645135:d               {F@1}
        mov (8|M0)               r31.0<2>:hf   r7.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r24.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r25.0<2>:hf   r30.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r24.1<2>:uw   r20.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r25.1<2>:uw   r5.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r20.0<4>:ub   r21.3<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r6.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r26.0<2>:hf   r21.0<4;1,0>:ub                 
        mov (8|M0)               r10.0<4>:ub   r21.2<4;1,0>:ub                 
        mov (8|M0)               r26.1<2>:uw   r31.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r31.0<4>:ub   r6.3<4;1,0>:ub                  
        mov (8|M0)               r30.0<2>:hf   r20.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r9.0<2>:hf    r5.0<4;1,0>:ub                   {I@4}
        sync.nop                             null                             {Compacted,$1.dst}
        and (8|M0)               r20.0<1>:d    r16.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r7.0<4>:ub    r6.2<4;1,0>:ub                  
        mov (8|M0)               r27.0<2>:hf   r10.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r10.0<2>:hf   r31.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r28.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r21.0<4>:ub   r20.1<4;1,0>:ub                  {I@2}
        mov (8|M0)               r28.1<2>:uw   r9.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r9.0<4>:ub    r20.3<4;1,0>:ub                 
        mov (8|M0)               r27.1<2>:uw   r30.0<2;1,0>:uw                 
        mov (8|M0)               r29.0<2>:hf   r7.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r29.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r5.0<4>:ub    r20.2<4;1,0>:ub                 
        and (8|M0)               r6.0<1>:d     r17.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r30.0<2>:hf   r21.0<4;1,0>:ub                  {A@4}
        mov (8|M0)               r7.0<2>:hf    r9.0<4;1,0>:ub                  
        and (8|M0)               r9.0<1>:d     r18.0<1;1,0>:d    252645135:d               {F@1}
        sync.nop                             null                             {Compacted,I@4}
// DPAS, column tile 0: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r40:f         null:f            r22:hf            r64.0:hf         {$7}
        mov (8|M0)               r32.0<2>:hf   r20.0<4;1,0>:ub                 
        mov (8|M0)               r33.0<2>:hf   r5.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r10.0<4>:ub   r6.1<4;1,0>:ub                   {I@2}
        mov (8|M0)               r32.1<2>:uw   r30.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r33.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r30.0<4>:ub   r6.3<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r9.1<4;1,0>:ub                   {I@5}
        mov (8|M0)               r34.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r21.0<4>:ub   r6.2<4;1,0>:ub                  
        mov (8|M0)               r31.0<2>:hf   r10.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r5.0<2>:hf    r30.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r20.0<2>:hf   r7.0<4;1,0>:ub                   {I@2}
        and (8|M0)               r6.0<1>:d     r19.0<1;1,0>:d    252645135:d               {F@4}
        mov (8|M0)               r36.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r35.0<2>:hf   r21.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r10.0<4>:ub   r9.2<4;1,0>:ub                   {F@5}
        mov (8|M0)               r34.1<2>:uw   r31.0<2;1,0>:uw                 
        mov (8|M0)               r36.1<2>:uw   r20.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r35.1<2>:uw   r5.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r31.0<4>:ub   r9.3<4;1,0>:ub                  
        mov (8|M0)               r20.0<4>:ub   r6.3<4;1,0>:ub                   {I@6}
        mov (8|M0)               r5.0<4>:ub    r6.1<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r6.2<4;1,0>:ub                  
        mov (8|M0)               r37.0<2>:hf   r10.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r21.0<2>:hf   r31.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r30.0<2>:hf   r5.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r10.0<2>:hf   r20.0<4;1,0>:ub                 
        mov (8|M0)               r38.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r39.0<2>:hf   r7.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r37.1<2>:uw   r21.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r38.1<2>:uw   r30.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r39.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r9.0<1>:f     r3.0<1;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 0: the high 16 values, accumulated; then sums += product * d * scale - total * dmin * min.
        dpas.8x8 (8|M0)          r40:f         r40:f             r32:hf            r56.0:hf         {$7}
        mul (8|M0)               acc0.0<1>:f   r73.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r3.0<1>:f     r4.0<1;1,0>:ud                   {Compacted}
        mad (8|M0)               r5.0<1>:f     r90.0<1;0>:f      acc0.0<1;0>:f     r40.0<1>:f       {Compacted,$7.dst}
        mad (8|M0)               acc2.0<1>:f   r89.0<1;0>:f      acc0.0<1;0>:f     r41.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r88.0<1;0>:f      acc0.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r87.0<1;0>:f      acc0.0<1;0>:f     r43.0<1>:f       {Compacted}
        mad (8|M0)               r6.0<1>:f     r86.0<1;0>:f      acc0.0<1;0>:f     r44.0<1>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r85.0<1;0>:f      acc0.0<1;0>:f     r45.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r84.0<1;0>:f      acc0.0<1;0>:f     r46.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r83.0<1;0>:f      acc0.0<1;0>:f     r47.0<1>:f       {Compacted}
        mov (8|M0)               r46.0<1>:f    r11.0<1;1,0>:hf                  {$15.dst}
        mul (8|M0)               acc1.0<1>:f   -r46.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@1}
        mad (8|M0)               r89.0<1>:f    r5.0<1;0>:f       acc1.0<1;0>:f     r101.0<1>:f      {Compacted}
        mad (8|M0)               r88.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r100.0<1>:f     
        mad (8|M0)               r87.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r99.0<1>:f      
        mad (8|M0)               r86.0<1>:f    r7.0<1;0>:f       acc1.0<1;0>:f     r98.0<1>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r6.0<1;0>:f       acc1.0<1;0>:f     r97.0<1>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r14.0<1;0>:f      acc1.0<1;0>:f     r96.0<1>:f       {Compacted}
        mad (8|M0)               r83.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r95.0<1>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r94.0<1>:f      
// Skip column tile 1 past n.
(~f0.0) goto (8|M0)                          L7664                  L7664                
L5968:
(W)     addc (1|M0)              r5.0<1>:ud    r91.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@1}
        and (8|M0)               r3.0<1>:d     r76.0<1;1,0>:d    63:w               {Compacted,$12.dst}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r5.3<2>:ud    r6.0<0;1,0>:ud    r2.0<0;1,0>:ud   {Compacted,I@2}
        and (8|M0)               r4.0<1>:d     r75.0<1;1,0>:d    63:w               {Compacted,$13.dst}
(W)     mov (2|M0)               r7.0<1>:ud    r5.2<1;1,0>:ud                   {I@2}
// Block read, column tile 1: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r8       r7      null:0  0x0            0x0240E580           {A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r16.0<1>:ud   r7.0<0;1,0>:ud    0x80:ud              {AccWrEn}
(W)     add (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud  r7.1<0;1,0>:ud  
(W)     mov (1|M0)               r18.0<1>:f    r16.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r18.1<1>:ud   r17.0<0;1,0>:ud                  {I@1}
// Block read, column tile 1: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r12      r18     null:0  0x0            0x0240E580           {A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        and (8|M0)               r19.0<1>:d    r8.0<1;1,0>:d     252645135:d               {$0.dst}
        and (8|M0)               r16.0<1>:d    r9.0<1;1,0>:d     252645135:d              
        mov (8|M0)               r28.0<4>:ub   r19.1<4;1,0>:ub                  {I@2}
        mov (8|M0)               r29.0<4>:ub   r19.3<4;1,0>:ub                 
        mov (8|M0)               r6.0<2>:hf    r28.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r20.0<2>:hf   r19.0<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r19.2<4;1,0>:ub                 
        mov (8|M0)               r7.0<2>:hf    r29.0<4;1,0>:ub                  {I@2}
        and (8|M0)               r19.0<1>:d    r10.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r17.0<4>:ub   r16.1<4;1,0>:ub                 
        mov (8|M0)               r20.1<2>:uw   r6.0<2;1,0>:uw                  
        mov (8|M0)               r6.0<4>:ub    r16.3<4;1,0>:ub                 
        mov (8|M0)               r21.0<2>:hf   r5.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r21.1<2>:uw   r7.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r7.0<4>:ub    r19.1<4;1,0>:ub                  {I@5}
        mov (8|M0)               r28.0<4>:ub   r16.2<4;1,0>:ub                 
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r18.0<2>:hf   r17.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r5.0<2>:hf    r6.0<4;1,0>:ub                   {I@4}
        and (8|M0)               r6.0<1>:d     r11.0<1;1,0>:d    252645135:d               {F@1}
        mov (8|M0)               r29.0<2>:hf   r7.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r22.0<2>:hf   r16.0<4;1,0>:ub                 
        mov (8|M0)               r23.0<2>:hf   r28.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r22.1<2>:uw   r18.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r23.1<2>:uw   r5.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r18.0<4>:ub   r19.3<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r6.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r24.0<2>:hf   r19.0<4;1,0>:ub                 
        mov (8|M0)               r17.0<4>:ub   r19.2<4;1,0>:ub                 
        mov (8|M0)               r24.1<2>:uw   r29.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r29.0<4>:ub   r6.3<4;1,0>:ub                  
        mov (8|M0)               r28.0<2>:hf   r18.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r16.0<2>:hf   r5.0<4;1,0>:ub                   {I@4}
        sync.nop                             null                             {Compacted,$1.dst}
        and (8|M0)               r18.0<1>:d    r12.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r7.0<4>:ub    r6.2<4;1,0>:ub                  
        mov (8|M0)               r25.0<2>:hf   r17.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r17.0<2>:hf   r29.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r26.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r19.0<4>:ub   r18.1<4;1,0>:ub                  {I@2}
        mov (8|M0)               r26.1<2>:uw   r16.0<2;1,0>:uw                  {A@1}
        mov (8|M0)               r16.0<4>:ub   r18.3<4;1,0>:ub                 
        mov (8|M0)               r25.1<2>:uw   r28.0<2;1,0>:uw                 
        mov (8|M0)               r27.0<2>:hf   r7.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r27.1<2>:uw   r17.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r5.0<4>:ub    r18.2<4;1,0>:ub                 
        and (8|M0)               r6.0<1>:d     r13.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r28.0<2>:hf   r19.0<4;1,0>:ub                  {A@4}
        mov (8|M0)               r7.0<2>:hf    r16.0<4;1,0>:ub                 
        and (8|M0)               r16.0<1>:d    r14.0<1;1,0>:d    252645135:d               {F@1}
        sync.nop                             null                             {Compacted,I@4}
// DPAS, column tile 1: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r38:f         null:f            r20:hf            r64.0:hf         {$7}
        mov (8|M0)               r30.0<2>:hf   r18.0<4;1,0>:ub                 
        mov (8|M0)               r31.0<2>:hf   r5.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r17.0<4>:ub   r6.1<4;1,0>:ub                   {I@2}
        mov (8|M0)               r30.1<2>:uw   r28.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r31.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r28.0<4>:ub   r6.3<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r16.1<4;1,0>:ub                  {I@5}
        mov (8|M0)               r32.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r19.0<4>:ub   r6.2<4;1,0>:ub                  
        mov (8|M0)               r29.0<2>:hf   r17.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r5.0<2>:hf    r28.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r18.0<2>:hf   r7.0<4;1,0>:ub                   {I@2}
        and (8|M0)               r6.0<1>:d     r15.0<1;1,0>:d    252645135:d               {F@4}
        mov (8|M0)               r34.0<2>:hf   r16.0<4;1,0>:ub                 
        mov (8|M0)               r33.0<2>:hf   r19.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r17.0<4>:ub   r16.2<4;1,0>:ub                  {F@5}
        mov (8|M0)               r32.1<2>:uw   r29.0<2;1,0>:uw                 
        mov (8|M0)               r34.1<2>:uw   r18.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r33.1<2>:uw   r5.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r29.0<4>:ub   r16.3<4;1,0>:ub                 
        mov (8|M0)               r18.0<4>:ub   r6.3<4;1,0>:ub                   {I@6}
        mov (8|M0)               r5.0<4>:ub    r6.1<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r6.2<4;1,0>:ub                  
        mov (8|M0)               r35.0<2>:hf   r17.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r19.0<2>:hf   r29.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r28.0<2>:hf   r5.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r17.0<2>:hf   r18.0<4;1,0>:ub                 
        mov (8|M0)               r36.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r37.0<2>:hf   r7.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r35.1<2>:uw   r19.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r36.1<2>:uw   r28.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r37.1<2>:uw   r17.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r8.0<1>:f     r3.0<1;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 1: the high 16 values, accumulated; then sums += product * d * scale - total * dmin * min.
        dpas.8x8 (8|M0)          r38:f         r38:f             r30:hf            r56.0:hf         {$7}
        mov (8|M0)               r15.0<1>:f    r4.0<1;1,0>:ud                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r77.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r48.0<1;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted,$7.dst}
        mad (8|M0)               acc3.0<1>:f   r49.0<1;0>:f      acc0.0<1;0>:f     r39.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r50.0<1;0>:f      acc0.0<1;0>:f     r40.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r51.0<1;0>:f      acc0.0<1;0>:f     r41.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r52.0<1;0>:f      acc0.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r6.0<1>:f     r53.0<1;0>:f      acc0.0<1;0>:f     r43.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r54.0<1;0>:f      acc0.0<1;0>:f     r44.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r55.0<1;0>:f      acc0.0<1;0>:f     r45.0<1>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r101.0<1>:f     
        mad (8|M0)               r49.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r100.0<1>:f     
        mad (8|M0)               r50.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r99.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r51.0<1>:f    r12.0<1;0>:f      acc1.0<1;0>:f     r98.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r52.0<1>:f    r7.0<1;0>:f       acc1.0<1;0>:f     r97.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r53.0<1>:f    r6.0<1;0>:f       acc1.0<1;0>:f     r96.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r54.0<1>:f    r13.0<1;0>:f      acc1.0<1;0>:f     r95.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r55.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r94.0<1>:f      
L7664:
        join (8|M0)                          L38432                                
L7680:
(W)     addc (1|M0)              r3.0<1>:ud    r82.0<0;1,0>:ud   0x200:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add (1|M0)               r3.3<2>:ud    r4.0<0;1,0>:ud    r82.1<0;1,0>:ud  {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r3.2<1;1,0>:ud                   {I@1}
(W)     addc (1|M0)              r6.0<1>:ud    r5.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r64      r5      null:0  0x0            0x0240E580           {$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud  r5.1<0;1,0>:ud  
(W)     mov (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r8.1<1>:ud    r7.0<0;1,0>:ud                   {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r82.0<0;1,0>:ud   0x300:ud              {AccWrEn}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r68      r8      null:0  0x0            0x0240E580           {A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r9.2<2>:d     r9.0<0;1,0>:d                    {I@2}
(W)     add (1|M0)               r9.3<2>:ud    r10.0<0;1,0>:ud   r82.1<0;1,0>:ud  {I@2}
(W)     mov (8|M0)               r6.0<1>:f     7.826805e-03:f                              
(W)     mov (2|M0)               r4.0<1>:ud    r9.2<1;1,0>:ud                   {I@1}
(W)     mov (2|M0)               r7.0<1>:ud    r2.6<1;1,0>:ud                  
(W)     addc (1|M0)              r3.0<1>:ud    r4.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@2}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r56      r4      null:0  0x0            0x0240E580           {$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud  r4.1<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r5.1<1>:ud    r11.0<0;1,0>:ud                  {I@1}
        mov (8|M0)               r12.0<1>:f    r6.0<0;1,0>:f                    {Compacted,F@2}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r60      r5      null:0  0x0            0x0240E580           {A@1,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r13.0<1>:d    r6.1<0;1,0>:d                   
        mov (8|M0)               r14.0<1>:d    r6.2<0;1,0>:d                   
        mov (8|M0)               r15.0<1>:d    r6.3<0;1,0>:d                   
        mov (8|M0)               r16.0<1>:d    r6.4<0;1,0>:d                   
        mov (8|M0)               r17.0<1>:d    r6.5<0;1,0>:d                   
        mov (8|M0)               r18.0<1>:d    r6.6<0;1,0>:d                   
        mov (8|M0)               r19.0<1>:d    r6.7<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$0.src}
// Block read, column tile 0: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r8       r7      null:0  0x0            0x0240E580           {$6} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r28.0<1>:f    r6.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r29.0<1>:d    r6.1<0;1,0>:d                   
        mov (8|M0)               r30.0<1>:d    r6.2<0;1,0>:d                   
        mov (8|M0)               r31.0<1>:d    r6.3<0;1,0>:d                   
        mov (8|M0)               r32.0<1>:d    r6.4<0;1,0>:d                   
        mov (8|M0)               r33.0<1>:d    r6.5<0;1,0>:d                   
        mov (8|M0)               r34.0<1>:d    r6.6<0;1,0>:d                   
        mov (8|M0)               r35.0<1>:d    r6.7<0;1,0>:d                   
        shr (8|M0)               r3.0<1>:ud    r81.0<1;1,0>:ud   8:w              
        shr (8|M0)               r5.0<1>:ud    r80.0<1;1,0>:ud   8:w               {$7.src}
        sync.nop                             null                             {Compacted,$1.src}
        and (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r6.0<1>:d     r5.0<1;1,0>:d     63:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// DPAS: the low 16 activations by ones.
        dpas.8x8 (8|M0)          r20:f         null:f            r12:hf            r64.0:hf         {$15}
(W)     addc (1|M0)              r16.0<1>:ud   r7.0<0;1,0>:ud    0x80:ud              {AccWrEn,$15.src}
(W)     add (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud  r7.1<0;1,0>:ud  
(W)     mov (1|M0)               r18.0<1>:f    r16.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r18.1<1>:ud   r17.0<0;1,0>:ud                  {I@1}
// Block read, column tile 0: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r12      r18     null:0  0x0            0x0240E580           {A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.allwr                           ($7,$15)                
// DPAS: the high 16 by ones, accumulated: each entry's activation sum, for the minimum.
        dpas.8x8 (8|M0)          r20:f         r20:f             r28:hf            r56.0:hf         {$1}
        shr (8|M0)               r3.0<1>:ud    r10.0<1;1,0>:ud   4:w               {$6.dst}
        shr (8|M0)               r19.0<1>:ud   r8.0<1;1,0>:ud    4:w              
        mov (8|M0)               r95.0<1>:f    r20.0<1;1,0>:f                   {Compacted,$1.dst}
        shr (8|M0)               r20.0<1>:ud   r9.0<1;1,0>:ud    4:w               {F@1}
        and (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    252645135:d               {I@2}
        and (8|M0)               r34.0<1>:d    r20.0<1;1,0>:d    252645135:d               {I@2}
        mov (8|M0)               r94.0<1>:f    r21.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r8.0<4>:ub    r34.1<4;1,0>:ub                  {I@1}
        mov (8|M0)               r90.0<1>:f    r22.0<1;1,0>:f                   {Compacted}
        shr (8|M0)               r21.0<1>:ud   r11.0<1;1,0>:ud   4:w               {F@2}
        mov (8|M0)               r10.0<4>:ub   r34.3<4;1,0>:ub                 
        mov (8|M0)               r7.0<4>:ub    r19.1<4;1,0>:ub                 
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r45.0<1>:f    r23.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {I@2}
        and (8|M0)               r10.0<1>:d    r21.0<1;1,0>:d    252645135:d               {F@1}
        mov (8|M0)               r41.0<1>:f    r27.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r16.0<2>:hf   r7.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r27.0<2>:hf   r34.0<4;1,0>:ub                 
        mov (8|M0)               r7.0<4>:ub    r34.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r27.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r18.0<4>:ub   r19.3<4;1,0>:ub                  {$0.src}
        mov (8|M0)               r28.0<2>:hf   r7.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r17.0<4>:ub   r19.2<4;1,0>:ub                 
        mov (8|M0)               r33.0<2>:hf   r18.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r28.1<2>:uw   r11.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r43.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r42.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r31.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r25.0<2>:hf   r19.0<4;1,0>:ub                 
        mov (8|M0)               r26.0<2>:hf   r17.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r25.1<2>:uw   r16.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r26.1<2>:uw   r33.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r44.0<1>:f    r24.0<1;1,0>:f                   {Compacted}
        shr (8|M0)               r5.0<1>:ud    r12.0<1;1,0>:ud   4:w               {$0.dst}
        and (8|M0)               r12.0<1>:d    r3.0<1;1,0>:d     252645135:d              
        shr (8|M0)               r22.0<1>:ud   r13.0<1;1,0>:ud   4:w              
        mov (8|M0)               r13.0<4>:ub   r12.1<4;1,0>:ub                  {I@2}
        shr (8|M0)               r23.0<1>:ud   r14.0<1;1,0>:ud   4:w              
        mov (8|M0)               r14.0<2>:hf   r13.0<4;1,0>:ub                  {A@1}
        mov (8|M0)               r9.0<4>:ub    r12.3<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r10.1<4;1,0>:ub                 
        mov (8|M0)               r29.0<2>:hf   r12.0<4;1,0>:ub                 
        mov (8|M0)               r8.0<4>:ub    r12.2<4;1,0>:ub                 
        mov (8|M0)               r29.1<2>:uw   r14.0<2;1,0>:uw                  {A@1}
        mov (8|M0)               r14.0<4>:ub   r10.3<4;1,0>:ub                 
        mov (8|M0)               r7.0<2>:hf    r9.0<4;1,0>:ub                   {I@5}
        and (8|M0)               r9.0<1>:d     r5.0<1;1,0>:d     252645135:d               {F@1}
        mov (8|M0)               r13.0<4>:ub   r10.2<4;1,0>:ub                 
        mov (8|M0)               r11.0<2>:hf   r3.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r30.0<2>:hf   r8.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r8.0<2>:hf    r14.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r30.1<2>:uw   r7.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r7.0<4>:ub    r9.1<4;1,0>:ub                   {I@3}
        mov (8|M0)               r32.0<2>:hf   r13.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r31.1<2>:uw   r11.0<2;1,0>:uw                 
        mov (8|M0)               r32.1<2>:uw   r8.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r33.0<2>:hf   r9.0<4;1,0>:ub                  
        and (8|M0)               r10.0<1>:d    r22.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r3.0<4>:ub    r9.2<4;1,0>:ub                  
        mov (8|M0)               r12.0<2>:hf   r7.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r11.0<4>:ub   r9.3<4;1,0>:ub                  
        and (8|M0)               r9.0<1>:d     r23.0<1;1,0>:d    252645135:d               {F@2}
        shr (8|M0)               r24.0<1>:ud   r15.0<1;1,0>:ud   4:w              
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 0: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r14:f         null:f            r25:hf            r64.0:hf         {$7}
        mov (8|M0)               r5.0<4>:ub    r10.1<4;1,0>:ub                 
        mov (8|M0)               r33.1<2>:uw   r12.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r13.0<2>:hf   r11.0<4;1,0>:ub                 
        mov (8|M0)               r12.0<4>:ub   r10.3<4;1,0>:ub                 
        mov (8|M0)               r11.0<4>:ub   r9.1<4;1,0>:ub                   {F@1}
        mov (8|M0)               r35.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r34.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r10.2<4;1,0>:ub                 
        mov (8|M0)               r8.0<2>:hf    r5.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r34.1<2>:uw   r13.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r3.0<2>:hf    r12.0<4;1,0>:ub                  {I@4}
        and (8|M0)               r10.0<1>:d    r24.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r13.0<2>:hf   r11.0<4;1,0>:ub                  {A@2}
        mov (8|M0)               r37.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r36.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r5.0<4>:ub    r9.2<4;1,0>:ub                   {F@5}
        mov (8|M0)               r35.1<2>:uw   r8.0<2;1,0>:uw                  
        mov (8|M0)               r37.1<2>:uw   r13.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r36.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.0<4>:ub    r9.3<4;1,0>:ub                  
        mov (8|M0)               r13.0<4>:ub   r10.3<4;1,0>:ub                  {I@6}
        mov (8|M0)               r3.0<4>:ub    r10.1<4;1,0>:ub                 
        mov (8|M0)               r11.0<4>:ub   r10.2<4;1,0>:ub                 
        mov (8|M0)               r38.0<2>:hf   r5.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r7.0<2>:hf    r8.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r12.0<2>:hf   r3.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r5.0<2>:hf    r13.0<4;1,0>:ub                 
        mov (8|M0)               r39.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r40.0<2>:hf   r11.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r38.1<2>:uw   r7.0<2;1,0>:uw                   {F@5}
        mov (8|M0)               r39.1<2>:uw   r12.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r40.1<2>:uw   r5.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:ud                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 0: the high 16 values, accumulated; then sums += product * d * scale - total * dmin * min.
        dpas.8x8 (8|M0)          r14:f         r14:f             r33:hf            r56.0:hf         {$7}
        mov (8|M0)               r22.0<1>:f    r6.0<1;1,0>:ud                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r73.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r46.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r89.0<1;0>:f      acc0.0<1;0>:f     r14.0<1>:f       {Compacted,$7.dst}
        mad (8|M0)               acc3.0<1>:f   r88.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r87.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r85.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r84.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r83.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r47.0<1;0>:f      acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r95.0<1>:f      
        mad (8|M0)               r88.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r94.0<1>:f      
        mad (8|M0)               r87.0<1>:f    r9.0<1;0>:f       acc1.0<1;0>:f     r90.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r86.0<1>:f    r12.0<1;0>:f      acc1.0<1;0>:f     r45.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r85.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r44.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r84.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r43.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r83.0<1>:f    r13.0<1;0>:f      acc1.0<1;0>:f     r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r47.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r41.0<1>:f      
// Skip column tile 1 past n.
(~f0.0) goto (8|M0)                          L12048                  L12048                
L10208:
(W)     addc (1|M0)              r7.0<1>:ud    r91.0<0;1,0>:ud   0x80:ud              {AccWrEn,A@1}
        shr (8|M0)               r3.0<1>:ud    r76.0<1;1,0>:ud   8:w               {$12.dst}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r7.3<2>:ud    r8.0<0;1,0>:ud    r2.0<0;1,0>:ud   {Compacted,I@2}
        shr (8|M0)               r5.0<1>:ud    r75.0<1;1,0>:ud   8:w               {$13.dst}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@2}
        and (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     63:w               {Compacted}
// Block read, column tile 1: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r10      r9      null:0  0x0            0x0240E580           {A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r18.0<1>:ud   r9.0<0;1,0>:ud    0x80:ud              {AccWrEn}
        and (8|M0)               r6.0<1>:d     r5.0<1;1,0>:d     63:w               {Compacted}
(W)     add (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud  r9.1<0;1,0>:ud  
(W)     mov (1|M0)               r20.0<1>:f    r18.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r20.1<1>:ud   r19.0<0;1,0>:ud                  {I@1}
// Block read, column tile 1: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r14      r20     null:0  0x0            0x0240E580           {A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        shr (8|M0)               r3.0<1>:ud    r10.0<1;1,0>:ud   4:w               {$15.dst}
        shr (8|M0)               r5.0<1>:ud    r11.0<1;1,0>:ud   4:w              
        shr (8|M0)               r21.0<1>:ud   r12.0<1;1,0>:ud   4:w              
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     252645135:d               {I@3}
        and (8|M0)               r34.0<1>:d    r5.0<1;1,0>:d     252645135:d               {I@3}
        mov (8|M0)               r25.0<2>:hf   r3.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r9.0<4>:ub    r3.1<4;1,0>:ub                  
        mov (8|M0)               r19.0<4>:ub   r3.2<4;1,0>:ub                  
        mov (8|M0)               r20.0<4>:ub   r3.3<4;1,0>:ub                   {$0.src}
        and (8|M0)               r3.0<1>:d     r21.0<1;1,0>:d    252645135:d               {F@1}
        shr (8|M0)               r8.0<1>:ud    r13.0<1;1,0>:ud   4:w              
        mov (8|M0)               r12.0<4>:ub   r34.3<4;1,0>:ub                  {I@6}
        mov (8|M0)               r5.0<4>:ub    r3.1<4;1,0>:ub                   {I@3}
        mov (8|M0)               r10.0<4>:ub   r34.1<4;1,0>:ub                 
        shr (8|M0)               r22.0<1>:ud   r14.0<1;1,0>:ud   4:w               {$0.dst}
        mov (8|M0)               r13.0<2>:hf   r12.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r14.0<2>:hf   r5.0<4;1,0>:ub                   {A@1}
        and (8|M0)               r12.0<1>:d    r8.0<1;1,0>:d     252645135:d               {F@2}
        shr (8|M0)               r7.0<1>:ud    r15.0<1;1,0>:ud   4:w              
        mov (8|M0)               r18.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r29.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r9.0<4>:ub    r34.2<4;1,0>:ub                  {F@3}
        mov (8|M0)               r29.1<2>:uw   r14.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r10.0<4>:ub   r3.2<4;1,0>:ub                   {F@1}
        mov (8|M0)               r14.0<4>:ub   r12.3<4;1,0>:ub                  {I@5}
        mov (8|M0)               r27.0<2>:hf   r34.0<4;1,0>:ub                 
        shr (8|M0)               r23.0<1>:ud   r16.0<1;1,0>:ud   4:w              
        mov (8|M0)               r33.0<2>:hf   r20.0<4;1,0>:ub                 
        mov (8|M0)               r31.0<2>:hf   r12.0<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r12.2<4;1,0>:ub                 
        mov (8|M0)               r28.0<2>:hf   r9.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r30.0<2>:hf   r10.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r27.1<2>:uw   r11.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r28.1<2>:uw   r13.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r10.0<2>:hf   r14.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r11.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r13.0<4>:ub   r12.1<4;1,0>:ub                 
        and (8|M0)               r3.0<1>:d     r22.0<1;1,0>:d    252645135:d              
        and (8|M0)               r12.0<1>:d    r7.0<1;1,0>:d     252645135:d              
        mov (8|M0)               r26.0<2>:hf   r19.0<4;1,0>:ub                 
        mov (8|M0)               r32.0<2>:hf   r5.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r9.0<2>:hf    r11.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r15.0<2>:hf   r13.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r8.0<4>:ub    r3.1<4;1,0>:ub                   {I@2}
        mov (8|M0)               r26.1<2>:uw   r33.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r32.1<2>:uw   r10.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r11.0<4>:ub   r3.2<4;1,0>:ub                   {F@2}
        mov (8|M0)               r13.0<4>:ub   r3.3<4;1,0>:ub                   {F@1}
        mov (8|M0)               r33.0<2>:hf   r3.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r10.0<4>:ub   r12.1<4;1,0>:ub                 
        and (8|M0)               r3.0<1>:d     r23.0<1;1,0>:d    252645135:d               {F@1}
        mov (8|M0)               r25.1<2>:uw   r18.0<2;1,0>:uw                 
        mov (8|M0)               r30.1<2>:uw   r9.0<2;1,0>:uw                  
        mov (8|M0)               r31.1<2>:uw   r15.0<2;1,0>:uw                 
        mov (8|M0)               r5.0<2>:hf    r13.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r14.0<2>:hf   r10.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r13.0<4>:ub   r3.3<4;1,0>:ub                   {F@3}
        mov (8|M0)               r8.0<4>:ub    r12.2<4;1,0>:ub                  {F@1}
        shr (8|M0)               r24.0<1>:ud   r17.0<1;1,0>:ud   4:w              
        mov (8|M0)               r35.0<2>:hf   r12.0<4;1,0>:ub                 
        mov (8|M0)               r36.0<2>:hf   r8.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r35.1<2>:uw   r14.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r8.0<2>:hf    r13.0<4;1,0>:ub                 
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 1: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r13:f         null:f            r25:hf            r64.0:hf         {$1}
        mov (8|M0)               r34.0<2>:hf   r11.0<4;1,0>:ub                 
        mov (8|M0)               r33.1<2>:uw   r9.0<2;1,0>:uw                  
        mov (8|M0)               r34.1<2>:uw   r5.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.0<4>:ub    r12.3<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r3.1<4;1,0>:ub                  
        mov (8|M0)               r11.0<2>:hf   r9.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r7.0<2>:hf    r5.0<4;1,0>:ub                   {I@1}
        and (8|M0)               r9.0<1>:d     r24.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r37.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r10.0<4>:ub   r3.2<4;1,0>:ub                  
        mov (8|M0)               r36.1<2>:uw   r11.0<2;1,0>:uw                 
        mov (8|M0)               r37.1<2>:uw   r7.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r11.0<4>:ub   r9.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r7.0<4>:ub    r9.3<4;1,0>:ub                  
        mov (8|M0)               r5.0<4>:ub    r9.2<4;1,0>:ub                  
        mov (8|M0)               r38.0<2>:hf   r10.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r12.0<2>:hf   r11.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r10.0<2>:hf   r7.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r39.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r38.1<2>:uw   r8.0<2;1,0>:uw                   {F@4}
        mov (8|M0)               r40.0<2>:hf   r5.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r39.1<2>:uw   r12.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r40.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r3.0<1>:f     r4.0<1;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 1: the high 16 values, accumulated; then sums += product * d * scale - total * dmin * min.
        dpas.8x8 (8|M0)          r13:f         r13:f             r33:hf            r56.0:hf         {$1}
        mov (8|M0)               r23.0<1>:f    r6.0<1;1,0>:ud                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r77.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r48.0<1;0>:f      acc0.0<1;0>:f     r13.0<1>:f       {Compacted,$1.dst}
        mad (8|M0)               acc3.0<1>:f   r49.0<1;0>:f      acc0.0<1;0>:f     r14.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r50.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r51.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r5.0<1>:f     r52.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r53.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r54.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r55.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r95.0<1>:f      
        mad (8|M0)               r49.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r94.0<1>:f      
        mad (8|M0)               r50.0<1>:f    r12.0<1;0>:f      acc1.0<1;0>:f     r90.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r51.0<1>:f    r22.0<1;0>:f      acc1.0<1;0>:f     r45.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r52.0<1>:f    r5.0<1;0>:f       acc1.0<1;0>:f     r44.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r53.0<1>:f    r9.0<1;0>:f       acc1.0<1;0>:f     r43.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r54.0<1>:f    r7.0<1;0>:f       acc1.0<1;0>:f     r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r55.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r41.0<1>:f      
L12048:
        join (8|M0)                          L38432                                
L12064:
(W)     addc (1|M0)              r3.0<1>:ud    r82.0<0;1,0>:ud   0x400:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add (1|M0)               r3.3<2>:ud    r4.0<0;1,0>:ud    r82.1<0;1,0>:ud  {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r3.2<1;1,0>:ud                   {I@1}
(W)     addc (1|M0)              r6.0<1>:ud    r5.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r64      r5      null:0  0x0            0x0240E580           {$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud  r5.1<0;1,0>:ud  
(W)     addc (1|M0)              r9.0<1>:ud    r82.0<0;1,0>:ud   0x500:ud              {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:ud    r7.0<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r68      r8      null:0  0x0            0x0240E580           {A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r9.2<2>:d     r9.0<0;1,0>:d                   
(W)     add (1|M0)               r9.3<2>:ud    r10.0<0;1,0>:ud   r82.1<0;1,0>:ud  {I@2}
(W)     mov (8|M0)               r6.0<1>:f     7.826805e-03:f                              
(W)     mov (2|M0)               r4.0<1>:ud    r9.2<1;1,0>:ud                   {I@1}
        mov (8|M0)               r12.0<1>:f    r6.0<0;1,0>:f                    {Compacted,F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r4.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r56      r4      null:0  0x0            0x0240E580           {$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud  r4.1<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r5.1<1>:ud    r11.0<0;1,0>:ud                  {I@1}
        mov (8|M0)               r13.0<1>:d    r6.1<0;1,0>:d                   
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r60      r5      null:0  0x0            0x0240E580           {A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r14.0<1>:d    r6.2<0;1,0>:d                   
        mov (8|M0)               r15.0<1>:d    r6.3<0;1,0>:d                   
        mov (8|M0)               r16.0<1>:d    r6.4<0;1,0>:d                   
        mov (8|M0)               r17.0<1>:d    r6.5<0;1,0>:d                   
        mov (8|M0)               r18.0<1>:d    r6.6<0;1,0>:d                   
        mov (8|M0)               r19.0<1>:d    r6.7<0;1,0>:d                   
(W)     addc (1|M0)              r7.0<1>:ud    r92.0<0;1,0>:ud   0x180:ud              {AccWrEn}
        mov (8|M0)               r28.0<1>:f    r6.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$15.src}
(W)     mov (1|M0)               r2.6<2>:d     r7.0<0;1,0>:d                    {I@2}
(W)     add (1|M0)               r2.7<2>:ud    r8.0<0;1,0>:ud    r2.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r29.0<1>:d    r6.1<0;1,0>:d                   
        mov (8|M0)               r30.0<1>:d    r6.2<0;1,0>:d                   
        mov (8|M0)               r31.0<1>:d    r6.3<0;1,0>:d                   
        mov (8|M0)               r32.0<1>:d    r6.4<0;1,0>:d                   
        mov (8|M0)               r33.0<1>:d    r6.5<0;1,0>:d                   
        mov (8|M0)               r34.0<1>:d    r6.6<0;1,0>:d                   
        mov (8|M0)               r35.0<1>:d    r6.7<0;1,0>:d                   
(W)     mov (2|M0)               r9.0<1>:ud    r2.6<1;1,0>:ud                   {I@7}
        shr (8|M0)               r3.0<1>:ud    r81.0<1;1,0>:ud   16:w              
        shr (8|M0)               r5.0<1>:ud    r80.0<1;1,0>:ud   16:w               {$1.src}
        sync.nop                             null                             {Compacted,$0.src}
        and (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r6.0<1>:d     r5.0<1;1,0>:d     63:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$15.dst}
// DPAS: the low 16 activations by ones.
        dpas.8x8 (8|M0)          r20:f         null:f            r12:hf            r64.0:hf         {$7}
        sync.nop                             null                             {Compacted,$7.src}
// Block read, column tile 0: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r10      r9      null:0  0x0            0x0240E580           {$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r18.0<1>:ud   r9.0<0;1,0>:ud    0x80:ud              {AccWrEn}
(W)     add (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud  r9.1<0;1,0>:ud  
        sync.allwr                           ($1,$7)                
// DPAS: the high 16 by ones, accumulated: each entry's activation sum, for the minimum.
        dpas.8x8 (8|M0)          r20:f         r20:f             r28:hf            r56.0:hf         {$0}
        mov (8|M0)               r100.0<1>:f   r20.0<1;1,0>:f                   {Compacted,$0.dst}
(W)     mov (1|M0)               r20.1<1>:ud   r19.0<0;1,0>:ud                  {A@1}
(W)     mov (1|M0)               r20.0<1>:f    r18.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r99.0<1>:f    r21.0<1;1,0>:f                   {Compacted}
// Block read, column tile 0: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r14      r20     null:0  0x0            0x0240E580           {A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r98.0<1>:f    r22.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r97.0<1>:f    r23.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r96.0<1>:f    r24.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r95.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r94.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r90.0<1>:f    r27.0<1;1,0>:f                   {Compacted}
        and (8|M0)               r3.0<1>:d     r10.0<1;1,0>:d    252645135:d               {$15.dst}
        and (8|M0)               r18.0<1>:d    r11.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r5.0<4>:ub    r3.1<4;1,0>:ub                   {I@2}
        mov (8|M0)               r29.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r8.0<2>:hf    r5.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r21.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r3.2<4;1,0>:ub                  
        mov (8|M0)               r9.0<2>:hf    r29.0<4;1,0>:ub                  {I@2}
        and (8|M0)               r3.0<1>:d     r12.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r19.0<4>:ub   r18.1<4;1,0>:ub                 
        mov (8|M0)               r21.1<2>:uw   r8.0<2;1,0>:uw                  
        mov (8|M0)               r8.0<4>:ub    r18.3<4;1,0>:ub                 
        mov (8|M0)               r22.0<2>:hf   r7.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r22.1<2>:uw   r9.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r9.0<4>:ub    r3.1<4;1,0>:ub                   {I@5}
        mov (8|M0)               r5.0<4>:ub    r18.2<4;1,0>:ub                 
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r20.0<2>:hf   r19.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r7.0<2>:hf    r8.0<4;1,0>:ub                   {I@4}
        and (8|M0)               r8.0<1>:d     r13.0<1;1,0>:d    252645135:d               {F@1}
        mov (8|M0)               r29.0<2>:hf   r9.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r23.0<2>:hf   r18.0<4;1,0>:ub                 
        mov (8|M0)               r24.0<2>:hf   r5.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r23.1<2>:uw   r20.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r24.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r20.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r8.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r25.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r19.0<4>:ub   r3.2<4;1,0>:ub                  
        mov (8|M0)               r25.1<2>:uw   r29.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r29.0<4>:ub   r8.3<4;1,0>:ub                  
        mov (8|M0)               r5.0<2>:hf    r20.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r18.0<2>:hf   r7.0<4;1,0>:ub                   {I@4}
        and (8|M0)               r3.0<1>:d     r14.0<1;1,0>:d    252645135:d               {$1.dst}
        mov (8|M0)               r9.0<4>:ub    r8.2<4;1,0>:ub                  
        mov (8|M0)               r26.0<2>:hf   r19.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r19.0<2>:hf   r29.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r27.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r26.1<2>:uw   r5.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r27.1<2>:uw   r18.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r5.0<4>:ub    r3.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r18.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r28.0<2>:hf   r9.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r28.1<2>:uw   r19.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r30.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r3.2<4;1,0>:ub                  
        and (8|M0)               r8.0<1>:d     r15.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r20.0<2>:hf   r5.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r9.0<2>:hf    r18.0<4;1,0>:ub                  {I@4}
        and (8|M0)               r3.0<1>:d     r16.0<1;1,0>:d    252645135:d               {F@3}
        sync.nop                             null                             {Compacted,I@4}
// DPAS, column tile 0: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r38:f         null:f            r21:hf            r64.0:hf         {$7}
        mov (8|M0)               r31.0<2>:hf   r7.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r19.0<4>:ub   r8.1<4;1,0>:ub                   {I@2}
        mov (8|M0)               r30.1<2>:uw   r20.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r31.1<2>:uw   r9.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r20.0<4>:ub   r8.3<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r3.1<4;1,0>:ub                   {I@5}
        mov (8|M0)               r32.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r5.0<4>:ub    r8.2<4;1,0>:ub                  
        mov (8|M0)               r29.0<2>:hf   r19.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r7.0<2>:hf    r20.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r18.0<2>:hf   r9.0<4;1,0>:ub                   {I@2}
        and (8|M0)               r8.0<1>:d     r17.0<1;1,0>:d    252645135:d               {F@4}
        mov (8|M0)               r34.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r33.0<2>:hf   r5.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r19.0<4>:ub   r3.2<4;1,0>:ub                   {F@5}
        mov (8|M0)               r32.1<2>:uw   r29.0<2;1,0>:uw                 
        mov (8|M0)               r34.1<2>:uw   r18.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r33.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r29.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r18.0<4>:ub   r8.3<4;1,0>:ub                   {I@6}
        mov (8|M0)               r7.0<4>:ub    r8.1<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r8.2<4;1,0>:ub                  
        mov (8|M0)               r35.0<2>:hf   r19.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r5.0<2>:hf    r29.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r20.0<2>:hf   r7.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r19.0<2>:hf   r18.0<4;1,0>:ub                 
        mov (8|M0)               r36.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r37.0<2>:hf   r9.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r35.1<2>:uw   r5.0<2;1,0>:uw                   {F@5}
        mov (8|M0)               r36.1<2>:uw   r20.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r37.1<2>:uw   r19.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r3.0<1>:f     r4.0<1;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 0: the high 16 values, accumulated; then sums += product * d * scale - total * dmin * min.
        dpas.8x8 (8|M0)          r38:f         r38:f             r30:hf            r56.0:hf         {$7}
        mov (8|M0)               r14.0<1>:f    r6.0<1;1,0>:ud                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r73.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r46.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r89.0<1;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted,$7.dst}
        mad (8|M0)               acc3.0<1>:f   r88.0<1;0>:f      acc0.0<1;0>:f     r39.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r87.0<1;0>:f      acc0.0<1;0>:f     r40.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r41.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r85.0<1;0>:f      acc0.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r84.0<1;0>:f      acc0.0<1;0>:f     r43.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r83.0<1;0>:f      acc0.0<1;0>:f     r44.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r47.0<1;0>:f      acc0.0<1;0>:f     r45.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r100.0<1>:f     
        mad (8|M0)               r88.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r99.0<1>:f      
        mad (8|M0)               r87.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r98.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r86.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r97.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r85.0<1>:f    r9.0<1;0>:f       acc1.0<1;0>:f     r96.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r84.0<1>:f    r8.0<1;0>:f       acc1.0<1;0>:f     r95.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r83.0<1>:f    r12.0<1;0>:f      acc1.0<1;0>:f     r94.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r47.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r90.0<1>:f      
// Skip column tile 1 past n.
(~f0.0) goto (8|M0)                          L16248                  L16248                
L14528:
(W)     addc (1|M0)              r7.0<1>:ud    r91.0<0;1,0>:ud   0x180:ud              {AccWrEn,A@1}
        shr (8|M0)               r3.0<1>:ud    r76.0<1;1,0>:ud   16:w               {$12.dst}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r7.3<2>:ud    r8.0<0;1,0>:ud    r2.0<0;1,0>:ud   {Compacted,I@2}
        shr (8|M0)               r5.0<1>:ud    r75.0<1;1,0>:ud   16:w               {$13.dst}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@2}
        and (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     63:w               {Compacted}
// Block read, column tile 1: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r10      r9      null:0  0x0            0x0240E580           {A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r18.0<1>:ud   r9.0<0;1,0>:ud    0x80:ud              {AccWrEn}
        and (8|M0)               r6.0<1>:d     r5.0<1;1,0>:d     63:w               {Compacted}
(W)     add (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud  r9.1<0;1,0>:ud  
(W)     mov (1|M0)               r20.0<1>:f    r18.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r20.1<1>:ud   r19.0<0;1,0>:ud                  {I@1}
// Block read, column tile 1: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r14      r20     null:0  0x0            0x0240E580           {A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        and (8|M0)               r3.0<1>:d     r10.0<1;1,0>:d    252645135:d               {$15.dst}
        and (8|M0)               r18.0<1>:d    r11.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r5.0<4>:ub    r3.1<4;1,0>:ub                   {I@2}
        mov (8|M0)               r29.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r8.0<2>:hf    r5.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r21.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r3.2<4;1,0>:ub                  
        mov (8|M0)               r9.0<2>:hf    r29.0<4;1,0>:ub                  {I@2}
        and (8|M0)               r3.0<1>:d     r12.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r19.0<4>:ub   r18.1<4;1,0>:ub                 
        mov (8|M0)               r21.1<2>:uw   r8.0<2;1,0>:uw                  
        mov (8|M0)               r8.0<4>:ub    r18.3<4;1,0>:ub                 
        mov (8|M0)               r22.0<2>:hf   r7.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r22.1<2>:uw   r9.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r9.0<4>:ub    r3.1<4;1,0>:ub                   {I@5}
        mov (8|M0)               r5.0<4>:ub    r18.2<4;1,0>:ub                 
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M0)               r20.0<2>:hf   r19.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r7.0<2>:hf    r8.0<4;1,0>:ub                   {I@4}
        and (8|M0)               r8.0<1>:d     r13.0<1;1,0>:d    252645135:d               {F@1}
        mov (8|M0)               r29.0<2>:hf   r9.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r23.0<2>:hf   r18.0<4;1,0>:ub                 
        mov (8|M0)               r24.0<2>:hf   r5.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r23.1<2>:uw   r20.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r24.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r20.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r8.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r25.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r19.0<4>:ub   r3.2<4;1,0>:ub                  
        mov (8|M0)               r25.1<2>:uw   r29.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r29.0<4>:ub   r8.3<4;1,0>:ub                  
        mov (8|M0)               r5.0<2>:hf    r20.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r18.0<2>:hf   r7.0<4;1,0>:ub                   {I@4}
        and (8|M0)               r3.0<1>:d     r14.0<1;1,0>:d    252645135:d               {$0.dst}
        mov (8|M0)               r9.0<4>:ub    r8.2<4;1,0>:ub                  
        mov (8|M0)               r26.0<2>:hf   r19.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r19.0<2>:hf   r29.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r27.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r26.1<2>:uw   r5.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r27.1<2>:uw   r18.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r5.0<4>:ub    r3.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r18.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r28.0<2>:hf   r9.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r28.1<2>:uw   r19.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r30.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r3.2<4;1,0>:ub                  
        and (8|M0)               r8.0<1>:d     r15.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r20.0<2>:hf   r5.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r9.0<2>:hf    r18.0<4;1,0>:ub                  {I@4}
        and (8|M0)               r3.0<1>:d     r16.0<1;1,0>:d    252645135:d               {F@3}
        sync.nop                             null                             {Compacted,I@4}
// DPAS, column tile 1: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r38:f         null:f            r21:hf            r64.0:hf         {$1}
        mov (8|M0)               r31.0<2>:hf   r7.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r19.0<4>:ub   r8.1<4;1,0>:ub                   {I@2}
        mov (8|M0)               r30.1<2>:uw   r20.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r31.1<2>:uw   r9.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r20.0<4>:ub   r8.3<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r3.1<4;1,0>:ub                   {I@5}
        mov (8|M0)               r32.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r5.0<4>:ub    r8.2<4;1,0>:ub                  
        mov (8|M0)               r29.0<2>:hf   r19.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r7.0<2>:hf    r20.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r18.0<2>:hf   r9.0<4;1,0>:ub                   {I@2}
        and (8|M0)               r8.0<1>:d     r17.0<1;1,0>:d    252645135:d               {F@4}
        mov (8|M0)               r34.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r33.0<2>:hf   r5.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r19.0<4>:ub   r3.2<4;1,0>:ub                   {F@5}
        mov (8|M0)               r32.1<2>:uw   r29.0<2;1,0>:uw                 
        mov (8|M0)               r34.1<2>:uw   r18.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r33.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r29.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r18.0<4>:ub   r8.3<4;1,0>:ub                   {I@6}
        mov (8|M0)               r7.0<4>:ub    r8.1<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r8.2<4;1,0>:ub                  
        mov (8|M0)               r35.0<2>:hf   r19.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r5.0<2>:hf    r29.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r20.0<2>:hf   r7.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r19.0<2>:hf   r18.0<4;1,0>:ub                 
        mov (8|M0)               r36.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r37.0<2>:hf   r9.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r35.1<2>:uw   r5.0<2;1,0>:uw                   {F@5}
        mov (8|M0)               r36.1<2>:uw   r20.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r37.1<2>:uw   r19.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r3.0<1>:f     r4.0<1;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 1: the high 16 values, accumulated; then sums += product * d * scale - total * dmin * min.
        dpas.8x8 (8|M0)          r38:f         r38:f             r30:hf            r56.0:hf         {$1}
        mov (8|M0)               r15.0<1>:f    r6.0<1;1,0>:ud                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r77.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r48.0<1;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted,$1.dst}
        mad (8|M0)               acc3.0<1>:f   r49.0<1;0>:f      acc0.0<1;0>:f     r39.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r50.0<1;0>:f      acc0.0<1;0>:f     r40.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r51.0<1;0>:f      acc0.0<1;0>:f     r41.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r52.0<1;0>:f      acc0.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r53.0<1;0>:f      acc0.0<1;0>:f     r43.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r54.0<1;0>:f      acc0.0<1;0>:f     r44.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r55.0<1;0>:f      acc0.0<1;0>:f     r45.0<1>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r100.0<1>:f     
        mad (8|M0)               r49.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r99.0<1>:f      
        mad (8|M0)               r50.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r98.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r51.0<1>:f    r12.0<1;0>:f      acc1.0<1;0>:f     r97.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r52.0<1>:f    r9.0<1;0>:f       acc1.0<1;0>:f     r96.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r53.0<1>:f    r8.0<1;0>:f       acc1.0<1;0>:f     r95.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r54.0<1>:f    r13.0<1;0>:f      acc1.0<1;0>:f     r94.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r55.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r90.0<1>:f      
L16248:
        join (8|M0)                          L38432                                
L16264:
(W)     addc (1|M0)              r3.0<1>:ud    r82.0<0;1,0>:ud   0x600:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add (1|M0)               r3.3<2>:ud    r4.0<0;1,0>:ud    r82.1<0;1,0>:ud  {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r3.2<1;1,0>:ud                   {I@1}
(W)     addc (1|M0)              r6.0<1>:ud    r5.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r64      r5      null:0  0x0            0x0240E580           {$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud  r5.1<0;1,0>:ud  
(W)     mov (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r8.1<1>:ud    r7.0<0;1,0>:ud                   {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r82.0<0;1,0>:ud   0x700:ud              {AccWrEn}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r68      r8      null:0  0x0            0x0240E580           {A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r9.2<2>:d     r9.0<0;1,0>:d                    {I@2}
(W)     add (1|M0)               r9.3<2>:ud    r10.0<0;1,0>:ud   r82.1<0;1,0>:ud  {I@2}
(W)     mov (8|M0)               r6.0<1>:f     7.826805e-03:f                              
(W)     mov (2|M0)               r4.0<1>:ud    r9.2<1;1,0>:ud                   {I@1}
(W)     mov (2|M0)               r7.0<1>:ud    r2.6<1;1,0>:ud                  
(W)     addc (1|M0)              r3.0<1>:ud    r4.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@2}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r56      r4      null:0  0x0            0x0240E580           {$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud  r4.1<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r5.1<1>:ud    r11.0<0;1,0>:ud                  {I@1}
        mov (8|M0)               r12.0<1>:f    r6.0<0;1,0>:f                    {Compacted,F@2}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r60      r5      null:0  0x0            0x0240E580           {A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r13.0<1>:d    r6.1<0;1,0>:d                   
        mov (8|M0)               r14.0<1>:d    r6.2<0;1,0>:d                   
        mov (8|M0)               r15.0<1>:d    r6.3<0;1,0>:d                   
        mov (8|M0)               r16.0<1>:d    r6.4<0;1,0>:d                   
        mov (8|M0)               r17.0<1>:d    r6.5<0;1,0>:d                   
        mov (8|M0)               r18.0<1>:d    r6.6<0;1,0>:d                   
        mov (8|M0)               r19.0<1>:d    r6.7<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$15.src}
// Block read, column tile 0: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r8       r7      null:0  0x0            0x0240E580           {$8} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r28.0<1>:f    r6.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r29.0<1>:d    r6.1<0;1,0>:d                   
        mov (8|M0)               r30.0<1>:d    r6.2<0;1,0>:d                   
        mov (8|M0)               r31.0<1>:d    r6.3<0;1,0>:d                   
        mov (8|M0)               r32.0<1>:d    r6.4<0;1,0>:d                   
        mov (8|M0)               r33.0<1>:d    r6.5<0;1,0>:d                   
        mov (8|M0)               r34.0<1>:d    r6.6<0;1,0>:d                   
        mov (8|M0)               r35.0<1>:d    r6.7<0;1,0>:d                   
        shr (8|M0)               r3.0<1>:ud    r81.0<1;1,0>:ud   24:w              
        shr (8|M0)               r5.0<1>:ud    r80.0<1;1,0>:ud   24:w               {$1.src}
        sync.nop                             null                             {Compacted,$0.src}
        and (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r6.0<1>:d     r5.0<1;1,0>:d     63:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$15.dst}
// DPAS: the low 16 activations by ones.
        dpas.8x8 (8|M0)          r20:f         null:f            r12:hf            r64.0:hf         {$7}
(W)     addc (1|M0)              r16.0<1>:ud   r7.0<0;1,0>:ud    0x80:ud              {AccWrEn,$7.src}
(W)     add (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud  r7.1<0;1,0>:ud  
(W)     mov (1|M0)               r18.0<1>:f    r16.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r18.1<1>:ud   r17.0<0;1,0>:ud                  {I@1}
// Block read, column tile 0: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r12      r18     null:0  0x0            0x0240E580           {A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.allwr                           ($1,$7)                
// DPAS: the high 16 by ones, accumulated: each entry's activation sum, for the minimum.
        dpas.8x8 (8|M0)          r20:f         r20:f             r28:hf            r56.0:hf         {$0}
        shr (8|M0)               r3.0<1>:ud    r10.0<1;1,0>:ud   4:w               {$8.dst}
        shr (8|M0)               r19.0<1>:ud   r8.0<1;1,0>:ud    4:w              
        mov (8|M0)               r95.0<1>:f    r20.0<1;1,0>:f                   {Compacted,$0.dst}
        shr (8|M0)               r20.0<1>:ud   r9.0<1;1,0>:ud    4:w               {F@1}
        and (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    252645135:d               {I@2}
        and (8|M0)               r34.0<1>:d    r20.0<1;1,0>:d    252645135:d               {I@2}
        mov (8|M0)               r94.0<1>:f    r21.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r8.0<4>:ub    r34.1<4;1,0>:ub                  {I@1}
        mov (8|M0)               r90.0<1>:f    r22.0<1;1,0>:f                   {Compacted}
        shr (8|M0)               r21.0<1>:ud   r11.0<1;1,0>:ud   4:w               {F@2}
        mov (8|M0)               r10.0<4>:ub   r34.3<4;1,0>:ub                 
        mov (8|M0)               r7.0<4>:ub    r19.1<4;1,0>:ub                 
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r45.0<1>:f    r23.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {I@2}
        and (8|M0)               r10.0<1>:d    r21.0<1;1,0>:d    252645135:d               {F@1}
        mov (8|M0)               r41.0<1>:f    r27.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r16.0<2>:hf   r7.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r27.0<2>:hf   r34.0<4;1,0>:ub                 
        mov (8|M0)               r7.0<4>:ub    r34.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r27.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r18.0<4>:ub   r19.3<4;1,0>:ub                  {$15.src}
        mov (8|M0)               r28.0<2>:hf   r7.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r17.0<4>:ub   r19.2<4;1,0>:ub                 
        mov (8|M0)               r33.0<2>:hf   r18.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r28.1<2>:uw   r11.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r43.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r42.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r31.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r25.0<2>:hf   r19.0<4;1,0>:ub                 
        mov (8|M0)               r26.0<2>:hf   r17.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r25.1<2>:uw   r16.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r26.1<2>:uw   r33.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r44.0<1>:f    r24.0<1;1,0>:f                   {Compacted}
        shr (8|M0)               r5.0<1>:ud    r12.0<1;1,0>:ud   4:w               {$15.dst}
        and (8|M0)               r12.0<1>:d    r3.0<1;1,0>:d     252645135:d              
        shr (8|M0)               r22.0<1>:ud   r13.0<1;1,0>:ud   4:w              
        mov (8|M0)               r13.0<4>:ub   r12.1<4;1,0>:ub                  {I@2}
        shr (8|M0)               r23.0<1>:ud   r14.0<1;1,0>:ud   4:w              
        mov (8|M0)               r14.0<2>:hf   r13.0<4;1,0>:ub                  {A@1}
        mov (8|M0)               r9.0<4>:ub    r12.3<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r10.1<4;1,0>:ub                 
        mov (8|M0)               r29.0<2>:hf   r12.0<4;1,0>:ub                 
        mov (8|M0)               r8.0<4>:ub    r12.2<4;1,0>:ub                 
        mov (8|M0)               r29.1<2>:uw   r14.0<2;1,0>:uw                  {A@1}
        mov (8|M0)               r14.0<4>:ub   r10.3<4;1,0>:ub                 
        mov (8|M0)               r7.0<2>:hf    r9.0<4;1,0>:ub                   {I@5}
        and (8|M0)               r9.0<1>:d     r5.0<1;1,0>:d     252645135:d               {F@1}
        mov (8|M0)               r13.0<4>:ub   r10.2<4;1,0>:ub                 
        mov (8|M0)               r11.0<2>:hf   r3.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r30.0<2>:hf   r8.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r8.0<2>:hf    r14.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r30.1<2>:uw   r7.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r7.0<4>:ub    r9.1<4;1,0>:ub                   {I@3}
        mov (8|M0)               r32.0<2>:hf   r13.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r31.1<2>:uw   r11.0<2;1,0>:uw                 
        mov (8|M0)               r32.1<2>:uw   r8.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r33.0<2>:hf   r9.0<4;1,0>:ub                  
        and (8|M0)               r10.0<1>:d    r22.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r3.0<4>:ub    r9.2<4;1,0>:ub                  
        mov (8|M0)               r12.0<2>:hf   r7.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r11.0<4>:ub   r9.3<4;1,0>:ub                  
        and (8|M0)               r9.0<1>:d     r23.0<1;1,0>:d    252645135:d               {F@2}
        shr (8|M0)               r24.0<1>:ud   r15.0<1;1,0>:ud   4:w              
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 0: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r14:f         null:f            r25:hf            r64.0:hf         {$1}
        mov (8|M0)               r5.0<4>:ub    r10.1<4;1,0>:ub                 
        mov (8|M0)               r33.1<2>:uw   r12.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r13.0<2>:hf   r11.0<4;1,0>:ub                 
        mov (8|M0)               r12.0<4>:ub   r10.3<4;1,0>:ub                 
        mov (8|M0)               r11.0<4>:ub   r9.1<4;1,0>:ub                   {F@1}
        mov (8|M0)               r35.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r34.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r10.2<4;1,0>:ub                 
        mov (8|M0)               r8.0<2>:hf    r5.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r34.1<2>:uw   r13.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r3.0<2>:hf    r12.0<4;1,0>:ub                  {I@4}
        and (8|M0)               r10.0<1>:d    r24.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r13.0<2>:hf   r11.0<4;1,0>:ub                  {A@2}
        mov (8|M0)               r37.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r36.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r5.0<4>:ub    r9.2<4;1,0>:ub                   {F@5}
        mov (8|M0)               r35.1<2>:uw   r8.0<2;1,0>:uw                  
        mov (8|M0)               r37.1<2>:uw   r13.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r36.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.0<4>:ub    r9.3<4;1,0>:ub                  
        mov (8|M0)               r13.0<4>:ub   r10.3<4;1,0>:ub                  {I@6}
        mov (8|M0)               r3.0<4>:ub    r10.1<4;1,0>:ub                 
        mov (8|M0)               r11.0<4>:ub   r10.2<4;1,0>:ub                 
        mov (8|M0)               r38.0<2>:hf   r5.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r7.0<2>:hf    r8.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r12.0<2>:hf   r3.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r5.0<2>:hf    r13.0<4;1,0>:ub                 
        mov (8|M0)               r39.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r40.0<2>:hf   r11.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r38.1<2>:uw   r7.0<2;1,0>:uw                   {F@5}
        mov (8|M0)               r39.1<2>:uw   r12.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r40.1<2>:uw   r5.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:ud                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 0: the high 16 values, accumulated; then sums += product * d * scale - total * dmin * min.
        dpas.8x8 (8|M0)          r14:f         r14:f             r33:hf            r56.0:hf         {$1}
        mov (8|M0)               r22.0<1>:f    r6.0<1;1,0>:ud                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r73.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r46.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r89.0<1;0>:f      acc0.0<1;0>:f     r14.0<1>:f       {Compacted,$1.dst}
        mad (8|M0)               acc3.0<1>:f   r88.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r87.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r85.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r84.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r83.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r47.0<1;0>:f      acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r95.0<1>:f      
        mad (8|M0)               r88.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r94.0<1>:f      
        mad (8|M0)               r87.0<1>:f    r9.0<1;0>:f       acc1.0<1;0>:f     r90.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r86.0<1>:f    r12.0<1;0>:f      acc1.0<1;0>:f     r45.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r85.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r44.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r84.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r43.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r83.0<1>:f    r13.0<1;0>:f      acc1.0<1;0>:f     r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r47.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r41.0<1>:f      
// Skip column tile 1 past n.
(~f0.0) goto (8|M0)                          L20632                  L20632                
L18792:
(W)     addc (1|M0)              r7.0<1>:ud    r91.0<0;1,0>:ud   0x180:ud              {AccWrEn,A@1}
        shr (8|M0)               r3.0<1>:ud    r76.0<1;1,0>:ud   24:w               {$12.dst}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r7.3<2>:ud    r8.0<0;1,0>:ud    r2.0<0;1,0>:ud   {Compacted,I@2}
        shr (8|M0)               r5.0<1>:ud    r75.0<1;1,0>:ud   24:w               {$13.dst}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@2}
        and (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     63:w               {Compacted}
// Block read, column tile 1: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r10      r9      null:0  0x0            0x0240E580           {A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r18.0<1>:ud   r9.0<0;1,0>:ud    0x80:ud              {AccWrEn}
        and (8|M0)               r6.0<1>:d     r5.0<1;1,0>:d     63:w               {Compacted}
(W)     add (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud  r9.1<0;1,0>:ud  
(W)     mov (1|M0)               r20.0<1>:f    r18.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r20.1<1>:ud   r19.0<0;1,0>:ud                  {I@1}
// Block read, column tile 1: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r14      r20     null:0  0x0            0x0240E580           {A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        shr (8|M0)               r3.0<1>:ud    r10.0<1;1,0>:ud   4:w               {$7.dst}
        shr (8|M0)               r5.0<1>:ud    r11.0<1;1,0>:ud   4:w              
        shr (8|M0)               r21.0<1>:ud   r12.0<1;1,0>:ud   4:w              
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     252645135:d               {I@3}
        and (8|M0)               r34.0<1>:d    r5.0<1;1,0>:d     252645135:d               {I@3}
        mov (8|M0)               r25.0<2>:hf   r3.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r9.0<4>:ub    r3.1<4;1,0>:ub                  
        mov (8|M0)               r19.0<4>:ub   r3.2<4;1,0>:ub                  
        mov (8|M0)               r20.0<4>:ub   r3.3<4;1,0>:ub                   {$15.src}
        and (8|M0)               r3.0<1>:d     r21.0<1;1,0>:d    252645135:d               {F@1}
        shr (8|M0)               r8.0<1>:ud    r13.0<1;1,0>:ud   4:w              
        mov (8|M0)               r12.0<4>:ub   r34.3<4;1,0>:ub                  {I@6}
        mov (8|M0)               r5.0<4>:ub    r3.1<4;1,0>:ub                   {I@3}
        mov (8|M0)               r10.0<4>:ub   r34.1<4;1,0>:ub                 
        shr (8|M0)               r22.0<1>:ud   r14.0<1;1,0>:ud   4:w               {$15.dst}
        mov (8|M0)               r13.0<2>:hf   r12.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r14.0<2>:hf   r5.0<4;1,0>:ub                   {A@1}
        and (8|M0)               r12.0<1>:d    r8.0<1;1,0>:d     252645135:d               {F@2}
        shr (8|M0)               r7.0<1>:ud    r15.0<1;1,0>:ud   4:w              
        mov (8|M0)               r18.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r29.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r9.0<4>:ub    r34.2<4;1,0>:ub                  {F@3}
        mov (8|M0)               r29.1<2>:uw   r14.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r10.0<4>:ub   r3.2<4;1,0>:ub                   {F@1}
        mov (8|M0)               r14.0<4>:ub   r12.3<4;1,0>:ub                  {I@5}
        mov (8|M0)               r27.0<2>:hf   r34.0<4;1,0>:ub                 
        shr (8|M0)               r23.0<1>:ud   r16.0<1;1,0>:ud   4:w              
        mov (8|M0)               r33.0<2>:hf   r20.0<4;1,0>:ub                 
        mov (8|M0)               r31.0<2>:hf   r12.0<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r12.2<4;1,0>:ub                 
        mov (8|M0)               r28.0<2>:hf   r9.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r30.0<2>:hf   r10.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r27.1<2>:uw   r11.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r28.1<2>:uw   r13.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r10.0<2>:hf   r14.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r11.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r13.0<4>:ub   r12.1<4;1,0>:ub                 
        and (8|M0)               r3.0<1>:d     r22.0<1;1,0>:d    252645135:d              
        and (8|M0)               r12.0<1>:d    r7.0<1;1,0>:d     252645135:d              
        mov (8|M0)               r26.0<2>:hf   r19.0<4;1,0>:ub                 
        mov (8|M0)               r32.0<2>:hf   r5.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r9.0<2>:hf    r11.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r15.0<2>:hf   r13.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r8.0<4>:ub    r3.1<4;1,0>:ub                   {I@2}
        mov (8|M0)               r26.1<2>:uw   r33.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r32.1<2>:uw   r10.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r11.0<4>:ub   r3.2<4;1,0>:ub                   {F@2}
        mov (8|M0)               r13.0<4>:ub   r3.3<4;1,0>:ub                   {F@1}
        mov (8|M0)               r33.0<2>:hf   r3.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r10.0<4>:ub   r12.1<4;1,0>:ub                 
        and (8|M0)               r3.0<1>:d     r23.0<1;1,0>:d    252645135:d               {F@1}
        mov (8|M0)               r25.1<2>:uw   r18.0<2;1,0>:uw                 
        mov (8|M0)               r30.1<2>:uw   r9.0<2;1,0>:uw                  
        mov (8|M0)               r31.1<2>:uw   r15.0<2;1,0>:uw                 
        mov (8|M0)               r5.0<2>:hf    r13.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r14.0<2>:hf   r10.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r13.0<4>:ub   r3.3<4;1,0>:ub                   {F@3}
        mov (8|M0)               r8.0<4>:ub    r12.2<4;1,0>:ub                  {F@1}
        shr (8|M0)               r24.0<1>:ud   r17.0<1;1,0>:ud   4:w              
        mov (8|M0)               r35.0<2>:hf   r12.0<4;1,0>:ub                 
        mov (8|M0)               r36.0<2>:hf   r8.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r35.1<2>:uw   r14.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r8.0<2>:hf    r13.0<4;1,0>:ub                 
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 1: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r13:f         null:f            r25:hf            r64.0:hf         {$0}
        mov (8|M0)               r34.0<2>:hf   r11.0<4;1,0>:ub                 
        mov (8|M0)               r33.1<2>:uw   r9.0<2;1,0>:uw                  
        mov (8|M0)               r34.1<2>:uw   r5.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.0<4>:ub    r12.3<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r3.1<4;1,0>:ub                  
        mov (8|M0)               r11.0<2>:hf   r9.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r7.0<2>:hf    r5.0<4;1,0>:ub                   {I@1}
        and (8|M0)               r9.0<1>:d     r24.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r37.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r10.0<4>:ub   r3.2<4;1,0>:ub                  
        mov (8|M0)               r36.1<2>:uw   r11.0<2;1,0>:uw                 
        mov (8|M0)               r37.1<2>:uw   r7.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r11.0<4>:ub   r9.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r7.0<4>:ub    r9.3<4;1,0>:ub                  
        mov (8|M0)               r5.0<4>:ub    r9.2<4;1,0>:ub                  
        mov (8|M0)               r38.0<2>:hf   r10.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r12.0<2>:hf   r11.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r10.0<2>:hf   r7.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r39.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r38.1<2>:uw   r8.0<2;1,0>:uw                   {F@4}
        mov (8|M0)               r40.0<2>:hf   r5.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r39.1<2>:uw   r12.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r40.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r3.0<1>:f     r4.0<1;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 1: the high 16 values, accumulated; then sums += product * d * scale - total * dmin * min.
        dpas.8x8 (8|M0)          r13:f         r13:f             r33:hf            r56.0:hf         {$0}
        mov (8|M0)               r23.0<1>:f    r6.0<1;1,0>:ud                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r77.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r48.0<1;0>:f      acc0.0<1;0>:f     r13.0<1>:f       {Compacted,$0.dst}
        mad (8|M0)               acc3.0<1>:f   r49.0<1;0>:f      acc0.0<1;0>:f     r14.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r50.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r51.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r5.0<1>:f     r52.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r53.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r54.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r55.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r95.0<1>:f      
        mad (8|M0)               r49.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r94.0<1>:f      
        mad (8|M0)               r50.0<1>:f    r12.0<1;0>:f      acc1.0<1;0>:f     r90.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r51.0<1>:f    r22.0<1;0>:f      acc1.0<1;0>:f     r45.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r52.0<1>:f    r5.0<1;0>:f       acc1.0<1;0>:f     r44.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r53.0<1>:f    r9.0<1;0>:f       acc1.0<1;0>:f     r43.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r54.0<1>:f    r7.0<1;0>:f       acc1.0<1;0>:f     r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r55.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r41.0<1>:f      
L20632:
        join (8|M0)                          L38432                                
L20648:
(W)     addc (1|M0)              r3.0<1>:ud    r82.0<0;1,0>:ud   0x800:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add (1|M0)               r3.3<2>:ud    r4.0<0;1,0>:ud    r82.1<0;1,0>:ud  {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r3.2<1;1,0>:ud                   {I@1}
(W)     addc (1|M0)              r6.0<1>:ud    r5.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r64      r5      null:0  0x0            0x0240E580           {$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud  r5.1<0;1,0>:ud  
(W)     addc (1|M0)              r9.0<1>:ud    r82.0<0;1,0>:ud   0x900:ud              {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:ud    r7.0<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r68      r8      null:0  0x0            0x0240E580           {A@1,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r9.2<2>:d     r9.0<0;1,0>:d                   
(W)     add (1|M0)               r9.3<2>:ud    r10.0<0;1,0>:ud   r82.1<0;1,0>:ud  {I@2}
(W)     mov (8|M0)               r6.0<1>:f     7.826805e-03:f                              
(W)     mov (2|M0)               r4.0<1>:ud    r9.2<1;1,0>:ud                   {I@1}
        mov (8|M0)               r12.0<1>:f    r6.0<0;1,0>:f                    {Compacted,F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r4.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r56      r4      null:0  0x0            0x0240E580           {$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud  r4.1<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r5.1<1>:ud    r11.0<0;1,0>:ud                  {I@1}
        mov (8|M0)               r13.0<1>:d    r6.1<0;1,0>:d                   
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r60      r5      null:0  0x0            0x0240E580           {A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r14.0<1>:d    r6.2<0;1,0>:d                   
        mov (8|M0)               r15.0<1>:d    r6.3<0;1,0>:d                   
        mov (8|M0)               r16.0<1>:d    r6.4<0;1,0>:d                   
        mov (8|M0)               r17.0<1>:d    r6.5<0;1,0>:d                   
        mov (8|M0)               r18.0<1>:d    r6.6<0;1,0>:d                   
        mov (8|M0)               r19.0<1>:d    r6.7<0;1,0>:d                   
(W)     addc (1|M0)              r8.0<1>:ud    r92.0<0;1,0>:ud   0x280:ud              {AccWrEn,$7.src}
        mov (8|M0)               r28.0<1>:f    r6.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r29.0<1>:d    r6.1<0;1,0>:d                   
        mov (8|M0)               r30.0<1>:d    r6.2<0;1,0>:d                   
        mov (8|M0)               r31.0<1>:d    r6.3<0;1,0>:d                   
        mov (8|M0)               r32.0<1>:d    r6.4<0;1,0>:d                   
        mov (8|M0)               r33.0<1>:d    r6.5<0;1,0>:d                   
        mov (8|M0)               r34.0<1>:d    r6.6<0;1,0>:d                   
        mov (8|M0)               r35.0<1>:d    r6.7<0;1,0>:d                   
(W)     mov (1|M0)               r2.6<2>:d     r8.0<0;1,0>:d                    {I@7}
(W)     add (1|M0)               r2.7<2>:ud    r9.0<0;1,0>:ud    r2.1<0;1,0>:ud   {I@7}
        shr (8|M0)               r3.0<1>:ud    r81.0<1;1,0>:ud   2:w              
(W)     mov (2|M0)               r10.0<1>:ud   r2.6<1;1,0>:ud                   {I@2}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     48:w               {Compacted,I@2}
        shr (8|M0)               r6.0<1>:ud    r80.0<1;1,0>:ud   2:w               {F@1}
        sync.nop                             null                             {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,$15.src}
        bfn.0xF8 (8|M0)          r4.0<1>:ud    r79.0<1;0>:ud     r82.2<0;0>:ud     r3.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r79.0<1;1,0>:ud   4:w              
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted,I@3}
        bfn.0xF8 (8|M0)          r7.0<1>:ud    acc0.0<1;0>:ud    r82.2<0;0>:ud     r6.0<1>:ud       {I@1} // s0&s1|s2
        sync.nop                             null                             {Compacted,$7.dst}
// DPAS: the low 16 activations by ones.
        dpas.8x8 (8|M0)          r20:f         null:f            r12:hf            r64.0:hf         {$1}
        sync.nop                             null                             {Compacted,$1.src}
// Block read, column tile 0: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r11      r10     null:0  0x0            0x0240E580           {$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r19.0<1>:ud   r10.0<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     add (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud  r10.1<0;1,0>:ud 
        sync.allwr                           ($0,$1)                
// DPAS: the high 16 by ones, accumulated: each entry's activation sum, for the minimum.
        dpas.8x8 (8|M0)          r20:f         r20:f             r28:hf            r56.0:hf         {$15}
        mov (8|M0)               r100.0<1>:f   r20.0<1;1,0>:f                   {Compacted,$15.dst}
(W)     mov (1|M0)               r20.1<1>:ud   r3.0<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r20.0<1>:f    r19.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r99.0<1>:f    r21.0<1;1,0>:f                   {Compacted}
// Block read, column tile 0: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r15      r20     null:0  0x0            0x0240E580           {A@1,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r98.0<1>:f    r22.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r97.0<1>:f    r23.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r96.0<1>:f    r24.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r95.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r94.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r90.0<1>:f    r27.0<1;1,0>:f                   {Compacted}
        and (8|M0)               r5.0<1>:d     r11.0<1;1,0>:d    252645135:d               {$14.dst}
        and (8|M0)               r3.0<1>:d     r12.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r6.0<4>:ub    r5.1<4;1,0>:ub                   {I@2}
        mov (8|M0)               r29.0<4>:ub   r5.3<4;1,0>:ub                  
        mov (8|M0)               r21.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r5.2<4;1,0>:ub                  
        mov (8|M0)               r9.0<2>:hf    r6.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r10.0<2>:hf   r29.0<4;1,0>:ub                  {I@2}
        and (8|M0)               r5.0<1>:d     r13.0<1;1,0>:d    252645135:d               {F@3}
        mov (8|M0)               r19.0<4>:ub   r3.1<4;1,0>:ub                  
        mov (8|M0)               r22.0<2>:hf   r8.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r21.1<2>:uw   r9.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r22.1<2>:uw   r10.0<2;1,0>:uw                  {A@1}
        mov (8|M0)               r9.0<4>:ub    r3.3<4;1,0>:ub                  
        mov (8|M0)               r10.0<4>:ub   r5.1<4;1,0>:ub                   {I@5}
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r20.0<2>:hf   r19.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r23.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r6.0<4>:ub    r3.2<4;1,0>:ub                  
        mov (8|M0)               r8.0<2>:hf    r9.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r29.0<2>:hf   r10.0<4;1,0>:ub                  {I@2}
        and (8|M0)               r3.0<1>:d     r14.0<1;1,0>:d    252645135:d               {F@3}
        mov (8|M0)               r23.1<2>:uw   r20.0<2;1,0>:uw                 
        mov (8|M0)               r20.0<4>:ub   r5.3<4;1,0>:ub                  
        mov (8|M0)               r25.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r19.0<4>:ub   r5.2<4;1,0>:ub                  
        mov (8|M0)               r24.0<2>:hf   r6.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r25.1<2>:uw   r29.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r24.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r29.0<4>:ub   r3.3<4;1,0>:ub                   {I@6}
        mov (8|M0)               r8.0<4>:ub    r3.1<4;1,0>:ub                  
        mov (8|M0)               r6.0<2>:hf    r20.0<4;1,0>:ub                  {I@6}
        and (8|M0)               r5.0<1>:d     r15.0<1;1,0>:d    252645135:d               {$7.dst}
        mov (8|M0)               r10.0<4>:ub   r3.2<4;1,0>:ub                  
        mov (8|M0)               r26.0<2>:hf   r19.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r19.0<2>:hf   r29.0<4;1,0>:ub                 
        mov (8|M0)               r26.1<2>:uw   r6.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r6.0<4>:ub    r5.1<4;1,0>:ub                   {I@3}
        mov (8|M0)               r27.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r28.0<2>:hf   r10.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r27.1<2>:uw   r9.0<2;1,0>:uw                   {A@2}
        mov (8|M0)               r28.1<2>:uw   r19.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r30.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r5.2<4;1,0>:ub                  
        mov (8|M0)               r20.0<2>:hf   r6.0<4;1,0>:ub                   {I@4}
        and (8|M0)               r3.0<1>:d     r16.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r9.0<4>:ub    r5.3<4;1,0>:ub                  
        and (8|M0)               r5.0<1>:d     r17.0<1;1,0>:d    252645135:d               {F@2}
        sync.nop                             null                             {Compacted,A@5}
// DPAS, column tile 0: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r38:f         null:f            r21:hf            r64.0:hf         {$15}
        mov (8|M0)               r30.1<2>:uw   r20.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r19.0<4>:ub   r3.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r20.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r5.1<4;1,0>:ub                   {A@1}
        mov (8|M0)               r31.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r32.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r6.0<4>:ub    r3.2<4;1,0>:ub                  
        mov (8|M0)               r29.0<2>:hf   r19.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r31.1<2>:uw   r10.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r8.0<2>:hf    r20.0<4;1,0>:ub                  {I@4}
        and (8|M0)               r3.0<1>:d     r18.0<1;1,0>:d    252645135:d               {F@3}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {A@2}
        mov (8|M0)               r34.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r33.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r19.0<4>:ub   r5.2<4;1,0>:ub                   {F@5}
        mov (8|M0)               r32.1<2>:uw   r29.0<2;1,0>:uw                 
        mov (8|M0)               r34.1<2>:uw   r10.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r33.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r29.0<4>:ub   r5.3<4;1,0>:ub                  
        mov (8|M0)               r10.0<4>:ub   r3.3<4;1,0>:ub                   {I@6}
        mov (8|M0)               r8.0<4>:ub    r3.1<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r3.2<4;1,0>:ub                  
        mov (8|M0)               r35.0<2>:hf   r19.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r6.0<2>:hf    r29.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r20.0<2>:hf   r8.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r19.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r36.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r37.0<2>:hf   r9.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r35.1<2>:uw   r6.0<2;1,0>:uw                   {F@5}
        mov (8|M0)               r36.1<2>:uw   r20.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r37.1<2>:uw   r19.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r5.0<1>:f     r4.0<1;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 0: the high 16 values, accumulated; then sums += product * d * scale - total * dmin * min.
        dpas.8x8 (8|M0)          r38:f         r38:f             r30:hf            r56.0:hf         {$15}
        mov (8|M0)               r14.0<1>:f    r7.0<1;1,0>:ud                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r73.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r46.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r89.0<1;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted,$15.dst}
        mad (8|M0)               acc3.0<1>:f   r88.0<1;0>:f      acc0.0<1;0>:f     r39.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r87.0<1;0>:f      acc0.0<1;0>:f     r40.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r41.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r85.0<1;0>:f      acc0.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r84.0<1;0>:f      acc0.0<1;0>:f     r43.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r83.0<1;0>:f      acc0.0<1;0>:f     r44.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r47.0<1;0>:f      acc0.0<1;0>:f     r45.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r100.0<1>:f     
        mad (8|M0)               r88.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r99.0<1>:f      
        mad (8|M0)               r87.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r98.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r86.0<1>:f    r12.0<1;0>:f      acc1.0<1;0>:f     r97.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r85.0<1>:f    r9.0<1;0>:f       acc1.0<1;0>:f     r96.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r84.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r95.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r83.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r94.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r47.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r90.0<1>:f      
// Skip column tile 1 past n.
(~f0.0) goto (8|M0)                          L24944                  L24944                
L23168:
(W)     addc (1|M0)              r8.0<1>:ud    r91.0<0;1,0>:ud   0x280:ud              {AccWrEn,A@1}
        shr (8|M0)               r3.0<1>:ud    r76.0<1;1,0>:ud   2:w               {$12.dst}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.2<2>:d     r8.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r8.3<2>:ud    r9.0<0;1,0>:ud    r2.0<0;1,0>:ud   {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     48:w               {Compacted}
(W)     mov (2|M0)               r10.0<1>:ud   r8.2<1;1,0>:ud                   {I@2}
        sync.nop                             null                             {Compacted,$11.dst}
        bfn.0xF8 (8|M0)          r4.0<1>:ud    r74.0<1;0>:ud     r82.2<0;0>:ud     r3.0<1>:ud       {I@2} // s0&s1|s2
// Block read, column tile 1: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r11      r10     null:0  0x0            0x0240E580           {A@2,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r19.0<1>:ud   r10.0<0;1,0>:ud   0x80:ud              {AccWrEn}
        shr (8|M0)               r6.0<1>:ud    r75.0<1;1,0>:ud   2:w               {$13.dst}
(W)     add (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud  r10.1<0;1,0>:ud 
(W)     mov (1|M0)               r20.0<1>:f    r19.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r20.1<1>:ud   r3.0<0;1,0>:ud                   {I@1}
        shr (8|M0)               acc0.0<1>:ud  r74.0<1;1,0>:ud   4:w              
// Block read, column tile 1: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r15      r20     null:0  0x0            0x0240E580           {A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted}
        bfn.0xF8 (8|M0)          r7.0<1>:ud    acc0.0<1;0>:ud    r82.2<0;0>:ud     r6.0<1>:ud       {I@1} // s0&s1|s2
        and (8|M0)               r5.0<1>:d     r11.0<1;1,0>:d    252645135:d               {$0.dst}
        and (8|M0)               r3.0<1>:d     r12.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r6.0<4>:ub    r5.1<4;1,0>:ub                   {I@2}
        mov (8|M0)               r29.0<4>:ub   r5.3<4;1,0>:ub                  
        mov (8|M0)               r21.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r5.2<4;1,0>:ub                  
        mov (8|M0)               r9.0<2>:hf    r6.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r10.0<2>:hf   r29.0<4;1,0>:ub                  {I@2}
        and (8|M0)               r5.0<1>:d     r13.0<1;1,0>:d    252645135:d               {F@3}
        mov (8|M0)               r19.0<4>:ub   r3.1<4;1,0>:ub                  
        mov (8|M0)               r22.0<2>:hf   r8.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r21.1<2>:uw   r9.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r22.1<2>:uw   r10.0<2;1,0>:uw                  {A@1}
        mov (8|M0)               r9.0<4>:ub    r3.3<4;1,0>:ub                  
        mov (8|M0)               r10.0<4>:ub   r5.1<4;1,0>:ub                   {I@5}
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r20.0<2>:hf   r19.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r23.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r6.0<4>:ub    r3.2<4;1,0>:ub                  
        mov (8|M0)               r8.0<2>:hf    r9.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r29.0<2>:hf   r10.0<4;1,0>:ub                  {I@2}
        and (8|M0)               r3.0<1>:d     r14.0<1;1,0>:d    252645135:d               {F@3}
        mov (8|M0)               r23.1<2>:uw   r20.0<2;1,0>:uw                 
        mov (8|M0)               r20.0<4>:ub   r5.3<4;1,0>:ub                  
        mov (8|M0)               r25.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r19.0<4>:ub   r5.2<4;1,0>:ub                  
        mov (8|M0)               r24.0<2>:hf   r6.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r25.1<2>:uw   r29.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r24.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r29.0<4>:ub   r3.3<4;1,0>:ub                   {I@6}
        mov (8|M0)               r8.0<4>:ub    r3.1<4;1,0>:ub                  
        and (8|M0)               r5.0<1>:d     r15.0<1;1,0>:d    252645135:d               {$1.dst}
        mov (8|M0)               r6.0<2>:hf    r20.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r10.0<4>:ub   r3.2<4;1,0>:ub                  
        mov (8|M0)               r26.0<2>:hf   r19.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r19.0<2>:hf   r29.0<4;1,0>:ub                 
        mov (8|M0)               r26.1<2>:uw   r6.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r6.0<4>:ub    r5.1<4;1,0>:ub                   {I@3}
        mov (8|M0)               r27.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r28.0<2>:hf   r10.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r27.1<2>:uw   r9.0<2;1,0>:uw                   {A@2}
        mov (8|M0)               r28.1<2>:uw   r19.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r30.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r5.2<4;1,0>:ub                  
        mov (8|M0)               r20.0<2>:hf   r6.0<4;1,0>:ub                   {I@4}
        and (8|M0)               r3.0<1>:d     r16.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r9.0<4>:ub    r5.3<4;1,0>:ub                  
        and (8|M0)               r5.0<1>:d     r17.0<1;1,0>:d    252645135:d               {F@2}
        sync.nop                             null                             {Compacted,A@5}
// DPAS, column tile 1: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r38:f         null:f            r21:hf            r64.0:hf         {$7}
        mov (8|M0)               r30.1<2>:uw   r20.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r19.0<4>:ub   r3.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r20.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r5.1<4;1,0>:ub                   {A@1}
        mov (8|M0)               r31.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r32.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r6.0<4>:ub    r3.2<4;1,0>:ub                  
        mov (8|M0)               r29.0<2>:hf   r19.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r31.1<2>:uw   r10.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r8.0<2>:hf    r20.0<4;1,0>:ub                  {I@4}
        and (8|M0)               r3.0<1>:d     r18.0<1;1,0>:d    252645135:d               {F@3}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {A@2}
        mov (8|M0)               r34.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r33.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r19.0<4>:ub   r5.2<4;1,0>:ub                   {F@5}
        mov (8|M0)               r32.1<2>:uw   r29.0<2;1,0>:uw                 
        mov (8|M0)               r34.1<2>:uw   r10.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r33.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r29.0<4>:ub   r5.3<4;1,0>:ub                  
        mov (8|M0)               r10.0<4>:ub   r3.3<4;1,0>:ub                   {I@6}
        mov (8|M0)               r8.0<4>:ub    r3.1<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r3.2<4;1,0>:ub                  
        mov (8|M0)               r35.0<2>:hf   r19.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r6.0<2>:hf    r29.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r20.0<2>:hf   r8.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r19.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r36.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r37.0<2>:hf   r9.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r35.1<2>:uw   r6.0<2;1,0>:uw                   {F@5}
        mov (8|M0)               r36.1<2>:uw   r20.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r37.1<2>:uw   r19.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r5.0<1>:f     r4.0<1;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 1: the high 16 values, accumulated; then sums += product * d * scale - total * dmin * min.
        dpas.8x8 (8|M0)          r38:f         r38:f             r30:hf            r56.0:hf         {$7}
        mov (8|M0)               r15.0<1>:f    r7.0<1;1,0>:ud                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r77.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r48.0<1;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted,$7.dst}
        mad (8|M0)               acc3.0<1>:f   r49.0<1;0>:f      acc0.0<1;0>:f     r39.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r50.0<1;0>:f      acc0.0<1;0>:f     r40.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r51.0<1;0>:f      acc0.0<1;0>:f     r41.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r52.0<1;0>:f      acc0.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r53.0<1;0>:f      acc0.0<1;0>:f     r43.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r54.0<1;0>:f      acc0.0<1;0>:f     r44.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r55.0<1;0>:f      acc0.0<1;0>:f     r45.0<1>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r100.0<1>:f     
        mad (8|M0)               r49.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r99.0<1>:f      
        mad (8|M0)               r50.0<1>:f    r12.0<1;0>:f      acc1.0<1;0>:f     r98.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r51.0<1>:f    r13.0<1;0>:f      acc1.0<1;0>:f     r97.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r52.0<1>:f    r9.0<1;0>:f       acc1.0<1;0>:f     r96.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r53.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r95.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r54.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r94.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r55.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r90.0<1>:f      
L24944:
        join (8|M0)                          L38432                                
L24960:
(W)     addc (1|M0)              r3.0<1>:ud    r82.0<0;1,0>:ud   0xA00:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add (1|M0)               r3.3<2>:ud    r4.0<0;1,0>:ud    r82.1<0;1,0>:ud  {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r3.2<1;1,0>:ud                   {I@1}
(W)     addc (1|M0)              r6.0<1>:ud    r5.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r64      r5      null:0  0x0            0x0240E580           {$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud  r5.1<0;1,0>:ud  
(W)     addc (1|M0)              r9.0<1>:ud    r82.0<0;1,0>:ud   0xB00:ud              {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:ud    r7.0<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r68      r8      null:0  0x0            0x0240E580           {A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r9.2<2>:d     r9.0<0;1,0>:d                   
(W)     add (1|M0)               r9.3<2>:ud    r10.0<0;1,0>:ud   r82.1<0;1,0>:ud  {I@2}
(W)     mov (8|M0)               r6.0<1>:f     7.826805e-03:f                              
(W)     mov (2|M0)               r4.0<1>:ud    r9.2<1;1,0>:ud                   {I@1}
        mov (8|M0)               r12.0<1>:f    r6.0<0;1,0>:f                    {Compacted,F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r4.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r56      r4      null:0  0x0            0x0240E580           {$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud  r4.1<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r5.1<1>:ud    r11.0<0;1,0>:ud                  {I@1}
        mov (8|M0)               r13.0<1>:d    r6.1<0;1,0>:d                   
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r60      r5      null:0  0x0            0x0240E580           {A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r14.0<1>:d    r6.2<0;1,0>:d                   
        mov (8|M0)               r15.0<1>:d    r6.3<0;1,0>:d                   
        mov (8|M0)               r16.0<1>:d    r6.4<0;1,0>:d                   
        mov (8|M0)               r17.0<1>:d    r6.5<0;1,0>:d                   
        mov (8|M0)               r18.0<1>:d    r6.6<0;1,0>:d                   
        mov (8|M0)               r19.0<1>:d    r6.7<0;1,0>:d                   
        mov (8|M0)               r28.0<1>:f    r6.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r29.0<1>:d    r6.1<0;1,0>:d                   
        mov (8|M0)               r30.0<1>:d    r6.2<0;1,0>:d                   
        mov (8|M0)               r31.0<1>:d    r6.3<0;1,0>:d                   
        mov (8|M0)               r32.0<1>:d    r6.4<0;1,0>:d                   
        mov (8|M0)               r33.0<1>:d    r6.5<0;1,0>:d                   
        mov (8|M0)               r34.0<1>:d    r6.6<0;1,0>:d                   
        mov (8|M0)               r35.0<1>:d    r6.7<0;1,0>:d                   
(W)     mov (2|M0)               r9.0<1>:ud    r2.6<1;1,0>:ud                  
        shr (8|M0)               r4.0<1>:ud    r81.0<1;1,0>:ud   10:w               {$0.src}
        shr (8|M0)               acc0.0<1>:ud  r79.0<1;1,0>:ud   8:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        shr (8|M0)               r7.0<1>:ud    r80.0<1;1,0>:ud   10:w              
        sync.nop                             null                             {Compacted,$1.src}
        bfn.0xF8 (8|M0)          r5.0<1>:ud    acc0.0<1;0>:ud    r82.2<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r79.0<1;1,0>:ud   12:w              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     48:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$15.src}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r82.2<0;0>:ud     r7.0<1>:ud       {I@1} // s0&s1|s2
        sync.nop                             null                             {Compacted,$15.dst}
// DPAS: the low 16 activations by ones.
        dpas.8x8 (8|M0)          r20:f         null:f            r12:hf            r64.0:hf         {$14}
        sync.nop                             null                             {Compacted,$14.src}
// Block read, column tile 0: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r10      r9      null:0  0x0            0x0240E580           {$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r18.0<1>:ud   r9.0<0;1,0>:ud    0x80:ud              {AccWrEn}
(W)     add (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud  r9.1<0;1,0>:ud  
        sync.nop                             null                             {Compacted,F@1}
        sync.allwr                           ($1,$14)                
// DPAS: the high 16 by ones, accumulated: each entry's activation sum, for the minimum.
        dpas.8x8 (8|M0)          r20:f         r20:f             r28:hf            r56.0:hf         {$0}
        mov (8|M0)               r95.0<1>:f    r20.0<1;1,0>:f                   {Compacted,$0.dst}
(W)     mov (1|M0)               r20.1<1>:ud   r19.0<0;1,0>:ud                  {A@1}
(W)     mov (1|M0)               r20.0<1>:f    r18.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r94.0<1>:f    r21.0<1;1,0>:f                   {Compacted}
// Block read, column tile 0: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r14      r20     null:0  0x0            0x0240E580           {A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r43.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r90.0<1>:f    r22.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r41.0<1>:f    r27.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r45.0<1>:f    r23.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r42.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r44.0<1>:f    r24.0<1;1,0>:f                   {Compacted}
        shr (8|M0)               r3.0<1>:ud    r10.0<1;1,0>:ud   4:w               {$7.dst}
        shr (8|M0)               r4.0<1>:ud    r11.0<1;1,0>:ud   4:w              
        shr (8|M0)               r21.0<1>:ud   r12.0<1;1,0>:ud   4:w               {F@7}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     252645135:d               {I@3}
        and (8|M0)               r34.0<1>:d    r4.0<1;1,0>:d     252645135:d               {I@3}
        mov (8|M0)               r25.0<2>:hf   r3.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r9.0<4>:ub    r3.1<4;1,0>:ub                  
        mov (8|M0)               r19.0<4>:ub   r3.2<4;1,0>:ub                  
        mov (8|M0)               r20.0<4>:ub   r3.3<4;1,0>:ub                   {$15.src}
        and (8|M0)               r3.0<1>:d     r21.0<1;1,0>:d    252645135:d               {F@1}
        shr (8|M0)               r22.0<1>:ud   r13.0<1;1,0>:ud   4:w              
        mov (8|M0)               r10.0<4>:ub   r34.1<4;1,0>:ub                  {I@6}
        mov (8|M0)               r12.0<4>:ub   r34.3<4;1,0>:ub                 
        mov (8|M0)               r4.0<4>:ub    r3.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r18.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r13.0<2>:hf   r12.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r9.0<4>:ub    r34.2<4;1,0>:ub                  {F@3}
        and (8|M0)               r12.0<1>:d    r22.0<1;1,0>:d    252645135:d               {F@1}
        mov (8|M0)               r27.0<2>:hf   r34.0<4;1,0>:ub                 
        mov (8|M0)               r28.0<2>:hf   r9.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r27.1<2>:uw   r11.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r28.1<2>:uw   r13.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r11.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r13.0<4>:ub   r12.1<4;1,0>:ub                  {I@4}
        mov (8|M0)               r29.0<2>:hf   r3.0<4;1,0>:ub                  
        shr (8|M0)               r6.0<1>:ud    r14.0<1;1,0>:ud   4:w               {$15.dst}
        mov (8|M0)               r14.0<2>:hf   r4.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r10.0<4>:ub   r3.2<4;1,0>:ub                  
        mov (8|M0)               r29.1<2>:uw   r14.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r14.0<4>:ub   r12.3<4;1,0>:ub                 
        mov (8|M0)               r9.0<2>:hf    r11.0<4;1,0>:ub                 
        shr (8|M0)               r7.0<1>:ud    r15.0<1;1,0>:ud   4:w              
        and (8|M0)               r3.0<1>:d     r6.0<1;1,0>:d     252645135:d              
        mov (8|M0)               r15.0<2>:hf   r13.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r33.0<2>:hf   r20.0<4;1,0>:ub                 
        mov (8|M0)               r4.0<4>:ub    r12.2<4;1,0>:ub                 
        mov (8|M0)               r30.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r10.0<2>:hf   r14.0<4;1,0>:ub                 
        mov (8|M0)               r31.0<2>:hf   r12.0<4;1,0>:ub                 
        shr (8|M0)               r23.0<1>:ud   r16.0<1;1,0>:ud   4:w              
        mov (8|M0)               r30.1<2>:uw   r9.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r31.1<2>:uw   r15.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r9.0<4>:ub    r3.1<4;1,0>:ub                   {I@5}
        mov (8|M0)               r15.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r26.0<2>:hf   r19.0<4;1,0>:ub                 
        mov (8|M0)               r25.1<2>:uw   r18.0<2;1,0>:uw                 
        mov (8|M0)               r32.0<2>:hf   r4.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r26.1<2>:uw   r33.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r32.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r13.0<4>:ub   r3.2<4;1,0>:ub                  
        and (8|M0)               r12.0<1>:d    r7.0<1;1,0>:d     252645135:d              
        mov (8|M0)               r11.0<2>:hf   r9.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r4.0<2>:hf    r15.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r33.0<2>:hf   r3.0<4;1,0>:ub                   {I@4}
        and (8|M0)               r3.0<1>:d     r23.0<1;1,0>:d    252645135:d               {F@1}
        shr (8|M0)               r24.0<1>:ud   r17.0<1;1,0>:ud   4:w              
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 0: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r14:f         null:f            r25:hf            r64.0:hf         {$0}
        mov (8|M0)               r34.0<2>:hf   r13.0<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r12.1<4;1,0>:ub                 
        mov (8|M0)               r33.1<2>:uw   r11.0<2;1,0>:uw                 
        mov (8|M0)               r34.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r11.0<4>:ub   r12.3<4;1,0>:ub                 
        mov (8|M0)               r4.0<4>:ub    r3.1<4;1,0>:ub                  
        mov (8|M0)               r10.0<2>:hf   r6.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r13.0<2>:hf   r11.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r7.0<2>:hf    r4.0<4;1,0>:ub                   {I@1}
        and (8|M0)               r11.0<1>:d    r24.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r35.0<2>:hf   r12.0<4;1,0>:ub                 
        mov (8|M0)               r9.0<4>:ub    r12.2<4;1,0>:ub                 
        mov (8|M0)               r37.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r6.0<4>:ub    r3.2<4;1,0>:ub                  
        mov (8|M0)               r35.1<2>:uw   r10.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r12.0<4>:ub   r11.1<4;1,0>:ub                  {I@4}
        mov (8|M0)               r37.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r10.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r11.3<4;1,0>:ub                 
        mov (8|M0)               r4.0<4>:ub    r11.2<4;1,0>:ub                 
        mov (8|M0)               r36.0<2>:hf   r9.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r38.0<2>:hf   r6.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r36.1<2>:uw   r13.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r9.0<2>:hf    r10.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r6.0<2>:hf    r7.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r13.0<2>:hf   r12.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r39.0<2>:hf   r11.0<4;1,0>:ub                 
        mov (8|M0)               r40.0<2>:hf   r4.0<4;1,0>:ub                  
        mov (8|M0)               r38.1<2>:uw   r9.0<2;1,0>:uw                   {F@5}
        mov (8|M0)               r39.1<2>:uw   r13.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r40.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r3.0<1>:f     r5.0<1;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 0: the high 16 values, accumulated; then sums += product * d * scale - total * dmin * min.
        dpas.8x8 (8|M0)          r14:f         r14:f             r33:hf            r56.0:hf         {$0}
        mov (8|M0)               r22.0<1>:f    r8.0<1;1,0>:ud                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r73.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r46.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r89.0<1;0>:f      acc0.0<1;0>:f     r14.0<1>:f       {Compacted,$0.dst}
        mad (8|M0)               acc3.0<1>:f   r88.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r87.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r85.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r84.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r83.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r47.0<1;0>:f      acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r95.0<1>:f      
        mad (8|M0)               r88.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r94.0<1>:f      
        mad (8|M0)               r87.0<1>:f    r12.0<1;0>:f      acc1.0<1;0>:f     r90.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r86.0<1>:f    r13.0<1;0>:f      acc1.0<1;0>:f     r45.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r85.0<1>:f    r4.0<1;0>:f       acc1.0<1;0>:f     r44.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r84.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r43.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r83.0<1>:f    r7.0<1;0>:f       acc1.0<1;0>:f     r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r47.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r41.0<1>:f      
// Skip column tile 1 past n.
(~f0.0) goto (8|M0)                          L29472                  L29472                
L27568:
(W)     addc (1|M0)              r9.0<1>:ud    r91.0<0;1,0>:ud   0x280:ud              {AccWrEn,A@1}
        shr (8|M0)               r4.0<1>:ud    r76.0<1;1,0>:ud   10:w               {$12.dst}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r9.2<2>:d     r9.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r9.3<2>:ud    r10.0<0;1,0>:ud   r2.0<0;1,0>:ud   {Compacted,I@2}
        shr (8|M0)               r3.0<1>:ud    r74.0<1;1,0>:ud   8:w               {$11.dst}
(W)     mov (2|M0)               r11.0<1>:ud   r9.2<1;1,0>:ud                   {I@2}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted}
// Block read, column tile 1: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r12      r11     null:0  0x0            0x0240E580           {A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r20.0<1>:ud   r11.0<0;1,0>:ud   0x80:ud              {AccWrEn}
        bfn.0xF8 (8|M0)          r5.0<1>:ud    r3.0<1;0>:ud      r82.2<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
(W)     add (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud  r11.1<0;1,0>:ud 
(W)     mov (1|M0)               r4.0<1>:f     r20.0<0;1,0>:f                   {Compacted,A@2}
(W)     mov (1|M0)               r4.1<1>:ud    r3.0<0;1,0>:ud                   {I@1}
        shr (8|M0)               r7.0<1>:ud    r75.0<1;1,0>:ud   10:w               {$13.dst}
// Block read, column tile 1: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r16      r4      null:0  0x0            0x0240E580           {A@1,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        shr (8|M0)               acc0.0<1>:ud  r74.0<1;1,0>:ud   12:w              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r82.2<0;0>:ud     r7.0<1>:ud       {I@1} // s0&s1|s2
        shr (8|M0)               r6.0<1>:ud    r12.0<1;1,0>:ud   4:w               {$1.dst}
        shr (8|M0)               r7.0<1>:ud    r13.0<1;1,0>:ud   4:w              
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     252645135:d               {I@2}
        shr (8|M0)               r21.0<1>:ud   r14.0<1;1,0>:ud   4:w              
        mov (8|M0)               r3.0<4>:ub    r6.1<4;1,0>:ub                   {I@2}
        and (8|M0)               r34.0<1>:d    r7.0<1;1,0>:d     252645135:d              
        mov (8|M0)               r25.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r4.0<4>:ub    r6.2<4;1,0>:ub                   {$7.src}
        mov (8|M0)               r20.0<4>:ub   r6.3<4;1,0>:ub                  
        mov (8|M0)               r11.0<2>:hf   r3.0<4;1,0>:ub                   {I@4}
        and (8|M0)               r6.0<1>:d     r21.0<1;1,0>:d    252645135:d               {F@2}
        shr (8|M0)               r10.0<1>:ud   r15.0<1;1,0>:ud   4:w              
        mov (8|M0)               r12.0<4>:ub   r34.1<4;1,0>:ub                  {I@5}
        mov (8|M0)               r25.1<2>:uw   r11.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r7.0<4>:ub    r6.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r11.0<4>:ub   r34.3<4;1,0>:ub                 
        mov (8|M0)               r26.0<2>:hf   r4.0<4;1,0>:ub                  
        mov (8|M0)               r13.0<2>:hf   r12.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r14.0<2>:hf   r7.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r4.0<2>:hf    r11.0<4;1,0>:ub                  {I@1}
        and (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    252645135:d               {F@1}
        shr (8|M0)               r22.0<1>:ud   r16.0<1;1,0>:ud   4:w               {$7.dst}
        shr (8|M0)               r9.0<1>:ud    r17.0<1;1,0>:ud   4:w              
        mov (8|M0)               r27.0<2>:hf   r34.0<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r34.2<4;1,0>:ub                 
        mov (8|M0)               r29.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r12.0<4>:ub   r6.2<4;1,0>:ub                  
        mov (8|M0)               r27.1<2>:uw   r13.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r29.1<2>:uw   r14.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r13.0<4>:ub   r6.3<4;1,0>:ub                  
        mov (8|M0)               r14.0<4>:ub   r11.3<4;1,0>:ub                  {I@7}
        shr (8|M0)               r23.0<1>:ud   r18.0<1;1,0>:ud   4:w              
        mov (8|M0)               r33.0<2>:hf   r20.0<4;1,0>:ub                 
        mov (8|M0)               r31.0<2>:hf   r11.0<4;1,0>:ub                 
        mov (8|M0)               r7.0<4>:ub    r11.2<4;1,0>:ub                 
        mov (8|M0)               r28.0<2>:hf   r3.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r30.0<2>:hf   r12.0<4;1,0>:ub                  {I@7}
        and (8|M0)               r6.0<1>:d     r22.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r28.1<2>:uw   r4.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r3.0<2>:hf    r13.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r12.0<2>:hf   r14.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r4.0<4>:ub    r11.1<4;1,0>:ub                 
        and (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     252645135:d              
        mov (8|M0)               r26.1<2>:uw   r33.0<2;1,0>:uw                 
        mov (8|M0)               r32.0<2>:hf   r7.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r13.0<4>:ub   r6.3<4;1,0>:ub                   {A@3}
        mov (8|M0)               r30.1<2>:uw   r3.0<2;1,0>:uw                  
        mov (8|M0)               r15.0<2>:hf   r4.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r33.0<2>:hf   r6.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r32.1<2>:uw   r12.0<2;1,0>:uw                  {A@3}
        mov (8|M0)               r3.0<4>:ub    r6.1<4;1,0>:ub                  
        mov (8|M0)               r4.0<4>:ub    r6.2<4;1,0>:ub                   {F@2}
        mov (8|M0)               r12.0<4>:ub   r11.1<4;1,0>:ub                 
        and (8|M0)               r6.0<1>:d     r23.0<1;1,0>:d    252645135:d               {F@1}
        mov (8|M0)               r7.0<2>:hf    r13.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r31.1<2>:uw   r15.0<2;1,0>:uw                 
        mov (8|M0)               r10.0<2>:hf   r3.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r14.0<2>:hf   r12.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r13.0<4>:ub   r6.3<4;1,0>:ub                   {A@2}
        mov (8|M0)               r3.0<4>:ub    r11.2<4;1,0>:ub                  {F@2}
        shr (8|M0)               r24.0<1>:ud   r19.0<1;1,0>:ud   4:w              
        mov (8|M0)               r35.0<2>:hf   r11.0<4;1,0>:ub                 
        mov (8|M0)               r36.0<2>:hf   r3.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r35.1<2>:uw   r14.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r3.0<2>:hf    r13.0<4;1,0>:ub                 
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 1: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r13:f         null:f            r25:hf            r64.0:hf         {$14}
        mov (8|M0)               r34.0<2>:hf   r4.0<4;1,0>:ub                  
        mov (8|M0)               r33.1<2>:uw   r10.0<2;1,0>:uw                 
        mov (8|M0)               r34.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r10.0<4>:ub   r11.3<4;1,0>:ub                 
        mov (8|M0)               r7.0<4>:ub    r6.1<4;1,0>:ub                  
        mov (8|M0)               r4.0<2>:hf    r10.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r9.0<2>:hf    r7.0<4;1,0>:ub                   {I@1}
        and (8|M0)               r10.0<1>:d    r24.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r37.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r12.0<4>:ub   r6.2<4;1,0>:ub                  
        mov (8|M0)               r36.1<2>:uw   r4.0<2;1,0>:uw                  
        mov (8|M0)               r37.1<2>:uw   r9.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r4.0<4>:ub    r10.1<4;1,0>:ub                  {I@4}
        mov (8|M0)               r9.0<4>:ub    r10.3<4;1,0>:ub                 
        mov (8|M0)               r7.0<4>:ub    r10.2<4;1,0>:ub                 
        mov (8|M0)               r38.0<2>:hf   r12.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r11.0<2>:hf   r4.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r12.0<2>:hf   r9.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r39.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r38.1<2>:uw   r3.0<2;1,0>:uw                   {F@4}
        mov (8|M0)               r40.0<2>:hf   r7.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r39.1<2>:uw   r11.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r40.1<2>:uw   r12.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r3.0<1>:f     r5.0<1;1,0>:ud                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 1: the high 16 values, accumulated; then sums += product * d * scale - total * dmin * min.
        dpas.8x8 (8|M0)          r13:f         r13:f             r33:hf            r56.0:hf         {$14}
        mov (8|M0)               r23.0<1>:f    r8.0<1;1,0>:ud                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r77.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r48.0<1;0>:f      acc0.0<1;0>:f     r13.0<1>:f       {Compacted,$14.dst}
        mad (8|M0)               acc3.0<1>:f   r49.0<1;0>:f      acc0.0<1;0>:f     r14.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r50.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r51.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r52.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r53.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r54.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r55.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r95.0<1>:f      
        mad (8|M0)               r49.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r94.0<1>:f      
        mad (8|M0)               r50.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r90.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r51.0<1>:f    r22.0<1;0>:f      acc1.0<1;0>:f     r45.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r52.0<1>:f    r7.0<1;0>:f       acc1.0<1;0>:f     r44.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r53.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r43.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r54.0<1>:f    r9.0<1;0>:f       acc1.0<1;0>:f     r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r55.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r41.0<1>:f      
L29472:
        join (8|M0)                          L38432                                
L29488:
(W)     addc (1|M0)              r3.0<1>:ud    r82.0<0;1,0>:ud   0xC00:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add (1|M0)               r3.3<2>:ud    r4.0<0;1,0>:ud    r82.1<0;1,0>:ud  {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r3.2<1;1,0>:ud                   {I@1}
(W)     addc (1|M0)              r6.0<1>:ud    r5.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r64      r5      null:0  0x0            0x0240E580           {$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud  r5.1<0;1,0>:ud  
(W)     addc (1|M0)              r9.0<1>:ud    r82.0<0;1,0>:ud   0xD00:ud              {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:ud    r7.0<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r68      r8      null:0  0x0            0x0240E580           {A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r9.2<2>:d     r9.0<0;1,0>:d                   
(W)     add (1|M0)               r9.3<2>:ud    r10.0<0;1,0>:ud   r82.1<0;1,0>:ud  {I@2}
(W)     mov (8|M0)               r6.0<1>:f     7.826805e-03:f                              
(W)     mov (2|M0)               r4.0<1>:ud    r9.2<1;1,0>:ud                   {I@1}
        mov (8|M0)               r12.0<1>:f    r6.0<0;1,0>:f                    {Compacted,F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r4.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r56      r4      null:0  0x0            0x0240E580           {$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud  r4.1<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r5.1<1>:ud    r11.0<0;1,0>:ud                  {I@1}
        mov (8|M0)               r13.0<1>:d    r6.1<0;1,0>:d                   
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r60      r5      null:0  0x0            0x0240E580           {A@1,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r14.0<1>:d    r6.2<0;1,0>:d                   
        mov (8|M0)               r15.0<1>:d    r6.3<0;1,0>:d                   
        mov (8|M0)               r16.0<1>:d    r6.4<0;1,0>:d                   
        mov (8|M0)               r17.0<1>:d    r6.5<0;1,0>:d                   
        mov (8|M0)               r18.0<1>:d    r6.6<0;1,0>:d                   
        mov (8|M0)               r19.0<1>:d    r6.7<0;1,0>:d                   
        mov (8|M0)               r28.0<1>:f    r6.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r29.0<1>:d    r6.1<0;1,0>:d                   
        mov (8|M0)               r30.0<1>:d    r6.2<0;1,0>:d                   
        mov (8|M0)               r31.0<1>:d    r6.3<0;1,0>:d                   
        mov (8|M0)               r32.0<1>:d    r6.4<0;1,0>:d                   
        mov (8|M0)               r33.0<1>:d    r6.5<0;1,0>:d                   
        mov (8|M0)               r34.0<1>:d    r6.6<0;1,0>:d                   
        mov (8|M0)               r35.0<1>:d    r6.7<0;1,0>:d                   
(W)     addc (1|M0)              r9.0<1>:ud    r92.0<0;1,0>:ud   0x380:ud              {AccWrEn}
        shr (8|M0)               r4.0<1>:ud    r81.0<1;1,0>:ud   18:w               {$1.src}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.6<2>:d     r9.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r2.7<2>:ud    r10.0<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
        shr (8|M0)               acc0.0<1>:ud  r79.0<1;1,0>:ud   16:w              
(W)     mov (2|M0)               r11.0<1>:ud   r2.6<1;1,0>:ud                   {I@2}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted}
        shr (8|M0)               r7.0<1>:ud    r80.0<1;1,0>:ud   18:w              
        sync.nop                             null                             {Compacted,$7.src}
        bfn.0xF8 (8|M0)          r5.0<1>:ud    acc0.0<1;0>:ud    r82.2<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r79.0<1;1,0>:ud   20:w              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     48:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$0.src}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r82.2<0;0>:ud     r7.0<1>:ud       {I@1} // s0&s1|s2
        sync.nop                             null                             {Compacted,$0.dst}
// DPAS: the low 16 activations by ones.
        dpas.8x8 (8|M0)          r20:f         null:f            r12:hf            r64.0:hf         {$15}
        sync.nop                             null                             {Compacted,$15.src}
// Block read, column tile 0: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r12      r11     null:0  0x0            0x0240E580           {$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.nop                             null                             {Compacted,F@1}
        sync.allwr                           ($7,$15)                
// DPAS: the high 16 by ones, accumulated: each entry's activation sum, for the minimum.
        dpas.8x8 (8|M0)          r20:f         r20:f             r28:hf            r56.0:hf         {$1}
        mov (8|M0)               r100.0<1>:f   r20.0<1;1,0>:f                   {Compacted,$1.dst}
(W)     addc (1|M0)              r20.0<1>:ud   r11.0<0;1,0>:ud   0x80:ud              {AccWrEn,F@1}
        mov (8|M0)               r99.0<1>:f    r21.0<1;1,0>:f                   {Compacted}
(W)     add (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud  r11.1<0;1,0>:ud 
(W)     mov (1|M0)               r4.0<1>:f     r20.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r4.1<1>:ud    r3.0<0;1,0>:ud                   {I@1}
        mov (8|M0)               r98.0<1>:f    r22.0<1;1,0>:f                   {Compacted}
// Block read, column tile 0: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r16      r4      null:0  0x0            0x0240E580           {A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r97.0<1>:f    r23.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r96.0<1>:f    r24.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r95.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r94.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r90.0<1>:f    r27.0<1;1,0>:f                   {Compacted}
        and (8|M0)               r6.0<1>:d     r12.0<1;1,0>:d    252645135:d               {$14.dst}
        and (8|M0)               r3.0<1>:d     r13.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r7.0<4>:ub    r6.1<4;1,0>:ub                   {I@2}
        mov (8|M0)               r29.0<4>:ub   r6.3<4;1,0>:ub                  
        mov (8|M0)               r21.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r6.2<4;1,0>:ub                  
        mov (8|M0)               r10.0<2>:hf   r7.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r11.0<2>:hf   r29.0<4;1,0>:ub                  {I@2}
        and (8|M0)               r6.0<1>:d     r14.0<1;1,0>:d    252645135:d               {F@3}
        mov (8|M0)               r4.0<4>:ub    r3.1<4;1,0>:ub                   {$0.src}
        mov (8|M0)               r22.0<2>:hf   r9.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r21.1<2>:uw   r10.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r22.1<2>:uw   r11.0<2;1,0>:uw                  {A@1}
        mov (8|M0)               r10.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r11.0<4>:ub   r6.1<4;1,0>:ub                   {I@5}
        mov (8|M0)               r20.0<2>:hf   r4.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r23.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r3.2<4;1,0>:ub                  
        mov (8|M0)               r9.0<2>:hf    r10.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r29.0<2>:hf   r11.0<4;1,0>:ub                  {I@2}
        and (8|M0)               r3.0<1>:d     r15.0<1;1,0>:d    252645135:d               {F@3}
        mov (8|M0)               r23.1<2>:uw   r20.0<2;1,0>:uw                 
        mov (8|M0)               r20.0<4>:ub   r6.3<4;1,0>:ub                  
        mov (8|M0)               r25.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r4.0<4>:ub    r6.2<4;1,0>:ub                  
        mov (8|M0)               r24.0<2>:hf   r7.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r25.1<2>:uw   r29.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r24.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r29.0<4>:ub   r3.3<4;1,0>:ub                   {I@6}
        mov (8|M0)               r9.0<4>:ub    r3.1<4;1,0>:ub                  
        mov (8|M0)               r7.0<2>:hf    r20.0<4;1,0>:ub                  {I@6}
        and (8|M0)               r6.0<1>:d     r16.0<1;1,0>:d    252645135:d               {$0.dst}
        mov (8|M0)               r11.0<4>:ub   r3.2<4;1,0>:ub                  
        mov (8|M0)               r26.0<2>:hf   r4.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r4.0<2>:hf    r29.0<4;1,0>:ub                 
        mov (8|M0)               r26.1<2>:uw   r7.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r7.0<4>:ub    r6.1<4;1,0>:ub                   {I@3}
        mov (8|M0)               r27.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r28.0<2>:hf   r11.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r27.1<2>:uw   r10.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r28.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r30.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r6.2<4;1,0>:ub                  
        mov (8|M0)               r20.0<2>:hf   r7.0<4;1,0>:ub                   {I@4}
        and (8|M0)               r3.0<1>:d     r17.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r10.0<4>:ub   r6.3<4;1,0>:ub                  
        and (8|M0)               r6.0<1>:d     r18.0<1;1,0>:d    252645135:d               {F@2}
        sync.nop                             null                             {Compacted,A@5}
// DPAS, column tile 0: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r38:f         null:f            r21:hf            r64.0:hf         {$1}
        mov (8|M0)               r30.1<2>:uw   r20.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r4.0<4>:ub    r3.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r20.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r10.0<4>:ub   r6.1<4;1,0>:ub                   {A@1}
        mov (8|M0)               r31.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r32.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r3.2<4;1,0>:ub                  
        mov (8|M0)               r29.0<2>:hf   r4.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r31.1<2>:uw   r11.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r9.0<2>:hf    r20.0<4;1,0>:ub                  {I@4}
        and (8|M0)               r3.0<1>:d     r19.0<1;1,0>:d    252645135:d               {F@3}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {A@2}
        mov (8|M0)               r34.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r33.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r4.0<4>:ub    r6.2<4;1,0>:ub                   {F@5}
        mov (8|M0)               r32.1<2>:uw   r29.0<2;1,0>:uw                 
        mov (8|M0)               r34.1<2>:uw   r11.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r33.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r29.0<4>:ub   r6.3<4;1,0>:ub                  
        mov (8|M0)               r11.0<4>:ub   r3.3<4;1,0>:ub                   {I@6}
        mov (8|M0)               r9.0<4>:ub    r3.1<4;1,0>:ub                  
        mov (8|M0)               r10.0<4>:ub   r3.2<4;1,0>:ub                  
        mov (8|M0)               r35.0<2>:hf   r4.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r7.0<2>:hf    r29.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r20.0<2>:hf   r9.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r4.0<2>:hf    r11.0<4;1,0>:ub                 
        mov (8|M0)               r36.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r37.0<2>:hf   r10.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r35.1<2>:uw   r7.0<2;1,0>:uw                   {F@5}
        mov (8|M0)               r36.1<2>:uw   r20.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r37.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r6.0<1>:f     r5.0<1;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 0: the high 16 values, accumulated; then sums += product * d * scale - total * dmin * min.
        dpas.8x8 (8|M0)          r38:f         r38:f             r30:hf            r56.0:hf         {$1}
        mov (8|M0)               r14.0<1>:f    r8.0<1;1,0>:ud                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r73.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r46.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r89.0<1;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted,$1.dst}
        mad (8|M0)               acc3.0<1>:f   r88.0<1;0>:f      acc0.0<1;0>:f     r39.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r87.0<1;0>:f      acc0.0<1;0>:f     r40.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r41.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r85.0<1;0>:f      acc0.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r84.0<1;0>:f      acc0.0<1;0>:f     r43.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r83.0<1;0>:f      acc0.0<1;0>:f     r44.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r47.0<1;0>:f      acc0.0<1;0>:f     r45.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r100.0<1>:f     
        mad (8|M0)               r88.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r99.0<1>:f      
        mad (8|M0)               r87.0<1>:f    r12.0<1;0>:f      acc1.0<1;0>:f     r98.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r86.0<1>:f    r13.0<1;0>:f      acc1.0<1;0>:f     r97.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r85.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r96.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r84.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r95.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r83.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r94.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r47.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r90.0<1>:f      
// Skip column tile 1 past n.
(~f0.0) goto (8|M0)                          L33800                  L33800                
L32024:
(W)     addc (1|M0)              r9.0<1>:ud    r91.0<0;1,0>:ud   0x380:ud              {AccWrEn,A@1}
        shr (8|M0)               r4.0<1>:ud    r76.0<1;1,0>:ud   18:w               {$12.dst}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r9.2<2>:d     r9.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r9.3<2>:ud    r10.0<0;1,0>:ud   r2.0<0;1,0>:ud   {Compacted,I@2}
        shr (8|M0)               r3.0<1>:ud    r74.0<1;1,0>:ud   16:w               {$11.dst}
(W)     mov (2|M0)               r11.0<1>:ud   r9.2<1;1,0>:ud                   {I@2}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted}
// Block read, column tile 1: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r12      r11     null:0  0x0            0x0240E580           {A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r20.0<1>:ud   r11.0<0;1,0>:ud   0x80:ud              {AccWrEn}
        bfn.0xF8 (8|M0)          r5.0<1>:ud    r3.0<1;0>:ud      r82.2<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
(W)     add (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud  r11.1<0;1,0>:ud 
(W)     mov (1|M0)               r4.0<1>:f     r20.0<0;1,0>:f                   {Compacted,A@2}
(W)     mov (1|M0)               r4.1<1>:ud    r3.0<0;1,0>:ud                   {I@1}
        shr (8|M0)               r7.0<1>:ud    r75.0<1;1,0>:ud   18:w               {$13.dst}
// Block read, column tile 1: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r16      r4      null:0  0x0            0x0240E580           {A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        shr (8|M0)               acc0.0<1>:ud  r74.0<1;1,0>:ud   20:w              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r82.2<0;0>:ud     r7.0<1>:ud       {I@1} // s0&s1|s2
        and (8|M0)               r6.0<1>:d     r12.0<1;1,0>:d    252645135:d               {$7.dst}
        and (8|M0)               r3.0<1>:d     r13.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r7.0<4>:ub    r6.1<4;1,0>:ub                   {I@2}
        mov (8|M0)               r29.0<4>:ub   r6.3<4;1,0>:ub                  
        mov (8|M0)               r21.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r6.2<4;1,0>:ub                  
        mov (8|M0)               r10.0<2>:hf   r7.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r11.0<2>:hf   r29.0<4;1,0>:ub                  {I@2}
        and (8|M0)               r6.0<1>:d     r14.0<1;1,0>:d    252645135:d               {F@3}
        mov (8|M0)               r4.0<4>:ub    r3.1<4;1,0>:ub                   {$14.src}
        mov (8|M0)               r22.0<2>:hf   r9.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r21.1<2>:uw   r10.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r22.1<2>:uw   r11.0<2;1,0>:uw                  {A@1}
        mov (8|M0)               r10.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r11.0<4>:ub   r6.1<4;1,0>:ub                   {I@5}
        mov (8|M0)               r20.0<2>:hf   r4.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r23.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r3.2<4;1,0>:ub                  
        mov (8|M0)               r9.0<2>:hf    r10.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r29.0<2>:hf   r11.0<4;1,0>:ub                  {I@2}
        and (8|M0)               r3.0<1>:d     r15.0<1;1,0>:d    252645135:d               {F@3}
        mov (8|M0)               r23.1<2>:uw   r20.0<2;1,0>:uw                 
        mov (8|M0)               r20.0<4>:ub   r6.3<4;1,0>:ub                  
        mov (8|M0)               r25.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r4.0<4>:ub    r6.2<4;1,0>:ub                  
        mov (8|M0)               r24.0<2>:hf   r7.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r25.1<2>:uw   r29.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r24.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r29.0<4>:ub   r3.3<4;1,0>:ub                   {I@6}
        mov (8|M0)               r9.0<4>:ub    r3.1<4;1,0>:ub                  
        and (8|M0)               r6.0<1>:d     r16.0<1;1,0>:d    252645135:d               {$14.dst}
        mov (8|M0)               r7.0<2>:hf    r20.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r11.0<4>:ub   r3.2<4;1,0>:ub                  
        mov (8|M0)               r26.0<2>:hf   r4.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r4.0<2>:hf    r29.0<4;1,0>:ub                 
        mov (8|M0)               r26.1<2>:uw   r7.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r7.0<4>:ub    r6.1<4;1,0>:ub                   {I@3}
        mov (8|M0)               r27.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r28.0<2>:hf   r11.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r27.1<2>:uw   r10.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r28.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r30.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r6.2<4;1,0>:ub                  
        mov (8|M0)               r20.0<2>:hf   r7.0<4;1,0>:ub                   {I@4}
        and (8|M0)               r3.0<1>:d     r17.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r10.0<4>:ub   r6.3<4;1,0>:ub                  
        and (8|M0)               r6.0<1>:d     r18.0<1;1,0>:d    252645135:d               {F@2}
        sync.nop                             null                             {Compacted,A@5}
// DPAS, column tile 1: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r38:f         null:f            r21:hf            r64.0:hf         {$15}
        mov (8|M0)               r30.1<2>:uw   r20.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r4.0<4>:ub    r3.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r20.0<4>:ub   r3.3<4;1,0>:ub                  
        mov (8|M0)               r10.0<4>:ub   r6.1<4;1,0>:ub                   {A@1}
        mov (8|M0)               r31.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r32.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r3.2<4;1,0>:ub                  
        mov (8|M0)               r29.0<2>:hf   r4.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r31.1<2>:uw   r11.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r9.0<2>:hf    r20.0<4;1,0>:ub                  {I@4}
        and (8|M0)               r3.0<1>:d     r19.0<1;1,0>:d    252645135:d               {F@3}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {A@2}
        mov (8|M0)               r34.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r33.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r4.0<4>:ub    r6.2<4;1,0>:ub                   {F@5}
        mov (8|M0)               r32.1<2>:uw   r29.0<2;1,0>:uw                 
        mov (8|M0)               r34.1<2>:uw   r11.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r33.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r29.0<4>:ub   r6.3<4;1,0>:ub                  
        mov (8|M0)               r11.0<4>:ub   r3.3<4;1,0>:ub                   {I@6}
        mov (8|M0)               r9.0<4>:ub    r3.1<4;1,0>:ub                  
        mov (8|M0)               r10.0<4>:ub   r3.2<4;1,0>:ub                  
        mov (8|M0)               r35.0<2>:hf   r4.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r7.0<2>:hf    r29.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r20.0<2>:hf   r9.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r4.0<2>:hf    r11.0<4;1,0>:ub                 
        mov (8|M0)               r36.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r37.0<2>:hf   r10.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r35.1<2>:uw   r7.0<2;1,0>:uw                   {F@5}
        mov (8|M0)               r36.1<2>:uw   r20.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r37.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r6.0<1>:f     r5.0<1;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 1: the high 16 values, accumulated; then sums += product * d * scale - total * dmin * min.
        dpas.8x8 (8|M0)          r38:f         r38:f             r30:hf            r56.0:hf         {$15}
        mov (8|M0)               r15.0<1>:f    r8.0<1;1,0>:ud                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r77.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r48.0<1;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted,$15.dst}
        mad (8|M0)               acc3.0<1>:f   r49.0<1;0>:f      acc0.0<1;0>:f     r39.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r50.0<1;0>:f      acc0.0<1;0>:f     r40.0<1>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r51.0<1;0>:f      acc0.0<1;0>:f     r41.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r52.0<1;0>:f      acc0.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r53.0<1;0>:f      acc0.0<1;0>:f     r43.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r54.0<1;0>:f      acc0.0<1;0>:f     r44.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r55.0<1;0>:f      acc0.0<1;0>:f     r45.0<1>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r100.0<1>:f     
        mad (8|M0)               r49.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r99.0<1>:f      
        mad (8|M0)               r50.0<1>:f    r13.0<1;0>:f      acc1.0<1;0>:f     r98.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r51.0<1>:f    r14.0<1;0>:f      acc1.0<1;0>:f     r97.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r52.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r96.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r53.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r95.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r54.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r94.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r55.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r90.0<1>:f      
L33800:
        join (8|M0)                          L38432                                
L33816:
(W)     addc (1|M0)              r3.0<1>:ud    r82.0<0;1,0>:ud   0xE00:ud              {AccWrEn,A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add (1|M0)               r3.3<2>:ud    r4.0<0;1,0>:ud    r82.1<0;1,0>:ud  {I@2}
(W)     mov (2|M0)               r5.0<1>:ud    r3.2<1;1,0>:ud                   {I@1}
(W)     addc (1|M0)              r6.0<1>:ud    r5.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r64      r5      null:0  0x0            0x0240E580           {$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud  r5.1<0;1,0>:ud  
(W)     addc (1|M0)              r9.0<1>:ud    r82.0<0;1,0>:ud   0xF00:ud              {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f                    {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:ud    r7.0<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r68      r8      null:0  0x0            0x0240E580           {A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r9.2<2>:d     r9.0<0;1,0>:d                   
(W)     add (1|M0)               r9.3<2>:ud    r10.0<0;1,0>:ud   r82.1<0;1,0>:ud  {I@2}
(W)     mov (8|M0)               r6.0<1>:f     7.826805e-03:f                              
(W)     mov (2|M0)               r4.0<1>:ud    r9.2<1;1,0>:ud                   {I@1}
        mov (8|M0)               r12.0<1>:f    r6.0<0;1,0>:f                    {Compacted,F@1}
(W)     addc (1|M0)              r3.0<1>:ud    r4.0<0;1,0>:ud    0x80:ud              {AccWrEn,I@1}
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r56      r4      null:0  0x0            0x0240E580           {$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud  r4.1<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$0.src}
(W)     mov (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r5.1<1>:ud    r11.0<0;1,0>:ud                  {I@1}
        mov (8|M0)               r13.0<1>:d    r6.1<0;1,0>:d                   
// Block read, half of an A operand of the tile (32 dwords): the low operand, then the high; dword i * 8 + l = entry i's pair l.
(W)     send.ugm (1|M0)          r60      r5      null:0  0x0            0x0240E580           {A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r14.0<1>:d    r6.2<0;1,0>:d                   
        mov (8|M0)               r15.0<1>:d    r6.3<0;1,0>:d                   
        mov (8|M0)               r16.0<1>:d    r6.4<0;1,0>:d                   
        mov (8|M0)               r17.0<1>:d    r6.5<0;1,0>:d                   
        mov (8|M0)               r18.0<1>:d    r6.6<0;1,0>:d                   
        mov (8|M0)               r19.0<1>:d    r6.7<0;1,0>:d                   
        mov (8|M0)               r28.0<1>:f    r6.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r29.0<1>:d    r6.1<0;1,0>:d                   
        mov (8|M0)               r30.0<1>:d    r6.2<0;1,0>:d                   
        mov (8|M0)               r31.0<1>:d    r6.3<0;1,0>:d                   
        mov (8|M0)               r32.0<1>:d    r6.4<0;1,0>:d                   
        mov (8|M0)               r33.0<1>:d    r6.5<0;1,0>:d                   
        mov (8|M0)               r34.0<1>:d    r6.6<0;1,0>:d                   
        mov (8|M0)               r35.0<1>:d    r6.7<0;1,0>:d                   
(W)     mov (2|M0)               r9.0<1>:ud    r2.6<1;1,0>:ud                  
        shr (8|M0)               r4.0<1>:ud    r81.0<1;1,0>:ud   26:w               {$7.src}
        shr (8|M0)               acc0.0<1>:ud  r79.0<1;1,0>:ud   24:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        shr (8|M0)               acc2.0<1>:ud  r80.0<1;1,0>:ud   26:w              
        sync.nop                             null                             {Compacted,$14.src}
        bfn.0xF8 (8|M0)          r5.0<1>:ud    acc0.0<1;0>:ud    r82.2<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r79.0<1;1,0>:ud   28:w              
        bfn.0xEA (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    acc2.0<1;0>:ud    r82.5<0>:ud      {$1.src} // s0|s1&s2
        sync.nop                             null                             {Compacted,$1.dst}
// DPAS: the low 16 activations by ones.
        dpas.8x8 (8|M0)          r20:f         null:f            r12:hf            r64.0:hf         {$0}
        sync.nop                             null                             {Compacted,$0.src}
// Block read, column tile 0: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r10      r9      null:0  0x0            0x0240E580           {$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r18.0<1>:ud   r9.0<0;1,0>:ud    0x80:ud              {AccWrEn}
(W)     add (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud  r9.1<0;1,0>:ud  
        sync.nop                             null                             {Compacted,F@1}
        sync.allwr                           ($0,$14)                
// DPAS: the high 16 by ones, accumulated: each entry's activation sum, for the minimum.
        dpas.8x8 (8|M0)          r20:f         r20:f             r28:hf            r56.0:hf         {$7}
        mov (8|M0)               r95.0<1>:f    r20.0<1;1,0>:f                   {Compacted,$7.dst}
(W)     mov (1|M0)               r20.1<1>:ud   r19.0<0;1,0>:ud                  {A@1}
(W)     mov (1|M0)               r20.0<1>:f    r18.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r94.0<1>:f    r21.0<1;1,0>:f                   {Compacted}
// Block read, column tile 0: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r14      r20     null:0  0x0            0x0240E580           {A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r92.0<1>:f    r22.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r41.0<1>:f    r27.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r45.0<1>:f    r23.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r43.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r42.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r44.0<1>:f    r24.0<1;1,0>:f                   {Compacted}
        shr (8|M0)               r3.0<1>:ud    r11.0<1;1,0>:ud   4:w               {$15.dst}
        shr (8|M0)               r21.0<1>:ud   r10.0<1;1,0>:ud   4:w               {F@7}
        and (8|M0)               r34.0<1>:d    r3.0<1;1,0>:d     252645135:d               {I@2}
        shr (8|M0)               r4.0<1>:ud    r12.0<1;1,0>:ud   4:w              
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    252645135:d               {I@3}
        mov (8|M0)               r10.0<4>:ub   r34.1<4;1,0>:ub                  {I@3}
        mov (8|M0)               r9.0<4>:ub    r21.1<4;1,0>:ub                  {I@2}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {I@2}
        shr (8|M0)               r22.0<1>:ud   r13.0<1;1,0>:ud   4:w               {F@7}
        mov (8|M0)               r12.0<4>:ub   r34.3<4;1,0>:ub                 
        mov (8|M0)               r27.0<2>:hf   r34.0<4;1,0>:ub                 
        mov (8|M0)               r18.0<2>:hf   r9.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r27.1<2>:uw   r11.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r9.0<4>:ub    r34.2<4;1,0>:ub                  {F@1}
        mov (8|M0)               r13.0<2>:hf   r12.0<4;1,0>:ub                  {I@3}
        and (8|M0)               r12.0<1>:d    r22.0<1;1,0>:d    252645135:d               {F@1}
        mov (8|M0)               r28.0<2>:hf   r9.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r20.0<4>:ub   r21.3<4;1,0>:ub                  {$1.src}
        mov (8|M0)               r28.1<2>:uw   r13.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r19.0<4>:ub   r21.2<4;1,0>:ub                 
        mov (8|M0)               r31.0<2>:hf   r12.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r33.0<2>:hf   r20.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r25.0<2>:hf   r21.0<4;1,0>:ub                 
        mov (8|M0)               r26.0<2>:hf   r19.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r25.1<2>:uw   r18.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r26.1<2>:uw   r33.0<2;1,0>:uw                  {F@1}
        shr (8|M0)               r6.0<1>:ud    r14.0<1;1,0>:ud   4:w               {$1.dst}
        and (8|M0)               r14.0<1>:d    r4.0<1;1,0>:d     252645135:d              
        shr (8|M0)               r7.0<1>:ud    r15.0<1;1,0>:ud   4:w              
        mov (8|M0)               r3.0<4>:ub    r14.1<4;1,0>:ub                  {I@2}
        mov (8|M0)               r11.0<4>:ub   r14.3<4;1,0>:ub                 
        mov (8|M0)               r10.0<4>:ub   r14.2<4;1,0>:ub                 
        mov (8|M0)               r15.0<2>:hf   r3.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r9.0<2>:hf    r11.0<4;1,0>:ub                  {I@2}
        and (8|M0)               r11.0<1>:d    r6.0<1;1,0>:d     252645135:d               {F@1}
        mov (8|M0)               r4.0<4>:ub    r12.1<4;1,0>:ub                 
        mov (8|M0)               r29.0<2>:hf   r14.0<4;1,0>:ub                 
        mov (8|M0)               r30.0<2>:hf   r10.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r29.1<2>:uw   r15.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r30.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r15.0<4>:ub   r12.3<4;1,0>:ub                 
        mov (8|M0)               r9.0<4>:ub    r11.1<4;1,0>:ub                  {I@5}
        mov (8|M0)               r13.0<2>:hf   r4.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r3.0<4>:ub    r12.2<4;1,0>:ub                 
        mov (8|M0)               r10.0<2>:hf   r15.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r14.0<2>:hf   r9.0<4;1,0>:ub                   {I@2}
        and (8|M0)               r12.0<1>:d    r7.0<1;1,0>:d     252645135:d              
        shr (8|M0)               r23.0<1>:ud   r16.0<1;1,0>:ud   4:w              
        mov (8|M0)               r31.1<2>:uw   r13.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r13.0<4>:ub   r11.3<4;1,0>:ub                 
        mov (8|M0)               r33.0<2>:hf   r11.0<4;1,0>:ub                 
        mov (8|M0)               r4.0<4>:ub    r11.2<4;1,0>:ub                 
        mov (8|M0)               r32.0<2>:hf   r3.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r33.1<2>:uw   r14.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r32.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r14.0<4>:ub   r12.3<4;1,0>:ub                  {I@7}
        and (8|M0)               r11.0<1>:d    r23.0<1;1,0>:d    252645135:d               {I@7}
        mov (8|M0)               r3.0<2>:hf    r13.0<4;1,0>:ub                  {I@6}
        shr (8|M0)               r24.0<1>:ud   r17.0<1;1,0>:ud   4:w              
        mov (8|M0)               r34.0<2>:hf   r4.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r4.0<2>:hf    r14.0<4;1,0>:ub                  {I@3}
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 0: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r14:f         null:f            r25:hf            r64.0:hf         {$7}
        mov (8|M0)               r6.0<4>:ub    r12.1<4;1,0>:ub                 
        mov (8|M0)               r34.1<2>:uw   r3.0<2;1,0>:uw                  
        mov (8|M0)               r3.0<4>:ub    r11.1<4;1,0>:ub                 
        mov (8|M0)               r35.0<2>:hf   r12.0<4;1,0>:ub                 
        mov (8|M0)               r9.0<4>:ub    r12.2<4;1,0>:ub                 
        mov (8|M0)               r10.0<2>:hf   r6.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r7.0<2>:hf    r3.0<4;1,0>:ub                   {I@2}
        and (8|M0)               r12.0<1>:d    r24.0<1;1,0>:d    252645135:d               {F@3}
        mov (8|M0)               r37.0<2>:hf   r11.0<4;1,0>:ub                 
        mov (8|M0)               r36.0<2>:hf   r9.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r6.0<4>:ub    r11.2<4;1,0>:ub                  {F@4}
        mov (8|M0)               r35.1<2>:uw   r10.0<2;1,0>:uw                 
        mov (8|M0)               r37.1<2>:uw   r7.0<2;1,0>:uw                   {A@2}
        mov (8|M0)               r36.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r10.0<4>:ub   r11.3<4;1,0>:ub                 
        mov (8|M0)               r7.0<4>:ub    r12.3<4;1,0>:ub                  {I@6}
        mov (8|M0)               r4.0<4>:ub    r12.1<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r12.2<4;1,0>:ub                 
        mov (8|M0)               r38.0<2>:hf   r6.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r9.0<2>:hf    r10.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r13.0<2>:hf   r4.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r6.0<2>:hf    r7.0<4;1,0>:ub                  
        mov (8|M0)               r39.0<2>:hf   r12.0<4;1,0>:ub                 
        mov (8|M0)               r40.0<2>:hf   r3.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r38.1<2>:uw   r9.0<2;1,0>:uw                   {F@5}
        mov (8|M0)               r39.1<2>:uw   r13.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r40.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.0<1>:f     r5.0<1;1,0>:ud                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 0: the high 16 values, accumulated; then sums += product * d * scale - total * dmin * min.
        dpas.8x8 (8|M0)          r14:f         r14:f             r33:hf            r56.0:hf         {$7}
        mov (8|M0)               r22.0<1>:f    r8.0<1;1,0>:ud                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r73.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r46.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r89.0<1;0>:f      acc0.0<1;0>:f     r14.0<1>:f       {Compacted,$7.dst}
        mad (8|M0)               acc3.0<1>:f   r88.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r87.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r85.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r84.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r83.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r47.0<1;0>:f      acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r95.0<1>:f      
        mad (8|M0)               r89.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r94.0<1>:f      
        mad (8|M0)               r88.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r92.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r87.0<1>:f    r13.0<1;0>:f      acc1.0<1;0>:f     r45.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r86.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r44.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r85.0<1>:f    r12.0<1;0>:f      acc1.0<1;0>:f     r43.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r84.0<1>:f    r7.0<1;0>:f       acc1.0<1;0>:f     r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r83.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r41.0<1>:f      
// Skip column tile 1 past n.
(~f0.0) goto (8|M0)                          L38304                  L38304                
L36408:
(W)     addc (1|M0)              r9.0<1>:ud    r91.0<0;1,0>:ud   0x380:ud              {AccWrEn,A@1}
        shr (8|M0)               r4.0<1>:ud    r76.0<1;1,0>:ud   26:w               {$12.dst}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r9.2<2>:d     r9.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r9.3<2>:ud    r10.0<0;1,0>:ud   r2.0<0;1,0>:ud   {Compacted,I@2}
        shr (8|M0)               r3.0<1>:ud    r74.0<1;1,0>:ud   24:w               {$11.dst}
(W)     mov (2|M0)               r11.0<1>:ud   r9.2<1;1,0>:ud                   {I@2}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted}
// Block read, column tile 1: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r12      r11     null:0  0x0            0x0240E580           {A@2,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r20.0<1>:ud   r11.0<0;1,0>:ud   0x80:ud              {AccWrEn}
        bfn.0xF8 (8|M0)          r5.0<1>:ud    r3.0<1;0>:ud      r82.2<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
(W)     add (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud  r11.1<0;1,0>:ud 
(W)     mov (1|M0)               r3.0<1>:f     r20.0<0;1,0>:f                   {Compacted,A@2}
(W)     mov (1|M0)               r3.1<1>:ud    r21.0<0;1,0>:ud                  {I@1}
        shr (8|M0)               acc0.0<1>:ud  r74.0<1;1,0>:ud   28:w              
// Block read, column tile 1: half of the sub-block pair's 8 nibble words per row (32 dwords).
(W)     send.ugm (1|M0)          r16      r3      null:0  0x0            0x0240E580           {A@1,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        shr (8|M0)               acc2.0<1>:ud  r75.0<1;1,0>:ud   26:w               {$13.dst}
        bfn.0xEA (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    acc2.0<1;0>:ud    r82.5<0>:ud      // s0|s1&s2
        shr (8|M0)               r4.0<1>:ud    r12.0<1;1,0>:ud   4:w               {$14.dst}
        shr (8|M0)               r6.0<1>:ud    r13.0<1;1,0>:ud   4:w              
        shr (8|M0)               r7.0<1>:ud    r14.0<1;1,0>:ud   4:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     252645135:d               {I@3}
        and (8|M0)               r34.0<1>:d    r6.0<1;1,0>:d     252645135:d               {I@3}
        mov (8|M0)               r25.0<2>:hf   r4.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r11.0<4>:ub   r4.1<4;1,0>:ub                  
        mov (8|M0)               r3.0<4>:ub    r4.2<4;1,0>:ub                   {$15.src}
        mov (8|M0)               r21.0<4>:ub   r4.3<4;1,0>:ub                  
        and (8|M0)               r4.0<1>:d     r7.0<1;1,0>:d     252645135:d               {F@1}
        shr (8|M0)               r10.0<1>:ud   r15.0<1;1,0>:ud   4:w              
        mov (8|M0)               r12.0<4>:ub   r34.1<4;1,0>:ub                  {I@6}
        mov (8|M0)               r14.0<4>:ub   r34.3<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r4.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r26.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r13.0<2>:hf   r12.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r3.0<2>:hf    r14.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r15.0<2>:hf   r6.0<4;1,0>:ub                   {I@1}
        and (8|M0)               r14.0<1>:d    r10.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r20.0<2>:hf   r11.0<4;1,0>:ub                 
        mov (8|M0)               r11.0<4>:ub   r34.2<4;1,0>:ub                  {F@1}
        mov (8|M0)               r27.0<2>:hf   r34.0<4;1,0>:ub                 
        shr (8|M0)               r9.0<1>:ud    r17.0<1;1,0>:ud   4:w               {$15.dst}
        mov (8|M0)               r29.0<2>:hf   r4.0<4;1,0>:ub                  
        mov (8|M0)               r12.0<4>:ub   r4.2<4;1,0>:ub                  
        mov (8|M0)               r27.1<2>:uw   r13.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r29.1<2>:uw   r15.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r13.0<4>:ub   r4.3<4;1,0>:ub                  
        mov (8|M0)               r15.0<4>:ub   r14.3<4;1,0>:ub                  {I@7}
        shr (8|M0)               r22.0<1>:ud   r16.0<1;1,0>:ud   4:w              
        mov (8|M0)               r28.0<2>:hf   r11.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r28.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r3.0<4>:ub    r14.1<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r14.2<4;1,0>:ub                 
        mov (8|M0)               r30.0<2>:hf   r12.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r11.0<2>:hf   r13.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r12.0<2>:hf   r15.0<4;1,0>:ub                  {I@5}
        and (8|M0)               r13.0<1>:d    r9.0<1;1,0>:d     252645135:d               {F@2}
        and (8|M0)               r4.0<1>:d     r22.0<1;1,0>:d    252645135:d               {I@5}
        mov (8|M0)               r7.0<2>:hf    r3.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r33.0<2>:hf   r21.0<4;1,0>:ub                 
        mov (8|M0)               r32.0<2>:hf   r6.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r32.1<2>:uw   r12.0<2;1,0>:uw                  {A@1}
        mov (8|M0)               r12.0<4>:ub   r13.1<4;1,0>:ub                  {I@3}
        shr (8|M0)               r23.0<1>:ud   r18.0<1;1,0>:ud   4:w              
        mov (8|M0)               r31.0<2>:hf   r14.0<4;1,0>:ub                 
        mov (8|M0)               r10.0<4>:ub   r4.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r31.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r7.0<4>:ub    r4.3<4;1,0>:ub                  
        mov (8|M0)               r25.1<2>:uw   r20.0<2;1,0>:uw                 
        mov (8|M0)               r30.1<2>:uw   r11.0<2;1,0>:uw                 
        mov (8|M0)               r26.1<2>:uw   r33.0<2;1,0>:uw                 
        mov (8|M0)               r14.0<2>:hf   r12.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r3.0<4>:ub    r4.2<4;1,0>:ub                  
        mov (8|M0)               r6.0<2>:hf    r7.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r33.0<2>:hf   r4.0<4;1,0>:ub                   {I@2}
        and (8|M0)               r4.0<1>:d     r23.0<1;1,0>:d    252645135:d               {F@1}
        shr (8|M0)               r24.0<1>:ud   r19.0<1;1,0>:ud   4:w              
        mov (8|M0)               r35.0<2>:hf   r13.0<4;1,0>:ub                 
        mov (8|M0)               r35.1<2>:uw   r14.0<2;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,I@1}
// DPAS, column tile 1: the low 16 values, from zero.
        dpas.8x8 (8|M0)          r14:f         null:f            r25:hf            r64.0:hf         {$0}
        mov (8|M0)               r34.0<2>:hf   r3.0<4;1,0>:ub                  
        mov (8|M0)               r33.1<2>:uw   r11.0<2;1,0>:uw                 
        mov (8|M0)               r34.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r11.0<4>:ub   r13.3<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r4.1<4;1,0>:ub                  
        mov (8|M0)               r10.0<4>:ub   r13.2<4;1,0>:ub                 
        mov (8|M0)               r3.0<2>:hf    r11.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@2}
        and (8|M0)               r11.0<1>:d    r24.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r37.0<2>:hf   r4.0<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r4.2<4;1,0>:ub                  
        mov (8|M0)               r12.0<4>:ub   r4.3<4;1,0>:ub                  
        mov (8|M0)               r36.0<2>:hf   r10.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r37.1<2>:uw   r7.0<2;1,0>:uw                   {A@2}
        mov (8|M0)               r36.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r7.0<4>:ub    r11.3<4;1,0>:ub                  {I@5}
        mov (8|M0)               r3.0<4>:ub    r11.1<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r11.2<4;1,0>:ub                 
        mov (8|M0)               r38.0<2>:hf   r9.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r10.0<2>:hf   r12.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r13.0<2>:hf   r3.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r9.0<2>:hf    r7.0<4;1,0>:ub                  
        mov (8|M0)               r39.0<2>:hf   r11.0<4;1,0>:ub                 
        mov (8|M0)               r40.0<2>:hf   r6.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r38.1<2>:uw   r10.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r39.1<2>:uw   r13.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r40.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r4.0<1>:f     r5.0<1;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// DPAS, column tile 1: the high 16 values, accumulated; then sums += product * d * scale - total * dmin * min.
        dpas.8x8 (8|M0)          r14:f         r14:f             r33:hf            r56.0:hf         {$0}
        mov (8|M0)               r23.0<1>:f    r8.0<1;1,0>:ud                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   -r77.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r48.0<1;0>:f      acc0.0<1;0>:f     r14.0<1>:f       {Compacted,$0.dst}
        mad (8|M0)               acc3.0<1>:f   r49.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r50.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r51.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               r6.0<1>:f     r52.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r53.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r54.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r55.0<1;0>:f      acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r95.0<1>:f      
        mad (8|M0)               r49.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r94.0<1>:f      
        mad (8|M0)               r50.0<1>:f    r13.0<1;0>:f      acc1.0<1;0>:f     r92.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r51.0<1>:f    r22.0<1;0>:f      acc1.0<1;0>:f     r45.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r52.0<1>:f    r6.0<1;0>:f       acc1.0<1;0>:f     r44.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r53.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r43.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r54.0<1>:f    r7.0<1;0>:f       acc1.0<1;0>:f     r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r55.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r41.0<1>:f      
L38304:
        join (8|M0)                          L38432                                
L38320:
(W)     add (1|M0)               r82.3<1>:d    r82.3<0;1,0>:d    1:w               {Compacted}
(W)     addc (1|M0)              r2.0<1>:ud    r82.0<0;1,0>:ud   0x1000:ud              {AccWrEn,A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r82.3<0;1,0>:ud   r82.6<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r82.1<1>:ud   r3.0<0;1,0>:ud    r82.1<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L38432                  L38432                
L38400:
(W)     mov (1|M0)               r82.0<1>:d    r2.0<0;1,0>:d                   
// Next block.
(W)     jmpi                                 L2536                                
L38432:
        join (8|M0)                          L41640                                
L38448:
        mov (8|M0)               r16.0<1>:d    r93.0<1;1,0>:uw                 
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r102.0<0;1,0>:d   r82.7<0;1,0>:d  
        add (8|M0)               r4.0<1>:d     r91.1<0;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r102.0<0;1,0>:d   r82.7<0;1,0>:d  
(~f1.1) cmp (8|M0)    (ge)f1.1   null<1>:ud    r4.0<1;1,0>:ud    r2.5<0;1,0>:ud   {I@2}
// Store the 16 sums at y[id * n + row] for the live entries, column tile 0 then 1.
(f1.1)  goto (8|M0)                          L40008                  L40008                
L38536:
        shl (8|M0)               r3.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r15.0<1>:ud   r3.0<1;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r82.4<0;1,0>:ud   0x1:uw             
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r2.3<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r110.0<0;1,0>:uw {$2.dst}
(W)     mach (1|M0)              r6.0<1>:ud    r2.5<0;1,0>:ud    r110.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r7.1<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.7<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud    30:w              
        addc (8|M0)              r9.0<1>:ud    r15.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r7.1<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r14.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r9.0<1;1,0>:d                   
// Store y[id * n + row] for one live entry (lane = row).
        send.ugm (8|M0)          null     r12     r90:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L40008                  L40008                
L38760:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r109.0<0;1,0>:uw {$3.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r109.0<0;1,0>:ud {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r82.4<0;1,0>:d    2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r15.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r14.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[id * n + row] for one live entry (lane = row).
        send.ugm (8|M0)          null     r10     r89:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L40008                  L40008                
L38936:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r108.0<0;1,0>:uw {$4.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r108.0<0;1,0>:ud {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r82.4<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r15.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r14.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[id * n + row] for one live entry (lane = row).
        send.ugm (8|M0)          null     r10     r88:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L40008                  L40008                
L39120:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r107.0<0;1,0>:uw {$6.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r107.0<0;1,0>:ud {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r82.4<0;1,0>:d    4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r15.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r14.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[id * n + row] for one live entry (lane = row).
        send.ugm (8|M0)          null     r10     r87:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L40008                  L40008                
L39304:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r106.0<0;1,0>:uw {$8.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r106.0<0;1,0>:ud {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.4<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r15.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r14.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[id * n + row] for one live entry (lane = row).
        send.ugm (8|M0)          null     r10     r86:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L40008                  L40008                
L39488:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r105.0<0;1,0>:uw {$5.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r105.0<0;1,0>:ud {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r82.4<0;1,0>:d    6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r15.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r14.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[id * n + row] for one live entry (lane = row).
        send.ugm (8|M0)          null     r10     r85:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L40008                  L40008                
L39672:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r104.0<0;1,0>:uw {$9.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r104.0<0;1,0>:ud {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r82.4<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r15.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r14.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[id * n + row] for one live entry (lane = row).
        send.ugm (8|M0)          null     r10     r84:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L40008                  L40008                
L39856:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r103.0<0;1,0>:uw {$10.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r103.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r15.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r14.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[id * n + row] for one live entry (lane = row).
        send.ugm (8|M0)          null     r10     r83:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
L40008:
        join (8|M0)                          L41640                                
L40024:
(W)     or (1|M0)                r2.7<1>:d     r91.1<0;1,0>:d    8:w              
(W)     mov (1|M0)               r3.0<1>:hf    0x1:hf                             
        add (8|M0)               r6.0<1>:d     r2.7<0;1,0>:d     r16.0<1;1,0>:d   {Compacted,I@1}
(f0.0)  sel (8|M0)               r5.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw              {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r6.0<1;1,0>:ud    r2.5<0;1,0>:ud   {I@2}
(f1.0)  sel (8|M0)               r4.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw             
        or (8|M0)     (ne)f1.0   null<1>:uw    r4.0<1;1,0>:uw    r5.0<1;1,0>:uw   {I@1}
(f1.0)  goto (8|M0)                          L41640                  L41640                
L40144:
        shl (8|M0)               r3.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r6.0<1;1,0>:ud    30:w              
        addc (8|M0)              r15.0<1>:ud   r3.0<1;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.4<0;1,0>:ud   0x1:uw             
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r2.3<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r110.0<0;1,0>:uw {$2.dst}
(W)     mach (1|M0)              r6.0<1>:ud    r2.5<0;1,0>:ud    r110.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r7.1<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.7<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud    30:w              
        addc (8|M0)              r9.0<1>:ud    r15.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r7.1<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
        sync.allrd                           ($0,$2,$12,$13,$14,$15)                
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$7.src}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r14.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r9.0<1;1,0>:d                   
// Store y[id * n + row] for one live entry (lane = row).
        send.ugm (8|M0)          null     r12     r48:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L41640                  L41640                
L40392:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r109.0<0;1,0>:uw {$3.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r109.0<0;1,0>:ud {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r82.4<0;1,0>:d    2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r15.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r14.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[id * n + row] for one live entry (lane = row).
        send.ugm (8|M0)          null     r10     r49:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L41640                  L41640                
L40568:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r108.0<0;1,0>:uw {$4.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r108.0<0;1,0>:ud {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r82.4<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r15.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r14.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[id * n + row] for one live entry (lane = row).
        send.ugm (8|M0)          null     r10     r50:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L41640                  L41640                
L40752:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r107.0<0;1,0>:uw {$6.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r107.0<0;1,0>:ud {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r82.4<0;1,0>:d    4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r15.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r14.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[id * n + row] for one live entry (lane = row).
        send.ugm (8|M0)          null     r10     r51:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L41640                  L41640                
L40936:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r106.0<0;1,0>:uw {$8.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r106.0<0;1,0>:ud {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r82.4<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r15.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r14.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[id * n + row] for one live entry (lane = row).
        send.ugm (8|M0)          null     r10     r52:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L41640                  L41640                
L41120:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r105.0<0;1,0>:uw {$5.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r105.0<0;1,0>:ud {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r82.4<0;1,0>:d    6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r15.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r14.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[id * n + row] for one live entry (lane = row).
        send.ugm (8|M0)          null     r10     r53:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L41640                  L41640                
L41304:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r104.0<0;1,0>:uw {$9.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r104.0<0;1,0>:ud {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r82.4<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r15.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r14.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[id * n + row] for one live entry (lane = row).
        send.ugm (8|M0)          null     r10     r54:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L41640                  L41640                
L41488:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r103.0<0;1,0>:uw {$10.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.5<0;1,0>:ud    r103.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r15.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r14.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[id * n + row] for one live entry (lane = row).
        send.ugm (8|M0)          null     r10     r55:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
L41640:
        join (8|M0)                          L41656                                
L41656:
(W)     mov (8|M0)               r127.0<1>:f   r72.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L41680:
(W)     mov (16|M0)              null<1>:ud    0x51FBA00C:ud                             
(W)     mov (16|M0)              null<1>:ud    0x80BF4684:ud                             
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
