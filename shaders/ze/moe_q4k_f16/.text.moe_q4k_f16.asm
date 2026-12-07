// moe_q4k_f16(words, weights, counts, order, y, k, n, capacity): grouped Q4_K expert down projections on
// FP16 activations with one row per routed slot. SIMD8; eight list entries and 16 output rows per
// thread, one 32-value sub-block of k per step. Baseline moe_q4k_f16.cl. Registers: r56-r63 and r48-r55
// the two A panels; r5 the activation sums over the 32 values; r13 the products; B operands of ones,
// then the lane's 4-bit values converted to FP16.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Load the arguments.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r70.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r71.2<1>:d    r70.7<0;1,0>:d                   {A@1}
(W)     shl (1|M0)               r2.5<1>:d     r70.6<0;1,0>:d    7:w               {$0.dst}
(W)     shl (1|M0)               r3.0<1>:d     r71.2<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.1<1>:ud    r71.2<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r70.8<0;1,0>:ub   4:w              
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r6.1<2>:ud    r5.0<0;0>:ud      r3.1<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r72.5<1>:d    r2.5<0;1,0>:d     r2.6<0;1,0>:d   
// Load counts[expert], one dword.
(W)     send.ugm (1|M0)          r121     r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r72.5<0;1,0>:ud   r2.3<0;1,0>:ud   {I@1}
(W)     shl (1|M0)               r72.4<1>:d    r70.1<0;1,0>:d    3:w              
        sync.nop                             null                             {Compacted,$1.dst}
