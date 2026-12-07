// moe_iq4xs_f16(words, weights, counts, order, y, k, n, used, capacity): grouped IQ4_XS expert products on
// FP16 activations. SIMD8; eight tokens of one expert's list and 16 output rows per thread, one 32-value
// sub-block of k per step. Baseline moe_iq4xs_f16.cl. r70-r77 and r62-r69 the two A panels; r37 / r45 the
// B operands (low then high nibbles as FP16, decoded by selects, which beat a table lookup here).
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Load the arguments.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r78.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r13.2<1>:d    r78.7<0;1,0>:d                   {A@1}
(W)     shl (1|M0)               r2.6<1>:d     r78.6<0;1,0>:d    7:w               {$0.dst}
(W)     shl (1|M0)               r3.0<1>:d     r13.2<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r3.1<1>:ud    r13.2<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r2.7<1>:d     r78.8<0;1,0>:ub   4:w              
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r4.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r6.1<2>:ud    r5.0<0;0>:ud      r3.1<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r80.6<1>:d    r2.6<0;1,0>:d     r2.7<0;1,0>:d   
// Load counts[expert], one dword.
(W)     send.ugm (1|M0)          r118     r6      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r80.6<0;1,0>:ud   r2.3<0;1,0>:ud   {I@1}
(W)     shl (1|M0)               r80.5<1>:d    r78.1<0;1,0>:d    3:w              
        sync.nop                             null                             {Compacted,$1.dst}
