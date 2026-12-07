// moe_iq4xs_f16(words, weights, counts, order, y, k, n, used, capacity): grouped IQ4_XS expert products on
// FP16 activations. SIMD8; eight tokens of one expert's list and 16 output rows per thread, one 32-value
// sub-block of k per step. Baseline moe_iq4xs_f16.cl. Registers: r43-r50 and r51-r58 the two A panels;
// r26 / r34 the B operands (low then high nibbles as FP16, from the codebook table held in registers);
// r16 the FP32 products, scaled by the row's block scale into the sums.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Load the arguments.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r42.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r59.0<1>:d    r42.7<0;1,0>:d                   {A@1}
(W)     shl (1|M0)               r2.6<1>:d     r42.6<0;1,0>:d    7:w               {$0.dst}
(W)     shl (1|M0)               r3.0<1>:d     r59.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.1<1>:ud    r59.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r2.7<1>:d     r42.8<0;1,0>:ub   4:w              
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r6.1<2>:ud    r5.0<0;0>:ud      r3.1<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r59.2<1>:d    r2.6<0;1,0>:d     r2.7<0;1,0>:d   
// Load counts[expert], one dword.
(W)     send.ugm (1|M0)          r60      r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r59.2<0;1,0>:ud   r2.3<0;1,0>:ud   {I@1}
(W)     shl (1|M0)               r59.1<1>:d    r42.1<0;1,0>:d    3:w               {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
(W&f0.1) cmp (8|M0)   (lt)f0.1   null<1>:ud    r59.1<0;1,0>:ud   r60.0<0;1,0>:ud  {I@1}
(~f0.1) goto (8|M0)                          L19016                  L19016                
L328:
(W)     mul (1|M0)               acc0.0<1>:ud  r59.0<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r59.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     mov (8|M0)               r61.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r63.0<1>:d    r61.0<1;1,0>:uw                  {I@2}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r59.1<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r59.3<1>:d    r60.0<0;1,0>:d    -r59.1<0;1,0>:d 
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r5.1<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@2}
(W)     shr (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r62.0<1>:ud   r5.2<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@3}
(W)     shl (1|M0)               r7.1<1>:d     r5.1<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r8.0<1>:d     r7.1<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r10.0<2>:f    r62.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r59.5<1>:ud   r9.0<0;0>:ud      r8.0<0;0>:ud      r1.7<0>:ud       {I@1}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.4<0;1,0>:d     0:w              
(W)     mov (1|M0)               r10.1<2>:d    r59.5<0;1,0>:d                   {I@2}
        shl (8|M0)               r3.0<1>:d     r63.0<1;1,0>:d    2:w               {Compacted}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r66      r10     null:0  0x0            0x02108580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     sel (1|M0)    (lt)f0.0   r2.6<1>:ud    r59.3<0;1,0>:ud   0x8:uw             
        shr (8|M0)               r4.0<1>:ud    r63.0<1;1,0>:ud   30:w              
        addc (8|M0)              r64.0<1>:ud   r3.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     shr (1|M0)               r59.6<1>:ud   r2.2<0;1,0>:ud    1:w              
(W)     add (1|M0)               r59.4<1>:d    r2.6<0;1,0>:d     -1:w               {I@4}
        add3 (8|M0)              r65.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r1.1<0>:ud       {I@4}
(~f0.1) goto (8|M0)                          L728                  L728                
L696:
(W)     mov (1|M0)               r59.7<1>:d    -1:w                              
        goto (8|M0)                          L728                  L1120                
L728:
        join (8|M0)                          L1120                                