(W&f0.1) cmp (8|M0)   (lt)f0.1   null<1>:ud    r72.4<0;1,0>:ud   r121.0<0;1,0>:ud {I@1}
(~f0.1) goto (8|M0)                          L12584                  L12584                
L320:
(W)     mul (1|M0)               acc0.0<1>:ud  r71.2<0;1,0>:ud   r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r71.2<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r71.0<1>:d    r121.0<0;1,0>:d   -r72.4<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (8|M0)               r72.0<1>:w    0x76543210:v                              
(W)     addc (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    r72.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     sel (1|M0)    (lt)f0.0   r2.5<1>:ud    r71.0<0;1,0>:ud   0x8:uw             
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r5.1<1>:ud    r7.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@2}
(W)     shr (1|M0)               r5.3<1>:ud    r6.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r10.0<1>:ud   r5.2<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@3}
(W)     shl (1|M0)               r8.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r9.0<1>:d     r8.0<0;1,0>:d     r5.3<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r39.0<1>:d    r72.0<1;1,0>:uw                 
(W)     add3 (1|M0)              r10.1<1>:ud   r11.0<0;0>:ud     r9.0<0;0>:ud      r1.7<0>:ud       {I@2}
(W)     add (1|M0)    (eq)f1.1   r5.0<1>:d     r2.5<0;1,0>:d     -1:w              
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r12.1<2>:f    r10.1<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r2.12<1>:hf   0.0:hf                             
        shl (8|M0)               r3.0<1>:d     r39.0<1;1,0>:d    2:w               {Compacted}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r96      r12     null:0  0x0            0x02108580           {A@2,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        shr (8|M0)               r4.0<1>:ud    r39.0<1;1,0>:ud   30:w              
(W&f1.1) sel (1|M0)              r5.1<1>:d     r2.12<0;1,0>:w    4:w               {F@1}
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     sel (1|M0)    (lt)f0.0   r10.2<1>:ud   r5.0<0;1,0>:ud    0x2:uw             
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r4.0<1;0>:ud      r1.1<0>:ud       {I@4}
(W)     addc (1|M0)              r8.0<1>:ud    r10.0<0;1,0>:ud   r5.1<0;1,0>:ud   {AccWrEn,I@4}
(W)     shl (1|M0)               r11.0<1>:d    r10.2<0;1,0>:d    2:w               {Compacted,I@3}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r14.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r14.1<2>:ud   r9.0<0;1,0>:ud    r10.1<0;1,0>:ud  {I@1}
(W)     addc (1|M0)              r3.0<1>:ud    r10.0<0;1,0>:ud   r11.0<0;1,0>:ud  {AccWrEn}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r95      r14     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r16.1<2>:ud   r4.0<0;1,0>:ud    r10.1<0;1,0>:ud  {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.6<1>:ud    r5.0<0;1,0>:ud    0x3:uw             
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r94      r16     null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shl (1|M0)               r5.1<1>:d     r2.6<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.5<1>:ud    r2.2<0;1,0>:ud    1:w              
(W)     addc (1|M0)              r9.0<1>:ud    r10.0<0;1,0>:ud   r5.1<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r71.1<1>:ud   r2.2<0;1,0>:ud    5:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r12.1<2>:ud   r8.0<0;1,0>:ud    r10.1<0;1,0>:ud  {I@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r71.1<0;1,0>:d    0:w              
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r93      r12     null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r96.0<0;1,0>:ud   r2.10<0;1,0>:uw  {$2.dst}
(W)     mach (1|M0)              r14.0<1>:ud   r96.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,$3.src}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.2<1>:d     r14.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r3.0<1>:d     r13.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.1<1>:ud    r13.0<0;1,0>:ud   30:w              
        addc (8|M0)              r126.0<1>:ud  r6.0<1;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r2.6<1>:d     r3.2<0;1,0>:d     r3.1<0;1,0>:d    {I@2}
        add3 (8|M0)              r92.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r2.6<0>:ud       {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r95.0<0;1,0>:ud   r2.10<0;1,0>:uw  {$3.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r95.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r4.2<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r4.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r4.1<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r127.0<1>:ud  r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.1<1>:d     r4.2<0;1,0>:d     r4.1<0;1,0>:d    {I@2}
        add3 (8|M0)              r91.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r5.1<0>:ud       {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r94.0<0;1,0>:ud   r2.10<0;1,0>:uw  {$4.dst}
(W)     mach (1|M0)              r12.0<1>:ud   r94.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,$5.src}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r12.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r11.0<0;1,0>:ud   30:w              
        addc (8|M0)              r25.0<1>:ud   r6.0<1;1,0>:ud    r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r10.2<1>:d    r3.0<0;1,0>:d     r2.7<0;1,0>:d    {I@2}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r5.0<0;1,0>:ud    0x4:uw             
        add3 (8|M0)              r90.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r10.2<0>:ud      {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r93.0<0;1,0>:ud   r2.10<0;1,0>:uw  {$5.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r93.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@4}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r4.2<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r4.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r4.1<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r28.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.1<1>:d     r4.2<0;1,0>:d     r4.1<0;1,0>:d    {I@2}
(W)     sel (1|M0)    (lt)f0.0   r10.2<1>:ud   r5.0<0;1,0>:ud    0x5:uw             
        add3 (8|M0)              r89.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r5.1<0>:ud       {I@2}
(W)     addc (1|M0)              r11.0<1>:ud   r10.0<0;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r8.0<1>:d     r10.2<0;1,0>:d    2:w               {Compacted,I@3}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r14.0<2>:f    r11.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r14.1<2>:ud   r12.0<0;1,0>:ud   r10.1<0;1,0>:ud  {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r10.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r88      r14     null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r16.1<2>:ud   r4.0<0;1,0>:ud    r10.1<0;1,0>:ud  {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.6<1>:ud    r5.0<0;1,0>:ud    0x6:uw             
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r87      r16     null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shl (1|M0)               r3.0<1>:d     r2.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:ud    r5.0<0;1,0>:ud    0x7:uw             
(W)     addc (1|M0)              r12.0<1>:ud   r10.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r10.2<1>:d    r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r18.0<2>:f    r12.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r18.1<2>:ud   r11.0<0;1,0>:ud   r10.1<0;1,0>:ud  {I@1}
(W)     addc (1|M0)              r4.0<1>:ud    r10.0<0;1,0>:ud   r10.2<0;1,0>:ud  {AccWrEn}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r86      r18     null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r14.0<2>:f    r4.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r14.1<2>:ud   r9.0<0;1,0>:ud    r10.1<0;1,0>:ud  {I@1}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r85      r14     null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r88.0<0;1,0>:ud   r2.10<0;1,0>:uw  {$6.dst}
(W)     mach (1|M0)              r16.0<1>:ud   r88.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,$7.src}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r16.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r15.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r15.0<0;1,0>:ud   30:w              
        addc (8|M0)              r29.0<1>:ud   r6.0<1;1,0>:ud    r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r3.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r84.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r5.0<0>:ud       {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r87.0<0;1,0>:ud   r2.10<0;1,0>:uw  {$7.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r87.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r4.2<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r4.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r4.1<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r30.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r10.0<1>:d    r4.2<0;1,0>:d     r4.1<0;1,0>:d    {I@2}
        add3 (8|M0)              r83.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r10.0<0>:ud      {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r86.0<0;1,0>:ud   r2.10<0;1,0>:uw  {$8.dst}
(W)     mach (1|M0)              r12.0<1>:ud   r86.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r12.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r11.0<0;1,0>:ud   30:w              
        addc (8|M0)              r31.0<1>:ud   r6.0<1;1,0>:ud    r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r3.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r82.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r5.0<0>:ud       {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r85.0<0;1,0>:ud   r2.10<0;1,0>:uw  {$9.dst}
(W)     mach (1|M0)              r9.0<1>:ud    r85.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r4.2<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r4.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r4.1<1>:ud    r8.0<0;1,0>:ud    30:w              
        addc (8|M0)              r32.0<1>:ud   r6.0<1;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r10.0<1>:d    r4.2<0;1,0>:d     r4.1<0;1,0>:d    {I@2}
        add3 (8|M0)              r81.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r10.0<0>:ud      {I@1}
(~f1.1) goto (8|M0)                          L2424                  L2424                
L2216:
        mov (8|M0)               r40.0<1>:ud   0x0:ud                             
        mov (8|M0)               r41.0<1>:ud   0x0:ud                             
        mov (8|M0)               r42.0<1>:ud   0x0:ud                             
        mov (8|M0)               r43.0<1>:ud   0x0:ud                             
        mov (8|M0)               r44.0<1>:ud   0x0:ud                             
        mov (8|M0)               r45.0<1>:ud   0x0:ud                             
        mov (8|M0)               r46.0<1>:ud   0x0:ud                             
        mov (8|M0)               r47.0<1>:ud   0x0:ud                             
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L2424                  L9248                
L2424:
        join (8|M0)                          L9248                                
L2440:
(W)     mul (1|M0)               acc0.0<1>:ud  r71.2<0;1,0>:ud   r2.6<0;1,0>:uw  
(W)     mach (1|M0)              r5.0<1>:ud    r71.2<0;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r2.5<1>:ud    r2.2<0;1,0>:ud    8:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r3.0<1>:d     r2.5<0;1,0>:d     144:w               {Compacted,I@2}
(W)     addc (1|M0)              r6.0<1>:ud    r4.0<0;1,0>:ud    r72.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     or (1|M0)                r2.5<1>:d     r72.5<0;1,0>:d    8:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r39.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r3.1<1>:ud    r7.0<0;1,0>:ud    r5.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r72.7<1>:d    r1.2<0;1,0>:d                   
        add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r3.1<0;1,0>:ud   {I@2}
        mul (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    r3.0<0;1,0>:uw  
        mach (8|M0)              r11.0<1>:ud   r8.0<1;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,Compacted}
(W)     mov (1|M0)               r72.6<1>:d    r1.3<0;1,0>:d                   
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:ud    r9.0<2;1,0>:uw   {I@5}
        mach (8|M0)              r12.0<1>:d    r3.0<0;1,0>:ud    r9.0<1;1,0>:d   
        addc (8|M0)              r4.0<1>:ud    r8.0<1;1,0>:ud    0x8:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r71.7<1>:d    15:w                              
        add (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud  r9.0<1;1,0>:ud  
        mul (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    r3.0<0;1,0>:uw   {I@3}
        mach (8|M0)              r7.0<1>:ud    r4.0<1;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:ud    r5.0<2;1,0>:uw   {I@4}
        mach (8|M0)              r13.0<1>:d    r3.0<0;1,0>:ud    r5.0<1;1,0>:d   
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r71.6<1>:d    0:w                              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r2.5<0;1,0>:ud    r2.3<0;1,0>:ud  
        mov (8|M0)               r100.0<1>:f   r10.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r99.0<1>:d    r11.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted}
        mov (8|M0)               r98.0<1>:f    r6.0<1;1,0>:f                    {Compacted,I@6}
        add (8|M0)               r97.0<1>:d    r7.0<1;1,0>:d     r13.0<1;1,0>:d   {Compacted,I@4}
// Loop over the k / 32 sub-blocks.
L2968:
        addc (8|M0)              r3.0<1>:ud    r126.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.0<2>:d     r126.0<1;1,0>:d                 
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r21.0<1>:ud   r127.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.1<2>:d     r92.0<1;1,0>:d                  
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r116.0<1>:ud  r126.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        add (8|M0)               r22.1<2>:ud   r20.0<1;1,0>:ud   r92.0<1;1,0>:ud  {Compacted,I@5}
        add (8|M0)               r92.0<1>:ud   acc0.0<1;1,0>:ud  r92.0<1;1,0>:ud 
        addc (8|M0)              r115.0<1>:ud  r127.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.0<2>:d     r127.0<1;1,0>:d                  {F@1}
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r91.0<1;1,0>:ud  {Compacted,I@6}
        mov (8|M0)               r22.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r91.0<1;1,0>:d                  
        add (8|M0)               r91.0<1>:ud   acc0.0<1;1,0>:ud  r91.0<1;1,0>:ud 
        addc (8|M0)              r3.0<1>:ud    r25.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r56      r4      null:0  0x0            0x04100580           {$11} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$11.src}
        addc (8|M0)              r5.0<1>:ud    r28.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r57      r6      null:0  0x0            0x04100580           {A@5,$12} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r114.0<1>:ud  r25.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r8.0<2>:d     r25.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$12.src}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r90.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M0)               r8.1<2>:d     r90.0<1;1,0>:d                  
        add (8|M0)               r90.0<1>:ud   acc0.0<1;1,0>:ud  r90.0<1;1,0>:ud 
        addc (8|M0)              r113.0<1>:ud  r28.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r48      r22     null:0  0x0            0x04100580           {$13} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r10.0<2>:d    r28.0<1;1,0>:d                  
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$13.src}
        add (8|M0)               r22.1<2>:ud   r20.0<1;1,0>:ud   r89.0<1;1,0>:ud  {Compacted,I@7}
        mov (8|M0)               r10.1<2>:d    r89.0<1;1,0>:d                  
        add (8|M0)               r89.0<1>:ud   acc0.0<1;1,0>:ud  r89.0<1;1,0>:ud 
        addc (8|M0)              r3.0<1>:ud    r29.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r22.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r30.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r12.0<2>:d    r29.0<1;1,0>:d                  
        mov (8|M0)               r14.0<2>:d    r30.0<1;1,0>:d                   {$10.src}
        mov (8|M0)               r16.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M0)               r18.0<2>:d    r32.0<1;1,0>:d                  
        mov (8|M0)               r12.1<2>:d    r84.0<1;1,0>:d                  
        mov (8|M0)               r14.1<2>:d    r83.0<1;1,0>:d                  
        mov (8|M0)               r16.1<2>:d    r82.0<1;1,0>:d                  
        mov (8|M0)               r18.1<2>:d    r81.0<1;1,0>:d                  
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r58      r8      null:0  0x0            0x04100580           {$14} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$14.src}
        addc (8|M0)              r112.0<1>:ud  r29.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r59      r10     null:0  0x0            0x04100580           {$15} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r60      r12     null:0  0x0            0x04100580           {A@6,$0} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r61      r14     null:0  0x0            0x04100580           {A@5,$1} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r62      r16     null:0  0x0            0x04100580           {A@4,$2} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r63      r18     null:0  0x0            0x04100580           {A@3,$3} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r50      r6      null:0  0x0            0x04100580           {$4} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r84.0<1;1,0>:ud  {Compacted,$4.src}
        add (8|M0)               r84.0<1>:ud   acc0.0<1;1,0>:ud  r84.0<1;1,0>:ud 
        addc (8|M0)              r111.0<1>:ud  r30.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r83.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        add (8|M0)               r83.0<1>:ud   acc0.0<1;1,0>:ud  r83.0<1;1,0>:ud 
        addc (8|M0)              r3.0<1>:ud    r31.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r32.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r52      r6      null:0  0x0            0x04100580           {A@6,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r53      r10     null:0  0x0            0x04100580           {A@4,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r26.0<2>:d    r21.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$5.src}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r82.0<1;1,0>:ud  {Compacted,I@4}
        sync.nop                             null                             {Compacted,$6.src}
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r81.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r51      r22     null:0  0x0            0x04100580           {$7} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r49      r26     null:0  0x0            0x04100580           {A@5,$8} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r54      r6      null:0  0x0            0x04100580           {A@2,$9} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r55      r10     null:0  0x0            0x04100580           {A@1,$10} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (8|M0)               r4.0<1>:f     7.826805e-03:f                              
        addc (8|M0)              r110.0<1>:ud  r31.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r20.0<1>:f    r4.0<0;1,0>:f                    {Compacted,F@1}
        mov (8|M0)               r21.0<1>:d    r4.1<0;1,0>:d                   
        mov (8|M0)               r22.0<1>:d    r4.2<0;1,0>:d                    {$7.src}
        mov (8|M0)               r23.0<1>:d    r4.3<0;1,0>:d                   
        mov (8|M0)               r24.0<1>:d    r4.4<0;1,0>:d                   
        mov (8|M0)               r25.0<1>:d    r4.5<0;1,0>:d                   
        mov (8|M0)               r26.0<1>:d    r4.6<0;1,0>:d                    {$8.src}
        mov (8|M0)               r27.0<1>:d    r4.7<0;1,0>:d                   
        mov (8|M0)               r28.0<1>:f    r4.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r29.0<1>:d    r4.1<0;1,0>:d                   
        mov (8|M0)               r30.0<1>:d    r4.2<0;1,0>:d                   
        mov (8|M0)               r31.0<1>:d    r4.3<0;1,0>:d                   
        mov (8|M0)               r33.0<1>:d    r4.5<0;1,0>:d                   
        mov (8|M0)               r34.0<1>:d    r4.6<0;1,0>:d                   
        mov (8|M0)               r35.0<1>:d    r4.7<0;1,0>:d                   
        add (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud  r82.0<1;1,0>:ud 
        addc (8|M0)              r109.0<1>:ud  r32.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r32.0<1>:d    r4.4<0;1,0>:d                   
(W)     shr (1|M0)               r2.6<1>:ud    r71.6<0;1,0>:ud   3:w              
        add (8|M0)               r81.0<1>:ud   acc0.0<1;1,0>:ud  r81.0<1;1,0>:ud 
(W)     mul (1|M0)               r3.0<1>:d     r2.6<0;1,0>:d     144:w               {Compacted,I@2}
(W)     shl (1|M0)               r14.0<1>:d    r71.6<0;1,0>:d    2:w               {Compacted,$1.src}
(W)     addc (1|M0)              r69.0<1>:ud   r72.7<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     and (1|M0)               r71.2<1>:d    r14.0<0;1,0>:d    4:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,F@2}
        sync.allwr                           ($0,$1,$2,$3,$11,$14,$15)                
        sync.allrd                           ($9,$10)                
// Matrix engine: first A panel by ones.
        dpas.8x8 (8|M0)          r5:f          null:f            r20:hf            r56.0:hf         {$12}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
        addc (8|M0)              r125.0<1>:ud  r69.0<0;1,0>:ud   r100.0<1;1,0>:ud {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r67.4<1>:ud   r4.0<0;1,0>:ud    r72.6<0;1,0>:ud  {I@2}
(W)     and (1|M0)               r2.5<1>:d     r71.6<0;1,0>:d    7:w              
        add3 (8|M0)              r124.0<1>:ud  acc0.0<1;0>:ud    r67.4<0;0>:ud     r99.0<1>:ud      {I@2}
        addc (8|M0)              r4.0<1>:ud    r125.0<1;1,0>:ud  0x2:ud              {AccWrEn,Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r2.5<0;1,0>:ud    0x4:uw              {I@3}
(W)     shl (1|M0)               r71.5<1>:d    r2.5<0;1,0>:d     3:w              
(W)     shl (1|M0)               r13.0<1>:d    r2.5<0;1,0>:d     4:w               {Compacted}
(W)     add (1|M0)               r71.4<1>:d    r71.5<0;1,0>:d    -32:w               {I@2}
(W)     and (1|M0)               r71.3<1>:d    r13.0<0;1,0>:d    96:w               {Compacted,I@2}
        sync.allwr                           ($4,$5,$6,$7,$8,$9,$10,$12)                
// Matrix engine: second A panel by ones, accumulated: each slot's activation sum.
        dpas.8x8 (8|M0)          r5:f          r5:f              r28:hf            r48.0:hf         {$13}
        mov (8|M0)               r108.0<1>:f   r5.0<1;1,0>:f                    {Compacted,$13.dst}
        mov (8|M0)               r102.0<1>:f   r11.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@2}
        addc (8|M0)              r11.0<1>:ud   r125.0<1;1,0>:ud  0x4:ud              {AccWrEn,Compacted,F@1}
        mov (8|M0)               r101.0<1>:f   r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        mov (8|M0)               r107.0<1>:f   r6.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r106.0<1>:f   r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r105.0<1>:f   r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r104.0<1>:f   r9.0<1;1,0>:f                    {Compacted}
        add (8|M0)               r14.1<2>:ud   r12.0<1;1,0>:ud   r124.0<1;1,0>:ud {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r125.0<1;1,0>:d                  {A@3}
        add (8|M0)               r8.1<2>:ud    r5.0<1;1,0>:ud    r124.0<1;1,0>:ud {Compacted,A@1}
        mov (8|M0)               r14.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r6.1<2>:d     r124.0<1;1,0>:d                 
        mov (8|M0)               r8.0<2>:d     r4.0<1;1,0>:d                   
// Load the block's 12 bytes of 6-bit scales and mins.
        send.ugm (8|M0)          r64      r14     null:0  0x0            0x04302580           {A@3,$11} // wr:2+0, rd:3; load.ugm.d32x3.a64
// Load the weight block's f16 d or dmin, 16 bits per lane.
        send.ugm (8|M0)          r3       r6      null:0  0x0            0x04100B80           {A@2,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r103.0<1>:f   r10.0<1;1,0>:f                   {Compacted}
// Load the weight block's f16 d or dmin, 16 bits per lane.
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04100B80           {A@1,$13} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r68.0<1>:uw   r3.0<2;1,0>:uw                   {$12.dst}
        mov (8|M0)               r67.0<1>:uw   r10.0<2;1,0>:uw                  {$13.dst}
(f0.0)  goto (8|M0)                          L4992                  L4992                
L4832:
        shr (8|M0)               acc0.0<1>:ud  r64.0<1;1,0>:ud   r71.4<0;1,0>:d   {$11.dst}
        shr (8|M0)               acc2.0<1>:ud  r65.0<1;1,0>:ud   r71.4<0;1,0>:d  
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r66.0<1;1,0>:ud   r71.4<0;1,0>:d  
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r118.0<1>:ud  acc0.0<1;0>:ud    r71.7<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r117.0<1>:ud  acc0.0<1;0>:ud    r71.7<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L4992                  L5056                
L4992:
        join (8|M0)                          L5056                                
L5008:
        shr (8|M0)               r3.0<1>:ud    r64.0<1;1,0>:ud   r71.5<0;1,0>:d   {$11.dst}
        shr (8|M0)               r4.0<1>:ud    r65.0<1;1,0>:ud   r71.5<0;1,0>:d  
        and (8|M0)               r118.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r117.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L5056:
        join (8|M0)                          L9248                                
L5072:
        addc (8|M0)              r3.0<1>:ud    r125.0<1;1,0>:ud  0x10:ud              {AccWrEn,Compacted}
        add (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  r124.0<1;1,0>:ud
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    r71.3<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r8.1<2>:ud    r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r8.0<2>:d     r5.0<1;1,0>:d                   
// Load the lane's 32 bytes of nibbles of the sub-block pair.
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04804580           {A@1,$14} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shr (8|M0)               r7.0<1>:ud    r10.0<1;1,0>:ud   r71.2<0;1,0>:d   {$14.dst}
        shr (8|M0)               r18.0<1>:ud   r11.0<1;1,0>:ud   r71.2<0;1,0>:d  
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     252645135:d               {I@2}
        shr (8|M0)               r19.0<1>:ud   r12.0<1;1,0>:ud   r71.2<0;1,0>:d  
        mov (8|M0)               r4.0<4>:ub    r7.1<4;1,0>:ub                   {I@2}
        and (8|M0)               r32.0<1>:d    r18.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r5.0<2>:hf    r4.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r24.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r6.0<4>:ub    r7.2<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r7.3<4;1,0>:ub                  
        and (8|M0)               r7.0<1>:d     r19.0<1;1,0>:d    252645135:d               {F@1}
        shr (8|M0)               r20.0<1>:ud   r13.0<1;1,0>:ud   r71.2<0;1,0>:d  
        mov (8|M0)               r10.0<4>:ub   r32.1<4;1,0>:ub                  {I@5}
        mov (8|M0)               r24.1<2>:uw   r5.0<2;1,0>:uw                  
        mov (8|M0)               r5.0<4>:ub    r32.3<4;1,0>:ub                 
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r8.0<4>:ub    r7.1<4;1,0>:ub                   {A@1}
        mov (8|M0)               r4.0<4>:ub    r32.2<4;1,0>:ub                 
        mov (8|M0)               r25.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@3}
        and (8|M0)               r5.0<1>:d     r20.0<1;1,0>:d    252645135:d               {F@1}
        mov (8|M0)               r25.1<2>:uw   r9.0<2;1,0>:uw                  
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {A@1}
        shr (8|M0)               r21.0<1>:ud   r14.0<1;1,0>:ud   r71.2<0;1,0>:d  
        mov (8|M0)               r26.0<2>:hf   r32.0<4;1,0>:ub                 
        mov (8|M0)               r27.0<2>:hf   r4.0<4;1,0>:ub                  
        mov (8|M0)               r26.1<2>:uw   r11.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r27.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r11.0<4>:ub   r7.3<4;1,0>:ub                  
        mov (8|M0)               r6.0<4>:ub    r5.1<4;1,0>:ub                  
        mov (8|M0)               r28.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r10.0<4>:ub   r7.2<4;1,0>:ub                  
        mov (8|M0)               r28.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.0<4>:ub    r5.3<4;1,0>:ub                  
        mov (8|M0)               r4.0<2>:hf    r11.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r12.0<2>:hf   r6.0<4;1,0>:ub                   {I@4}
        and (8|M0)               r7.0<1>:d     r21.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r8.0<4>:ub    r5.2<4;1,0>:ub                  
        mov (8|M0)               r29.0<2>:hf   r10.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {I@3}
        shr (8|M0)               r22.0<1>:ud   r15.0<1;1,0>:ud   r71.2<0;1,0>:d  
        shr (8|M0)               r23.0<1>:ud   r16.0<1;1,0>:ud   r71.2<0;1,0>:d  
        mov (8|M0)               r30.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r29.1<2>:uw   r4.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r30.1<2>:uw   r12.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r4.0<4>:ub    r7.1<4;1,0>:ub                   {I@6}
        mov (8|M0)               r12.0<4>:ub   r7.3<4;1,0>:ub                  
        mov (8|M0)               r31.0<2>:hf   r8.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r31.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r32.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r6.0<4>:ub    r7.2<4;1,0>:ub                  
        and (8|M0)               r5.0<1>:d     r22.0<1;1,0>:d    252645135:d               {I@7}
        mov (8|M0)               r11.0<2>:hf   r4.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r8.0<2>:hf    r12.0<4;1,0>:ub                  {I@4}
        and (8|M0)               r7.0<1>:d     r23.0<1;1,0>:d    252645135:d               {F@3}
        shr (8|M0)               r3.0<1>:ud    r17.0<1;1,0>:ud   r71.2<0;1,0>:d  
        sync.nop                             null                             {Compacted,A@1}
// Matrix engine: first column tile, values 0-15.
        dpas.8x8 (8|M0)          r13:f         null:f            r24:hf            r56.0:hf         {$15}
        mov (8|M0)               r33.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r5.1<4;1,0>:ub                  
        mov (8|M0)               r32.1<2>:uw   r11.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r33.1<2>:uw   r8.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r11.0<4>:ub   r5.3<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r7.1<4;1,0>:ub                  
        mov (8|M0)               r34.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r4.0<4>:ub    r5.2<4;1,0>:ub                  
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r6.0<2>:hf    r11.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r12.0<2>:hf   r8.0<4;1,0>:ub                   {I@2}
        and (8|M0)               r5.0<1>:d     r3.0<1;1,0>:d     252645135:d               {F@4}
        mov (8|M0)               r36.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r35.0<2>:hf   r4.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r9.0<4>:ub    r7.2<4;1,0>:ub                   {F@5}
        mov (8|M0)               r34.1<2>:uw   r10.0<2;1,0>:uw                 
        mov (8|M0)               r36.1<2>:uw   r12.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r35.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r10.0<4>:ub   r7.3<4;1,0>:ub                  
        mov (8|M0)               r12.0<4>:ub   r5.3<4;1,0>:ub                   {I@6}
        mov (8|M0)               r6.0<4>:ub    r5.1<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r5.2<4;1,0>:ub                  
        mov (8|M0)               r37.0<2>:hf   r9.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r4.0<2>:hf    r10.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r11.0<2>:hf   r6.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r9.0<2>:hf    r12.0<4;1,0>:ub                 
        mov (8|M0)               r38.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r39.0<2>:hf   r8.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r37.1<2>:uw   r4.0<2;1,0>:uw                   {F@5}
        mov (8|M0)               r38.1<2>:uw   r11.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r39.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r3.0<1>:f     r118.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// Matrix engine: first column tile, values 16-31, accumulated.
        dpas.8x8 (8|M0)          r13:f         r13:f             r32:hf            r48.0:hf         {$15}
        mov (8|M0)               acc0.0<1>:f   r68.0<1;1,0>:hf                 
        mov (8|M0)               acc1.0<1>:f   r67.0<1;1,0>:hf                 
        mov (8|M0)               r22.0<1>:f    r117.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@4}
        mul (8|M0)               acc1.0<1>:f   -acc1.0<1;1,0>:f  r22.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r80.0<1;0>:f      acc0.0<1;0>:f     r13.0<1>:f       {Compacted,$15.dst}
        mad (8|M0)               acc3.0<1>:f   r79.0<1;0>:f      acc0.0<1;0>:f     r14.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r78.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r77.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r5.0<1>:f     r76.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r75.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r74.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r73.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r108.0<1>:f     
        mad (8|M0)               r79.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r107.0<1>:f     
        mad (8|M0)               r78.0<1>:f    r10.0<1;0>:f      acc1.0<1;0>:f     r106.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r77.0<1>:f    r8.0<1;0>:f       acc1.0<1;0>:f     r105.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r76.0<1>:f    r5.0<1;0>:f       acc1.0<1;0>:f     r104.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r75.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r103.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r74.0<1>:f    r9.0<1;0>:f       acc1.0<1;0>:f     r102.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r73.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r101.0<1>:f     
(~f1.1) goto (8|M0)                          L9072                  L9072                
L6840:
        addc (8|M0)              r123.0<1>:ud  r69.0<0;1,0>:ud   r98.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r122.0<1>:ud  acc0.0<1;0>:ud    r67.4<0;0>:ud     r97.0<1>:ud     
        addc (8|M0)              r6.0<1>:ud    r123.0<1;1,0>:ud  0x2:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r4.0<2>:d     r123.0<1;1,0>:d                 
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r123.0<1;1,0>:ud  0x4:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.1<2>:d     r122.0<1;1,0>:d                  {I@5}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r8.1<2>:ud    r7.0<1;1,0>:ud    r122.0<1;1,0>:ud {Compacted,I@4}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
        add (8|M0)               r14.1<2>:ud   r12.0<1;1,0>:ud   r122.0<1;1,0>:ud {Compacted,I@3}
        mov (8|M0)               r14.0<2>:d    r11.0<1;1,0>:d                  
// Load the weight block's f16 d or dmin, 16 bits per lane.
        send.ugm (8|M0)          r3       r4      null:0  0x0            0x04100B80           {$0} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load the weight block's f16 d or dmin, 16 bits per lane.
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04100B80           {A@3,$1} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load the block's 12 bytes of 6-bit scales and mins.
        send.ugm (8|M0)          r67      r14     null:0  0x0            0x04302580           {A@1,$10} // wr:2+0, rd:3; load.ugm.d32x3.a64
        sync.nop                             null                             {Compacted,$0.dst}
        mov (8|M0)               r65.0<1>:uw   r3.0<2;1,0>:uw                   {$11.dst}
        mov (8|M0)               r64.0<1>:uw   r10.0<2;1,0>:uw                  {$1.dst}
(f0.0)  goto (8|M0)                          L7240                  L7240                
L7080:
        shr (8|M0)               acc0.0<1>:ud  r67.0<1;1,0>:ud   r71.4<0;1,0>:d   {$10.dst}
        shr (8|M0)               acc2.0<1>:ud  r68.0<1;1,0>:ud   r71.4<0;1,0>:d  
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r69.0<1;1,0>:ud   r71.4<0;1,0>:d  
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r119.0<1>:ud  acc0.0<1;0>:ud    r71.7<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r120.0<1>:ud  acc0.0<1;0>:ud    r71.7<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L7240                  L7304                
L7240:
        join (8|M0)                          L7304                                
L7256:
        shr (8|M0)               r3.0<1>:ud    r67.0<1;1,0>:ud   r71.5<0;1,0>:d   {$10.dst}
        shr (8|M0)               r4.0<1>:ud    r68.0<1;1,0>:ud   r71.5<0;1,0>:d  
        and (8|M0)               r119.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r120.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L7304:
        join (8|M0)                          L9072                                
L7320:
        addc (8|M0)              r3.0<1>:ud    r123.0<1;1,0>:ud  0x10:ud              {AccWrEn,Compacted}
        add (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  r122.0<1;1,0>:ud
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    r71.3<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r8.1<2>:ud    r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r8.0<2>:d     r5.0<1;1,0>:d                   
// Load the lane's 32 bytes of nibbles of the sub-block pair.
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04804580           {A@1,$2} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shr (8|M0)               r7.0<1>:ud    r10.0<1;1,0>:ud   r71.2<0;1,0>:d   {$2.dst}
        shr (8|M0)               r18.0<1>:ud   r11.0<1;1,0>:ud   r71.2<0;1,0>:d  
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     252645135:d               {I@2}
        shr (8|M0)               r19.0<1>:ud   r12.0<1;1,0>:ud   r71.2<0;1,0>:d  
        mov (8|M0)               r4.0<4>:ub    r7.1<4;1,0>:ub                   {I@2}
        and (8|M0)               r32.0<1>:d    r18.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r5.0<2>:hf    r4.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r24.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r6.0<4>:ub    r7.2<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r7.3<4;1,0>:ub                  
        and (8|M0)               r7.0<1>:d     r19.0<1;1,0>:d    252645135:d               {F@1}
        shr (8|M0)               r20.0<1>:ud   r13.0<1;1,0>:ud   r71.2<0;1,0>:d  
        mov (8|M0)               r10.0<4>:ub   r32.1<4;1,0>:ub                  {I@5}
        mov (8|M0)               r24.1<2>:uw   r5.0<2;1,0>:uw                  
        mov (8|M0)               r5.0<4>:ub    r32.3<4;1,0>:ub                 
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r8.0<4>:ub    r7.1<4;1,0>:ub                   {A@1}
        mov (8|M0)               r4.0<4>:ub    r32.2<4;1,0>:ub                 
        mov (8|M0)               r25.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@3}
        and (8|M0)               r5.0<1>:d     r20.0<1;1,0>:d    252645135:d               {F@1}
        mov (8|M0)               r25.1<2>:uw   r9.0<2;1,0>:uw                  
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {A@1}
        shr (8|M0)               r21.0<1>:ud   r14.0<1;1,0>:ud   r71.2<0;1,0>:d  
        mov (8|M0)               r26.0<2>:hf   r32.0<4;1,0>:ub                 
        mov (8|M0)               r27.0<2>:hf   r4.0<4;1,0>:ub                  
        mov (8|M0)               r26.1<2>:uw   r11.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r27.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r11.0<4>:ub   r7.3<4;1,0>:ub                  
        mov (8|M0)               r6.0<4>:ub    r5.1<4;1,0>:ub                  
        mov (8|M0)               r28.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r10.0<4>:ub   r7.2<4;1,0>:ub                  
        mov (8|M0)               r28.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.0<4>:ub    r5.3<4;1,0>:ub                  
        mov (8|M0)               r4.0<2>:hf    r11.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r12.0<2>:hf   r6.0<4;1,0>:ub                   {I@4}
        and (8|M0)               r7.0<1>:d     r21.0<1;1,0>:d    252645135:d              
        mov (8|M0)               r8.0<4>:ub    r5.2<4;1,0>:ub                  
        mov (8|M0)               r29.0<2>:hf   r10.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {I@3}
        shr (8|M0)               r22.0<1>:ud   r15.0<1;1,0>:ud   r71.2<0;1,0>:d  
        shr (8|M0)               r23.0<1>:ud   r16.0<1;1,0>:ud   r71.2<0;1,0>:d  
        mov (8|M0)               r30.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r29.1<2>:uw   r4.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r30.1<2>:uw   r12.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r4.0<4>:ub    r7.1<4;1,0>:ub                   {I@6}
        mov (8|M0)               r12.0<4>:ub   r7.3<4;1,0>:ub                  
        mov (8|M0)               r31.0<2>:hf   r8.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r31.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r32.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r6.0<4>:ub    r7.2<4;1,0>:ub                  
        and (8|M0)               r5.0<1>:d     r22.0<1;1,0>:d    252645135:d               {I@7}
        mov (8|M0)               r11.0<2>:hf   r4.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r8.0<2>:hf    r12.0<4;1,0>:ub                  {I@4}
        and (8|M0)               r7.0<1>:d     r23.0<1;1,0>:d    252645135:d               {F@3}
        shr (8|M0)               r3.0<1>:ud    r17.0<1;1,0>:ud   r71.2<0;1,0>:d  
        sync.nop                             null                             {Compacted,A@1}
// Matrix engine: second column tile, values 0-15.
        dpas.8x8 (8|M0)          r13:f         null:f            r24:hf            r56.0:hf         {$3}
        mov (8|M0)               r33.0<2>:hf   r6.0<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r5.1<4;1,0>:ub                  
        mov (8|M0)               r32.1<2>:uw   r11.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r33.1<2>:uw   r8.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r11.0<4>:ub   r5.3<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r7.1<4;1,0>:ub                  
        mov (8|M0)               r34.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r4.0<4>:ub    r5.2<4;1,0>:ub                  
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r6.0<2>:hf    r11.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r12.0<2>:hf   r8.0<4;1,0>:ub                   {I@2}
        and (8|M0)               r5.0<1>:d     r3.0<1;1,0>:d     252645135:d               {F@4}
        mov (8|M0)               r36.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r35.0<2>:hf   r4.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r9.0<4>:ub    r7.2<4;1,0>:ub                   {F@5}
        mov (8|M0)               r34.1<2>:uw   r10.0<2;1,0>:uw                 
        mov (8|M0)               r36.1<2>:uw   r12.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r35.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r10.0<4>:ub   r7.3<4;1,0>:ub                  
        mov (8|M0)               r12.0<4>:ub   r5.3<4;1,0>:ub                   {I@6}
        mov (8|M0)               r6.0<4>:ub    r5.1<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r5.2<4;1,0>:ub                  
        mov (8|M0)               r37.0<2>:hf   r9.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r4.0<2>:hf    r10.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r11.0<2>:hf   r6.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r9.0<2>:hf    r12.0<4;1,0>:ub                 
        mov (8|M0)               r38.0<2>:hf   r5.0<4;1,0>:ub                  
        mov (8|M0)               r39.0<2>:hf   r8.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r37.1<2>:uw   r4.0<2;1,0>:uw                   {F@5}
        mov (8|M0)               r38.1<2>:uw   r11.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r39.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r3.0<1>:f     r119.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// Matrix engine: second column tile, values 16-31, accumulated.
        dpas.8x8 (8|M0)          r13:f         r13:f             r32:hf            r48.0:hf         {$3}
        mov (8|M0)               acc0.0<1>:f   r65.0<1;1,0>:hf                 
        mov (8|M0)               acc1.0<1>:f   r64.0<1;1,0>:hf                 
        mov (8|M0)               r23.0<1>:f    r120.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@4}
        mul (8|M0)               acc1.0<1>:f   -acc1.0<1;1,0>:f  r23.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r40.0<1;0>:f      acc0.0<1;0>:f     r13.0<1>:f       {Compacted,$3.dst}
        mad (8|M0)               acc3.0<1>:f   r41.0<1;0>:f      acc0.0<1;0>:f     r14.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r42.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r43.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r5.0<1>:f     r44.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r45.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r46.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r47.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r108.0<1>:f     
        mad (8|M0)               r41.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r107.0<1>:f     
        mad (8|M0)               r42.0<1>:f    r11.0<1;0>:f      acc1.0<1;0>:f     r106.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r43.0<1>:f    r8.0<1;0>:f       acc1.0<1;0>:f     r105.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r44.0<1>:f    r5.0<1;0>:f       acc1.0<1;0>:f     r104.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r45.0<1>:f    r12.0<1;0>:f      acc1.0<1;0>:f     r103.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r46.0<1>:f    r9.0<1;0>:f       acc1.0<1;0>:f     r102.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r47.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r101.0<1>:f     
L9072:
        join (8|M0)                          L9248                                
L9088:
(W)     add (1|M0)               r71.6<1>:d    r71.6<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r71.6<0;1,0>:ud   r71.1<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L9248                  L9248                
L9136:
        mov (8|M0)               r32.0<1>:f    r109.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r31.0<1>:f    r110.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r30.0<1>:f    r111.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r29.0<1>:f    r112.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r28.0<1>:d    r113.0<1;1,0>:d                 
        mov (8|M0)               r25.0<1>:d    r114.0<1;1,0>:d                 
        mov (8|M0)               r127.0<1>:d   r115.0<1;1,0>:d                 
        mov (8|M0)               r126.0<1>:d   r116.0<1;1,0>:d                 
// Next sub-block.
(W)     jmpi                                 L2968                                
L9248:
        join (8|M0)                          L12584                                
L9264:
        mov (8|M0)               r48.0<1>:d    r72.0<1;1,0>:uw                 
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r121.0<0;1,0>:d   r72.4<0;1,0>:d  
        add (8|M0)               r38.0<1>:d    r72.5<0;1,0>:d    r48.0<1;1,0>:d   {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r121.0<0;1,0>:d   r72.4<0;1,0>:d  
(~f1.0) cmp (8|M0)    (ge)f1.0   null<1>:ud    r38.0<1;1,0>:ud   r2.3<0;1,0>:ud   {I@2}
(f1.0)  goto (8|M0)                          L10888                  L10888                
L9352:
        shl (8|M0)               r3.0<1>:d     r38.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r38.0<1;1,0>:ud   30:w              
        addc (8|M0)              r36.0<1>:ud   r3.0<1;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,Compacted,A@2}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r71.0<0;1,0>:ud   0x1:uw             
        add3 (8|M0)              r35.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r2.1<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r96.0<0;1,0>:uw 
(W)     mach (1|M0)              r6.0<1>:ud    r2.3<0;1,0>:ud    r96.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.5<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r5.0<0;1,0>:ud    30:w              
        addc (8|M0)              r8.0<1>:ud    r36.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r35.0<1;0>:ud     r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store the 16 sums at y[id * n + row] for the live slots.
        send.ugm (8|M0)          null     r10     r80:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L10888                  L10888                
L9584:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r95.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r95.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r71.0<0;1,0>:d    2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r36.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r35.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r79:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L10888                  L10888                
L9768:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r94.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r94.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r71.0<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r36.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r35.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r78:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L10888                  L10888                
L9960:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r93.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r93.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r71.0<0;1,0>:d    4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r36.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r35.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r77:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L10888                  L10888                
L10152:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r88.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r88.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r71.0<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r36.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r35.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r76:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L10888                  L10888                
L10344:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r87.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r87.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r71.0<0;1,0>:d    6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r36.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r35.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r75:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L10888                  L10888                
L10536:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r86.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r86.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r71.0<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r36.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r35.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r74:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L10888                  L10888                
L10728:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r85.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r85.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r36.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r35.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r73:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
L10888:
        join (8|M0)                          L12584                                
L10904:
(W)     or (1|M0)                r2.5<1>:d     r72.5<0;1,0>:d    8:w              
(W)     mov (1|M0)               r3.0<1>:hf    0x1:hf                             
        add (8|M0)               r37.0<1>:d    r2.5<0;1,0>:d     r48.0<1;1,0>:d   {Compacted,I@1}
(f0.0)  sel (8|M0)               r5.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw              {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r37.0<1;1,0>:ud   r2.3<0;1,0>:ud   {I@2}
(f0.1)  sel (8|M0)               r4.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw             
        or (8|M0)     (ne)f0.1   null<1>:uw    r4.0<1;1,0>:uw    r5.0<1;1,0>:uw   {I@1}
(f0.1)  goto (8|M0)                          L12584                  L12584                
L11024:
        shl (8|M0)               r3.0<1>:d     r37.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r37.0<1;1,0>:ud   30:w              
        addc (8|M0)              r34.0<1>:ud   r3.0<1;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r71.0<0;1,0>:ud   0x1:uw             
        add3 (8|M0)              r33.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r2.1<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r96.0<0;1,0>:uw 
(W)     mach (1|M0)              r6.0<1>:ud    r2.3<0;1,0>:ud    r96.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.5<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r5.0<0;1,0>:ud    30:w              
        sync.allrd                           ($5,$6,$7,$8,$9,$12,$13)                
        addc (8|M0)              r8.0<1>:ud    r34.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r33.0<1;0>:ud     r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r40:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L12584                  L12584                
L11280:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r95.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r95.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r71.0<0;1,0>:d    2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r34.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r33.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r41:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L12584                  L12584                
L11464:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r94.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r94.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r71.0<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r34.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r33.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r42:1   0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L12584                  L12584                
L11656:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r93.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r93.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r71.0<0;1,0>:d    4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r34.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r33.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r43:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L12584                  L12584                
L11848:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r88.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r88.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r71.0<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r34.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r33.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r44:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L12584                  L12584                
L12040:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r87.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r87.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r71.0<0;1,0>:d    6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r34.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r33.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r45:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L12584                  L12584                
L12232:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r86.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r86.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r71.0<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r34.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r33.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r46:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L12584                  L12584                
L12424:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r85.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r85.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r34.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r33.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r47:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
L12584:
        join (8|M0)                          L12600                                
L12600:
(W)     mov (8|M0)               r127.0<1>:f   r70.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L12624:
(W)     mov (16|M0)              null<1>:ud    0x5E7F20C4:ud                             
(W)     mov (16|M0)              null<1>:ud    0x97BDD18:ud                             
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
