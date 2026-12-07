// moe_q4k_f16(words, weights, counts, order, y, k, n, capacity): grouped Q4_K expert down projections on
// FP16 activations with one row per routed slot, weights interleaved by eight rows. SIMD8; eight list
// entries and 16 rows per thread, one 32-value sub-block of k per step. Baseline moe_q4k_f16.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Load the arguments.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r63.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r65.5<1>:d    r63.7<0;1,0>:d                   {A@1}
(W)     shl (1|M0)               r2.5<1>:d     r63.6<0;1,0>:d    7:w               {$0.dst}
(W)     shl (1|M0)               r3.0<1>:d     r65.5<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.1<1>:ud    r65.5<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r63.8<0;1,0>:ub   4:w              
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r6.1<2>:ud    r5.0<0;0>:ud      r3.1<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r64.0<1>:d    r2.5<0;1,0>:d     r2.6<0;1,0>:d   
// Load counts[expert], one dword.
(W)     send.ugm (1|M0)          r111     r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r64.0<0;1,0>:ud   r2.3<0;1,0>:ud   {I@1}
(W)     shl (1|M0)               r64.1<1>:d    r63.1<0;1,0>:d    3:w               {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
(W&f0.1) cmp (8|M0)   (lt)f0.1   null<1>:ud    r64.1<0;1,0>:ud   r111.0<0;1,0>:ud {I@1}
(~f0.1) goto (8|M0)                          L13624                  L13624                
L312:
(W)     mul (1|M0)               acc0.0<1>:ud  r65.5<0;1,0>:ud   r2.8<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r65.5<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r64.2<1>:d    r111.0<0;1,0>:d   -r64.1<0;1,0>:d 
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (8|M0)               r65.0<1>:w    0x76543210:v                              
(W)     addc (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    r64.1<0;1,0>:ud  {AccWrEn,I@2}
(W)     sel (1|M0)    (lt)f0.0   r2.5<1>:ud    r64.2<0;1,0>:ud   0x8:uw             
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r5.1<1>:ud    r7.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@2}
(W)     shr (1|M0)               r5.3<1>:ud    r6.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r10.0<1>:ud   r5.2<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@3}
(W)     shl (1|M0)               r8.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r9.0<1>:d     r8.0<0;1,0>:d     r5.3<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r13.0<1>:d    r65.0<1;1,0>:uw                 
(W)     add3 (1|M0)              r10.1<1>:ud   r11.0<0;0>:ud     r9.0<0;0>:ud      r1.7<0>:ud       {I@2}
(W)     add (1|M0)    (eq)f1.1   r5.0<1>:d     r2.5<0;1,0>:d     -1:w              
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r12.1<2>:f    r10.1<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r2.12<1>:hf   0.0:hf                             
        shl (8|M0)               r3.0<1>:d     r13.0<1;1,0>:d    2:w               {Compacted}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r81      r12     null:0  0x0            0x02108580           {A@2,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        shr (8|M0)               r13.0<1>:ud   r13.0<1;1,0>:ud   30:w              
(W&f1.1) sel (1|M0)              r5.1<1>:d     r2.12<0;1,0>:w    4:w               {F@1}
        addc (8|M0)              r4.0<1>:ud    r3.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     sel (1|M0)    (lt)f0.0   r9.0<1>:ud    r5.0<0;1,0>:ud    0x2:uw             
        add3 (8|M0)              r6.0<1>:ud    acc0.0<1;0>:ud    r13.0<1;0>:ud     r1.1<0>:ud       {I@4}
(W)     addc (1|M0)              r7.0<1>:ud    r10.0<0;1,0>:ud   r5.1<0;1,0>:ud   {AccWrEn,I@4}
(W)     shl (1|M0)               r10.2<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r14.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r14.1<2>:ud   r8.0<0;1,0>:ud    r10.1<0;1,0>:ud  {I@1}
(W)     addc (1|M0)              r3.0<1>:ud    r10.0<0;1,0>:ud   r10.2<0;1,0>:ud  {AccWrEn}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r80      r14     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r16.1<2>:ud   r11.0<0;1,0>:ud   r10.1<0;1,0>:ud  {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.6<1>:ud    r5.0<0;1,0>:ud    0x3:uw             
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r79      r16     null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shl (1|M0)               r5.1<1>:d     r2.6<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r2.5<1>:ud    r2.2<0;1,0>:ud    1:w              
(W)     addc (1|M0)              r8.0<1>:ud    r10.0<0;1,0>:ud   r5.1<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r64.7<1>:ud   r2.2<0;1,0>:ud    5:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r12.1<2>:ud   r7.0<0;1,0>:ud    r10.1<0;1,0>:ud  {I@1}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r64.7<0;1,0>:d    0:w              
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r78      r12     null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r81.0<0;1,0>:ud   r2.10<0;1,0>:uw  {$2.dst}
(W)     mach (1|M0)              r14.0<1>:ud   r81.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,$3.src}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.2<1>:d     r14.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r3.0<1>:d     r13.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.1<1>:ud    r13.0<0;1,0>:ud   30:w              
        addc (8|M0)              r118.0<1>:ud  r4.0<1;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r2.6<1>:d     r3.2<0;1,0>:d     r3.1<0;1,0>:d    {I@2}
        add3 (8|M0)              r77.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r2.6<0>:ud       {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r80.0<0;1,0>:ud   r2.10<0;1,0>:uw  {$3.dst}
(W)     mach (1|M0)              r8.0<1>:ud    r80.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.3<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.2<1>:ud    r7.0<0;1,0>:ud    30:w              
        addc (8|M0)              r119.0<1>:ud  r4.0<1;1,0>:ud    r5.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r9.0<1>:d     r5.3<0;1,0>:d     r5.2<0;1,0>:d    {I@2}
        add3 (8|M0)              r76.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r9.0<0>:ud       {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r79.0<0;1,0>:ud   r2.10<0;1,0>:uw  {$4.dst}
(W)     mach (1|M0)              r12.0<1>:ud   r79.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,$5.src}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r12.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r11.0<0;1,0>:ud   30:w              
        addc (8|M0)              r120.0<1>:ud  r4.0<1;1,0>:ud    r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r10.2<1>:d    r3.0<0;1,0>:d     r2.7<0;1,0>:d    {I@2}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r5.0<0;1,0>:ud    0x4:uw             
        add3 (8|M0)              r75.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r10.2<0>:ud      {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r78.0<0;1,0>:ud   r2.10<0;1,0>:uw  {$5.dst}
(W)     mach (1|M0)              r8.0<1>:ud    r78.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@4}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.3<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.1<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.2<1>:ud    r7.0<0;1,0>:ud    30:w              
        addc (8|M0)              r121.0<1>:ud  r4.0<1;1,0>:ud    r5.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r9.0<1>:d     r5.3<0;1,0>:d     r5.2<0;1,0>:d    {I@2}
(W)     sel (1|M0)    (lt)f0.0   r10.2<1>:ud   r5.0<0;1,0>:ud    0x5:uw             
        add3 (8|M0)              r74.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r9.0<0>:ud       {I@2}
(W)     addc (1|M0)              r11.0<1>:ud   r10.0<0;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r7.0<1>:d     r10.2<0;1,0>:d    2:w               {Compacted,I@3}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r14.0<2>:f    r11.0<0;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r14.1<2>:ud   r12.0<0;1,0>:ud   r10.1<0;1,0>:ud  {I@1}
(W)     addc (1|M0)              r8.0<1>:ud    r10.0<0;1,0>:ud   r7.0<0;1,0>:ud   {AccWrEn}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r73      r14     null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r16.1<2>:ud   r13.0<0;1,0>:ud   r10.1<0;1,0>:ud  {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.6<1>:ud    r5.0<0;1,0>:ud    0x6:uw             
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r72      r16     null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     shl (1|M0)               r3.0<1>:d     r2.6<0;1,0>:d     2:w               {Compacted,I@1}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r5.0<0;1,0>:ud    0x7:uw             
(W)     addc (1|M0)              r9.0<1>:ud    r10.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r10.2<1>:d    r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r12.1<2>:ud   r11.0<0;1,0>:ud   r10.1<0;1,0>:ud  {I@1}
(W)     addc (1|M0)              r13.0<1>:ud   r10.0<0;1,0>:ud   r10.2<0;1,0>:ud  {AccWrEn}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r71      r12     null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r14.0<2>:f    r13.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r14.1<2>:ud   r8.0<0;1,0>:ud    r10.1<0;1,0>:ud  {I@1}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r70      r14     null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mul (1|M0)               acc0.0<1>:ud  r73.0<0;1,0>:ud   r2.10<0;1,0>:uw  {$6.dst}
(W)     mach (1|M0)              r16.0<1>:ud   r73.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,$7.src}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r16.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r15.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r15.0<0;1,0>:ud   30:w              
        addc (8|M0)              r117.0<1>:ud  r4.0<1;1,0>:ud    r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r3.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r69.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r5.0<0>:ud       {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r72.0<0;1,0>:ud   r2.10<0;1,0>:uw  {$7.dst}
(W)     mach (1|M0)              r8.0<1>:ud    r72.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r9.2<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r9.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r9.1<1>:ud    r7.0<0;1,0>:ud    30:w              
        addc (8|M0)              r116.0<1>:ud  r4.0<1;1,0>:ud    r9.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r10.0<1>:d    r9.2<0;1,0>:d     r9.1<0;1,0>:d    {I@2}
        add3 (8|M0)              r68.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r10.0<0>:ud      {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r71.0<0;1,0>:ud   r2.10<0;1,0>:uw  {$8.dst}
(W)     mach (1|M0)              r12.0<1>:ud   r71.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r12.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r11.0<0;1,0>:ud   30:w              
        addc (8|M0)              r115.0<1>:ud  r4.0<1;1,0>:ud    r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r3.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
(W)     shr (1|M0)               r3.0<1>:ud    r2.2<0;1,0>:ud    8:w              
        add3 (8|M0)              r67.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r5.0<0>:ud       {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r70.0<0;1,0>:ud   r2.10<0;1,0>:uw  {$9.dst}
(W)     mach (1|M0)              r8.0<1>:ud    r70.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r9.2<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r9.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r9.1<1>:ud    r7.0<0;1,0>:ud    30:w              
        addc (8|M0)              r114.0<1>:ud  r4.0<1;1,0>:ud    r9.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r10.0<1>:d    r9.2<0;1,0>:d     r9.1<0;1,0>:d    {I@2}
        add3 (8|M0)              r66.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r10.0<0>:ud      {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    0x480:uw             
(W)     mach (1|M0)              r12.0<1>:ud   r3.0<0;1,0>:ud    0x480:ud              {AccWrEn}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r65.6<1>:d    r12.0<0;1,0>:d                   {I@2}
(W)     mov (1|M0)               r65.4<1>:ud   r11.0<0;1,0>:ud                  {I@2}
(~f1.1) goto (8|M0)                          L2512                  L2512                
L2304:
        mov (8|M0)               r39.0<1>:ud   0x0:ud                             
        mov (8|M0)               r40.0<1>:ud   0x0:ud                             
        mov (8|M0)               r41.0<1>:ud   0x0:ud                             
        mov (8|M0)               r42.0<1>:ud   0x0:ud                             
        mov (8|M0)               r43.0<1>:ud   0x0:ud                             
        mov (8|M0)               r44.0<1>:ud   0x0:ud                             
        mov (8|M0)               r45.0<1>:ud   0x0:ud                             
        mov (8|M0)               r46.0<1>:ud   0x0:ud                             
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L2512                  L10256                
L2512:
        join (8|M0)                          L10256                                
L2528:
(W)     mul (1|M0)               acc0.0<1>:ud  r65.5<0;1,0>:ud   r2.6<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r65.5<0;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r64.3<1>:d    r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r70.4<1>:d    r1.3<0;1,0>:d                   
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r64.0<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r70.3<1>:d    15:w                              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud    3:w               {I@3}
(W)     add (1|M0)               r2.5<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r2.5<0;1,0>:d     29:w               {I@1}
(W)     shr (1|M0)               r2.6<1>:ud    r2.5<0;1,0>:ud    3:w              
(W)     or (1|M0)                r8.0<1>:d     r7.0<0;1,0>:d     r5.1<0;1,0>:d    {Compacted,I@2}
(W)     or (1|M0)                r2.5<1>:d     r64.0<0;1,0>:d    8:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r8.0<0;1,0>:ud    r65.8<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    r65.4<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:ud    r65.12<0;1,0>:uw
(W)     mach (1|M0)              r11.0<1>:d    r8.0<0;1,0>:ud    r65.6<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r65.4<0;1,0>:ud   r2.12<0;1,0>:uw 
(W)     add (1|M0)               r8.1<1>:d     r10.0<0;1,0>:d    r11.0<0;1,0>:d   {Compacted,I@2}
(W)     mach (1|M0)              r11.0<1>:d    r65.4<0;1,0>:ud   r2.6<0;1,0>:d   
(W)     addc (1|M0)              r3.0<1>:ud    r8.0<0;1,0>:ud    0x1:ud              {AccWrEn}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    r65.8<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    r65.4<0;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r3.1<1>:ud    r4.0<0;1,0>:ud    r2.6<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:ud    r65.12<0;1,0>:uw
(W)     mach (1|M0)              r7.0<1>:d     r3.0<0;1,0>:ud    r65.6<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:d   r65.4<0;1,0>:ud   r3.2<0;1,0>:uw   {I@4}
(W)     add (1|M0)               r7.1<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mach (1|M0)              r7.0<1>:d     r65.4<0;1,0>:ud   r3.1<0;1,0>:d   
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r70.2<1>:d    0:w                              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r2.5<0;1,0>:ud    r2.3<0;1,0>:ud  
(W)     mov (1|M0)               r70.5<1>:ud   r9.0<0;1,0>:ud                  
(W)     add (1|M0)               r64.6<1>:d    r8.1<0;1,0>:d     r11.0<0;1,0>:d  
(W)     mov (1|M0)               r64.5<1>:ud   r5.0<0;1,0>:ud                  
(W)     add (1|M0)               r64.4<1>:d    r7.1<0;1,0>:d     r7.0<0;1,0>:d    {I@6}
// Loop over the k / 32 sub-blocks.
L3200:
        addc (8|M0)              r3.0<1>:ud    r118.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.0<2>:d     r118.0<1;1,0>:d                  {$10.src}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r21.0<1>:ud   r119.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.1<2>:d     r77.0<1;1,0>:d                  
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r110.0<1>:ud  r118.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        add (8|M0)               r22.1<2>:ud   r20.0<1;1,0>:ud   r77.0<1;1,0>:ud  {Compacted,I@5}
        add (8|M0)               r77.0<1>:ud   acc0.0<1;1,0>:ud  r77.0<1;1,0>:ud 
        addc (8|M0)              r109.0<1>:ud  r119.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.0<2>:d     r119.0<1;1,0>:d                 
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r76.0<1;1,0>:ud  {Compacted,I@6}
        mov (8|M0)               r22.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r76.0<1;1,0>:d                  
        add (8|M0)               r76.0<1>:ud   acc0.0<1;1,0>:ud  r76.0<1;1,0>:ud 
        addc (8|M0)              r3.0<1>:ud    r120.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r55      r4      null:0  0x0            0x04100580           {$13} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        addc (8|M0)              r5.0<1>:ud    r121.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r56      r6      null:0  0x0            0x04100580           {A@5,$14} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r108.0<1>:ud  r120.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r8.0<2>:d     r120.0<1;1,0>:d                  {$12.src}
        sync.nop                             null                             {Compacted,$14.src}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r75.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M0)               r8.1<2>:d     r75.0<1;1,0>:d                  
        add (8|M0)               r75.0<1>:ud   acc0.0<1;1,0>:ud  r75.0<1;1,0>:ud 
        addc (8|M0)              r107.0<1>:ud  r121.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r47      r22     null:0  0x0            0x04100580           {$15} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r10.0<2>:d    r121.0<1;1,0>:d                 
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r22.1<2>:ud   r20.0<1;1,0>:ud   r74.0<1;1,0>:ud  {Compacted,I@7}
        mov (8|M0)               r10.1<2>:d    r74.0<1;1,0>:d                  
        add (8|M0)               r74.0<1>:ud   acc0.0<1;1,0>:ud  r74.0<1;1,0>:ud 
        addc (8|M0)              r3.0<1>:ud    r117.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r22.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r116.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r12.0<2>:d    r117.0<1;1,0>:d                 
        mov (8|M0)               r14.0<2>:d    r116.0<1;1,0>:d                  {$11.dst}
        mov (8|M0)               r16.0<2>:d    r115.0<1;1,0>:d                 
        mov (8|M0)               r18.0<2>:d    r114.0<1;1,0>:d                 
        mov (8|M0)               r12.1<2>:d    r69.0<1;1,0>:d                  
        mov (8|M0)               r14.1<2>:d    r68.0<1;1,0>:d                  
        mov (8|M0)               r16.1<2>:d    r67.0<1;1,0>:d                  
        mov (8|M0)               r18.1<2>:d    r66.0<1;1,0>:d                  
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r57      r8      null:0  0x0            0x04100580           {$0} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$0.src}
        addc (8|M0)              r106.0<1>:ud  r117.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r58      r10     null:0  0x0            0x04100580           {$1} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r59      r12     null:0  0x0            0x04100580           {A@6,$2} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r60      r14     null:0  0x0            0x04100580           {A@5,$3} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r61      r16     null:0  0x0            0x04100580           {A@4,$4} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r62      r18     null:0  0x0            0x04100580           {A@3,$5} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r49      r6      null:0  0x0            0x04100580           {$6} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r69.0<1;1,0>:ud  {Compacted,$6.src}
        add (8|M0)               r69.0<1>:ud   acc0.0<1;1,0>:ud  r69.0<1;1,0>:ud 
        addc (8|M0)              r105.0<1>:ud  r116.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r68.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        add (8|M0)               r68.0<1>:ud   acc0.0<1;1,0>:ud  r68.0<1;1,0>:ud 
        addc (8|M0)              r3.0<1>:ud    r115.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r114.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r51      r6      null:0  0x0            0x04100580           {A@6,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r52      r10     null:0  0x0            0x04100580           {A@4,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r26.0<2>:d    r21.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$7.src}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r67.0<1;1,0>:ud  {Compacted,I@4}
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r66.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r50      r22     null:0  0x0            0x04100580           {$9} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r48      r26     null:0  0x0            0x04100580           {A@5,$12} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r53      r6      null:0  0x0            0x04100580           {A@2,$10} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one slot's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r54      r10     null:0  0x0            0x04100580           {A@1,$11} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (8|M0)               r4.0<1>:f     7.826805e-03:f                              
(W)     shr (1|M0)               r2.6<1>:ud    r70.2<0;1,0>:ud   3:w              
        mov (8|M0)               r20.0<1>:f    r4.0<0;1,0>:f                    {Compacted,F@1}
        mov (8|M0)               r21.0<1>:d    r4.1<0;1,0>:d                   
        mov (8|M0)               r22.0<1>:d    r4.2<0;1,0>:d                    {$9.src}
        mov (8|M0)               r23.0<1>:d    r4.3<0;1,0>:d                   
        mov (8|M0)               r24.0<1>:d    r4.4<0;1,0>:d                   
        mov (8|M0)               r25.0<1>:d    r4.5<0;1,0>:d                   
        mov (8|M0)               r26.0<1>:d    r4.6<0;1,0>:d                    {$12.src}
        mov (8|M0)               r27.0<1>:d    r4.7<0;1,0>:d                   
        mov (8|M0)               r28.0<1>:f    r4.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r29.0<1>:d    r4.1<0;1,0>:d                   
        mov (8|M0)               r30.0<1>:d    r4.2<0;1,0>:d                   
        mov (8|M0)               r31.0<1>:d    r4.3<0;1,0>:d                   
        mov (8|M0)               r32.0<1>:d    r4.4<0;1,0>:d                   
        mov (8|M0)               r33.0<1>:d    r4.5<0;1,0>:d                   
        mov (8|M0)               r34.0<1>:d    r4.6<0;1,0>:d                   
        mov (8|M0)               r35.0<1>:d    r4.7<0;1,0>:d                   
        addc (8|M0)              r104.0<1>:ud  r115.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
(W)     mul (1|M0)               r3.0<1>:d     r2.6<0;1,0>:d     1152:w               {Compacted}
        add (8|M0)               r67.0<1>:ud   acc0.0<1;1,0>:ud  r67.0<1;1,0>:ud 
        addc (8|M0)              r103.0<1>:ud  r114.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
(W)     and (1|M0)               r2.5<1>:d     r70.2<0;1,0>:d    7:w              
        add (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud  r66.0<1;1,0>:ud 
(W)     addc (1|M0)              r94.0<1>:ud   r64.3<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@5}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r2.5<0;1,0>:ud    0x4:uw              {I@3}
        sync.nop                             null                             {Compacted,F@2}
        sync.allwr                           ($0,$1,$2,$3,$4,$5,$13)                
        sync.allrd                           ($10,$11)                
// Matrix engine: first A panel by ones.
        dpas.8x8 (8|M0)          r5:f          null:f            r20:hf            r55.0:hf         {$14}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     shl (1|M0)               r14.0<1>:d    r70.2<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r70.1<1>:ud   r4.0<0;1,0>:ud    r70.4<0;1,0>:ud  {I@2}
(W)     shl (1|M0)               r65.7<1>:d    r2.5<0;1,0>:d     3:w              
(W)     shl (1|M0)               r13.0<1>:d    r2.5<0;1,0>:d     7:w               {Compacted}
(W)     and (1|M0)               r65.4<1>:d    r14.0<0;1,0>:d    4:w               {Compacted,I@4}
(W)     add (1|M0)               r65.6<1>:d    r65.7<0;1,0>:d    -32:w               {I@3}
(W)     and (1|M0)               r65.5<1>:d    r13.0<0;1,0>:d    768:w               {Compacted,I@3}
        sync.allwr                           ($6,$7,$8,$9,$10,$11,$12,$14)                
// Matrix engine: second A panel by ones, accumulated: each slot's activation sum.
        dpas.8x8 (8|M0)          r5:f          r5:f              r28:hf            r47.0:hf         {$15}
        mov (8|M0)               r96.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$15.dst}
(W)     addc (1|M0)              r11.0<1>:ud   r94.0<0;1,0>:ud   r70.5<0;1,0>:ud  {AccWrEn,F@1}
        mov (8|M0)               r102.0<1>:f   r5.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     mov (1|M0)               r2.6<2>:d     r11.0<0;1,0>:d                   {I@2}
(W)     add3 (1|M0)              r70.6<1>:ud   r5.0<0;0>:ud      r70.1<0;0>:ud     r64.6<0>:ud      {I@2}
(W)     addc (1|M0)              r4.0<1>:ud    r11.0<0;1,0>:ud   0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r2.7<2>:d     r70.6<0;1,0>:d                   {I@2}
        mov (8|M0)               r101.0<1>:f   r6.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r99.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
(W)     mov (2|M0)               r3.0<1>:ud    r2.6<1;1,0>:ud                   {I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@2}
(W)     addc (1|M0)              r8.0<1>:ud    r11.0<0;1,0>:ud   0x20:ud              {AccWrEn,F@1}
// Block read: the eight rows' f16 d or dmin.
(W)     send.ugm (1|M0)          r93      r3      null:0  0x0            0x0210B580           {A@3,$13} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (1|M0)               r4.2<2>:d     r4.0<0;1,0>:d                   
(W)     add (1|M0)               r4.3<2>:ud    r6.0<0;1,0>:ud    r70.6<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r11.0<0;1,0>:ud   0x40:ud              {AccWrEn,$13.src}
        mov (8|M0)               r100.0<1>:f   r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r97.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r7.0<1>:ud    r4.2<1;1,0>:ud                   {A@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     addc (1|M0)              r6.0<1>:ud    r11.0<0;1,0>:ud   0x60:ud              {AccWrEn}
// Block read: the eight rows' f16 d or dmin.
(W)     send.ugm (1|M0)          r92      r7      null:0  0x0            0x0210B580           {A@3,$14} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$14.src}
(W)     mov (1|M0)               r8.2<2>:d     r8.0<0;1,0>:d                   
(W)     add (1|M0)               r8.3<2>:ud    r5.0<0;1,0>:ud    r70.6<0;1,0>:ud 
(W)     mov (1|M0)               r2.6<2>:d     r3.0<0;1,0>:d                   
(W)     add (1|M0)               r2.7<2>:ud    r10.0<0;1,0>:ud   r70.6<0;1,0>:ud  {I@6}
(W)     add (1|M0)               r5.1<2>:ud    r7.0<0;1,0>:ud    r70.6<0;1,0>:ud  {I@5}
(W)     mov (1|M0)               r5.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@4}
        mov (8|M0)               r98.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
(W)     mov (2|M0)               r4.0<1>:ud    r2.6<1;1,0>:ud                   {I@2}
(W)     mov (2|M0)               r9.0<1>:ud    r8.2<1;1,0>:ud                   {F@1}
(W)     mov (2|M0)               r8.0<1>:f     r5.0<1;1,0>:f                    {Compacted,I@3}
// Block read: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r126     r4      null:0  0x0            0x0210C580           {A@2,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,I@1}
// Block read: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r127     r9      null:0  0x0            0x0210C580           {$0} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Block read: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r15      r8      null:0  0x0            0x0210C580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mov (8|M0)               r95.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L5480                  L5480                
L5304:
        shr (8|M0)               acc0.0<1>:ud  r127.0<1;1,0>:ud  r65.6<0;1,0>:d   {$0.dst}
        shr (8|M0)               acc2.0<1>:ud  r126.0<1;1,0>:ud  r65.6<0;1,0>:d   {$15.dst}
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r15.0<1;1,0>:ud   r65.6<0;1,0>:d   {$1.dst}
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$4.dst}
        bfn.0xF8 (8|M0)          r91.0<1>:ud   acc0.0<1;0>:ud    r70.3<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        sync.nop                             null                             {Compacted,$5.dst}
        bfn.0xF8 (8|M0)          r90.0<1>:ud   acc0.0<1;0>:ud    r70.3<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L5480                  L5560                
L5480:
        join (8|M0)                          L5560                                
L5496:
        shr (8|M0)               r3.0<1>:ud    r127.0<1;1,0>:ud  r65.7<0;1,0>:d   {$0.dst}
        shr (8|M0)               r4.0<1>:ud    r126.0<1;1,0>:ud  r65.7<0;1,0>:d   {$15.dst}
        sync.nop                             null                             {Compacted,$4.dst}
        and (8|M0)               r91.0<1>:d    r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$5.dst}
        and (8|M0)               r90.0<1>:d    r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L5560:
        join (8|M0)                          L10256                                
L5576:
(W)     addc (1|M0)              r3.0<1>:ud    r11.0<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$15.src}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r65.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r2.5<1>:ud    r4.0<0;1,0>:ud    r70.6<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r5.3<2>:ud    r6.0<0;1,0>:ud    r2.5<0;1,0>:ud   {I@2}
(W)     mov (2|M0)               r7.0<1>:ud    r5.2<1;1,0>:ud                   {I@1}
        sync.allrd                           ($0,$1)                
