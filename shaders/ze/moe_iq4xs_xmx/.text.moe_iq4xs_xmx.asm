// moe_iq4xs_xmx(words, weights, counts, order, y, m, k, n, used, capacity): grouped IQ4_XS expert products
// on int8 activations. SIMD8; one thread takes eight tokens of one expert's list and 16 output rows
// (lane = row, two column tiles). Baseline moe_iq4xs_xmx.cl.
// Registers: lists and activations are addressed per token (ids[i] / used); the eight list entries and
// their row pointers are uniform; the A operand (r43 at the dpas) is word `lane` of the block of each of
// the eight tokens; the B operand (r96) is this lane's row of 32 weights decoded to int8; the int32
// product (r16) is scaled by activation scale x weight scale into 16 float sums per lane.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Load the arguments.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r39.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r41.0<1>:d    r39.7<0;1,0>:d                   {A@1}
(W)     shl (1|M0)               r2.7<1>:d     r39.6<0;1,0>:d    7:w               {$0.dst}
(W)     shl (1|M0)               r4.0<1>:d     r41.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r41.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r4.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r3.0<1>:d     r39.8<0;1,0>:ub   4:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r6.0<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r41.2<1>:d    r2.7<0;1,0>:d     r3.0<0;1,0>:d   
// Load counts[expert], one dword.
(W)     send.ugm (1|M0)          r51      r8      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r41.2<0;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
(W)     shl (1|M0)               r41.1<1>:d    r39.1<0;1,0>:d    3:w               {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
(W&f1.1) cmp (8|M0)   (lt)f1.1   null<1>:ud    r41.1<0;1,0>:ud   r51.0<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L25280                  L25280                
L312:
(W)     add (1|M0)               r41.3<1>:d    r51.0<0;1,0>:d    -r41.1<0;1,0>:d 
(W)     mul (1|M0)               acc0.0<1>:d   r41.0<0;1,0>:d    r2.12<0;1,0>:uw  {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r2.7<1>:ud    r41.3<0;1,0>:ud   0x8:uw              {I@2}
(W)     mach (1|M0)              r3.0<1>:d     r41.0<0;1,0>:d    r2.6<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r4.1<1>:d     r2.7<0;1,0>:d     -1:w               {I@2}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r41.1<0;1,0>:d   {Compacted,I@2}
(W)     cmp (1|M0)    (ne)f0.1   r9.0<1>:d     r4.1<0;1,0>:d     0:w               {I@2}
(W)     shl (1|M0)               r4.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r2.7<1>:ud    r4.1<0;1,0>:ud    0x2:uw             
(W)     addc (1|M0)              r5.0<1>:ud    r4.2<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r10.0<1>:d    r4.0<0;1,0>:d     -r9.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r4.2<1>:d     r4.0<0;1,0>:d     r2.7<0;1,0>:d    {I@3}
(W)     shl (1|M0)               r10.1<1>:d    r10.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r10.1<0;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r3.0<1>:ud    r10.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r4.3<1>:d     r4.2<0;1,0>:d     2:w              
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r6.0<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     add3 (1|M0)              r14.1<2>:ud   r12.0<0;0>:ud     r3.0<0;0>:ud      r1.7<0>:ud       {I@2}
(W)     addc (1|M0)              r5.0<1>:ud    r4.3<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,F@1}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r4.1<0;1,0>:ud    0x3:uw             
(W)     sel (1|M0)    (lt)f0.0   r2.7<1>:ud    r4.1<0;1,0>:ud    0x4:uw             
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r6.0<0;0>:ud      r1.7<0>:ud       {I@5}
(W)     add (1|M0)               r9.0<1>:d     r4.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
(W)     shr (1|M0)               r6.0<1>:ud    r4.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// Load an entry of the expert's list, order[expert * capacity + base + i], one dword.
(W)     send.ugm (1|M0)          r53      r8      null:0  0x0            0x02108580           {A@4,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shl (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r4.2<1>:d     r4.0<0;1,0>:d     r2.7<0;1,0>:d   
        sync.nop                             null                             {Compacted,$2.src}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r6.0<0;0>:ud      r1.7<0>:ud       {I@3}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r4.1<0;1,0>:ud    0x5:uw             
(W)     mov (1|M0)               r14.0<2>:f    r11.0<0;1,0>:f                   {Compacted}
(W)     shr (1|M0)               r10.0<1>:ud   r9.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r4.3<1>:d     r4.2<0;1,0>:d     2:w               {I@4}
(W)     addc (1|M0)              r11.0<1>:ud   r9.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,F@1}
(W)     add (1|M0)               r9.0<1>:d     r4.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@4}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r4.3<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@4}
(W)     shl (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@3}
// Load an entry of the expert's list, order[expert * capacity + base + i], one dword.
(W)     send.ugm (1|M0)          r54      r14     null:0  0x0            0x02108580           {$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r2.7<1>:ud    r4.1<0;1,0>:ud    0x6:uw             
(W)     mov (1|M0)               r14.0<2>:f    r11.0<0;1,0>:f                   {Compacted,$3.src}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@2}
(W)     addc (1|M0)              r11.0<1>:ud   r9.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,A@1}
// Load an entry of the expert's list, order[expert * capacity + base + i], one dword.
(W)     send.ugm (1|M0)          r55      r8      null:0  0x0            0x02108580           {$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add3 (1|M0)              r14.1<2>:ud   r12.0<0;0>:ud     r10.0<0;0>:ud     r1.7<0>:ud      
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,$4.src}
(W)     shr (1|M0)               r10.0<1>:ud   r9.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r4.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,A@1}
(W)     sel (1|M0)    (lt)f0.0   r9.0<1>:ud    r4.1<0;1,0>:ud    0x7:uw             
// Load an entry of the expert's list, order[expert * capacity + base + i], one dword.
(W)     send.ugm (1|M0)          r56      r14     null:0  0x0            0x02108580           {A@5,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shr (1|M0)               r6.0<1>:ud    r4.2<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add3 (1|M0)              r14.1<2>:ud   r12.0<0;0>:ud     r10.0<0;0>:ud     r1.7<0>:ud       {$5.src}
(W)     add (1|M0)               r10.0<1>:d    r4.0<0;1,0>:d     r9.0<0;1,0>:d    {Compacted,I@4}
(W)     add3 (1|M0)              r8.1<2>:ud    r5.0<0;0>:ud      r6.0<0;0>:ud      r1.7<0>:ud       {I@4}
(W)     addc (1|M0)              r5.0<1>:ud    r3.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@4}
(W)     shl (1|M0)               r10.1<1>:d    r10.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r12.0<1>:ud   r10.1<0;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r14.0<2>:f    r11.0<0;1,0>:f                   {Compacted}
(W)     shr (1|M0)               r6.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shr (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:ud   30:w               {F@1}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// Load an entry of the expert's list, order[expert * capacity + base + i], one dword.
(W)     send.ugm (1|M0)          r57      r8      null:0  0x0            0x02108580           {$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// Load an entry of the expert's list, order[expert * capacity + base + i], one dword.
(W)     send.ugm (1|M0)          r58      r14     null:0  0x0            0x02108580           {$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$6.src}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r6.0<0;0>:ud      r1.7<0>:ud       {I@3}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
(W)     add3 (1|M0)              r14.1<2>:ud   r13.0<0;0>:ud     r11.0<0;0>:ud     r1.7<0>:ud       {I@2}
(W)     mov (1|M0)               r14.0<2>:f    r12.0<0;1,0>:f                   {Compacted}
// Load an entry of the expert's list, order[expert * capacity + base + i], one dword.
(W)     send.ugm (1|M0)          r59      r8      null:0  0x0            0x02108580           {A@2,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// Load an entry of the expert's list, order[expert * capacity + base + i], one dword.
(W)     send.ugm (1|M0)          r60      r14     null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shr (1|M0)               r41.4<1>:ud   r2.3<0;1,0>:ud    5:w              
(W)     mov (8|M0)               r52.0<1>:w    0x76543210:v                              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r41.4<0;1,0>:d    0:w               {I@2}
        mov (8|M0)               r61.0<1>:d    r52.0<1;1,0>:uw                  {I@2}
(~f1.1) goto (8|M0)                          L1600                  L1600                
L1392:
        mov (8|M0)               r62.0<1>:ud   0x0:ud                             
        mov (8|M0)               r63.0<1>:ud   0x0:ud                             
        mov (8|M0)               r64.0<1>:ud   0x0:ud                             
        mov (8|M0)               r65.0<1>:ud   0x0:ud                             
        mov (8|M0)               r66.0<1>:ud   0x0:ud                             
        mov (8|M0)               r72.0<1>:ud   0x0:ud                             
        mov (8|M0)               r67.0<1>:ud   0x0:ud                             
        mov (8|M0)               r76.0<1>:ud   0x0:ud                             
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1600                  L20592                
L1600:
        join (8|M0)                          L20592                                
L1616:
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r41.8<0;1,0>:uw 
(W)     mach (1|M0)              r78.0<1>:d    r2.2<0;1,0>:d     r41.4<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:ud  r41.0<0;1,0>:ud   r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r41.0<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.5<0;1,0>:d     0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r41.5<1>:ud   r2.3<0;1,0>:ud    2:w              
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r41.2<0;1,0>:ud  {AccWrEn,I@2}
        mov (8|M0)               r82.0<1>:d    r52.0<1;1,0>:uw                 
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r79.0<1>:ud   r5.0<0;1,0>:ud    r61.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r2.7<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@2}
        add (8|M0)               r80.0<1>:ud   acc0.0<1;1,0>:ud  r2.7<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L1840                  L1840                
L1808:
(W)     mov (1|M0)               r41.6<1>:d    -1:w                              
        goto (8|M0)                          L1840                  L2224                
L1840:
        join (8|M0)                          L2224                                
L1856:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.5<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$10}
(W)     mov (1|M0)               r3.2<1>:f     r53.0<0;1,0>:ud                  {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r3.3<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r3.2<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.5<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r53.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r8.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r6.1<1>:f     r6.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.7<1>:f     r3.2<0;0>:f       r6.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r7.0<1>:f     r8.1<0;0>:f       r6.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r2.7<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r6.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r2.10<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r12.0<1>:d    r11.1<0;1,0>:d    r2.5<0;1,0>:d   
(W)     add (1|M0)               r13.0<1>:d    r53.0<0;1,0>:d    -r12.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.0   r16.0<1>:ud   r13.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r41.6<1>:d    r11.0<0;0>:d      r6.0<0;0>:d       -r16.0<0>:d      {I@1}
L2224:
        join (8|M0)                          L20592                                
L2240:
(W)     mul (1|M0)               acc0.0<1>:d   r41.6<0;1,0>:d    r41.10<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r81.0<1>:d    r41.6<0;1,0>:d    r41.5<0;1,0>:d  
(~f0.1) goto (8|M0)                          L2320                  L2320                
L2288:
(W)     mov (1|M0)               r41.7<1>:d    -1:w                              
        goto (8|M0)                          L2320                  L2704                
L2320:
        join (8|M0)                          L2704                                
L2336:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.5<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$11}
(W)     mov (1|M0)               r3.2<1>:f     r54.0<0;1,0>:ud                  {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r3.3<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r3.2<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.5<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r54.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r8.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r6.1<1>:f     r6.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.7<1>:f     r3.2<0;0>:f       r6.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r7.0<1>:f     r8.1<0;0>:f       r6.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r2.7<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r6.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r2.10<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r12.0<1>:d    r11.1<0;1,0>:d    r2.5<0;1,0>:d   
(W)     add (1|M0)               r13.0<1>:d    r54.0<0;1,0>:d    -r12.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.0   r16.0<1>:ud   r13.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r41.7<1>:d    r11.0<0;0>:d      r6.0<0;0>:d       -r16.0<0>:d      {I@1}
L2704:
        join (8|M0)                          L20592                                
L2720:
(W)     mul (1|M0)               acc0.0<1>:d   r41.7<0;1,0>:d    r41.10<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r83.0<1>:d    r41.7<0;1,0>:d    r41.5<0;1,0>:d  
(~f0.1) goto (8|M0)                          L2800                  L2800                
L2768:
(W)     mov (1|M0)               r51.1<1>:d    -1:w                              
        goto (8|M0)                          L2800                  L3184                
L2800:
        join (8|M0)                          L3184                                
L2816:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.5<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$12}
(W)     mov (1|M0)               r3.2<1>:f     r55.0<0;1,0>:ud                  {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r3.3<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r3.2<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.5<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r55.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r8.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r6.1<1>:f     r6.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.7<1>:f     r3.2<0;0>:f       r6.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r7.0<1>:f     r8.1<0;0>:f       r6.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r2.7<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r6.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r2.10<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r12.0<1>:d    r11.1<0;1,0>:d    r2.5<0;1,0>:d   
(W)     add (1|M0)               r13.0<1>:d    r55.0<0;1,0>:d    -r12.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.1   r16.0<1>:ud   r13.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r51.1<1>:d    r11.0<0;0>:d      r6.0<0;0>:d       -r16.0<0>:d      {I@1}
L3184:
        join (8|M0)                          L20592                                
L3200:
(W)     mul (1|M0)               acc0.0<1>:d   r51.1<0;1,0>:d    r41.10<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r84.0<1>:d    r51.1<0;1,0>:d    r41.5<0;1,0>:d  
(~f0.1) goto (8|M0)                          L3280                  L3280                
L3248:
(W)     mov (1|M0)               r51.2<1>:d    -1:w                              
        goto (8|M0)                          L3280                  L3664                
L3280:
        join (8|M0)                          L3664                                
L3296:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.5<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$13}
(W)     mov (1|M0)               r3.2<1>:f     r56.0<0;1,0>:ud                  {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r3.3<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r3.2<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.5<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r56.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r8.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r6.1<1>:f     r6.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.7<1>:f     r3.2<0;0>:f       r6.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r7.0<1>:f     r8.1<0;0>:f       r6.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r2.7<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r6.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r2.10<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r12.0<1>:d    r11.1<0;1,0>:d    r2.5<0;1,0>:d   
(W)     add (1|M0)               r13.0<1>:d    r56.0<0;1,0>:d    -r12.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.0   r16.0<1>:ud   r13.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r51.2<1>:d    r11.0<0;0>:d      r6.0<0;0>:d       -r16.0<0>:d      {I@1}
L3664:
        join (8|M0)                          L20592                                
L3680:
(W)     mul (1|M0)               acc0.0<1>:d   r51.2<0;1,0>:d    r41.10<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r85.0<1>:d    r51.2<0;1,0>:d    r41.5<0;1,0>:d  
(~f0.1) goto (8|M0)                          L3760                  L3760                
L3728:
(W)     mov (1|M0)               r51.3<1>:d    -1:w                              
        goto (8|M0)                          L3760                  L4144                
L3760:
        join (8|M0)                          L4144                                
L3776:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.5<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$14}
(W)     mov (1|M0)               r3.2<1>:f     r57.0<0;1,0>:ud                  {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r3.3<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r3.2<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.5<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r57.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r8.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r6.1<1>:f     r6.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.7<1>:f     r3.2<0;0>:f       r6.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r7.0<1>:f     r8.1<0;0>:f       r6.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r2.7<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r6.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r2.10<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r12.0<1>:d    r11.1<0;1,0>:d    r2.5<0;1,0>:d   
(W)     add (1|M0)               r13.0<1>:d    r57.0<0;1,0>:d    -r12.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.0   r16.0<1>:ud   r13.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r51.3<1>:d    r11.0<0;0>:d      r6.0<0;0>:d       -r16.0<0>:d      {I@1}
L4144:
        join (8|M0)                          L20592                                
L4160:
(W)     mul (1|M0)               acc0.0<1>:d   r51.3<0;1,0>:d    r41.10<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r86.0<1>:d    r51.3<0;1,0>:d    r41.5<0;1,0>:d  
(~f0.1) goto (8|M0)                          L4240                  L4240                
L4208:
(W)     mov (1|M0)               r51.4<1>:d    -1:w                              
        goto (8|M0)                          L4240                  L4624                
L4240:
        join (8|M0)                          L4624                                
L4256:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.5<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$15}
(W)     mov (1|M0)               r3.2<1>:f     r58.0<0;1,0>:ud                  {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r3.3<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r3.2<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.5<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r58.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r8.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r6.1<1>:f     r6.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.7<1>:f     r3.2<0;0>:f       r6.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r7.0<1>:f     r8.1<0;0>:f       r6.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r2.7<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r6.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r2.10<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r12.0<1>:d    r11.1<0;1,0>:d    r2.5<0;1,0>:d   
(W)     add (1|M0)               r13.0<1>:d    r58.0<0;1,0>:d    -r12.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.1   r16.0<1>:ud   r13.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r51.4<1>:d    r11.0<0;0>:d      r6.0<0;0>:d       -r16.0<0>:d      {I@1}
L4624:
        join (8|M0)                          L20592                                
L4640:
(W)     mul (1|M0)               acc0.0<1>:d   r51.4<0;1,0>:d    r41.10<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r87.0<1>:d    r51.4<0;1,0>:d    r41.5<0;1,0>:d  
(~f0.1) goto (8|M0)                          L4720                  L4720                
L4688:
(W)     mov (1|M0)               r51.5<1>:d    -1:w                              
        goto (8|M0)                          L4720                  L5096                
L4720:
        join (8|M0)                          L5096                                
L4736:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.5<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$0}
(W)     mov (1|M0)               r3.2<1>:f     r59.0<0;1,0>:ud                  {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r3.3<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r3.2<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.5<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r59.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r6.1<1>:f     r6.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.7<1>:f     r3.2<0;0>:f       r6.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r7.0<1>:f     r8.1<0;0>:f       r6.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r2.7<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r6.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r2.10<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r12.0<1>:d    r11.1<0;1,0>:d    r2.5<0;1,0>:d   
(W)     add (1|M0)               r13.0<1>:d    r59.0<0;1,0>:d    -r12.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.0   r16.0<1>:ud   r13.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r51.5<1>:d    r11.0<0;0>:d      r6.0<0;0>:d       -r16.0<0>:d      {I@1}
L5096:
        join (8|M0)                          L20592                                
L5112:
(W)     mul (1|M0)               acc0.0<1>:d   r51.5<0;1,0>:d    r41.10<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r88.0<1>:d    r51.5<0;1,0>:d    r41.5<0;1,0>:d  
(~f0.1) goto (8|M0)                          L5192                  L5192                
L5160:
(W)     mov (1|M0)               r51.6<1>:d    -1:w                              
        goto (8|M0)                          L5192                  L5576                
L5192:
        join (8|M0)                          L5576                                
L5208:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.5<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.1<1>:f     r4.0<0;1,0>:f                    {@2,$1}
(W)     mov (1|M0)               r3.2<1>:f     r60.0<0;1,0>:ud                  {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.1<0;0>:f       r3.3<0;0>:f       r4.1<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r3.2<0;1,0>:f     r5.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.5<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r60.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r8.0<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r6.1<1>:f     r6.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r2.7<1>:f     r3.2<0;0>:f       r6.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r7.0<1>:f     r8.1<0;0>:f       r6.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r2.7<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r11.1<1>:d    r11.0<0;1,0>:d    r6.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r11.1<0;1,0>:d    r2.10<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r12.0<1>:d    r11.1<0;1,0>:d    r2.5<0;1,0>:d   
(W)     add (1|M0)               r13.0<1>:d    r60.0<0;1,0>:d    -r12.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.0   r16.0<1>:ud   r13.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r51.6<1>:d    r11.0<0;0>:d      r6.0<0;0>:d       -r16.0<0>:d      {I@1}
L5576:
        join (8|M0)                          L20592                                
L5592:
(W)     shr (1|M0)               r2.7<1>:ud    r2.3<0;1,0>:ud    8:w              
(W)     mul (1|M0)               acc0.0<1>:d   r51.6<0;1,0>:d    r41.10<0;1,0>:uw {I@3}
(W)     mul (1|M0)               r3.0<1>:d     r2.7<0;1,0>:d     136:w               {Compacted,I@2}
(W)     mach (1|M0)              r89.0<1>:d    r51.6<0;1,0>:d    r41.5<0;1,0>:d  
        mul (8|M0)               acc0.0<1>:ud  r79.0<1;1,0>:ud   r3.0<0;1,0>:uw   {I@2}
        mach (8|M0)              r5.0<1>:ud    r79.0<1;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,Compacted}
(W)     or (1|M0)                r3.1<1>:d     r41.2<0;1,0>:d    8:w              
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:ud    r80.0<2;1,0>:uw 
        mach (8|M0)              r6.0<1>:d     r3.0<0;1,0>:ud    r80.0<1;1,0>:d  
        addc (8|M0)              r7.0<1>:ud    r79.0<1;1,0>:ud   0x8:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r51.7<1>:d    r1.0<0;1,0>:d                   
        add (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud  r80.0<1;1,0>:ud  {$8.src}
        mul (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    r3.0<0;1,0>:uw   {I@3}
        mach (8|M0)              r10.0<1>:ud   r7.0<1;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,Compacted}
(W)     mov (1|M0)               r52.4<1>:d    r1.1<0;1,0>:d                   
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:ud    r8.0<2;1,0>:uw   {I@5}
        mach (8|M0)              r11.0<1>:d    r3.0<0;1,0>:ud    r8.0<1;1,0>:d   
(W)     mov (1|M0)               r52.5<1>:d    r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r52.6<1>:d    r1.3<0;1,0>:d                   
(W)     mov (1|M0)               r52.7<1>:d    15:w                              
(W)     mov (1|M0)               r53.1<1>:d    255:w                               {$2.dst}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r53.2<1>:d    0:w                              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.1<0;1,0>:ud    r2.4<0;1,0>:ud  
        mov (8|M0)               r90.0<1>:f    r4.0<1;1,0>:f                    {Compacted}
        add (8|M0)               r92.0<1>:d    r5.0<1;1,0>:d     r6.0<1;1,0>:d    {Compacted}
        mov (8|M0)               r91.0<1>:f    r9.0<1;1,0>:f                    {Compacted,I@7}
        add (8|M0)               r93.0<1>:d    r10.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@7}
// Loop over the k / 32 sub-blocks.
L6104:
(W)     shl (1|M0)               r4.0<1>:d     r53.2<0;1,0>:d    3:w               {Compacted,A@2}
(W)     mul (1|M0)               acc0.0<1>:d   r53.2<0;1,0>:d    r2.4<0;1,0>:uw  
        add3 (8|M0)              acc2.0<1>:d   r4.0<0;0>:d       r78.0<0;0>:d      r82.0<1>:d       {I@2}
(W)     mach (1|M0)              r5.0<1>:d     r53.2<0;1,0>:d    r2.2<0;1,0>:d   
        add (8|M0)               r8.0<1>:d     r81.0<0;1,0>:d    acc2.0<1;1,0>:d 
(W)     add (1|M0)               r2.7<1>:d     r5.0<0;1,0>:d     r41.6<0;1,0>:d   {I@2}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        add (8|M0)               r13.0<1>:d    r83.0<0;1,0>:d    acc2.0<1;1,0>:d 
(W)     shl (1|M0)               r4.0<1>:d     r2.7<0;1,0>:d     2:w               {Compacted,I@3}
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r51.7<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        shl (8|M0)               r6.0<1>:d     r13.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
(W)     addc (1|M0)              r12.0<1>:ud   r4.0<0;1,0>:ud    r51.7<0;1,0>:ud  {AccWrEn,I@5}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r52.4<0>:ud      {I@2}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r51.7<0;1,0>:ud  {AccWrEn,Compacted}
// Gather one dword of a token's int8 block (word lane), or a float scale: A operand data, one dword per lane.
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@1,$10} // wr:2+0, rd:1; load.ugm.d32.a64
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$10.src}
(W)     shr (1|M0)               r4.1<1>:ud    r2.7<0;1,0>:ud    30:w              
        add3 (8|M0)              r18.1<2>:ud   r10.0<1;0>:ud     r13.0<1;0>:ud     r52.4<0>:ud      {I@2}
        mov (8|M0)               r18.0<2>:d    r7.0<1;1,0>:d                   
