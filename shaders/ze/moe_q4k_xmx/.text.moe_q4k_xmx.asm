// moe_q4k_xmx(words, weights, counts, order, y, m, k, n, capacity): grouped Q4_K expert down projections
// on int8 activations with one row per routed slot. SIMD8; eight list entries and 16 output rows per
// thread. Baseline moe_q4k_xmx.cl.
// Registers: r40.. A operand, word `lane` of each of the eight slots' blocks; r19 / r24 B operands (ones,
// then the 4-bit q of the lane's row); r48 the activation sums, r32 the int32 products; each sum gets
// (product * d*scale - total * dmin*min) * activation scale.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Load the arguments.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r62.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r15.4<1>:d    r62.7<0;1,0>:d                   {A@1}
(W)     shl (1|M0)               r2.6<1>:d     r62.6<0;1,0>:d    7:w               {$0.dst}
(W)     shl (1|M0)               r3.0<1>:d     r15.4<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.1<1>:ud    r15.4<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r2.7<1>:d     r62.8<0;1,0>:ub   4:w              
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r6.1<2>:ud    r5.0<0;0>:ud      r3.1<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r63.0<1>:d    r2.6<0;1,0>:d     r2.7<0;1,0>:d   
// Load counts[expert], one dword.
(W)     send.ugm (1|M0)          r120     r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r63.0<0;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
(W)     shl (1|M0)               r63.1<1>:d    r62.1<0;1,0>:d    3:w               {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
(W&f1.1) cmp (8|M0)   (lt)f1.1   null<1>:ud    r63.1<0;1,0>:ud   r120.0<0;1,0>:ud {I@1}
(~f1.1) goto (8|M0)                          L11704                  L11704                
L312:
(W)     add (1|M0)               r63.2<1>:d    r120.0<0;1,0>:d   -r63.1<0;1,0>:d 
(W)     mul (1|M0)               acc0.0<1>:d   r15.4<0;1,0>:d    r2.10<0;1,0>:uw 
(W)     sel (1|M0)    (lt)f0.0   r2.6<1>:ud    r63.2<0;1,0>:ud   0x8:uw              {I@2}
(W)     mach (1|M0)              r3.0<1>:d     r15.4<0;1,0>:d    r2.5<0;1,0>:d   
(W)     add (1|M0)               r4.0<1>:d     r2.6<0;1,0>:d     -1:w               {Compacted,I@2}
(W)     add (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     r63.1<0;1,0>:d   {I@2}
(W)     cmp (1|M0)    (ne)f0.0   r9.0<1>:d     r4.0<0;1,0>:d     0:w               {I@2}
(W)     shl (1|M0)               r4.1<1>:d     r2.7<0;1,0>:d     2:w               {I@2}
(W)     sel (1|M0)    (lt)f0.0   r2.6<1>:ud    r4.0<0;1,0>:ud    0x2:uw             
(W)     addc (1|M0)              r5.0<1>:ud    r4.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r10.0<1>:d    r2.7<0;1,0>:d     -r9.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r4.1<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@3}
(W)     shl (1|M0)               r10.1<1>:d    r10.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r10.1<0;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r3.0<1>:ud    r10.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r4.2<1>:d     r4.1<0;1,0>:d     2:w              
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r6.0<1>:ud    r2.7<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     add3 (1|M0)              r14.1<2>:ud   r12.0<0;0>:ud     r3.0<0;0>:ud      r1.7<0>:ud       {I@2}
(W)     addc (1|M0)              r5.0<1>:ud    r4.2<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,F@1}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r4.0<0;1,0>:ud    0x3:uw             
(W)     sel (1|M0)    (lt)f0.0   r2.6<1>:ud    r4.0<0;1,0>:ud    0x4:uw             
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r6.0<0;0>:ud      r1.7<0>:ud       {I@5}
(W)     add (1|M0)               r9.0<1>:d     r2.7<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
(W)     shr (1|M0)               r6.0<1>:ud    r4.1<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r70      r8      null:0  0x0            0x02108580           {A@4,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shl (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r4.1<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d   
        sync.nop                             null                             {Compacted,$2.src}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r6.0<0;0>:ud      r1.7<0>:ud       {I@3}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r4.0<0;1,0>:ud    0x5:uw             
(W)     mov (1|M0)               r14.0<2>:f    r11.0<0;1,0>:f                   {Compacted}
(W)     shr (1|M0)               r10.0<1>:ud   r9.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r4.2<1>:d     r4.1<0;1,0>:d     2:w               {I@4}
(W)     addc (1|M0)              r11.0<1>:ud   r9.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,F@1}
(W)     add (1|M0)               r9.0<1>:d     r2.7<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@4}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r4.2<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@4}
(W)     shl (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@3}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r69      r14     null:0  0x0            0x02108580           {$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r2.6<1>:ud    r4.0<0;1,0>:ud    0x6:uw             
(W)     mov (1|M0)               r14.0<2>:f    r11.0<0;1,0>:f                   {Compacted,$3.src}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@2}
(W)     addc (1|M0)              r11.0<1>:ud   r9.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,A@1}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r68      r8      null:0  0x0            0x02108580           {$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add3 (1|M0)              r14.1<2>:ud   r12.0<0;0>:ud     r10.0<0;0>:ud     r1.7<0>:ud      
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,$4.src}
(W)     shr (1|M0)               r10.0<1>:ud   r9.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {A@1}
(W)     sel (1|M0)    (lt)f0.0   r9.0<1>:ud    r4.0<0;1,0>:ud    0x7:uw             
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r67      r14     null:0  0x0            0x02108580           {A@5,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shr (1|M0)               r6.0<1>:ud    r4.1<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add3 (1|M0)              r14.1<2>:ud   r12.0<0;0>:ud     r10.0<0;0>:ud     r1.7<0>:ud       {$5.src}
(W)     add (1|M0)               r10.0<1>:d    r2.7<0;1,0>:d     r9.0<0;1,0>:d    {Compacted,I@4}
(W)     add3 (1|M0)              r8.1<2>:ud    r5.0<0;0>:ud      r6.0<0;0>:ud      r1.7<0>:ud       {I@4}
(W)     addc (1|M0)              r5.0<1>:ud    r3.1<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@4}
(W)     shl (1|M0)               r10.1<1>:d    r10.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r12.0<1>:ud   r10.1<0;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r14.0<2>:f    r11.0<0;1,0>:f                   {Compacted}
(W)     shr (1|M0)               r6.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shr (1|M0)               r11.0<1>:ud   r10.0<0;1,0>:ud   30:w               {F@1}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r66      r8      null:0  0x0            0x02108580           {$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r65      r14     null:0  0x0            0x02108580           {$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$6.src}
(W)     add3 (1|M0)              r8.1<2>:ud    r7.0<0;0>:ud      r6.0<0;0>:ud      r1.7<0>:ud       {I@3}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
(W)     add3 (1|M0)              r14.1<2>:ud   r13.0<0;0>:ud     r11.0<0;0>:ud     r1.7<0>:ud       {I@2}
(W)     mov (1|M0)               r14.0<2>:f    r12.0<0;1,0>:f                   {Compacted}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r64      r8      null:0  0x0            0x02108580           {A@2,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r71      r14     null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shr (1|M0)               r63.3<1>:ud   r2.3<0;1,0>:ud    5:w              
(W)     mov (8|M0)               r15.0<1>:w    0x76543210:v                              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r63.3<0;1,0>:d    0:w               {I@2}
        mov (8|M0)               r94.0<1>:d    r15.0<1;1,0>:uw                  {I@2}
(~f0.1) goto (8|M0)                          L1632                  L1632                
L1424:
        mov (8|M0)               r93.0<1>:ud   0x0:ud                             
        mov (8|M0)               r92.0<1>:ud   0x0:ud                             
        mov (8|M0)               r91.0<1>:ud   0x0:ud                             
        mov (8|M0)               r90.0<1>:ud   0x0:ud                             
        mov (8|M0)               r89.0<1>:ud   0x0:ud                             
        mov (8|M0)               r88.0<1>:ud   0x0:ud                             
        mov (8|M0)               r87.0<1>:ud   0x0:ud                             
        mov (8|M0)               r86.0<1>:ud   0x0:ud                             
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1632                  L7032                
L1632:
        join (8|M0)                          L7032                                
L1648:
(W)     mul (1|M0)               acc0.0<1>:d   r2.2<0;1,0>:d     r63.6<0;1,0>:uw 
(W)     mach (1|M0)              r119.0<1>:d   r2.2<0;1,0>:d     r63.3<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:ud  r15.4<0;1,0>:ud   r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r5.0<1>:ud    r15.4<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r3.1<1>:ud    r2.3<0;1,0>:ud    2:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r2.6<1>:ud    r2.3<0;1,0>:ud    8:w              
(W)     addc (1|M0)              r6.0<1>:ud    r4.0<0;1,0>:ud    r63.0<0;1,0>:ud  {AccWrEn,I@2}
(W)     mul (1|M0)               r3.0<1>:d     r2.6<0;1,0>:d     144:w               {Compacted,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        addc (8|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r94.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r3.2<1>:ud    r7.0<0;1,0>:ud    r5.0<0;1,0>:ud   {Compacted,I@2}
(W)     or (1|M0)                r2.6<1>:d     r63.0<0;1,0>:d    8:w               {Compacted}
        add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r3.2<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r70.0<0;1,0>:d    r3.2<0;1,0>:uw   {Compacted,$2.dst}
(W)     mach (1|M0)              r116.0<1>:d   r70.0<0;1,0>:d    r3.1<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r69.0<0;1,0>:d    r3.2<0;1,0>:uw   {Compacted,$3.dst}
(W)     mach (1|M0)              r115.0<1>:d   r69.0<0;1,0>:d    r3.1<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r68.0<0;1,0>:d    r3.2<0;1,0>:uw   {Compacted,$4.dst}
(W)     mach (1|M0)              r114.0<1>:d   r68.0<0;1,0>:d    r3.1<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r67.0<0;1,0>:d    r3.2<0;1,0>:uw   {Compacted,$5.dst}
(W)     mach (1|M0)              r79.0<1>:d    r67.0<0;1,0>:d    r3.1<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r66.0<0;1,0>:d    r3.2<0;1,0>:uw   {Compacted,$6.dst}
(W)     mach (1|M0)              r78.0<1>:d    r66.0<0;1,0>:d    r3.1<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r65.0<0;1,0>:d    r3.2<0;1,0>:uw   {Compacted,$7.dst}
(W)     mach (1|M0)              r77.0<1>:d    r65.0<0;1,0>:d    r3.1<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r64.0<0;1,0>:d    r3.2<0;1,0>:uw   {Compacted,$8.dst}
(W)     mach (1|M0)              r76.0<1>:d    r64.0<0;1,0>:d    r3.1<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r71.0<0;1,0>:d    r3.2<0;1,0>:uw   {Compacted,$9.dst}
(W)     mach (1|M0)              r75.0<1>:d    r71.0<0;1,0>:d    r3.1<0;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    r3.0<0;1,0>:uw  
        mach (8|M0)              r5.0<1>:ud    r8.0<1;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r102.0<1>:d   r15.0<1;1,0>:uw                 
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:ud    r9.0<2;1,0>:uw  
        mach (8|M0)              r6.0<1>:d     r3.0<0;1,0>:ud    r9.0<1;1,0>:d   
        addc (8|M0)              r7.0<1>:ud    r8.0<1;1,0>:ud    0x8:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r63.4<1>:d    r1.0<0;1,0>:d                   
        add (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud  r9.0<1;1,0>:ud  
        mul (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    r3.0<0;1,0>:uw   {I@3}
        mach (8|M0)              r12.0<1>:ud   r7.0<1;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,Compacted}
(W)     mov (1|M0)               r63.6<1>:d    r1.1<0;1,0>:d                   
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:ud    r10.0<2;1,0>:uw  {I@5}
        mach (8|M0)              r13.0<1>:d    r3.0<0;1,0>:ud    r10.0<1;1,0>:d  
(W)     mov (1|M0)               r63.5<1>:d    r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r64.6<1>:d    r1.3<0;1,0>:d                   
(W)     mov (1|M0)               r64.5<1>:d    15:w                              
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r64.4<1>:d    0:w                              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r2.6<0;1,0>:ud    r2.4<0;1,0>:ud  
        mov (8|M0)               r101.0<1>:f   r4.0<1;1,0>:f                    {Compacted}
        add (8|M0)               r100.0<1>:d   r5.0<1;1,0>:d     r6.0<1;1,0>:d    {Compacted}
        mov (8|M0)               r97.0<1>:f    r11.0<1;1,0>:f                   {Compacted,I@7}
        add (8|M0)               r96.0<1>:d    r12.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@7}
// Loop over the k / 32 sub-blocks.
L2400:
(W)     shl (1|M0)               r4.0<1>:d     r64.4<0;1,0>:d    3:w               {Compacted,A@2}
(W)     mul (1|M0)               acc0.0<1>:d   r64.4<0;1,0>:d    r2.4<0;1,0>:uw  
        add3 (8|M0)              acc2.0<1>:d   r4.0<0;0>:d       r119.0<0;0>:d     r102.0<1>:d      {I@2}
(W)     mach (1|M0)              r5.0<1>:d     r64.4<0;1,0>:d    r2.2<0;1,0>:d   
        add (8|M0)               r8.0<1>:d     r116.0<0;1,0>:d   acc2.0<1;1,0>:d 
(W)     add (1|M0)               r2.6<1>:d     r5.0<0;1,0>:d     r70.0<0;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        add (8|M0)               r13.0<1>:d    r115.0<0;1,0>:d   acc2.0<1;1,0>:d 
(W)     shl (1|M0)               r2.7<1>:d     r2.6<0;1,0>:d     2:w               {I@3}
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r63.4<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
(W)     shr (1|M0)               r4.0<1>:ud    r2.6<0;1,0>:ud    30:w              
        shl (8|M0)               r6.0<1>:d     r13.0<1;1,0>:d    2:w               {Compacted,I@5}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$10.src}
(W)     add (1|M0)               r2.6<1>:d     r5.0<0;1,0>:d     r69.0<0;1,0>:d   {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r2.7<0;1,0>:ud    r63.4<0;1,0>:ud  {AccWrEn,I@7}
        add3 (8|M0)              r10.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r63.6<0>:ud      {A@1}
(W)     shl (1|M0)               r2.7<1>:d     r2.6<0;1,0>:d     2:w               {I@3}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@5}
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r63.4<0;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r9.0<1>:d     r114.0<0;1,0>:d   acc2.0<1;1,0>:d  {F@1}
// Gather word lane of one slot's int8 block, one dword per lane.
        send.ugm (8|M0)          r40      r10     null:0  0x0            0x04100580           {A@4,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
(W)     add3 (1|M0)              r12.1<2>:ud   r15.0<0;0>:ud     r4.0<0;0>:ud      r63.6<0>:ud      {I@4}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$11.src}
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@4}
(W)     shr (1|M0)               r4.0<1>:ud    r2.6<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r8.0<1>:ud    r2.7<0;1,0>:ud    r63.4<0;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r2.6<1>:d     r5.0<0;1,0>:d     r68.0<0;1,0>:d   {Compacted}
        add3 (8|M0)              r16.1<2>:ud   r10.0<1;0>:ud     r13.0<1;0>:ud     r63.6<0>:ud      {I@5}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d                   
(W)     shl (1|M0)               r2.7<1>:d     r2.6<0;1,0>:d     2:w               {I@4}
        add (8|M0)               r13.0<1>:d    r79.0<0;1,0>:d    acc2.0<1;1,0>:d 
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r63.4<0;1,0>:ud  {AccWrEn,Compacted}
// Load one slot's activation scale of this sub-block, one dword.
(W)     send.ugm (1|M0)          r106     r12     null:0  0x0            0x02108580           {$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        shl (8|M0)               r6.0<1>:d     r13.0<1;1,0>:d    2:w               {Compacted,I@3}
(W)     add3 (1|M0)              r12.1<2>:ud   r11.0<0;0>:ud     r4.0<0;0>:ud      r63.6<0>:ud      {$12.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r4.0<1>:ud    r2.6<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r8.0<1>:ud    r2.7<0;1,0>:ud    r63.4<0;1,0>:ud  {AccWrEn,F@1}
(W)     add (1|M0)               r2.6<1>:d     r5.0<0;1,0>:d     r67.0<0;1,0>:d   {Compacted}
// Gather word lane of one slot's int8 block, one dword per lane.
        send.ugm (8|M0)          r41      r16     null:0  0x0            0x04100580           {$13} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r63.6<0>:ud      {I@5}
(W)     shl (1|M0)               r2.7<1>:d     r2.6<0;1,0>:d     2:w               {I@3}
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r9.0<1>:d     r78.0<0;1,0>:d    acc2.0<1;1,0>:d 
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r63.4<0;1,0>:ud  {AccWrEn,Compacted}
// Load one slot's activation scale of this sub-block, one dword.
(W)     send.ugm (1|M0)          r105     r12     null:0  0x0            0x02108580           {$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@3}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r4.0<0;0>:ud      r63.6<0>:ud      {$14.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r4.0<1>:ud    r2.6<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r8.0<1>:ud    r2.7<0;1,0>:ud    r63.4<0;1,0>:ud  {AccWrEn,F@1}
(W)     add (1|M0)               r2.6<1>:d     r5.0<0;1,0>:d     r66.0<0;1,0>:d   {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r18.0<1;0>:ud     r13.0<1;0>:ud     r63.6<0>:ud      {I@4}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
(W)     shl (1|M0)               r2.7<1>:d     r2.6<0;1,0>:d     2:w               {I@4}
        add (8|M0)               r13.0<1>:d    r77.0<0;1,0>:d    acc2.0<1;1,0>:d 
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r63.4<0;1,0>:ud  {AccWrEn,Compacted}
// Load one slot's activation scale of this sub-block, one dword.
(W)     send.ugm (1|M0)          r104     r12     null:0  0x0            0x02108580           {$15} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// Gather word lane of one slot's int8 block, one dword per lane.
        send.ugm (8|M0)          r43      r14     null:0  0x0            0x04100580           {A@4,$0} // wr:2+0, rd:1; load.ugm.d32.a64
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        shl (8|M0)               r6.0<1>:d     r13.0<1;1,0>:d    2:w               {Compacted,I@3}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r4.0<0;0>:ud      r63.6<0>:ud      {$15.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$0.src}
(W)     shr (1|M0)               r4.0<1>:ud    r2.6<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r8.0<1>:ud    r2.7<0;1,0>:ud    r63.4<0;1,0>:ud  {AccWrEn,F@1}
(W)     add (1|M0)               r2.6<1>:d     r5.0<0;1,0>:d     r65.0<0;1,0>:d   {Compacted}
// Gather word lane of one slot's int8 block, one dword per lane.
        send.ugm (8|M0)          r42      r16     null:0  0x0            0x04100580           {$1} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r63.6<0>:ud      {I@5}
(W)     shl (1|M0)               r2.7<1>:d     r2.6<0;1,0>:d     2:w               {I@3}
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r9.0<1>:d     r76.0<0;1,0>:d    acc2.0<1;1,0>:d 
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r63.4<0;1,0>:ud  {AccWrEn,Compacted}
// Load one slot's activation scale of this sub-block, one dword.
(W)     send.ugm (1|M0)          r103     r12     null:0  0x0            0x02108580           {$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@3}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r4.0<0;0>:ud      r63.6<0>:ud      {$2.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r4.0<1>:ud    r2.6<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r8.0<1>:ud    r2.7<0;1,0>:ud    r63.4<0;1,0>:ud  {AccWrEn,F@1}
(W)     add (1|M0)               r2.6<1>:d     r5.0<0;1,0>:d     r64.0<0;1,0>:d   {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r18.0<1;0>:ud     r13.0<1;0>:ud     r63.6<0>:ud      {I@4}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
(W)     shl (1|M0)               r2.7<1>:d     r2.6<0;1,0>:d     2:w               {I@4}
        add (8|M0)               r13.0<1>:d    r75.0<0;1,0>:d    acc2.0<1;1,0>:d 
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r63.4<0;1,0>:ud  {AccWrEn,Compacted}
// Load one slot's activation scale of this sub-block, one dword.
(W)     send.ugm (1|M0)          r99      r12     null:0  0x0            0x02108580           {$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// Gather word lane of one slot's int8 block, one dword per lane.
        send.ugm (8|M0)          r45      r14     null:0  0x0            0x04100580           {A@4,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        shl (8|M0)               r6.0<1>:d     r13.0<1;1,0>:d    2:w               {Compacted,I@3}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r4.0<0;0>:ud      r63.6<0>:ud      {$3.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$4.src}
(W)     shr (1|M0)               r4.0<1>:ud    r2.6<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r8.0<1>:ud    r2.7<0;1,0>:ud    r63.4<0;1,0>:ud  {AccWrEn,F@1}
(W)     add (1|M0)               r2.6<1>:d     r5.0<0;1,0>:d     r71.0<0;1,0>:d   {Compacted}
// Gather word lane of one slot's int8 block, one dword per lane.
        send.ugm (8|M0)          r44      r16     null:0  0x0            0x04100580           {$5} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r9.0<1;0>:ud      r63.6<0>:ud      {I@5}
(W)     shl (1|M0)               r2.7<1>:d     r2.6<0;1,0>:d     2:w               {I@3}
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d                   
        addc (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    r63.4<0;1,0>:ud  {AccWrEn,Compacted}
// Load one slot's activation scale of this sub-block, one dword.
(W)     send.ugm (1|M0)          r98      r12     null:0  0x0            0x02108580           {$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,$6.src}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r2.7<0;1,0>:ud    r63.4<0;1,0>:ud  {AccWrEn,A@1}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r4.0<0;0>:ud      r63.6<0>:ud     
(W)     shr (1|M0)               r2.7<1>:ud    r64.4<0;1,0>:ud   3:w              
(W)     shr (1|M0)               r4.0<1>:ud    r2.6<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (8|M0)               r6.0<1>:f     0x1010101:f                               {I@7}
(W)     add3 (1|M0)              r10.1<2>:ud   r3.0<0;0>:ud      r4.0<0;0>:ud      r63.6<0>:ud      {I@1}
(W)     mul (1|M0)               r3.0<1>:d     r2.7<0;1,0>:d     144:w               {Compacted}
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$10.dst}
(W)     addc (1|M0)              r59.0<1>:ud   r63.5<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@2}
        mov (8|M0)               r19.0<1>:f    r6.0<0;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r127.0<1>:ud  r59.0<0;1,0>:ud   r101.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r64.7<1>:ud   r4.0<0;1,0>:ud    r64.6<0;1,0>:ud  {I@2}
(W)     shl (1|M0)               r6.0<1>:d     r64.4<0;1,0>:d    2:w               {Compacted,F@1}
        add3 (8|M0)              r126.0<1>:ud  acc0.0<1;0>:ud    r64.7<0;0>:ud     r100.0<1>:ud     {I@2}
        addc (8|M0)              r4.0<1>:ud    r127.0<1;1,0>:ud  0x2:ud              {AccWrEn,Compacted}
        mov (8|M0)               r20.0<1>:d    r6.1<0;1,0>:d                   
        mov (8|M0)               r21.0<1>:d    r6.2<0;1,0>:d                   
        mov (8|M0)               r22.0<1>:d    r6.3<0;1,0>:d                   
        mov (8|M0)               r23.0<1>:d    r6.4<0;1,0>:d                   
        mov (8|M0)               r24.0<1>:d    r6.5<0;1,0>:d                   
        mov (8|M0)               r25.0<1>:d    r6.6<0;1,0>:d                   
        mov (8|M0)               r26.0<1>:d    r6.7<0;1,0>:d                   
        add3 (8|M0)              r14.1<2>:ud   r18.0<1;0>:ud     r13.0<1;0>:ud     r63.6<0>:ud     
(W)     and (1|M0)               r63.7<1>:d    r6.0<0;1,0>:d     4:w               {Compacted,I@7}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r127.0<1;1,0>:ud  0x4:ud              {AccWrEn,Compacted}
// Load one slot's activation scale of this sub-block, one dword.
(W)     send.ugm (1|M0)          r95      r12     null:0  0x0            0x02108580           {$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r10.0<2>:f    r8.0<0;1,0>:f                    {Compacted}
(W)     and (1|M0)               r2.6<1>:d     r64.4<0;1,0>:d    7:w              
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$7.src}
// Gather word lane of one slot's int8 block, one dword per lane.
        send.ugm (8|M0)          r47      r14     null:0  0x0            0x04100580           {A@5,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,F@1}
// Load one slot's activation scale of this sub-block, one dword.
(W)     send.ugm (1|M0)          r83      r10     null:0  0x0            0x02108580           {$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        mov (8|M0)               r8.0<2>:d     r127.0<1;1,0>:d                 
(W)     shl (1|M0)               r5.0<1>:d     r2.6<0;1,0>:d     4:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M0)               r14.1<2>:ud   r12.0<1;1,0>:ud   r126.0<1;1,0>:ud {Compacted,I@3}
        add (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud    r126.0<1;1,0>:ud {Compacted,$9.src}
        mov (8|M0)               r8.1<2>:d     r126.0<1;1,0>:d                 
        mov (8|M0)               r14.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M0)               r10.0<2>:d    r4.0<1;1,0>:d                   
// Gather word lane of one slot's int8 block, one dword per lane.
        send.ugm (8|M0)          r46      r16     null:0  0x0            0x04100580           {$11} // wr:2+0, rd:1; load.ugm.d32.a64
// Load the weight block's f16 d or dmin, 16 bits per lane.
        send.ugm (8|M0)          r3       r8      null:0  0x0            0x04100B80           {A@3,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load the block's 12 bytes of 6-bit scales and mins.
        send.ugm (8|M0)          r56      r14     null:0  0x0            0x04302580           {A@2,$13} // wr:2+0, rd:3; load.ugm.d32x3.a64
(W)     and (1|M0)               r64.1<1>:d    r5.0<0;1,0>:d     96:w               {Compacted}
// Load the weight block's f16 d or dmin, 16 bits per lane.
        send.ugm (8|M0)          r5       r10     null:0  0x0            0x04100B80           {A@1,$14} // wr:2+0, rd:1; load.ugm.d16u32.a64
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.6<0;1,0>:ud    0x4:uw             
(W)     shl (1|M0)               r64.3<1>:d    r2.6<0;1,0>:d     3:w              
(W)     add (1|M0)               r64.2<1>:d    r64.3<0;1,0>:d    -32:w               {I@1}
        sync.allwr                           ($1,$4,$5,$8,$11,$13)                
// Matrix engine: A by ones, the sum of each slot's 32 activations.
        dpas.8x8 (8|M0)          r48:d         null:d            r19:b             r40.0:b          {$0}
        mov (8|M0)               r61.0<1>:uw   r3.0<2;1,0>:uw                   {$12.dst}
        mov (8|M0)               r60.0<1>:uw   r5.0<2;1,0>:uw                   {$14.dst}
(f1.0)  goto (8|M0)                          L4896                  L4896                
L4728:
        sync.nop                             null                             {Compacted,$13.dst}
        shr (8|M0)               acc0.0<1>:ud  r56.0<1;1,0>:ud   r64.2<0;1,0>:d   {I@4}
        shr (8|M0)               acc2.0<1>:ud  r57.0<1;1,0>:ud   r64.2<0;1,0>:d  
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r58.0<1;1,0>:ud   r64.2<0;1,0>:d  
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r118.0<1>:ud  acc0.0<1;0>:ud    r64.5<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r117.0<1>:ud  acc0.0<1;0>:ud    r64.5<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L4896                  L4960                
L4896:
        join (8|M0)                          L4960                                
L4912:
        shr (8|M0)               r3.0<1>:ud    r56.0<1;1,0>:ud   r64.3<0;1,0>:d   {$13.dst}
        shr (8|M0)               r4.0<1>:ud    r57.0<1;1,0>:ud   r64.3<0;1,0>:d  
        and (8|M0)               r118.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r117.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L4960:
        join (8|M0)                          L7032                                
L4976:
        addc (8|M0)              r3.0<1>:ud    r127.0<1;1,0>:ud  0x10:ud              {AccWrEn,Compacted}
        mov (8|M0)               r113.0<1>:f   r48.0<1;1,0>:d                   {Compacted,$0.dst}
        add (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  r126.0<1;1,0>:ud
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    r64.1<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r112.0<1>:f   r49.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r111.0<1>:f   r50.0<1;1,0>:d                   {Compacted}
        add (8|M0)               r8.1<2>:ud    r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r8.0<2>:d     r5.0<1;1,0>:d                   
        mov (8|M0)               r4.0<1>:f     r118.0<1;1,0>:ud                 {Compacted,I@2}
        sync.nop                             null                             {Compacted,I@1}
// Load the lane's 32 bytes of nibbles for the sub-block pair.
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04804580           {$1} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               acc0.0<1>:f   r60.0<1;1,0>:hf                 
        mov (8|M0)               acc1.0<1>:f   r61.0<1;1,0>:hf                 
        mov (8|M0)               r110.0<1>:f   r51.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r109.0<1>:f   r52.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@5}
        mov (8|M0)               r108.0<1>:f   r53.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r107.0<1>:f   r54.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r121.0<1>:f   r55.0<1;1,0>:d                   {Compacted}
        shr (8|M0)               r7.0<1>:ud    r10.0<1;1,0>:ud   r63.7<0;1,0>:d   {$1.dst}
        shr (8|M0)               r18.0<1>:ud   r11.0<1;1,0>:ud   r63.7<0;1,0>:d  
        shr (8|M0)               r19.0<1>:ud   r12.0<1;1,0>:ud   r63.7<0;1,0>:d  
        shr (8|M0)               r20.0<1>:ud   r13.0<1;1,0>:ud   r63.7<0;1,0>:d  
        shr (8|M0)               r21.0<1>:ud   r14.0<1;1,0>:ud   r63.7<0;1,0>:d  
        shr (8|M0)               r22.0<1>:ud   r15.0<1;1,0>:ud   r63.7<0;1,0>:d  
        shr (8|M0)               r23.0<1>:ud   r16.0<1;1,0>:ud   r63.7<0;1,0>:d  
        shr (8|M0)               r3.0<1>:ud    r17.0<1;1,0>:ud   r63.7<0;1,0>:d  
        and (8|M0)               r24.0<1>:d    r7.0<1;1,0>:d     252645135:d               {I@7}
        and (8|M0)               r25.0<1>:d    r18.0<1;1,0>:d    252645135:d               {I@7}
        and (8|M0)               r26.0<1>:d    r19.0<1;1,0>:d    252645135:d               {I@7}
        and (8|M0)               r27.0<1>:d    r20.0<1;1,0>:d    252645135:d               {I@7}
        and (8|M0)               r28.0<1>:d    r21.0<1;1,0>:d    252645135:d               {I@7}
        and (8|M0)               r29.0<1>:d    r22.0<1;1,0>:d    252645135:d               {I@7}
        and (8|M0)               r30.0<1>:d    r23.0<1;1,0>:d    252645135:d               {I@7}
        and (8|M0)               r31.0<1>:d    r3.0<1;1,0>:d     252645135:d               {I@7}
        mov (8|M0)               r7.0<1>:f     r117.0<1;1,0>:ud                 {Compacted,I@7}
        sync.nop                             null                             {Compacted,A@1}
// Matrix engine: A by the first column tile's q.
        dpas.8x8 (8|M0)          r32:d         null:d            r24:b             r40.0:b          {$11}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   -r113.0<1;1,0>:f {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   -r112.0<1;1,0>:f {Compacted}
        mul (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   -r111.0<1;1,0>:f {Compacted}
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   -r108.0<1;1,0>:f {Compacted}
        mov (8|M0)               r12.0<1>:f    r32.0<1;1,0>:d                   {Compacted,$11.dst}
        mov (8|M0)               r16.0<1>:f    r33.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r17.0<1>:f    r34.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r12.0<1>:f       {F@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc1.0<1;0>:f     r16.0<1>:f       {F@3}
        mov (8|M0)               r12.0<1>:f    r35.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   -r110.0<1;1,0>:f {Compacted}
        mov (8|M0)               r16.0<1>:f    r36.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   -r109.0<1;1,0>:f {Compacted}
        mad (8|M0)               r5.0<1>:f     r8.0<1;0>:f       acc1.0<1;0>:f     r17.0<1>:f       {Compacted,F@7}
        sync.nop                             null                             {Compacted,$12.dst}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r13.0<1;0>:f      r106.0<0>:f      {Compacted,F@7}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      acc3.0<1;0>:f     r105.0<0>:f      {Compacted,$14.dst}
        mov (8|M0)               r8.0<1>:f     r37.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      acc1.0<1;0>:f     r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r16.0<1>:f       {F@7}
        mov (8|M0)               r12.0<1>:f    r38.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   -r107.0<1;1,0>:f {Compacted}
        mov (8|M0)               r16.0<1>:f    r39.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -r121.0<1;1,0>:f {Compacted}
        sync.nop                             null                             {Compacted,$15.dst}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r5.0<1;0>:f       r104.0<0>:f      {Compacted,F@7}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc3.0<1;0>:f     r103.0<0>:f      {Compacted,$2.dst}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc2.0<1;0>:f     r99.0<0>:f       {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   r14.0<1;0>:f      acc1.0<1;0>:f     r8.0<1>:f        {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      acc1.0<1;0>:f     r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r16.0<1>:f       {F@7}
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      acc2.0<1;0>:f     r98.0<0>:f       {Compacted,$6.dst}
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      acc3.0<1;0>:f     r95.0<0>:f       {Compacted,$7.dst}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r83.0<0>:f       {Compacted,$9.dst}
(~f0.1) goto (8|M0)                          L6968                  L6968                
L5792:
        addc (8|M0)              r125.0<1>:ud  r59.0<0;1,0>:ud   r97.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r124.0<1>:ud  acc0.0<1;0>:ud    r64.7<0;0>:ud     r96.0<1>:ud     
        addc (8|M0)              r6.0<1>:ud    r125.0<1;1,0>:ud  0x2:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r4.0<2>:d     r125.0<1;1,0>:d                 
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r125.0<1;1,0>:ud  0x4:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.1<2>:d     r124.0<1;1,0>:d                  {I@5}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r8.1<2>:ud    r7.0<1;1,0>:ud    r124.0<1;1,0>:ud {Compacted,I@4}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        add (8|M0)               r14.1<2>:ud   r12.0<1;1,0>:ud   r124.0<1;1,0>:ud {Compacted,I@3}
        mov (8|M0)               r14.0<2>:d    r11.0<1;1,0>:d                  
// Load the weight block's f16 d or dmin, 16 bits per lane.
        send.ugm (8|M0)          r3       r4      null:0  0x0            0x04100B80           {$1} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load the weight block's f16 d or dmin, 16 bits per lane.
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04100B80           {A@3,$11} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load the block's 12 bytes of 6-bit scales and mins.
        send.ugm (8|M0)          r59      r14     null:0  0x0            0x04302580           {A@1,$10} // wr:2+0, rd:3; load.ugm.d32x3.a64
        mov (8|M0)               r49.0<1>:uw   r3.0<2;1,0>:uw                   {$1.dst}
        mov (8|M0)               r48.0<1>:uw   r10.0<2;1,0>:uw                  {$11.dst}
(f1.0)  goto (8|M0)                          L6184                  L6184                
L6024:
        shr (8|M0)               acc0.0<1>:ud  r59.0<1;1,0>:ud   r64.2<0;1,0>:d   {$10.dst}
        shr (8|M0)               acc2.0<1>:ud  r60.0<1;1,0>:ud   r64.2<0;1,0>:d  
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r61.0<1;1,0>:ud   r64.2<0;1,0>:d  
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r122.0<1>:ud  acc0.0<1;0>:ud    r64.5<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r123.0<1>:ud  acc0.0<1;0>:ud    r64.5<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L6184                  L6248                
L6184:
        join (8|M0)                          L6248                                
L6200:
        shr (8|M0)               r3.0<1>:ud    r59.0<1;1,0>:ud   r64.3<0;1,0>:d   {$10.dst}
        shr (8|M0)               r4.0<1>:ud    r60.0<1;1,0>:ud   r64.3<0;1,0>:d  
        and (8|M0)               r122.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r123.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L6248:
        join (8|M0)                          L6968                                
L6264:
        addc (8|M0)              r3.0<1>:ud    r125.0<1;1,0>:ud  0x10:ud              {AccWrEn,Compacted}
        add (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  r124.0<1;1,0>:ud
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    r64.1<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r8.1<2>:ud    r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r8.0<2>:d     r5.0<1;1,0>:d                   
        mov (8|M0)               r4.0<1>:f     r122.0<1;1,0>:ud                 {Compacted,I@2}
        sync.nop                             null                             {Compacted,I@1}
// Load the lane's 32 bytes of nibbles for the sub-block pair.
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04804580           {$12} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               acc0.0<1>:f   r48.0<1;1,0>:hf                 
        mov (8|M0)               acc1.0<1>:f   r49.0<1;1,0>:hf                 
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@3}
        shr (8|M0)               r7.0<1>:ud    r10.0<1;1,0>:ud   r63.7<0;1,0>:d   {$12.dst}
        shr (8|M0)               r18.0<1>:ud   r11.0<1;1,0>:ud   r63.7<0;1,0>:d  
        shr (8|M0)               r19.0<1>:ud   r12.0<1;1,0>:ud   r63.7<0;1,0>:d  
        shr (8|M0)               r20.0<1>:ud   r13.0<1;1,0>:ud   r63.7<0;1,0>:d  
        shr (8|M0)               r21.0<1>:ud   r14.0<1;1,0>:ud   r63.7<0;1,0>:d  
        shr (8|M0)               r22.0<1>:ud   r15.0<1;1,0>:ud   r63.7<0;1,0>:d  
        shr (8|M0)               r23.0<1>:ud   r16.0<1;1,0>:ud   r63.7<0;1,0>:d  
        shr (8|M0)               r3.0<1>:ud    r17.0<1;1,0>:ud   r63.7<0;1,0>:d  
        and (8|M0)               r24.0<1>:d    r7.0<1;1,0>:d     252645135:d               {I@7}
        and (8|M0)               r25.0<1>:d    r18.0<1;1,0>:d    252645135:d               {I@7}
        and (8|M0)               r26.0<1>:d    r19.0<1;1,0>:d    252645135:d               {I@7}
        and (8|M0)               r27.0<1>:d    r20.0<1;1,0>:d    252645135:d               {I@7}
        and (8|M0)               r28.0<1>:d    r21.0<1;1,0>:d    252645135:d               {I@7}
        and (8|M0)               r29.0<1>:d    r22.0<1;1,0>:d    252645135:d               {I@7}
        and (8|M0)               r30.0<1>:d    r23.0<1;1,0>:d    252645135:d               {I@7}
        and (8|M0)               r31.0<1>:d    r3.0<1;1,0>:d     252645135:d               {I@7}
        mov (8|M0)               r7.0<1>:f     r123.0<1;1,0>:ud                 {Compacted,I@7}
        sync.nop                             null                             {Compacted,A@1}
// Matrix engine: A by the second column tile's q.
        dpas.8x8 (8|M0)          r32:d         null:d            r24:b             r40.0:b          {$14}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   -r113.0<1;1,0>:f {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   -r112.0<1;1,0>:f {Compacted}
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   -r111.0<1;1,0>:f {Compacted}
        mul (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   -r110.0<1;1,0>:f {Compacted}
        mov (8|M0)               r12.0<1>:f    r32.0<1;1,0>:d                   {Compacted,$14.dst}
        mov (8|M0)               r16.0<1>:f    r33.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r20.0<1>:f    r34.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r8.0<1>:f     r35.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r12.0<1>:f       {F@4}
        mad (8|M0)               r17.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r16.0<1>:f       {F@4}
        mad (8|M0)               r4.0<1>:f     r14.0<1;0>:f      acc1.0<1;0>:f     r20.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r5.0<1>:f     r15.0<1;0>:f      acc1.0<1;0>:f     r8.0<1>:f        {Compacted,F@4}
        mov (8|M0)               r12.0<1>:f    r36.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   -r109.0<1;1,0>:f {Compacted}
        mov (8|M0)               r16.0<1>:f    r37.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   -r108.0<1;1,0>:f {Compacted}
        mov (8|M0)               r20.0<1>:f    r38.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   -r107.0<1;1,0>:f {Compacted}
        mov (8|M0)               r8.0<1>:f     r39.0<1;1,0>:d                   {Compacted}
        mul (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   -r121.0<1;1,0>:f {Compacted}
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r13.0<1;0>:f      r106.0<0>:f      {Compacted}
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r17.0<1;0>:f      r105.0<0>:f      {Compacted}
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r4.0<1;0>:f       r104.0<0>:f      {Compacted}
        mad (8|M0)               r81.0<1>:f    r81.0<1;0>:f      r5.0<1;0>:f       r103.0<0>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      acc1.0<1;0>:f     r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r11.0<1;0>:f      acc1.0<1;0>:f     r16.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r14.0<1;0>:f      acc1.0<1;0>:f     r20.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r15.0<1;0>:f      acc1.0<1;0>:f     r8.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      acc3.0<1;0>:f     r99.0<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      acc2.0<1;0>:f     r98.0<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r73.0<1;0>:f      acc0.0<1;0>:f     r95.0<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r72.0<1;0>:f      acc1.0<1;0>:f     r83.0<0>:f       {Compacted}
L6968:
        join (8|M0)                          L7032                                
L6984:
(W)     add (1|M0)               r64.4<1>:d    r64.4<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r64.4<0;1,0>:ud   r63.3<0;1,0>:ud  {I@1}
// Next sub-block.
(f0.0)  goto.b (8|M0)                        L7032                  L2400                
// Store the 16 sums at y[id * n + row].
L7032:
        join (8|M0)                          L11704                                
L7048:
        addc (8|M0)              r3.0<1>:ud    r63.0<0;1,0>:ud   r94.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r120.0<0;1,0>:d   r63.1<0;1,0>:d  
        shl (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        sync.allrd                           ($10,$13)                
        addc (8|M0)              r15.0<1>:ud   r4.0<1;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r2.1<0>:ud       {I@1}
(f1.1)  goto (8|M0)                          L7368                  L7368                
L7184:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r70.0<0;1,0>:uw  {$2.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r70.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r63.2<0;1,0>:ud   0x1:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r15.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r14.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane, masked to live slots and rows.
        send.ugm (8|M0)          null     r10     r87:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L7368                  L7432                
L7368:
        join (8|M0)                          L7432                                
L7384:
(W)     cmp (1|M0)    (lt)f1.1   r63.6<1>:ud   r63.2<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r63.3<1>:d    -1:w                              
        goto (8|M0)                          L7432                  L7672                
L7432:
        join (8|M0)                          L7672                                
L7448:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r69.0<0;1,0>:uw  {$3.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r69.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r63.2<0;1,0>:d    2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r15.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r14.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane, masked to live slots and rows.
        send.ugm (8|M0)          null     r10     r88:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L7672                  L7752                
L7640:
(W)     mov (1|M0)               r63.6<1>:d    -1:w                              
(W)     mov (1|M0)               r63.3<1>:d    0:w                              
L7672:
        join (8|M0)                          L7752                                
L7688:
(W)     cmp (1|M0)    (lt)f1.0   r63.7<1>:ud   r63.2<0;1,0>:ud   0x4:uw             
(W)     cmp (1|M0)    (ne)f0.1   r63.4<1>:d    r63.3<0;1,0>:d    0:w               {I@3}
(W)     cmp (1|M0)    (ne)f0.0   r63.5<1>:d    r63.6<0;1,0>:d    0:w              
        goto (8|M0)                          L7752                  L8000                
L7752:
        join (8|M0)                          L8000                                
L7768:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r68.0<0;1,0>:uw  {$4.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r68.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r63.2<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r15.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r14.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane, masked to live slots and rows.
        send.ugm (8|M0)          null     r10     r89:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L8000                  L8096                
L7968:
(W)     mov (1|M0)               r63.7<1>:d    -1:w                              
(W)     mov (2|M0)               r63.4<1>:d    0:w                              
L8000:
        join (8|M0)                          L8096                                
L8016:
(W)     cmp (1|M0)    (lt)f1.1   r64.1<1>:ud   r63.2<0;1,0>:ud   0x5:uw              {$8.dst}
(W)     cmp (1|M0)    (ne)f1.0   r64.4<1>:d    r63.5<0;1,0>:d    0:w               {I@3}
(W)     cmp (1|M0)    (ne)f0.1   r64.5<1>:d    r63.4<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f0.0   r63.3<1>:d    r63.7<0;1,0>:d    0:w              
        goto (8|M0)                          L8096                  L8360                
L8096:
        join (8|M0)                          L8360                                
L8112:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r67.0<0;1,0>:uw  {$5.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r67.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r63.2<0;1,0>:d    4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r15.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$10,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r14.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane, masked to live slots and rows.
        send.ugm (8|M0)          null     r10     r90:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L8360                  L8472                
L8312:
(W)     mov (1|M0)               r64.1<1>:d    -1:w                               {$8.dst}
(W)     mov (2|M0)               r64.4<1>:d    0:w                              
(W)     mov (1|M0)               r63.3<1>:d    0:w                              
L8360:
        join (8|M0)                          L8472                                
L8376:
(W)     cmp (1|M0)    (lt)f1.1   r65.1<1>:ud   r63.2<0;1,0>:ud   0x6:uw              {$7.dst}
(W)     cmp (1|M0)    (ne)f1.0   r63.4<1>:d    r63.3<0;1,0>:d    0:w               {I@3}
(W)     cmp (1|M0)    (ne)f0.1   r63.5<1>:d    r64.5<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f0.0   r63.6<1>:d    r64.4<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f1.1   r63.7<1>:d    r64.1<0;1,0>:d    0:w              
        goto (8|M0)                          L8472                  L8720                
L8472:
        join (8|M0)                          L8720                                
L8488:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r66.0<0;1,0>:uw  {$6.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r66.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r63.2<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r15.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$10,$11,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r14.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane, masked to live slots and rows.
        send.ugm (8|M0)          null     r10     r91:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L8720                  L8856                
L8688:
(W)     mov (1|M0)               r65.1<1>:d    -1:w                               {$7.dst}
(W)     mov (4|M0)               r63.4<1>:d    0:w                              
L8720:
        join (8|M0)                          L8856                                
L8736:
(W)     cmp (1|M0)    (lt)f1.0   r65.2<1>:ud   r63.2<0;1,0>:ud   0x7:uw              {$7.dst}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     cmp (1|M0)    (ne)f0.1   r64.4<1>:d    r63.7<0;1,0>:d    0:w               {I@3}
(W)     cmp (1|M0)    (ne)f0.0   r64.5<1>:d    r63.6<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f1.1   r64.6<1>:d    r63.5<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f1.0   r64.7<1>:d    r63.4<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f0.1   r63.3<1>:d    r65.1<0;1,0>:d    0:w              
        goto (8|M0)                          L8856                  L9120                
L8856:
        join (8|M0)                          L9120                                
L8872:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r65.0<0;1,0>:uw  {$7.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r65.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r63.2<0;1,0>:d    6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r15.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$10,$11,$12,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r14.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane, masked to live slots and rows.
        send.ugm (8|M0)          null     r10     r92:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L9120                  L9264                
L9072:
(W)     mov (1|M0)               r65.2<1>:d    -1:w                              
(W)     mov (4|M0)               r64.4<1>:d    0:w                               {$8.dst}
(W)     mov (1|M0)               r63.3<1>:d    0:w                              
L9120:
        join (8|M0)                          L9264                                
L9136:
(W)     cmp (1|M0)    (lt)f0.0   r65.1<1>:ud   r63.2<0;1,0>:ud   0x8:uw              {$7.dst}
(W)     cmp (1|M0)    (ne)f1.1   r63.4<1>:d    r63.3<0;1,0>:d    0:w               {I@3}
(W)     cmp (1|M0)    (ne)f1.0   r63.5<1>:d    r64.7<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f0.1   r63.6<1>:d    r64.6<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f0.0   r63.7<1>:d    r64.5<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (ne)f1.1   r64.4<1>:d    r64.4<0;1,0>:d    0:w               {$8.dst}
(W)     cmp (1|M0)    (ne)f1.0   r64.5<1>:d    r65.2<0;1,0>:d    0:w              
        goto (8|M0)                          L9264                  L9816                
L9264:
        join (8|M0)                          L9816                                
L9280:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r64.0<0;1,0>:uw  {$8.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r64.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r63.2<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r15.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$10,$11,$12,$13,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r14.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane, masked to live slots and rows.
        send.ugm (8|M0)          null     r10     r93:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L9536                  L9536                
L9472:
(W)     mov (1|M0)               r65.1<1>:d    -1:w                               {$7.dst}
(W)     mov (4|M0)               r63.4<1>:d    0:w                              
(W)     mov (2|M0)               r64.4<1>:d    0:w                              
        goto (8|M0)                          L9536                  L9816                
L9536:
        join (8|M0)                          L9816                                
L9552:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r71.0<0;1,0>:uw  {$9.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r71.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r65.1<1>:d    0:w                               {$7.dst}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r15.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r63.4<1>:d    0:w                              
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r14.0<1;0>:ud     r8.0<0>:ud       {I@2}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
(W)     mov (1|M0)               r63.5<1>:d    0:w                              
// Store one sum per lane, masked to live slots and rows.
        send.ugm (8|M0)          null     r10     r86:1   0x0            0x04000584           {A@2,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(W)     mov (1|M0)               r63.6<1>:d    0:w                              
(W)     mov (1|M0)               r63.7<1>:d    0:w                              
(W)     mov (1|M0)               r64.4<1>:d    0:w                              
(W)     mov (1|M0)               r64.5<1>:d    0:w                              
L9816:
        join (8|M0)                          L11704                                
L9832:
(W)     or (1|M0)                r64.1<1>:d    r63.0<0;1,0>:d    8:w               {Compacted,$8.dst}
        addc (8|M0)              r13.0<1>:ud   r15.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
(W)     cmp (8|M0)    (ge)f1.0   null<1>:ud    r64.1<0;1,0>:ud   r2.4<0;1,0>:ud   {I@2}
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r14.0<1;1,0>:ud 
(W&~f1.0) cmp (8|M0)  (eq)f1.0   null<1>:d     r120.0<0;1,0>:d   r63.1<0;1,0>:d  
(f1.0)  goto (8|M0)                          L10080                  L10080                
L9912:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r70.0<0;1,0>:uw  {$2.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r70.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r13.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$7,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r12.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane, masked to live slots and rows.
        send.ugm (8|M0)          null     r10     r85:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
L10080:
        join (8|M0)                          L11704                                
L10096:
(W)     cmp (8|M0)    (ge)f0.1   null<1>:ud    r64.1<0;1,0>:ud   r2.4<0;1,0>:ud  
(W&~f0.1) cmp (8|M0)  (ne)f0.1   null<1>:d     r63.6<0;1,0>:d    0:w              
(f0.1)  goto (8|M0)                          L10312                  L10312                
L10144:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r69.0<0;1,0>:uw  {$3.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r69.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r13.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$2,$7,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r12.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane, masked to live slots and rows.
        send.ugm (8|M0)          null     r10     r84:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
L10312:
        join (8|M0)                          L11704                                
L10328:
(W)     cmp (8|M0)    (ge)f0.0   null<1>:ud    r64.1<0;1,0>:ud   r2.4<0;1,0>:ud  
(W&~f0.0) cmp (8|M0)  (ne)f0.0   null<1>:d     r63.7<0;1,0>:d    0:w              
(f0.0)  goto (8|M0)                          L10544                  L10544                
L10376:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r68.0<0;1,0>:uw  {$4.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r68.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r13.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$2,$3,$7,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r12.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane, masked to live slots and rows.
        send.ugm (8|M0)          null     r10     r82:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
L10544:
        join (8|M0)                          L11704                                
L10560:
(W)     cmp (8|M0)    (ge)f1.1   null<1>:ud    r64.1<0;1,0>:ud   r2.4<0;1,0>:ud  
(W&~f1.1) cmp (8|M0)  (ne)f1.1   null<1>:d     r63.5<0;1,0>:d    0:w              
(f1.1)  goto (8|M0)                          L10776                  L10776                
L10608:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r67.0<0;1,0>:uw  {$5.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r67.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r13.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$2,$3,$4,$7,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r12.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane, masked to live slots and rows.
        send.ugm (8|M0)          null     r10     r81:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
L10776:
        join (8|M0)                          L11704                                
L10792:
(W)     cmp (8|M0)    (ge)f1.0   null<1>:ud    r64.1<0;1,0>:ud   r2.4<0;1,0>:ud  
(W&~f1.0) cmp (8|M0)  (ne)f1.0   null<1>:d     r64.4<0;1,0>:d    0:w              
(f1.0)  goto (8|M0)                          L11008                  L11008                
L10840:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r66.0<0;1,0>:uw  {$6.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r66.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r13.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$2,$3,$4,$5,$7,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r12.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane, masked to live slots and rows.
        send.ugm (8|M0)          null     r10     r80:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
L11008:
        join (8|M0)                          L11704                                
L11024:
(W)     cmp (8|M0)    (ge)f0.1   null<1>:ud    r64.1<0;1,0>:ud   r2.4<0;1,0>:ud  
(W&~f0.1) cmp (8|M0)  (ne)f0.1   null<1>:d     r63.4<0;1,0>:d    0:w              
(f0.1)  goto (8|M0)                          L11240                  L11240                
L11072:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r65.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r65.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r13.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r12.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane, masked to live slots and rows.
        send.ugm (8|M0)          null     r10     r74:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
L11240:
        join (8|M0)                          L11704                                
L11256:
(W)     cmp (8|M0)    (ge)f0.0   null<1>:ud    r64.1<0;1,0>:ud   r2.4<0;1,0>:ud  
(W&~f0.0) cmp (8|M0)  (ne)f0.0   null<1>:d     r64.5<0;1,0>:d    0:w              
(f0.0)  goto (8|M0)                          L11472                  L11472                
L11304:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r64.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r64.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r13.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r12.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane, masked to live slots and rows.
        send.ugm (8|M0)          null     r10     r73:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
L11472:
        join (8|M0)                          L11704                                
L11488:
(W)     cmp (8|M0)    (ge)f1.1   null<1>:ud    r64.1<0;1,0>:ud   r2.4<0;1,0>:ud  
(W&~f1.1) cmp (8|M0)  (ne)f1.1   null<1>:d     r65.1<0;1,0>:d    0:w              
(f1.1)  goto (8|M0)                          L11704                  L11704                
L11536:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r71.0<0;1,0>:uw  {$9.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.4<0;1,0>:ud    r71.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r13.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     or (1|M0)                r8.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r7.0<1;0>:ud      r12.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store one sum per lane, masked to live slots and rows.
        send.ugm (8|M0)          null     r10     r72:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
L11704:
        join (8|M0)                          L11720                                
L11720:
(W)     mov (8|M0)               r127.0<1>:f   r62.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L11744:
(W)     mov (16|M0)              null<1>:ud    0xE78B624B:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDB812AA3:ud                             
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