(W&f0.0) cmp (8|M0)   (lt)f0.0   null<1>:ud    r80.5<0;1,0>:ud   r118.0<0;1,0>:ud {I@1}
(~f0.0) goto (8|M0)                          L24056                  L24056                
L320:
(W)     mul (1|M0)               acc0.0<1>:ud  r13.2<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:ud    r13.2<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     mov (8|M0)               r80.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r21.0<1>:d    r80.0<1;1,0>:uw                  {I@2}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r80.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r79.0<1>:d    r118.0<0;1,0>:d   -r80.5<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r5.1<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@2}
(W)     shr (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r13.0<1>:ud   r5.2<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@3}
(W)     shl (1|M0)               r7.1<1>:d     r5.1<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r8.0<1>:d     r7.1<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r10.0<2>:f    r13.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r79.2<1>:ud   r9.0<0;0>:ud      r8.0<0;0>:ud      r1.7<0>:ud       {I@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.4<0;1,0>:d     0:w              
(W)     mov (1|M0)               r10.1<2>:d    r79.2<0;1,0>:d                   {I@2}
        shl (8|M0)               r3.0<1>:d     r21.0<1;1,0>:d    2:w               {Compacted}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r95      r10     null:0  0x0            0x02108580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     sel (1|M0)    (lt)f0.0   r2.6<1>:ud    r79.0<0;1,0>:ud   0x8:uw             
        shr (8|M0)               r4.0<1>:ud    r21.0<1;1,0>:ud   30:w              
        addc (8|M0)              r18.0<1>:ud   r3.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     shr (1|M0)               r79.1<1>:ud   r2.2<0;1,0>:ud    1:w              
(W)     add (1|M0)               r13.1<1>:d    r2.6<0;1,0>:d     -1:w               {I@4}
        add3 (8|M0)              r17.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r1.1<0>:ud       {I@4}
(~f1.0) goto (8|M0)                          L712                  L712                
L680:
(W)     mov (1|M0)               r13.3<1>:d    -1:w                              
        goto (8|M0)                          L712                  L1104                
L712:
        join (8|M0)                          L1104                                
L728:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.6<1>:f     r2.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.6<0;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r3.2<1>:f     r95.0<0;1,0>:ud                  {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r4.0<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {A@2}
(W)     mov (1|M0)               r2.7<1>:ud    r2.6<0;1,0>:f                   
(W)     mov (1|M0)               r4.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r4.1<1>:f     r3.2<0;1,0>:f     r4.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.4<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r95.0<0;1,0>:d    -r4.2<0;1,0>:d   {I@2}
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
(W)     add (1|M0)               r11.0<1>:d    r95.0<0;1,0>:d    -r10.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.1   r12.0<1>:ud   r11.0<0;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r13.3<1>:d    r9.0<0;0>:d       r5.0<0;0>:d       -r12.0<0>:d      {I@1}
L1104:
        join (8|M0)                          L24056                                
L1120:
(W)     mul (1|M0)               acc0.0<1>:ud  r13.3<0;1,0>:ud   r79.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r13.3<0;1,0>:ud   r79.1<0;1,0>:ud  {AccWrEn}
(W)     cmp (1|M0)    (eq)f0.0   null<1>:d     r13.1<0;1,0>:d    0:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.0<1>:hf    0.0:hf                             
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
(W&f0.0) sel (1|M0)              r8.0<1>:d     r7.0<0;1,0>:w     4:w               {F@1}
        addc (8|M0)              r126.0<1>:ud  r18.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r94.0<1>:ud   acc0.0<1;0>:ud    r17.0<1;0>:ud     r6.0<0>:ud       {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r13.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$2.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r79.2<0;1,0>:ud  {I@1}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r93      r12     null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f1.0) goto (8|M0)                          L1376                  L1376                
L1344:
(W)     mov (1|M0)               r13.3<1>:d    -1:w                              
        goto (8|M0)                          L1376                  L1768                
L1376:
        join (8|M0)                          L1768                                
L1392:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.6<1>:f     r2.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.6<0;1,0>:f                    {@2,$5}
(W)     mov (1|M0)               r3.2<1>:f     r93.0<0;1,0>:ud                  {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mad (1|M0)               r4.0<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r2.6<0;1,0>:f                   
(W)     mov (1|M0)               r4.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r4.1<1>:f     r3.2<0;1,0>:f     r4.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.4<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r93.0<0;1,0>:d    -r4.2<0;1,0>:d   {I@2}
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
(W)     add (1|M0)               r11.0<1>:d    r93.0<0;1,0>:d    -r10.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.1   r12.0<1>:ud   r11.0<0;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r13.3<1>:d    r9.0<0;0>:d       r5.0<0;0>:d       -r12.0<0>:d      {I@1}
L1768:
        join (8|M0)                          L24056                                
L1784:
(W)     mul (1|M0)               acc0.0<1>:ud  r13.3<0;1,0>:ud   r79.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r13.3<0;1,0>:ud   r79.1<0;1,0>:ud  {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r13.1<0;1,0>:ud   0x2:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r125.0<1>:ud  r18.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r92.0<1>:ud   acc0.0<1;0>:ud    r17.0<1;0>:ud     r6.0<0>:ud       {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r13.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r79.2<0;1,0>:ud  {I@1}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r91      r12     null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f1.0) goto (8|M0)                          L2032                  L2032                
L2000:
(W)     mov (1|M0)               r13.3<1>:d    -1:w                              
        goto (8|M0)                          L2032                  L2424                
L2032:
        join (8|M0)                          L2424                                
L2048:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.6<1>:f     r2.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.6<0;1,0>:f                    {@2,$7}
(W)     mov (1|M0)               r3.2<1>:f     r91.0<0;1,0>:ud                  {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mad (1|M0)               r4.0<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r2.6<0;1,0>:f                   
(W)     mov (1|M0)               r4.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r4.1<1>:f     r3.2<0;1,0>:f     r4.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.4<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r91.0<0;1,0>:d    -r4.2<0;1,0>:d   {I@2}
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
(W)     add (1|M0)               r11.0<1>:d    r91.0<0;1,0>:d    -r10.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.0   r12.0<1>:ud   r11.0<0;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r13.3<1>:d    r9.0<0;0>:d       r5.0<0;0>:d       -r12.0<0>:d      {I@1}
L2424:
        join (8|M0)                          L24056                                
L2440:
(W)     mul (1|M0)               acc0.0<1>:ud  r13.3<0;1,0>:ud   r79.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r13.3<0;1,0>:ud   r79.1<0;1,0>:ud  {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r13.1<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r124.0<1>:ud  r18.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r90.0<1>:ud   acc0.0<1;0>:ud    r17.0<1;0>:ud     r6.0<0>:ud       {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r13.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r79.2<0;1,0>:ud  {I@1}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r89      r12     null:0  0x0            0x02108580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f1.0) goto (8|M0)                          L2688                  L2688                
L2656:
(W)     mov (1|M0)               r13.3<1>:d    -1:w                              
        goto (8|M0)                          L2688                  L3080                
L2688:
        join (8|M0)                          L3080                                
L2704:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.6<1>:f     r2.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.6<0;1,0>:f                    {@2,$9}
(W)     mov (1|M0)               r3.2<1>:f     r89.0<0;1,0>:ud                  {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mad (1|M0)               r4.0<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r2.6<0;1,0>:f                   
(W)     mov (1|M0)               r4.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r4.1<1>:f     r3.2<0;1,0>:f     r4.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.4<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r89.0<0;1,0>:d    -r4.2<0;1,0>:d   {I@2}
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
(W)     add (1|M0)               r11.0<1>:d    r89.0<0;1,0>:d    -r10.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.1   r12.0<1>:ud   r11.0<0;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r13.3<1>:d    r9.0<0;0>:d       r5.0<0;0>:d       -r12.0<0>:d      {I@1}
L3080:
        join (8|M0)                          L24056                                
L3096:
(W)     mul (1|M0)               acc0.0<1>:ud  r13.3<0;1,0>:ud   r79.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r13.3<0;1,0>:ud   r79.1<0;1,0>:ud  {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r13.1<0;1,0>:ud   0x4:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r123.0<1>:ud  r18.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r88.0<1>:ud   acc0.0<1;0>:ud    r17.0<1;0>:ud     r6.0<0>:ud       {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r13.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r79.2<0;1,0>:ud  {I@1}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r87      r12     null:0  0x0            0x02108580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f1.0) goto (8|M0)                          L3344                  L3344                
L3312:
(W)     mov (1|M0)               r13.3<1>:d    -1:w                              
        goto (8|M0)                          L3344                  L3736                
L3344:
        join (8|M0)                          L3736                                
L3360:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.6<1>:f     r2.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.6<0;1,0>:f                    {@2,$11}
(W)     mov (1|M0)               r3.2<1>:f     r87.0<0;1,0>:ud                  {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$11.dst}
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
(W)     add3 (1|M0)              r13.3<1>:d    r9.0<0;0>:d       r5.0<0;0>:d       -r12.0<0>:d      {I@1}
L3736:
        join (8|M0)                          L24056                                
L3752:
(W)     mul (1|M0)               acc0.0<1>:ud  r13.3<0;1,0>:ud   r79.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r13.3<0;1,0>:ud   r79.1<0;1,0>:ud  {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r13.1<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r122.0<1>:ud  r18.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r86.0<1>:ud   acc0.0<1;0>:ud    r17.0<1;0>:ud     r6.0<0>:ud       {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r13.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r79.2<0;1,0>:ud  {I@1}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r85      r12     null:0  0x0            0x02108580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f1.0) goto (8|M0)                          L4000                  L4000                
L3968:
(W)     mov (1|M0)               r13.3<1>:d    -1:w                              
        goto (8|M0)                          L4000                  L4392                
L4000:
        join (8|M0)                          L4392                                
L4016:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.6<1>:f     r2.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.6<0;1,0>:f                    {@2,$13}
(W)     mov (1|M0)               r3.2<1>:f     r85.0<0;1,0>:ud                  {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mad (1|M0)               r4.0<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r2.6<0;1,0>:f                   
(W)     mov (1|M0)               r4.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r4.1<1>:f     r3.2<0;1,0>:f     r4.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.4<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r85.0<0;1,0>:d    -r4.2<0;1,0>:d   {I@2}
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
(W)     add (1|M0)               r11.0<1>:d    r85.0<0;1,0>:d    -r10.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.0   r12.0<1>:ud   r11.0<0;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r13.3<1>:d    r9.0<0;0>:d       r5.0<0;0>:d       -r12.0<0>:d      {I@1}
L4392:
        join (8|M0)                          L24056                                
L4408:
(W)     mul (1|M0)               acc0.0<1>:ud  r13.3<0;1,0>:ud   r79.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r13.3<0;1,0>:ud   r79.1<0;1,0>:ud  {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r13.1<0;1,0>:ud   0x6:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r121.0<1>:ud  r18.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r84.0<1>:ud   acc0.0<1;0>:ud    r17.0<1;0>:ud     r6.0<0>:ud       {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r13.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r79.2<0;1,0>:ud  {I@1}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r83      r12     null:0  0x0            0x02108580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f1.0) goto (8|M0)                          L4656                  L4656                
L4624:
(W)     mov (1|M0)               r13.3<1>:d    -1:w                              
        goto (8|M0)                          L4656                  L5048                
L4656:
        join (8|M0)                          L5048                                
L4672:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.6<1>:f     r2.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.6<0;1,0>:f                    {@2,$15}
(W)     mov (1|M0)               r3.2<1>:f     r83.0<0;1,0>:ud                  {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,$15.dst}
(W)     mad (1|M0)               r4.0<1>:f     r3.3<0;0>:f       r3.4<0;0>:f       r3.3<0>:f        {F@2}
(W)     mov (1|M0)               r2.7<1>:ud    r2.6<0;1,0>:f                   
(W)     mov (1|M0)               r4.2<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r4.1<1>:f     r3.2<0;1,0>:f     r4.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.4<0;1,0>:d     -r2.7<0;1,0>:d   {I@2}
(W)     add (1|M0)               r3.1<1>:d     r83.0<0;1,0>:d    -r4.2<0;1,0>:d   {I@2}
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
(W)     add (1|M0)               r11.0<1>:d    r83.0<0;1,0>:d    -r10.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.1   r12.0<1>:ud   r11.0<0;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r13.3<1>:d    r9.0<0;0>:d       r5.0<0;0>:d       -r12.0<0>:d      {I@1}
L5048:
        join (8|M0)                          L24056                                
L5064:
(W)     mul (1|M0)               acc0.0<1>:ud  r13.3<0;1,0>:ud   r79.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r13.3<0;1,0>:ud   r79.1<0;1,0>:ud  {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r13.1<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r120.0<1>:ud  r18.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@3}
        add3 (8|M0)              r82.0<1>:ud   acc0.0<1;0>:ud    r17.0<1;0>:ud     r6.0<0>:ud       {I@1}
(W)     addc (1|M0)              r9.0<1>:ud    r13.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r79.2<0;1,0>:ud  {I@1}
// Load an entry of the expert's list, one dword.
(W)     send.ugm (1|M0)          r81      r12     null:0  0x0            0x02108580           {A@1,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(~f1.0) goto (8|M0)                          L5312                  L5312                
L5280:
(W)     mov (1|M0)               r13.0<1>:d    -1:w                              
        goto (8|M0)                          L5312                  L5704                
L5312:
        join (8|M0)                          L5704                                
L5328:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.6<1>:f     r2.4<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.4<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r3.3<1>:f     r2.6<0;1,0>:f                    {@2,$1}
(W)     mov (1|M0)               r3.2<1>:f     r81.0<0;1,0>:ud                  {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$1.dst}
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
(W)     cmp (1|M0)    (ge)f0.1   r12.0<1>:ud   r11.0<0;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r13.0<1>:d    r9.0<0;0>:d       r5.0<0;0>:d       -r12.0<0>:d      {I@1}
L5704:
        join (8|M0)                          L24056                                
L5720:
(W)     mul (1|M0)               acc0.0<1>:ud  r13.0<0;1,0>:ud   r79.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r13.0<0;1,0>:ud   r79.1<0;1,0>:ud  {AccWrEn}
(W)     shr (1|M0)               r79.1<1>:ud   r2.2<0;1,0>:ud    5:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r79.1<0;1,0>:d    0:w               {I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r119.0<1>:ud  r18.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r104.0<1>:ud  acc0.0<1;0>:ud    r17.0<1;0>:ud     r6.0<0>:ud       {I@1}
(~f0.0) goto (8|M0)                          L6080                  L6080                
L5872:
        mov (8|M0)               r54.0<1>:ud   0x0:ud                             
        mov (8|M0)               r55.0<1>:ud   0x0:ud                             
        mov (8|M0)               r56.0<1>:ud   0x0:ud                             
        mov (8|M0)               r57.0<1>:ud   0x0:ud                             
        mov (8|M0)               r58.0<1>:ud   0x0:ud                             
        mov (8|M0)               r59.0<1>:ud   0x0:ud                             
        mov (8|M0)               r60.0<1>:ud   0x0:ud                             
        mov (8|M0)               r61.0<1>:ud   0x0:ud                             
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L6080                  L20832                
L6080:
        join (8|M0)                          L20832                                
L6096:
(W)     mul (1|M0)               acc0.0<1>:ud  r13.2<0;1,0>:ud   r2.6<0;1,0>:uw  
(W)     mach (1|M0)              r5.0<1>:ud    r13.2<0;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r2.6<1>:ud    r2.2<0;1,0>:ud    8:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r3.0<1>:d     r2.6<0;1,0>:d     136:w               {Compacted,I@2}
(W)     addc (1|M0)              r6.0<1>:ud    r4.0<0;1,0>:ud    r80.6<0;1,0>:ud  {AccWrEn,I@2}
(W)     or (1|M0)                r2.6<1>:d     r80.6<0;1,0>:d    8:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r21.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r3.1<1>:ud    r7.0<0;1,0>:ud    r5.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r81.1<1>:d    r1.2<0;1,0>:d                    {$0.dst}
        add (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud  r3.1<0;1,0>:ud   {I@2}
        mul (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    r3.0<0;1,0>:uw  
        mach (8|M0)              r11.0<1>:ud   r8.0<1;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,Compacted}
(W)     mov (1|M0)               r80.7<1>:d    r1.3<0;1,0>:d                   
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:ud    r9.0<2;1,0>:uw   {I@5}
        mach (8|M0)              r12.0<1>:d    r3.0<0;1,0>:ud    r9.0<1;1,0>:d   
        addc (8|M0)              r4.0<1>:ud    r8.0<1;1,0>:ud    0x8:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r80.4<1>:d    15:w                              
        add (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud  r9.0<1;1,0>:ud  
        mul (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    r3.0<0;1,0>:uw   {I@3}
        mach (8|M0)              r7.0<1>:ud    r4.0<1;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,Compacted}
(W)     mov (1|M0)               r79.7<1>:d    24:w                              
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:ud    r5.0<2;1,0>:uw   {I@5}
        mach (8|M0)              r13.0<1>:d    r3.0<0;1,0>:ud    r5.0<1;1,0>:d   
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r79.6<1>:d    0:w                              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r2.6<0;1,0>:ud    r2.3<0;1,0>:ud  
        mov (8|M0)               r108.0<1>:f   r10.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r107.0<1>:d   r11.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted}
        mov (8|M0)               r106.0<1>:f   r6.0<1;1,0>:f                    {Compacted,I@6}
        add (8|M0)               r105.0<1>:d   r7.0<1;1,0>:d     r13.0<1;1,0>:d   {Compacted,I@4}
// Loop over the k / 32 sub-blocks.
L6640:
        mov (8|M0)               r4.0<2>:d     r126.0<1;1,0>:d                 
        mov (8|M0)               r4.1<2>:d     r94.0<1;1,0>:d                  
        addc (8|M0)              r20.0<1>:ud   r126.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r3       r4      null:0  0x0            0x04100580           {A@2,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r125.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.0<2>:d     r125.0<1;1,0>:d                  {F@1}
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r117.0<1>:ud  r126.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        add (8|M0)               r22.1<2>:ud   r21.0<1;1,0>:ud   r94.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M0)               r6.1<2>:d     r92.0<1;1,0>:d                  
        mov (8|M0)               r22.0<2>:d    r20.0<1;1,0>:d                  
        add (8|M0)               r94.0<1>:ud   acc0.0<1;1,0>:ud  r94.0<1;1,0>:ud 
        addc (8|M0)              r116.0<1>:ud  r125.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r25      r6      null:0  0x0            0x04100580           {A@4,$5} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r24      r22     null:0  0x0            0x04100580           {A@3,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M0)               r28.1<2>:ud   r27.0<1;1,0>:ud   r92.0<1;1,0>:ud  {Compacted}
        add (8|M0)               r92.0<1>:ud   acc0.0<1;1,0>:ud  r92.0<1;1,0>:ud 
        addc (8|M0)              r5.0<1>:ud    r124.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted,$3.src}
        mov (8|M0)               r8.0<2>:d     r124.0<1;1,0>:d                 
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$5.src}
        mov (8|M0)               r8.1<2>:d     r90.0<1;1,0>:d                  
        add (8|M0)               r20.1<2>:ud   r6.0<1;1,0>:ud    r90.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r20.0<2>:d    r5.0<1;1,0>:d                   
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r4       r8      null:0  0x0            0x04100580           {A@3,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r10.0<2>:d    r123.0<1;1,0>:d                 
        addc (8|M0)              r22.0<1>:ud   r123.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted,$7.src}
        mov (8|M0)               r10.1<2>:d    r88.0<1;1,0>:d                  
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r7       r10     null:0  0x0            0x04100580           {A@2,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        addc (8|M0)              r115.0<1>:ud  r124.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r12.0<2>:d    r122.0<1;1,0>:d                 
        add (8|M0)               r90.0<1>:ud   acc0.0<1;1,0>:ud  r90.0<1;1,0>:ud 
        addc (8|M0)              r114.0<1>:ud  r123.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r14.0<2>:d    r121.0<1;1,0>:d                 
        mov (8|M0)               r12.1<2>:d    r86.0<1;1,0>:d                  
        mov (8|M0)               r14.1<2>:d    r84.0<1;1,0>:d                  
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r5       r12     null:0  0x0            0x04100580           {A@2,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r16.0<2>:d    r120.0<1;1,0>:d                 
        mov (8|M0)               r16.1<2>:d    r82.0<1;1,0>:d                  
        mov (8|M0)               r18.0<2>:d    r119.0<1;1,0>:d                 
        mov (8|M0)               r18.1<2>:d    r104.0<1;1,0>:d                 
(W)     shr (1|M0)               r2.7<1>:ud    r79.6<0;1,0>:ud   3:w              
(W)     and (1|M0)               r2.6<1>:d     r79.6<0;1,0>:d    7:w              
        mov (8|M0)               r28.0<2>:d    r26.0<1;1,0>:d                  
(W)     shl (1|M0)               r79.2<1>:d    r2.6<0;1,0>:d     4:w               {I@2}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r30      r28     null:0  0x0            0x04100580           {A@2,$15} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     shl (1|M0)               r79.4<1>:d    r2.6<0;1,0>:d     2:w              
(W)     shl (1|M0)               r79.3<1>:d    r2.6<0;1,0>:d     1:w              
(W)     mov (1|M0)               r2.6<1>:f     0xF6EADDCF:f                               {I@1}
        mov (8|M0)               r70.0<1>:f    r3.0<1;1,0>:f                    {Compacted,$3.dst}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r3       r20     null:0  0x0            0x04100580           {A@1,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r71.0<1>:f    r25.0<1;1,0>:f                   {Compacted,$5.dst}
        mov (8|M0)               r62.0<1>:f    r24.0<1;1,0>:f                   {Compacted,$7.dst}
        add (8|M0)               r24.1<2>:ud   r23.0<1;1,0>:ud   r88.0<1;1,0>:ud  {Compacted,F@1}
        add (8|M0)               r88.0<1>:ud   acc0.0<1;1,0>:ud  r88.0<1;1,0>:ud 
        addc (8|M0)              r6.0<1>:ud    r122.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r24.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        addc (8|M0)              r9.0<1>:ud    r121.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r86.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M0)               r72.0<1>:f    r4.0<1;1,0>:f                    {Compacted,$9.dst}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r4       r14     null:0  0x0            0x04100580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,I@1}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r6       r16     null:0  0x0            0x04100580           {$5} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r26      r24     null:0  0x0            0x04100580           {$7} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r73.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$11.dst}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M0)              r113.0<1>:ud  r122.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add (8|M0)               r20.1<2>:ud   r7.0<1;1,0>:ud    r84.0<1;1,0>:ud  {Compacted,I@2}
        add (8|M0)               r86.0<1>:ud   acc0.0<1;1,0>:ud  r86.0<1;1,0>:ud 
        addc (8|M0)              r112.0<1>:ud  r121.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r20.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r84.0<1>:ud   acc0.0<1;1,0>:ud  r84.0<1;1,0>:ud 
        addc (8|M0)              r8.0<1>:ud    r120.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r74.0<1>:f    r5.0<1;1,0>:f                    {Compacted,$13.dst}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r119.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,F@1}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r5       r18     null:0  0x0            0x04100580           {$9} // wr:2+0, rd:1; load.ugm.d32.a64
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r22      r20     null:0  0x0            0x04100580           {A@5,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r63.0<1>:f    r30.0<1;1,0>:f                   {Compacted,$15.dst}
        mov (8|M0)               r64.0<1>:f    r3.0<1;1,0>:f                    {Compacted,$1.dst}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r3       r10     null:0  0x0            0x04100580           {A@1,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$13.src}
        add (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud    r82.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r75.0<1>:f    r4.0<1;1,0>:f                    {Compacted,$3.dst}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M0)              r111.0<1>:ud  r120.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r4.0<1;1,0>:ud    r104.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r82.0<1>:ud   acc0.0<1;1,0>:ud  r82.0<1;1,0>:ud 
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r14      r12     null:0  0x0            0x04100580           {A@2,$15} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mul (1|M0)               r4.0<1>:d     r2.7<0;1,0>:d     136:w               {Compacted}
        addc (8|M0)              r110.0<1>:ud  r119.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r76.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$5.dst}
        add (8|M0)               r104.0<1>:ud  acc0.0<1;1,0>:ud  r104.0<1;1,0>:ud
(W)     addc (1|M0)              r109.0<1>:ud  r81.1<0;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     mov (1|M0)               r2.7<1>:f     0x71594535:f                              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@2}
        mov (8|M0)               r65.0<1>:f    r26.0<1;1,0>:f                   {Compacted,$7.dst}
(W)     add (1|M0)               r79.5<1>:ud   r6.0<0;1,0>:ud    r80.7<0;1,0>:ud  {I@1}
        mov (8|M0)               r77.0<1>:f    r5.0<1;1,0>:f                    {Compacted,$9.dst}
        mov (8|M0)               r67.0<1>:f    r22.0<1;1,0>:f                   {Compacted,$11.dst}
        mov (8|M0)               r66.0<1>:f    r3.0<1;1,0>:f                    {Compacted,$13.dst}
// Gather one token's two values for this lane, one dword per lane.
        send.ugm (8|M0)          r3       r10     null:0  0x0            0x04100580           {A@1,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r69.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$15.dst}
        mov (8|M0)               r68.0<1>:f    r3.0<1;1,0>:f                    {Compacted,$1.dst}
        addc (8|M0)              r3.0<1>:ud    r109.0<0;1,0>:ud  r108.0<1;1,0>:ud {AccWrEn,Compacted,F@1}
        add3 (8|M0)              r5.0<1>:ud    acc0.0<1;0>:ud    r79.5<0;0>:ud     r107.0<1>:ud     {I@2}
        addc (8|M0)              r10.0<1>:ud   r3.0<1;1,0>:ud    0x2:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x4:ud              {AccWrEn,Compacted}
        mov (8|M0)               r8.1<2>:d     r5.0<1;1,0>:d                    {I@5}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r3.0<1;1,0>:ud    0x8:ud              {AccWrEn,Compacted}
// Load the weight block's f16 d or high scale bits, 16 bits per lane (the lane's row).
        send.ugm (8|M0)          r7       r8      null:0  0x0            0x04100B80           {A@3,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud  r5.0<1;1,0>:ud  
        sync.nop                             null                             {Compacted,$3.src}
        addc (8|M0)              r8.0<1>:ud    r18.0<1;1,0>:ud   r79.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (8|M0)               r12.1<2>:ud   r4.0<1;1,0>:ud    r5.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M0)               r20.1<2>:ud   r9.0<1;1,0>:ud    r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r20.0<2>:d    r8.0<1;1,0>:d                   
// Load the weight block's f16 d or high scale bits, 16 bits per lane (the lane's row).
        send.ugm (8|M0)          r6       r12     null:0  0x0            0x04100B80           {A@3,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load the lane's 16 bytes of nibbles of the sub-block.
        send.ugm (8|M0)          r22      r20     null:0  0x0            0x04403580           {A@1,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r16.1<2>:ud   r14.0<1;1,0>:ud   r5.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
// Load the block's low scale bits, one dword per lane.
        send.ugm (8|M0)          r15      r16     null:0  0x0            0x04100580           {A@1,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        shr (8|M0)               r10.0<1>:ud   r22.0<1;1,0>:ud   16:w               {$7.dst}
        and (8|M0)               r13.0<1>:d    r22.0<1;1,0>:d    15:w               {Compacted,$5.src}
        and (8|M0)               r3.0<1>:d     r10.0<1;1,0>:d    15:w               {Compacted,I@2}
        shr (8|M0)               r4.0<1>:ud    r22.0<1;1,0>:ud   8:w              
        shr (8|M0)               r12.0<1>:ud   r22.0<1;1,0>:ud   24:w              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r13.0<1;1,0>:ud   0x3:uw              {I@4}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    0x3:uw              {I@4}
        and (8|M0)               r11.0<1>:d    r4.0<1;1,0>:d     15:w               {Compacted,I@4}
        and (8|M0)               r5.0<1>:d     r12.0<1;1,0>:d    15:w               {Compacted,I@4}
(f1.1)  sel (8|M0)               r14.0<1>:d    r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   0x3:uw              {I@3}
(f1.0)  sel (8|M0)               r9.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.0<1;1,0>:ud    0x3:uw              {I@4}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r13.0<1;1,0>:ud   0xB:uw             
(f1.1)  sel (8|M0)               r8.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   0xB:uw             
(f0.0)  sel (8|M0)               r16.0<1>:d    r2.6<0;1,0>:d     -1079142271:d               {$9.src}
(f1.0)  sel (8|M0)               r17.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.0<1;1,0>:ud    0xB:uw             
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    0xB:uw             
(f1.1)  sel (8|M0)               r18.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.1   r21.0<1>:ud   r13.0<1;1,0>:ud   0x7:uw             
(f0.0)  sel (8|M0)               r20.0<1>:d    r2.7<0;1,0>:d     639175937:d              
(f1.0)  sel (8|M0)               r19.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f0.0   r29.0<1>:ud   r3.0<1;1,0>:ud    0x7:uw             
        cmp (8|M0)    (gt)f1.0   r27.0<1>:ud   r11.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r34.0<1>:d    r4.0<1;1,0>:d     3:w               {Compacted}
        cmp (8|M0)    (gt)f1.1   r31.0<1>:ud   r5.0<1;1,0>:ud    0x7:uw             
        shl (8|M0)               r33.0<1>:d    r22.0<1;1,0>:d    3:w               {Compacted}
        bfn.0xD8 (8|M0)          r26.0<1>:ud   r21.0<1;0>:ud     r17.0<1;0>:ud     r14.0<1>:ud      {I@7} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r30.0<1>:ud   r29.0<1;0>:ud     r19.0<1;0>:ud     r9.0<1>:ud       {I@6} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r28.0<1>:ud   r27.0<1;0>:ud     r18.0<1;0>:ud     r8.0<1>:ud       {I@6} // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r14.0<1>:ud   r34.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@6} // (~s0|~s1)^~s2
        shr (8|M0)               r9.0<1>:ud    r22.0<1;1,0>:ud   12:w              
        shl (8|M0)               r36.0<1>:d    r12.0<1;1,0>:d    3:w               {Compacted}
        bfn.0x78 (8|M0)          r13.0<1>:ud   r33.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        bfn.0xD8 (8|M0)          r32.0<1>:ud   r31.0<1;0>:ud     r20.0<1;0>:ud     r16.0<1>:ud      // s0&s1|~s0&s2
        shl (8|M0)               r14.0<1>:d    r28.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@5}
        and (8|M0)               r16.0<1>:d    r9.0<1;1,0>:d     15:w               {Compacted,I@5}
        shl (8|M0)               r35.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted}
        shr (8|M0)               r5.0<1>:ud    r22.0<1;1,0>:ud   4:w              
        bfn.0x78 (8|M0)          r8.0<1>:ud    r36.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        shl (8|M0)               r13.0<1>:d    r26.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@7}
        asr (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    24:w               {Compacted,I@6}
        shr (8|M0)               r10.0<1>:ud   r22.0<1;1,0>:ud   20:w              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r16.0<1;1,0>:ud   0x3:uw              {I@7}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r35.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        and (8|M0)               r12.0<1>:d    r5.0<1;1,0>:d     15:w               {Compacted,I@7}
        shl (8|M0)               r8.0<1>:d     r32.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@7}
        asr (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (8|M0)               r3.0<2>:hf    r14.0<1;1,0>:d                   {I@7}
        and (8|M0)               r17.0<1>:d    r10.0<1;1,0>:d    15:w               {Compacted,I@6}
        shl (8|M0)               r11.0<1>:d    r30.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@5}
        asr (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@4}
        mov (8|M0)               r37.0<2>:hf   r13.0<1;1,0>:d                   {I@4}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r17.0<1;1,0>:ud   0x3:uw              {I@3}
        mov (8|M0)               r37.1<2>:uw   r3.0<2;1,0>:uw                   {A@1}
(f1.0)  sel (8|M0)               r3.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r12.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r12.0<1;1,0>:ud   0x3:uw             
        asr (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (8|M0)               r4.0<2>:hf    r8.0<1;1,0>:d                    {I@7}
        mov (8|M0)               r38.0<2>:hf   r11.0<1;1,0>:d                   {I@1}
        mov (8|M0)               r38.1<2>:uw   r4.0<2;1,0>:uw                   {A@1}
(f1.0)  sel (8|M0)               r11.0<1>:d    r2.7<0;1,0>:d     639175937:d              
(f0.0)  sel (8|M0)               r4.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r22.0<1;1,0>:ud   0xBFFFFFFF:ud             
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r16.0<1;1,0>:ud   0xB:uw             
(f1.1)  sel (8|M0)               r13.0<1>:d    r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r22.0<1;1,0>:ud   0x3FFFFFFF:ud             
(f1.0)  sel (8|M0)               r19.0<1>:d    r2.7<0;1,0>:d     639175937:d              
(f0.0)  sel (8|M0)               r14.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.0   r20.0<1>:ud   r12.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f0.0   r26.0<1>:ud   r16.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (lt)f1.0   r30.0<1>:d    r22.0<1;1,0>:d    0:w              
        shl (8|M0)               r33.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted}
        shl (8|M0)               r32.0<1>:d    r5.0<1;1,0>:d     3:w               {Compacted}
(f1.1)  sel (8|M0)               r8.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0xB:uw             
        shr (8|M0)               acc0.0<1>:ud  r22.0<1;1,0>:ud   25:w              
        bfn.0xD8 (8|M0)          r21.0<1>:ud   r20.0<1;0>:ud     r11.0<1;0>:ud     r13.0<1>:ud      {I@7} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r27.0<1>:ud   r26.0<1;0>:ud     r14.0<1;0>:ud     r3.0<1>:ud       {I@7} // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r12.0<1>:ud   r32.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@6} // (~s0|~s1)^~s2
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r30.0<1;0>:ud     r19.0<1;0>:ud     r8.0<1>:ud       {I@6} // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r11.0<1>:ud   r33.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        shr (8|M0)               r8.0<1>:ud    r23.0<1;1,0>:ud   8:w              
(f1.1)  sel (8|M0)               r18.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        bfn.0x78 (8|M0)          r3.0<1>:ud    acc0.0<1;0>:ud    r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               r14.0<1>:d    r23.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r12.0<1>:d    r21.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@7}
        shl (8|M0)               r11.0<1>:d    r27.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@6}
        cmp (8|M0)    (gt)f1.1   r28.0<1>:ud   r17.0<1;1,0>:ud   0x7:uw             
        and (8|M0)               r16.0<1>:d    r8.0<1;1,0>:d     15:w               {Compacted,I@7}
        shl (8|M0)               r34.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r3.0<1>:d     r31.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@7}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r14.0<1;1,0>:ud   0x3:uw              {I@7}
        asr (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    24:w               {Compacted,I@7}
        asr (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    24:w               {Compacted,I@7}
        shr (8|M0)               r10.0<1>:ud   r23.0<1;1,0>:ud   24:w              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r16.0<1;1,0>:ud   0x3:uw              {I@7}
        shr (8|M0)               r9.0<1>:ud    r23.0<1;1,0>:ud   16:w              
        bfn.0xD8 (8|M0)          r29.0<1>:ud   r28.0<1;0>:ud     r18.0<1;0>:ud     r4.0<1>:ud       // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r13.0<1>:ud   r34.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        asr (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@7}
        mov (8|M0)               r45.0<2>:hf   r12.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r4.0<2>:hf    r11.0<1;1,0>:d                   {A@3}
        and (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    15:w               {Compacted,F@2}
        and (8|M0)               r17.0<1>:d    r9.0<1;1,0>:d     15:w               {Compacted}
        shl (8|M0)               r13.0<1>:d    r29.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@4}
        mov (8|M0)               r5.0<2>:hf    r3.0<1;1,0>:d                    {I@4}
        mov (8|M0)               r45.1<2>:uw   r4.0<2;1,0>:uw                   {F@2}
(f1.1)  sel (8|M0)               r3.0<1>:d     r2.6<0;1,0>:d     -1079142271:d               {F@1}
(f0.0)  sel (8|M0)               r4.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r14.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r12.0<1;1,0>:ud   0x3:uw              {I@7}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r17.0<1;1,0>:ud   0x3:uw              {I@7}
        asr (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    24:w               {Compacted,I@7}
        shl (8|M0)               r35.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted}
        mov (8|M0)               r46.0<2>:hf   r13.0<1;1,0>:d                   {I@2}
(f0.0)  sel (8|M0)               r11.0<1>:d    r2.6<0;1,0>:d     -1079142271:d              
(f1.1)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     639175937:d               {F@1}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r17.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r12.0<1;1,0>:ud   0xB:uw             
        mov (8|M0)               r46.1<2>:uw   r5.0<2;1,0>:uw                  
(f1.0)  sel (8|M0)               r5.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r16.0<1;1,0>:ud   0xB:uw             
(f0.0)  sel (8|M0)               r19.0<1>:d    r2.7<0;1,0>:d     639175937:d              
(f1.1)  sel (8|M0)               r20.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f0.0   r21.0<1>:ud   r14.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.1   r27.0<1>:ud   r16.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f0.0   r31.0<1>:ud   r12.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r34.0<1>:d    r8.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r9.0<1>:ud    r23.0<1;1,0>:ud   4:w              
(f1.0)  sel (8|M0)               r18.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        shl (8|M0)               r33.0<1>:d    r23.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r36.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted}
        bfn.0xD8 (8|M0)          r26.0<1>:ud   r21.0<1;0>:ud     r13.0<1;0>:ud     r4.0<1>:ud       {I@7} // s0&s1|~s0&s2
        cmp (8|M0)    (gt)f1.0   r29.0<1>:ud   r17.0<1;1,0>:ud   0x7:uw             
        bfn.0xD8 (8|M0)          r32.0<1>:ud   r31.0<1;0>:ud     r20.0<1;0>:ud     r11.0<1>:ud      {I@7} // s0&s1|~s0&s2
        and (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     15:w               {Compacted,I@7}
        bfn.0xD8 (8|M0)          r28.0<1>:ud   r27.0<1;0>:ud     r18.0<1;0>:ud     r3.0<1>:ud       {I@7} // s0&s1|~s0&s2
        shr (8|M0)               r10.0<1>:ud   r23.0<1;1,0>:ud   12:w              
        bfn.0x78 (8|M0)          r4.0<1>:ud    r34.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        shr (8|M0)               r11.0<1>:ud   r23.0<1;1,0>:ud   20:w              
        bfn.0x78 (8|M0)          r14.0<1>:ud   r33.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        bfn.0x78 (8|M0)          r3.0<1>:ud    r36.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r12.0<1;1,0>:ud   0x3:uw              {I@7}
        and (8|M0)               r16.0<1>:d    r10.0<1;1,0>:d    15:w               {Compacted,I@6}
        shl (8|M0)               r4.0<1>:d     r28.0<1;1,0>:d    r4.0<1;1,0>:d    {Compacted,I@6}
        and (8|M0)               r17.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted,I@6}
        bfn.0x78 (8|M0)          r13.0<1>:ud   r35.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        bfn.0xD8 (8|M0)          r30.0<1>:ud   r29.0<1;0>:ud     r19.0<1;0>:ud     r5.0<1>:ud       // s0&s1|~s0&s2
        shl (8|M0)               r14.0<1>:d    r26.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@7}
        shl (8|M0)               r3.0<1>:d     r32.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@7}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r16.0<1;1,0>:ud   0x3:uw              {I@7}
        asr (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     24:w               {Compacted,I@7}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0x3:uw              {I@7}
        shl (8|M0)               r13.0<1>:d    r30.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@6}
        asr (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    24:w               {Compacted,I@6}
        asr (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@6}
        mov (8|M0)               r5.0<2>:hf    r4.0<1;1,0>:d                    {I@5}
(f1.0)  sel (8|M0)               r4.0<1>:d     r2.6<0;1,0>:d     -1079142271:d               {F@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r23.0<1;1,0>:ud   0x3FFFFFFF:ud             
        asr (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    24:w               {Compacted,I@5}
        mov (8|M0)               r39.0<2>:hf   r14.0<1;1,0>:d                   {I@5}
        mov (8|M0)               r8.0<2>:hf    r3.0<1;1,0>:d                    {I@4}
        mov (8|M0)               r39.1<2>:uw   r5.0<2;1,0>:uw                   {F@2}
(f1.1)  sel (8|M0)               r3.0<1>:d     r2.6<0;1,0>:d     -1079142271:d               {F@1}
(f0.0)  sel (8|M0)               r5.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r16.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r12.0<1;1,0>:ud   0xB:uw             
        mov (8|M0)               r40.0<2>:hf   r13.0<1;1,0>:d                   {I@6}
        mov (8|M0)               r40.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
(f1.0)  sel (8|M0)               r8.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r17.0<1;1,0>:ud   0xB:uw             
(f1.1)  sel (8|M0)               r14.0<1>:d    r2.7<0;1,0>:d     639175937:d              
(f0.0)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.1   r20.0<1>:ud   r12.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r23.0<1;1,0>:ud   0xBFFFFFFF:ud             
        shl (8|M0)               r32.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted}
(f1.0)  sel (8|M0)               r18.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        cmp (8|M0)    (lt)f1.1   r30.0<1>:d    r23.0<1;1,0>:d    0:w              
        cmp (8|M0)    (gt)f1.0   r26.0<1>:ud   r16.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r33.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r23.0<1;1,0>:ud   25:w              
        bfn.0xD8 (8|M0)          r21.0<1>:ud   r20.0<1;0>:ud     r13.0<1;0>:ud     r4.0<1>:ud       {I@7} // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r12.0<1>:ud   r32.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
(f0.0)  sel (8|M0)               r19.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        shr (8|M0)               r10.0<1>:ud   r24.0<1;1,0>:ud   16:w              
        cmp (8|M0)    (gt)f0.0   r28.0<1>:ud   r17.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r34.0<1>:d    r11.0<1;1,0>:d    3:w               {Compacted}
        bfn.0xD8 (8|M0)          r27.0<1>:ud   r26.0<1;0>:ud     r14.0<1;0>:ud     r5.0<1>:ud       {I@7} // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r4.0<1>:ud    r33.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        shl (8|M0)               r12.0<1>:d    r21.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@7}
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r30.0<1;0>:ud     r19.0<1;0>:ud     r8.0<1>:ud       {I@7} // s0&s1|~s0&s2
        and (8|M0)               r17.0<1>:d    r10.0<1;1,0>:d    15:w               {Compacted,I@7}
        bfn.0x78 (8|M0)          r5.0<1>:ud    acc0.0<1;0>:ud    r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        shr (8|M0)               r9.0<1>:ud    r24.0<1;1,0>:ud   8:w              
        shr (8|M0)               r11.0<1>:ud   r24.0<1;1,0>:ud   24:w              
        bfn.0x78 (8|M0)          r13.0<1>:ud   r34.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        and (8|M0)               r14.0<1>:d    r24.0<1;1,0>:d    15:w               {Compacted}
        bfn.0xD8 (8|M0)          r29.0<1>:ud   r28.0<1;0>:ud     r18.0<1;0>:ud     r3.0<1>:ud       // s0&s1|~s0&s2
        shl (8|M0)               r4.0<1>:d     r27.0<1;1,0>:d    r4.0<1;1,0>:d    {Compacted,I@7}
        asr (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    24:w               {Compacted,I@7}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r17.0<1;1,0>:ud   0x3:uw              {I@7}
        shl (8|M0)               r5.0<1>:d     r31.0<1;1,0>:d    r5.0<1;1,0>:d    {Compacted,I@7}
        and (8|M0)               r16.0<1>:d    r9.0<1;1,0>:d     15:w               {Compacted,I@7}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r14.0<1;1,0>:ud   0x3:uw              {I@7}
        shl (8|M0)               r13.0<1>:d    r29.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@7}
        asr (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     24:w               {Compacted,I@7}
        mov (8|M0)               r47.0<2>:hf   r12.0<1;1,0>:d                   {I@7}
        asr (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     24:w               {Compacted,I@5}
        and (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted,F@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r16.0<1;1,0>:ud   0x3:uw              {I@6}
        asr (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    24:w               {Compacted,I@5}
        mov (8|M0)               r3.0<2>:hf    r4.0<1;1,0>:d                    {I@5}
        mov (8|M0)               r8.0<2>:hf    r5.0<1;1,0>:d                    {I@4}
(f0.0)  sel (8|M0)               r5.0<1>:d     r2.6<0;1,0>:d     -1079142271:d               {F@1}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r12.0<1;1,0>:ud   0x3:uw              {I@4}
        mov (8|M0)               r48.0<2>:hf   r13.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r47.1<2>:uw   r3.0<2;1,0>:uw                  
        mov (8|M0)               r48.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
(f1.1)  sel (8|M0)               r3.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
(W)     mov (1|M0)               r8.0<1>:f     0xF6EADDCF:f                               {I@2}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r14.0<1;1,0>:ud   0xB:uw             
(f1.0)  sel (8|M0)               r4.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
(f0.0)  sel (8|M0)               r13.0<1>:d    r8.0<0;1,0>:d     -1079142271:d               {F@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r16.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r17.0<1;1,0>:ud   0xB:uw             
(f1.1)  sel (8|M0)               r18.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r12.0<1;1,0>:ud   0xB:uw             
(W)     mov (1|M0)               r8.1<1>:f     0x71594535:f                              
(f1.0)  sel (8|M0)               r19.0<1>:d    r2.7<0;1,0>:d     639175937:d              
(f0.0)  sel (8|M0)               r20.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.0   r26.0<1>:ud   r14.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f0.0   r28.0<1>:ud   r16.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.0   r32.0<1>:ud   r12.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r36.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r35.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted}
(f1.1)  sel (8|M0)               r21.0<1>:d    r8.1<0;1,0>:d     639175937:d               {F@1}
        shr (8|M0)               r10.0<1>:ud   r24.0<1;1,0>:ud   4:w              
        shl (8|M0)               r53.0<1>:d    r11.0<1;1,0>:d    3:w               {Compacted}
        bfn.0xD8 (8|M0)          r27.0<1>:ud   r26.0<1;0>:ud     r18.0<1;0>:ud     r3.0<1>:ud       {I@7} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r29.0<1>:ud   r28.0<1;0>:ud     r19.0<1;0>:ud     r4.0<1>:ud       {I@7} // s0&s1|~s0&s2
        cmp (8|M0)    (gt)f1.1   r30.0<1>:ud   r17.0<1;1,0>:ud   0x7:uw             
        bfn.0xD8 (8|M0)          r33.0<1>:ud   r32.0<1;0>:ud     r21.0<1;0>:ud     r13.0<1>:ud      {I@6} // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r3.0<1>:ud    r35.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    15:w               {Compacted,I@7}
        shr (8|M0)               r12.0<1>:ud   r24.0<1;1,0>:ud   20:w              
        bfn.0x78 (8|M0)          r4.0<1>:ud    r53.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        shl (8|M0)               r3.0<1>:d     r29.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@4}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r13.0<1;1,0>:ud   0x3:uw              {I@4}
        shl (8|M0)               r34.0<1>:d    r24.0<1;1,0>:d    3:w               {Compacted}
        bfn.0x78 (8|M0)          r16.0<1>:ud   r36.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        shr (8|M0)               r11.0<1>:ud   r24.0<1;1,0>:ud   12:w              
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r30.0<1;0>:ud     r20.0<1;0>:ud     r5.0<1>:ud       // s0&s1|~s0&s2
        and (8|M0)               r18.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted,I@7}
        shl (8|M0)               r4.0<1>:d     r33.0<1;1,0>:d    r4.0<1;1,0>:d    {Compacted,I@7}
        asr (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@7}
        bfn.0x78 (8|M0)          r14.0<1>:ud   r34.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        and (8|M0)               r17.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted,I@6}
        shl (8|M0)               r16.0<1>:d    r31.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@6}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r18.0<1;1,0>:ud   0x3:uw              {I@6}
        asr (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     24:w               {Compacted,I@6}
        mov (8|M0)               r5.0<2>:hf    r3.0<1;1,0>:d                    {I@6}
(f1.1)  sel (8|M0)               r3.0<1>:d     r8.0<0;1,0>:d     -1079142271:d               {F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r24.0<1;1,0>:ud   0x3FFFFFFF:ud             
        shl (8|M0)               r14.0<1>:d    r27.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@7}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r17.0<1;1,0>:ud   0x3:uw              {I@7}
        asr (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (8|M0)               r9.0<2>:hf    r4.0<1;1,0>:d                    {I@6}
        asr (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    24:w               {Compacted,I@3}
        mov (8|M0)               r42.0<2>:hf   r16.0<1;1,0>:d                   {I@2}
(f0.0)  sel (8|M0)               r4.0<1>:d     r8.0<0;1,0>:d     -1079142271:d               {F@2}
        mov (8|M0)               r42.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r17.0<1;1,0>:ud   0xB:uw             
(f1.1)  sel (8|M0)               r9.0<1>:d     r8.0<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r18.0<1;1,0>:ud   0xB:uw             
        mov (8|M0)               r41.0<2>:hf   r14.0<1;1,0>:d                   {I@6}
        mov (8|M0)               r41.1<2>:uw   r5.0<2;1,0>:uw                   {F@1}
(f1.0)  sel (8|M0)               r5.0<1>:d     r8.0<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r13.0<1;1,0>:ud   0xB:uw             
(f0.0)  sel (8|M0)               r16.0<1>:d    r8.1<0;1,0>:d     639175937:d              
(f1.1)  sel (8|M0)               r19.0<1>:d    r8.1<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f0.0   r21.0<1>:ud   r13.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.1   r27.0<1>:ud   r17.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r34.0<1>:d    r11.0<1;1,0>:d    3:w               {Compacted}
(f1.0)  sel (8|M0)               r14.0<1>:d    r8.1<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r24.0<1;1,0>:ud   0xBFFFFFFF:ud             
        shl (8|M0)               r33.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted}
        bfn.0xD8 (8|M0)          r26.0<1>:ud   r21.0<1;0>:ud     r14.0<1;0>:ud     r3.0<1>:ud       {I@3} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r28.0<1>:ud   r27.0<1;0>:ud     r16.0<1;0>:ud     r5.0<1>:ud       // s0&s1|~s0&s2
        shr (8|M0)               r10.0<1>:ud   r25.0<1;1,0>:ud   8:w              
        bfn.0x78 (8|M0)          r3.0<1>:ud    r34.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        cmp (8|M0)    (lt)f0.0   r31.0<1>:d    r24.0<1;1,0>:d    0:w               {Compacted}
        bfn.0x78 (8|M0)          r13.0<1>:ud   r33.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@6} // (~s0|~s1)^~s2
(f1.0)  sel (8|M0)               r20.0<1>:d    r8.1<0;1,0>:d     639175937:d              
        and (8|M0)               r17.0<1>:d    r10.0<1;1,0>:d    15:w               {Compacted,I@5}
        shl (8|M0)               r3.0<1>:d     r28.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@5}
        cmp (8|M0)    (gt)f1.0   r29.0<1>:ud   r18.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r35.0<1>:d    r12.0<1;1,0>:d    3:w               {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r24.0<1;1,0>:ud   25:w              
        shr (8|M0)               r11.0<1>:ud   r25.0<1;1,0>:ud   16:w              
        shl (8|M0)               r13.0<1>:d    r26.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@7}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0x3:uw              {I@7}
        asr (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@7}
        and (8|M0)               r16.0<1>:d    r25.0<1;1,0>:d    15:w               {Compacted}
        bfn.0xD8 (8|M0)          r32.0<1>:ud   r31.0<1;0>:ud     r20.0<1;0>:ud     r9.0<1>:ud       // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r14.0<1>:ud   r35.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        bfn.0xD8 (8|M0)          r30.0<1>:ud   r29.0<1;0>:ud     r19.0<1;0>:ud     r4.0<1>:ud       // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r5.0<1>:ud    acc0.0<1;0>:ud    r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               r18.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted,I@7}
        asr (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (8|M0)               r4.0<2>:hf    r3.0<1;1,0>:d                    {A@4}
        shr (8|M0)               r12.0<1>:ud   r25.0<1;1,0>:ud   24:w              
        shl (8|M0)               r14.0<1>:d    r30.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted}
        shl (8|M0)               r5.0<1>:d     r32.0<1;1,0>:d    r5.0<1;1,0>:d    {Compacted,I@5}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r18.0<1;1,0>:ud   0x3:uw              {I@5}
        mov (8|M0)               r49.0<2>:hf   r13.0<1;1,0>:d                   {I@5}
        mov (8|M0)               r49.1<2>:uw   r4.0<2;1,0>:uw                   {A@1}
(f1.1)  sel (8|M0)               r4.0<1>:d     r8.0<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r16.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r16.0<1;1,0>:ud   0x3:uw             
        asr (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    24:w               {Compacted,I@7}
        asr (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     24:w               {Compacted,I@7}
        and (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted}
        mov (8|M0)               r50.0<2>:hf   r14.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r9.0<2>:hf    r5.0<1;1,0>:d                    {I@2}
(f1.1)  sel (8|M0)               r14.0<1>:d    r8.1<0;1,0>:d     639175937:d               {F@2}
(f1.0)  sel (8|M0)               r5.0<1>:d     r8.0<0;1,0>:d     -1079142271:d               {F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r13.0<1;1,0>:ud   0xB:uw              {I@3}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r17.0<1;1,0>:ud   0xB:uw             
(f0.0)  sel (8|M0)               r3.0<1>:d     r8.0<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r13.0<1;1,0>:ud   0x3:uw             
(f1.1)  sel (8|M0)               r21.0<1>:d    r8.1<0;1,0>:d     639175937:d              
(f1.0)  sel (8|M0)               r19.0<1>:d    r8.1<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.1   r26.0<1>:ud   r16.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.0   r28.0<1>:ud   r17.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r35.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted}
        mov (8|M0)               r50.1<2>:uw   r9.0<2;1,0>:uw                  
(f0.0)  sel (8|M0)               r9.0<1>:d     r8.0<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r18.0<1;1,0>:ud   0xB:uw             
        shl (8|M0)               r34.0<1>:d    r25.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r36.0<1>:d    r11.0<1;1,0>:d    3:w               {Compacted}
        cmp (8|M0)    (gt)f1.1   r32.0<1>:ud   r13.0<1;1,0>:ud   0x7:uw             
        shr (8|M0)               r10.0<1>:ud   r25.0<1;1,0>:ud   4:w              
        bfn.0xD8 (8|M0)          r27.0<1>:ud   r26.0<1;0>:ud     r14.0<1;0>:ud     r3.0<1>:ud       {I@7} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r29.0<1>:ud   r28.0<1;0>:ud     r19.0<1;0>:ud     r4.0<1>:ud       {I@7} // s0&s1|~s0&s2
        shr (8|M0)               r11.0<1>:ud   r25.0<1;1,0>:ud   12:w              
        bfn.0x78 (8|M0)          r3.0<1>:ud    r35.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        shl (8|M0)               r53.0<1>:d    r12.0<1;1,0>:d    3:w               {Compacted}
        bfn.0x78 (8|M0)          r16.0<1>:ud   r34.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
(f0.0)  sel (8|M0)               r20.0<1>:d    r8.1<0;1,0>:d     639175937:d              
        and (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r17.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted,I@6}
        shl (8|M0)               r3.0<1>:d     r29.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@6}
        cmp (8|M0)    (gt)f0.0   r30.0<1>:ud   r18.0<1;1,0>:ud   0x7:uw             
        bfn.0xD8 (8|M0)          r33.0<1>:ud   r32.0<1;0>:ud     r21.0<1;0>:ud     r9.0<1>:ud       // s0&s1|~s0&s2
        shr (8|M0)               r12.0<1>:ud   r25.0<1;1,0>:ud   20:w              
        bfn.0x78 (8|M0)          r4.0<1>:ud    r53.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        shl (8|M0)               r16.0<1>:d    r27.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@7}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r13.0<1;1,0>:ud   0x3:uw              {I@7}
        asr (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@7}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r17.0<1;1,0>:ud   0x3:uw             
        bfn.0x78 (8|M0)          r14.0<1>:ud   r36.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r30.0<1;0>:ud     r20.0<1;0>:ud     r5.0<1>:ud       {I@7} // s0&s1|~s0&s2
        and (8|M0)               r18.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted,I@7}
        shl (8|M0)               r4.0<1>:d     r33.0<1;1,0>:d    r4.0<1;1,0>:d    {Compacted,I@7}
        asr (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (8|M0)               r5.0<2>:hf    r3.0<1;1,0>:d                    {A@4}
        shl (8|M0)               r14.0<1>:d    r31.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r18.0<1;1,0>:ud   0x3:uw              {I@4}
        asr (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     24:w               {Compacted,I@4}
        mov (8|M0)               r43.0<2>:hf   r16.0<1;1,0>:d                   {I@4}
(f1.0)  sel (8|M0)               r3.0<1>:d     r8.0<0;1,0>:d     -1079142271:d               {F@2}
        mov (8|M0)               r43.1<2>:uw   r5.0<2;1,0>:uw                   {F@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r25.0<1;1,0>:ud   0x3FFFFFFF:ud             
(f0.0)  sel (8|M0)               r5.0<1>:d     r8.0<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r13.0<1;1,0>:ud   0xB:uw             
        asr (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (8|M0)               r9.0<2>:hf    r4.0<1;1,0>:d                    {I@7}
        mov (8|M0)               r44.0<2>:hf   r14.0<1;1,0>:d                   {I@1}
(f1.1)  sel (8|M0)               r4.0<1>:d     r8.0<0;1,0>:d     -1079142271:d               {F@2}
        mov (8|M0)               r44.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
(f0.0)  sel (8|M0)               r14.0<1>:d    r8.1<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0xB:uw             
(f1.0)  sel (8|M0)               r9.0<1>:d     r8.0<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r25.0<1;1,0>:ud   0xBFFFFFFF:ud             
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r18.0<1;1,0>:ud   0xB:uw             
(f1.1)  sel (8|M0)               r16.0<1>:d    r8.1<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.1   r29.0<1>:ud   r18.0<1;1,0>:ud   0x7:uw             
(f0.0)  sel (8|M0)               r20.0<1>:d    r8.1<0;1,0>:d     639175937:d              
(f1.0)  sel (8|M0)               r19.0<1>:d    r8.1<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f0.0   r27.0<1>:ud   r17.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.0   r21.0<1>:ud   r13.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (lt)f1.0   r31.0<1>:d    r25.0<1;1,0>:d    0:w              
        shl (8|M0)               r34.0<1>:d    r11.0<1;1,0>:d    3:w               {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r25.0<1;1,0>:ud   25:w              
        bfn.0xD8 (8|M0)          r30.0<1>:ud   r29.0<1;0>:ud     r19.0<1;0>:ud     r4.0<1>:ud       {I@6} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r28.0<1>:ud   r27.0<1;0>:ud     r16.0<1;0>:ud     r5.0<1>:ud       {I@6} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r26.0<1>:ud   r21.0<1;0>:ud     r14.0<1;0>:ud     r3.0<1>:ud       {I@6} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r32.0<1>:ud   r31.0<1;0>:ud     r20.0<1;0>:ud     r9.0<1>:ud       {I@6} // s0&s1|~s0&s2
        sync.nop                             null                             {Compacted,A@1}
// Matrix engine: first column tile, values 0-15.
        dpas.8x8 (8|M0)          r16:f         null:f            r37:hf            r70.0:hf         {$11}
        shl (8|M0)               r35.0<1>:d    r12.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r33.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted}
        bfn.0x78 (8|M0)          r5.0<1>:ud    acc0.0<1;0>:ud    r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        bfn.0x78 (8|M0)          r3.0<1>:ud    r34.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        bfn.0x78 (8|M0)          r14.0<1>:ud   r35.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@4} // (~s0|~s1)^~s2
        bfn.0x78 (8|M0)          r13.0<1>:ud   r33.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@4} // (~s0|~s1)^~s2
        shl (8|M0)               r5.0<1>:d     r32.0<1;1,0>:d    r5.0<1;1,0>:d    {Compacted,I@4}
        shl (8|M0)               r3.0<1>:d     r28.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@4}
        shl (8|M0)               r14.0<1>:d    r30.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@4}
        shl (8|M0)               r13.0<1>:d    r26.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@4}
        asr (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     24:w               {Compacted,I@4}
        asr (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@4}
        mov (8|M0)               r10.0<1>:d    r6.0<2;1,0>:uw                   {$5.dst}
        asr (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    24:w               {Compacted,I@5}
        asr (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    24:w               {Compacted,I@5}
        mov (8|M0)               r8.0<2>:hf    r5.0<1;1,0>:d                    {I@5}
        mov (8|M0)               r4.0<2>:hf    r3.0<1;1,0>:d                    {I@4}
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   r79.3<0;1,0>:d   {I@3}
        mov (8|M0)               r52.0<2>:hf   r14.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r51.0<2>:hf   r13.0<1;1,0>:d                   {I@2}
        mov (8|M0)               r52.1<2>:uw   r8.0<2;1,0>:uw                   {A@2}
        mov (8|M0)               r51.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,I@2}
// Matrix engine: first column tile, values 16-31, accumulated.
        dpas.8x8 (8|M0)          r16:f         r16:f             r45:hf            r62.0:hf         {$11}
        shr (8|M0)               acc0.0<1>:ud  r15.0<1;1,0>:ud   r79.4<0;1,0>:d   {$9.dst}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@2}
        mov (8|M0)               r4.0<1>:uw    r7.0<2;1,0>:uw                   {$3.dst}
        bfn.0xF8 (8|M0)          r10.0<1>:ud   acc0.0<1;0>:ud    r80.4<0;0>:ud     r10.0<1>:ud      {I@2} // s0&s1|s2
        mov (8|M0)               acc0.0<1>:f   r4.0<1;1,0>:hf                   {A@1}
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    -32:w               {Compacted}
        mov (8|M0)               r3.0<1>:f     r10.0<1;1,0>:d                   {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@1}
        mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     acc0.0<1;0>:f     r16.0<1>:f       {Compacted,$11.dst}
        mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               r97.0<1>:f    r97.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r96.0<1>:f    r96.0<1;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
(~f0.1) goto (8|M0)                          L20656                  L20656                
L14312:
        addc (8|M0)              r3.0<1>:ud    r109.0<0;1,0>:ud  r106.0<1;1,0>:ud {AccWrEn,Compacted,A@1}
(W)     mov (1|M0)               r2.6<1>:f     0xF6EADDCF:f                              
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r79.5<0;0>:ud     r105.0<1>:ud    
        addc (8|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    0x2:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r3.0<1;1,0>:ud    0x4:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@5}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r3.0<1;1,0>:ud    0x8:ud              {AccWrEn,Compacted}
// Load the weight block's f16 d or high scale bits, 16 bits per lane (the lane's row).
        send.ugm (8|M0)          r5       r6      null:0  0x0            0x04100B80           {A@3,$13} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud  r4.0<1;1,0>:ud  
        sync.nop                             null                             {Compacted,$13.src}
        addc (8|M0)              r6.0<1>:ud    r18.0<1;1,0>:ud   r79.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M0)               r20.1<2>:ud   r7.0<1;1,0>:ud    r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r20.0<2>:d    r6.0<1;1,0>:d                   
// Load the weight block's f16 d or high scale bits, 16 bits per lane (the lane's row).
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04100B80           {A@3,$15} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load the lane's 16 bytes of nibbles of the sub-block.
        send.ugm (8|M0)          r22      r20     null:0  0x0            0x04403580           {A@1,$1} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r16.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r16.0<2>:d    r13.0<1;1,0>:d                  
(W)     mov (1|M0)               r2.7<1>:f     0x71594535:f                              
// Load the block's low scale bits, one dword per lane.
        send.ugm (8|M0)          r15      r16     null:0  0x0            0x04100580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$1.dst}
        shr (8|M0)               r10.0<1>:ud   r22.0<1;1,0>:ud   24:w               {$15.src}
        and (8|M0)               r11.0<1>:d    r22.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r4.0<1>:d     r10.0<1;1,0>:d    15:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r22.0<1;1,0>:ud   8:w              
        shr (8|M0)               r9.0<1>:ud    r22.0<1;1,0>:ud   16:w              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0x3:uw              {I@4}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r4.0<1;1,0>:ud    0x3:uw              {I@4}
        and (8|M0)               r13.0<1>:d    r8.0<1;1,0>:d     15:w               {Compacted,I@4}
        and (8|M0)               r3.0<1>:d     r9.0<1;1,0>:d     15:w               {Compacted,I@4}
(f1.0)  sel (8|M0)               r14.0<1>:d    r2.6<0;1,0>:d     -1079142271:d               {F@2}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r13.0<1;1,0>:ud   0x3:uw              {I@3}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    0x3:uw              {I@3}
(f0.0)  sel (8|M0)               r16.0<1>:d    r2.6<0;1,0>:d     -1079142271:d               {$3.src}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r11.0<1;1,0>:ud   0xB:uw             
(f1.1)  sel (8|M0)               r6.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
(f1.0)  sel (8|M0)               r7.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r13.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r3.0<1;1,0>:ud    0xB:uw             
(f0.0)  sel (8|M0)               r17.0<1>:d    r2.7<0;1,0>:d     639175937:d               {F@1}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r4.0<1;1,0>:ud    0xB:uw             
(f1.1)  sel (8|M0)               r18.0<1>:d    r2.7<0;1,0>:d     639175937:d              
(f1.0)  sel (8|M0)               r19.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.1   r27.0<1>:ud   r13.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.0   r29.0<1>:ud   r3.0<1;1,0>:ud    0x7:uw             
(f0.0)  sel (8|M0)               r20.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f0.0   r21.0<1>:ud   r11.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r34.0<1>:d    r8.0<1;1,0>:d     3:w               {Compacted}
        cmp (8|M0)    (gt)f0.0   r31.0<1>:ud   r4.0<1;1,0>:ud    0x7:uw             
        shl (8|M0)               r33.0<1>:d    r22.0<1;1,0>:d    3:w               {Compacted}
        bfn.0xD8 (8|M0)          r28.0<1>:ud   r27.0<1;0>:ud     r18.0<1;0>:ud     r6.0<1>:ud       {I@7} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r30.0<1>:ud   r29.0<1;0>:ud     r19.0<1;0>:ud     r7.0<1>:ud       {I@7} // s0&s1|~s0&s2
        shr (8|M0)               r8.0<1>:ud    r22.0<1;1,0>:ud   12:w              
        bfn.0xD8 (8|M0)          r26.0<1>:ud   r21.0<1;0>:ud     r17.0<1;0>:ud     r14.0<1>:ud      {I@7} // s0&s1|~s0&s2
        shr (8|M0)               r7.0<1>:ud    r22.0<1;1,0>:ud   4:w              
        bfn.0x78 (8|M0)          r14.0<1>:ud   r34.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        shl (8|M0)               r36.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted}
        bfn.0x78 (8|M0)          r11.0<1>:ud   r33.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        bfn.0xD8 (8|M0)          r32.0<1>:ud   r31.0<1;0>:ud     r20.0<1;0>:ud     r16.0<1>:ud      // s0&s1|~s0&s2
        shl (8|M0)               r14.0<1>:d    r28.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@4}
        and (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     15:w               {Compacted}
        and (8|M0)               r16.0<1>:d    r8.0<1;1,0>:d     15:w               {Compacted}
        shl (8|M0)               r35.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted}
        shl (8|M0)               r11.0<1>:d    r26.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@6}
        asr (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    24:w               {Compacted,I@5}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0x3:uw              {I@5}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r16.0<1;1,0>:ud   0x3:uw              {I@5}
        bfn.0x78 (8|M0)          r6.0<1>:ud    r36.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        shr (8|M0)               r9.0<1>:ud    r22.0<1;1,0>:ud   20:w              
        bfn.0x78 (8|M0)          r13.0<1>:ud   r35.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        asr (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (8|M0)               r3.0<2>:hf    r14.0<1;1,0>:d                   {I@7}
        shl (8|M0)               r6.0<1>:d     r32.0<1;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@4}
        and (8|M0)               r17.0<1>:d    r9.0<1;1,0>:d     15:w               {Compacted,I@4}
        shl (8|M0)               r13.0<1>:d    r30.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@4}
        mov (8|M0)               r37.0<2>:hf   r11.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r37.1<2>:uw   r3.0<2;1,0>:uw                   {A@1}
(f1.1)  sel (8|M0)               r11.0<1>:d    r2.6<0;1,0>:d     -1079142271:d              
(f1.0)  sel (8|M0)               r3.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r22.0<1;1,0>:ud   0x3FFFFFFF:ud             
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0xB:uw             
        asr (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@7}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r17.0<1;1,0>:ud   0x3:uw              {I@7}
        asr (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (8|M0)               r4.0<2>:hf    r6.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r38.0<2>:hf   r13.0<1;1,0>:d                   {I@1}
(f1.1)  sel (8|M0)               r6.0<1>:d     r2.6<0;1,0>:d     -1079142271:d               {F@2}
(f1.0)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     639175937:d               {F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r22.0<1;1,0>:ud   0xBFFFFFFF:ud             
        mov (8|M0)               r38.1<2>:uw   r4.0<2;1,0>:uw                  
(f0.0)  sel (8|M0)               r4.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r16.0<1;1,0>:ud   0xB:uw             
(f1.1)  sel (8|M0)               r18.0<1>:d    r2.7<0;1,0>:d     639175937:d              
(f1.0)  sel (8|M0)               r19.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.1   r20.0<1>:ud   r10.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.0   r26.0<1>:ud   r16.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r33.0<1>:d    r8.0<1;1,0>:d     3:w               {Compacted}
        shl (8|M0)               r32.0<1>:d    r7.0<1;1,0>:d     3:w               {Compacted}
(f0.0)  sel (8|M0)               r14.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        cmp (8|M0)    (lt)f1.1   r30.0<1>:d    r22.0<1;1,0>:d    0:w              
        bfn.0xD8 (8|M0)          r21.0<1>:ud   r20.0<1;0>:ud     r13.0<1;0>:ud     r11.0<1>:ud      {I@6} // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r10.0<1>:ud   r32.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@4} // (~s0|~s1)^~s2
        bfn.0xD8 (8|M0)          r27.0<1>:ud   r26.0<1;0>:ud     r14.0<1;0>:ud     r3.0<1>:ud       {I@4} // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r11.0<1>:ud   r33.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        shr (8|M0)               acc0.0<1>:ud  r22.0<1;1,0>:ud   25:w              
        cmp (8|M0)    (gt)f0.0   r28.0<1>:ud   r17.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r10.0<1>:d    r21.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@5}
        and (8|M0)               r14.0<1>:d    r23.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r11.0<1>:d    r27.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@5}
        shl (8|M0)               r34.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r23.0<1;1,0>:ud   16:w              
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r30.0<1;0>:ud     r19.0<1;0>:ud     r6.0<1>:ud       // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r3.0<1>:ud    acc0.0<1;0>:ud    r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        asr (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    24:w               {Compacted,I@7}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r14.0<1;1,0>:ud   0x3:uw              {I@7}
        asr (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    24:w               {Compacted,I@7}
        shr (8|M0)               r9.0<1>:ud    r23.0<1;1,0>:ud   24:w              
        shr (8|M0)               r7.0<1>:ud    r23.0<1;1,0>:ud   8:w              
        bfn.0xD8 (8|M0)          r29.0<1>:ud   r28.0<1;0>:ud     r18.0<1;0>:ud     r4.0<1>:ud       // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r13.0<1>:ud   r34.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        and (8|M0)               r17.0<1>:d    r8.0<1;1,0>:d     15:w               {Compacted,I@7}
        shl (8|M0)               r3.0<1>:d     r31.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@7}
        mov (8|M0)               r45.0<2>:hf   r10.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r4.0<2>:hf    r11.0<1;1,0>:d                   {A@4}
        and (8|M0)               r10.0<1>:d    r9.0<1;1,0>:d     15:w               {Compacted,F@2}
        and (8|M0)               r16.0<1>:d    r7.0<1;1,0>:d     15:w               {Compacted}
        shl (8|M0)               r13.0<1>:d    r29.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@5}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r17.0<1;1,0>:ud   0x3:uw              {I@5}
        asr (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@5}
        mov (8|M0)               r45.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