(W)     add (1|M0)               r2.7<1>:d     r5.0<0;1,0>:d     r41.7<0;1,0>:d  
// Gather one dword of a token's int8 block (word lane), or a float scale: A operand data, one dword per lane.
        send.ugm (8|M0)          r8       r18     null:0  0x0            0x04100580           {A@2,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r13.0<1>:d    r84.0<0;1,0>:d    acc2.0<1;1,0>:d 
(W)     shl (1|M0)               r4.0<1>:d     r2.7<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add3 (1|M0)              r16.1<2>:ud   r15.0<0;0>:ud     r4.1<0;0>:ud      r52.4<0>:ud     
        shl (8|M0)               r6.0<1>:d     r13.0<1;1,0>:d    2:w               {Compacted,I@3}
(W)     shr (1|M0)               r4.1<1>:ud    r2.7<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r11.0<1>:ud   r4.0<0;1,0>:ud    r51.7<0;1,0>:ud  {AccWrEn,I@4}
(W)     add (1|M0)               r2.7<1>:d     r5.0<0;1,0>:d     r51.1<0;1,0>:d  
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r51.7<0;1,0>:ud  {AccWrEn,Compacted,I@5}
(W)     shl (1|M0)               r5.1<1>:d     r2.7<0;1,0>:d     2:w               {I@3}
(W)     mov (1|M0)               r16.0<2>:f    r12.0<0;1,0>:f                   {Compacted}
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
// Load one token's activation scale of this sub-block, one dword shared by the lanes.
(W)     send.ugm (1|M0)          r94      r16     null:0  0x0            0x02108580           {$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r12.0<2>:f    r11.0<0;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r16.1<2>:ud   r10.0<1;0>:ud     r13.0<1;0>:ud     r52.4<0>:ud      {I@1}
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d                   
(W)     add3 (1|M0)              r12.1<2>:ud   r14.0<0;0>:ud     r4.1<0;0>:ud      r52.4<0>:ud     
// Gather one dword of a token's int8 block (word lane), or a float scale: A operand data, one dword per lane.
        send.ugm (8|M0)          r4       r16     null:0  0x0            0x04100580           {A@1,$13} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     shr (1|M0)               r5.2<1>:ud    r2.7<0;1,0>:ud    30:w              
(W)     add (1|M0)               r2.7<1>:d     r5.0<0;1,0>:d     r51.2<0;1,0>:d  
        sync.nop                             null                             {Compacted,F@1}
// Load one token's activation scale of this sub-block, one dword shared by the lanes.
(W)     send.ugm (1|M0)          r95      r12     null:0  0x0            0x02108580           {$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        add (8|M0)               r13.0<1>:d    r87.0<0;1,0>:d    acc2.0<1;1,0>:d 
        mov (8|M0)               r96.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$10.dst}
        add (8|M0)               r9.0<1>:d     r85.0<0;1,0>:d    acc2.0<1;1,0>:d  {F@1}
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        mov (8|M0)               r97.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$11.dst}
(W)     addc (1|M0)              r8.0<1>:ud    r5.1<0;1,0>:ud    r51.7<0;1,0>:ud  {AccWrEn,F@1}
(W)     shl (1|M0)               r5.1<1>:d     r2.7<0;1,0>:d     2:w              
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r51.7<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@4}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r12.1<2>:ud   r11.0<0;0>:ud     r5.2<0;0>:ud      r52.4<0>:ud      {I@3}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r52.4<0>:ud      {I@2}
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r9.0<1>:d     r86.0<0;1,0>:d    acc2.0<1;1,0>:d 
// Gather one dword of a token's int8 block (word lane), or a float scale: A operand data, one dword per lane.
        send.ugm (8|M0)          r10      r16     null:0  0x0            0x04100580           {A@2,$15} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     addc (1|M0)              r8.0<1>:ud    r5.1<0;1,0>:ud    r51.7<0;1,0>:ud  {AccWrEn,F@1}
(W)     shr (1|M0)               r5.2<1>:ud    r2.7<0;1,0>:ud    30:w              
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r2.7<1>:d     r5.0<0;1,0>:d     r51.3<0;1,0>:d  
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r51.7<0;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     shl (1|M0)               r5.1<1>:d     r2.7<0;1,0>:d     2:w               {I@3}
// Load one token's activation scale of this sub-block, one dword shared by the lanes.
(W)     send.ugm (1|M0)          r104     r12     null:0  0x0            0x02108580           {$0} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        shl (8|M0)               r6.0<1>:d     r13.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,$0.src}
(W)     addc (1|M0)              r8.0<1>:ud    r5.1<0;1,0>:ud    r51.7<0;1,0>:ud  {AccWrEn,A@1}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r52.4<0>:ud      {I@2}
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d                   
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
(W)     add3 (1|M0)              r12.1<2>:ud   r11.0<0;0>:ud     r5.2<0;0>:ud      r52.4<0>:ud     
// Gather one dword of a token's int8 block (word lane), or a float scale: A operand data, one dword per lane.
        send.ugm (8|M0)          r11      r16     null:0  0x0            0x04100580           {A@1,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r98.0<1>:f    r4.0<1;1,0>:f                    {Compacted,$13.dst}
(W)     shr (1|M0)               r4.0<1>:ud    r2.7<0;1,0>:ud    30:w               {F@1}
(W)     add (1|M0)               r2.7<1>:d     r5.0<0;1,0>:d     r51.4<0;1,0>:d  
// Load one token's activation scale of this sub-block, one dword shared by the lanes.
(W)     send.ugm (1|M0)          r105     r12     null:0  0x0            0x02108580           {$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,$10.src}
(W)     shr (1|M0)               r4.1<1>:ud    r2.7<0;1,0>:ud    30:w               {I@1}
        mov (8|M0)               r99.0<1>:f    r10.0<1;1,0>:f                   {Compacted,$15.dst}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@1}
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r51.7<0;1,0>:ud  {AccWrEn,Compacted}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r4.0<0;0>:ud      r52.4<0>:ud      {I@2}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r4.0<1>:d     r2.7<0;1,0>:d     2:w               {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r18.0<1;0>:ud     r13.0<1;0>:ud     r52.4<0>:ud      {I@2}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r13.0<1>:d    r88.0<0;1,0>:d    acc2.0<1;1,0>:d 
// Gather one dword of a token's int8 block (word lane), or a float scale: A operand data, one dword per lane.
        send.ugm (8|M0)          r9       r14     null:0  0x0            0x04100580           {A@2,$11} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     add (1|M0)               r2.7<1>:d     r5.0<0;1,0>:d     r51.5<0;1,0>:d  
(W)     addc (1|M0)              r8.0<1>:ud    r4.0<0;1,0>:ud    r51.7<0;1,0>:ud  {AccWrEn}
        shl (8|M0)               r6.0<1>:d     r13.0<1;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.1<1>:d     r2.7<0;1,0>:d     2:w               {I@3}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r51.7<0;1,0>:ud  {AccWrEn,Compacted,I@3}
// Load one token's activation scale of this sub-block, one dword shared by the lanes.
(W)     send.ugm (1|M0)          r106     r12     null:0  0x0            0x02108580           {$13} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,$13.src}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r5.1<0;1,0>:ud    r51.7<0;1,0>:ud  {AccWrEn,A@1}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r4.1<0;0>:ud      r52.4<0>:ud      {I@5}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r14.1<2>:ud   r18.0<1;0>:ud     r13.0<1;0>:ud     r52.4<0>:ud      {I@3}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r100.0<1>:f   r11.0<1;1,0>:f                   {Compacted,$1.dst}
// Gather one dword of a token's int8 block (word lane), or a float scale: A operand data, one dword per lane.
        send.ugm (8|M0)          r4       r14     null:0  0x0            0x04100580           {A@1,$15} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     shr (1|M0)               r5.2<1>:ud    r2.7<0;1,0>:ud    30:w              