L744:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.6<1>:f     r2.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.6<0;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r3.2<1>:f     r66.0<0;1,0>:ud                  {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r4.0<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {A@2}
(W)     mov (1|M0)               r2.7<1>:ud    r2.6<0;1,0>:f                   
(W)     mov (1|M0)               r4.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r4.1<1>:f     r3.2<0;1,0>:f     r4.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.4<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r66.0<0;1,0>:d    -r4.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    r4.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r5.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r5.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r5.1<1>:f     r5.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r5.2<1>:f     r3.2<0;0>:f       r5.1<0;0>:f       -r2.6<0>:f       {F@1}
(W)     mad (1|M0)               r6.0<1>:f     r5.5<0;0>:f       r5.1<0;0>:f       -r5.4<0>:f      
(W)     add (1|M0)               r7.0<1>:f     r5.2<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r8.0<1>:f     r4.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r9.1<0;1,0>:d     r2.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r10.0<1>:d    r9.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     add (1|M0)               r11.0<1>:d    r66.0<0;1,0>:d    -r10.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.0   r12.0<1>:ud   r11.0<0;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r59.7<1>:d    r9.0<0;0>:d       r5.0<0;0>:d       -r12.0<0>:d      {I@1}
L1120:
        join (8|M0)                          L19016                                
L1136:
(W)     mul (1|M0)               acc0.0<1>:ud  r59.7<0;1,0>:ud   r59.12<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r59.7<0;1,0>:ud   r59.6<0;1,0>:ud  {AccWrEn}
(W)     cmp (1|M0)    (eq)f0.0   null<1>:d     r59.4<0;1,0>:d    0:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.0<1>:hf    0.0:hf                             
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
(W&f0.0) sel (1|M0)              r8.0<1>:d     r7.0<0;1,0>:w     4:w               {F@1}
        addc (8|M0)              r67.0<1>:ud   r64.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r68.0<1>:ud   acc0.0<1;0>:ud    r65.0<1;0>:ud     r6.0<0>:ud       {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r62.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$2.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r59.5<0;1,0>:ud  {I@1}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r69      r12     null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f0.1) goto (8|M0)                          L1392                  L1392                
L1360:
(W)     mov (1|M0)               r60.1<1>:d    -1:w                              
        goto (8|M0)                          L1392                  L1784                
L1392:
        join (8|M0)                          L1784                                
L1408:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.6<1>:f     r2.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.6<0;1,0>:f                    {@2,$5}
(W)     mov (1|M0)               r3.2<1>:f     r69.0<0;1,0>:ud                  {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mad (1|M0)               r4.0<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r2.6<0;1,0>:f                   
(W)     mov (1|M0)               r4.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r4.1<1>:f     r3.2<0;1,0>:f     r4.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.4<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r69.0<0;1,0>:d    -r4.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    r4.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r5.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r5.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r5.1<1>:f     r5.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r5.2<1>:f     r3.2<0;0>:f       r5.1<0;0>:f       -r2.6<0>:f       {F@1}
(W)     mad (1|M0)               r6.0<1>:f     r5.5<0;0>:f       r5.1<0;0>:f       -r5.4<0>:f      
(W)     add (1|M0)               r7.0<1>:f     r5.2<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r8.0<1>:f     r4.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r9.1<0;1,0>:d     r2.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r10.0<1>:d    r9.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     add (1|M0)               r11.0<1>:d    r69.0<0;1,0>:d    -r10.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.0   r12.0<1>:ud   r11.0<0;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r60.1<1>:d    r9.0<0;0>:d       r5.0<0;0>:d       -r12.0<0>:d      {I@1}
L1784:
        join (8|M0)                          L19016                                
L1800:
(W)     mul (1|M0)               acc0.0<1>:ud  r60.1<0;1,0>:ud   r59.12<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r60.1<0;1,0>:ud   r59.6<0;1,0>:ud  {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r59.4<0;1,0>:ud   0x2:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r70.0<1>:ud   r64.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r71.0<1>:ud   acc0.0<1;0>:ud    r65.0<1;0>:ud     r6.0<0>:ud       {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r62.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r59.5<0;1,0>:ud  {I@1}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r72      r12     null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f0.1) goto (8|M0)                          L2048                  L2048                
L2016:
(W)     mov (1|M0)               r60.2<1>:d    -1:w                              
        goto (8|M0)                          L2048                  L2440                
L2048:
        join (8|M0)                          L2440                                
L2064:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.6<1>:f     r2.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.6<0;1,0>:f                    {@2,$7}
(W)     mov (1|M0)               r3.2<1>:f     r72.0<0;1,0>:ud                  {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mad (1|M0)               r4.0<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r2.6<0;1,0>:f                   
(W)     mov (1|M0)               r4.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r4.1<1>:f     r3.2<0;1,0>:f     r4.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.4<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r72.0<0;1,0>:d    -r4.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    r4.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r5.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r5.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r5.1<1>:f     r5.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r5.2<1>:f     r3.2<0;0>:f       r5.1<0;0>:f       -r2.6<0>:f       {F@1}
(W)     mad (1|M0)               r6.0<1>:f     r5.5<0;0>:f       r5.1<0;0>:f       -r5.4<0>:f      
(W)     add (1|M0)               r7.0<1>:f     r5.2<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r8.0<1>:f     r4.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r9.1<0;1,0>:d     r2.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r10.0<1>:d    r9.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     add (1|M0)               r11.0<1>:d    r72.0<0;1,0>:d    -r10.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.1   r12.0<1>:ud   r11.0<0;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r60.2<1>:d    r9.0<0;0>:d       r5.0<0;0>:d       -r12.0<0>:d      {I@1}
L2440:
        join (8|M0)                          L19016                                
L2456:
(W)     mul (1|M0)               acc0.0<1>:ud  r60.2<0;1,0>:ud   r59.12<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r60.2<0;1,0>:ud   r59.6<0;1,0>:ud  {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r59.4<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r73.0<1>:ud   r64.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r74.0<1>:ud   acc0.0<1;0>:ud    r65.0<1;0>:ud     r6.0<0>:ud       {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r62.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r59.5<0;1,0>:ud  {I@1}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r75      r12     null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f0.1) goto (8|M0)                          L2704                  L2704                
L2672:
(W)     mov (1|M0)               r60.3<1>:d    -1:w                              
        goto (8|M0)                          L2704                  L3096                
L2704:
        join (8|M0)                          L3096                                
L2720:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.6<1>:f     r2.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.6<0;1,0>:f                    {@2,$9}
(W)     mov (1|M0)               r3.2<1>:f     r75.0<0;1,0>:ud                  {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mad (1|M0)               r4.0<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r2.6<0;1,0>:f                   
(W)     mov (1|M0)               r4.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r4.1<1>:f     r3.2<0;1,0>:f     r4.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.4<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r75.0<0;1,0>:d    -r4.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    r4.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r5.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r5.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r5.1<1>:f     r5.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r5.2<1>:f     r3.2<0;0>:f       r5.1<0;0>:f       -r2.6<0>:f       {F@1}
(W)     mad (1|M0)               r6.0<1>:f     r5.5<0;0>:f       r5.1<0;0>:f       -r5.4<0>:f      
(W)     add (1|M0)               r7.0<1>:f     r5.2<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r8.0<1>:f     r4.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r9.1<0;1,0>:d     r2.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r10.0<1>:d    r9.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     add (1|M0)               r11.0<1>:d    r75.0<0;1,0>:d    -r10.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.0   r12.0<1>:ud   r11.0<0;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r60.3<1>:d    r9.0<0;0>:d       r5.0<0;0>:d       -r12.0<0>:d      {I@1}
L3096:
        join (8|M0)                          L19016                                
L3112:
(W)     mul (1|M0)               acc0.0<1>:ud  r60.3<0;1,0>:ud   r59.12<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r60.3<0;1,0>:ud   r59.6<0;1,0>:ud  {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r59.4<0;1,0>:ud   0x4:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r76.0<1>:ud   r64.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r77.0<1>:ud   acc0.0<1;0>:ud    r65.0<1;0>:ud     r6.0<0>:ud       {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r62.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r59.5<0;1,0>:ud  {I@1}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r78      r12     null:0  0x0            0x02108580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f0.1) goto (8|M0)                          L3360                  L3360                
L3328:
(W)     mov (1|M0)               r60.4<1>:d    -1:w                              
        goto (8|M0)                          L3360                  L3752                
L3360:
        join (8|M0)                          L3752                                
L3376:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.6<1>:f     r2.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.6<0;1,0>:f                    {@2,$11}
(W)     mov (1|M0)               r3.2<1>:f     r78.0<0;1,0>:ud                  {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$11.dst}
(W)     mad (1|M0)               r4.0<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r2.6<0;1,0>:f                   
(W)     mov (1|M0)               r4.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r4.1<1>:f     r3.2<0;1,0>:f     r4.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.4<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r78.0<0;1,0>:d    -r4.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    r4.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r5.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r5.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r5.1<1>:f     r5.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r5.2<1>:f     r3.2<0;0>:f       r5.1<0;0>:f       -r2.6<0>:f       {F@1}
(W)     mad (1|M0)               r6.0<1>:f     r5.5<0;0>:f       r5.1<0;0>:f       -r5.4<0>:f      
(W)     add (1|M0)               r7.0<1>:f     r5.2<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r8.0<1>:f     r4.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r9.1<0;1,0>:d     r2.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r10.0<1>:d    r9.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     add (1|M0)               r11.0<1>:d    r78.0<0;1,0>:d    -r10.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.0   r12.0<1>:ud   r11.0<0;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r60.4<1>:d    r9.0<0;0>:d       r5.0<0;0>:d       -r12.0<0>:d      {I@1}
L3752:
        join (8|M0)                          L19016                                
L3768:
(W)     mul (1|M0)               acc0.0<1>:ud  r60.4<0;1,0>:ud   r59.12<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r60.4<0;1,0>:ud   r59.6<0;1,0>:ud  {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r59.4<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r79.0<1>:ud   r64.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r80.0<1>:ud   acc0.0<1;0>:ud    r65.0<1;0>:ud     r6.0<0>:ud       {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r62.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r59.5<0;1,0>:ud  {I@1}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r81      r12     null:0  0x0            0x02108580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f0.1) goto (8|M0)                          L4016                  L4016                
L3984:
(W)     mov (1|M0)               r60.5<1>:d    -1:w                              
        goto (8|M0)                          L4016                  L4408                
L4016:
        join (8|M0)                          L4408                                
L4032:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.6<1>:f     r2.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.6<0;1,0>:f                    {@2,$13}
(W)     mov (1|M0)               r3.2<1>:f     r81.0<0;1,0>:ud                  {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mad (1|M0)               r4.0<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r2.6<0;1,0>:f                   
(W)     mov (1|M0)               r4.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r4.1<1>:f     r3.2<0;1,0>:f     r4.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.4<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r81.0<0;1,0>:d    -r4.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    r4.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r5.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r5.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r5.1<1>:f     r5.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r5.2<1>:f     r3.2<0;0>:f       r5.1<0;0>:f       -r2.6<0>:f       {F@1}
(W)     mad (1|M0)               r6.0<1>:f     r5.5<0;0>:f       r5.1<0;0>:f       -r5.4<0>:f      
(W)     add (1|M0)               r7.0<1>:f     r5.2<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r8.0<1>:f     r4.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r9.1<0;1,0>:d     r2.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r10.0<1>:d    r9.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     add (1|M0)               r11.0<1>:d    r81.0<0;1,0>:d    -r10.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.1   r12.0<1>:ud   r11.0<0;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r60.5<1>:d    r9.0<0;0>:d       r5.0<0;0>:d       -r12.0<0>:d      {I@1}
L4408:
        join (8|M0)                          L19016                                
L4424:
(W)     mul (1|M0)               acc0.0<1>:ud  r60.5<0;1,0>:ud   r59.12<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r60.5<0;1,0>:ud   r59.6<0;1,0>:ud  {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r59.4<0;1,0>:ud   0x6:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r82.0<1>:ud   r64.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r83.0<1>:ud   acc0.0<1;0>:ud    r65.0<1;0>:ud     r6.0<0>:ud       {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r62.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r59.5<0;1,0>:ud  {I@1}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r84      r12     null:0  0x0            0x02108580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f0.1) goto (8|M0)                          L4672                  L4672                
L4640:
(W)     mov (1|M0)               r60.6<1>:d    -1:w                              
        goto (8|M0)                          L4672                  L5064                
L4672:
        join (8|M0)                          L5064                                
L4688:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.6<1>:f     r2.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.6<0;1,0>:f                    {@2,$15}
(W)     mov (1|M0)               r3.2<1>:f     r84.0<0;1,0>:ud                  {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     mad (1|M0)               r4.0<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r2.6<0;1,0>:f                   
(W)     mov (1|M0)               r4.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r4.1<1>:f     r3.2<0;1,0>:f     r4.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.4<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r84.0<0;1,0>:d    -r4.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    r4.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r5.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r5.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r5.1<1>:f     r5.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r5.2<1>:f     r3.2<0;0>:f       r5.1<0;0>:f       -r2.6<0>:f       {F@1}
(W)     mad (1|M0)               r6.0<1>:f     r5.5<0;0>:f       r5.1<0;0>:f       -r5.4<0>:f      
(W)     add (1|M0)               r7.0<1>:f     r5.2<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r8.0<1>:f     r4.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r9.1<0;1,0>:d     r2.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r10.0<1>:d    r9.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     add (1|M0)               r11.0<1>:d    r84.0<0;1,0>:d    -r10.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.0   r12.0<1>:ud   r11.0<0;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r60.6<1>:d    r9.0<0;0>:d       r5.0<0;0>:d       -r12.0<0>:d      {I@1}
L5064:
        join (8|M0)                          L19016                                
L5080:
(W)     mul (1|M0)               acc0.0<1>:ud  r60.6<0;1,0>:ud   r59.12<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r60.6<0;1,0>:ud   r59.6<0;1,0>:ud  {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r59.4<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r85.0<1>:ud   r64.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r86.0<1>:ud   acc0.0<1;0>:ud    r65.0<1;0>:ud     r6.0<0>:ud       {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r62.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r59.5<0;1,0>:ud  {I@1}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r87      r12     null:0  0x0            0x02108580           {A@1,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f0.1) goto (8|M0)                          L5328                  L5328                
L5296:
(W)     mov (1|M0)               r60.7<1>:d    -1:w                              
        goto (8|M0)                          L5328                  L5720                
L5328:
        join (8|M0)                          L5720                                
L5344:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.6<1>:f     r2.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.6<0;1,0>:f                    {@2,$1}
(W)     mov (1|M0)               r3.2<1>:f     r87.0<0;1,0>:ud                  {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mad (1|M0)               r4.0<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r2.6<0;1,0>:f                   
(W)     mov (1|M0)               r4.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r4.1<1>:f     r3.2<0;1,0>:f     r4.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.4<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r87.0<0;1,0>:d    -r4.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    r4.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r5.4<1>:f     r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r5.5<1>:f     r3.1<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r5.1<1>:f     r5.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r5.2<1>:f     r3.2<0;0>:f       r5.1<0;0>:f       -r2.6<0>:f       {F@1}
(W)     mad (1|M0)               r6.0<1>:f     r5.5<0;0>:f       r5.1<0;0>:f       -r5.4<0>:f      
(W)     add (1|M0)               r7.0<1>:f     r5.2<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r8.0<1>:f     r4.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r9.0<1>:ud    r8.0<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r9.1<0;1,0>:d     r2.8<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r10.0<1>:d    r9.1<0;1,0>:d     r2.4<0;1,0>:d   
(W)     add (1|M0)               r11.0<1>:d    r87.0<0;1,0>:d    -r10.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.1   r12.0<1>:ud   r11.0<0;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r60.7<1>:d    r9.0<0;0>:d       r5.0<0;0>:d       -r12.0<0>:d      {I@1}
L5720:
        join (8|M0)                          L19016                                
L5736:
(W)     mul (1|M0)               acc0.0<1>:ud  r60.7<0;1,0>:ud   r59.12<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r60.7<0;1,0>:ud   r59.6<0;1,0>:ud  {AccWrEn}
(W)     shr (1|M0)               r61.4<1>:ud   r2.2<0;1,0>:ud    5:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r61.4<0;1,0>:d    0:w               {I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r88.0<1>:ud   r64.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r89.0<1>:ud   acc0.0<1;0>:ud    r65.0<1;0>:ud     r6.0<0>:ud       {I@1}
(~f1.1) goto (8|M0)                          L6096                  L6096                
L5888:
        mov (8|M0)               r90.0<1>:ud   0x0:ud                             
        mov (8|M0)               r91.0<1>:ud   0x0:ud                             
        mov (8|M0)               r92.0<1>:ud   0x0:ud                             
        mov (8|M0)               r93.0<1>:ud   0x0:ud                             
        mov (8|M0)               r94.0<1>:ud   0x0:ud                             
        mov (8|M0)               r95.0<1>:ud   0x0:ud                             
        mov (8|M0)               r96.0<1>:ud   0x0:ud                             
        mov (8|M0)               r97.0<1>:ud   0x0:ud                             
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L6096                  L15792                
L6096:
        join (8|M0)                          L15792                                
L6112:
(W)     mul (1|M0)               acc0.0<1>:ud  r59.0<0;1,0>:ud   r2.6<0;1,0>:uw  
(W)     mach (1|M0)              r5.0<1>:ud    r59.0<0;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r2.6<1>:ud    r2.2<0;1,0>:ud    8:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r3.0<1>:d     r2.6<0;1,0>:d     136:w               {Compacted,I@2}
(W)     addc (1|M0)              r6.0<1>:ud    r4.0<0;1,0>:ud    r59.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     or (1|M0)                r2.6<1>:d     r59.2<0;1,0>:d    8:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r63.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r3.1<1>:ud    r7.0<0;1,0>:ud    r5.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r61.5<1>:d    r1.2<0;1,0>:d                   
        add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r3.1<0;1,0>:ud   {I@2}
        mul (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    r3.0<0;1,0>:uw  
        mach (8|M0)              r11.0<1>:ud   r8.0<1;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,Compacted}
(W)     mov (1|M0)               r61.6<1>:d    r1.3<0;1,0>:d                   
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:ud    r9.0<2;1,0>:uw   {I@5}
        mach (8|M0)              r12.0<1>:d    r3.0<0;1,0>:ud    r9.0<1;1,0>:d    {$0.src}
        addc (8|M0)              r4.0<1>:ud    r8.0<1;1,0>:ud    0x8:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r61.7<1>:d    15:w                              
        add (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud  r9.0<1;1,0>:ud  
        mul (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    r3.0<0;1,0>:uw   {I@3}
        mach (8|M0)              r7.0<1>:ud    r4.0<1;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:ud    r5.0<2;1,0>:uw   {I@4}
        mach (8|M0)              r13.0<1>:d    r3.0<0;1,0>:ud    r5.0<1;1,0>:d   
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r62.1<1>:d    0:w                              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r2.6<0;1,0>:ud    r2.3<0;1,0>:ud  
        mov (8|M0)               r106.0<1>:f   r10.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r107.0<1>:d   r11.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted}
        mov (8|M0)               r108.0<1>:f   r6.0<1;1,0>:f                    {Compacted,I@6}
        add (8|M0)               r109.0<1>:d   r7.0<1;1,0>:d     r13.0<1;1,0>:d   {Compacted,I@4}
// Loop over the k / 32 sub-blocks.
L6640:
        addc (8|M0)              r3.0<1>:ud    r67.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.0<2>:d     r67.0<1;1,0>:d                  
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r21.0<1>:ud   r70.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.1<2>:d     r68.0<1;1,0>:d                  
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r110.0<1>:ud  r67.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
        add (8|M0)               r22.1<2>:ud   r20.0<1;1,0>:ud   r68.0<1;1,0>:ud  {Compacted,I@5}
        add (8|M0)               r68.0<1>:ud   acc0.0<1;1,0>:ud  r68.0<1;1,0>:ud 
        addc (8|M0)              r111.0<1>:ud  r70.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.0<2>:d     r70.0<1;1,0>:d                   {F@1}
        add (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud   r71.0<1;1,0>:ud  {Compacted,I@6}
        mov (8|M0)               r22.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r6.1<2>:d     r71.0<1;1,0>:d                  
        add (8|M0)               r71.0<1>:ud   acc0.0<1;1,0>:ud  r71.0<1;1,0>:ud 
        addc (8|M0)              r3.0<1>:ud    r73.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r43      r4      null:0  0x0            0x04100580           {$3} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$3.src}
        addc (8|M0)              r5.0<1>:ud    r76.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r44      r6      null:0  0x0            0x04100580           {A@5,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r112.0<1>:ud  r73.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r8.0<2>:d     r73.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$5.src}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r74.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M0)               r8.1<2>:d     r74.0<1;1,0>:d                  
        add (8|M0)               r74.0<1>:ud   acc0.0<1;1,0>:ud  r74.0<1;1,0>:ud 
        addc (8|M0)              r113.0<1>:ud  r76.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r51      r22     null:0  0x0            0x04100580           {$7} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r10.0<2>:d    r76.0<1;1,0>:d                  
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$7.src}
        add (8|M0)               r22.1<2>:ud   r20.0<1;1,0>:ud   r77.0<1;1,0>:ud  {Compacted,I@7}
        mov (8|M0)               r10.1<2>:d    r77.0<1;1,0>:d                  
        add (8|M0)               r77.0<1>:ud   acc0.0<1;1,0>:ud  r77.0<1;1,0>:ud 
        addc (8|M0)              r3.0<1>:ud    r79.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r22.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r82.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r45      r8      null:0  0x0            0x04100580           {$9} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        addc (8|M0)              r114.0<1>:ud  r79.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r53      r6      null:0  0x0            0x04100580           {A@7,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r12.0<2>:d    r79.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$11.src}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r80.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M0)               r12.1<2>:d    r80.0<1;1,0>:d                  
        add (8|M0)               r80.0<1>:ud   acc0.0<1;1,0>:ud  r80.0<1;1,0>:ud 
        addc (8|M0)              r115.0<1>:ud  r82.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r46      r10     null:0  0x0            0x04100580           {$13} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r14.0<2>:d    r82.0<1;1,0>:d                  
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$13.src}
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r83.0<1;1,0>:ud  {Compacted,I@7}
        mov (8|M0)               r14.1<2>:d    r83.0<1;1,0>:d                  
        add (8|M0)               r83.0<1>:ud   acc0.0<1;1,0>:ud  r83.0<1;1,0>:ud 
        addc (8|M0)              r3.0<1>:ud    r85.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r88.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
(W)     shr (1|M0)               r2.7<1>:ud    r62.1<0;1,0>:ud   3:w              
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r116.0<1>:ud  r85.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r55      r6      null:0  0x0            0x04100580           {A@7,$15} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r16.0<2>:d    r85.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r86.0<1;1,0>:ud  {Compacted,I@6}
        mov (8|M0)               r16.1<2>:d    r86.0<1;1,0>:d                  
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        add (8|M0)               r86.0<1>:ud   acc0.0<1;1,0>:ud  r86.0<1;1,0>:ud 
(W)     mul (1|M0)               r3.0<1>:d     r2.7<0;1,0>:d     136:w               {Compacted,I@7}
        addc (8|M0)              r117.0<1>:ud  r88.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r56      r10     null:0  0x0            0x04100580           {$1} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r18.0<2>:d    r88.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$1.src}
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r89.0<1;1,0>:ud  {Compacted,I@7}
        mov (8|M0)               r18.1<2>:d    r89.0<1;1,0>:d                  
        add (8|M0)               r89.0<1>:ud   acc0.0<1;1,0>:ud  r89.0<1;1,0>:ud 
(W)     addc (1|M0)              r118.0<1>:ud  r61.5<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@6}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r118.0<0;1,0>:ud  r106.0<1;1,0>:ud {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r62.2<1>:ud   r4.0<0;1,0>:ud    r61.6<0;1,0>:ud  {I@2}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r57      r6      null:0  0x0            0x04100580           {$2} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r58      r10     null:0  0x0            0x04100580           {$4} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r6.0<1>:ud    acc0.0<1;0>:ud    r62.2<0;0>:ud     r107.0<1>:ud     {I@1}
        addc (8|M0)              r10.0<1>:ud   r5.0<1;1,0>:ud    0x2:ud              {AccWrEn,Compacted,$4.src}
(W)     and (1|M0)               r2.6<1>:d     r62.1<0;1,0>:d    7:w              
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r5.0<1;1,0>:ud    0x4:ud              {AccWrEn,Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r48      r14     null:0  0x0            0x04100580           {$6} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r50      r18     null:0  0x0            0x04100580           {$8} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r8.0<2>:d     r5.0<1;1,0>:d                   
(W)     shl (1|M0)               r62.5<1>:d    r2.6<0;1,0>:d     4:w               {I@4}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$6.src}
        mov (8|M0)               r8.1<2>:d     r6.0<1;1,0>:d                   
        addc (8|M0)              r18.0<1>:ud   r5.0<1;1,0>:ud    0x8:ud              {AccWrEn,Compacted,$8.src}
// Load the weight block's f16 d or high scale bits, 16 bits per lane (the lane's row).
        send.ugm (8|M0)          r7       r8      null:0  0x0            0x04100B80           {A@2,$10} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud  r6.0<1;1,0>:ud  
        sync.nop                             null                             {Compacted,$10.src}
        addc (8|M0)              r8.0<1>:ud    r18.0<1;1,0>:ud   r62.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r26.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r54      r22     null:0  0x0            0x04100580           {$12} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r20.1<2>:ud   r9.0<1;1,0>:ud    r19.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r20.0<2>:d    r8.0<1;1,0>:d                   
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r47      r12     null:0  0x0            0x04100580           {$14} // wr:2+0, rd:1; load.ugm.d32.a64
// Load the lane's 16 bytes of nibbles of the sub-block.
        send.ugm (8|M0)          r22      r20     null:0  0x0            0x04403580           {A@1,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r12.1<2>:ud   r3.0<1;1,0>:ud    r6.0<1;1,0>:ud   {Compacted,$14.src}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
(W)     mov (1|M0)               r119.0<1>:f   -7.083247e+13:f                              
(W)     mov (1|M0)               r119.2<1>:hf  -83.0:hf                             
(W)     mov (1|M0)               r119.3<1>:hf  -65.0:hf                             
(W)     mov (1|M0)               r119.4<1>:hf  -49.0:hf                             
(W)     mov (1|M0)               r119.5<1>:hf  -35.0:hf                             
(W)     mov (1|M0)               r119.3<1>:f   -527576.0:f                              
(W)     mov (1|M0)               r119.8<1>:hf  1.0:hf                             
(W)     mov (1|M0)               r119.9<1>:hf  13.0:hf                             
(W)     mov (1|M0)               r119.10<1>:hf  25.0:hf                            
(W)     mov (1|M0)               r119.11<1>:hf  38.0:hf                            
(W)     mov (1|M0)               r119.6<1>:f   0x545052A0:f                              
(W)     mov (1|M0)               r119.14<1>:hf  89.0:hf                            
(W)     mov (1|M0)               r119.15<1>:hf  113.0:hf                            
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r49      r16     null:0  0x0            0x04100580           {$3} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r16.1<2>:ud   r14.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted,$3.src}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
// Load the weight block's f16 d or high scale bits, 16 bits per lane (the lane's row).
        send.ugm (8|M0)          r4       r12     null:0  0x0            0x04100B80           {A@2,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r52      r26     null:0  0x0            0x04100580           {$7} // wr:2+0, rd:1; load.ugm.d32.a64
// Load the block's low scale bits, one dword per lane.
        send.ugm (8|M0)          r15      r16     null:0  0x0            0x04100580           {A@1,$9} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     shl (1|M0)               r62.4<1>:d    r2.6<0;1,0>:d     1:w              
(W)     shl (1|M0)               r62.3<1>:d    r2.6<0;1,0>:d     2:w              
        and (8|M0)               r3.0<1>:d     r22.0<1;1,0>:d    15:w               {Compacted,$0.dst}
        shr (8|M0)               r8.0<1>:ud    r22.0<1;1,0>:ud   8:w              
        mul (8|M0)               r5.0<1>:uw    r3.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     15:w               {Compacted,I@2}
        add (8|M0)               a0.0<1>:uw    r5.0<1;1,0>:uw    0xEE0:uw              {A@1}
        mul (8|M0)               r9.0<1>:uw    r8.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        shr (8|M0)               r3.0<1>:ud    r22.0<1;1,0>:ud   16:w              
        shr (8|M0)               r12.0<1>:ud   r22.0<1;1,0>:ud   24:w               {$5.src}
        mov (8|M0)               r6.0<1>:w     r[a0.0]<1,0>:w                   {A@1}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted,I@5}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted,I@5}
        mul (8|M0)               r5.0<1>:uw    r3.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        mov (8|M0)               r10.0<1>:w    r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r5.0<1;1,0>:uw    0xEE0:uw              {A@1}
        mul (8|M0)               r9.0<1>:uw    r12.0<2;1,0>:uw   0x2:uw              {Compacted}
        shr (8|M0)               r3.0<1>:ud    r22.0<1;1,0>:ud   4:w              
        mov (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:uw                  {I@5}
        mov (8|M0)               r8.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted,I@5}
        shl (8|M0)               r11.0<1>:d    acc0.0<1;1,0>:d   16:w              
        mul (8|M0)               r5.0<1>:uw    r3.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        sync.nop                             null                             {Compacted,$7.src}
        or (8|M0)                r26.0<1>:d    r11.0<1;1,0>:d    r6.0<1;1,0>:uw   {I@2}
        mov (8|M0)               r6.0<1>:w     r[a0.0]<1,0>:w                  
        shr (8|M0)               r12.0<1>:ud   r22.0<1;1,0>:ud   12:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r5.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted,I@3}
        shr (8|M0)               r3.0<1>:ud    r22.0<1;1,0>:ud   20:w              
        mul (8|M0)               r9.0<1>:uw    r12.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        mov (8|M0)               r11.0<1>:w    r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r6.0<1;1,0>:uw                  
        mul (8|M0)               r5.0<1>:uw    r3.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        mov (8|M0)               r6.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r5.0<1;1,0>:uw    0xEE0:uw              {A@1}
        shr (8|M0)               r12.0<1>:ud   r22.0<1;1,0>:ud   28:w              
        shl (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   16:w              
        mul (8|M0)               r9.0<1>:uw    r12.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        or (8|M0)                r27.0<1>:d    r10.0<1;1,0>:d    r8.0<1;1,0>:uw   {I@2}
        mov (8|M0)               r10.0<1>:w    r[a0.0]<1,0>:w                  
        mov (8|M0)               acc0.0<1>:d   r6.0<1;1,0>:uw                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r3.0<1>:d     r23.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   16:w              
        shr (8|M0)               r12.0<1>:ud   r23.0<1;1,0>:ud   8:w              
        or (8|M0)                r34.0<1>:d    r8.0<1;1,0>:d     r11.0<1;1,0>:uw  {I@2}
        mov (8|M0)               r6.0<1>:w     r[a0.0]<1,0>:w                  
        mul (8|M0)               r11.0<1>:uw   r3.0<2;1,0>:uw    0x2:uw              {Compacted}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r11.0<1;1,0>:uw   0xEE0:uw              {A@1}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r6.0<1;1,0>:uw                  
        mul (8|M0)               r9.0<1>:uw    r12.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        mov (8|M0)               r5.0<1>:w     r[a0.0]<1,0>:w                  
        shr (8|M0)               r3.0<1>:ud    r23.0<1;1,0>:ud   16:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   16:w              
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted,I@4}
        or (8|M0)                r35.0<1>:d    r8.0<1;1,0>:d     r10.0<1;1,0>:uw  {I@2}
        mov (8|M0)               r6.0<1>:w     r[a0.0]<1,0>:w                  
        mul (8|M0)               r10.0<1>:uw   r3.0<2;1,0>:uw    0x2:uw              {Compacted,I@3}
        shr (8|M0)               r12.0<1>:ud   r23.0<1;1,0>:ud   24:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r10.0<1;1,0>:uw   0xEE0:uw              {A@1}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted,I@3}
        mov (8|M0)               acc0.0<1>:d   r6.0<1;1,0>:uw                  
        mul (8|M0)               r9.0<1>:uw    r12.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        mov (8|M0)               r11.0<1>:w    r[a0.0]<1,0>:w                  
        shr (8|M0)               r3.0<1>:ud    r23.0<1;1,0>:ud   4:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   16:w              
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted,I@4}
        or (8|M0)                r28.0<1>:d    r8.0<1;1,0>:d     r5.0<1;1,0>:uw   {I@2}
        mov (8|M0)               r5.0<1>:w     r[a0.0]<1,0>:w                  
        mul (8|M0)               r8.0<1>:uw    r3.0<2;1,0>:uw    0x2:uw              {Compacted,I@3}
        shr (8|M0)               r12.0<1>:ud   r23.0<1;1,0>:ud   12:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r8.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted,I@3}
        shr (8|M0)               r3.0<1>:ud    r23.0<1;1,0>:ud   20:w              
        mul (8|M0)               r9.0<1>:uw    r12.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        mov (8|M0)               r10.0<1>:w    r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r5.0<1;1,0>:uw                  
        mul (8|M0)               r8.0<1>:uw    r3.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        mov (8|M0)               r5.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r8.0<1;1,0>:uw    0xEE0:uw              {A@1}
        shr (8|M0)               r12.0<1>:ud   r23.0<1;1,0>:ud   28:w              
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        mul (8|M0)               r9.0<1>:uw    r12.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        or (8|M0)                r29.0<1>:d    r6.0<1;1,0>:d     r11.0<1;1,0>:uw  {I@2}
        mov (8|M0)               r11.0<1>:w    r[a0.0]<1,0>:w                  
        mov (8|M0)               acc0.0<1>:d   r5.0<1;1,0>:uw                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r3.0<1>:d     r24.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        shr (8|M0)               r12.0<1>:ud   r24.0<1;1,0>:ud   8:w              
        or (8|M0)                r36.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:uw  {I@2}
        mov (8|M0)               r5.0<1>:w     r[a0.0]<1,0>:w                  
        mul (8|M0)               r10.0<1>:uw   r3.0<2;1,0>:uw    0x2:uw              {Compacted}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r10.0<1;1,0>:uw   0xEE0:uw              {A@1}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r24.0<1;1,0>:ud   16:w              
        mul (8|M0)               r9.0<1>:uw    r12.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        mov (8|M0)               r8.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r5.0<1;1,0>:uw                  
        mul (8|M0)               r10.0<1>:uw   r3.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        mov (8|M0)               r5.0<1>:w     r[a0.0]<1,0>:w                  
        shr (8|M0)               r12.0<1>:ud   r24.0<1;1,0>:ud   24:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r10.0<1;1,0>:uw   0xEE0:uw              {A@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted,I@4}
        or (8|M0)                r37.0<1>:d    r6.0<1;1,0>:d     r11.0<1;1,0>:uw  {I@2}
        mov (8|M0)               r11.0<1>:w    r[a0.0]<1,0>:w                  
        mul (8|M0)               r9.0<1>:uw    r12.0<2;1,0>:uw   0x2:uw              {Compacted,I@3}
        shr (8|M0)               r3.0<1>:ud    r24.0<1;1,0>:ud   4:w              
        mov (8|M0)               acc0.0<1>:d   r5.0<1;1,0>:uw                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted,I@4}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        shr (8|M0)               r12.0<1>:ud   r24.0<1;1,0>:ud   12:w              
        or (8|M0)                r30.0<1>:d    r6.0<1;1,0>:d     r8.0<1;1,0>:uw   {I@2}
        mov (8|M0)               r5.0<1>:w     r[a0.0]<1,0>:w                  
        mul (8|M0)               r8.0<1>:uw    r3.0<2;1,0>:uw    0x2:uw              {Compacted}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r8.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r24.0<1;1,0>:ud   20:w              
        mul (8|M0)               r9.0<1>:uw    r12.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        mov (8|M0)               r10.0<1>:w    r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r5.0<1;1,0>:uw                  
        mul (8|M0)               r8.0<1>:uw    r3.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        mov (8|M0)               r5.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r8.0<1;1,0>:uw    0xEE0:uw              {A@1}
        shr (8|M0)               r12.0<1>:ud   r24.0<1;1,0>:ud   28:w              
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        mul (8|M0)               r9.0<1>:uw    r12.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        or (8|M0)                r31.0<1>:d    r6.0<1;1,0>:d     r11.0<1;1,0>:uw  {I@2}
        mov (8|M0)               r11.0<1>:w    r[a0.0]<1,0>:w                  
        mov (8|M0)               acc0.0<1>:d   r5.0<1;1,0>:uw                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r3.0<1>:d     r25.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        shr (8|M0)               r12.0<1>:ud   r25.0<1;1,0>:ud   8:w              
        or (8|M0)                r38.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:uw  {I@2}
        mov (8|M0)               r5.0<1>:w     r[a0.0]<1,0>:w                  
        mul (8|M0)               r10.0<1>:uw   r3.0<2;1,0>:uw    0x2:uw              {Compacted}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r10.0<1;1,0>:uw   0xEE0:uw              {A@1}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r25.0<1;1,0>:ud   16:w              
        mul (8|M0)               r9.0<1>:uw    r12.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        mov (8|M0)               r8.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r5.0<1;1,0>:uw                  
        mul (8|M0)               r10.0<1>:uw   r3.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        mov (8|M0)               r5.0<1>:w     r[a0.0]<1,0>:w                  
        shr (8|M0)               r12.0<1>:ud   r25.0<1;1,0>:ud   24:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r10.0<1;1,0>:uw   0xEE0:uw              {A@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted,I@4}
        or (8|M0)                r39.0<1>:d    r6.0<1;1,0>:d     r11.0<1;1,0>:uw  {I@2}
        mov (8|M0)               r11.0<1>:w    r[a0.0]<1,0>:w                  
        mul (8|M0)               r9.0<1>:uw    r12.0<2;1,0>:uw   0x2:uw              {Compacted,I@3}
        shr (8|M0)               r3.0<1>:ud    r25.0<1;1,0>:ud   4:w              
        mov (8|M0)               acc0.0<1>:d   r5.0<1;1,0>:uw                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted,I@4}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        shr (8|M0)               r12.0<1>:ud   r25.0<1;1,0>:ud   12:w              
        or (8|M0)                r32.0<1>:d    r6.0<1;1,0>:d     r8.0<1;1,0>:uw   {I@2}
        mov (8|M0)               r5.0<1>:w     r[a0.0]<1,0>:w                  
        mul (8|M0)               r8.0<1>:uw    r3.0<2;1,0>:uw    0x2:uw              {Compacted}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r8.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r25.0<1;1,0>:ud   20:w              
        mul (8|M0)               r9.0<1>:uw    r12.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        mov (8|M0)               r10.0<1>:w    r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r5.0<1;1,0>:uw                  
        mul (8|M0)               r8.0<1>:uw    r3.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        mov (8|M0)               r5.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r8.0<1;1,0>:uw    0xEE0:uw              {A@1}
        shr (8|M0)               r12.0<1>:ud   r25.0<1;1,0>:ud   28:w              
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        mul (8|M0)               r9.0<1>:uw    r12.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        or (8|M0)                r33.0<1>:d    r6.0<1;1,0>:d     r11.0<1;1,0>:uw  {I@2}
        mov (8|M0)               r11.0<1>:w    r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        sync.nop                             null                             {Compacted,I@4}
        sync.allwr                           ($3,$5,$6,$8,$9,$14)                
// Matrix engine: first column tile, values 0-15.
        dpas.8x8 (8|M0)          r16:f         null:f            r26:hf            r43.0:hf         {$13}
        mov (8|M0)               acc0.0<1>:d   r5.0<1;1,0>:uw                  
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   r62.3<0;1,0>:d  
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        mov (8|M0)               r5.0<1>:w     r[a0.0]<1,0>:w                  
        or (8|M0)                r40.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:uw  {I@2}
        mov (8|M0)               acc0.0<1>:d   r5.0<1;1,0>:uw                   {I@2}
        mov (8|M0)               r10.0<1>:d    r4.0<2;1,0>:uw                  
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   r62.4<0;1,0>:d   {I@2}
        or (8|M0)                r41.0<1>:d    r6.0<1;1,0>:d     r11.0<1;1,0>:uw  {I@2}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,I@2}
        sync.allwr                           ($1,$2,$4,$7,$11,$12,$13)                
// Matrix engine: first column tile, values 16-31, accumulated.
        dpas.8x8 (8|M0)          r16:f         r16:f             r34:hf            r51.0:hf         {$15}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@1}
        mov (8|M0)               r9.0<1>:uw    r7.0<2;1,0>:uw                   {$10.dst}
        bfn.0xF8 (8|M0)          r10.0<1>:ud   acc2.0<1;0>:ud    r61.7<0;0>:ud     r10.0<1>:ud      {I@2} // s0&s1|s2
        mov (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:hf                   {I@2}
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    -32:w               {Compacted,I@1}
        mov (8|M0)               r8.0<1>:f     r10.0<1;1,0>:d                   {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,F@1}
        mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted,$15.dst}
        mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
(~f0.0) goto (8|M0)                          L15624                  L15624                
L11864:
        addc (8|M0)              r3.0<1>:ud    r118.0<0;1,0>:ud  r108.0<1;1,0>:ud {AccWrEn,Compacted,A@1}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r62.2<0;0>:ud     r109.0<1>:ud    
        addc (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    0x2:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r3.0<1;1,0>:ud    0x4:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@5}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r3.0<1;1,0>:ud    0x8:ud              {AccWrEn,Compacted}
// Load the weight block's f16 d or high scale bits, 16 bits per lane (the lane's row).
        send.ugm (8|M0)          r5       r6      null:0  0x0            0x04100B80           {A@3,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud  r4.0<1;1,0>:ud  
        sync.nop                             null                             {Compacted,$3.src}
        addc (8|M0)              r6.0<1>:ud    r18.0<1;1,0>:ud   r62.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r20.1<2>:ud   r7.0<1;1,0>:ud    r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r20.0<2>:d    r6.0<1;1,0>:d                   
// Load the weight block's f16 d or high scale bits, 16 bits per lane (the lane's row).
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04100B80           {A@3,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load the lane's 16 bytes of nibbles of the sub-block.
        send.ugm (8|M0)          r22      r20     null:0  0x0            0x04403580           {A@1,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r16.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r16.0<2>:d    r13.0<1;1,0>:d                  
// Load the block's low scale bits, one dword per lane.
        send.ugm (8|M0)          r15      r16     null:0  0x0            0x04100580           {A@1,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        and (8|M0)               r8.0<1>:d     r22.0<1;1,0>:d    15:w               {Compacted,$7.dst}
        shr (8|M0)               r3.0<1>:ud    r22.0<1;1,0>:ud   8:w              
        mul (8|M0)               r9.0<1>:uw    r8.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     15:w               {Compacted,I@2}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        mul (8|M0)               r4.0<1>:uw    r3.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r22.0<1;1,0>:ud   16:w              
        shr (8|M0)               r11.0<1>:ud   r22.0<1;1,0>:ud   24:w               {$5.src}
        mov (8|M0)               r10.0<1>:w    r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     15:w               {Compacted,I@5}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted,I@5}
        mul (8|M0)               r9.0<1>:uw    r8.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        mov (8|M0)               r7.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        mul (8|M0)               r4.0<1>:uw    r11.0<2;1,0>:uw   0x2:uw              {Compacted}
        shr (8|M0)               r8.0<1>:ud    r22.0<1;1,0>:ud   4:w              
        mov (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:uw                   {I@5}
        mov (8|M0)               r3.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     15:w               {Compacted,I@5}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        mul (8|M0)               r9.0<1>:uw    r8.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        or (8|M0)                r26.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:uw  {I@2}
        mov (8|M0)               r6.0<1>:w     r[a0.0]<1,0>:w                  
        shr (8|M0)               r11.0<1>:ud   r22.0<1;1,0>:ud   12:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        mov (8|M0)               acc0.0<1>:d   r6.0<1;1,0>:uw                   {I@4}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted,I@4}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   16:w              
        mov (8|M0)               r10.0<1>:w    r[a0.0]<1,0>:w                  
        mul (8|M0)               r4.0<1>:uw    r11.0<2;1,0>:uw   0x2:uw              {Compacted,I@3}
        or (8|M0)                r27.0<1>:d    r7.0<1;1,0>:d     r3.0<1;1,0>:uw   {I@3}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        shr (8|M0)               r7.0<1>:ud    r22.0<1;1,0>:ud   20:w              
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted,I@2}
        shr (8|M0)               r11.0<1>:ud   r22.0<1;1,0>:ud   28:w              
        mul (8|M0)               r8.0<1>:uw    r7.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        mov (8|M0)               r3.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r8.0<1;1,0>:uw    0xEE0:uw              {A@1}
        mul (8|M0)               r4.0<1>:uw    r11.0<2;1,0>:uw   0x2:uw              {Compacted}
        mov (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:uw                   {I@4}
        and (8|M0)               r7.0<1>:d     r23.0<1;1,0>:d    15:w               {Compacted}
        mov (8|M0)               r9.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xEE0:uw              {A@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        shr (8|M0)               r11.0<1>:ud   r23.0<1;1,0>:ud   8:w              
        or (8|M0)                r34.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:uw  {I@2}
        mov (8|M0)               r3.0<1>:w     r[a0.0]<1,0>:w                  
        mul (8|M0)               r10.0<1>:uw   r7.0<2;1,0>:uw    0x2:uw              {Compacted}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r10.0<1;1,0>:uw   0xEE0:uw              {A@1}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:uw                  
        mul (8|M0)               r4.0<1>:uw    r11.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        mov (8|M0)               r8.0<1>:w     r[a0.0]<1,0>:w                  
        shr (8|M0)               r7.0<1>:ud    r23.0<1;1,0>:ud   16:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xEE0:uw              {A@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted,I@4}
        or (8|M0)                r35.0<1>:d    r6.0<1;1,0>:d     r9.0<1;1,0>:uw   {I@2}
        mov (8|M0)               r3.0<1>:w     r[a0.0]<1,0>:w                  
        mul (8|M0)               r9.0<1>:uw    r7.0<2;1,0>:uw    0x2:uw              {Compacted,I@3}
        shr (8|M0)               r11.0<1>:ud   r23.0<1;1,0>:ud   24:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted,I@3}
        mov (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:uw                  
        mul (8|M0)               r4.0<1>:uw    r11.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        mov (8|M0)               r10.0<1>:w    r[a0.0]<1,0>:w                  
        shr (8|M0)               r7.0<1>:ud    r23.0<1;1,0>:ud   4:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xEE0:uw              {A@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted,I@4}
        or (8|M0)                r28.0<1>:d    r6.0<1;1,0>:d     r8.0<1;1,0>:uw   {I@2}
        mov (8|M0)               r3.0<1>:w     r[a0.0]<1,0>:w                  
        mul (8|M0)               r8.0<1>:uw    r7.0<2;1,0>:uw    0x2:uw              {Compacted,I@3}
        shr (8|M0)               r11.0<1>:ud   r23.0<1;1,0>:ud   12:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r8.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted,I@3}
        shr (8|M0)               r7.0<1>:ud    r23.0<1;1,0>:ud   20:w              
        mul (8|M0)               r4.0<1>:uw    r11.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        mov (8|M0)               r9.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:uw                  
        mul (8|M0)               r8.0<1>:uw    r7.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        mov (8|M0)               r3.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r8.0<1;1,0>:uw    0xEE0:uw              {A@1}
        shr (8|M0)               r11.0<1>:ud   r23.0<1;1,0>:ud   28:w              
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        mul (8|M0)               r4.0<1>:uw    r11.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        or (8|M0)                r29.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:uw  {I@2}
        mov (8|M0)               r10.0<1>:w    r[a0.0]<1,0>:w                  
        mov (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:uw                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r7.0<1>:d     r24.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        shr (8|M0)               r11.0<1>:ud   r24.0<1;1,0>:ud   8:w              
        or (8|M0)                r36.0<1>:d    r6.0<1;1,0>:d     r9.0<1;1,0>:uw   {I@2}
        mov (8|M0)               r3.0<1>:w     r[a0.0]<1,0>:w                  
        mul (8|M0)               r9.0<1>:uw    r7.0<2;1,0>:uw    0x2:uw              {Compacted}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r7.0<1>:ud    r24.0<1;1,0>:ud   16:w              
        mul (8|M0)               r4.0<1>:uw    r11.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        mov (8|M0)               r8.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:uw                  
        mul (8|M0)               r9.0<1>:uw    r7.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        mov (8|M0)               r3.0<1>:w     r[a0.0]<1,0>:w                  
        shr (8|M0)               r11.0<1>:ud   r24.0<1;1,0>:ud   24:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted,I@4}
        or (8|M0)                r37.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:uw  {I@2}
        mov (8|M0)               r10.0<1>:w    r[a0.0]<1,0>:w                  
        mul (8|M0)               r4.0<1>:uw    r11.0<2;1,0>:uw   0x2:uw              {Compacted,I@3}
        shr (8|M0)               r7.0<1>:ud    r24.0<1;1,0>:ud   4:w              
        mov (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:uw                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted,I@4}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        shr (8|M0)               r11.0<1>:ud   r24.0<1;1,0>:ud   12:w              
        or (8|M0)                r30.0<1>:d    r6.0<1;1,0>:d     r8.0<1;1,0>:uw   {I@2}
        mov (8|M0)               r3.0<1>:w     r[a0.0]<1,0>:w                  
        mul (8|M0)               r8.0<1>:uw    r7.0<2;1,0>:uw    0x2:uw              {Compacted}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r8.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r7.0<1>:ud    r24.0<1;1,0>:ud   20:w              
        mul (8|M0)               r4.0<1>:uw    r11.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        mov (8|M0)               r9.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:uw                  
        mul (8|M0)               r8.0<1>:uw    r7.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        mov (8|M0)               r3.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r8.0<1;1,0>:uw    0xEE0:uw              {A@1}
        shr (8|M0)               r11.0<1>:ud   r24.0<1;1,0>:ud   28:w              
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        mul (8|M0)               r4.0<1>:uw    r11.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        or (8|M0)                r31.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:uw  {I@2}
        mov (8|M0)               r10.0<1>:w    r[a0.0]<1,0>:w                  
        mov (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:uw                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r7.0<1>:d     r25.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        shr (8|M0)               r11.0<1>:ud   r25.0<1;1,0>:ud   8:w              
        or (8|M0)                r38.0<1>:d    r6.0<1;1,0>:d     r9.0<1;1,0>:uw   {I@2}
        mov (8|M0)               r3.0<1>:w     r[a0.0]<1,0>:w                  
        mul (8|M0)               r9.0<1>:uw    r7.0<2;1,0>:uw    0x2:uw              {Compacted}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r7.0<1>:ud    r25.0<1;1,0>:ud   16:w              
        mul (8|M0)               r4.0<1>:uw    r11.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        mov (8|M0)               r8.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:uw                  
        mul (8|M0)               r9.0<1>:uw    r7.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        mov (8|M0)               r3.0<1>:w     r[a0.0]<1,0>:w                  
        shr (8|M0)               r11.0<1>:ud   r25.0<1;1,0>:ud   24:w              
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r9.0<1;1,0>:uw    0xEE0:uw              {A@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted,I@4}
        or (8|M0)                r39.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:uw  {I@2}
        mov (8|M0)               r10.0<1>:w    r[a0.0]<1,0>:w                  
        mul (8|M0)               r4.0<1>:uw    r11.0<2;1,0>:uw   0x2:uw              {Compacted,I@3}
        shr (8|M0)               r7.0<1>:ud    r25.0<1;1,0>:ud   4:w              
        mov (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:uw                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted,I@4}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        shr (8|M0)               r11.0<1>:ud   r25.0<1;1,0>:ud   12:w              
        or (8|M0)                r32.0<1>:d    r6.0<1;1,0>:d     r8.0<1;1,0>:uw   {I@2}
        mov (8|M0)               r3.0<1>:w     r[a0.0]<1,0>:w                  
        mul (8|M0)               r8.0<1>:uw    r7.0<2;1,0>:uw    0x2:uw              {Compacted}
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r8.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r7.0<1>:ud    r25.0<1;1,0>:ud   20:w              
        mul (8|M0)               r4.0<1>:uw    r11.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        mov (8|M0)               r9.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xEE0:uw              {A@1}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted}
        mov (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:uw                  
        mul (8|M0)               r8.0<1>:uw    r7.0<2;1,0>:uw    0x2:uw              {Compacted,I@2}
        mov (8|M0)               r3.0<1>:w     r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r8.0<1;1,0>:uw    0xEE0:uw              {A@1}
        shr (8|M0)               r11.0<1>:ud   r25.0<1;1,0>:ud   28:w              
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        mul (8|M0)               r4.0<1>:uw    r11.0<2;1,0>:uw   0x2:uw              {Compacted,I@2}
        or (8|M0)                r33.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:uw  {I@2}
        mov (8|M0)               r10.0<1>:w    r[a0.0]<1,0>:w                  
(W)     mov (8|M0)               a0.0<1>:uw    0x0:uw                              {A@1}
        add (8|M0)               a0.0<1>:uw    r4.0<1;1,0>:uw    0xEE0:uw              {A@1}
        sync.nop                             null                             {Compacted,I@4}
        sync.nop                             null                             {Compacted,$9.src}
// Matrix engine: second column tile, values 0-15.
        dpas.8x8 (8|M0)          r16:f         null:f            r26:hf            r43.0:hf         {$11}
        mov (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:uw                  
        shr (8|M0)               acc2.0<1>:ud  r15.0<1;1,0>:ud   r62.3<0;1,0>:d   {$9.dst}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        mov (8|M0)               r3.0<1>:w     r[a0.0]<1,0>:w                  
        or (8|M0)                r40.0<1>:d    r6.0<1;1,0>:d     r9.0<1;1,0>:uw   {I@2}
        mov (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:uw                   {I@2}
        mov (8|M0)               r9.0<1>:d     r12.0<2;1,0>:uw                  {$5.dst}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   16:w              
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    r62.4<0;1,0>:d   {I@2}
        or (8|M0)                r41.0<1>:d    r6.0<1;1,0>:d     r10.0<1;1,0>:uw  {I@2}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     4:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,I@2}
// Matrix engine: second column tile, values 16-31, accumulated.
        dpas.8x8 (8|M0)          r16:f         r16:f             r34:hf            r51.0:hf         {$11}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     48:w               {Compacted,I@1}
        mov (8|M0)               r8.0<1>:uw    r5.0<2;1,0>:uw                   {$3.dst}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc2.0<1;0>:ud    r61.7<0;0>:ud     r9.0<1>:ud       {I@2} // s0&s1|s2
        mov (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:hf                   {I@2}
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     -32:w               {Compacted,I@1}
        mov (8|M0)               r4.0<1>:f     r9.0<1;1,0>:d                    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted,$11.dst}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               r96.0<1>:f    r96.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r97.0<1>:f    r97.0<1;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
L15624:
        join (8|M0)                          L15792                                
L15640:
(W)     add (1|M0)               r62.1<1>:d    r62.1<0;1,0>:d    1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r62.1<0;1,0>:ud   r61.4<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L15792                  L15792                
L15680:
        mov (8|M0)               r88.0<1>:f    r117.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r85.0<1>:f    r116.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r82.0<1>:f    r115.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r79.0<1>:f    r114.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r76.0<1>:d    r113.0<1;1,0>:d                 
        mov (8|M0)               r73.0<1>:d    r112.0<1;1,0>:d                 
        mov (8|M0)               r70.0<1>:d    r111.0<1;1,0>:d                 
        mov (8|M0)               r67.0<1>:d    r110.0<1;1,0>:d                 
// Next sub-block.
(W)     jmpi                                 L6640                                
L15792:
        join (8|M0)                          L19016                                
L15808:
        mov (8|M0)               r120.0<1>:d   r61.0<1;1,0>:uw                 
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r60.0<0;1,0>:d    r59.1<0;1,0>:d  
        add (8|M0)               r121.0<1>:d   r59.2<0;1,0>:d    r120.0<1;1,0>:d  {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r60.0<0;1,0>:d    r59.1<0;1,0>:d  
(~f1.1) cmp (8|M0)    (ge)f1.1   null<1>:ud    r121.0<1;1,0>:ud  r2.3<0;1,0>:ud   {I@2}
(f1.1)  goto (8|M0)                          L17376                  L17376                
L15896:
        shl (8|M0)               r3.0<1>:d     r121.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r121.0<1;1,0>:ud  30:w              
        addc (8|M0)              r122.0<1>:ud  r3.0<1;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,Compacted,A@2}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r59.3<0;1,0>:ud   0x1:uw             
        add3 (8|M0)              r123.0<1>:ud  acc0.0<1;0>:ud    r4.0<1;0>:ud      r2.1<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r66.0<0;1,0>:uw  {$2.dst}
(W)     mach (1|M0)              r6.0<1>:ud    r2.3<0;1,0>:ud    r66.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r5.0<0;1,0>:ud    30:w              
        addc (8|M0)              r9.0<1>:ud    r122.0<1;1,0>:ud  r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r7.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r123.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r9.0<1;1,0>:d                   
// Store the 16 sums at y[id * n + row] for the live tokens.
        send.ugm (8|M0)          null     r12     r98:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L17376                  L17376                
L16128:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r69.0<0;1,0>:uw  {$4.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r69.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r59.3<0;1,0>:d    2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r122.0<1;1,0>:ud  r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r123.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r99:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L17376                  L17376                
L16304:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r72.0<0;1,0>:uw  {$6.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r72.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r59.3<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r122.0<1;1,0>:ud  r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r123.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r100:1  0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L17376                  L17376                
L16488:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r75.0<0;1,0>:uw  {$8.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r75.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r59.3<0;1,0>:d    4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r122.0<1;1,0>:ud  r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r123.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r101:1  0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L17376                  L17376                
L16672:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r78.0<0;1,0>:uw  {$10.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r78.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r59.3<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r122.0<1;1,0>:ud  r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r123.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r102:1  0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L17376                  L17376                
L16856:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r81.0<0;1,0>:uw  {$12.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r81.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r59.3<0;1,0>:d    6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r122.0<1;1,0>:ud  r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r123.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r103:1  0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L17376                  L17376                
L17040:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r84.0<0;1,0>:uw  {$14.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r84.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r59.3<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r122.0<1;1,0>:ud  r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r123.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r104:1  0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L17376                  L17376                
L17224:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r87.0<0;1,0>:uw  {$0.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r87.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r122.0<1;1,0>:ud  r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r123.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r105:1  0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
L17376:
        join (8|M0)                          L19016                                
L17392:
(W)     or (1|M0)                r2.6<1>:d     r59.2<0;1,0>:d    8:w              
(W)     mov (1|M0)               r3.0<1>:hf    0x1:hf                             
        add (8|M0)               r124.0<1>:d   r2.6<0;1,0>:d     r120.0<1;1,0>:d  {Compacted,I@1}
(f0.0)  sel (8|M0)               r5.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw              {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r124.0<1;1,0>:ud  r2.3<0;1,0>:ud   {I@2}
(f1.0)  sel (8|M0)               r4.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw             
        or (8|M0)     (ne)f1.0   null<1>:uw    r4.0<1;1,0>:uw    r5.0<1;1,0>:uw   {I@1}
(f1.0)  goto (8|M0)                          L19016                  L19016                
L17512:
        shl (8|M0)               r3.0<1>:d     r124.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r124.0<1;1,0>:ud  30:w              
        addc (8|M0)              r125.0<1>:ud  r3.0<1;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r59.3<0;1,0>:ud   0x1:uw             
        add3 (8|M0)              r126.0<1>:ud  acc0.0<1;0>:ud    r4.0<1;0>:ud      r2.1<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r66.0<0;1,0>:uw  {$2.dst}
(W)     mach (1|M0)              r6.0<1>:ud    r2.3<0;1,0>:ud    r66.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r5.0<0;1,0>:ud    30:w              
        addc (8|M0)              r9.0<1>:ud    r125.0<1;1,0>:ud  r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r7.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        sync.allrd                           ($1,$3,$5,$7,$9,$11)                
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$15.src}
        sync.allrd                           ($0,$13)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r126.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r9.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r12     r90:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L19016                  L19016                
L17768:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r69.0<0;1,0>:uw  {$4.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r69.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r59.3<0;1,0>:d    2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r125.0<1;1,0>:ud  r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r126.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r91:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L19016                  L19016                
L17944:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r72.0<0;1,0>:uw  {$6.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r72.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r59.3<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r125.0<1;1,0>:ud  r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r126.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r92:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L19016                  L19016                
L18128:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r75.0<0;1,0>:uw  {$8.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r75.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r59.3<0;1,0>:d    4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r125.0<1;1,0>:ud  r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r126.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r93:1   0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L19016                  L19016                
L18312:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r78.0<0;1,0>:uw  {$10.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r78.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r59.3<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r125.0<1;1,0>:ud  r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r126.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r94:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L19016                  L19016                
L18496:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r81.0<0;1,0>:uw  {$12.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r81.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r59.3<0;1,0>:d    6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r125.0<1;1,0>:ud  r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r126.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r95:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L19016                  L19016                
L18680:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r84.0<0;1,0>:uw  {$14.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r84.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r59.3<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r125.0<1;1,0>:ud  r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r126.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r96:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L19016                  L19016                
L18864:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r87.0<0;1,0>:uw  {$0.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r87.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r125.0<1;1,0>:ud  r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r126.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r97:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
L19016:
        join (8|M0)                          L19032                                
L19032:
(W)     mov (8|M0)               r127.0<1>:f   r42.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L19056:
(W)     mov (16|M0)              null<1>:ud    0xFEF1F29E:ud                             
(W)     mov (16|M0)              null<1>:ud    0x8794574C:ud                             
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