(f0.0)  sel (8|M0)               r4.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r10.0<1;1,0>:ud   0x3:uw              {I@7}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r16.0<1;1,0>:ud   0x3:uw              {I@7}
        asr (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (8|M0)               r6.0<2>:hf    r3.0<1;1,0>:d                    {I@6}
        mov (8|M0)               r46.0<2>:hf   r13.0<1;1,0>:d                   {I@1}
(f0.0)  sel (8|M0)               r11.0<1>:d    r2.6<0;1,0>:d     -1079142271:d              
        mov (8|M0)               r46.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r17.0<1;1,0>:ud   0xB:uw             
(f1.0)  sel (8|M0)               r6.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r16.0<1;1,0>:ud   0xB:uw             
(f1.1)  sel (8|M0)               r3.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r14.0<1;1,0>:ud   0xB:uw             
(f0.0)  sel (8|M0)               r19.0<1>:d    r2.7<0;1,0>:d     639175937:d              
(f1.0)  sel (8|M0)               r18.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f0.0   r27.0<1>:ud   r16.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.0   r21.0<1>:ud   r14.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r34.0<1>:d    r7.0<1;1,0>:d     3:w               {Compacted}
(f1.1)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0xB:uw             
        shl (8|M0)               r33.0<1>:d    r23.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r36.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted}
        bfn.0xD8 (8|M0)          r28.0<1>:ud   r27.0<1;0>:ud     r18.0<1;0>:ud     r3.0<1>:ud       {I@7} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r26.0<1>:ud   r21.0<1;0>:ud     r13.0<1;0>:ud     r4.0<1>:ud       {I@5} // s0&s1|~s0&s2
        shr (8|M0)               r9.0<1>:ud    r23.0<1;1,0>:ud   12:w              
        bfn.0x78 (8|M0)          r4.0<1>:ud    r34.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        cmp (8|M0)    (gt)f1.0   r31.0<1>:ud   r10.0<1;1,0>:ud   0x7:uw             
        bfn.0x78 (8|M0)          r14.0<1>:ud   r33.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