(W)     add (1|M0)               r2.7<1>:d     r5.0<0;1,0>:d     r51.6<0;1,0>:d  
// Load one token's activation scale of this sub-block, one dword shared by the lanes.
(W)     send.ugm (1|M0)          r107     r12     null:0  0x0            0x02108580           {$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$1.src}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r5.2<0;0>:ud      r52.4<0>:ud      {I@2}
(W)     shl (1|M0)               r10.0<1>:d    r2.7<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted}
(W)     shr (1|M0)               r8.0<1>:ud    r2.7<0;1,0>:ud    30:w               {F@1}
// Load one token's activation scale of this sub-block, one dword shared by the lanes.
(W)     send.ugm (1|M0)          r108     r12     null:0  0x0            0x02108580           {A@3,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r2.7<1>:f     0xF6EADDCF:f                               {I@1}
        mov (8|M0)               r101.0<1>:f   r9.0<1;1,0>:f                    {Compacted,$11.dst}
        add (8|M0)               r9.0<1>:d     r89.0<0;1,0>:d    acc2.0<1;1,0>:d  {F@1}
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r51.7<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     shr (1|M0)               r6.1<1>:ud    r53.2<0;1,0>:ud   3:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$15.src}
(W)     addc (1|M0)              r13.0<1>:ud   r10.0<0;1,0>:ud   r51.7<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r52.4<0>:ud      {I@2}
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d                   
(W)     mul (1|M0)               r5.0<1>:d     r6.1<0;1,0>:d     136:w               {Compacted}
// Gather one dword of a token's int8 block (word lane), or a float scale: A operand data, one dword per lane.
        send.ugm (8|M0)          r11      r16     null:0  0x0            0x04100580           {A@2,$11} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r110.0<1>:ud  r52.5<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     add3 (1|M0)              r12.1<2>:ud   r3.0<0;0>:ud      r8.0<0;0>:ud      r52.4<0>:ud      {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r3.0<1>:ud    r110.0<0;1,0>:ud  r90.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     add (1|M0)               r54.1<1>:ud   r7.0<0;1,0>:ud    r52.6<0;1,0>:ud  {I@2}
        mov (8|M0)               r102.0<1>:f   r4.0<1;1,0>:f                    {Compacted,$15.dst}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r54.1<0;0>:ud     r92.0<1>:ud      {A@1}
(W)     and (1|M0)               r6.0<1>:d     r53.2<0;1,0>:d    7:w               {Compacted}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
(W)     shl (1|M0)               r53.3<1>:d    r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r53.4<1>:d    r6.0<0;1,0>:d     1:w               {Compacted}
(W)     shl (1|M0)               r53.5<1>:d    r6.0<0;1,0>:d     4:w               {Compacted}
        mov (8|M0)               r8.1<2>:d     r4.0<1;1,0>:d                   
(W)     mov (1|M0)               r12.0<2>:f    r13.0<0;1,0>:f                   {Compacted}
// Load a weight block's f16 d or the high scale bits (16 bits per lane, the lane's row).
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04100B80           {A@1,$15} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load one token's activation scale of this sub-block, one dword shared by the lanes.
(W)     send.ugm (1|M0)          r109     r12     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        mov (8|M0)               r103.0<1>:f   r11.0<1;1,0>:f                   {Compacted,$11.dst}
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x2:ud              {AccWrEn,Compacted,F@1}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r3.0<1;1,0>:ud    0x4:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add (8|M0)               r12.1<2>:ud   r5.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r3.0<1;1,0>:ud    0x8:ud              {AccWrEn,Compacted}
        mov (8|M0)               r12.0<2>:d    r11.0<1;1,0>:d                  
        add (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud  r4.0<1;1,0>:ud  
        sync.nop                             null                             {Compacted,$15.src}
        addc (8|M0)              r8.0<1>:ud    r18.0<1;1,0>:ud   r53.5<0;1,0>:ud  {AccWrEn,Compacted,I@3}
// Load a weight block's f16 d or the high scale bits (16 bits per lane, the lane's row).
        send.ugm (8|M0)          r7       r12     null:0  0x0            0x04100B80           {A@3,$11} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r16.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted}
        add (8|M0)               r20.1<2>:ud   r9.0<1;1,0>:ud    r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r20.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r16.0<2>:d    r14.0<1;1,0>:d                  
// Load the lane's 16 bytes of nibbles for the sub-block (four dwords).
        send.ugm (8|M0)          r22      r20     null:0  0x0            0x04403580           {A@2,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
// Gather one dword of a token's int8 block (word lane), or a float scale: A operand data, one dword per lane.
        send.ugm (8|M0)          r15      r16     null:0  0x0            0x04100580           {A@1,$5} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (1|M0)               r14.0<1>:f    0x71594535:f                              
        shr (8|M0)               r11.0<1>:ud   r22.0<1;1,0>:ud   16:w               {$4.dst}
        shr (8|M0)               r12.0<1>:ud   r22.0<1;1,0>:ud   24:w               {$11.src}
        and (8|M0)               r6.0<1>:d     r22.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r3.0<1>:d     r11.0<1;1,0>:d    15:w               {Compacted,I@3}
        shr (8|M0)               r5.0<1>:ud    r22.0<1;1,0>:ud   8:w              
        and (8|M0)               r4.0<1>:d     r12.0<1;1,0>:d    15:w               {Compacted,I@4}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    0x3:uw              {I@4}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r3.0<1;1,0>:ud    0x3:uw              {I@4}
        and (8|M0)               r13.0<1>:d    r5.0<1;1,0>:d     15:w               {Compacted,I@4}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.0<1;1,0>:ud    0x3:uw              {I@4}
(f1.0)  sel (8|M0)               r16.0<1>:d    r2.7<0;1,0>:d     -1079142271:d               {$5.src}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r13.0<1;1,0>:ud   0x3:uw              {I@3}
(f0.1)  sel (8|M0)               r9.0<1>:d     r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r6.0<1;1,0>:ud    0xB:uw             
(f1.1)  sel (8|M0)               r17.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.0<1;1,0>:ud    0xB:uw             
(f1.0)  sel (8|M0)               r8.0<1>:d     r2.7<0;1,0>:d     -1079142271:d              
(f0.1)  sel (8|M0)               r26.0<1>:d    r14.0<0;1,0>:d    639175937:d               {F@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r13.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r3.0<1;1,0>:ud    0xB:uw             
(f1.1)  sel (8|M0)               r27.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        cmp (8|M0)    (gt)f1.1   r28.0<1>:ud   r13.0<1;1,0>:ud   0x7:uw             
(f1.0)  sel (8|M0)               r18.0<1>:d    r14.0<0;1,0>:d    639175937:d              
(f0.1)  sel (8|M0)               r19.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        cmp (8|M0)    (gt)f0.1   r20.0<1>:ud   r6.0<1;1,0>:ud    0x7:uw             
        cmp (8|M0)    (gt)f0.1   r32.0<1>:ud   r4.0<1;1,0>:ud    0x7:uw             
        shr (8|M0)               r4.0<1>:ud    r22.0<1;1,0>:ud   12:w              
        cmp (8|M0)    (gt)f1.0   r30.0<1>:ud   r3.0<1;1,0>:ud    0x7:uw             
        bfn.0xD8 (8|M0)          r29.0<1>:ud   r28.0<1;0>:ud     r18.0<1;0>:ud     r8.0<1>:ud       {I@6} // s0&s1|~s0&s2
        shr (8|M0)               r3.0<1>:ud    r22.0<1;1,0>:ud   4:w              
        and (8|M0)               r8.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted,I@4}
        and (8|M0)               r6.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted,I@2}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r8.0<1;1,0>:ud    0x3:uw              {I@2}
        shl (8|M0)               r36.0<1>:d    r5.0<1;1,0>:d     3:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    0x3:uw              {I@3}
        shr (8|M0)               r5.0<1>:ud    r22.0<1;1,0>:ud   20:w              
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r30.0<1;0>:ud     r19.0<1;0>:ud     r9.0<1>:ud       // s0&s1|~s0&s2
(f0.1)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        and (8|M0)               r9.0<1>:d     r5.0<1;1,0>:d     15:w               {Compacted,I@3}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r6.0<1;1,0>:ud    0xB:uw             
        shl (8|M0)               r37.0<1>:d    r12.0<1;1,0>:d    3:w               {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r9.0<1;1,0>:ud    0x3:uw              {I@3}
(f1.0)  sel (8|M0)               r12.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r22.0<1;1,0>:ud   0x3FFFFFFF:ud             
(f0.1)  sel (8|M0)               r18.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r22.0<1;1,0>:ud   0xBFFFFFFF:ud             
        bfn.0xD8 (8|M0)          r21.0<1>:ud   r20.0<1;0>:ud     r26.0<1;0>:ud     r16.0<1>:ud      // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r33.0<1>:ud   r32.0<1;0>:ud     r27.0<1;0>:ud     r17.0<1>:ud      // s0&s1|~s0&s2
        and (8|M0)               acc0.0<1>:d   r36.0<1;1,0>:d    24:w               {Compacted}
        and (8|M0)               acc2.0<1>:d   r37.0<1;1,0>:d    24:w               {Compacted,I@7}
(f1.1)  sel (8|M0)               r16.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
(f1.0)  sel (8|M0)               r17.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0xB:uw             
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r9.0<1;1,0>:ud    0xB:uw             
        shl (8|M0)               r42.0<1>:d    r11.0<1;1,0>:d    3:w               {Compacted}
(f0.1)  sel (8|M0)               r26.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        shr (8|M0)               r36.0<1>:ud   r29.0<1;1,0>:ud   acc0.0<1;1,0>:d 
        shr (8|M0)               r37.0<1>:ud   r33.0<1;1,0>:ud   acc2.0<1;1,0>:d  {I@7}
        cmp (8|M0)    (gt)f0.1   r29.0<1>:ud   r9.0<1;1,0>:ud    0x7:uw             
        shl (8|M0)               r33.0<1>:d    r4.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r23.0<1;1,0>:ud   8:w              
        shl (8|M0)               r34.0<1>:d    r22.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r38.0<1>:d    r5.0<1;1,0>:d     3:w               {Compacted}
        and (8|M0)               acc0.0<1>:d   r42.0<1;1,0>:d    24:w               {Compacted,I@7}
(f1.1)  sel (8|M0)               r19.0<1>:d    r14.0<0;1,0>:d    639175937:d              
(f1.0)  sel (8|M0)               r11.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        and (8|M0)               r9.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted,I@6}
        shr (8|M0)               r5.0<1>:ud    r23.0<1;1,0>:ud   16:w              
        cmp (8|M0)    (gt)f1.1   r20.0<1>:ud   r6.0<1;1,0>:ud    0x7:uw             
        cmp (8|M0)    (gt)f1.0   r27.0<1>:ud   r8.0<1;1,0>:ud    0x7:uw             
        and (8|M0)               r8.0<1>:d     r23.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               acc2.0<1>:d   r34.0<1;1,0>:d    24:w               {Compacted,I@7}
        shr (8|M0)               r42.0<1>:ud   r31.0<1;1,0>:ud   acc0.0<1;1,0>:d 
        bfn.0xD8 (8|M0)          r30.0<1>:ud   r29.0<1;0>:ud     r11.0<1;0>:ud     r16.0<1>:ud      {I@7} // s0&s1|~s0&s2
        shr (8|M0)               r6.0<1>:ud    r23.0<1;1,0>:ud   24:w              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r9.0<1;1,0>:ud    0x3:uw              {I@7}
        cmp (8|M0)    (lt)f1.1   r31.0<1>:d    r22.0<1;1,0>:d    0:w              
        and (8|M0)               r11.0<1>:d    r5.0<1;1,0>:d     15:w               {Compacted,I@7}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0x3:uw              {I@7}
        shl (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    8:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r21.0<1;1,0>:ud   acc2.0<1;1,0>:d 
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r11.0<1;1,0>:ud   0x3:uw              {I@4}
        bfn.0xD8 (8|M0)          r21.0<1>:ud   r20.0<1;0>:ud     r18.0<1;0>:ud     r12.0<1>:ud      // s0&s1|~s0&s2
        and (8|M0)               r12.0<1>:d    r6.0<1;1,0>:d     15:w               {Compacted}
        bfn.0xD8 (8|M0)          r28.0<1>:ud   r27.0<1;0>:ud     r19.0<1;0>:ud     r13.0<1>:ud      // s0&s1|~s0&s2
        shl (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16:w               {Compacted}
(f1.0)  sel (8|M0)               r16.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    0xFF00:uw              {I@7}
(f1.1)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0xB:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r12.0<1;1,0>:ud   0x3:uw              {I@7}
        shl (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    24:w               {Compacted}
        and (8|M0)               acc0.0<1>:d   r33.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xD8 (8|M0)          r32.0<1>:ud   r31.0<1;0>:ud     r26.0<1;0>:ud     r17.0<1>:ud      // s0&s1|~s0&s2
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16711680:d               {I@7}
        bfn.0xF8 (8|M0)          acc2.0<1>:ud  acc2.0<1;0>:ud    r53.1<0;0>:ud     r36.0<1>:ud      {I@7} // s0&s1|s2
(f0.1)  sel (8|M0)               r17.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r9.0<1;1,0>:ud    0xB:uw             
        shr (8|M0)               r40.0<1>:ud   r22.0<1;1,0>:ud   25:w              
        and (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    24:w               {Compacted}
(f1.0)  sel (8|M0)               r18.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        shr (8|M0)               r33.0<1>:ud   r28.0<1;1,0>:ud   acc0.0<1;1,0>:d 
(f1.1)  sel (8|M0)               r20.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        shl (8|M0)               r34.0<1>:d    r3.0<1;1,0>:d     3:w               {Compacted}
        bfn.0xFE (8|M0)          r43.0<1>:ud   acc2.0<1;0>:ud    r42.0<1;0>:ud     r37.0<1>:ud      {I@7} // s0|s1|s2
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r12.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   0xB:uw             
        shl (8|M0)               r42.0<1>:d    r5.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r5.0<1>:ud    r23.0<1;1,0>:ud   12:w              
        and (8|M0)               acc0.0<1>:d   r40.0<1;1,0>:d    24:w               {Compacted,I@7}
        shr (8|M0)               r38.0<1>:ud   r30.0<1;1,0>:ud   r38.0<1;1,0>:d   {I@7}
(f0.1)  sel (8|M0)               r26.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    8:w               {Compacted,I@7}
        and (8|M0)               acc2.0<1>:d   r34.0<1;1,0>:d    24:w               {Compacted,I@7}
        shl (8|M0)               r36.0<1>:d    r4.0<1;1,0>:d     3:w               {Compacted}
        cmp (8|M0)    (gt)f0.1   r28.0<1>:ud   r9.0<1;1,0>:ud    0x7:uw             
        shr (8|M0)               r4.0<1>:ud    r23.0<1;1,0>:ud   4:w              
        and (8|M0)               r9.0<1>:d     r5.0<1;1,0>:d     15:w               {Compacted,I@7}
(f1.1)  sel (8|M0)               r27.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        shr (8|M0)               r40.0<1>:ud   r32.0<1;1,0>:ud   acc0.0<1;1,0>:d 
(f1.0)  sel (8|M0)               r30.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted,I@7}
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    0xFF00:uw              {I@7}
        shr (8|M0)               acc0.0<1>:ud  r21.0<1;1,0>:ud   acc2.0<1;1,0>:d 
        cmp (8|M0)    (gt)f1.1   r32.0<1>:ud   r11.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.0   r21.0<1>:ud   r8.0<1;1,0>:ud    0x7:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r9.0<1;1,0>:ud    0x3:uw              {I@7}
        and (8|M0)               r8.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted}
        shl (8|M0)               r37.0<1>:d    r6.0<1;1,0>:d     3:w               {Compacted}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    24:w               {Compacted,I@7}
        and (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16711680:d               {I@7}
        bfn.0xF8 (8|M0)          acc0.0<1>:ud  acc0.0<1;0>:ud    r53.1<0;0>:ud     r33.0<1>:ud      {I@7} // s0&s1|s2
        shr (8|M0)               r6.0<1>:ud    r23.0<1;1,0>:ud   20:w              
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r8.0<1;1,0>:ud    0x3:uw              {I@6}
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xD8 (8|M0)          r29.0<1>:ud   r28.0<1;0>:ud     r26.0<1;0>:ud     r16.0<1>:ud      // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r19.0<1>:ud   r21.0<1;0>:ud     r18.0<1;0>:ud     r13.0<1>:ud      // s0&s1|~s0&s2
        bfn.0xFE (8|M0)          r3.0<1>:ud    acc0.0<1;0>:ud    r38.0<1;0>:ud     r40.0<1>:ud      {I@7} // s0|s1|s2
        and (8|M0)               r11.0<1>:d    r6.0<1;1,0>:d     15:w               {Compacted,I@6}
(f1.1)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.0   r33.0<1>:ud   r12.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0xB:uw             
        shl (8|M0)               r35.0<1>:d    r23.0<1;1,0>:d    3:w               {Compacted}
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r32.0<1;0>:ud     r27.0<1;0>:ud     r17.0<1>:ud      // s0&s1|~s0&s2
        shr (8|M0)               r36.0<1>:ud   r29.0<1;1,0>:ud   r36.0<1;1,0>:d   {I@7}
(f0.1)  sel (8|M0)               r12.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0x3:uw              {I@7}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r23.0<1;1,0>:ud   0x3FFFFFFF:ud             
        and (8|M0)               acc0.0<1>:d   r37.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xD8 (8|M0)          acc2.0<1>:ud  r33.0<1;0>:ud     r30.0<1;0>:ud     r20.0<1>:ud      {I@7} // s0&s1|~s0&s2
        and (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    24:w               {Compacted,I@7}
(f1.1)  sel (8|M0)               r18.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        shr (8|M0)               r42.0<1>:ud   r31.0<1;1,0>:ud   r42.0<1;1,0>:d   {I@7}
        shl (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    8:w               {Compacted,I@7}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r23.0<1;1,0>:ud   0xBFFFFFFF:ud             
(f1.0)  sel (8|M0)               r16.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        shr (8|M0)               r37.0<1>:ud   acc2.0<1;1,0>:ud  acc0.0<1;1,0>:d 
(f0.1)  sel (8|M0)               r17.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        shr (8|M0)               acc0.0<1>:ud  r19.0<1;1,0>:ud   r35.0<1;1,0>:d   {I@7}
        shl (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16:w               {Compacted,I@7}
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    0xFF00:uw              {I@7}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r9.0<1;1,0>:ud    0xB:uw             
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r11.0<1;1,0>:ud   0xB:uw             
        shl (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    24:w               {Compacted,I@7}
(f1.1)  sel (8|M0)               r27.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16711680:d               {I@6}
        bfn.0xF8 (8|M0)          acc0.0<1>:ud  acc0.0<1;0>:ud    r53.1<0;0>:ud     r36.0<1>:ud      {I@6} // s0&s1|s2
        cmp (8|M0)    (gt)f1.1   r28.0<1>:ud   r9.0<1;1,0>:ud    0x7:uw             
        shl (8|M0)               r34.0<1>:d    r4.0<1;1,0>:d     3:w               {Compacted}
(f1.0)  sel (8|M0)               r19.0<1>:d    r14.0<0;1,0>:d    639175937:d              
(f0.1)  sel (8|M0)               r26.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        bfn.0xFE (8|M0)          r44.0<1>:ud   acc0.0<1;0>:ud    r42.0<1;0>:ud     r37.0<1>:ud      {I@6} // s0|s1|s2
        shr (8|M0)               r4.0<1>:ud    r24.0<1;1,0>:ud   8:w              
        cmp (8|M0)    (gt)f1.0   r30.0<1>:ud   r11.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f0.1   r20.0<1>:ud   r8.0<1;1,0>:ud    0x7:uw             
        shl (8|M0)               r36.0<1>:d    r5.0<1;1,0>:d     3:w               {Compacted}
        and (8|M0)               r8.0<1>:d     r24.0<1;1,0>:d    15:w               {Compacted}
        bfn.0xD8 (8|M0)          r29.0<1>:ud   r28.0<1;0>:ud     r19.0<1;0>:ud     r13.0<1>:ud      {I@7} // s0&s1|~s0&s2
        shl (8|M0)               r42.0<1>:d    r6.0<1;1,0>:d     3:w               {Compacted}
        and (8|M0)               r9.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted,I@7}
        cmp (8|M0)    (lt)f0.1   r32.0<1>:d    r23.0<1;1,0>:d    0:w              
        shr (8|M0)               r5.0<1>:ud    r24.0<1;1,0>:ud   16:w              
        and (8|M0)               acc2.0<1>:d   r36.0<1;1,0>:d    24:w               {Compacted,I@7}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0x3:uw              {I@7}
        shr (8|M0)               r6.0<1>:ud    r24.0<1;1,0>:ud   24:w              
        shr (8|M0)               r37.0<1>:ud   r23.0<1;1,0>:ud   25:w              
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r30.0<1;0>:ud     r26.0<1;0>:ud     r16.0<1>:ud      // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r21.0<1>:ud   r20.0<1;0>:ud     r18.0<1;0>:ud     r12.0<1>:ud      // s0&s1|~s0&s2
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    24:w               {Compacted,I@7}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r9.0<1;1,0>:ud    0x3:uw              {I@7}
        and (8|M0)               r11.0<1>:d    r5.0<1;1,0>:d     15:w               {Compacted,I@7}
        shr (8|M0)               r36.0<1>:ud   r29.0<1;1,0>:ud   acc2.0<1;1,0>:d 
        and (8|M0)               r12.0<1>:d    r6.0<1;1,0>:d     15:w               {Compacted,I@7}
        and (8|M0)               acc2.0<1>:d   r34.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xD8 (8|M0)          r33.0<1>:ud   r32.0<1;0>:ud     r27.0<1;0>:ud     r17.0<1>:ud      // s0&s1|~s0&s2
        and (8|M0)               acc0.0<1>:d   r37.0<1;1,0>:d    24:w               {Compacted,I@7}
(f1.0)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        shr (8|M0)               r42.0<1>:ud   r31.0<1;1,0>:ud   r42.0<1;1,0>:d   {I@7}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   0x3:uw              {I@7}
        shl (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    8:w               {Compacted,I@7}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r12.0<1;1,0>:ud   0x3:uw              {I@7}
(f0.1)  sel (8|M0)               r16.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        shr (8|M0)               acc2.0<1>:ud  r21.0<1;1,0>:ud   acc2.0<1;1,0>:d 
        shr (8|M0)               r37.0<1>:ud   r33.0<1;1,0>:ud   acc0.0<1;1,0>:d  {I@7}
        shl (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16:w               {Compacted,I@7}
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    0xFF00:uw              {I@6}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r8.0<1;1,0>:ud    0xB:uw             
(f1.1)  sel (8|M0)               r17.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
(f1.0)  sel (8|M0)               r20.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        shl (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    24:w               {Compacted,I@6}
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16711680:d               {I@6}
        bfn.0xF8 (8|M0)          acc0.0<1>:ud  acc2.0<1;0>:ud    r53.1<0;0>:ud     r36.0<1>:ud      {I@6} // s0&s1|s2
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r9.0<1;1,0>:ud    0xB:uw             
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0xB:uw             
(f0.1)  sel (8|M0)               r18.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        bfn.0xFE (8|M0)          r48.0<1>:ud   acc0.0<1;0>:ud    r42.0<1;0>:ud     r37.0<1>:ud      {I@5} // s0|s1|s2
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0xB:uw             
        shl (8|M0)               r36.0<1>:d    r4.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r24.0<1;1,0>:ud   4:w              
(f1.1)  sel (8|M0)               r26.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        shl (8|M0)               r37.0<1>:d    r6.0<1;1,0>:d     3:w               {Compacted}
(f1.0)  sel (8|M0)               r27.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        cmp (8|M0)    (gt)f1.1   r21.0<1>:ud   r8.0<1;1,0>:ud    0x7:uw             
        shr (8|M0)               r6.0<1>:ud    r24.0<1;1,0>:ud   20:w              
        cmp (8|M0)    (gt)f1.0   r28.0<1>:ud   r9.0<1;1,0>:ud    0x7:uw             
        and (8|M0)               r8.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted,I@7}
        shl (8|M0)               r42.0<1>:d    r5.0<1;1,0>:d     3:w               {Compacted}
(f0.1)  sel (8|M0)               r30.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        cmp (8|M0)    (gt)f1.1   r33.0<1>:ud   r12.0<1;1,0>:ud   0x7:uw             
        shr (8|M0)               r5.0<1>:ud    r24.0<1;1,0>:ud   12:w              
        cmp (8|M0)    (gt)f0.1   r32.0<1>:ud   r11.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0x3:uw              {I@6}
        and (8|M0)               r11.0<1>:d    r6.0<1;1,0>:d     15:w               {Compacted}
(W)     mov (1|M0)               r2.7<1>:f     0xF6EADDCF:f                              
        and (8|M0)               acc0.0<1>:d   r36.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xD8 (8|M0)          acc2.0<1>:ud  r28.0<1;0>:ud     r26.0<1;0>:ud     r16.0<1>:ud      // s0&s1|~s0&s2
        and (8|M0)               r9.0<1>:d     r5.0<1;1,0>:d     15:w               {Compacted,I@6}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r24.0<1;1,0>:ud   0x3FFFFFFF:ud             
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0x3:uw              {I@5}
        shl (8|M0)               r35.0<1>:d    r24.0<1;1,0>:d    3:w               {Compacted}
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r32.0<1;0>:ud     r27.0<1;0>:ud     r17.0<1>:ud      // s0&s1|~s0&s2
(f1.1)  sel (8|M0)               r12.0<1>:d    r2.7<0;1,0>:d     -1079142271:d               {F@1}
        shr (8|M0)               r36.0<1>:ud   acc2.0<1;1,0>:ud  acc0.0<1;1,0>:d 
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r9.0<1;1,0>:ud    0x3:uw              {I@7}
        and (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xD8 (8|M0)          r19.0<1>:ud   r21.0<1;0>:ud     r18.0<1;0>:ud     r13.0<1>:ud      // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          acc0.0<1>:ud  r33.0<1;0>:ud     r30.0<1;0>:ud     r20.0<1>:ud      // s0&s1|~s0&s2
        and (8|M0)               acc2.0<1>:d   r35.0<1;1,0>:d    24:w               {Compacted,I@7}
(f1.0)  sel (8|M0)               r16.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
(f0.1)  sel (8|M0)               r17.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        shr (8|M0)               r42.0<1>:ud   r31.0<1;1,0>:ud   r42.0<1;1,0>:d   {I@7}
        shl (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    8:w               {Compacted,I@7}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0xB:uw             
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r24.0<1;1,0>:ud   0xBFFFFFFF:ud             
(W)     mov (1|M0)               r14.0<1>:f    0x71594535:f                              
(f1.1)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        shr (8|M0)               r37.0<1>:ud   acc0.0<1;1,0>:ud  r37.0<1;1,0>:d   {I@7}
        shr (8|M0)               acc0.0<1>:ud  r19.0<1;1,0>:ud   acc2.0<1;1,0>:d  {I@7}
        shl (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16:w               {Compacted,I@7}
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    0xFF00:uw              {I@7}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r9.0<1;1,0>:ud    0xB:uw             
(f1.0)  sel (8|M0)               r18.0<1>:d    r14.0<0;1,0>:d    639175937:d               {F@1}
(f0.1)  sel (8|M0)               r27.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        shl (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    24:w               {Compacted,I@7}
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16711680:d               {I@6}
        bfn.0xF8 (8|M0)          acc0.0<1>:ud  acc0.0<1;0>:ud    r53.1<0;0>:ud     r36.0<1>:ud      {I@6} // s0&s1|s2
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f0.1   r28.0<1>:ud   r9.0<1;1,0>:ud    0x7:uw             
        shl (8|M0)               r34.0<1>:d    r4.0<1;1,0>:d     3:w               {Compacted}
(f1.1)  sel (8|M0)               r19.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        bfn.0xFE (8|M0)          r45.0<1>:ud   acc0.0<1;0>:ud    r42.0<1;0>:ud     r37.0<1>:ud      {I@6} // s0|s1|s2
        shr (8|M0)               r4.0<1>:ud    r25.0<1;1,0>:ud   8:w              
        cmp (8|M0)    (gt)f1.1   r30.0<1>:ud   r11.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r36.0<1>:d    r5.0<1;1,0>:d     3:w               {Compacted}
(f1.0)  sel (8|M0)               r26.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        bfn.0xD8 (8|M0)          r29.0<1>:ud   r28.0<1;0>:ud     r19.0<1;0>:ud     r13.0<1>:ud      {I@6} // s0&s1|~s0&s2
        shl (8|M0)               r42.0<1>:d    r6.0<1;1,0>:d     3:w               {Compacted}
        and (8|M0)               r9.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted,I@6}
        shr (8|M0)               r5.0<1>:ud    r25.0<1;1,0>:ud   16:w              
        cmp (8|M0)    (gt)f1.0   r20.0<1>:ud   r8.0<1;1,0>:ud    0x7:uw             
        and (8|M0)               acc2.0<1>:d   r36.0<1;1,0>:d    24:w               {Compacted,I@7}
        cmp (8|M0)    (lt)f1.0   r32.0<1>:d    r24.0<1;1,0>:d    0:w              
        and (8|M0)               r8.0<1>:d     r25.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r37.0<1>:ud   r24.0<1;1,0>:ud   25:w              
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r30.0<1;0>:ud     r26.0<1;0>:ud     r16.0<1>:ud      {I@7} // s0&s1|~s0&s2
        shr (8|M0)               r6.0<1>:ud    r25.0<1;1,0>:ud   24:w              
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    24:w               {Compacted,I@7}
        and (8|M0)               r11.0<1>:d    r5.0<1;1,0>:d     15:w               {Compacted,I@7}
        shr (8|M0)               r36.0<1>:ud   r29.0<1;1,0>:ud   acc2.0<1;1,0>:d 
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r9.0<1;1,0>:ud    0x3:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0x3:uw              {I@7}
        and (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xD8 (8|M0)          acc0.0<1>:ud  r20.0<1;0>:ud     r18.0<1;0>:ud     r12.0<1>:ud      // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r33.0<1>:ud   r32.0<1;0>:ud     r27.0<1;0>:ud     r17.0<1>:ud      // s0&s1|~s0&s2
        and (8|M0)               acc2.0<1>:d   r37.0<1;1,0>:d    24:w               {Compacted,I@7}
        shr (8|M0)               r42.0<1>:ud   r31.0<1;1,0>:ud   r42.0<1;1,0>:d   {I@7}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r11.0<1;1,0>:ud   0x3:uw              {I@7}
        shl (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    8:w               {Compacted,I@7}
        and (8|M0)               r12.0<1>:d    r6.0<1;1,0>:d     15:w               {Compacted}
(f1.0)  sel (8|M0)               r16.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  r34.0<1;1,0>:d   {I@7}
(f1.1)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        shr (8|M0)               r37.0<1>:ud   r33.0<1;1,0>:ud   acc2.0<1;1,0>:d  {I@7}
        shl (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16:w               {Compacted,I@7}
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    0xFF00:uw              {I@7}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0xB:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r12.0<1;1,0>:ud   0x3:uw              {I@7}
(f0.1)  sel (8|M0)               r17.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        shl (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    24:w               {Compacted,I@6}
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16711680:d               {I@6}
        bfn.0xF8 (8|M0)          acc0.0<1>:ud  acc0.0<1;0>:ud    r53.1<0;0>:ud     r36.0<1>:ud      {I@6} // s0&s1|s2
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r9.0<1;1,0>:ud    0xB:uw             
(f1.0)  sel (8|M0)               r18.0<1>:d    r14.0<0;1,0>:d    639175937:d              
(f1.1)  sel (8|M0)               r20.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        bfn.0xFE (8|M0)          r49.0<1>:ud   acc0.0<1;0>:ud    r42.0<1;0>:ud     r37.0<1>:ud      {I@5} // s0|s1|s2
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r12.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   0xB:uw             
        shl (8|M0)               r36.0<1>:d    r4.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r25.0<1;1,0>:ud   4:w              
(f0.1)  sel (8|M0)               r26.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        shl (8|M0)               r42.0<1>:d    r5.0<1;1,0>:d     3:w               {Compacted}
        shl (8|M0)               r37.0<1>:d    r6.0<1;1,0>:d     3:w               {Compacted}
        cmp (8|M0)    (gt)f0.1   r21.0<1>:ud   r8.0<1;1,0>:ud    0x7:uw             
        shr (8|M0)               r5.0<1>:ud    r25.0<1;1,0>:ud   12:w              
        shr (8|M0)               r6.0<1>:ud    r25.0<1;1,0>:ud   20:w              
        and (8|M0)               r8.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted,I@7}
(f1.0)  sel (8|M0)               r30.0<1>:d    r14.0<0;1,0>:d    639175937:d              
(f1.1)  sel (8|M0)               r27.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        cmp (8|M0)    (gt)f0.1   r33.0<1>:ud   r12.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.0   r32.0<1>:ud   r11.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.1   r28.0<1>:ud   r9.0<1;1,0>:ud    0x7:uw             
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r8.0<1;1,0>:ud    0x3:uw              {I@6}
        and (8|M0)               r11.0<1>:d    r6.0<1;1,0>:d     15:w               {Compacted}
        and (8|M0)               r9.0<1>:d     r5.0<1;1,0>:d     15:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0x3:uw              {I@2}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r9.0<1;1,0>:ud    0x3:uw              {I@2}
(f0.1)  sel (8|M0)               r12.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r25.0<1;1,0>:ud   0x3FFFFFFF:ud             
        bfn.0xD8 (8|M0)          r19.0<1>:ud   r21.0<1;0>:ud     r18.0<1;0>:ud     r13.0<1>:ud      // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r29.0<1>:ud   r28.0<1;0>:ud     r26.0<1;0>:ud     r16.0<1>:ud      // s0&s1|~s0&s2
(f1.1)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
(f1.0)  sel (8|M0)               r16.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0xB:uw             
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r9.0<1;1,0>:ud    0xB:uw             
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r32.0<1;0>:ud     r27.0<1;0>:ud     r17.0<1>:ud      // s0&s1|~s0&s2
(f0.1)  sel (8|M0)               r17.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r11.0<1;1,0>:ud   0xB:uw             
        mov (8|M0)               r47.0<1>:f    r3.0<1;1,0>:f                    {Compacted}
        shl (8|M0)               r35.0<1>:d    r25.0<1;1,0>:d    3:w               {Compacted}
        and (8|M0)               acc0.0<1>:d   r36.0<1;1,0>:d    24:w               {Compacted}
(f1.0)  sel (8|M0)               r18.0<1>:d    r14.0<0;1,0>:d    639175937:d              
(f1.1)  sel (8|M0)               r3.0<1>:d     r14.0<0;1,0>:d    639175937:d               {F@1}
        cmp (8|M0)    (gt)f1.0   r21.0<1>:ud   r9.0<1;1,0>:ud    0x7:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r25.0<1;1,0>:ud   0xBFFFFFFF:ud             
        bfn.0xD8 (8|M0)          r34.0<1>:ud   r33.0<1;0>:ud     r30.0<1;0>:ud     r20.0<1>:ud      // s0&s1|~s0&s2
        and (8|M0)               acc2.0<1>:d   r35.0<1;1,0>:d    24:w               {Compacted,I@7}
(f0.1)  sel (8|M0)               r26.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        shr (8|M0)               r36.0<1>:ud   r29.0<1;1,0>:ud   acc0.0<1;1,0>:d 
        shl (8|M0)               r33.0<1>:d    r5.0<1;1,0>:d     3:w               {Compacted}
        cmp (8|M0)    (gt)f0.1   r29.0<1>:ud   r11.0<1;1,0>:ud   0x7:uw             
        and (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    24:w               {Compacted}
        shl (8|M0)               r38.0<1>:d    r6.0<1;1,0>:d     3:w               {Compacted}
        bfn.0xD8 (8|M0)          r28.0<1>:ud   r21.0<1;0>:ud     r18.0<1;0>:ud     r13.0<1>:ud      {I@7} // s0&s1|~s0&s2
        shr (8|M0)               r35.0<1>:ud   r19.0<1;1,0>:ud   acc2.0<1;1,0>:d 
(f1.1)  sel (8|M0)               r27.0<1>:d    r14.0<0;1,0>:d    639175937:d              
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    24:w               {Compacted,I@7}
        cmp (8|M0)    (gt)f1.1   r19.0<1>:ud   r8.0<1;1,0>:ud    0x7:uw             
        cmp (8|M0)    (lt)f1.1   r32.0<1>:d    r25.0<1;1,0>:d    0:w              
        shr (8|M0)               r40.0<1>:ud   r25.0<1;1,0>:ud   25:w              
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    24:w               {Compacted}
        shr (8|M0)               r37.0<1>:ud   r34.0<1;1,0>:ud   r37.0<1;1,0>:d   {I@7}
        bfn.0xD8 (8|M0)          acc0.0<1>:ud  r29.0<1;0>:ud     r26.0<1;0>:ud     r16.0<1>:ud      // s0&s1|~s0&s2
        and (8|M0)               acc2.0<1>:d   r38.0<1;1,0>:d    24:w               {Compacted,I@7}
        shr (8|M0)               r33.0<1>:ud   r28.0<1;1,0>:ud   r33.0<1;1,0>:d   {I@7}
        shl (8|M0)               r34.0<1>:d    r4.0<1;1,0>:d     3:w               {Compacted}
        shl (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    8:w               {Compacted}
        bfn.0xD8 (8|M0)          r20.0<1>:ud   r19.0<1;0>:ud     r3.0<1;0>:ud      r12.0<1>:ud      {I@7} // s0&s1|~s0&s2
        and (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    24:w               {Compacted,I@7}
        shr (8|M0)               r42.0<1>:ud   r31.0<1;1,0>:ud   r42.0<1;1,0>:d   {I@7}
        shr (8|M0)               r38.0<1>:ud   acc0.0<1;1,0>:ud  acc2.0<1;1,0>:d 
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    8:w               {Compacted,I@7}
        and (8|M0)               acc0.0<1>:d   r34.0<1;1,0>:d    24:w               {Compacted,I@7}
        bfn.0xD8 (8|M0)          acc2.0<1>:ud  r32.0<1;0>:ud     r27.0<1;0>:ud     r17.0<1>:ud      // s0&s1|~s0&s2
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    0xFF00:uw              {I@7}
        shl (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16:w               {Compacted,I@6}
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted,I@6}
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    0xFF00:uw              {I@6}
        shr (8|M0)               acc0.0<1>:ud  r20.0<1;1,0>:ud   acc0.0<1;1,0>:d 
        shr (8|M0)               r40.0<1>:ud   acc2.0<1;1,0>:ud  r40.0<1;1,0>:d  
        mov (8|M0)               r4.0<1>:d     r7.0<2;1,0>:uw                   {$11.dst}
        shl (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xF8 (8|M0)          acc2.0<1>:ud  r35.0<1;0>:ud     r53.1<0;0>:ud     r36.0<1>:ud      {I@7} // s0&s1|s2
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16711680:d               {I@7}
        and (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16711680:d               {I@7}
        bfn.0xF8 (8|M0)          acc0.0<1>:ud  acc0.0<1;0>:ud    r53.1<0;0>:ud     r33.0<1>:ud      {I@7} // s0&s1|s2
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    24:w               {Compacted,I@7}
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    r53.4<0;1,0>:d   {I@7}
        bfn.0xFE (8|M0)          r46.0<1>:ud   acc2.0<1;0>:ud    r42.0<1;0>:ud     r37.0<1>:ud      {I@5} // s0|s1|s2
        bfn.0xFE (8|M0)          r50.0<1>:ud   acc0.0<1;0>:ud    r38.0<1;0>:ud     r40.0<1>:ud      {I@3} // s0|s1|s2
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,A@2}
// Matrix engine: 8 tokens x 32 K by 32 K x 8 rows, first column tile.
        dpas.8x8 (8|M0)          r16:d         null:d            r43:b             r96.0:b          {$11}
        shr (8|M0)               acc0.0<1>:ud  r15.0<1;1,0>:ud   r53.3<0;1,0>:d   {$5.dst}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        mov (8|M0)               r6.0<1>:uw    r10.0<2;1,0>:uw                  {$15.dst}
        bfn.0xF8 (8|M0)          r4.0<1>:ud    acc0.0<1;0>:ud    r52.7<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        mov (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:hf                   {A@1}
        add (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     -32:w               {Compacted}
        mov (8|M0)               r5.0<1>:f     r4.0<1;1,0>:d                    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r12.0<1>:f    r16.0<1;1,0>:d                   {Compacted,$11.dst}
        mov (8|M0)               r13.0<1>:f    r17.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r24.0<1>:f    r18.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r94.0<0;1,0>:f    acc0.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               acc2.0<1>:f   r95.0<0;1,0>:f    acc0.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               acc3.0<1>:f   r104.0<0;1,0>:f   acc0.0<1;1,0>:f  {$0.dst}
        mov (8|M0)               r4.0<1>:f     r19.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r5.0<1>:f     r20.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r21.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               r10.0<1>:f    r105.0<0;1,0>:f   acc0.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               r11.0<1>:f    r106.0<0;1,0>:f   acc0.0<1;1,0>:f  {$13.dst}
        mul (8|M0)               r6.0<1>:f     r107.0<0;1,0>:f   acc0.0<1;1,0>:f  {$1.dst}
        mad (8|M0)               r76.0<1>:f    r76.0<1;0>:f      acc1.0<1;0>:f     r12.0<1>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      acc2.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r72.0<1;0>:f      acc3.0<1;0>:f     r24.0<1>:f       {Compacted}
        mov (8|M0)               r12.0<1>:f    r22.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r108.0<0;1,0>:f   acc0.0<1;1,0>:f  {$2.dst}
        mov (8|M0)               r13.0<1>:f    r23.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r109.0<0;1,0>:f   acc0.0<1;1,0>:f  {$3.dst}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f      r10.0<1;0>:f      r4.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r65.0<1>:f    r65.0<1;0>:f      r11.0<1;0>:f      r5.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r64.0<1>:f    r64.0<1;0>:f      r6.0<1;0>:f       r8.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r63.0<1>:f    r63.0<1;0>:f      acc1.0<1;0>:f     r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r62.0<1>:f    r62.0<1;0>:f      acc0.0<1;0>:f     r13.0<1>:f       {Compacted,F@6}
(~f0.0) goto (8|M0)                          L20528                  L20528                
L14320:
        addc (8|M0)              r3.0<1>:ud    r110.0<0;1,0>:ud  r91.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     mov (1|M0)               r2.7<1>:f     0xF6EADDCF:f                              
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r54.1<0;0>:ud     r93.0<1>:ud     
        addc (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    0x2:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r3.0<1;1,0>:ud    0x4:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@5}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r3.0<1;1,0>:ud    0x8:ud              {AccWrEn,Compacted}
// Load a weight block's f16 d or the high scale bits (16 bits per lane, the lane's row).
        send.ugm (8|M0)          r5       r6      null:0  0x0            0x04100B80           {A@3,$15} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud  r4.0<1;1,0>:ud  
        sync.nop                             null                             {Compacted,$15.src}
        addc (8|M0)              r6.0<1>:ud    r18.0<1;1,0>:ud   r53.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r20.1<2>:ud   r7.0<1;1,0>:ud    r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r20.0<2>:d    r6.0<1;1,0>:d                   
// Load a weight block's f16 d or the high scale bits (16 bits per lane, the lane's row).
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04100B80           {A@3,$0} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load the lane's 16 bytes of nibbles for the sub-block (four dwords).
        send.ugm (8|M0)          r22      r20     null:0  0x0            0x04403580           {A@1,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r16.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r16.0<2>:d    r13.0<1;1,0>:d                  
(W)     mov (1|M0)               r6.0<1>:f     0x71594535:f                              
// Load the lane's low scale bits (one dword).
        send.ugm (8|M0)          r15      r16     null:0  0x0            0x04100580           {A@1,$10} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$1.dst}
        shr (8|M0)               r10.0<1>:ud   r22.0<1;1,0>:ud   24:w               {$0.src}
        shr (8|M0)               r8.0<1>:ud    r22.0<1;1,0>:ud   8:w              
        and (8|M0)               r11.0<1>:d    r22.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r4.0<1>:d     r10.0<1;1,0>:d    15:w               {Compacted,I@3}
        shr (8|M0)               r9.0<1>:ud    r22.0<1;1,0>:ud   16:w              
        and (8|M0)               r13.0<1>:d    r8.0<1;1,0>:d     15:w               {Compacted,I@4}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r11.0<1;1,0>:ud   0x3:uw              {I@4}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.0<1;1,0>:ud    0x3:uw              {I@4}
        and (8|M0)               r3.0<1>:d     r9.0<1;1,0>:d     15:w               {Compacted,I@4}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r13.0<1;1,0>:ud   0x3:uw              {I@4}
        sync.nop                             null                             {Compacted,$10.src}
(f0.1)  sel (8|M0)               r16.0<1>:d    r2.7<0;1,0>:d     -1079142271:d               {F@2}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r3.0<1;1,0>:ud    0x3:uw              {I@3}
(f1.1)  sel (8|M0)               r21.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   0xB:uw             
(f1.0)  sel (8|M0)               r17.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r13.0<1;1,0>:ud   0xB:uw             
(f0.1)  sel (8|M0)               r20.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
(f1.1)  sel (8|M0)               r7.0<1>:d     r6.0<0;1,0>:d     639175937:d               {F@1}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r3.0<1;1,0>:ud    0xB:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.0<1;1,0>:ud    0xB:uw             
(f1.0)  sel (8|M0)               r14.0<1>:d    r6.0<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.0   r19.0<1>:ud   r11.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.0   r32.0<1>:ud   r4.0<1;1,0>:ud    0x7:uw             
        shr (8|M0)               r4.0<1>:ud    r22.0<1;1,0>:ud   12:w              
        shl (8|M0)               r42.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted}
(f0.1)  sel (8|M0)               r18.0<1>:d    r6.0<0;1,0>:d     639175937:d              
(f1.1)  sel (8|M0)               r26.0<1>:d    r6.0<0;1,0>:d     639175937:d              
        and (8|M0)               r9.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted,I@4}
        cmp (8|M0)    (gt)f0.1   r28.0<1>:ud   r13.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.1   r30.0<1>:ud   r3.0<1;1,0>:ud    0x7:uw             
        shr (8|M0)               r3.0<1>:ud    r22.0<1;1,0>:ud   4:w              
        shl (8|M0)               r36.0<1>:d    r8.0<1;1,0>:d     3:w               {Compacted}
        bfn.0xD8 (8|M0)          r27.0<1>:ud   r19.0<1;0>:ud     r7.0<1;0>:ud      r16.0<1>:ud      // s0&s1|~s0&s2
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r9.0<1;1,0>:ud    0x3:uw              {I@6}
        and (8|M0)               r8.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted,I@4}
        shr (8|M0)               r7.0<1>:ud    r22.0<1;1,0>:ud   20:w              
        shl (8|M0)               r37.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted}
        bfn.0xD8 (8|M0)          acc2.0<1>:ud  r28.0<1;0>:ud     r14.0<1;0>:ud     r17.0<1>:ud      // s0&s1|~s0&s2
        and (8|M0)               acc0.0<1>:d   r36.0<1;1,0>:d    24:w               {Compacted,I@7}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0x3:uw              {I@5}
        and (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     15:w               {Compacted,I@5}
        shl (8|M0)               r34.0<1>:d    r22.0<1;1,0>:d    3:w               {Compacted}
(f0.1)  sel (8|M0)               r16.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        shr (8|M0)               r36.0<1>:ud   acc2.0<1;1,0>:ud  acc0.0<1;1,0>:d 
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0x3:uw              {I@4}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r8.0<1;1,0>:ud    0xB:uw             
        and (8|M0)               acc0.0<1>:d   r34.0<1;1,0>:d    24:w               {Compacted,I@5}
(f1.0)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        shl (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    8:w               {Compacted,I@5}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r22.0<1;1,0>:ud   0x3FFFFFFF:ud             
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r30.0<1;0>:ud     r18.0<1;0>:ud     r20.0<1>:ud      // s0&s1|~s0&s2
        shr (8|M0)               acc0.0<1>:ud  r27.0<1;1,0>:ud   acc0.0<1;1,0>:d 
(f1.1)  sel (8|M0)               r17.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    0xFF00:uw              {I@5}
(f0.1)  sel (8|M0)               r18.0<1>:d    r6.0<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r9.0<1;1,0>:ud    0xB:uw             
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r22.0<1;1,0>:ud   0xBFFFFFFF:ud             
(f1.0)  sel (8|M0)               r20.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        bfn.0xF8 (8|M0)          r36.0<1>:ud   acc0.0<1;0>:ud    r53.1<0;0>:ud     r36.0<1>:ud      {I@5} // s0&s1|s2
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0xB:uw             
        shl (8|M0)               r34.0<1>:d    r3.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r23.0<1;1,0>:ud   8:w              
        bfn.0xD8 (8|M0)          r33.0<1>:ud   r32.0<1;0>:ud     r26.0<1;0>:ud     r21.0<1>:ud      // s0&s1|~s0&s2
(f1.1)  sel (8|M0)               r11.0<1>:d    r6.0<0;1,0>:d     639175937:d              
(f0.1)  sel (8|M0)               r26.0<1>:d    r6.0<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.1   r27.0<1>:ud   r9.0<1;1,0>:ud    0x7:uw             
        cmp (8|M0)    (gt)f0.1   r21.0<1>:ud   r8.0<1;1,0>:ud    0x7:uw             
        and (8|M0)               r9.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted,I@6}
        and (8|M0)               r8.0<1>:d     r23.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r38.0<1>:d    r7.0<1;1,0>:d     3:w               {Compacted}
        and (8|M0)               acc2.0<1>:d   r37.0<1;1,0>:d    24:w               {Compacted}
(f1.0)  sel (8|M0)               r14.0<1>:d    r6.0<0;1,0>:d     639175937:d              
        shr (8|M0)               r7.0<1>:ud    r23.0<1;1,0>:ud   24:w              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0x3:uw              {I@5}
        cmp (8|M0)    (gt)f1.0   r29.0<1>:ud   r10.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r9.0<1;1,0>:ud    0x3:uw             
        and (8|M0)               acc0.0<1>:d   r42.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xD8 (8|M0)          r28.0<1>:ud   r27.0<1;0>:ud     r11.0<1;0>:ud     r16.0<1>:ud      // s0&s1|~s0&s2
        shr (8|M0)               r37.0<1>:ud   r33.0<1;1,0>:ud   acc2.0<1;1,0>:d 
        and (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     15:w               {Compacted,I@7}
        shl (8|M0)               r33.0<1>:d    r4.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r23.0<1;1,0>:ud   16:w              
        bfn.0xD8 (8|M0)          r19.0<1>:ud   r21.0<1;0>:ud     r18.0<1;0>:ud     r13.0<1>:ud      // s0&s1|~s0&s2
        shr (8|M0)               r42.0<1>:ud   r31.0<1;1,0>:ud   acc0.0<1;1,0>:d 
(f1.0)  sel (8|M0)               r16.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        and (8|M0)               r10.0<1>:d    r4.0<1;1,0>:d     15:w               {Compacted,I@4}
(f1.1)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (lt)f0.1   r31.0<1>:d    r22.0<1;1,0>:d    0:w              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0xB:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   0x3:uw             
        shl (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16:w               {Compacted,I@7}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r10.0<1;1,0>:ud   0x3:uw              {I@6}
        shl (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xD8 (8|M0)          r32.0<1>:ud   r31.0<1;0>:ud     r26.0<1;0>:ud     r20.0<1>:ud      {I@6} // s0&s1|~s0&s2
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16711680:d               {I@4}
(f1.0)  sel (8|M0)               r18.0<1>:d    r6.0<0;1,0>:d     639175937:d              
(f1.1)  sel (8|M0)               r20.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0xB:uw             
        bfn.0xD8 (8|M0)          r30.0<1>:ud   r29.0<1;0>:ud     r14.0<1;0>:ud     r17.0<1>:ud      // s0&s1|~s0&s2
        and (8|M0)               acc0.0<1>:d   r33.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xFE (8|M0)          r43.0<1>:ud   r36.0<1;0>:ud     r42.0<1;0>:ud     r37.0<1>:ud      {I@7} // s0|s1|s2
(f0.1)  sel (8|M0)               r17.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        shl (8|M0)               r36.0<1>:d    r3.0<1;1,0>:d     3:w               {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r9.0<1;1,0>:ud    0xB:uw             
        shr (8|M0)               r3.0<1>:ud    r23.0<1;1,0>:ud   4:w              
        and (8|M0)               acc2.0<1>:d   r38.0<1;1,0>:d    24:w               {Compacted}
(f1.0)  sel (8|M0)               r27.0<1>:d    r6.0<0;1,0>:d     639175937:d              
        shr (8|M0)               r33.0<1>:ud   r28.0<1;1,0>:ud   acc0.0<1;1,0>:d 
(f1.1)  sel (8|M0)               r26.0<1>:d    r6.0<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.0   r28.0<1>:ud   r9.0<1;1,0>:ud    0x7:uw             
        cmp (8|M0)    (gt)f1.1   r21.0<1>:ud   r8.0<1;1,0>:ud    0x7:uw             
        and (8|M0)               r8.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted,I@7}
        shr (8|M0)               r40.0<1>:ud   r22.0<1;1,0>:ud   25:w              
        and (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    24:w               {Compacted}
        shl (8|M0)               r42.0<1>:d    r4.0<1;1,0>:d     3:w               {Compacted}
        shl (8|M0)               r37.0<1>:d    r7.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r38.0<1>:ud   r30.0<1;1,0>:ud   acc2.0<1;1,0>:d 
(f0.1)  sel (8|M0)               r14.0<1>:d    r6.0<0;1,0>:d     639175937:d              
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    8:w               {Compacted,I@7}
        shr (8|M0)               r4.0<1>:ud    r23.0<1;1,0>:ud   12:w              
        shr (8|M0)               r7.0<1>:ud    r23.0<1;1,0>:ud   20:w              
        cmp (8|M0)    (gt)f0.1   r30.0<1>:ud   r10.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r8.0<1;1,0>:ud    0x3:uw              {I@7}
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    24:w               {Compacted}
        and (8|M0)               acc0.0<1>:d   r40.0<1;1,0>:d    24:w               {Compacted}
        shr (8|M0)               r34.0<1>:ud   r19.0<1;1,0>:ud   r34.0<1;1,0>:d  
        bfn.0xD8 (8|M0)          acc2.0<1>:ud  r28.0<1;0>:ud     r14.0<1;0>:ud     r16.0<1>:ud      {I@7} // s0&s1|~s0&s2
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    0xFF00:uw              {I@7}
        and (8|M0)               r9.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted,I@7}
        and (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     15:w               {Compacted,I@7}
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted}
        shr (8|M0)               r40.0<1>:ud   r32.0<1;1,0>:ud   acc0.0<1;1,0>:d 
        bfn.0xD8 (8|M0)          r19.0<1>:ud   r21.0<1;0>:ud     r18.0<1;0>:ud     r13.0<1>:ud      // s0&s1|~s0&s2
        shr (8|M0)               r36.0<1>:ud   acc2.0<1;1,0>:ud  r36.0<1;1,0>:d   {I@7}
        bfn.0xF8 (8|M0)          acc2.0<1>:ud  r34.0<1;0>:ud     r53.1<0;0>:ud     r33.0<1>:ud      {I@7} // s0&s1|s2
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x3:uw              {I@6}
        cmp (8|M0)    (gt)f1.1   r32.0<1>:ud   r11.0<1;1,0>:ud   0x7:uw             
(f0.1)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        shl (8|M0)               r34.0<1>:d    r23.0<1;1,0>:d    3:w               {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r9.0<1;1,0>:ud    0x3:uw             
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r23.0<1;1,0>:ud   0x3FFFFFFF:ud             
        and (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16711680:d               {I@7}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    24:w               {Compacted,I@7}
        shl (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    8:w               {Compacted,I@7}
        and (8|M0)               acc0.0<1>:d   r34.0<1;1,0>:d    24:w               {Compacted,I@6}
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r30.0<1;0>:ud     r26.0<1;0>:ud     r17.0<1>:ud      // s0&s1|~s0&s2
(f1.1)  sel (8|M0)               r16.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        bfn.0xFE (8|M0)          r47.0<1>:ud   acc2.0<1;0>:ud    r38.0<1;0>:ud     r40.0<1>:ud      {I@5} // s0|s1|s2
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    0xFF00:uw              {I@5}
        shr (8|M0)               acc0.0<1>:ud  r19.0<1;1,0>:ud   acc0.0<1;1,0>:d 
(f1.0)  sel (8|M0)               r17.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0xB:uw             
        bfn.0xD8 (8|M0)          r33.0<1>:ud   r32.0<1;0>:ud     r27.0<1;0>:ud     r20.0<1>:ud      // s0&s1|~s0&s2
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r9.0<1;1,0>:ud    0xB:uw             
(f0.1)  sel (8|M0)               r20.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r10.0<1;1,0>:ud   0xB:uw             
        bfn.0xF8 (8|M0)          r36.0<1>:ud   acc0.0<1;0>:ud    r53.1<0;0>:ud     r36.0<1>:ud      {I@7} // s0&s1|s2
        shl (8|M0)               r34.0<1>:d    r3.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r24.0<1;1,0>:ud   8:w              
        and (8|M0)               acc0.0<1>:d   r42.0<1;1,0>:d    24:w               {Compacted}
        and (8|M0)               acc2.0<1>:d   r37.0<1;1,0>:d    24:w               {Compacted}
(f1.1)  sel (8|M0)               r18.0<1>:d    r6.0<0;1,0>:d     639175937:d              
(f1.0)  sel (8|M0)               r11.0<1>:d    r6.0<0;1,0>:d     639175937:d              
(f0.1)  sel (8|M0)               r14.0<1>:d    r6.0<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r23.0<1;1,0>:ud   0xBFFFFFFF:ud             
        cmp (8|M0)    (gt)f1.0   r21.0<1>:ud   r8.0<1;1,0>:ud    0x7:uw             
        cmp (8|M0)    (gt)f0.1   r27.0<1>:ud   r9.0<1;1,0>:ud    0x7:uw             
        and (8|M0)               r8.0<1>:d     r24.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r9.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted,I@7}
        shl (8|M0)               r38.0<1>:d    r7.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r42.0<1>:ud   r31.0<1;1,0>:ud   acc0.0<1;1,0>:d 
        shr (8|M0)               r37.0<1>:ud   r33.0<1;1,0>:ud   acc2.0<1;1,0>:d 
        shr (8|M0)               r7.0<1>:ud    r24.0<1;1,0>:ud   24:w              
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r9.0<1;1,0>:ud    0x3:uw              {I@5}
        cmp (8|M0)    (lt)f1.0   r31.0<1>:d    r23.0<1;1,0>:d    0:w              
        shl (8|M0)               r33.0<1>:d    r4.0<1;1,0>:d     3:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0x3:uw             
        shr (8|M0)               r4.0<1>:ud    r24.0<1;1,0>:ud   16:w              
(f1.1)  sel (8|M0)               r26.0<1>:d    r6.0<0;1,0>:d     639175937:d              
        bfn.0xD8 (8|M0)          r28.0<1>:ud   r27.0<1;0>:ud     r11.0<1;0>:ud     r16.0<1>:ud      // s0&s1|~s0&s2
        cmp (8|M0)    (gt)f1.1   r29.0<1>:ud   r10.0<1;1,0>:ud   0x7:uw             
        and (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     15:w               {Compacted,I@7}
        and (8|M0)               r10.0<1>:d    r4.0<1;1,0>:d     15:w               {Compacted,I@5}
        bfn.0xD8 (8|M0)          r19.0<1>:ud   r21.0<1;0>:ud     r18.0<1;0>:ud     r13.0<1>:ud      // s0&s1|~s0&s2
        shl (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16:w               {Compacted}
(f0.1)  sel (8|M0)               r16.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
(f1.0)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0x3:uw              {I@5}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r8.0<1;1,0>:ud    0xB:uw             
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0x3:uw             
        shl (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    24:w               {Compacted}
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16711680:d               {I@7}
        and (8|M0)               acc2.0<1>:d   r33.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xD8 (8|M0)          r32.0<1>:ud   r31.0<1;0>:ud     r26.0<1;0>:ud     r20.0<1>:ud      // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r30.0<1>:ud   r29.0<1;0>:ud     r14.0<1;0>:ud     r17.0<1>:ud      // s0&s1|~s0&s2
(f0.1)  sel (8|M0)               r18.0<1>:d    r6.0<0;1,0>:d     639175937:d              
        bfn.0xFE (8|M0)          r44.0<1>:ud   r36.0<1;0>:ud     r42.0<1;0>:ud     r37.0<1>:ud      {I@5} // s0|s1|s2
(f1.0)  sel (8|M0)               r20.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
(f1.1)  sel (8|M0)               r17.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r11.0<1;1,0>:ud   0xB:uw             
        shl (8|M0)               r36.0<1>:d    r3.0<1;1,0>:d     3:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r9.0<1;1,0>:ud    0xB:uw             
        shr (8|M0)               r3.0<1>:ud    r24.0<1;1,0>:ud   4:w              
        shr (8|M0)               r40.0<1>:ud   r23.0<1;1,0>:ud   25:w              
        and (8|M0)               acc0.0<1>:d   r38.0<1;1,0>:d    24:w               {Compacted}
        shr (8|M0)               r33.0<1>:ud   r28.0<1;1,0>:ud   acc2.0<1;1,0>:d 
        shl (8|M0)               r37.0<1>:d    r7.0<1;1,0>:d     3:w               {Compacted}
        and (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted,I@5}
        and (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    24:w               {Compacted}
        shl (8|M0)               r42.0<1>:d    r4.0<1;1,0>:d     3:w               {Compacted}
(f0.1)  sel (8|M0)               r27.0<1>:d    r6.0<0;1,0>:d     639175937:d              
(f1.0)  sel (8|M0)               r26.0<1>:d    r6.0<0;1,0>:d     639175937:d              
        and (8|M0)               acc2.0<1>:d   r40.0<1;1,0>:d    24:w               {Compacted,I@7}
(f1.1)  sel (8|M0)               r14.0<1>:d    r6.0<0;1,0>:d     639175937:d              
        shr (8|M0)               r38.0<1>:ud   r30.0<1;1,0>:ud   acc0.0<1;1,0>:d 
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    8:w               {Compacted,I@7}
        shr (8|M0)               r4.0<1>:ud    r24.0<1;1,0>:ud   12:w              
        cmp (8|M0)    (gt)f0.1   r21.0<1>:ud   r8.0<1;1,0>:ud    0x7:uw             
        cmp (8|M0)    (gt)f1.1   r28.0<1>:ud   r9.0<1;1,0>:ud    0x7:uw             
        shr (8|M0)               r6.0<1>:ud    r24.0<1;1,0>:ud   20:w              
        cmp (8|M0)    (gt)f1.0   r30.0<1>:ud   r10.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r7.0<1;1,0>:ud    0x3:uw             
(W)     mov (1|M0)               r2.7<1>:f     0xF6EADDCF:f                              
        shr (8|M0)               r34.0<1>:ud   r19.0<1;1,0>:ud   r34.0<1;1,0>:d  
        shr (8|M0)               r40.0<1>:ud   r32.0<1;1,0>:ud   acc2.0<1;1,0>:d 
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted,I@7}
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    0xFF00:uw              {I@7}
        and (8|M0)               r8.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted,I@7}
        and (8|M0)               r9.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted,I@7}
        cmp (8|M0)    (gt)f0.1   r32.0<1>:ud   r11.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r24.0<1;1,0>:ud   0x3FFFFFFF:ud             
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xD8 (8|M0)          acc0.0<1>:ud  r28.0<1;0>:ud     r14.0<1;0>:ud     r16.0<1>:ud      // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r19.0<1>:ud   r21.0<1;0>:ud     r18.0<1;0>:ud     r13.0<1>:ud      // s0&s1|~s0&s2
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    24:w               {Compacted,I@7}
        and (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16711680:d               {I@7}
        bfn.0xF8 (8|M0)          acc2.0<1>:ud  r34.0<1;0>:ud     r53.1<0;0>:ud     r33.0<1>:ud      {I@7} // s0&s1|s2
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0x3:uw              {I@7}
(f1.0)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     -1079142271:d               {F@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r9.0<1;1,0>:ud    0x3:uw              {I@7}
        shr (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud  r36.0<1;1,0>:d   {I@7}
        shl (8|M0)               r34.0<1>:d    r24.0<1;1,0>:d    3:w               {Compacted}
        bfn.0xFE (8|M0)          r48.0<1>:ud   acc2.0<1;0>:ud    r38.0<1;0>:ud     r40.0<1>:ud      {I@7} // s0|s1|s2
        bfn.0xD8 (8|M0)          r33.0<1>:ud   r32.0<1;0>:ud     r27.0<1;0>:ud     r20.0<1>:ud      // s0&s1|~s0&s2
(f0.1)  sel (8|M0)               r20.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r7.0<1;1,0>:ud    0xB:uw             
(W)     mov (1|M0)               r10.0<1>:f    0x71594535:f                              
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r30.0<1;0>:ud     r26.0<1;0>:ud     r17.0<1>:ud      // s0&s1|~s0&s2
(f1.1)  sel (8|M0)               r16.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        shl (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    8:w               {Compacted,I@7}
        and (8|M0)               acc2.0<1>:d   r34.0<1;1,0>:d    24:w               {Compacted,I@7}
(f1.0)  sel (8|M0)               r17.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0xB:uw             
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r9.0<1;1,0>:ud    0xB:uw             
        and (8|M0)               acc0.0<1>:d   r37.0<1;1,0>:d    24:w               {Compacted}
(f0.1)  sel (8|M0)               r18.0<1>:d    r10.0<0;1,0>:d    639175937:d               {F@1}
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    0xFF00:uw              {I@7}
        shr (8|M0)               acc2.0<1>:ud  r19.0<1;1,0>:ud   acc2.0<1;1,0>:d 
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r24.0<1;1,0>:ud   0xBFFFFFFF:ud             
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    24:w               {Compacted}
        shr (8|M0)               r37.0<1>:ud   r33.0<1;1,0>:ud   acc0.0<1;1,0>:d 
(f1.1)  sel (8|M0)               r11.0<1>:d    r10.0<0;1,0>:d    639175937:d              
(f1.0)  sel (8|M0)               r14.0<1>:d    r10.0<0;1,0>:d    639175937:d              
        bfn.0xF8 (8|M0)          r36.0<1>:ud   acc2.0<1;0>:ud    r53.1<0;0>:ud     r36.0<1>:ud      {I@7} // s0&s1|s2
        shl (8|M0)               r33.0<1>:d    r4.0<1;1,0>:d     3:w               {Compacted}
        cmp (8|M0)    (gt)f1.1   r21.0<1>:ud   r7.0<1;1,0>:ud    0x7:uw             
        cmp (8|M0)    (gt)f1.0   r27.0<1>:ud   r8.0<1;1,0>:ud    0x7:uw             
        shl (8|M0)               r34.0<1>:d    r3.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r25.0<1;1,0>:ud   16:w              
        and (8|M0)               r7.0<1>:d     r25.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r25.0<1;1,0>:ud   8:w              
        shl (8|M0)               r38.0<1>:d    r6.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r42.0<1>:ud   r31.0<1;1,0>:ud   r42.0<1;1,0>:d  
(f0.1)  sel (8|M0)               r26.0<1>:d    r10.0<0;1,0>:d    639175937:d              
        shr (8|M0)               r6.0<1>:ud    r25.0<1;1,0>:ud   24:w              
        and (8|M0)               r8.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted,I@5}
        cmp (8|M0)    (lt)f1.1   r31.0<1>:d    r24.0<1;1,0>:d    0:w              
        cmp (8|M0)    (gt)f0.1   r29.0<1>:ud   r9.0<1;1,0>:ud    0x7:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r7.0<1;1,0>:ud    0x3:uw             
        and (8|M0)               r9.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted}
        bfn.0xD8 (8|M0)          r28.0<1>:ud   r27.0<1;0>:ud     r11.0<1;0>:ud     r16.0<1>:ud      // s0&s1|~s0&s2
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0x3:uw              {I@6}
        and (8|M0)               r11.0<1>:d    r6.0<1;1,0>:d     15:w               {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r9.0<1;1,0>:ud    0x3:uw              {I@4}
        bfn.0xD8 (8|M0)          r19.0<1>:ud   r21.0<1;0>:ud     r18.0<1;0>:ud     r13.0<1>:ud      // s0&s1|~s0&s2
        shl (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16:w               {Compacted}
(f1.1)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   0x3:uw              {I@5}
        shl (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xD8 (8|M0)          r30.0<1>:ud   r29.0<1;0>:ud     r14.0<1;0>:ud     r17.0<1>:ud      // s0&s1|~s0&s2
(f1.0)  sel (8|M0)               r16.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16711680:d               {I@6}
(f0.1)  sel (8|M0)               r17.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r7.0<1;1,0>:ud    0xB:uw             
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r8.0<1;1,0>:ud    0xB:uw             
        and (8|M0)               acc2.0<1>:d   r33.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xD8 (8|M0)          r32.0<1>:ud   r31.0<1;0>:ud     r26.0<1;0>:ud     r20.0<1>:ud      // s0&s1|~s0&s2
        bfn.0xFE (8|M0)          r45.0<1>:ud   r36.0<1;0>:ud     r42.0<1;0>:ud     r37.0<1>:ud      {I@6} // s0|s1|s2
(f1.1)  sel (8|M0)               r20.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        shl (8|M0)               r42.0<1>:d    r4.0<1;1,0>:d     3:w               {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r9.0<1;1,0>:ud    0xB:uw             
        shr (8|M0)               r4.0<1>:ud    r25.0<1;1,0>:ud   12:w              
        and (8|M0)               acc0.0<1>:d   r38.0<1;1,0>:d    24:w               {Compacted}
        shr (8|M0)               r33.0<1>:ud   r28.0<1;1,0>:ud   acc2.0<1;1,0>:d 
(f1.0)  sel (8|M0)               r18.0<1>:d    r10.0<0;1,0>:d    639175937:d              
(f0.1)  sel (8|M0)               r14.0<1>:d    r10.0<0;1,0>:d    639175937:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f0.1   r28.0<1>:ud   r8.0<1;1,0>:ud    0x7:uw             
        and (8|M0)               r8.0<1>:d     r4.0<1;1,0>:d     15:w               {Compacted,I@7}
        shl (8|M0)               r36.0<1>:d    r3.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r38.0<1>:ud   r30.0<1;1,0>:ud   acc0.0<1;1,0>:d 
(f1.1)  sel (8|M0)               r26.0<1>:d    r10.0<0;1,0>:d    639175937:d              
        shr (8|M0)               r3.0<1>:ud    r25.0<1;1,0>:ud   4:w              
        cmp (8|M0)    (gt)f1.1   r30.0<1>:ud   r9.0<1;1,0>:ud    0x7:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0x3:uw              {I@6}
        shr (8|M0)               r40.0<1>:ud   r24.0<1;1,0>:ud   25:w              
        shl (8|M0)               r37.0<1>:d    r6.0<1;1,0>:d     3:w               {Compacted}
(f1.0)  sel (8|M0)               r27.0<1>:d    r10.0<0;1,0>:d    639175937:d              
        shr (8|M0)               r6.0<1>:ud    r25.0<1;1,0>:ud   20:w              
        cmp (8|M0)    (gt)f1.0   r21.0<1>:ud   r7.0<1;1,0>:ud    0x7:uw             
        and (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted,I@7}
        bfn.0xD8 (8|M0)          r29.0<1>:ud   r28.0<1;0>:ud     r14.0<1;0>:ud     r16.0<1>:ud      // s0&s1|~s0&s2
        and (8|M0)               acc2.0<1>:d   r40.0<1;1,0>:d    24:w               {Compacted,I@7}
        and (8|M0)               r9.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted,I@5}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r7.0<1;1,0>:ud    0x3:uw              {I@4}
(f1.1)  sel (8|M0)               r16.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r7.0<1;1,0>:ud    0xB:uw             
        and (8|M0)               acc0.0<1>:d   r34.0<1;1,0>:d    24:w               {Compacted}
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    8:w               {Compacted}
        shr (8|M0)               r40.0<1>:ud   r32.0<1;1,0>:ud   acc2.0<1;1,0>:d 
        cmp (8|M0)    (gt)f1.0   r32.0<1>:ud   r11.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r9.0<1;1,0>:ud    0x3:uw              {I@7}
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r19.0<1;1,0>:ud   acc0.0<1;1,0>:d 
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    0xFF00:uw              {I@6}
        bfn.0xD8 (8|M0)          r19.0<1>:ud   r21.0<1;0>:ud     r18.0<1;0>:ud     r13.0<1>:ud      // s0&s1|~s0&s2
(f0.1)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
(f1.1)  sel (8|M0)               r18.0<1>:d    r10.0<0;1,0>:d    639175937:d              
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r25.0<1;1,0>:ud   0x3FFFFFFF:ud             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r25.0<1;1,0>:ud   0xBFFFFFFF:ud             
        and (8|M0)               acc2.0<1>:d   r36.0<1;1,0>:d    24:w               {Compacted}
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r30.0<1;0>:ud     r26.0<1;0>:ud     r17.0<1>:ud      // s0&s1|~s0&s2
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    24:w               {Compacted}
        and (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16711680:d               {I@7}
        bfn.0xF8 (8|M0)          acc0.0<1>:ud  acc0.0<1;0>:ud    r53.1<0;0>:ud     r33.0<1>:ud      {I@7} // s0&s1|s2
(f1.0)  sel (8|M0)               r17.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r8.0<1;1,0>:ud    0xB:uw             
        and (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    24:w               {Compacted}
        shr (8|M0)               r36.0<1>:ud   r29.0<1;1,0>:ud   acc2.0<1;1,0>:d 
(f1.1)  sel (8|M0)               r26.0<1>:d    r10.0<0;1,0>:d    639175937:d              
        shl (8|M0)               r34.0<1>:d    r25.0<1;1,0>:d    3:w               {Compacted}
        bfn.0xFE (8|M0)          r49.0<1>:ud   acc0.0<1;0>:ud    r38.0<1;0>:ud     r40.0<1>:ud      {I@7} // s0|s1|s2
        bfn.0xD8 (8|M0)          acc0.0<1>:ud  r32.0<1;0>:ud     r27.0<1;0>:ud     r20.0<1>:ud      // s0&s1|~s0&s2
(f0.1)  sel (8|M0)               r20.0<1>:d    r2.7<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   r27.0<1>:ud   r8.0<1;1,0>:ud    0x7:uw             
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r9.0<1;1,0>:ud    0xB:uw             
        and (8|M0)               acc2.0<1>:d   r42.0<1;1,0>:d    24:w               {Compacted}
        shl (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    8:w               {Compacted,I@7}
(f1.0)  sel (8|M0)               r11.0<1>:d    r10.0<0;1,0>:d    639175937:d              
        and (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    24:w               {Compacted,I@7}
        shr (8|M0)               r37.0<1>:ud   acc0.0<1;1,0>:ud  r37.0<1;1,0>:d  
        cmp (8|M0)    (gt)f1.0   r29.0<1>:ud   r9.0<1;1,0>:ud    0x7:uw             
        shl (8|M0)               r33.0<1>:d    r4.0<1;1,0>:d     3:w               {Compacted}
        shl (8|M0)               r38.0<1>:d    r6.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r42.0<1>:ud   r31.0<1;1,0>:ud   acc2.0<1;1,0>:d 
        and (8|M0)               r36.0<1>:d    r36.0<1;1,0>:d    0xFF00:uw              {I@7}
(f0.1)  sel (8|M0)               r14.0<1>:d    r10.0<0;1,0>:d    639175937:d              
        bfn.0xD8 (8|M0)          r28.0<1>:ud   r27.0<1;0>:ud     r11.0<1;0>:ud     r16.0<1>:ud      {I@7} // s0&s1|~s0&s2
        shr (8|M0)               acc2.0<1>:ud  r19.0<1;1,0>:ud   r34.0<1;1,0>:d   {I@7}
        and (8|M0)               acc0.0<1>:d   r33.0<1;1,0>:d    24:w               {Compacted,I@7}
        cmp (8|M0)    (gt)f0.1   r21.0<1>:ud   r7.0<1;1,0>:ud    0x7:uw             
        cmp (8|M0)    (lt)f0.1   r31.0<1>:d    r25.0<1;1,0>:d    0:w              
        shr (8|M0)               r40.0<1>:ud   r25.0<1;1,0>:ud   25:w              
        and (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    24:w               {Compacted,I@7}
        bfn.0xD8 (8|M0)          r30.0<1>:ud   r29.0<1;0>:ud     r14.0<1;0>:ud     r17.0<1>:ud      {I@7} // s0&s1|~s0&s2
        bfn.0xF8 (8|M0)          r36.0<1>:ud   acc2.0<1;0>:ud    r53.1<0;0>:ud     r36.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r33.0<1>:ud   r28.0<1;1,0>:ud   acc0.0<1;1,0>:d  {I@7}
        shl (8|M0)               r34.0<1>:d    r3.0<1;1,0>:d     3:w               {Compacted}
        bfn.0xD8 (8|M0)          r19.0<1>:ud   r21.0<1;0>:ud     r18.0<1;0>:ud     r13.0<1>:ud      {I@7} // s0&s1|~s0&s2
        and (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    24:w               {Compacted,I@7}
        bfn.0xD8 (8|M0)          acc0.0<1>:ud  r31.0<1;0>:ud     r26.0<1;0>:ud     r20.0<1>:ud      // s0&s1|~s0&s2
        shr (8|M0)               r38.0<1>:ud   r30.0<1;1,0>:ud   r38.0<1;1,0>:d   {I@7}
        shl (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    8:w               {Compacted,I@6}
        and (8|M0)               acc2.0<1>:d   r34.0<1;1,0>:d    24:w               {Compacted,I@6}
        shl (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16:w               {Compacted}
        shr (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud  r40.0<1;1,0>:d   {I@6}
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted,I@5}
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    0xFF00:uw              {I@5}
        shr (8|M0)               acc0.0<1>:ud  r19.0<1;1,0>:ud   acc2.0<1;1,0>:d 
        mov (8|M0)               r4.0<1>:d     r12.0<2;1,0>:uw                  {$0.dst}
        shl (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    24:w               {Compacted}
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    16711680:d               {I@7}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    24:w               {Compacted,I@7}
        and (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    16711680:d               {I@7}
        bfn.0xF8 (8|M0)          acc0.0<1>:ud  acc0.0<1;0>:ud    r53.1<0;0>:ud     r33.0<1>:ud      {I@7} // s0&s1|s2
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    r53.4<0;1,0>:d   {I@6}
        bfn.0xFE (8|M0)          r46.0<1>:ud   r36.0<1;0>:ud     r42.0<1;0>:ud     r37.0<1>:ud      {I@5} // s0|s1|s2
        bfn.0xFE (8|M0)          r50.0<1>:ud   acc0.0<1;0>:ud    r38.0<1;0>:ud     r40.0<1>:ud      {I@4} // s0|s1|s2
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,A@2}
// Second column tile.
        dpas.8x8 (8|M0)          r16:d         null:d            r43:b             r96.0:b          {$11}
        shr (8|M0)               acc0.0<1>:ud  r15.0<1;1,0>:ud   r53.3<0;1,0>:d   {$10.dst}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        mov (8|M0)               r7.0<1>:uw    r5.0<2;1,0>:uw                   {$15.dst}
        bfn.0xF8 (8|M0)          r4.0<1>:ud    acc0.0<1;0>:ud    r52.7<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        mov (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:hf                   {A@1}
        add (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     -32:w               {Compacted}
        mov (8|M0)               r6.0<1>:f     r4.0<1;1,0>:d                    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r13.0<1>:f    r16.0<1;1,0>:d                   {Compacted,$11.dst}
        mov (8|M0)               r12.0<1>:f    r17.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r24.0<1>:f    r18.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r94.0<0;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r95.0<0;1,0>:f    acc0.0<1;1,0>:f 
        mul (8|M0)               acc3.0<1>:f   r104.0<0;1,0>:f   acc0.0<1;1,0>:f 
        mov (8|M0)               r4.0<1>:f     r19.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r5.0<1>:f     r20.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r21.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               r11.0<1>:f    r105.0<0;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               r14.0<1>:f    r106.0<0;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               r6.0<1>:f     r107.0<0;1,0>:f   acc0.0<1;1,0>:f 
        mul (8|M0)               r7.0<1>:f     r108.0<0;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r68.0<1>:f    r68.0<1;0>:f      acc1.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r69.0<1;0>:f      acc2.0<1;0>:f     r12.0<1>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r73.0<1;0>:f      acc3.0<1;0>:f     r24.0<1>:f       {Compacted}
        mov (8|M0)               r13.0<1>:f    r23.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r12.0<1>:f    r22.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r109.0<0;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r70.0<1>:f    r70.0<1;0>:f      r11.0<1;0>:f      r4.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r71.0<1>:f    r71.0<1;0>:f      r14.0<1;0>:f      r5.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      r6.0<1;0>:f       r8.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r77.0<1>:f    r77.0<1;0>:f      r7.0<1;0>:f       r12.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r75.0<1>:f    r75.0<1;0>:f      acc0.0<1;0>:f     r13.0<1>:f       {Compacted}
L20528:
        join (8|M0)                          L20592                                
L20544:
(W)     add (1|M0)               r53.2<1>:d    r53.2<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r53.2<0;1,0>:ud   r41.4<0;1,0>:ud  {I@1}
// Next sub-block.
(f1.0)  goto.b (8|M0)                        L20592                  L6104                
// Store the 16 sums at y[id * n + row].
L20592:
        join (8|M0)                          L25280                                
L20608:
        addc (8|M0)              r3.0<1>:ud    r41.2<0;1,0>:ud   r61.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r51.0<0;1,0>:d    r41.1<0;1,0>:d  
        shl (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r111.0<1>:ud  r4.0<1;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r112.0<1>:ud  acc0.0<1;0>:ud    r6.0<1;0>:ud      r2.1<0>:ud       {I@1}
(f0.1)  goto (8|M0)                          L20904                  L20904                
L20720:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r53.0<0;1,0>:uw  {$2.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r53.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r41.3<0;1,0>:ud   0x1:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r111.0<1;1,0>:ud  r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r112.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane (a token's 8 or 16 rows), masked to live tokens and rows.
        send.ugm (8|M0)          null     r10     r76:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L20904                  L20968                
L20904:
        join (8|M0)                          L20968                                
L20920:
(W)     cmp (1|M0)    (lt)f1.1   r53.6<1>:ud   r41.3<0;1,0>:ud   0x3:uw              {$2.dst}
(W)     mov (1|M0)               r53.7<1>:d    -1:w                              
        goto (8|M0)                          L20968                  L21208                
L20968:
        join (8|M0)                          L21208                                
L20984:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r54.0<0;1,0>:uw  {$3.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r54.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r41.3<0;1,0>:d    2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r111.0<1;1,0>:ud  r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r112.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane (a token's 8 or 16 rows), masked to live tokens and rows.
        send.ugm (8|M0)          null     r10     r67:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L21208                  L21296                
L21176:
(W)     mov (1|M0)               r53.6<1>:d    -1:w                               {$2.dst}
(W)     mov (1|M0)               r53.7<1>:d    0:w                              
L21208:
        join (8|M0)                          L21296                                
L21224:
(W)     cmp (1|M0)    (lt)f1.0   r54.2<1>:ud   r41.3<0;1,0>:ud   0x4:uw              {$3.dst}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     cmp (1|M0)    (ne)f0.1   r55.4<1>:d    r53.7<0;1,0>:d    0:w               {I@3}
(W)     cmp (1|M0)    (ne)f0.0   r55.5<1>:d    r53.6<0;1,0>:d    0:w              
        goto (8|M0)                          L21296                  L21544                
L21296:
        join (8|M0)                          L21544                                
L21312:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r55.0<0;1,0>:uw  {$4.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r55.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r41.3<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r111.0<1;1,0>:ud  r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($12,$13)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r112.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane (a token's 8 or 16 rows), masked to live tokens and rows.
        send.ugm (8|M0)          null     r10     r72:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L21544                  L21648                
L21512:
(W)     mov (1|M0)               r54.2<1>:d    -1:w                               {$3.dst}
(W)     mov (2|M0)               r55.4<1>:d    0:w                              
L21544:
        join (8|M0)                          L21648                                
L21560:
(W)     cmp (1|M0)    (lt)f1.1   r54.3<1>:ud   r41.3<0;1,0>:ud   0x5:uw              {$3.dst}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     cmp (1|M0)    (ne)f1.0   r56.4<1>:d    r55.5<0;1,0>:d    0:w               {I@3}
(W)     cmp (1|M0)    (ne)f0.1   r56.5<1>:d    r55.4<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f0.0   r54.4<1>:d    r54.2<0;1,0>:d    0:w              
        goto (8|M0)                          L21648                  L21912                
L21648:
        join (8|M0)                          L21912                                
L21664:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r56.0<0;1,0>:uw  {$5.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r56.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r41.3<0;1,0>:d    4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r111.0<1;1,0>:ud  r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($12,$13,$14)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r112.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane (a token's 8 or 16 rows), masked to live tokens and rows.
        send.ugm (8|M0)          null     r10     r66:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L21912                  L22032                
L21864:
(W)     mov (1|M0)               r54.3<1>:d    -1:w                               {$3.dst}
(W)     mov (2|M0)               r56.4<1>:d    0:w                              
(W)     mov (1|M0)               r54.4<1>:d    0:w                              
L21912:
        join (8|M0)                          L22032                                
L21928:
(W)     cmp (1|M0)    (lt)f1.1   r54.5<1>:ud   r41.3<0;1,0>:ud   0x6:uw              {$3.dst}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     cmp (1|M0)    (ne)f1.0   r57.4<1>:d    r54.4<0;1,0>:d    0:w               {I@3}
(W)     cmp (1|M0)    (ne)f0.1   r57.5<1>:d    r56.5<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f0.0   r57.6<1>:d    r56.4<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f1.1   r57.7<1>:d    r54.3<0;1,0>:d    0:w              
        goto (8|M0)                          L22032                  L22280                
L22032:
        join (8|M0)                          L22280                                
L22048:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r57.0<0;1,0>:uw  {$6.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r57.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r41.3<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r111.0<1;1,0>:ud  r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r112.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane (a token's 8 or 16 rows), masked to live tokens and rows.
        send.ugm (8|M0)          null     r10     r65:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L22280                  L22416                
L22248:
(W)     mov (1|M0)               r54.5<1>:d    -1:w                               {$3.dst}
(W)     mov (4|M0)               r57.4<1>:d    0:w                              
L22280:
        join (8|M0)                          L22416                                
L22296:
(W)     cmp (1|M0)    (lt)f1.0   r54.6<1>:ud   r41.3<0;1,0>:ud   0x7:uw              {$3.dst}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     cmp (1|M0)    (ne)f0.1   r58.4<1>:d    r57.7<0;1,0>:d    0:w               {I@3}
(W)     cmp (1|M0)    (ne)f0.0   r58.5<1>:d    r57.6<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f1.1   r58.6<1>:d    r57.5<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f1.0   r58.7<1>:d    r57.4<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f0.1   r54.7<1>:d    r54.5<0;1,0>:d    0:w              
        goto (8|M0)                          L22416                  L22680                
L22416:
        join (8|M0)                          L22680                                
L22432:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r58.0<0;1,0>:uw  {$7.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r58.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r41.3<0;1,0>:d    6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r111.0<1;1,0>:ud  r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r112.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane (a token's 8 or 16 rows), masked to live tokens and rows.
        send.ugm (8|M0)          null     r10     r64:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L22680                  L22832                
L22632:
(W)     mov (1|M0)               r54.6<1>:d    -1:w                               {$3.dst}
(W)     mov (4|M0)               r58.4<1>:d    0:w                              
(W)     mov (1|M0)               r54.7<1>:d    0:w                              
L22680:
        join (8|M0)                          L22832                                
L22696:
(W)     cmp (1|M0)    (lt)f0.0   r55.1<1>:ud   r41.3<0;1,0>:ud   0x8:uw              {$4.dst}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     cmp (1|M0)    (ne)f1.1   r59.4<1>:d    r54.7<0;1,0>:d    0:w               {I@3}
(W)     cmp (1|M0)    (ne)f1.0   r59.5<1>:d    r58.7<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f0.1   r59.6<1>:d    r58.6<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f0.0   r59.7<1>:d    r58.5<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f1.1   r60.4<1>:d    r58.4<0;1,0>:d    0:w               {$9.dst}
(W)     cmp (1|M0)    (ne)f1.0   r60.5<1>:d    r54.6<0;1,0>:d    0:w              
        goto (8|M0)                          L22832                  L23384                
L22832:
        join (8|M0)                          L23384                                
L22848:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r59.0<0;1,0>:uw  {$8.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r59.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r41.3<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r111.0<1;1,0>:ud  r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r112.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane (a token's 8 or 16 rows), masked to live tokens and rows.
        send.ugm (8|M0)          null     r10     r63:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L23104                  L23104                
L23040:
(W)     mov (1|M0)               r55.1<1>:d    -1:w                               {$4.dst}
(W)     mov (4|M0)               r59.4<1>:d    0:w                              
(W)     mov (2|M0)               r60.4<1>:d    0:w                               {$9.dst}
        goto (8|M0)                          L23104                  L23384                
L23104:
        join (8|M0)                          L23384                                
L23120:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r60.0<0;1,0>:uw  {$9.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r60.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r55.1<1>:d    0:w                               {$4.dst}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r111.0<1;1,0>:ud  r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r59.4<1>:d    0:w                              
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r112.0<1;0>:ud    r8.0<0>:ud       {I@2}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
(W)     mov (1|M0)               r59.5<1>:d    0:w                              
// Store one sum per lane (a token's 8 or 16 rows), masked to live tokens and rows.
        send.ugm (8|M0)          null     r10     r62:1   0x0            0x04000584           {A@2,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(W)     mov (1|M0)               r59.6<1>:d    0:w                              
(W)     mov (1|M0)               r59.7<1>:d    0:w                              
(W)     mov (1|M0)               r60.4<1>:d    0:w                              
(W)     mov (1|M0)               r60.5<1>:d    0:w                              
L23384:
        join (8|M0)                          L25280                                
L23400:
(W)     or (1|M0)                r55.2<1>:d    r41.2<0;1,0>:d    8:w               {$4.dst}
        addc (8|M0)              r113.0<1>:ud  r111.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
(W)     cmp (8|M0)    (ge)f1.0   null<1>:ud    r55.2<0;1,0>:ud   r2.4<0;1,0>:ud   {I@2}
        add (8|M0)               r114.0<1>:ud  acc0.0<1;1,0>:ud  r112.0<1;1,0>:ud
(W&~f1.0) cmp (8|M0)  (eq)f1.0   null<1>:d     r51.0<0;1,0>:d    r41.1<0;1,0>:d  
(f1.0)  goto (8|M0)                          L23656                  L23656                
L23488:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r53.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r53.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r113.0<1;1,0>:ud  r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$2,$3,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r114.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane (a token's 8 or 16 rows), masked to live tokens and rows.
        send.ugm (8|M0)          null     r10     r68:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
L23656:
        join (8|M0)                          L25280                                
L23672:
(W)     cmp (8|M0)    (ge)f0.1   null<1>:ud    r55.2<0;1,0>:ud   r2.4<0;1,0>:ud  
(W&~f0.1) cmp (8|M0)  (ne)f0.1   null<1>:d     r59.6<0;1,0>:d    0:w              
(f0.1)  goto (8|M0)                          L23888                  L23888                
L23720:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r54.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r54.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r113.0<1;1,0>:ud  r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$2,$3,$5,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r114.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane (a token's 8 or 16 rows), masked to live tokens and rows.
        send.ugm (8|M0)          null     r10     r69:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
L23888:
        join (8|M0)                          L25280                                
L23904:
(W)     cmp (8|M0)    (ge)f0.0   null<1>:ud    r55.2<0;1,0>:ud   r2.4<0;1,0>:ud  
(W&~f0.0) cmp (8|M0)  (ne)f0.0   null<1>:d     r59.7<0;1,0>:d    0:w              
(f0.0)  goto (8|M0)                          L24120                  L24120                
L23952:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r55.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r55.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r113.0<1;1,0>:ud  r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$2,$3,$5,$6,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r114.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane (a token's 8 or 16 rows), masked to live tokens and rows.
        send.ugm (8|M0)          null     r10     r73:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
L24120:
        join (8|M0)                          L25280                                
L24136:
(W)     cmp (8|M0)    (ge)f1.1   null<1>:ud    r55.2<0;1,0>:ud   r2.4<0;1,0>:ud  
(W&~f1.1) cmp (8|M0)  (ne)f1.1   null<1>:d     r59.5<0;1,0>:d    0:w              
(f1.1)  goto (8|M0)                          L24352                  L24352                
L24184:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r56.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r56.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r113.0<1;1,0>:ud  r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$2,$3,$5,$6,$7,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r114.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane (a token's 8 or 16 rows), masked to live tokens and rows.
        send.ugm (8|M0)          null     r10     r70:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
L24352:
        join (8|M0)                          L25280                                
L24368:
(W)     cmp (8|M0)    (ge)f1.0   null<1>:ud    r55.2<0;1,0>:ud   r2.4<0;1,0>:ud  
(W&~f1.0) cmp (8|M0)  (ne)f1.0   null<1>:d     r60.4<0;1,0>:d    0:w              
(f1.0)  goto (8|M0)                          L24584                  L24584                
L24416:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r57.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r57.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r113.0<1;1,0>:ud  r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$2,$3,$5,$6,$7,$10,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r114.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane (a token's 8 or 16 rows), masked to live tokens and rows.
        send.ugm (8|M0)          null     r10     r71:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
L24584:
        join (8|M0)                          L25280                                
L24600:
(W)     cmp (8|M0)    (ge)f0.1   null<1>:ud    r55.2<0;1,0>:ud   r2.4<0;1,0>:ud  
(W&~f0.1) cmp (8|M0)  (ne)f0.1   null<1>:d     r59.4<0;1,0>:d    0:w              
(f0.1)  goto (8|M0)                          L24816                  L24816                
L24648:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r58.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r58.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r113.0<1;1,0>:ud  r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$2,$3,$5,$6,$7,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r114.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane (a token's 8 or 16 rows), masked to live tokens and rows.
        send.ugm (8|M0)          null     r10     r74:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
L24816:
        join (8|M0)                          L25280                                
L24832:
(W)     cmp (8|M0)    (ge)f0.0   null<1>:ud    r55.2<0;1,0>:ud   r2.4<0;1,0>:ud  
(W&~f0.0) cmp (8|M0)  (ne)f0.0   null<1>:d     r60.5<0;1,0>:d    0:w              
(f0.0)  goto (8|M0)                          L25048                  L25048                
L24880:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r59.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r59.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r113.0<1;1,0>:ud  r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r114.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane (a token's 8 or 16 rows), masked to live tokens and rows.
        send.ugm (8|M0)          null     r10     r77:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
L25048:
        join (8|M0)                          L25280                                
L25064:
(W)     cmp (8|M0)    (ge)f1.1   null<1>:ud    r55.2<0;1,0>:ud   r2.4<0;1,0>:ud  
(W&~f1.1) cmp (8|M0)  (ne)f1.1   null<1>:d     r55.1<0;1,0>:d    0:w              
(f1.1)  goto (8|M0)                          L25280                  L25280                
L25112:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r60.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r60.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r113.0<1;1,0>:ud  r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r114.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane (a token's 8 or 16 rows), masked to live tokens and rows.
        send.ugm (8|M0)          null     r10     r75:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
L25280:
        join (8|M0)                          L25296                                
L25296:
(W)     mov (8|M0)               r127.0<1>:f   r39.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L25320:
(W)     mov (16|M0)              null<1>:ud    0x60C6B6C0:ud                             
(W)     mov (16|M0)              null<1>:ud    0x63A32EFD:ud                             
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
