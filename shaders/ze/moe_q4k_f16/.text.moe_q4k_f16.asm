// moe_q4k_f16(words, weights, counts, order, y, k, n, capacity): grouped Q4_K expert down projections on
// FP16 activations with one row per routed slot, weights interleaved by eight rows. SIMD8; eight list
// entries and 16 rows per thread, one 32-value sub-block of k per step. Baseline moe_q4k_f16.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Load the arguments.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r40.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r41.0<1>:d    r40.7<0;1,0>:d                   {A@1}
(W)     shl (1|M0)               r2.5<1>:d     r40.6<0;1,0>:d    7:w               {$0.dst}
(W)     shl (1|M0)               r3.0<1>:d     r41.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.1<1>:ud    r41.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r40.8<0;1,0>:ub   4:w              
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r6.1<2>:ud    r5.0<0;0>:ud      r3.1<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r41.2<1>:d    r2.5<0;1,0>:d     r2.6<0;1,0>:d   
// Load counts[expert], one dword; a group past the list or past n stops.
(W)     send.ugm (1|M0)          r44      r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r41.2<0;1,0>:ud   r2.3<0;1,0>:ud   {I@1}
(W)     shl (1|M0)               r41.1<1>:d    r40.1<0;1,0>:d    3:w               {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
(W&f0.1) cmp (8|M0)   (lt)f0.1   null<1>:ud    r41.1<0;1,0>:ud   r44.0<0;1,0>:ud  {I@1}
(~f0.1) goto (8|M0)                          L12344                  L12344                
L312:
(W)     mul (1|M0)               acc0.0<1>:ud  r41.0<0;1,0>:ud   r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r5.0<1>:ud    r41.0<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r41.3<1>:d    r44.0<0;1,0>:d    -r41.1<0;1,0>:d 
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r2.5<1>:ud    r41.3<0;1,0>:ud   0x8:uw              {I@2}
(W)     addc (1|M0)              r6.0<1>:ud    r4.0<0;1,0>:ud    r41.1<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)    (eq)f1.1   r3.0<1>:d     r2.5<0;1,0>:d     -1:w               {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.12<1>:hf   0.0:hf                             
(W)     shl (1|M0)               r3.2<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r3.1<1>:ud    r7.0<0;1,0>:ud    r5.0<0;1,0>:ud   {Compacted,I@2}
(W)     shr (1|M0)               r3.3<1>:ud    r6.0<0;1,0>:ud    30:w              
(W&f1.1) sel (1|M0)              r4.0<1>:d     r2.12<0;1,0>:w    4:w               {F@1}
(W)     addc (1|M0)              r9.0<1>:ud    r3.2<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@4}
(W)     shl (1|M0)               r8.0<1>:d     r3.1<0;1,0>:d     2:w               {Compacted,I@4}
(W)     sel (1|M0)    (lt)f0.0   r3.1<1>:ud    r3.0<0;1,0>:ud    0x2:uw             
(W)     sel (1|M0)    (lt)f0.0   r2.6<1>:ud    r3.0<0;1,0>:ud    0x3:uw             
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r10.0<1>:d    r8.0<0;1,0>:d     r3.3<0;1,0>:d    {Compacted,I@4}
(W)     shl (1|M0)               r7.0<1>:d     r3.1<0;1,0>:d     2:w               {Compacted,I@4}
(W)     addc (1|M0)              r5.0<1>:ud    r9.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r2.5<1>:ud    r11.0<0;0>:ud     r10.0<0;0>:ud     r1.7<0>:ud       {I@3}
(W)     sel (1|M0)    (lt)f0.0   r3.1<1>:ud    r3.0<0;1,0>:ud    0x4:uw             
(W)     shl (1|M0)               r4.0<1>:d     r2.6<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r9.0<0;1,0>:ud    r7.0<0;1,0>:ud   {AccWrEn,I@6}
(W)     sel (1|M0)    (lt)f0.0   r2.6<1>:ud    r3.0<0;1,0>:ud    0x5:uw             
(W)     add (1|M0)               r14.1<2>:ud   r6.0<0;1,0>:ud    r2.5<0;1,0>:ud   {I@3}
(W)     shl (1|M0)               r7.0<1>:d     r3.1<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r9.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r14.0<2>:f    r5.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r12.1<2>:d    r2.5<0;1,0>:d                   
(W)     sel (1|M0)    (lt)f0.0   r3.1<1>:ud    r3.0<0;1,0>:ud    0x6:uw             
(W)     add (1|M0)               r16.1<2>:ud   r10.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@4}
(W)     shl (1|M0)               r4.0<1>:d     r2.6<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     addc (1|M0)              r10.0<1>:ud   r9.0<0;1,0>:ud    r7.0<0;1,0>:ud   {AccWrEn}
// Load an entry of the expert's list (ids[i], kept for the stores), one dword.
(W)     send.ugm (1|M0)          r45      r12     null:0  0x0            0x02108580           {A@6,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r16.0<2>:f    r8.0<0;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r7.0<1>:d     r3.1<0;1,0>:d     2:w               {Compacted,I@5}
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r12.1<2>:ud   r5.0<0;1,0>:ud    r2.5<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     addc (1|M0)              r5.0<1>:ud    r9.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
// Load an entry of the expert's list (ids[i], kept for the stores), one dword.
(W)     send.ugm (1|M0)          r47      r14     null:0  0x0            0x02108580           {$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r12.0<2>:f    r6.0<0;1,0>:f                    {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r14.1<2>:ud   r8.0<0;1,0>:ud    r2.5<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     addc (1|M0)              r8.0<1>:ud    r9.0<0;1,0>:ud    r7.0<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r7.0<1>:w     0x76543210:v                              
(W)     sel (1|M0)    (lt)f0.0   r2.6<1>:ud    r3.0<0;1,0>:ud    0x7:uw             
(W)     mov (1|M0)               r14.0<2>:f    r10.0<0;1,0>:f                   {Compacted}
        mov (8|M0)               r54.0<1>:d    r7.0<1;1,0>:w                    {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@1}
// Load an entry of the expert's list (ids[i], kept for the stores), one dword.
(W)     send.ugm (1|M0)          r49      r12     null:0  0x0            0x02108580           {$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shl (1|M0)               r4.0<1>:d     r2.6<0;1,0>:d     2:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r2.5<0;1,0>:ud   {I@2}
        sel (8|M0)    (lt)f0.0   r10.0<1>:ud   r54.0<1;1,0>:ud   r3.0<0;1,0>:ud   {Compacted}
// Load an entry of the expert's list (ids[i], kept for the stores), one dword.
(W)     send.ugm (1|M0)          r48      r16     null:0  0x0            0x02108580           {$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r16.1<2>:ud   r6.0<0;1,0>:ud    r2.5<0;1,0>:ud   {$5.src}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     addc (1|M0)              r6.0<1>:ud    r9.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r5.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
        addc (8|M0)              r8.0<1>:ud    r9.0<0;1,0>:ud    r10.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
// Load an entry of the expert's list (ids[i], kept for the stores), one dword.
(W)     send.ugm (1|M0)          r52      r12     null:0  0x0            0x02108580           {$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load an entry of the expert's list (ids[i], kept for the stores), one dword.
(W)     send.ugm (1|M0)          r50      r14     null:0  0x0            0x02108580           {$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$6.src}
        add (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud   r2.5<0;1,0>:ud   {I@1}
        mov (8|M0)               r12.0<2>:d    r8.0<1;1,0>:d                   
(W)     add (1|M0)               r14.1<2>:ud   r5.0<0;1,0>:ud    r2.5<0;1,0>:ud   {$7.src}
// Lane i loads list entry min(i, live - 1): the slot whose activations' address lane i holds.
        send.ugm (8|M0)          r4       r12     null:0  0x0            0x04100580           {A@2,$8} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (1|M0)               r14.0<2>:f    r6.0<0;1,0>:f                    {Compacted}
(W)     shr (1|M0)               r5.0<1>:ud    r2.2<0;1,0>:ud    1:w              
// Load an entry of the expert's list (ids[i], kept for the stores), one dword.
(W)     send.ugm (1|M0)          r53      r14     null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// Load an entry of the expert's list (ids[i], kept for the stores), one dword.
(W)     send.ugm (1|M0)          r51      r16     null:0  0x0            0x02108580           {$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shr (1|M0)               r2.5<1>:ud    r2.2<0;1,0>:ud    8:w              
(W)     shr (1|M0)               r41.6<1>:ud   r2.2<0;1,0>:ud    5:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r41.6<0;1,0>:d    0:w               {I@1}
        mul (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    r5.0<0;1,0>:uw   {$8.dst}
        mach (8|M0)              r16.0<1>:ud   r4.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,$10.src}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r7.0<1>:d     r16.0<1;1,0>:d    2:w               {Compacted,I@2}
        shl (8|M0)               r6.0<1>:d     r15.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r3.0<1>:ud    r15.0<1;1,0>:ud   30:w              
        addc (8|M0)              r55.0<1>:ud   r6.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        or (8|M0)                r7.0<1>:d     r7.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r56.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r1.1<0>:ud       {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    0x480:uw             
(W)     mach (1|M0)              r9.0<1>:ud    r2.5<0;1,0>:ud    0x480:ud              {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r41.5<1>:d    r9.0<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r41.4<1>:ud   r8.0<0;1,0>:ud                   {I@2}
(~f1.1) goto (8|M0)                          L1776                  L1776                
L1568:
        mov (8|M0)               r64.0<1>:ud   0x0:ud                             
        mov (8|M0)               r65.0<1>:ud   0x0:ud                             
        mov (8|M0)               r66.0<1>:ud   0x0:ud                             
        mov (8|M0)               r67.0<1>:ud   0x0:ud                             
        mov (8|M0)               r68.0<1>:ud   0x0:ud                             
        mov (8|M0)               r69.0<1>:ud   0x0:ud                             
        mov (8|M0)               r70.0<1>:ud   0x0:ud                             
        mov (8|M0)               r71.0<1>:ud   0x0:ud                             
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L1776                  L8976                
L1776:
        join (8|M0)                          L8976                                
L1792:
(W)     mul (1|M0)               acc0.0<1>:ud  r41.0<0;1,0>:ud   r2.6<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r41.0<0;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r44.2<1>:f    r1.2<0;1,0>:f                   
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r44.3<1>:f    r1.3<0;1,0>:f                    {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r41.2<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r44.4<1>:d    15:w                              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud    3:w               {I@3}
(W)     add (1|M0)               r2.5<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r2.5<0;1,0>:d     29:w               {I@1}
(W)     shr (1|M0)               r2.6<1>:ud    r2.5<0;1,0>:ud    3:w              
(W)     or (1|M0)                r8.0<1>:d     r7.0<0;1,0>:d     r5.1<0;1,0>:d    {Compacted,I@2}
(W)     or (1|M0)                r2.5<1>:d     r41.2<0;1,0>:d    8:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r8.0<0;1,0>:ud    r41.8<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    r41.4<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:ud    r41.10<0;1,0>:uw
(W)     mach (1|M0)              r11.0<1>:d    r8.0<0;1,0>:ud    r41.5<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r41.4<0;1,0>:ud   r2.12<0;1,0>:uw 
(W)     add (1|M0)               r8.1<1>:d     r10.0<0;1,0>:d    r11.0<0;1,0>:d   {Compacted,I@2}
(W)     mach (1|M0)              r11.0<1>:d    r41.4<0;1,0>:ud   r2.6<0;1,0>:d   
(W)     addc (1|M0)              r3.0<1>:ud    r8.0<0;1,0>:ud    0x1:ud              {AccWrEn}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    r41.8<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    r41.4<0;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r3.1<1>:ud    r4.0<0;1,0>:ud    r2.6<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:ud    r41.10<0;1,0>:uw
(W)     mach (1|M0)              r7.0<1>:d     r3.0<0;1,0>:ud    r41.5<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r41.4<0;1,0>:ud   r3.2<0;1,0>:uw   {I@4}
(W)     add (1|M0)               r7.1<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mach (1|M0)              r7.0<1>:d     r41.4<0;1,0>:ud   r3.1<0;1,0>:d   
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r44.5<1>:d    0:w                              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r2.5<0;1,0>:ud    r2.3<0;1,0>:ud  
(W)     mov (1|M0)               r41.7<1>:ud   r9.0<0;1,0>:ud                  
(W)     add (1|M0)               r47.1<1>:d    r8.1<0;1,0>:d     r11.0<0;1,0>:d   {Compacted,$3.dst}
(W)     mov (1|M0)               r44.1<1>:ud   r5.0<0;1,0>:ud                  
(W)     add (1|M0)               r47.2<1>:d    r7.1<0;1,0>:d     r7.0<0;1,0>:d    {I@6}
// Loop over the k / 32 sub-blocks: eight slots' activations (A), then per column tile its 32 weights.
L2456:
(W)     mov (1|M0)               r2.7<2>:d     r56.0<0;1,0>:d                  
(W)     mov (1|M0)               r2.6<2>:d     r55.0<0;1,0>:d                  
(W)     mov (1|M0)               r6.1<2>:f     r56.1<0;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r3.0<1>:ud    r2.6<1;1,0>:ud                   {I@1}
(W)     mov (1|M0)               r6.0<2>:d     r55.1<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$13.src}
// Block read of one slot's 16 activation dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r4       r3      null:0  0x0            0x0220D580           {A@2,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r7.0<1>:f     r6.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (1|M0)               r2.7<2>:d     r56.3<0;1,0>:d                  
        sync.nop                             null                             {Compacted,F@1}
        sync.allrd                           ($11,$12)                
// Block read of one slot's 16 activation dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r8       r7      null:0  0x0            0x0220D580           {$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r2.6<2>:d     r55.3<0;1,0>:d                  
(W)     mov (1|M0)               r10.1<2>:d    r56.2<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (2|M0)               r3.0<1>:ud    r2.6<1;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r10.0<2>:d    r55.2<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$0.src}
// Block read of one slot's 16 activation dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r6       r3      null:0  0x0            0x0220D580           {A@2,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r11.0<1>:f    r10.0<1;1,0>:f                   {Compacted,I@1}
(W)     mov (1|M0)               r2.7<2>:d     r56.6<0;1,0>:d                  
        sync.nop                             null                             {Compacted,F@1}
// Block read of one slot's 16 activation dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r12      r11     null:0  0x0            0x0220D580           {$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r2.6<2>:f     r55.6<0;1,0>:f                  
(W)     mov (1|M0)               r10.1<2>:d    r56.5<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r3.0<1>:ud    r2.6<1;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r10.0<2>:d    r55.5<0;1,0>:d                  
(W)     shr (1|M0)               r2.6<1>:ud    r44.5<0;1,0>:ud   3:w              
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (2|M0)               r11.0<1>:f    r10.0<1;1,0>:f                   {Compacted,A@2}
(W)     and (1|M0)               r2.5<1>:d     r44.5<0;1,0>:d    7:w              
(W)     mov (8|M0)               r10.0<1>:f    7.826805e-03:f                              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r2.5<0;1,0>:ud    0x4:uw              {I@1}
        mov (8|M0)               r30.0<1>:f    r10.0<0;1,0>:f                   {Compacted,F@1}
        mov (8|M0)               r14.0<1>:d    r10.3<0;1,0>:d                   {$9.src}
        mov (8|M0)               r15.0<1>:d    r10.4<0;1,0>:d                  
        mov (8|M0)               r16.0<1>:d    r10.5<0;1,0>:d                  
        mov (8|M0)               r17.0<1>:d    r10.6<0;1,0>:d                  
        mov (8|M0)               r18.0<1>:d    r10.7<0;1,0>:d                  
        mov (8|M0)               r31.0<1>:d    r10.1<0;1,0>:d                  
        mov (8|M0)               r32.0<1>:d    r10.2<0;1,0>:d                  
        mov (8|M0)               r33.0<1>:d    r10.3<0;1,0>:d                  
        mov (8|M0)               r34.0<1>:d    r10.4<0;1,0>:d                  
        mov (8|M0)               r35.0<1>:d    r10.5<0;1,0>:d                  
        mov (8|M0)               r36.0<1>:d    r10.6<0;1,0>:d                  
        mov (8|M0)               r37.0<1>:d    r10.7<0;1,0>:d                  
(W)     shl (1|M0)               r44.7<1>:d    r2.5<0;1,0>:d     3:w              
        sync.nop                             null                             {Compacted,$2.dst}
(W)     add (1|M0)               r45.1<1>:d    r44.7<0;1,0>:d    -32:w               {I@1}
        mov (8|M0)               r80.0<1>:f    r4.0<1;1,0>:f                    {Compacted,$15.dst}
(W)     mov (1|M0)               r4.1<2>:d     r56.4<0;1,0>:d                   {F@1}
(W)     mov (1|M0)               r4.0<2>:d     r55.4<0;1,0>:d                  
        mov (8|M0)               r88.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
(W)     mov (2|M0)               r5.0<1>:f     r4.0<1;1,0>:f                    {Compacted,A@1}
        mov (8|M0)               r81.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$0.dst}
        mov (8|M0)               r89.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
// Block read of one slot's 16 activation dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r8       r5      null:0  0x0            0x0220D580           {A@1,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r4.1<2>:d     r56.7<0;1,0>:d                  
(W)     mov (1|M0)               r4.0<2>:d     r55.7<0;1,0>:d                  
        mov (8|M0)               r83.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (2|M0)               r5.0<1>:f     r4.0<1;1,0>:f                    {Compacted,A@1}
        mov (8|M0)               r91.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
// Block read of one slot's 16 activation dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r6       r3      null:0  0x0            0x0220D580           {A@1,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r82.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$8.dst}
        mov (8|M0)               r90.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
// Block read of one slot's 16 activation dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r12      r11     null:0  0x0            0x0220D580           {A@1,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mul (1|M0)               r3.0<1>:d     r2.6<0;1,0>:d     1152:w               {Compacted,$0.src}
        mov (8|M0)               r11.0<1>:f    r10.0<0;1,0>:f                   {Compacted,$1.src}
(W)     addc (1|M0)              r97.0<1>:ud   r44.2<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r98.0<1>:ud   r97.0<0;1,0>:ud   r41.7<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r44.6<1>:ud   r4.0<0;1,0>:ud    r44.3<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r2.6<2>:d     r98.0<0;1,0>:d                   {I@2}
        mov (8|M0)               r84.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$15.dst}
        mov (8|M0)               r92.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
// Block read of one slot's 16 activation dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r8       r5      null:0  0x0            0x0220D580           {A@1,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     shl (1|M0)               r5.0<1>:d     r2.5<0;1,0>:d     7:w               {Compacted,$8.src}
(W)     and (1|M0)               r45.2<1>:d    r5.0<0;1,0>:d     768:w               {Compacted,I@1}
        mov (8|M0)               r86.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$0.dst}
        mov (8|M0)               r94.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r44.5<0;1,0>:d    2:w               {Compacted,F@2}
        mov (8|M0)               r85.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$1.dst}
(W)     and (1|M0)               r45.3<1>:d    r6.0<0;1,0>:d     4:w               {Compacted,I@1}
        mov (8|M0)               r93.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r12.0<1>:d    r10.1<0;1,0>:d                   {F@2}
        mov (8|M0)               r13.0<1>:d    r10.2<0;1,0>:d                   {F@1}
        mov (8|M0)               r87.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$8.dst}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     addc (1|M0)              r4.0<1>:ud    r98.0<0;1,0>:ud   0x10:ud              {AccWrEn}
(W)     add3 (1|M0)              r45.4<1>:ud   r8.0<0;0>:ud      r44.6<0;0>:ud     r47.1<0>:ud      {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.7<2>:d     r45.4<0;1,0>:d                   {I@2}
(W)     mov (1|M0)               r4.2<2>:d     r4.0<0;1,0>:d                   
(W)     addc (1|M0)              r6.0<1>:ud    r98.0<0;1,0>:ud   0x20:ud              {AccWrEn}
(W)     add (1|M0)               r4.3<2>:ud    r7.0<0;1,0>:ud    r45.4<0;1,0>:ud  {I@4}
(W)     mov (2|M0)               r3.0<1>:ud    r2.6<1;1,0>:ud                   {I@4}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
// Block read: the eight rows' f16 d or dmin.
(W)     send.ugm (1|M0)          r99      r3      null:0  0x0            0x0210B580           {A@2,$15} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (2|M0)               r5.0<1>:ud    r4.2<1;1,0>:ud                  
(W)     addc (1|M0)              r3.0<1>:ud    r98.0<0;1,0>:ud   0x40:ud              {AccWrEn,$15.src}
// Block read: the eight rows' f16 d or dmin.
(W)     send.ugm (1|M0)          r100     r5      null:0  0x0            0x0210B580           {A@2,$0} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r98.0<0;1,0>:ud   0x60:ud              {AccWrEn,$0.src}
(W)     mov (1|M0)               r6.2<2>:d     r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r6.3<2>:ud    r8.0<0;1,0>:ud    r45.4<0;1,0>:ud 
(W)     mov (1|M0)               r2.6<2>:d     r3.0<0;1,0>:d                    {I@6}
(W)     add (1|M0)               r2.7<2>:ud    r10.0<0;1,0>:ud   r45.4<0;1,0>:ud  {I@6}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@6}
(W)     add (1|M0)               r5.3<2>:ud    r7.0<0;1,0>:ud    r45.4<0;1,0>:ud  {I@5}
        mov (8|M0)               r95.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
(W)     mov (2|M0)               r4.0<1>:ud    r2.6<1;1,0>:ud                   {I@3}
(W)     mov (2|M0)               r9.0<1>:ud    r6.2<1;1,0>:ud                   {F@1}
(W)     mov (2|M0)               r6.0<1>:ud    r5.2<1;1,0>:ud                   {I@3}
// Block read: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r102     r4      null:0  0x0            0x0210C580           {A@3,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Block read: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r101     r9      null:0  0x0            0x0210C580           {A@2,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Block read: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r103     r6      null:0  0x0            0x0210C580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Matrix engine: values 0-15 by ones.
        dpas.8x8 (8|M0)          r22:f         null:f            r11:hf            r80.0:hf         {$2}
// Matrix engine: values 16-31 by ones, accumulated: each slot's activation sum for the minimum.
        dpas.8x8 (8|M0)          r22:f         r22:f             r30:hf            r88.0:hf         {$2}
        mov (8|M0)               r73.0<1>:f    r22.0<1;1,0>:f                   {Compacted,$2.dst}
        mov (8|M0)               r74.0<1>:f    r23.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r75.0<1>:f    r24.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r76.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r77.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r78.0<1>:f    r27.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r79.0<1>:f    r28.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r96.0<1>:f    r29.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L4280                  L4280                
L4120:
        shr (8|M0)               acc0.0<1>:ud  r101.0<1;1,0>:ud  r45.1<0;1,0>:d   {$8.dst}
        shr (8|M0)               acc2.0<1>:ud  r102.0<1;1,0>:ud  r45.1<0;1,0>:d   {$1.dst}
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r103.0<1;1,0>:ud  r45.1<0;1,0>:d   {$14.dst}
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r104.0<1>:ud  acc0.0<1;0>:ud    r44.4<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r105.0<1>:ud  acc0.0<1;0>:ud    r44.4<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L4280                  L4344                
L4280:
        join (8|M0)                          L4344                                
L4296:
        shr (8|M0)               r3.0<1>:ud    r101.0<1;1,0>:ud  r44.7<0;1,0>:d   {$8.dst}
        shr (8|M0)               r4.0<1>:ud    r102.0<1;1,0>:ud  r44.7<0;1,0>:d   {$1.dst}
        and (8|M0)               r104.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r105.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L4344:
        join (8|M0)                          L8976                                
L4360:
(W)     addc (1|M0)              r3.0<1>:ud    r98.0<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.src}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r45.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r2.5<1>:ud    r4.0<0;1,0>:ud    r45.4<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$14.src}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r5.3<2>:ud    r6.0<0;1,0>:ud    r2.5<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r7.0<1>:ud    r5.2<1;1,0>:ud                   {I@1}
        sync.nop                             null                             {Compacted,$8.src}
// Block read: half of the sub-block pair's 8 nibble words per row.
(W)     send.ugm (1|M0)          r8       r7      null:0  0x0            0x0240E580           {A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r16.0<1>:ud   r7.0<0;1,0>:ud    0x80:ud              {AccWrEn}
(W)     add (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud  r7.1<0;1,0>:ud  
(W)     mov (1|M0)               r18.0<1>:f    r16.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r18.1<1>:ud   r17.0<0;1,0>:ud                  {I@1}
// Block read: half of the sub-block pair's 8 nibble words per row.
(W)     send.ugm (1|M0)          r12      r18     null:0  0x0            0x0240E580           {A@1,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        shr (8|M0)               r4.0<1>:ud    r8.0<1;1,0>:ud    r45.3<0;1,0>:d   {$3.dst}
        shr (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud    r45.3<0;1,0>:d  
        shr (8|M0)               r19.0<1>:ud   r10.0<1;1,0>:ud   r45.3<0;1,0>:d  
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     252645135:d               {I@3}
        and (8|M0)               r32.0<1>:d    r3.0<1;1,0>:d     252645135:d               {I@3}
        mov (8|M0)               r23.0<2>:hf   r4.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r7.0<4>:ub    r4.1<4;1,0>:ub                  
        mov (8|M0)               r17.0<4>:ub   r4.2<4;1,0>:ub                  
        mov (8|M0)               r18.0<4>:ub   r4.3<4;1,0>:ub                   {$4.src}
        and (8|M0)               r4.0<1>:d     r19.0<1;1,0>:d    252645135:d               {F@1}
        shr (8|M0)               r6.0<1>:ud    r11.0<1;1,0>:ud   r45.3<0;1,0>:d  
        mov (8|M0)               r8.0<4>:ub    r32.1<4;1,0>:ub                  {I@6}
        mov (8|M0)               r10.0<4>:ub   r32.3<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r4.1<4;1,0>:ub                   {I@4}
        shr (8|M0)               r20.0<1>:ud   r12.0<1;1,0>:ud   r45.3<0;1,0>:d   {$4.dst}
        mov (8|M0)               r16.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r12.0<2>:hf   r3.0<4;1,0>:ub                   {A@1}
        mov (8|M0)               r7.0<4>:ub    r32.2<4;1,0>:ub                  {F@4}
        and (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     252645135:d               {F@2}
        mov (8|M0)               r25.0<2>:hf   r32.0<4;1,0>:ub                 
        mov (8|M0)               r27.0<2>:hf   r4.0<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r4.2<4;1,0>:ub                  
        mov (8|M0)               r26.0<2>:hf   r7.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r25.1<2>:uw   r9.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r27.1<2>:uw   r12.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r26.1<2>:uw   r11.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r9.0<4>:ub    r4.3<4;1,0>:ub                  
        mov (8|M0)               r12.0<4>:ub   r10.3<4;1,0>:ub                  {I@6}
        mov (8|M0)               r11.0<4>:ub   r10.1<4;1,0>:ub                 
        and (8|M0)               r4.0<1>:d     r20.0<1;1,0>:d    252645135:d              
        shr (8|M0)               r5.0<1>:ud    r13.0<1;1,0>:ud   r45.3<0;1,0>:d  
        mov (8|M0)               r31.0<2>:hf   r18.0<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r10.2<4;1,0>:ub                 
        mov (8|M0)               r28.0<2>:hf   r8.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r7.0<2>:hf    r9.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r13.0<2>:hf   r11.0<4;1,0>:ub                  {A@2}
        mov (8|M0)               r8.0<2>:hf    r12.0<4;1,0>:ub                 
        shr (8|M0)               r21.0<1>:ud   r14.0<1;1,0>:ud   r45.3<0;1,0>:d  
        mov (8|M0)               r6.0<4>:ub    r4.1<4;1,0>:ub                  
        mov (8|M0)               r11.0<4>:ub   r4.3<4;1,0>:ub                   {F@2}
        mov (8|M0)               r24.0<2>:hf   r17.0<4;1,0>:ub                 
        mov (8|M0)               r23.1<2>:uw   r16.0<2;1,0>:uw                 
        mov (8|M0)               r29.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r30.0<2>:hf   r3.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r28.1<2>:uw   r7.0<2;1,0>:uw                  
        mov (8|M0)               r24.1<2>:uw   r31.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r29.1<2>:uw   r13.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r30.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.0<4>:ub    r4.2<4;1,0>:ub                  
        and (8|M0)               r10.0<1>:d    r5.0<1;1,0>:d     252645135:d              
        mov (8|M0)               r3.0<2>:hf    r11.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r31.0<2>:hf   r4.0<4;1,0>:ub                   {I@5}
        and (8|M0)               r4.0<1>:d     r21.0<1;1,0>:d    252645135:d               {F@1}
        shr (8|M0)               r22.0<1>:ud   r15.0<1;1,0>:ud   r45.3<0;1,0>:d  
        sync.nop                             null                             {Compacted,A@1}
// Matrix engine: first column tile, values 0-15.
        dpas.8x8 (8|M0)          r14:f         null:f            r23:hf            r80.0:hf         {$5}
        mov (8|M0)               r32.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r31.1<2>:uw   r7.0<2;1,0>:uw                  
        mov (8|M0)               r32.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r7.0<4>:ub    r10.3<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r4.1<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r10.1<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r10.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<2>:hf    r7.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r5.0<2>:hf    r3.0<4;1,0>:ub                   {I@3}
        and (8|M0)               r7.0<1>:d     r22.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r35.0<2>:hf   r4.0<4;1,0>:ub                  
        mov (8|M0)               r11.0<4>:ub   r4.3<4;1,0>:ub                  
        mov (8|M0)               r12.0<2>:hf   r8.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r34.0<2>:hf   r6.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r35.1<2>:uw   r5.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r8.0<4>:ub    r4.2<4;1,0>:ub                   {F@2}
        mov (8|M0)               r34.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r5.0<4>:ub    r7.3<4;1,0>:ub                   {I@5}
        mov (8|M0)               r9.0<4>:ub    r7.1<4;1,0>:ub                  
        mov (8|M0)               r33.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r7.2<4;1,0>:ub                  
        mov (8|M0)               r6.0<2>:hf    r11.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r36.0<2>:hf   r8.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r8.0<2>:hf    r5.0<4;1,0>:ub                  
        mov (8|M0)               r37.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r33.1<2>:uw   r12.0<2;1,0>:uw                  {F@6}
        mov (8|M0)               r38.0<2>:hf   r3.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r36.1<2>:uw   r6.0<2;1,0>:uw                   {A@5}
        mov (8|M0)               r37.1<2>:uw   r10.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r38.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               acc0.0<1>:f   r99.0<1;1,0>:hf                  {$15.dst}
        sync.nop                             null                             {Compacted,A@1}
// Matrix engine: first column tile, values 16-31, accumulated.
        dpas.8x8 (8|M0)          r14:f         r14:f             r31:hf            r88.0:hf         {$5}
        mov (8|M0)               r4.0<1>:f     r104.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r24.0<1>:f    r105.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               acc1.0<1>:f   r100.0<1;1,0>:hf                 {$0.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@3}
        mul (8|M0)               acc1.0<1>:f   -acc1.0<1;1,0>:f  r24.0<1;1,0>:f   {Compacted,F@3}
        mad (8|M0)               acc2.0<1>:f   r57.0<1;0>:f      acc0.0<1;0>:f     r14.0<1>:f       {Compacted,$5.dst}
        mad (8|M0)               acc3.0<1>:f   r60.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r58.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r59.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r61.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r72.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r62.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r63.0<1;0>:f      acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r73.0<1>:f      
        mad (8|M0)               r60.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r74.0<1>:f      
        mad (8|M0)               r58.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r75.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r59.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r76.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r61.0<1>:f    r7.0<1;0>:f       acc1.0<1;0>:f     r77.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r72.0<1>:f    r39.0<1;0>:f      acc1.0<1;0>:f     r78.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r62.0<1>:f    r42.0<1;0>:f      acc1.0<1;0>:f     r79.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r63.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f      
(~f1.1) goto (8|M0)                          L8856                  L8856                
L6256:
(W)     addc (1|M0)              r106.0<1>:ud  r97.0<0;1,0>:ud   r44.1<0;1,0>:ud  {AccWrEn,A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.6<2>:d     r106.0<0;1,0>:d                  {I@2}
(W)     add3 (1|M0)              r45.5<1>:ud   r4.0<0;0>:ud      r44.6<0;0>:ud     r47.2<0>:ud      {I@2}
(W)     addc (1|M0)              r5.0<1>:ud    r106.0<0;1,0>:ud  0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r2.7<2>:d     r45.5<0;1,0>:d                   {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (2|M0)               r3.0<1>:ud    r2.6<1;1,0>:ud                   {I@2}
(W)     addc (1|M0)              r8.0<1>:ud    r106.0<0;1,0>:ud  0x20:ud              {AccWrEn}
// Block read: the eight rows' f16 d or dmin.
(W)     send.ugm (1|M0)          r107     r3      null:0  0x0            0x0210B580           {A@2,$15} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                   
(W)     add (1|M0)               r5.3<2>:ud    r6.0<0;1,0>:ud    r45.5<0;1,0>:ud 
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r106.0<0;1,0>:ud  0x40:ud              {AccWrEn,$15.src}
(W)     mov (2|M0)               r7.0<1>:ud    r5.2<1;1,0>:ud                   {I@3}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r106.0<0;1,0>:ud  0x60:ud              {AccWrEn}
// Block read: the eight rows' f16 d or dmin.
(W)     send.ugm (1|M0)          r108     r7      null:0  0x0            0x0210B580           {A@3,$0} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$0.src}
(W)     mov (1|M0)               r8.2<2>:d     r8.0<0;1,0>:d                   
(W)     add (1|M0)               r8.3<2>:ud    r4.0<0;1,0>:ud    r45.5<0;1,0>:ud 
(W)     mov (1|M0)               r2.6<2>:d     r3.0<0;1,0>:d                   
(W)     add (1|M0)               r2.7<2>:ud    r10.0<0;1,0>:ud   r45.5<0;1,0>:ud  {I@6}
(W)     add (1|M0)               r4.1<2>:ud    r7.0<0;1,0>:ud    r45.5<0;1,0>:ud  {I@5}
(W)     mov (1|M0)               r4.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@4}
(W)     mov (2|M0)               r9.0<1>:ud    r8.2<1;1,0>:ud                  
(W)     mov (2|M0)               r5.0<1>:ud    r2.6<1;1,0>:ud                   {I@3}
(W)     mov (2|M0)               r8.0<1>:f     r4.0<1;1,0>:f                    {Compacted,A@1}
// Block read: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r109     r9      null:0  0x0            0x0210C580           {A@2,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,I@1}
// Block read: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r110     r5      null:0  0x0            0x0210C580           {$13} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Block read: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r111     r8      null:0  0x0            0x0210C580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(f0.0)  goto (8|M0)                          L6880                  L6880                
L6720:
        shr (8|M0)               acc0.0<1>:ud  r109.0<1;1,0>:ud  r45.1<0;1,0>:d   {$11.dst}
        shr (8|M0)               acc2.0<1>:ud  r110.0<1;1,0>:ud  r45.1<0;1,0>:d   {$13.dst}
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r111.0<1;1,0>:ud  r45.1<0;1,0>:d   {$12.dst}
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r112.0<1>:ud  acc0.0<1;0>:ud    r44.4<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r113.0<1>:ud  acc0.0<1;0>:ud    r44.4<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L6880                  L6944                
L6880:
        join (8|M0)                          L6944                                
L6896:
        shr (8|M0)               r3.0<1>:ud    r109.0<1;1,0>:ud  r44.7<0;1,0>:d   {$11.dst}
        shr (8|M0)               r4.0<1>:ud    r110.0<1;1,0>:ud  r44.7<0;1,0>:d   {$13.dst}
        and (8|M0)               r112.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r113.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L6944:
        join (8|M0)                          L8856                                
L6960:
(W)     addc (1|M0)              r3.0<1>:ud    r106.0<0;1,0>:ud  0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r45.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r2.5<1>:ud    r4.0<0;1,0>:ud    r45.5<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r5.3<2>:ud    r6.0<0;1,0>:ud    r2.5<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r7.0<1>:ud    r5.2<1;1,0>:ud                   {I@1}
        sync.allrd                           ($11,$12)                
// Block read: half of the sub-block pair's 8 nibble words per row.
(W)     send.ugm (1|M0)          r8       r7      null:0  0x0            0x0240E580           {A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r16.0<1>:ud   r7.0<0;1,0>:ud    0x80:ud              {AccWrEn}
(W)     add (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud  r7.1<0;1,0>:ud  
(W)     mov (1|M0)               r18.0<1>:f    r16.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r18.1<1>:ud   r17.0<0;1,0>:ud                  {I@1}
// Block read: half of the sub-block pair's 8 nibble words per row.
(W)     send.ugm (1|M0)          r12      r18     null:0  0x0            0x0240E580           {A@1,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        shr (8|M0)               r4.0<1>:ud    r8.0<1;1,0>:ud    r45.3<0;1,0>:d   {$6.dst}
        shr (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud    r45.3<0;1,0>:d  
        shr (8|M0)               r19.0<1>:ud   r10.0<1;1,0>:ud   r45.3<0;1,0>:d  
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     252645135:d               {I@3}
        and (8|M0)               r32.0<1>:d    r3.0<1;1,0>:d     252645135:d               {I@3}
        mov (8|M0)               r23.0<2>:hf   r4.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r7.0<4>:ub    r4.1<4;1,0>:ub                  
        mov (8|M0)               r17.0<4>:ub   r4.2<4;1,0>:ub                  
        mov (8|M0)               r18.0<4>:ub   r4.3<4;1,0>:ub                   {$7.src}
        and (8|M0)               r4.0<1>:d     r19.0<1;1,0>:d    252645135:d               {F@1}
        shr (8|M0)               r6.0<1>:ud    r11.0<1;1,0>:ud   r45.3<0;1,0>:d  
        mov (8|M0)               r8.0<4>:ub    r32.1<4;1,0>:ub                  {I@6}
        mov (8|M0)               r10.0<4>:ub   r32.3<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r4.1<4;1,0>:ub                   {I@4}
        shr (8|M0)               r20.0<1>:ud   r12.0<1;1,0>:ud   r45.3<0;1,0>:d   {$7.dst}
        mov (8|M0)               r16.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r12.0<2>:hf   r3.0<4;1,0>:ub                   {A@1}
        mov (8|M0)               r7.0<4>:ub    r32.2<4;1,0>:ub                  {F@4}
        and (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     252645135:d               {F@2}
        mov (8|M0)               r25.0<2>:hf   r32.0<4;1,0>:ub                 
        mov (8|M0)               r27.0<2>:hf   r4.0<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r4.2<4;1,0>:ub                  
        mov (8|M0)               r26.0<2>:hf   r7.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r25.1<2>:uw   r9.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r27.1<2>:uw   r12.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r26.1<2>:uw   r11.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r9.0<4>:ub    r4.3<4;1,0>:ub                  
        mov (8|M0)               r12.0<4>:ub   r10.3<4;1,0>:ub                  {I@6}
        mov (8|M0)               r11.0<4>:ub   r10.1<4;1,0>:ub                 
        and (8|M0)               r4.0<1>:d     r20.0<1;1,0>:d    252645135:d              
        shr (8|M0)               r5.0<1>:ud    r13.0<1;1,0>:ud   r45.3<0;1,0>:d  
        mov (8|M0)               r31.0<2>:hf   r18.0<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r10.2<4;1,0>:ub                 
        mov (8|M0)               r28.0<2>:hf   r8.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r7.0<2>:hf    r9.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r13.0<2>:hf   r11.0<4;1,0>:ub                  {A@2}
        mov (8|M0)               r8.0<2>:hf    r12.0<4;1,0>:ub                 
        shr (8|M0)               r21.0<1>:ud   r14.0<1;1,0>:ud   r45.3<0;1,0>:d  
        mov (8|M0)               r6.0<4>:ub    r4.1<4;1,0>:ub                  
        mov (8|M0)               r11.0<4>:ub   r4.3<4;1,0>:ub                   {F@2}
        mov (8|M0)               r24.0<2>:hf   r17.0<4;1,0>:ub                 
        mov (8|M0)               r23.1<2>:uw   r16.0<2;1,0>:uw                 
        mov (8|M0)               r29.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r30.0<2>:hf   r3.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r28.1<2>:uw   r7.0<2;1,0>:uw                  
        mov (8|M0)               r24.1<2>:uw   r31.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r29.1<2>:uw   r13.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r30.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.0<4>:ub    r4.2<4;1,0>:ub                  
        and (8|M0)               r10.0<1>:d    r5.0<1;1,0>:d     252645135:d              
        mov (8|M0)               r3.0<2>:hf    r11.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r31.0<2>:hf   r4.0<4;1,0>:ub                   {I@5}
        and (8|M0)               r4.0<1>:d     r21.0<1;1,0>:d    252645135:d               {F@1}
        shr (8|M0)               r22.0<1>:ud   r15.0<1;1,0>:ud   r45.3<0;1,0>:d  
        sync.nop                             null                             {Compacted,A@1}
// Matrix engine: second column tile, values 0-15.
        dpas.8x8 (8|M0)          r14:f         null:f            r23:hf            r80.0:hf         {$9}
        mov (8|M0)               r32.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r31.1<2>:uw   r7.0<2;1,0>:uw                  
        mov (8|M0)               r32.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r7.0<4>:ub    r10.3<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r4.1<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r10.1<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r10.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<2>:hf    r7.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r5.0<2>:hf    r3.0<4;1,0>:ub                   {I@3}
        and (8|M0)               r7.0<1>:d     r22.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r35.0<2>:hf   r4.0<4;1,0>:ub                  
        mov (8|M0)               r11.0<4>:ub   r4.3<4;1,0>:ub                  
        mov (8|M0)               r12.0<2>:hf   r8.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r34.0<2>:hf   r6.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r35.1<2>:uw   r5.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r8.0<4>:ub    r4.2<4;1,0>:ub                   {F@2}
        mov (8|M0)               r34.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r5.0<4>:ub    r7.3<4;1,0>:ub                   {I@5}
        mov (8|M0)               r9.0<4>:ub    r7.1<4;1,0>:ub                  
        mov (8|M0)               r33.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r7.2<4;1,0>:ub                  
        mov (8|M0)               r6.0<2>:hf    r11.0<4;1,0>:ub                  {I@7}
        mov (8|M0)               r36.0<2>:hf   r8.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r8.0<2>:hf    r5.0<4;1,0>:ub                  
        mov (8|M0)               r37.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r33.1<2>:uw   r12.0<2;1,0>:uw                  {F@6}
        mov (8|M0)               r38.0<2>:hf   r3.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r36.1<2>:uw   r6.0<2;1,0>:uw                   {A@5}
        mov (8|M0)               r37.1<2>:uw   r10.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r38.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r4.0<1>:f     r112.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// Matrix engine: second column tile, values 16-31, accumulated.
        dpas.8x8 (8|M0)          r14:f         r14:f             r31:hf            r88.0:hf         {$9}
        mov (8|M0)               acc0.0<1>:f   r107.0<1;1,0>:hf                 {$15.dst}
        mov (8|M0)               r24.0<1>:f    r113.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               acc1.0<1>:f   r108.0<1;1,0>:hf                 {$0.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@4}
        mul (8|M0)               acc1.0<1>:f   -acc1.0<1;1,0>:f  r24.0<1;1,0>:f   {Compacted,F@3}
        mad (8|M0)               acc2.0<1>:f   r64.0<1;0>:f      acc0.0<1;0>:f     r14.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               acc3.0<1>:f   r65.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r66.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r67.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r68.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r69.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r70.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r71.0<1;0>:f      acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r73.0<1>:f      
        mad (8|M0)               r65.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r74.0<1>:f      
        mad (8|M0)               r66.0<1>:f    r39.0<1;0>:f      acc1.0<1;0>:f     r75.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r67.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r76.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r68.0<1>:f    r7.0<1;0>:f       acc1.0<1;0>:f     r77.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r69.0<1>:f    r42.0<1;0>:f      acc1.0<1;0>:f     r78.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r70.0<1>:f    r43.0<1;0>:f      acc1.0<1;0>:f     r79.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r71.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r96.0<1>:f      
L8856:
        join (8|M0)                          L8976                                
L8872:
(W)     add (1|M0)               r44.5<1>:d    r44.5<0;1,0>:d    1:w              
        addc (8|M0)              r114.0<1>:ud  r55.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted,A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r44.5<0;1,0>:ud   r41.6<0;1,0>:ud  {I@2}
        add (8|M0)               r56.0<1>:ud   acc0.0<1;1,0>:ud  r56.0<1;1,0>:ud 
(~f1.0) goto (8|M0)                          L8976                  L8976                
L8944:
        mov (8|M0)               r55.0<1>:d    r114.0<1;1,0>:d                  {I@4}
// Next sub-block.
(W)     jmpi                                 L2456                                
L8976:
        join (8|M0)                          L12344                                
L8992:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r44.0<0;1,0>:d    r41.1<0;1,0>:d  
        add (8|M0)               r115.0<1>:d   r41.2<0;1,0>:d    r54.0<1;1,0>:d   {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r44.0<0;1,0>:d    r41.1<0;1,0>:d  
(~f1.0) cmp (8|M0)    (ge)f1.0   null<1>:ud    r115.0<1;1,0>:ud  r2.3<0;1,0>:ud   {I@2}
(f1.0)  goto (8|M0)                          L10624                  L10624                
L9064:
        shl (8|M0)               r3.0<1>:d     r115.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r115.0<1;1,0>:ud  30:w               {$1.src}
        addc (8|M0)              r116.0<1>:ud  r3.0<1;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r41.3<0;1,0>:ud   0x1:uw             
        add3 (8|M0)              r117.0<1>:ud  acc0.0<1;0>:ud    r4.0<1;0>:ud      r2.1<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r45.0<0;1,0>:uw  {$2.dst}
(W)     mach (1|M0)              r6.0<1>:ud    r2.3<0;1,0>:ud    r45.0<0;1,0>:ud  {AccWrEn,$14.src}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$13.src}
(W)     shl (1|M0)               r2.7<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.5<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r5.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r116.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     or (1|M0)                r8.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r117.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
// Store the 16 sums at y[id * n + row] for the live slots.
        send.ugm (8|M0)          null     r12     r57:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L10624                  L10624                
L9304:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r47.0<0;1,0>:uw  {$3.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r47.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r41.3<0;1,0>:d    2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r116.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($8,$11)                
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r117.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r60:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L10624                  L10624                
L9504:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r48.0<0;1,0>:uw  {$5.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r48.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r41.3<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r116.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r117.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r58:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L10624                  L10624                
L9696:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r49.0<0;1,0>:uw  {$4.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r49.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r41.3<0;1,0>:d    4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r116.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r117.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r59:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L10624                  L10624                
L9888:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r50.0<0;1,0>:uw  {$7.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r50.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r41.3<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r116.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r117.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r61:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L10624                  L10624                
L10080:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r51.0<0;1,0>:uw  {$10.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r51.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r41.3<0;1,0>:d    6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r116.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r117.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r72:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L10624                  L10624                
L10272:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r52.0<0;1,0>:uw  {$6.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r52.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r41.3<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r116.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r117.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r62:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L10624                  L10624                
L10464:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r53.0<0;1,0>:uw  {$9.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r53.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r116.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r117.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r63:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
L10624:
        join (8|M0)                          L12344                                
L10640:
(W)     or (1|M0)                r2.5<1>:d     r41.2<0;1,0>:d    8:w              
(W)     mov (1|M0)               r3.0<1>:hf    0x1:hf                             
        add (8|M0)               r118.0<1>:d   r2.5<0;1,0>:d     r54.0<1;1,0>:d   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$13.src}
(f0.0)  sel (8|M0)               r5.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw              {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r118.0<1;1,0>:ud  r2.3<0;1,0>:ud   {I@2}
(f0.1)  sel (8|M0)               r4.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw              {$1.src}
        or (8|M0)     (ne)f0.1   null<1>:uw    r4.0<1;1,0>:uw    r5.0<1;1,0>:uw   {I@1}
(f0.1)  goto (8|M0)                          L12344                  L12344                
L10768:
        shl (8|M0)               r3.0<1>:d     r118.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r118.0<1;1,0>:ud  30:w              
        addc (8|M0)              r119.0<1>:ud  r3.0<1;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r41.3<0;1,0>:ud   0x1:uw             
        add3 (8|M0)              r120.0<1>:ud  acc0.0<1;0>:ud    r4.0<1;0>:ud      r2.1<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r45.0<0;1,0>:uw  {$2.dst}
(W)     mach (1|M0)              r6.0<1>:ud    r2.3<0;1,0>:ud    r45.0<0;1,0>:ud  {AccWrEn,$14.src}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.5<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r5.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r119.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$8,$12)                
(W)     or (1|M0)                r8.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r120.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r12     r64:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L12344                  L12344                
L11024:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r47.0<0;1,0>:uw  {$3.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r47.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r41.3<0;1,0>:d    2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r119.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.allrd                           ($8,$11)                
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r120.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r65:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L12344                  L12344                
L11224:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r48.0<0;1,0>:uw  {$5.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r48.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r41.3<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r119.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r120.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r66:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L12344                  L12344                
L11416:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r49.0<0;1,0>:uw  {$4.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r49.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r41.3<0;1,0>:d    4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r119.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r120.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r67:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L12344                  L12344                
L11608:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r50.0<0;1,0>:uw  {$7.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r50.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r41.3<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r119.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r120.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r68:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L12344                  L12344                
L11800:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r51.0<0;1,0>:uw  {$10.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r51.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r41.3<0;1,0>:d    6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r119.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r120.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r69:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L12344                  L12344                
L11992:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r52.0<0;1,0>:uw  {$6.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r52.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r41.3<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r119.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r120.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r70:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L12344                  L12344                
L12184:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r53.0<0;1,0>:uw  {$9.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r53.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r119.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r120.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r71:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
L12344:
        join (8|M0)                          L12360                                
L12360:
(W)     mov (8|M0)               r127.0<1>:f   r40.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L12384:
(W)     mov (16|M0)              null<1>:ud    0xA30D154C:ud                             
(W)     mov (16|M0)              null<1>:ud    0x5C768FE0:ud                             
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