(f1.1)  sel (8|M0)               r20.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        and (8|M0)               r16.0<1>:d    r9.0<1;1,0>:d     15:w               {Compacted,I@5}
        shl (8|M0)               r4.0<1>:d     r28.0<1;1,0>:d    r4.0<1;1,0>:d    {Compacted,I@5}
        cmp (8|M0)    (gt)f1.1   r29.0<1>:ud   r17.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r35.0<1>:d    r8.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r10.0<1>:ud   r23.0<1;1,0>:ud   20:w              
        shl (8|M0)               r14.0<1>:d    r26.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@7}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r16.0<1;1,0>:ud   0x3:uw              {I@6}
        asr (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     24:w               {Compacted,I@6}
        shr (8|M0)               r8.0<1>:ud    r23.0<1;1,0>:ud   4:w              
        bfn.0x78 (8|M0)          r3.0<1>:ud    r36.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        bfn.0xD8 (8|M0)          r32.0<1>:ud   r31.0<1;0>:ud     r20.0<1;0>:ud     r11.0<1>:ud      // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r13.0<1>:ud   r35.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        bfn.0xD8 (8|M0)          r30.0<1>:ud   r29.0<1;0>:ud     r19.0<1;0>:ud     r6.0<1>:ud       // s0&s1|~s0&s2
        and (8|M0)               r17.0<1>:d    r10.0<1;1,0>:d    15:w               {Compacted,I@7}
        asr (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    24:w               {Compacted,I@7}
        and (8|M0)               r11.0<1>:d    r8.0<1;1,0>:d     15:w               {Compacted,I@7}
        mov (8|M0)               r6.0<2>:hf    r4.0<1;1,0>:d                    {I@4}
        shl (8|M0)               r3.0<1>:d     r32.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted}
        shl (8|M0)               r13.0<1>:d    r30.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0x3:uw              {I@5}
        mov (8|M0)               r39.0<2>:hf   r14.0<1;1,0>:d                   {I@5}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0x3:uw              {I@4}
        mov (8|M0)               r39.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
(f0.0)  sel (8|M0)               r6.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r11.0<1;1,0>:ud   0xB:uw             
        asr (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@7}
        asr (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    24:w               {Compacted,I@7}
(f1.0)  sel (8|M0)               r4.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        mov (8|M0)               r7.0<2>:hf    r3.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r40.0<2>:hf   r13.0<1;1,0>:d                   {I@2}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r23.0<1;1,0>:ud   0x3FFFFFFF:ud             
(f1.1)  sel (8|M0)               r3.0<1>:d     r2.6<0;1,0>:d     -1079142271:d               {F@2}
(f0.0)  sel (8|M0)               r13.0<1>:d    r2.7<0;1,0>:d     639175937:d               {F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r16.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r23.0<1;1,0>:ud   0xBFFFFFFF:ud             
        mov (8|M0)               r40.1<2>:uw   r7.0<2;1,0>:uw                  
(f1.0)  sel (8|M0)               r7.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
(f1.1)  sel (8|M0)               r14.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r17.0<1;1,0>:ud   0xB:uw             
(f0.0)  sel (8|M0)               r19.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.1   r26.0<1>:ud   r16.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f0.0   r20.0<1>:ud   r11.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r33.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted}
        shl (8|M0)               r32.0<1>:d    r8.0<1;1,0>:d     3:w               {Compacted}
        cmp (8|M0)    (lt)f0.0   r30.0<1>:d    r23.0<1;1,0>:d    0:w               {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r23.0<1;1,0>:ud   25:w              
(f1.0)  sel (8|M0)               r18.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        bfn.0xD8 (8|M0)          r27.0<1>:ud   r26.0<1;0>:ud     r14.0<1;0>:ud     r6.0<1>:ud       {I@7} // s0&s1|~s0&s2
        shr (8|M0)               r8.0<1>:ud    r24.0<1;1,0>:ud   8:w              
        bfn.0xD8 (8|M0)          r21.0<1>:ud   r20.0<1;0>:ud     r13.0<1;0>:ud     r4.0<1>:ud       {I@7} // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r11.0<1>:ud   r32.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        cmp (8|M0)    (gt)f1.0   r28.0<1>:ud   r17.0<1;1,0>:ud   0x7:uw             
        bfn.0x78 (8|M0)          r4.0<1>:ud    r33.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        shl (8|M0)               r34.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted}
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r30.0<1;0>:ud     r19.0<1;0>:ud     r7.0<1>:ud       {I@7} // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r6.0<1>:ud    acc0.0<1;0>:ud    r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        and (8|M0)               r14.0<1>:d    r24.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r16.0<1>:d    r8.0<1;1,0>:d     15:w               {Compacted,I@7}
        shl (8|M0)               r11.0<1>:d    r21.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@7}
        shl (8|M0)               r4.0<1>:d     r27.0<1;1,0>:d    r4.0<1;1,0>:d    {Compacted,I@7}
        shr (8|M0)               r10.0<1>:ud   r24.0<1;1,0>:ud   24:w              
        bfn.0xD8 (8|M0)          r29.0<1>:ud   r28.0<1;0>:ud     r18.0<1;0>:ud     r3.0<1>:ud       // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r13.0<1>:ud   r34.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        shl (8|M0)               r6.0<1>:d     r31.0<1;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@7}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r14.0<1;1,0>:ud   0x3:uw              {I@7}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r16.0<1;1,0>:ud   0x3:uw              {I@7}
        asr (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    24:w               {Compacted,I@7}
        asr (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     24:w               {Compacted,I@7}
        shl (8|M0)               r13.0<1>:d    r29.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@6}
        asr (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@6}
        mov (8|M0)               r47.0<2>:hf   r11.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r3.0<2>:hf    r4.0<1;1,0>:d                    {I@3}
        and (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    15:w               {Compacted,F@2}
        asr (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    24:w               {Compacted,I@3}
        mov (8|M0)               r7.0<2>:hf    r6.0<1;1,0>:d                    {I@3}
(f1.0)  sel (8|M0)               r4.0<1>:d     r2.6<0;1,0>:d     -1079142271:d               {F@2}
        mov (8|M0)               r47.1<2>:uw   r3.0<2;1,0>:uw                  
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r16.0<1;1,0>:ud   0xB:uw             
(f1.1)  sel (8|M0)               r3.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r11.0<1;1,0>:ud   0x3:uw              {I@6}
        shr (8|M0)               r9.0<1>:ud    r24.0<1;1,0>:ud   16:w              
        mov (8|M0)               r48.0<2>:hf   r13.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r48.1<2>:uw   r7.0<2;1,0>:uw                   {A@1}
(W)     mov (1|M0)               r7.0<1>:f     0xF6EADDCF:f                               {I@1}
(f1.0)  sel (8|M0)               r19.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        and (8|M0)               r17.0<1>:d    r9.0<1;1,0>:d     15:w               {Compacted}
(f1.1)  sel (8|M0)               r13.0<1>:d    r7.0<0;1,0>:d     -1079142271:d               {F@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r14.0<1;1,0>:ud   0xB:uw             
(W)     mov (1|M0)               r7.1<1>:f     0x71594535:f                              
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r17.0<1;1,0>:ud   0x3:uw              {I@4}
(f1.0)  sel (8|M0)               r21.0<1>:d    r7.1<0;1,0>:d     639175937:d               {F@1}
(f1.1)  sel (8|M0)               r18.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.0   r28.0<1>:ud   r16.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.1   r26.0<1>:ud   r14.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r35.0<1>:d    r8.0<1;1,0>:d     3:w               {Compacted}
(f0.0)  sel (8|M0)               r6.0<1>:d     r2.6<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r17.0<1;1,0>:ud   0xB:uw             
        shl (8|M0)               r53.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r34.0<1>:d    r24.0<1;1,0>:d    3:w               {Compacted}
        bfn.0xD8 (8|M0)          r29.0<1>:ud   r28.0<1;0>:ud     r19.0<1;0>:ud     r4.0<1>:ud       {I@7} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r27.0<1>:ud   r26.0<1;0>:ud     r18.0<1;0>:ud     r3.0<1>:ud       {I@7} // s0&s1|~s0&s2
        shr (8|M0)               r10.0<1>:ud   r24.0<1;1,0>:ud   12:w              
        bfn.0x78 (8|M0)          r3.0<1>:ud    r35.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        cmp (8|M0)    (gt)f1.1   r32.0<1>:ud   r11.0<1;1,0>:ud   0x7:uw             
(f0.0)  sel (8|M0)               r20.0<1>:d    r2.7<0;1,0>:d     639175937:d              
        bfn.0x78 (8|M0)          r14.0<1>:ud   r34.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        shl (8|M0)               r3.0<1>:d     r29.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@4}
        cmp (8|M0)    (gt)f0.0   r30.0<1>:ud   r17.0<1;1,0>:ud   0x7:uw             
        and (8|M0)               r17.0<1>:d    r10.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r36.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted}
        shr (8|M0)               r11.0<1>:ud   r24.0<1;1,0>:ud   20:w              
        shl (8|M0)               r14.0<1>:d    r27.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@6}
        asr (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@6}
        shr (8|M0)               r9.0<1>:ud    r24.0<1;1,0>:ud   4:w              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r17.0<1;1,0>:ud   0x3:uw              {I@6}
        bfn.0x78 (8|M0)          r4.0<1>:ud    r53.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        bfn.0xD8 (8|M0)          r33.0<1>:ud   r32.0<1;0>:ud     r21.0<1;0>:ud     r13.0<1>:ud      // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r30.0<1;0>:ud     r20.0<1;0>:ud     r6.0<1>:ud       // s0&s1|~s0&s2
        and (8|M0)               r18.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted,I@7}
        asr (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    24:w               {Compacted,I@7}
        and (8|M0)               r13.0<1>:d    r9.0<1;1,0>:d     15:w               {Compacted,I@7}
        mov (8|M0)               r6.0<2>:hf    r3.0<1;1,0>:d                    {I@4}
        shl (8|M0)               r4.0<1>:d     r33.0<1;1,0>:d    r4.0<1;1,0>:d    {Compacted}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r18.0<1;1,0>:ud   0x3:uw              {I@4}
        mov (8|M0)               r41.0<2>:hf   r14.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r41.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
(f1.0)  sel (8|M0)               r6.0<1>:d     r7.0<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r13.0<1;1,0>:ud   0xB:uw              {I@5}
        bfn.0x78 (8|M0)          r16.0<1>:ud   r36.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r13.0<1;1,0>:ud   0x3:uw             
        asr (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     24:w               {Compacted,I@7}
        shl (8|M0)               r16.0<1>:d    r31.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@3}
(f1.0)  sel (8|M0)               r14.0<1>:d    r7.1<0;1,0>:d     639175937:d              
        mov (8|M0)               r8.0<2>:hf    r4.0<1;1,0>:d                    {I@3}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r24.0<1;1,0>:ud   0xBFFFFFFF:ud             
(f0.0)  sel (8|M0)               r4.0<1>:d     r7.0<0;1,0>:d     -1079142271:d               {F@1}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r17.0<1;1,0>:ud   0xB:uw             
        asr (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    24:w               {Compacted,I@5}
(f1.1)  sel (8|M0)               r3.0<1>:d     r7.0<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r24.0<1;1,0>:ud   0x3FFFFFFF:ud             
(f1.0)  sel (8|M0)               r20.0<1>:d    r7.1<0;1,0>:d     639175937:d              
        mov (8|M0)               r42.0<2>:hf   r16.0<1;1,0>:d                   {I@4}
        cmp (8|M0)    (gt)f1.0   r21.0<1>:ud   r13.0<1;1,0>:ud   0x7:uw             
(f0.0)  sel (8|M0)               r16.0<1>:d    r7.1<0;1,0>:d     639175937:d               {F@1}
        cmp (8|M0)    (gt)f0.0   r27.0<1>:ud   r17.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r34.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r33.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted}
        mov (8|M0)               r42.1<2>:uw   r8.0<2;1,0>:uw                  
(f1.1)  sel (8|M0)               r8.0<1>:d     r7.0<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r18.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (lt)f1.0   r31.0<1>:d    r24.0<1;1,0>:d    0:w              
        bfn.0xD8 (8|M0)          r26.0<1>:ud   r21.0<1;0>:ud     r14.0<1;0>:ud     r3.0<1>:ud       {I@7} // s0&s1|~s0&s2
        shr (8|M0)               r9.0<1>:ud    r25.0<1;1,0>:ud   8:w              
        bfn.0xD8 (8|M0)          r28.0<1>:ud   r27.0<1;0>:ud     r16.0<1;0>:ud     r6.0<1>:ud       {I@7} // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r13.0<1>:ud   r33.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        bfn.0x78 (8|M0)          r3.0<1>:ud    r34.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        shr (8|M0)               acc0.0<1>:ud  r24.0<1;1,0>:ud   25:w              
(f1.1)  sel (8|M0)               r19.0<1>:d    r7.1<0;1,0>:d     639175937:d              
        and (8|M0)               r16.0<1>:d    r25.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r17.0<1>:d    r9.0<1;1,0>:d     15:w               {Compacted,I@7}
        shl (8|M0)               r13.0<1>:d    r26.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@6}
        shl (8|M0)               r3.0<1>:d     r28.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@6}
        cmp (8|M0)    (gt)f1.1   r29.0<1>:ud   r18.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r35.0<1>:d    r11.0<1;1,0>:d    3:w               {Compacted}
        bfn.0xD8 (8|M0)          r32.0<1>:ud   r31.0<1;0>:ud     r20.0<1;0>:ud     r8.0<1>:ud       // s0&s1|~s0&s2
        bfn.0x78 (8|M0)          r6.0<1>:ud    acc0.0<1;0>:ud    r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r16.0<1;1,0>:ud   0x3:uw              {I@7}
        asr (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    24:w               {Compacted,I@7}
        asr (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@7}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0x3:uw             
        shr (8|M0)               r11.0<1>:ud   r25.0<1;1,0>:ud   24:w              
        shr (8|M0)               r10.0<1>:ud   r25.0<1;1,0>:ud   16:w              
        bfn.0x78 (8|M0)          r14.0<1>:ud   r35.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        bfn.0xD8 (8|M0)          r30.0<1>:ud   r29.0<1;0>:ud     r19.0<1;0>:ud     r4.0<1>:ud       // s0&s1|~s0&s2
        shl (8|M0)               r6.0<1>:d     r32.0<1;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@7}
        mov (8|M0)               r49.0<2>:hf   r13.0<1;1,0>:d                   {I@7}
        mov (8|M0)               r4.0<2>:hf    r3.0<1;1,0>:d                    {A@2}
        and (8|M0)               r13.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted,F@2}
        and (8|M0)               r18.0<1>:d    r10.0<1;1,0>:d    15:w               {Compacted}
        shl (8|M0)               r14.0<1>:d    r30.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted}
        asr (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@4}