// Block read: half of the sub-block pair's 8 nibble words per row.
(W)     send.ugm (1|M0)          r8       r7      null:0  0x0            0x0240E580           {A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r16.0<1>:ud   r7.0<0;1,0>:ud    0x80:ud              {AccWrEn}
(W)     add (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud  r7.1<0;1,0>:ud  
(W)     mov (1|M0)               r18.0<1>:f    r16.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r18.1<1>:ud   r17.0<0;1,0>:ud                  {I@1}
// Block read: half of the sub-block pair's 8 nibble words per row.
(W)     send.ugm (1|M0)          r12      r18     null:0  0x0            0x0240E580           {A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        shr (8|M0)               r4.0<1>:ud    r8.0<1;1,0>:ud    r65.4<0;1,0>:d   {$2.dst}
        shr (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud    r65.4<0;1,0>:d  
        shr (8|M0)               r19.0<1>:ud   r10.0<1;1,0>:ud   r65.4<0;1,0>:d  
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     252645135:d               {I@3}
        and (8|M0)               r32.0<1>:d    r3.0<1;1,0>:d     252645135:d               {I@3}
        mov (8|M0)               r23.0<2>:hf   r4.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r7.0<4>:ub    r4.1<4;1,0>:ub                  
        mov (8|M0)               r17.0<4>:ub   r4.2<4;1,0>:ub                  
        mov (8|M0)               r18.0<4>:ub   r4.3<4;1,0>:ub                   {$1.src}
        and (8|M0)               r4.0<1>:d     r19.0<1;1,0>:d    252645135:d               {F@1}
        shr (8|M0)               r6.0<1>:ud    r11.0<1;1,0>:ud   r65.4<0;1,0>:d  
        mov (8|M0)               r10.0<4>:ub   r32.3<4;1,0>:ub                  {I@6}
        mov (8|M0)               r3.0<4>:ub    r4.1<4;1,0>:ub                   {I@3}
        mov (8|M0)               r8.0<4>:ub    r32.1<4;1,0>:ub                 
        shr (8|M0)               r20.0<1>:ud   r12.0<1;1,0>:ud   r65.4<0;1,0>:d   {$1.dst}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r12.0<2>:hf   r3.0<4;1,0>:ub                   {A@1}
        and (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     252645135:d               {F@2}
        shr (8|M0)               r5.0<1>:ud    r13.0<1;1,0>:ud   r65.4<0;1,0>:d  
        mov (8|M0)               r16.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r27.0<2>:hf   r4.0<4;1,0>:ub                  
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r32.2<4;1,0>:ub                  {F@3}
        mov (8|M0)               r27.1<2>:uw   r12.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r8.0<4>:ub    r4.2<4;1,0>:ub                   {F@1}
        mov (8|M0)               r12.0<4>:ub   r10.3<4;1,0>:ub                  {I@5}
        mov (8|M0)               r25.0<2>:hf   r32.0<4;1,0>:ub                 
        shr (8|M0)               r21.0<1>:ud   r14.0<1;1,0>:ud   r65.4<0;1,0>:d  
        mov (8|M0)               r31.0<2>:hf   r18.0<4;1,0>:ub                 
        mov (8|M0)               r29.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r10.2<4;1,0>:ub                 
        mov (8|M0)               r26.0<2>:hf   r7.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r28.0<2>:hf   r8.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r25.1<2>:uw   r9.0<2;1,0>:uw                   {F@5}
        mov (8|M0)               r26.1<2>:uw   r11.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r8.0<2>:hf    r12.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r9.0<4>:ub    r4.3<4;1,0>:ub                  
        mov (8|M0)               r11.0<4>:ub   r10.1<4;1,0>:ub                 
        and (8|M0)               r4.0<1>:d     r20.0<1;1,0>:d    252645135:d              
        and (8|M0)               r10.0<1>:d    r5.0<1;1,0>:d     252645135:d              
        mov (8|M0)               r24.0<2>:hf   r17.0<4;1,0>:ub                 
        mov (8|M0)               r30.0<2>:hf   r3.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r7.0<2>:hf    r9.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r13.0<2>:hf   r11.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r6.0<4>:ub    r4.1<4;1,0>:ub                   {I@2}
        mov (8|M0)               r24.1<2>:uw   r31.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r30.1<2>:uw   r8.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r9.0<4>:ub    r4.2<4;1,0>:ub                   {F@2}
        mov (8|M0)               r11.0<4>:ub   r4.3<4;1,0>:ub                   {F@1}
        mov (8|M0)               r31.0<2>:hf   r4.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r8.0<4>:ub    r10.1<4;1,0>:ub                 
        and (8|M0)               r4.0<1>:d     r21.0<1;1,0>:d    252645135:d               {F@1}
        mov (8|M0)               r23.1<2>:uw   r16.0<2;1,0>:uw                 
        mov (8|M0)               r28.1<2>:uw   r7.0<2;1,0>:uw                  
        mov (8|M0)               r29.1<2>:uw   r13.0<2;1,0>:uw                 
        mov (8|M0)               r3.0<2>:hf    r11.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r12.0<2>:hf   r8.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r11.0<4>:ub   r4.3<4;1,0>:ub                   {F@3}
        mov (8|M0)               r6.0<4>:ub    r10.2<4;1,0>:ub                  {F@1}
        shr (8|M0)               r22.0<1>:ud   r15.0<1;1,0>:ud   r65.4<0;1,0>:d  
        mov (8|M0)               r33.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r34.0<2>:hf   r6.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r33.1<2>:uw   r12.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r6.0<2>:hf    r11.0<4;1,0>:ub                 
        sync.nop                             null                             {Compacted,A@1}
// Matrix engine: first column tile, values 0-15.
        dpas.8x8 (8|M0)          r11:f         null:f            r23:hf            r55.0:hf         {$3}
        mov (8|M0)               r32.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r31.1<2>:uw   r7.0<2;1,0>:uw                  
        mov (8|M0)               r32.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r7.0<4>:ub    r10.3<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r4.1<4;1,0>:ub                  
        mov (8|M0)               r9.0<2>:hf    r7.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r5.0<2>:hf    r3.0<4;1,0>:ub                   {I@1}
        and (8|M0)               r7.0<1>:d     r22.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r35.0<2>:hf   r4.0<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r4.2<4;1,0>:ub                  
        mov (8|M0)               r34.1<2>:uw   r9.0<2;1,0>:uw                  
        mov (8|M0)               r35.1<2>:uw   r5.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r9.0<4>:ub    r7.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r5.0<4>:ub    r7.3<4;1,0>:ub                  
        mov (8|M0)               r3.0<4>:ub    r7.2<4;1,0>:ub                  
        mov (8|M0)               r36.0<2>:hf   r8.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r8.0<2>:hf    r5.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r37.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r36.1<2>:uw   r6.0<2;1,0>:uw                   {F@4}
        mov (8|M0)               r38.0<2>:hf   r3.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r37.1<2>:uw   r10.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r38.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r4.0<1>:f     r91.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// Matrix engine: first column tile, values 16-31, accumulated.
        dpas.8x8 (8|M0)          r11:f         r11:f             r31:hf            r47.0:hf         {$3}
        mov (8|M0)               acc0.0<1>:f   r93.0<1;1,0>:hf                  {$13.dst}
        mov (8|M0)               acc1.0<1>:f   r92.0<1;1,0>:hf                  {$14.dst}
        mov (8|M0)               r22.0<1>:f    r90.0<1;1,0>:ud                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@4}
        mul (8|M0)               acc1.0<1>:f   -acc1.0<1;1,0>:f  r22.0<1;1,0>:f   {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   r89.0<1;0>:f      acc0.0<1;0>:f     r11.0<1>:f       {Compacted,$3.dst}
        mad (8|M0)               acc3.0<1>:f   r88.0<1;0>:f      acc0.0<1;0>:f     r12.0<1>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r87.0<1;0>:f      acc0.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r86.0<1;0>:f      acc0.0<1;0>:f     r14.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r85.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r5.0<1>:f     r84.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r83.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r82.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r102.0<1>:f     
        mad (8|M0)               r88.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r101.0<1>:f     
        mad (8|M0)               r87.0<1>:f    r19.0<1;0>:f      acc1.0<1;0>:f     r100.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r86.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r99.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r85.0<1>:f    r7.0<1;0>:f       acc1.0<1;0>:f     r98.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r84.0<1>:f    r5.0<1;0>:f       acc1.0<1;0>:f     r97.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r83.0<1>:f    r8.0<1;0>:f       acc1.0<1;0>:f     r96.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r82.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r95.0<1>:f      
(~f1.1) goto (8|M0)                          L10080                  L10080                
L7480:
(W)     addc (1|M0)              r11.0<1>:ud   r94.0<0;1,0>:ud   r64.5<0;1,0>:ud  {AccWrEn,A@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.6<2>:d     r11.0<0;1,0>:d                   {I@2}
(W)     add3 (1|M0)              r70.1<1>:ud   r3.0<0;0>:ud      r70.1<0;0>:ud     r64.4<0>:ud      {I@2}
(W)     addc (1|M0)              r5.0<1>:ud    r11.0<0;1,0>:ud   0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r2.7<2>:d     r70.1<0;1,0>:d                   {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (2|M0)               r4.0<1>:ud    r2.6<1;1,0>:ud                   {I@2}
(W)     addc (1|M0)              r8.0<1>:ud    r11.0<0;1,0>:ud   0x20:ud              {AccWrEn}
// Block read: the eight rows' f16 d or dmin.
(W)     send.ugm (1|M0)          r91      r4      null:0  0x0            0x0210B580           {A@2,$4} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                   
(W)     add (1|M0)               r5.3<2>:ud    r6.0<0;1,0>:ud    r70.1<0;1,0>:ud 
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r4.0<1>:ud    r11.0<0;1,0>:ud   0x40:ud              {AccWrEn,$4.src}
(W)     mov (2|M0)               r7.0<1>:ud    r5.2<1;1,0>:ud                   {I@3}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r11.0<0;1,0>:ud   0x60:ud              {AccWrEn}
// Block read: the eight rows' f16 d or dmin.
(W)     send.ugm (1|M0)          r90      r7      null:0  0x0            0x0210B580           {A@3,$5} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$5.src}
(W)     mov (1|M0)               r8.2<2>:d     r8.0<0;1,0>:d                   
(W)     add (1|M0)               r8.3<2>:ud    r3.0<0;1,0>:ud    r70.1<0;1,0>:ud 
(W)     mov (1|M0)               r2.6<2>:d     r4.0<0;1,0>:d                   
(W)     add (1|M0)               r2.7<2>:ud    r10.0<0;1,0>:ud   r70.1<0;1,0>:ud  {I@6}
(W)     add (1|M0)               r3.1<2>:ud    r7.0<0;1,0>:ud    r70.1<0;1,0>:ud  {I@5}
(W)     mov (1|M0)               r3.0<2>:f     r6.0<0;1,0>:f                    {Compacted,I@4}
(W)     mov (2|M0)               r9.0<1>:ud    r8.2<1;1,0>:ud                  
(W)     mov (2|M0)               r5.0<1>:ud    r2.6<1;1,0>:ud                   {I@3}
(W)     mov (2|M0)               r8.0<1>:f     r3.0<1;1,0>:f                    {Compacted,A@1}
// Block read: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r125     r9      null:0  0x0            0x0210C580           {A@2,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,I@1}
// Block read: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r124     r5      null:0  0x0            0x0210C580           {$10} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Block read: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r14      r8      null:0  0x0            0x0210C580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(f0.0)  goto (8|M0)                          L8104                  L8104                
L7944:
        shr (8|M0)               acc0.0<1>:ud  r125.0<1;1,0>:ud  r65.6<0;1,0>:d   {$12.dst}
        shr (8|M0)               acc2.0<1>:ud  r124.0<1;1,0>:ud  r65.6<0;1,0>:d   {$10.dst}
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   r65.6<0;1,0>:d   {$11.dst}
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r112.0<1>:ud  acc0.0<1;0>:ud    r70.3<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r113.0<1>:ud  acc0.0<1;0>:ud    r70.3<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L8104                  L8168                
L8104:
        join (8|M0)                          L8168                                
L8120:
        shr (8|M0)               r3.0<1>:ud    r125.0<1;1,0>:ud  r65.7<0;1,0>:d   {$12.dst}
        shr (8|M0)               r4.0<1>:ud    r124.0<1;1,0>:ud  r65.7<0;1,0>:d   {$10.dst}
        and (8|M0)               r112.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r113.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L8168:
        join (8|M0)                          L10080                                
L8184:
(W)     addc (1|M0)              r3.0<1>:ud    r11.0<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r65.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r2.5<1>:ud    r4.0<0;1,0>:ud    r70.1<0;1,0>:ud  {I@2}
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
(W)     send.ugm (1|M0)          r12      r18     null:0  0x0            0x0240E580           {A@1,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        shr (8|M0)               r4.0<1>:ud    r8.0<1;1,0>:ud    r65.4<0;1,0>:d   {$6.dst}
        shr (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud    r65.4<0;1,0>:d  
        shr (8|M0)               r19.0<1>:ud   r10.0<1;1,0>:ud   r65.4<0;1,0>:d  
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     252645135:d               {I@3}
        and (8|M0)               r32.0<1>:d    r3.0<1;1,0>:d     252645135:d               {I@3}
        mov (8|M0)               r23.0<2>:hf   r4.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r7.0<4>:ub    r4.1<4;1,0>:ub                  
        mov (8|M0)               r17.0<4>:ub   r4.2<4;1,0>:ub                  
        mov (8|M0)               r18.0<4>:ub   r4.3<4;1,0>:ub                   {$11.src}
        and (8|M0)               r4.0<1>:d     r19.0<1;1,0>:d    252645135:d               {F@1}
        shr (8|M0)               r6.0<1>:ud    r11.0<1;1,0>:ud   r65.4<0;1,0>:d  
        mov (8|M0)               r10.0<4>:ub   r32.3<4;1,0>:ub                  {I@6}
        mov (8|M0)               r3.0<4>:ub    r4.1<4;1,0>:ub                   {I@3}
        mov (8|M0)               r8.0<4>:ub    r32.1<4;1,0>:ub                 
        shr (8|M0)               r20.0<1>:ud   r12.0<1;1,0>:ud   r65.4<0;1,0>:d   {$11.dst}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r12.0<2>:hf   r3.0<4;1,0>:ub                   {A@1}
        and (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     252645135:d               {F@2}
        shr (8|M0)               r5.0<1>:ud    r13.0<1;1,0>:ud   r65.4<0;1,0>:d  
        mov (8|M0)               r16.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r27.0<2>:hf   r4.0<4;1,0>:ub                  
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r32.2<4;1,0>:ub                  {F@3}
        mov (8|M0)               r27.1<2>:uw   r12.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r8.0<4>:ub    r4.2<4;1,0>:ub                   {F@1}
        mov (8|M0)               r12.0<4>:ub   r10.3<4;1,0>:ub                  {I@5}
        mov (8|M0)               r25.0<2>:hf   r32.0<4;1,0>:ub                 
        shr (8|M0)               r21.0<1>:ud   r14.0<1;1,0>:ud   r65.4<0;1,0>:d  
        mov (8|M0)               r31.0<2>:hf   r18.0<4;1,0>:ub                 
        mov (8|M0)               r29.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r10.2<4;1,0>:ub                 
        mov (8|M0)               r26.0<2>:hf   r7.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r28.0<2>:hf   r8.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r25.1<2>:uw   r9.0<2;1,0>:uw                   {F@5}
        mov (8|M0)               r26.1<2>:uw   r11.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r8.0<2>:hf    r12.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r9.0<4>:ub    r4.3<4;1,0>:ub                  
        mov (8|M0)               r11.0<4>:ub   r10.1<4;1,0>:ub                 
        and (8|M0)               r4.0<1>:d     r20.0<1;1,0>:d    252645135:d              
        and (8|M0)               r10.0<1>:d    r5.0<1;1,0>:d     252645135:d              
        mov (8|M0)               r24.0<2>:hf   r17.0<4;1,0>:ub                 
        mov (8|M0)               r30.0<2>:hf   r3.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r7.0<2>:hf    r9.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r13.0<2>:hf   r11.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r6.0<4>:ub    r4.1<4;1,0>:ub                   {I@2}
        mov (8|M0)               r24.1<2>:uw   r31.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r30.1<2>:uw   r8.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r9.0<4>:ub    r4.2<4;1,0>:ub                   {F@2}
        mov (8|M0)               r11.0<4>:ub   r4.3<4;1,0>:ub                   {F@1}
        mov (8|M0)               r31.0<2>:hf   r4.0<4;1,0>:ub                   {I@4}
        mov (8|M0)               r8.0<4>:ub    r10.1<4;1,0>:ub                 
        and (8|M0)               r4.0<1>:d     r21.0<1;1,0>:d    252645135:d               {F@1}
        mov (8|M0)               r23.1<2>:uw   r16.0<2;1,0>:uw                 
        mov (8|M0)               r28.1<2>:uw   r7.0<2;1,0>:uw                  
        mov (8|M0)               r29.1<2>:uw   r13.0<2;1,0>:uw                 
        mov (8|M0)               r3.0<2>:hf    r11.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r12.0<2>:hf   r8.0<4;1,0>:ub                   {I@5}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r11.0<4>:ub   r4.3<4;1,0>:ub                   {F@3}
        mov (8|M0)               r6.0<4>:ub    r10.2<4;1,0>:ub                  {F@1}
        shr (8|M0)               r22.0<1>:ud   r15.0<1;1,0>:ud   r65.4<0;1,0>:d  
        mov (8|M0)               r33.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r34.0<2>:hf   r6.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r33.1<2>:uw   r12.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r6.0<2>:hf    r11.0<4;1,0>:ub                 
        sync.nop                             null                             {Compacted,A@1}
// Matrix engine: second column tile, values 0-15.
        dpas.8x8 (8|M0)          r11:f         null:f            r23:hf            r55.0:hf         {$7}
        mov (8|M0)               r32.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r31.1<2>:uw   r7.0<2;1,0>:uw                  
        mov (8|M0)               r32.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r7.0<4>:ub    r10.3<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r4.1<4;1,0>:ub                  
        mov (8|M0)               r9.0<2>:hf    r7.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r5.0<2>:hf    r3.0<4;1,0>:ub                   {I@1}
        and (8|M0)               r7.0<1>:d     r22.0<1;1,0>:d    252645135:d               {F@2}
        mov (8|M0)               r35.0<2>:hf   r4.0<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r4.2<4;1,0>:ub                  
        mov (8|M0)               r34.1<2>:uw   r9.0<2;1,0>:uw                  
        mov (8|M0)               r35.1<2>:uw   r5.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r9.0<4>:ub    r7.1<4;1,0>:ub                   {I@4}
        mov (8|M0)               r5.0<4>:ub    r7.3<4;1,0>:ub                  
        mov (8|M0)               r3.0<4>:ub    r7.2<4;1,0>:ub                  
        mov (8|M0)               r36.0<2>:hf   r8.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r8.0<2>:hf    r5.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r37.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r36.1<2>:uw   r6.0<2;1,0>:uw                   {F@4}
        mov (8|M0)               r38.0<2>:hf   r3.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r37.1<2>:uw   r10.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r38.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r4.0<1>:f     r112.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,A@1}
// Matrix engine: second column tile, values 16-31, accumulated.
        dpas.8x8 (8|M0)          r11:f         r11:f             r31:hf            r47.0:hf         {$7}
        mov (8|M0)               acc0.0<1>:f   r91.0<1;1,0>:hf                  {$4.dst}
        mov (8|M0)               r23.0<1>:f    r113.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               acc1.0<1>:f   r90.0<1;1,0>:hf                  {$5.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@4}
        mul (8|M0)               acc1.0<1>:f   -acc1.0<1;1,0>:f  r23.0<1;1,0>:f   {Compacted,F@3}
        mad (8|M0)               acc2.0<1>:f   r39.0<1;0>:f      acc0.0<1;0>:f     r11.0<1>:f       {Compacted,$7.dst}
        mad (8|M0)               acc3.0<1>:f   r40.0<1;0>:f      acc0.0<1;0>:f     r12.0<1>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r41.0<1;0>:f      acc0.0<1;0>:f     r13.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r42.0<1;0>:f      acc0.0<1;0>:f     r14.0<1>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r43.0<1;0>:f      acc0.0<1;0>:f     r15.0<1>:f       {Compacted}
        mad (8|M0)               r5.0<1>:f     r44.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r45.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r46.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    acc2.0<1;0>:f     acc1.0<1;0>:f     r102.0<1>:f     
        mad (8|M0)               r40.0<1>:f    acc3.0<1;0>:f     acc1.0<1;0>:f     r101.0<1>:f     
        mad (8|M0)               r41.0<1>:f    r20.0<1;0>:f      acc1.0<1;0>:f     r100.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r42.0<1>:f    r3.0<1;0>:f       acc1.0<1;0>:f     r99.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r43.0<1>:f    r7.0<1;0>:f       acc1.0<1;0>:f     r98.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r44.0<1>:f    r5.0<1;0>:f       acc1.0<1;0>:f     r97.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r45.0<1>:f    r8.0<1;0>:f       acc1.0<1;0>:f     r96.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r46.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r95.0<1>:f      
L10080:
        join (8|M0)                          L10256                                
L10096:
(W)     add (1|M0)               r70.2<1>:d    r70.2<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r70.2<0;1,0>:ud   r64.7<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L10256                  L10256                
L10144:
        mov (8|M0)               r114.0<1>:f   r103.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r115.0<1>:f   r104.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r116.0<1>:f   r105.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r117.0<1>:f   r106.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r121.0<1>:d   r107.0<1;1,0>:d                 
        mov (8|M0)               r120.0<1>:d   r108.0<1;1,0>:d                 
        mov (8|M0)               r119.0<1>:d   r109.0<1;1,0>:d                 
        mov (8|M0)               r118.0<1>:d   r110.0<1;1,0>:d                 
// Next sub-block.
(W)     jmpi                                 L3200                                
L10256:
        join (8|M0)                          L13624                                
L10272:
        mov (8|M0)               r18.0<1>:d    r65.0<1;1,0>:uw                 
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r111.0<0;1,0>:d   r64.1<0;1,0>:d  
        add (8|M0)               r17.0<1>:d    r64.0<0;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r111.0<0;1,0>:d   r64.1<0;1,0>:d  
(~f1.0) cmp (8|M0)    (ge)f1.0   null<1>:ud    r17.0<1;1,0>:ud   r2.3<0;1,0>:ud   {I@2}
(f1.0)  goto (8|M0)                          L11920                  L11920                
L10360:
        shl (8|M0)               r3.0<1>:d     r17.0<1;1,0>:d    2:w               {Compacted,F@7}
        shr (8|M0)               r4.0<1>:ud    r17.0<1;1,0>:ud   30:w               {$15.src}
        addc (8|M0)              r13.0<1>:ud   r3.0<1;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,Compacted,A@2}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r64.2<0;1,0>:ud   0x1:uw             
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r2.1<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r81.0<0;1,0>:uw 
(W)     mach (1|M0)              r6.0<1>:ud    r2.3<0;1,0>:ud    r81.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$10.src}
(W)     shl (1|M0)               r2.7<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.5<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r5.0<0;1,0>:ud    30:w              
        sync.allrd                           ($1,$11)                
        addc (8|M0)              r8.0<1>:ud    r13.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$0.src}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r12.0<1;0>:ud     r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store the 16 sums at y[id * n + row] for the live slots.
        send.ugm (8|M0)          null     r10     r89:1   0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L11920                  L11920                
L10616:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r80.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r80.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r64.2<0;1,0>:d    2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r13.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r12.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r88:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L11920                  L11920                
L10800:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r79.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r79.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r64.2<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r13.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r12.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r87:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L11920                  L11920                
L10992:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r78.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r78.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r64.2<0;1,0>:d    4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r13.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r12.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r86:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L11920                  L11920                
L11184:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r73.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r73.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r64.2<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r13.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r12.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r85:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L11920                  L11920                
L11376:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r72.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r72.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r64.2<0;1,0>:d    6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r13.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r12.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r84:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L11920                  L11920                
L11568:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r71.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r71.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r64.2<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r13.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r12.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r83:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L11920                  L11920                
L11760:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r70.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r70.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r13.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r12.0<1;0>:ud     r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r82:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
L11920:
        join (8|M0)                          L13624                                
L11936:
(W)     or (1|M0)                r2.5<1>:d     r64.0<0;1,0>:d    8:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:hf    0x1:hf                             
        add (8|M0)               r16.0<1>:d    r2.5<0;1,0>:d     r18.0<1;1,0>:d   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$10.src}
(f0.0)  sel (8|M0)               r5.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw              {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r16.0<1;1,0>:ud   r2.3<0;1,0>:ud   {I@2}
(f0.1)  sel (8|M0)               r4.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw              {$15.src}
        or (8|M0)     (ne)f0.1   null<1>:uw    r4.0<1;1,0>:uw    r5.0<1;1,0>:uw   {I@1}
(f0.1)  goto (8|M0)                          L13624                  L13624                
L12056:
        shl (8|M0)               r3.0<1>:d     r16.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r16.0<1;1,0>:ud   30:w              
        addc (8|M0)              r123.0<1>:ud  r3.0<1;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r64.2<0;1,0>:ud   0x1:uw             
        add3 (8|M0)              r122.0<1>:ud  acc0.0<1;0>:ud    r4.0<1;0>:ud      r2.1<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r81.0<0;1,0>:uw 
(W)     mach (1|M0)              r6.0<1>:ud    r2.3<0;1,0>:ud    r81.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.5<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r5.0<0;1,0>:ud    30:w              
        sync.allrd                           ($1,$2,$3,$4,$5,$9,$11,$13,$14)                
        addc (8|M0)              r8.0<1>:ud    r123.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r7.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$0.src}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r122.0<1;0>:ud    r7.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r39:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L13624                  L13624                
L12320:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r80.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r80.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r64.2<0;1,0>:d    2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r123.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r122.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r40:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L13624                  L13624                
L12504:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r79.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r79.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r64.2<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r123.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r122.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r41:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L13624                  L13624                
L12696:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r78.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r78.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r64.2<0;1,0>:d    4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r123.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r122.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r42:1   0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L13624                  L13624                
L12888:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r73.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r73.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r64.2<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r123.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r122.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r43:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L13624                  L13624                
L13080:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r72.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r72.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r64.2<0;1,0>:d    6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r123.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r122.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r44:1   0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L13624                  L13624                
L13272:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r71.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r71.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r64.2<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r123.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r122.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r45:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L13624                  L13624                
L13464:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r70.0<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r70.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.7<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.5<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r6.0<1>:ud    r123.0<1;1,0>:ud  r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r5.0<1>:d     r2.7<0;1,0>:d     r2.6<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r122.0<1;0>:ud    r5.0<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r8      r46:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
L13624:
        join (8|M0)                          L13640                                
L13640:
(W)     mov (8|M0)               r127.0<1>:f   r63.0<1;1,0>:f                   {Compacted,$0.dst}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L13664:
(W)     mov (16|M0)              null<1>:ud    0xAEB07B7:ud                             
(W)     mov (16|M0)              null<1>:ud    0x7472D47B:ud                             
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