(f0.0)  sel (8|M0)               r3.0<1>:d     r7.0<0;1,0>:d     -1079142271:d               {F@1}
        mov (8|M0)               r49.1<2>:uw   r4.0<2;1,0>:uw                  
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r13.0<1;1,0>:ud   0x3:uw              {I@6}
(f1.1)  sel (8|M0)               r4.0<1>:d     r7.0<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r16.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r18.0<1;1,0>:ud   0x3:uw              {I@7}
        asr (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (8|M0)               r8.0<2>:hf    r6.0<1;1,0>:d                    {I@7}
        mov (8|M0)               r50.0<2>:hf   r14.0<1;1,0>:d                   {I@1}
        mov (8|M0)               r50.1<2>:uw   r8.0<2;1,0>:uw                   {A@1}
(f1.1)  sel (8|M0)               r14.0<1>:d    r7.1<0;1,0>:d     639175937:d              
(f0.0)  sel (8|M0)               r8.0<1>:d     r7.0<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r13.0<1;1,0>:ud   0xB:uw             
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r18.0<1;1,0>:ud   0xB:uw             
(f1.0)  sel (8|M0)               r6.0<1>:d     r7.0<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r17.0<1;1,0>:ud   0xB:uw             
(f1.1)  sel (8|M0)               r21.0<1>:d    r7.1<0;1,0>:d     639175937:d              
(f0.0)  sel (8|M0)               r20.0<1>:d    r7.1<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.1   r28.0<1>:ud   r17.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f0.0   r26.0<1>:ud   r16.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r35.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted}
(f1.0)  sel (8|M0)               r19.0<1>:d    r7.1<0;1,0>:d     639175937:d              
        shl (8|M0)               r34.0<1>:d    r25.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r36.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted}
        cmp (8|M0)    (gt)f0.0   r32.0<1>:ud   r13.0<1;1,0>:ud   0x7:uw             
        shr (8|M0)               r9.0<1>:ud    r25.0<1;1,0>:ud   4:w              
        bfn.0xD8 (8|M0)          r27.0<1>:ud   r26.0<1;0>:ud     r14.0<1;0>:ud     r3.0<1>:ud       {I@7} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r29.0<1>:ud   r28.0<1;0>:ud     r19.0<1;0>:ud     r4.0<1>:ud       {I@6} // s0&s1|~s0&s2
        shr (8|M0)               r10.0<1>:ud   r25.0<1;1,0>:ud   12:w              
        bfn.0x78 (8|M0)          r3.0<1>:ud    r35.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        shl (8|M0)               r53.0<1>:d    r11.0<1;1,0>:d    3:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   r30.0<1>:ud   r18.0<1;1,0>:ud   0x7:uw             
        bfn.0x78 (8|M0)          r16.0<1>:ud   r34.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        and (8|M0)               r13.0<1>:d    r9.0<1;1,0>:d     15:w               {Compacted,I@7}
        and (8|M0)               r17.0<1>:d    r10.0<1;1,0>:d    15:w               {Compacted,I@6}
        shl (8|M0)               r3.0<1>:d     r29.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@6}
        bfn.0xD8 (8|M0)          r33.0<1>:ud   r32.0<1;0>:ud     r21.0<1;0>:ud     r8.0<1>:ud       // s0&s1|~s0&s2
        shr (8|M0)               r11.0<1>:ud   r25.0<1;1,0>:ud   20:w              
        bfn.0x78 (8|M0)          r4.0<1>:ud    r53.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@7} // (~s0|~s1)^~s2
        shl (8|M0)               r16.0<1>:d    r27.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@7}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r13.0<1;1,0>:ud   0x3:uw              {I@7}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r17.0<1;1,0>:ud   0x3:uw              {I@7}
        asr (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@7}
        bfn.0x78 (8|M0)          r14.0<1>:ud   r36.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        bfn.0xD8 (8|M0)          r31.0<1>:ud   r30.0<1;0>:ud     r20.0<1;0>:ud     r6.0<1>:ud       // s0&s1|~s0&s2
        and (8|M0)               r18.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted,I@7}
        shl (8|M0)               r4.0<1>:d     r33.0<1;1,0>:d    r4.0<1;1,0>:d    {Compacted,I@7}
        asr (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (8|M0)               r6.0<2>:hf    r3.0<1;1,0>:d                    {A@4}
        shl (8|M0)               r14.0<1>:d    r31.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r18.0<1;1,0>:ud   0x3:uw              {I@4}
        asr (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     24:w               {Compacted,I@4}
        mov (8|M0)               r43.0<2>:hf   r16.0<1;1,0>:d                   {I@4}
(f1.0)  sel (8|M0)               r3.0<1>:d     r7.0<0;1,0>:d     -1079142271:d               {F@2}
        mov (8|M0)               r43.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r25.0<1;1,0>:ud   0x3FFFFFFF:ud             
(f0.0)  sel (8|M0)               r6.0<1>:d     r7.0<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r13.0<1;1,0>:ud   0xB:uw             
        asr (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (8|M0)               r8.0<2>:hf    r4.0<1;1,0>:d                    {I@7}
        mov (8|M0)               r44.0<2>:hf   r14.0<1;1,0>:d                   {I@1}
(f1.1)  sel (8|M0)               r4.0<1>:d     r7.0<0;1,0>:d     -1079142271:d               {F@2}
        mov (8|M0)               r44.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
(f0.0)  sel (8|M0)               r14.0<1>:d    r7.1<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r17.0<1;1,0>:ud   0xB:uw             
(f1.0)  sel (8|M0)               r8.0<1>:d     r7.0<0;1,0>:d     -1079142271:d              
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r25.0<1;1,0>:ud   0xBFFFFFFF:ud             
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r18.0<1;1,0>:ud   0xB:uw             
(f1.1)  sel (8|M0)               r16.0<1>:d    r7.1<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f1.1   r21.0<1>:ud   r13.0<1;1,0>:ud   0x7:uw             
(f0.0)  sel (8|M0)               r20.0<1>:d    r7.1<0;1,0>:d     639175937:d              
        cmp (8|M0)    (lt)f1.1   r31.0<1>:d    r25.0<1;1,0>:d    0:w              
(f1.0)  sel (8|M0)               r19.0<1>:d    r7.1<0;1,0>:d     639175937:d              
        cmp (8|M0)    (gt)f0.0   r29.0<1>:ud   r18.0<1;1,0>:ud   0x7:uw             
        cmp (8|M0)    (gt)f1.0   r27.0<1>:ud   r17.0<1;1,0>:ud   0x7:uw             
        shl (8|M0)               r34.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r25.0<1;1,0>:ud   25:w              
        bfn.0xD8 (8|M0)          r26.0<1>:ud   r21.0<1;0>:ud     r14.0<1;0>:ud     r3.0<1>:ud       {I@7} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r32.0<1>:ud   r31.0<1;0>:ud     r20.0<1;0>:ud     r8.0<1>:ud       {I@7} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r30.0<1>:ud   r29.0<1;0>:ud     r19.0<1;0>:ud     r4.0<1>:ud       {I@6} // s0&s1|~s0&s2
        bfn.0xD8 (8|M0)          r28.0<1>:ud   r27.0<1;0>:ud     r16.0<1;0>:ud     r6.0<1>:ud       {I@6} // s0&s1|~s0&s2
        sync.nop                             null                             {Compacted,I@1}
// Matrix engine: second column tile, values 0-15.
        dpas.8x8 (8|M0)          r16:f         null:f            r37:hf            r70.0:hf         {$5}
        shl (8|M0)               r35.0<1>:d    r11.0<1;1,0>:d    3:w               {Compacted}
        shl (8|M0)               r33.0<1>:d    r9.0<1;1,0>:d     3:w               {Compacted}
        bfn.0x78 (8|M0)          r3.0<1>:ud    r34.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        bfn.0x78 (8|M0)          r6.0<1>:ud    acc0.0<1;0>:ud    r79.7<0;0>:ud     r79.7<0>:ud      // (~s0|~s1)^~s2
        bfn.0x78 (8|M0)          r14.0<1>:ud   r35.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@4} // (~s0|~s1)^~s2
        bfn.0x78 (8|M0)          r13.0<1>:ud   r33.0<1;0>:ud     r79.7<0;0>:ud     r79.7<0>:ud      {I@4} // (~s0|~s1)^~s2
        shl (8|M0)               r3.0<1>:d     r28.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@4}
        shl (8|M0)               r6.0<1>:d     r32.0<1;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@4}
        shl (8|M0)               r14.0<1>:d    r30.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@4}
        shl (8|M0)               r13.0<1>:d    r26.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@4}
        asr (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@4}
        asr (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@4}
        mov (8|M0)               r9.0<1>:d     r12.0<2;1,0>:uw                  {$15.dst}
        asr (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    24:w               {Compacted,I@5}
        asr (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    24:w               {Compacted,I@5}
        mov (8|M0)               r4.0<2>:hf    r3.0<1;1,0>:d                    {I@5}
        mov (8|M0)               r7.0<2>:hf    r6.0<1;1,0>:d                    {I@4}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    r79.3<0;1,0>:d   {I@3}
        mov (8|M0)               r52.0<2>:hf   r14.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r51.0<2>:hf   r13.0<1;1,0>:d                   {I@2}
        mov (8|M0)               r52.1<2>:uw   r7.0<2;1,0>:uw                   {A@2}
        mov (8|M0)               r51.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     4:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,I@2}
// Matrix engine: second column tile, values 16-31, accumulated.
        dpas.8x8 (8|M0)          r16:f         r16:f             r45:hf            r62.0:hf         {$5}
        shr (8|M0)               acc0.0<1>:ud  r15.0<1;1,0>:ud   r79.4<0;1,0>:d   {$3.dst}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     48:w               {Compacted,I@2}
        mov (8|M0)               r4.0<1>:uw    r5.0<2;1,0>:uw                   {$13.dst}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    acc0.0<1;0>:ud    r80.4<0;0>:ud     r9.0<1>:ud       {I@2} // s0&s1|s2
        mov (8|M0)               acc0.0<1>:f   r4.0<1;1,0>:hf                   {A@1}
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     -32:w               {Compacted}
        mov (8|M0)               r3.0<1>:f     r9.0<1;1,0>:d                    {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@1}
        mad (8|M0)               r54.0<1>:f    r54.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted,$5.dst}
        mad (8|M0)               r55.0<1>:f    r55.0<1;0>:f      acc0.0<1;0>:f     r17.0<1>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r56.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r57.0<1;0>:f      acc0.0<1;0>:f     r19.0<1>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r58.0<1;0>:f      acc0.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r59.0<1;0>:f      acc0.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r60.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r61.0<1;0>:f      acc0.0<1;0>:f     r23.0<1>:f       {Compacted}
L20656:
        join (8|M0)                          L20832                                
L20672:
(W)     add (1|M0)               r79.6<1>:d    r79.6<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r79.6<0;1,0>:ud   r79.1<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L20832                  L20832                
L20720:
        mov (8|M0)               r119.0<1>:f   r110.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r120.0<1>:f   r111.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r121.0<1>:f   r112.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r122.0<1>:f   r113.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r123.0<1>:d   r114.0<1;1,0>:d                 
        mov (8|M0)               r124.0<1>:d   r115.0<1;1,0>:d                 
        mov (8|M0)               r125.0<1>:d   r116.0<1;1,0>:d                 
        mov (8|M0)               r126.0<1>:d   r117.0<1;1,0>:d                 
// Next sub-block.
(W)     jmpi                                 L6640                                
L20832:
        join (8|M0)                          L24056                                
L20848:
        mov (8|M0)               r22.0<1>:d    r80.0<1;1,0>:uw                  {F@6}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r118.0<0;1,0>:d   r80.5<0;1,0>:d  
        add (8|M0)               r20.0<1>:d    r80.6<0;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r118.0<0;1,0>:d   r80.5<0;1,0>:d  
(~f1.0) cmp (8|M0)    (ge)f1.0   null<1>:ud    r20.0<1;1,0>:ud   r2.3<0;1,0>:ud   {I@2}
(f1.0)  goto (8|M0)                          L22416                  L22416                
L20936:
        shl (8|M0)               r3.0<1>:d     r20.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r20.0<1;1,0>:ud   30:w              
        addc (8|M0)              r16.0<1>:ud   r3.0<1;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,Compacted,A@2}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r79.0<0;1,0>:ud   0x1:uw             
        add3 (8|M0)              r15.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r2.1<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r95.0<0;1,0>:uw  {$2.dst}
(W)     mach (1|M0)              r6.0<1>:ud    r2.3<0;1,0>:ud    r95.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r5.0<0;1,0>:ud    30:w              
        addc (8|M0)              r9.0<1>:ud    r16.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r7.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r15.0<1;0>:ud     r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r9.0<1;1,0>:d                   
// Store the 16 sums at y[id * n + row] for the live tokens.
        send.ugm (8|M0)          null     r12     r103:1  0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L22416                  L22416                
L21168:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r93.0<0;1,0>:uw  {$4.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r93.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r79.0<0;1,0>:d    2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r16.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r15.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r102:1  0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L22416                  L22416                
L21344:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r91.0<0;1,0>:uw  {$6.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r91.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r79.0<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r16.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r15.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r101:1  0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L22416                  L22416                
L21528:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r89.0<0;1,0>:uw  {$8.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r89.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r79.0<0;1,0>:d    4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r16.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r15.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r100:1  0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L22416                  L22416                
L21712:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r87.0<0;1,0>:uw  {$10.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r87.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r79.0<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r16.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r15.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r99:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L22416                  L22416                
L21896:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r85.0<0;1,0>:uw  {$12.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r85.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r79.0<0;1,0>:d    6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r16.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r15.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r98:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L22416                  L22416                
L22080:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r83.0<0;1,0>:uw  {$14.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r83.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r79.0<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r16.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r15.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r97:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L22416                  L22416                
L22264:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r81.0<0;1,0>:uw  {$0.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r81.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r16.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r15.0<1;0>:ud     r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r96:1   0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
L22416:
        join (8|M0)                          L24056                                
L22432:
(W)     or (1|M0)                r2.6<1>:d     r80.6<0;1,0>:d    8:w              
(W)     mov (1|M0)               r3.0<1>:hf    0x1:hf                             
        add (8|M0)               r19.0<1>:d    r2.6<0;1,0>:d     r22.0<1;1,0>:d   {Compacted,I@1}
(f0.0)  sel (8|M0)               r5.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw              {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r19.0<1;1,0>:ud   r2.3<0;1,0>:ud   {I@2}
(f0.1)  sel (8|M0)               r4.0<1>:uw    r3.0<0;1,0>:uw    0x0:uw             
        or (8|M0)     (ne)f0.1   null<1>:uw    r4.0<1;1,0>:uw    r5.0<1;1,0>:uw   {I@1}
(f0.1)  goto (8|M0)                          L24056                  L24056                
L22552:
        shl (8|M0)               r3.0<1>:d     r19.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r4.0<1>:ud    r19.0<1;1,0>:ud   30:w              
        addc (8|M0)              r14.0<1>:ud   r3.0<1;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r79.0<0;1,0>:ud   0x1:uw             
        add3 (8|M0)              r127.0<1>:ud  acc0.0<1;0>:ud    r4.0<1;0>:ud      r2.1<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r95.0<0;1,0>:uw  {$2.dst}
(W)     mach (1|M0)              r6.0<1>:ud    r2.3<0;1,0>:ud    r95.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r5.0<0;1,0>:ud    30:w              
        addc (8|M0)              r9.0<1>:ud    r14.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r7.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        sync.allrd                           ($1,$3,$5,$11,$13,$15)                
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        sync.allrd                           ($0,$7)                
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r127.0<1;0>:ud    r8.0<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r9.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r12     r54:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L24056                  L24056                
L22808:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r93.0<0;1,0>:uw  {$4.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r93.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r79.0<0;1,0>:d    2:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r14.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r127.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r55:1   0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L24056                  L24056                
L22984:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r91.0<0;1,0>:uw  {$6.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r91.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r79.0<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r14.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r127.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r56:1   0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L24056                  L24056                
L23168:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r89.0<0;1,0>:uw  {$8.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r89.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r79.0<0;1,0>:d    4:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r14.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r127.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r57:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L24056                  L24056                
L23352:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r87.0<0;1,0>:uw  {$10.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r87.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r79.0<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r14.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r127.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r58:1   0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L24056                  L24056                
L23536:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r85.0<0;1,0>:uw  {$12.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r85.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r79.0<0;1,0>:d    6:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r14.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r127.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r59:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L24056                  L24056                
L23720:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r83.0<0;1,0>:uw  {$14.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r83.0<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r79.0<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r14.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r127.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r60:1   0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L24056                  L24056                
L23904:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r81.0<0;1,0>:uw  {$0.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r81.0<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.6<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.7<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r14.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.0<0;1,0>:d     r2.7<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r127.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store one sum per lane.
        send.ugm (8|M0)          null     r10     r61:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
L24056:
        join (8|M0)                          L24072                                
L24072:
(W)     mov (8|M0)               r127.0<1>:f   r78.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L24096:
(W)     mov (16|M0)              null<1>:ud    0xCBDA41D4:ud                             
(W)     mov (16|M0)              null<1>:ud    0x7E39B642:ud                             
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
