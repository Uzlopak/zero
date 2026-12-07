// moe_tile_f16(x, up, counts, order, starts, tiles, k, capacity, divisor, swiglu): every expert list's FP16
// activations, tiled for the matrix engine. Work-group (expert, tile of 8 entries), 8 subgroups of 8; subgroup s
// takes steps s, s + 8, ... of 32 values. Per step it writes the low and the high A operand: dword i * 8 + l =
// entry i's FP16 values 2l, 2l + 1 (low) or 16 + 2l, 17 + 2l (high) of row id / divisor of x, or with swiglu
// SiLU(x) * up of row id. The tile starts at entry starts[expert] + 8 * tile. Baseline ../moe_tile_f16.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Load the thread payload.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r38.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r13.0<1>:d    r38.1<0;1,0>:d                   {A@1}
(W)     shl (1|M0)               r13.1<1>:d    r38.6<0;1,0>:d    3:w              
(W)     shl (1|M0)               r13.3<1>:d    r13.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r13.2<1>:ud   r13.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r13.3<0;1,0>:ud   r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r4.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r4.1<2>:ud    r6.0<0;0>:ud      r13.2<0;0>:ud     r1.5<0>:ud       {I@1}
// Load counts[expert]: a tile past the list leaves.
(W)     send.ugm (1|M0)          r40      r4      null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r13.1<0;1,0>:ud   r40.0<0;1,0>:ud  {$1.dst}
(~f1.1) goto (8|M0)                          L13320                  L13320                
L248:
(W)     mul (1|M0)               acc0.0<1>:ud  r13.0<0;1,0>:ud   r2.10<0;1,0>:uw  {$0.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r13.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r4.1<1>:ud    r2.4<0;1,0>:ud    1:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r39.4<1>:ud   r2.4<0;1,0>:ud    5:w              
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r13.1<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r39.3<1>:d    r38.8<0;1,0>:ub                 
(W)     shl (1|M0)               r5.2<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r14.0<1>:ud   r5.2<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r5.1<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r13.3<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r12.1<2>:ud   r11.0<0;0>:ud     r13.2<0;0>:ud     r2.1<0>:ud       {I@1}
(W)     shl (1|M0)               r7.1<1>:d     r5.1<0;1,0>:d     2:w               {Compacted}
// Load starts[expert]; a subgroup without a step (k / 32 <= its index) skips the loop.
(W)     send.ugm (1|M0)          r3       r12     null:0  0x0            0x02108580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r39.4<0;1,0>:ud   r39.3<0;1,0>:ud 
(W)     or (1|M0)                r10.0<1>:d    r7.1<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r39.0<1>:d    r2.2<0;1,0>:d                   
(W)     mov (1|M0)               r39.5<1>:d    r2.3<0;1,0>:d                   
(W)     add3 (1|M0)              r40.2<1>:ud   r8.0<0;0>:ud      r10.0<0;0>:ud     r1.7<0>:ud       {I@3}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r13.1<0;1,0>:d   {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:ud  r4.0<0;1,0>:ud    r4.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r7.0<1>:ud    r4.0<0;1,0>:ud    r4.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r39.1<1>:d    r7.0<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r39.2<1>:ud   r6.0<0;1,0>:ud                   {I@2}
(~f1.0) goto (8|M0)                          L13320                  L13320                
L656:
(W)     mov (1|M0)               r6.0<2>:f     r14.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r6.1<2>:d     r40.2<0;1,0>:d                  
(W)     add (1|M0)               r3.0<1>:d     r40.0<0;1,0>:d    -r13.1<0;1,0>:d  {Compacted}
// Entry i of the tile: load list[min(i, live - 1)], then its row: id / divisor (integer division through math.inv), once per tile.
(W)     send.ugm (1|M0)          r15      r6      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.6<0;1,0>:d     0:w              
        mov (8|M0)               r5.0<1>:w     0x76543210:v                              
(W)     sel (1|M0)    (lt)f0.0   r4.0<1>:ud    r3.0<0;1,0>:ud    0x8:uw              {I@3}
(W)     mov (1|M0)               r39.6<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r39.7<1>:d    r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r40.1<1>:d    r1.3<0;1,0>:d                   
(W)     mov (1|M0)               r40.0<1>:d    r1.1<0;1,0>:d                   
        shl (8|M0)               r16.0<1>:w    r5.0<1;1,0>:w     1:w               {I@6}
(W)     add (1|M0)               r14.1<1>:d    r4.0<0;1,0>:d     -1:w               {Compacted,I@6}
(~f0.0) goto (8|M0)                          L888                  L888                
L856:
(W)     mov (1|M0)               r14.2<1>:d    -1:w                              
        goto (8|M0)                          L888                  L1264                
L888:
        join (8|M0)                          L1264                                
L904:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.6<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r6.0<1>:f     0xB4C00000:f                               {Compacted,$3.src}
(W)     math.inv (1|M0)          r4.2<1>:f     r4.0<0;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r4.1<1>:f     r15.0<0;1,0>:ud                  {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.2<0;0>:f       r6.0<0;0>:f       r4.2<0>:f        {F@2}
(W)     mov (1|M0)               r3.0<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r4.1<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.4<1>:d     r2.6<0;1,0>:d     -r3.0<0;1,0>:d   {I@2}
(W)     add (1|M0)               r4.5<1>:d     r15.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r4.4<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r4.5<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r3.0<1>:f     r4.1<0;0>:f       r7.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r3.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r2.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r11.0<1>:d    r6.1<0;1,0>:d     r2.6<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r15.0<0;1,0>:d    -r11.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.1   r13.0<1>:ud   r12.0<0;1,0>:ud   r2.6<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r14.2<1>:d    r6.0<0;0>:d       r7.0<0;0>:d       -r13.0<0>:d      {I@1}
L1264:
        join (8|M0)                          L13320                                
L1280:
(W)     mul (1|M0)               acc0.0<1>:ud  r14.2<0;1,0>:ud   r2.8<0;1,0>:uw   {I@2}
(W)     cmp (1|M0)    (eq)f0.1   null<1>:d     r14.1<0;1,0>:d    0:w              
(W)     mach (1|M0)              r4.0<1>:ud    r14.2<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r7.0<1>:hf    0.0:hf                             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r15.0<0;1,0>:ud   r2.8<0;1,0>:uw   {$3.dst}
(W&f0.1) sel (1|M0)              r8.0<1>:d     r7.0<0;1,0>:w     4:w               {F@1}
(W)     mach (1|M0)              r6.0<1>:ud    r15.0<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r16.6<1>:d    r4.0<0;1,0>:d                    {I@5}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r14.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@4}
(W)     mov (1|M0)               r14.3<1>:ud   r3.0<0;1,0>:ud                  
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r40.2<0;1,0>:ud  {I@1}
(W)     mov (1|M0)               r16.7<1>:d    r6.0<0;1,0>:d                   
// Entry i of the tile: load list[min(i, live - 1)], then its row: id / divisor (integer division through math.inv), once per tile.
(W)     send.ugm (1|M0)          r15      r12     null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r14.4<1>:ud   r5.0<0;1,0>:ud                  
(~f0.0) goto (8|M0)                          L1584                  L1584                
L1552:
(W)     mov (1|M0)               r14.2<1>:d    -1:w                              
        goto (8|M0)                          L1584                  L1960                
L1584:
        join (8|M0)                          L1960                                
L1600:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.6<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r6.0<1>:f     0xB4C00000:f                               {Compacted,I@7}
(W)     math.inv (1|M0)          r4.2<1>:f     r4.0<0;1,0>:f                    {@2,$6}
(W)     mov (1|M0)               r4.1<1>:f     r15.0<0;1,0>:ud                  {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.2<0;0>:f       r6.0<0;0>:f       r4.2<0>:f        {A@2}
(W)     mov (1|M0)               r3.0<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r4.1<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.4<1>:d     r2.6<0;1,0>:d     -r3.0<0;1,0>:d   {I@2}
(W)     add (1|M0)               r4.5<1>:d     r15.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r4.4<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r4.5<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r3.0<1>:f     r4.1<0;0>:f       r7.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r3.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r2.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r11.0<1>:d    r6.1<0;1,0>:d     r2.6<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r15.0<0;1,0>:d    -r11.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.0   r13.0<1>:ud   r12.0<0;1,0>:ud   r2.6<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r14.2<1>:d    r6.0<0;0>:d       r7.0<0;0>:d       -r13.0<0>:d      {I@1}
L1960:
        join (8|M0)                          L13320                                
L1976:
(W)     mul (1|M0)               acc0.0<1>:ud  r14.2<0;1,0>:ud   r2.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r14.2<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r14.1<0;1,0>:ud   0x2:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r15.0<0;1,0>:ud   r2.8<0;1,0>:uw   {$5.dst}
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mach (1|M0)              r6.0<1>:ud    r15.0<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r40.7<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r14.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@4}
(W)     mov (1|M0)               r14.5<1>:ud   r3.0<0;1,0>:ud                  
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r40.2<0;1,0>:ud  {I@1}
(W)     mov (1|M0)               r41.1<1>:d    r6.0<0;1,0>:d                   
// Entry i of the tile: load list[min(i, live - 1)], then its row: id / divisor (integer division through math.inv), once per tile.
(W)     send.ugm (1|M0)          r15      r12     null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r14.6<1>:ud   r5.0<0;1,0>:ud                  
(~f0.0) goto (8|M0)                          L2256                  L2256                
L2224:
(W)     mov (1|M0)               r14.2<1>:d    -1:w                              
        goto (8|M0)                          L2256                  L2632                
L2256:
        join (8|M0)                          L2632                                
L2272:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.6<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r6.0<1>:f     0xB4C00000:f                               {Compacted,I@7}
(W)     math.inv (1|M0)          r4.2<1>:f     r4.0<0;1,0>:f                    {@2,$8}
(W)     mov (1|M0)               r4.1<1>:f     r15.0<0;1,0>:ud                  {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.2<0;0>:f       r6.0<0;0>:f       r4.2<0>:f        {A@2}
(W)     mov (1|M0)               r3.0<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r4.1<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.4<1>:d     r2.6<0;1,0>:d     -r3.0<0;1,0>:d   {I@2}
(W)     add (1|M0)               r4.5<1>:d     r15.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r4.4<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r4.5<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r3.0<1>:f     r4.1<0;0>:f       r7.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r3.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r2.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r11.0<1>:d    r6.1<0;1,0>:d     r2.6<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r15.0<0;1,0>:d    -r11.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.1   r13.0<1>:ud   r12.0<0;1,0>:ud   r2.6<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r14.2<1>:d    r6.0<0;0>:d       r7.0<0;0>:d       -r13.0<0>:d      {I@1}
L2632:
        join (8|M0)                          L13320                                
L2648:
(W)     mul (1|M0)               acc0.0<1>:ud  r14.2<0;1,0>:ud   r2.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r14.2<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r14.1<0;1,0>:ud   0x3:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r15.0<0;1,0>:ud   r2.8<0;1,0>:uw   {$7.dst}
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mach (1|M0)              r6.0<1>:ud    r15.0<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r41.3<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r14.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@4}
(W)     mov (1|M0)               r14.7<1>:ud   r3.0<0;1,0>:ud                  
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r40.2<0;1,0>:ud  {I@1}
(W)     mov (1|M0)               r41.5<1>:d    r6.0<0;1,0>:d                   
// Entry i of the tile: load list[min(i, live - 1)], then its row: id / divisor (integer division through math.inv), once per tile.
(W)     send.ugm (1|M0)          r15      r12     null:0  0x0            0x02108580           {A@1,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r15.1<1>:ud   r5.0<0;1,0>:ud                   {$9.dst}
(~f0.0) goto (8|M0)                          L2928                  L2928                
L2896:
(W)     mov (1|M0)               r14.2<1>:d    -1:w                              
        goto (8|M0)                          L2928                  L3304                
L2928:
        join (8|M0)                          L3304                                
L2944:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.6<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r6.0<1>:f     0xB4C00000:f                               {Compacted,I@7}
(W)     math.inv (1|M0)          r4.2<1>:f     r4.0<0;1,0>:f                    {@2,$10}
(W)     mov (1|M0)               r4.1<1>:f     r15.0<0;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.2<0;0>:f       r6.0<0;0>:f       r4.2<0>:f        {A@2}
(W)     mov (1|M0)               r3.0<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r4.1<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.4<1>:d     r2.6<0;1,0>:d     -r3.0<0;1,0>:d   {I@2}
(W)     add (1|M0)               r4.5<1>:d     r15.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r4.4<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r4.5<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r3.0<1>:f     r4.1<0;0>:f       r7.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r3.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r2.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r11.0<1>:d    r6.1<0;1,0>:d     r2.6<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r15.0<0;1,0>:d    -r11.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.1   r13.0<1>:ud   r12.0<0;1,0>:ud   r2.6<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r14.2<1>:d    r6.0<0;0>:d       r7.0<0;0>:d       -r13.0<0>:d      {I@1}
L3304:
        join (8|M0)                          L13320                                
L3320:
(W)     mul (1|M0)               acc0.0<1>:ud  r14.2<0;1,0>:ud   r2.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r14.2<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r14.1<0;1,0>:ud   0x4:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r15.0<0;1,0>:ud   r2.8<0;1,0>:uw  
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mach (1|M0)              r6.0<1>:ud    r15.0<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r41.7<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r14.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@4}
(W)     mov (1|M0)               r15.2<1>:ud   r3.0<0;1,0>:ud                  
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r40.2<0;1,0>:ud  {I@1}
(W)     mov (1|M0)               r42.1<1>:d    r6.0<0;1,0>:d                   
// Entry i of the tile: load list[min(i, live - 1)], then its row: id / divisor (integer division through math.inv), once per tile.
(W)     send.ugm (1|M0)          r15      r12     null:0  0x0            0x02108580           {A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r15.3<1>:ud   r5.0<0;1,0>:ud                   {$11.dst}
(~f0.0) goto (8|M0)                          L3600                  L3600                
L3568:
(W)     mov (1|M0)               r14.2<1>:d    -1:w                              
        goto (8|M0)                          L3600                  L3976                
L3600:
        join (8|M0)                          L3976                                
L3616:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.6<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r6.0<1>:f     0xB4C00000:f                               {Compacted,I@7}
(W)     math.inv (1|M0)          r4.2<1>:f     r4.0<0;1,0>:f                    {@2,$12}
(W)     mov (1|M0)               r4.1<1>:f     r15.0<0;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$12.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.2<0;0>:f       r6.0<0;0>:f       r4.2<0>:f        {A@2}
(W)     mov (1|M0)               r3.0<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r4.1<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.4<1>:d     r2.6<0;1,0>:d     -r3.0<0;1,0>:d   {I@2}
(W)     add (1|M0)               r4.5<1>:d     r15.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r4.4<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r4.5<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r3.0<1>:f     r4.1<0;0>:f       r7.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r3.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r2.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r11.0<1>:d    r6.1<0;1,0>:d     r2.6<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r15.0<0;1,0>:d    -r11.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.0   r13.0<1>:ud   r12.0<0;1,0>:ud   r2.6<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r14.2<1>:d    r6.0<0;0>:d       r7.0<0;0>:d       -r13.0<0>:d      {I@1}
L3976:
        join (8|M0)                          L13320                                
L3992:
(W)     mul (1|M0)               acc0.0<1>:ud  r14.2<0;1,0>:ud   r2.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r14.2<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r14.1<0;1,0>:ud   0x5:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r15.0<0;1,0>:ud   r2.8<0;1,0>:uw  
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mach (1|M0)              r6.0<1>:ud    r15.0<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r42.3<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r14.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@4}
(W)     mov (1|M0)               r15.4<1>:ud   r3.0<0;1,0>:ud                  
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r40.2<0;1,0>:ud  {I@1}
(W)     mov (1|M0)               r42.5<1>:d    r6.0<0;1,0>:d                   
// Entry i of the tile: load list[min(i, live - 1)], then its row: id / divisor (integer division through math.inv), once per tile.
(W)     send.ugm (1|M0)          r15      r12     null:0  0x0            0x02108580           {A@1,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r15.5<1>:ud   r5.0<0;1,0>:ud                   {$13.dst}
(~f0.0) goto (8|M0)                          L4272                  L4272                
L4240:
(W)     mov (1|M0)               r14.2<1>:d    -1:w                              
        goto (8|M0)                          L4272                  L4648                
L4272:
        join (8|M0)                          L4648                                
L4288:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.6<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r6.0<1>:f     0xB4C00000:f                               {Compacted,I@7}
(W)     math.inv (1|M0)          r4.2<1>:f     r4.0<0;1,0>:f                    {@2,$14}
(W)     mov (1|M0)               r4.1<1>:f     r15.0<0;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.2<0;0>:f       r6.0<0;0>:f       r4.2<0>:f        {A@2}
(W)     mov (1|M0)               r3.0<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r4.1<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.4<1>:d     r2.6<0;1,0>:d     -r3.0<0;1,0>:d   {I@2}
(W)     add (1|M0)               r4.5<1>:d     r15.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r4.4<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r4.5<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r3.0<1>:f     r4.1<0;0>:f       r7.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r3.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r2.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r11.0<1>:d    r6.1<0;1,0>:d     r2.6<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r15.0<0;1,0>:d    -r11.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f0.1   r13.0<1>:ud   r12.0<0;1,0>:ud   r2.6<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r14.2<1>:d    r6.0<0;0>:d       r7.0<0;0>:d       -r13.0<0>:d      {I@1}
L4648:
        join (8|M0)                          L13320                                
L4664:
(W)     mul (1|M0)               acc0.0<1>:ud  r14.2<0;1,0>:ud   r2.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r14.2<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r14.1<0;1,0>:ud   0x6:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r15.0<0;1,0>:ud   r2.8<0;1,0>:uw  
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mach (1|M0)              r6.0<1>:ud    r15.0<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r42.6<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r14.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@4}
(W)     mov (1|M0)               r15.6<1>:ud   r3.0<0;1,0>:ud                  
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r40.2<0;1,0>:ud  {I@1}
(W)     mov (1|M0)               r42.7<1>:d    r6.0<0;1,0>:d                   
// Entry i of the tile: load list[min(i, live - 1)], then its row: id / divisor (integer division through math.inv), once per tile.
(W)     send.ugm (1|M0)          r15      r12     null:0  0x0            0x02108580           {A@1,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r15.7<1>:ud   r5.0<0;1,0>:ud                   {$15.dst}
(~f0.0) goto (8|M0)                          L4944                  L4944                
L4912:
(W)     mov (1|M0)               r14.2<1>:d    -1:w                              
        goto (8|M0)                          L4944                  L5320                
L4944:
        join (8|M0)                          L5320                                
L4960:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.6<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r6.0<1>:f     0xB4C00000:f                               {Compacted,I@7}
(W)     math.inv (1|M0)          r4.2<1>:f     r4.0<0;1,0>:f                    {@2,$1}
(W)     mov (1|M0)               r4.1<1>:f     r15.0<0;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.2<0;0>:f       r6.0<0;0>:f       r4.2<0>:f        {A@2}
(W)     mov (1|M0)               r3.0<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r4.1<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.4<1>:d     r2.6<0;1,0>:d     -r3.0<0;1,0>:d   {I@2}
(W)     add (1|M0)               r4.5<1>:d     r15.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r4.4<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r4.5<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r3.0<1>:f     r4.1<0;0>:f       r7.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r3.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r2.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r11.0<1>:d    r6.1<0;1,0>:d     r2.6<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r15.0<0;1,0>:d    -r11.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.1   r13.0<1>:ud   r12.0<0;1,0>:ud   r2.6<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r14.2<1>:d    r6.0<0;0>:d       r7.0<0;0>:d       -r13.0<0>:d      {I@1}
L5320:
        join (8|M0)                          L13320                                
L5336:
(W)     mul (1|M0)               acc0.0<1>:ud  r14.2<0;1,0>:ud   r2.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r14.2<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r14.1<0;1,0>:ud   0x7:uw             
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r15.0<0;1,0>:ud   r2.8<0;1,0>:uw  
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mach (1|M0)              r6.0<1>:ud    r15.0<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r44.2<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r14.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@4}
(W)     mov (1|M0)               r16.4<1>:ud   r3.0<0;1,0>:ud                  
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r12.1<2>:ud   r10.0<0;1,0>:ud   r40.2<0;1,0>:ud  {I@1}
(W)     mov (1|M0)               r44.3<1>:d    r6.0<0;1,0>:d                   
// Entry i of the tile: load list[min(i, live - 1)], then its row: id / divisor (integer division through math.inv), once per tile.
(W)     send.ugm (1|M0)          r14      r12     null:0  0x0            0x02108580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r16.5<1>:ud   r5.0<0;1,0>:ud                  
(~f0.0) goto (8|M0)                          L5616                  L5616                
L5584:
(W)     mov (1|M0)               r14.1<1>:d    -1:w                               {$2.dst}
        goto (8|M0)                          L5616                  L5992                
L5616:
        join (8|M0)                          L5992                                
L5632:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.0<1>:f     r2.6<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r6.0<1>:f     0xB4C00000:f                               {Compacted,I@7}
(W)     math.inv (1|M0)          r4.2<1>:f     r4.0<0;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r4.1<1>:f     r14.0<0;1,0>:ud                  {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r5.0<1>:f     r4.2<0;0>:f       r6.0<0;0>:f       r4.2<0>:f        {A@2}
(W)     mov (1|M0)               r3.0<1>:ud    r4.0<0;1,0>:f                   
(W)     mov (1|M0)               r5.2<1>:ud    r4.1<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.4<1>:d     r2.6<0;1,0>:d     -r3.0<0;1,0>:d   {I@2}
(W)     add (1|M0)               r4.5<1>:d     r14.0<0;1,0>:d    -r5.2<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r5.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r8.0<1>:f     r4.4<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r8.1<1>:f     r4.5<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r3.0<1>:f     r4.1<0;0>:f       r7.1<0;0>:f       -r4.0<0>:f       {F@1}
(W)     mad (1|M0)               r3.1<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       -r8.0<0>:f      
(W)     add (1|M0)               r9.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    r10.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.1<0;1,0>:d     r2.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r11.0<1>:d    r6.1<0;1,0>:d     r2.6<0;1,0>:d   
(W)     add (1|M0)               r12.0<1>:d    r14.0<0;1,0>:d    -r11.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (ge)f1.0   r13.0<1>:ud   r12.0<0;1,0>:ud   r2.6<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r14.1<1>:d    r6.0<0;0>:d       r7.0<0;0>:d       -r13.0<0>:d      {I@1}
L5992:
        join (8|M0)                          L13320                                
L6008:
(W)     mul (1|M0)               acc0.0<1>:ud  r14.1<0;1,0>:ud   r2.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r14.1<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r7.0<1>:ud    r14.3<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r7.1<1>:d     r16.6<0;1,0>:d    2:w              
(W)     shr (1|M0)               r8.0<1>:ud    r14.4<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r8.1<1>:d     r16.7<0;1,0>:d    2:w              
(W)     shr (1|M0)               r9.0<1>:ud    r14.5<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r9.1<1>:d     r40.7<0;1,0>:d    2:w              
(W)     shr (1|M0)               r10.0<1>:ud   r14.6<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r10.1<1>:d    r41.1<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r14.0<0;1,0>:ud   r2.8<0;1,0>:uw  
(W)     or (1|M0)                r40.4<1>:d    r7.1<0;1,0>:d     r7.0<0;1,0>:d    {I@7}
(W)     or (1|M0)                r40.6<1>:d    r8.1<0;1,0>:d     r8.0<0;1,0>:d    {I@7}
(W)     or (1|M0)                r41.0<1>:d    r9.1<0;1,0>:d     r9.0<0;1,0>:d    {Compacted,I@7}
(W)     or (1|M0)                r41.2<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {I@6}
(W)     mach (1|M0)              r6.0<1>:ud    r14.0<0;1,0>:ud   r2.4<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r7.0<1>:ud    r14.7<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r7.1<1>:d     r41.3<0;1,0>:d    2:w              
(W)     shr (1|M0)               r8.0<1>:ud    r15.1<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r8.1<1>:d     r41.5<0;1,0>:d    2:w              
(W)     shr (1|M0)               r9.0<1>:ud    r15.2<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r9.1<1>:d     r41.7<0;1,0>:d    2:w              
(W)     shr (1|M0)               r10.0<1>:ud   r15.3<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r10.1<1>:d    r42.1<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r41.4<1>:d    r7.1<0;1,0>:d     r7.0<0;1,0>:d    {I@7}
(W)     or (1|M0)                r41.6<1>:d    r8.1<0;1,0>:d     r8.0<0;1,0>:d    {I@7}
(W)     or (1|M0)                r42.0<1>:d    r9.1<0;1,0>:d     r9.0<0;1,0>:d    {Compacted,I@6}
(W)     or (1|M0)                r42.2<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {I@5}
(W)     shr (1|M0)               r7.0<1>:ud    r15.4<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r7.1<1>:d     r42.3<0;1,0>:d    2:w              
(W)     shr (1|M0)               r8.0<1>:ud    r15.5<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r8.1<1>:d     r42.5<0;1,0>:d    2:w              
(W)     shr (1|M0)               r9.0<1>:ud    r15.6<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r9.1<1>:d     r42.6<0;1,0>:d    2:w              
(W)     shr (1|M0)               r10.0<1>:ud   r15.7<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r10.1<1>:d    r42.7<0;1,0>:d    2:w              
(W)     or (1|M0)                r42.4<1>:d    r7.1<0;1,0>:d     r7.0<0;1,0>:d    {I@7}
(W)     or (1|M0)                r44.1<1>:d    r8.1<0;1,0>:d     r8.0<0;1,0>:d    {Compacted,I@6}
(W)     or (1|M0)                r43.7<1>:d    r9.1<0;1,0>:d     r9.0<0;1,0>:d    {I@5}
(W)     or (1|M0)                r43.5<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d   {I@4}
(W)     shr (1|M0)               r7.0<1>:ud    r16.4<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r7.1<1>:d     r44.2<0;1,0>:d    2:w              
(W)     shr (1|M0)               r8.0<1>:ud    r16.5<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r8.1<1>:d     r44.3<0;1,0>:d    2:w              
(W)     shr (1|M0)               r9.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r9.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r10.0<1>:ud   r5.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r10.1<1>:d    r6.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r40.2<1>:d    r14.3<0;1,0>:d    2:w              
(W)     shl (1|M0)               r40.3<1>:d    r14.4<0;1,0>:d    2:w              
(W)     shl (1|M0)               r40.5<1>:d    r14.5<0;1,0>:d    2:w              
(W)     shl (1|M0)               r44.0<1>:d    r15.6<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r43.6<1>:d    r15.7<0;1,0>:d    2:w              
(W)     shl (1|M0)               r43.4<1>:d    r16.4<0;1,0>:d    2:w              
(W)     shl (1|M0)               r43.2<1>:d    r16.5<0;1,0>:d    2:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.7<0;1,0>:d     0:w              
        mov (8|M0)               r84.0<1>:d    r16.0<1;1,0>:uw                 
(W)     shl (1|M0)               r40.7<1>:d    r14.6<0;1,0>:d    2:w              
(W)     shl (1|M0)               r41.1<1>:d    r14.7<0;1,0>:d    2:w              
(W)     shl (1|M0)               r43.0<1>:d    r3.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r41.3<1>:d    r15.1<0;1,0>:d    2:w              
(W)     shl (1|M0)               r41.5<1>:d    r15.2<0;1,0>:d    2:w              
(W)     shl (1|M0)               r41.7<1>:d    r15.3<0;1,0>:d    2:w              
(W)     shl (1|M0)               r42.1<1>:d    r15.4<0;1,0>:d    2:w              
(W)     shl (1|M0)               r42.3<1>:d    r15.5<0;1,0>:d    2:w              
(W)     shl (1|M0)               r42.6<1>:d    r5.0<0;1,0>:d     2:w               {Compacted}
(W)     or (1|M0)                r43.3<1>:d    r7.1<0;1,0>:d     r7.0<0;1,0>:d   
(W)     or (1|M0)                r43.1<1>:d    r8.1<0;1,0>:d     r8.0<0;1,0>:d    {Compacted}
(W)     or (1|M0)                r42.7<1>:d    r9.1<0;1,0>:d     r9.0<0;1,0>:d   
(W)     or (1|M0)                r42.5<1>:d    r10.1<0;1,0>:d    r10.0<0;1,0>:d  
// Loop over this subgroup's steps g: per entry, its 32 values as two pairs per lane, then the two block writes.
L7056:
(W)     shl (1|M0)               r3.0<1>:d     r39.3<0;1,0>:d    5:w               {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        addc (8|M0)              r4.0<1>:ud    r84.0<1;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        sync.nop                             null                             {Compacted,$4.src}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@1}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shr (8|M0)               r4.0<1>:ud    r4.0<1;1,0>:ud    30:w              
        addc (8|M0)              r47.0<1>:ud   r5.0<1;1,0>:ud    r39.6<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r46.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r40.0<0>:ud      {I@1}
        addc (8|M0)              r51.0<1>:ud   r5.0<1;1,0>:ud    r39.7<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r50.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r40.1<0>:ud     
        addc (8|M0)              r6.0<1>:ud    r47.0<1;1,0>:ud   r40.2<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r46.0<1;0>:ud     r40.4<0>:ud      {I@4}
        addc (8|M0)              r9.0<1>:ud    r6.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.1<2>:d    r7.0<1;1,0>:d                    {I@4}
        sync.nop                             null                             {Compacted,$2.src}
        add (8|M0)               r12.1<2>:ud   r3.0<1;1,0>:ud    r7.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r9.0<1;1,0>:d                   
// Load x: lane l's values 2l, 2l + 1 of the step (8 bytes per lane, the entry's row).
        send.ugm (8|M0)          r14      r10     null:0  0x0            0x04201580           {A@3,$2} // wr:2+0, rd:2; load.ugm.d32x2.a64
// Load x: lane l's values 16 + 2l, 17 + 2l of the step.
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04201580           {A@1,$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mov (8|M0)               r83.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$2.dst}
        mov (8|M0)               r82.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r81.0<1>:f    r16.0<1;1,0>:f                   {Compacted,$6.dst}
        mov (8|M0)               r80.0<1>:f    r17.0<1;1,0>:f                   {Compacted}
// Without swiglu the values stay x; with it, x * native_recip(1 + native_exp(-x)) * up (as f16_pack).
(f0.0)  goto (8|M0)                          L7792                  L7792                
L7368:
        addc (8|M0)              r3.0<1>:ud    r51.0<1;1,0>:ud   r40.3<0;1,0>:ud  {AccWrEn,Compacted}
        mul (8|M0)               r7.0<1>:f     r83.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r50.0<1;0>:ud     r40.6<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.1<2>:d     r4.0<1;1,0>:d                    {I@4}
        add (8|M0)               r10.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// swiglu: load up, values 2l, 2l + 1 of the slot's row.
        send.ugm (8|M0)          r12      r8      null:0  0x0            0x04201580           {A@3,$7} // wr:2+0, rd:2; load.ugm.d32x2.a64
// swiglu: load up, values 16 + 2l, 17 + 2l.
        send.ugm (8|M0)          r14      r10     null:0  0x0            0x04201580           {A@1,$8} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mul (8|M0)               r16.0<1>:f    r82.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r17.0<1>:f    r81.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r18.0<1>:f    r80.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        sync.nop                             null                             {Compacted,F@4}
        math.exp (8|M0)          r19.0<1>:f    r7.0<1;1,0>:f                    {$9}
        math.exp (8|M0)          r20.0<1>:f    r16.0<1;1,0>:f                   {@3,$10}
        add (8|M0)               r19.0<1>:f    r19.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        math.exp (8|M0)          r21.0<1>:f    r17.0<1;1,0>:f                   {@3,$11}
        add (8|M0)               r20.0<1>:f    r20.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        math.exp (8|M0)          r3.0<1>:f     r18.0<1;1,0>:f                   {@3,$12}
        add (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    1.0:f               {Compacted,$11.dst}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$12.dst}
        math.inv (8|M0)          r19.0<1>:f    r19.0<1;1,0>:f                   {@4,$13}
        math.inv (8|M0)          r20.0<1>:f    r20.0<1;1,0>:f                   {@3,$14}
        mul (8|M0)               acc0.0<1>:f   r83.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$13.dst}
        math.inv (8|M0)          r21.0<1>:f    r21.0<1;1,0>:f                   {@3,$15}
        mul (8|M0)               acc1.0<1>:f   r82.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$14.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@3,$1}
        mul (8|M0)               acc2.0<1>:f   r81.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               acc3.0<1>:f   r80.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        mul (8|M0)               r83.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r82.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r81.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r80.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
L7792:
        join (8|M0)                          L13320                                
L7808:
        addc (8|M0)              r3.0<1>:ud    r47.0<1;1,0>:ud   r40.5<0;1,0>:ud  {AccWrEn,Compacted,A@3}
        mov (8|M0)               r7.0<2>:hf    r82.0<1;1,0>:f                  
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r46.0<1;0>:ud     r41.0<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.1<2>:d     r4.0<1;1,0>:d                    {I@4}
        add (8|M0)               r10.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// Load x: lane l's values 2l, 2l + 1 of the step (8 bytes per lane, the entry's row).
        send.ugm (8|M0)          r12      r8      null:0  0x0            0x04201580           {A@3,$2} // wr:2+0, rd:2; load.ugm.d32x2.a64
// Load x: lane l's values 16 + 2l, 17 + 2l of the step.
        send.ugm (8|M0)          r14      r10     null:0  0x0            0x04201580           {A@1,$3} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mov (8|M0)               r16.0<2>:hf   r80.0<1;1,0>:f                  
        mov (8|M0)               r30.0<2>:hf   r83.0<1;1,0>:f                  
        mov (8|M0)               r22.0<2>:hf   r81.0<1;1,0>:f                  
        mov (8|M0)               r30.1<2>:uw   r7.0<2;1,0>:uw                   {A@2}
        mov (8|M0)               r22.1<2>:uw   r16.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r79.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$2.dst}
        mov (8|M0)               r78.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r77.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$3.dst}
        mov (8|M0)               r76.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
// Without swiglu the values stay x; with it, x * native_recip(1 + native_exp(-x)) * up (as f16_pack).
(f0.0)  goto (8|M0)                          L8504                  L8504                
L8080:
        addc (8|M0)              r3.0<1>:ud    r51.0<1;1,0>:ud   r40.7<0;1,0>:ud  {AccWrEn,Compacted}
        mul (8|M0)               r7.0<1>:f     r79.0<1;1,0>:f    -1.442695e+00:f               {A@4}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r50.0<1;0>:ud     r41.2<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.1<2>:d     r4.0<1;1,0>:d                    {I@4}
        add (8|M0)               r10.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// swiglu: load up, values 2l, 2l + 1 of the slot's row.
        send.ugm (8|M0)          r12      r8      null:0  0x0            0x04201580           {A@3,$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
// swiglu: load up, values 16 + 2l, 17 + 2l.
        send.ugm (8|M0)          r14      r10     null:0  0x0            0x04201580           {A@1,$7} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mul (8|M0)               r16.0<1>:f    r78.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r17.0<1>:f    r77.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r18.0<1>:f    r76.0<1;1,0>:f    -1.442695e+00:f              
        sync.nop                             null                             {Compacted,F@4}
        math.exp (8|M0)          r19.0<1>:f    r7.0<1;1,0>:f                    {$8}
        math.exp (8|M0)          r20.0<1>:f    r16.0<1;1,0>:f                   {@3,$9}
        add (8|M0)               r19.0<1>:f    r19.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        math.exp (8|M0)          r21.0<1>:f    r17.0<1;1,0>:f                   {@3,$10}
        add (8|M0)               r20.0<1>:f    r20.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        math.exp (8|M0)          r3.0<1>:f     r18.0<1;1,0>:f                   {@3,$11}
        add (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$11.dst}
        math.inv (8|M0)          r19.0<1>:f    r19.0<1;1,0>:f                   {@4,$12}
        math.inv (8|M0)          r20.0<1>:f    r20.0<1;1,0>:f                   {@3,$13}
        mul (8|M0)               acc0.0<1>:f   r79.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$12.dst}
        math.inv (8|M0)          r21.0<1>:f    r21.0<1;1,0>:f                   {@3,$14}
        mul (8|M0)               acc1.0<1>:f   r78.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$13.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@3,$15}
        mul (8|M0)               acc2.0<1>:f   r77.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               acc3.0<1>:f   r76.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$15.dst}
        mul (8|M0)               r79.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r78.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r77.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r76.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
L8504:
        join (8|M0)                          L13320                                
L8520:
        addc (8|M0)              r3.0<1>:ud    r47.0<1;1,0>:ud   r41.1<0;1,0>:ud  {AccWrEn,Compacted,A@3}
        mov (8|M0)               r7.0<2>:hf    r78.0<1;1,0>:f                  
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r46.0<1;0>:ud     r41.4<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.1<2>:d     r4.0<1;1,0>:d                    {I@4}
        add (8|M0)               r10.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// Load x: lane l's values 2l, 2l + 1 of the step (8 bytes per lane, the entry's row).
        send.ugm (8|M0)          r12      r8      null:0  0x0            0x04201580           {A@3,$1} // wr:2+0, rd:2; load.ugm.d32x2.a64
// Load x: lane l's values 16 + 2l, 17 + 2l of the step.
        send.ugm (8|M0)          r14      r10     null:0  0x0            0x04201580           {A@1,$2} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mov (8|M0)               r16.0<2>:hf   r76.0<1;1,0>:f                  
        mov (8|M0)               r17.0<2>:hf   r79.0<1;1,0>:f                  
        mov (8|M0)               r18.0<2>:hf   r77.0<1;1,0>:f                  
        mov (8|M0)               r17.1<2>:uw   r7.0<2;1,0>:uw                   {A@2}
        mov (8|M0)               r18.1<2>:uw   r16.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r31.0<1>:f    r17.0<1;1,0>:f                   {Compacted,I@2}
        mov (8|M0)               r23.0<1>:f    r18.0<1;1,0>:f                   {Compacted,I@1}
        mov (8|M0)               r75.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$1.dst}
        mov (8|M0)               r74.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r73.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$2.dst}
        mov (8|M0)               r72.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
// Without swiglu the values stay x; with it, x * native_recip(1 + native_exp(-x)) * up (as f16_pack).
(f0.0)  goto (8|M0)                          L9232                  L9232                
L8808:
        addc (8|M0)              r3.0<1>:ud    r51.0<1;1,0>:ud   r41.3<0;1,0>:ud  {AccWrEn,Compacted}
        mul (8|M0)               r7.0<1>:f     r75.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r50.0<1;0>:ud     r41.6<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.1<2>:d     r4.0<1;1,0>:d                    {I@4}
        add (8|M0)               r10.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// swiglu: load up, values 2l, 2l + 1 of the slot's row.
        send.ugm (8|M0)          r12      r8      null:0  0x0            0x04201580           {A@3,$3} // wr:2+0, rd:2; load.ugm.d32x2.a64
// swiglu: load up, values 16 + 2l, 17 + 2l.
        send.ugm (8|M0)          r14      r10     null:0  0x0            0x04201580           {A@1,$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mul (8|M0)               r16.0<1>:f    r74.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r17.0<1>:f    r73.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r18.0<1>:f    r72.0<1;1,0>:f    -1.442695e+00:f              
        sync.nop                             null                             {Compacted,F@4}
        math.exp (8|M0)          r19.0<1>:f    r7.0<1;1,0>:f                    {$7}
        math.exp (8|M0)          r20.0<1>:f    r16.0<1;1,0>:f                   {@3,$8}
        add (8|M0)               r19.0<1>:f    r19.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        math.exp (8|M0)          r21.0<1>:f    r17.0<1;1,0>:f                   {@3,$9}
        add (8|M0)               r20.0<1>:f    r20.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        math.exp (8|M0)          r3.0<1>:f     r18.0<1;1,0>:f                   {@3,$10}
        add (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$10.dst}
        math.inv (8|M0)          r19.0<1>:f    r19.0<1;1,0>:f                   {@4,$11}
        math.inv (8|M0)          r20.0<1>:f    r20.0<1;1,0>:f                   {@3,$12}
        mul (8|M0)               acc0.0<1>:f   r75.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$11.dst}
        math.inv (8|M0)          r21.0<1>:f    r21.0<1;1,0>:f                   {@3,$13}
        mul (8|M0)               acc1.0<1>:f   r74.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$12.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@3,$14}
        mul (8|M0)               acc2.0<1>:f   r73.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc3.0<1>:f   r72.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$14.dst}
        mul (8|M0)               r75.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r74.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r73.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r72.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
L9232:
        join (8|M0)                          L13320                                
L9248:
        addc (8|M0)              r3.0<1>:ud    r47.0<1;1,0>:ud   r41.5<0;1,0>:ud  {AccWrEn,Compacted,A@3}
        mov (8|M0)               r7.0<2>:hf    r74.0<1;1,0>:f                  
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r46.0<1;0>:ud     r42.0<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.1<2>:d     r4.0<1;1,0>:d                    {I@4}
        add (8|M0)               r10.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// Load x: lane l's values 2l, 2l + 1 of the step (8 bytes per lane, the entry's row).
        send.ugm (8|M0)          r12      r8      null:0  0x0            0x04201580           {A@3,$15} // wr:2+0, rd:2; load.ugm.d32x2.a64
// Load x: lane l's values 16 + 2l, 17 + 2l of the step.
        send.ugm (8|M0)          r14      r10     null:0  0x0            0x04201580           {A@1,$1} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mov (8|M0)               r16.0<2>:hf   r72.0<1;1,0>:f                  
        mov (8|M0)               r17.0<2>:hf   r75.0<1;1,0>:f                  
        mov (8|M0)               r18.0<2>:hf   r73.0<1;1,0>:f                  
        mov (8|M0)               r17.1<2>:uw   r7.0<2;1,0>:uw                   {A@2}
        mov (8|M0)               r18.1<2>:uw   r16.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r32.0<1>:f    r17.0<1;1,0>:f                   {Compacted,I@2}
        mov (8|M0)               r24.0<1>:f    r18.0<1;1,0>:f                   {Compacted,I@1}
        mov (8|M0)               r71.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$15.dst}
        mov (8|M0)               r70.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r69.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$1.dst}
        mov (8|M0)               r68.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
// Without swiglu the values stay x; with it, x * native_recip(1 + native_exp(-x)) * up (as f16_pack).
(f0.0)  goto (8|M0)                          L9960                  L9960                
L9536:
        addc (8|M0)              r3.0<1>:ud    r51.0<1;1,0>:ud   r41.7<0;1,0>:ud  {AccWrEn,Compacted}
        mul (8|M0)               r7.0<1>:f     r71.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r50.0<1;0>:ud     r42.2<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.1<2>:d     r4.0<1;1,0>:d                    {I@4}
        add (8|M0)               r10.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// swiglu: load up, values 2l, 2l + 1 of the slot's row.
        send.ugm (8|M0)          r12      r8      null:0  0x0            0x04201580           {A@3,$2} // wr:2+0, rd:2; load.ugm.d32x2.a64
// swiglu: load up, values 16 + 2l, 17 + 2l.
        send.ugm (8|M0)          r14      r10     null:0  0x0            0x04201580           {A@1,$3} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mul (8|M0)               r16.0<1>:f    r70.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r17.0<1>:f    r69.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r18.0<1>:f    r68.0<1;1,0>:f    -1.442695e+00:f              
        sync.nop                             null                             {Compacted,F@4}
        math.exp (8|M0)          r19.0<1>:f    r7.0<1;1,0>:f                    {$6}
        math.exp (8|M0)          r20.0<1>:f    r16.0<1;1,0>:f                   {@3,$7}
        add (8|M0)               r19.0<1>:f    r19.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        math.exp (8|M0)          r21.0<1>:f    r17.0<1;1,0>:f                   {@3,$8}
        add (8|M0)               r20.0<1>:f    r20.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        math.exp (8|M0)          r3.0<1>:f     r18.0<1;1,0>:f                   {@3,$9}
        add (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$9.dst}
        math.inv (8|M0)          r19.0<1>:f    r19.0<1;1,0>:f                   {@4,$10}
        math.inv (8|M0)          r20.0<1>:f    r20.0<1;1,0>:f                   {@3,$11}
        mul (8|M0)               acc0.0<1>:f   r71.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$10.dst}
        math.inv (8|M0)          r21.0<1>:f    r21.0<1;1,0>:f                   {@3,$12}
        mul (8|M0)               acc1.0<1>:f   r70.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$11.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@3,$13}
        mul (8|M0)               acc2.0<1>:f   r69.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               acc3.0<1>:f   r68.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$13.dst}
        mul (8|M0)               r71.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r70.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r69.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r68.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
L9960:
        join (8|M0)                          L13320                                
L9976:
        addc (8|M0)              r3.0<1>:ud    r47.0<1;1,0>:ud   r42.1<0;1,0>:ud  {AccWrEn,Compacted,A@3}
        mov (8|M0)               r7.0<2>:hf    r70.0<1;1,0>:f                  
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r46.0<1;0>:ud     r42.4<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.1<2>:d     r4.0<1;1,0>:d                    {I@4}
        add (8|M0)               r10.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// Load x: lane l's values 2l, 2l + 1 of the step (8 bytes per lane, the entry's row).
        send.ugm (8|M0)          r12      r8      null:0  0x0            0x04201580           {A@3,$14} // wr:2+0, rd:2; load.ugm.d32x2.a64
// Load x: lane l's values 16 + 2l, 17 + 2l of the step.
        send.ugm (8|M0)          r14      r10     null:0  0x0            0x04201580           {A@1,$15} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mov (8|M0)               r16.0<2>:hf   r68.0<1;1,0>:f                  
        mov (8|M0)               r17.0<2>:hf   r71.0<1;1,0>:f                  
        mov (8|M0)               r18.0<2>:hf   r69.0<1;1,0>:f                  
        mov (8|M0)               r17.1<2>:uw   r7.0<2;1,0>:uw                   {A@2}
        mov (8|M0)               r18.1<2>:uw   r16.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r33.0<1>:f    r17.0<1;1,0>:f                   {Compacted,I@2}
        mov (8|M0)               r25.0<1>:f    r18.0<1;1,0>:f                   {Compacted,I@1}
        mov (8|M0)               r67.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$14.dst}
        mov (8|M0)               r66.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r65.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$15.dst}
        mov (8|M0)               r64.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
// Without swiglu the values stay x; with it, x * native_recip(1 + native_exp(-x)) * up (as f16_pack).
(f0.0)  goto (8|M0)                          L10688                  L10688                
L10264:
        addc (8|M0)              r3.0<1>:ud    r51.0<1;1,0>:ud   r42.3<0;1,0>:ud  {AccWrEn,Compacted}
        mul (8|M0)               r7.0<1>:f     r67.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r50.0<1;0>:ud     r44.1<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.1<2>:d     r4.0<1;1,0>:d                    {I@4}
        add (8|M0)               r10.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// swiglu: load up, values 2l, 2l + 1 of the slot's row.
        send.ugm (8|M0)          r12      r8      null:0  0x0            0x04201580           {A@3,$1} // wr:2+0, rd:2; load.ugm.d32x2.a64
// swiglu: load up, values 16 + 2l, 17 + 2l.
        send.ugm (8|M0)          r14      r10     null:0  0x0            0x04201580           {A@1,$2} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mul (8|M0)               r16.0<1>:f    r66.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r17.0<1>:f    r65.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r18.0<1>:f    r64.0<1;1,0>:f    -1.442695e+00:f              
        sync.nop                             null                             {Compacted,F@4}
        math.exp (8|M0)          r19.0<1>:f    r7.0<1;1,0>:f                    {$3}
        math.exp (8|M0)          r20.0<1>:f    r16.0<1;1,0>:f                   {@3,$6}
        add (8|M0)               r19.0<1>:f    r19.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        math.exp (8|M0)          r21.0<1>:f    r17.0<1;1,0>:f                   {@3,$7}
        add (8|M0)               r20.0<1>:f    r20.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        math.exp (8|M0)          r3.0<1>:f     r18.0<1;1,0>:f                   {@3,$8}
        add (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$8.dst}
        math.inv (8|M0)          r19.0<1>:f    r19.0<1;1,0>:f                   {@4,$9}
        math.inv (8|M0)          r20.0<1>:f    r20.0<1;1,0>:f                   {@3,$10}
        mul (8|M0)               acc0.0<1>:f   r67.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$9.dst}
        math.inv (8|M0)          r21.0<1>:f    r21.0<1;1,0>:f                   {@3,$11}
        mul (8|M0)               acc1.0<1>:f   r66.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$10.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@3,$12}
        mul (8|M0)               acc2.0<1>:f   r65.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$12.dst}
        mul (8|M0)               r67.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r66.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r65.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r64.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
L10688:
        join (8|M0)                          L13320                                
L10704:
        addc (8|M0)              r3.0<1>:ud    r47.0<1;1,0>:ud   r44.0<0;1,0>:ud  {AccWrEn,Compacted,A@3}
        mov (8|M0)               r7.0<2>:hf    r66.0<1;1,0>:f                  
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r46.0<1;0>:ud     r43.7<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.1<2>:d     r4.0<1;1,0>:d                    {I@4}
        add (8|M0)               r10.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// Load x: lane l's values 2l, 2l + 1 of the step (8 bytes per lane, the entry's row).
        send.ugm (8|M0)          r12      r8      null:0  0x0            0x04201580           {A@3,$13} // wr:2+0, rd:2; load.ugm.d32x2.a64
// Load x: lane l's values 16 + 2l, 17 + 2l of the step.
        send.ugm (8|M0)          r14      r10     null:0  0x0            0x04201580           {A@1,$14} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mov (8|M0)               r16.0<2>:hf   r64.0<1;1,0>:f                  
        mov (8|M0)               r17.0<2>:hf   r67.0<1;1,0>:f                  
        mov (8|M0)               r18.0<2>:hf   r65.0<1;1,0>:f                  
        mov (8|M0)               r17.1<2>:uw   r7.0<2;1,0>:uw                   {A@2}
        mov (8|M0)               r18.1<2>:uw   r16.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r34.0<1>:f    r17.0<1;1,0>:f                   {Compacted,I@2}
        mov (8|M0)               r26.0<1>:f    r18.0<1;1,0>:f                   {Compacted,I@1}
        mov (8|M0)               r63.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$13.dst}
        mov (8|M0)               r62.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r61.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$14.dst}
        mov (8|M0)               r60.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
// Without swiglu the values stay x; with it, x * native_recip(1 + native_exp(-x)) * up (as f16_pack).
(f0.0)  goto (8|M0)                          L11416                  L11416                
L10992:
        addc (8|M0)              r3.0<1>:ud    r51.0<1;1,0>:ud   r43.6<0;1,0>:ud  {AccWrEn,Compacted}
        mul (8|M0)               r7.0<1>:f     r63.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r50.0<1;0>:ud     r43.5<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.1<2>:d     r4.0<1;1,0>:d                    {I@4}
        add (8|M0)               r10.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// swiglu: load up, values 2l, 2l + 1 of the slot's row.
        send.ugm (8|M0)          r12      r8      null:0  0x0            0x04201580           {A@3,$15} // wr:2+0, rd:2; load.ugm.d32x2.a64
// swiglu: load up, values 16 + 2l, 17 + 2l.
        send.ugm (8|M0)          r14      r10     null:0  0x0            0x04201580           {A@1,$1} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mul (8|M0)               r16.0<1>:f    r62.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r17.0<1>:f    r61.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r18.0<1>:f    r60.0<1;1,0>:f    -1.442695e+00:f              
        sync.nop                             null                             {Compacted,F@4}
        math.exp (8|M0)          r19.0<1>:f    r7.0<1;1,0>:f                    {$2}
        math.exp (8|M0)          r20.0<1>:f    r16.0<1;1,0>:f                   {@3,$3}
        add (8|M0)               r19.0<1>:f    r19.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        math.exp (8|M0)          r21.0<1>:f    r17.0<1;1,0>:f                   {@3,$6}
        add (8|M0)               r20.0<1>:f    r20.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        math.exp (8|M0)          r3.0<1>:f     r18.0<1;1,0>:f                   {@3,$7}
        add (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$7.dst}
        math.inv (8|M0)          r19.0<1>:f    r19.0<1;1,0>:f                   {@4,$8}
        math.inv (8|M0)          r20.0<1>:f    r20.0<1;1,0>:f                   {@3,$9}
        mul (8|M0)               acc0.0<1>:f   r63.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$8.dst}
        math.inv (8|M0)          r21.0<1>:f    r21.0<1;1,0>:f                   {@3,$10}
        mul (8|M0)               acc1.0<1>:f   r62.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$9.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@3,$11}
        mul (8|M0)               acc2.0<1>:f   r61.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc3.0<1>:f   r60.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$11.dst}
        mul (8|M0)               r63.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r62.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r61.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r60.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
L11416:
        join (8|M0)                          L13320                                
L11432:
        addc (8|M0)              r3.0<1>:ud    r47.0<1;1,0>:ud   r43.4<0;1,0>:ud  {AccWrEn,Compacted,A@3}
        mov (8|M0)               r7.0<2>:hf    r62.0<1;1,0>:f                  
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r46.0<1;0>:ud     r43.3<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.1<2>:d     r4.0<1;1,0>:d                    {I@4}
        add (8|M0)               r10.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// Load x: lane l's values 2l, 2l + 1 of the step (8 bytes per lane, the entry's row).
        send.ugm (8|M0)          r12      r8      null:0  0x0            0x04201580           {A@3,$12} // wr:2+0, rd:2; load.ugm.d32x2.a64
// Load x: lane l's values 16 + 2l, 17 + 2l of the step.
        send.ugm (8|M0)          r14      r10     null:0  0x0            0x04201580           {A@1,$13} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mov (8|M0)               r16.0<2>:hf   r60.0<1;1,0>:f                  
        mov (8|M0)               r17.0<2>:hf   r63.0<1;1,0>:f                  
        mov (8|M0)               r18.0<2>:hf   r61.0<1;1,0>:f                  
        mov (8|M0)               r17.1<2>:uw   r7.0<2;1,0>:uw                   {A@2}
        mov (8|M0)               r18.1<2>:uw   r16.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r35.0<1>:f    r17.0<1;1,0>:f                   {Compacted,I@2}
        mov (8|M0)               r27.0<1>:f    r18.0<1;1,0>:f                   {Compacted,I@1}
        mov (8|M0)               r59.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$12.dst}
        mov (8|M0)               r58.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r57.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$13.dst}
        mov (8|M0)               r56.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
// Without swiglu the values stay x; with it, x * native_recip(1 + native_exp(-x)) * up (as f16_pack).
(f0.0)  goto (8|M0)                          L12144                  L12144                
L11720:
        addc (8|M0)              r3.0<1>:ud    r51.0<1;1,0>:ud   r43.2<0;1,0>:ud  {AccWrEn,Compacted}
        mul (8|M0)               r7.0<1>:f     r59.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r50.0<1;0>:ud     r43.1<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.1<2>:d     r4.0<1;1,0>:d                    {I@4}
        add (8|M0)               r10.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// swiglu: load up, values 2l, 2l + 1 of the slot's row.
        send.ugm (8|M0)          r12      r8      null:0  0x0            0x04201580           {A@3,$14} // wr:2+0, rd:2; load.ugm.d32x2.a64
// swiglu: load up, values 16 + 2l, 17 + 2l.
        send.ugm (8|M0)          r14      r10     null:0  0x0            0x04201580           {A@1,$15} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mul (8|M0)               r16.0<1>:f    r58.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r17.0<1>:f    r57.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r18.0<1>:f    r56.0<1;1,0>:f    -1.442695e+00:f              
        sync.nop                             null                             {Compacted,F@4}
        math.exp (8|M0)          r19.0<1>:f    r7.0<1;1,0>:f                    {$1}
        math.exp (8|M0)          r20.0<1>:f    r16.0<1;1,0>:f                   {@3,$2}
        add (8|M0)               r19.0<1>:f    r19.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        math.exp (8|M0)          r21.0<1>:f    r17.0<1;1,0>:f                   {@3,$3}
        add (8|M0)               r20.0<1>:f    r20.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        math.exp (8|M0)          r3.0<1>:f     r18.0<1;1,0>:f                   {@3,$6}
        add (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$6.dst}
        math.inv (8|M0)          r19.0<1>:f    r19.0<1;1,0>:f                   {@4,$7}
        math.inv (8|M0)          r20.0<1>:f    r20.0<1;1,0>:f                   {@3,$8}
        mul (8|M0)               acc0.0<1>:f   r59.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$7.dst}
        math.inv (8|M0)          r21.0<1>:f    r21.0<1;1,0>:f                   {@3,$9}
        mul (8|M0)               acc1.0<1>:f   r58.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$8.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@3,$10}
        mul (8|M0)               acc2.0<1>:f   r57.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               acc3.0<1>:f   r56.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.dst}
        mul (8|M0)               r59.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r58.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r57.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r56.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
L12144:
        join (8|M0)                          L13320                                
L12160:
        addc (8|M0)              r3.0<1>:ud    r47.0<1;1,0>:ud   r43.0<0;1,0>:ud  {AccWrEn,Compacted,A@3}
        mov (8|M0)               r7.0<2>:hf    r58.0<1;1,0>:f                  
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r46.0<1;0>:ud     r42.7<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.1<2>:d     r4.0<1;1,0>:d                    {I@4}
        add (8|M0)               r10.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// Load x: lane l's values 2l, 2l + 1 of the step (8 bytes per lane, the entry's row).
        send.ugm (8|M0)          r12      r8      null:0  0x0            0x04201580           {A@3,$11} // wr:2+0, rd:2; load.ugm.d32x2.a64
// Load x: lane l's values 16 + 2l, 17 + 2l of the step.
        send.ugm (8|M0)          r14      r10     null:0  0x0            0x04201580           {A@1,$12} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mov (8|M0)               r16.0<2>:hf   r56.0<1;1,0>:f                  
        mov (8|M0)               r17.0<2>:hf   r59.0<1;1,0>:f                  
        mov (8|M0)               r18.0<2>:hf   r57.0<1;1,0>:f                  
        mov (8|M0)               r17.1<2>:uw   r7.0<2;1,0>:uw                   {A@2}
        mov (8|M0)               r18.1<2>:uw   r16.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r36.0<1>:f    r17.0<1;1,0>:f                   {Compacted,I@2}
        mov (8|M0)               r28.0<1>:f    r18.0<1;1,0>:f                   {Compacted,I@1}
        mov (8|M0)               r55.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$11.dst}
        mov (8|M0)               r54.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r53.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$12.dst}
        mov (8|M0)               r52.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
// Without swiglu the values stay x; with it, x * native_recip(1 + native_exp(-x)) * up (as f16_pack).
(f0.0)  goto (8|M0)                          L12872                  L12872                
L12448:
        addc (8|M0)              r3.0<1>:ud    r51.0<1;1,0>:ud   r42.6<0;1,0>:ud  {AccWrEn,Compacted}
        mul (8|M0)               r7.0<1>:f     r55.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r50.0<1;0>:ud     r42.5<0>:ud     
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.1<2>:d     r4.0<1;1,0>:d                    {I@4}
        add (8|M0)               r10.1<2>:ud   r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// swiglu: load up, values 2l, 2l + 1 of the slot's row.
        send.ugm (8|M0)          r12      r8      null:0  0x0            0x04201580           {A@3,$13} // wr:2+0, rd:2; load.ugm.d32x2.a64
// swiglu: load up, values 16 + 2l, 17 + 2l.
        send.ugm (8|M0)          r14      r10     null:0  0x0            0x04201580           {A@1,$14} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mul (8|M0)               r16.0<1>:f    r54.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r17.0<1>:f    r53.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r18.0<1>:f    r52.0<1;1,0>:f    -1.442695e+00:f              
        sync.nop                             null                             {Compacted,F@4}
        math.exp (8|M0)          r19.0<1>:f    r7.0<1;1,0>:f                    {$15}
        math.exp (8|M0)          r20.0<1>:f    r16.0<1;1,0>:f                   {@3,$1}
        add (8|M0)               r19.0<1>:f    r19.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        math.exp (8|M0)          r21.0<1>:f    r17.0<1;1,0>:f                   {@3,$2}
        add (8|M0)               r20.0<1>:f    r20.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        math.exp (8|M0)          r3.0<1>:f     r18.0<1;1,0>:f                   {@3,$3}
        add (8|M0)               r21.0<1>:f    r21.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        add (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,$3.dst}
        math.inv (8|M0)          r19.0<1>:f    r19.0<1;1,0>:f                   {@4,$6}
        math.inv (8|M0)          r20.0<1>:f    r20.0<1;1,0>:f                   {@3,$7}
        mul (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$6.dst}
        math.inv (8|M0)          r21.0<1>:f    r21.0<1;1,0>:f                   {@3,$8}
        mul (8|M0)               acc1.0<1>:f   r54.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$7.dst}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@3,$9}
        mul (8|M0)               acc2.0<1>:f   r53.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               acc3.0<1>:f   r52.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
        mul (8|M0)               r55.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r54.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r53.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r52.0<1>:f    acc3.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
L12872:
        join (8|M0)                          L13320                                
L12888:
(W)     shl (1|M0)               r7.0<1>:d     r39.3<0;1,0>:d    7:w               {Compacted}
        mov (8|M0)               r4.0<2>:hf    r54.0<1;1,0>:f                   {F@3}
(W)     addc (1|M0)              r8.0<1>:ud    r39.2<0;1,0>:ud   r7.0<0;1,0>:ud   {AccWrEn,I@1}
        mov (8|M0)               r3.0<2>:hf    r55.0<1;1,0>:f                  
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r3.1<2>:uw    r4.0<2;1,0>:uw                   {A@1}
(W)     shl (1|M0)               r8.2<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r8.1<1>:ud    r9.0<0;1,0>:ud    r39.1<0;1,0>:ud  {I@3}
        mov (8|M0)               r6.0<2>:hf    r52.0<1;1,0>:f                  
(W)     shr (1|M0)               r10.0<1>:ud   r8.0<0;1,0>:ud    30:w              
        mov (8|M0)               r37.0<1>:f    r3.0<1;1,0>:f                    {Compacted,I@4}
(W)     shl (1|M0)               r4.0<1>:d     r8.1<0;1,0>:d     2:w               {Compacted,I@2}
(W)     addc (1|M0)              r3.0<1>:ud    r8.2<0;1,0>:ud    r39.0<0;1,0>:ud  {AccWrEn,F@1}
        mov (8|M0)               r5.0<2>:hf    r53.0<1;1,0>:f                  
(W)     or (1|M0)                r12.0<1>:d    r4.0<0;1,0>:d     r10.0<0;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r5.1<2>:uw    r6.0<2;1,0>:uw                   {F@1}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0x100:ud              {AccWrEn,I@4}
(W)     add (1|M0)               r39.3<1>:d    r39.3<0;1,0>:d    8:w               {Compacted}
(W)     add3 (1|M0)              r3.1<1>:ud    r11.0<0;0>:ud     r12.0<0;0>:ud     r39.5<0>:ud      {I@3}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.2<2>:d     r3.0<0;1,0>:d                   
(W)     mov (1|M0)               r6.2<2>:d     r6.0<0;1,0>:d                    {I@5}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r39.3<0;1,0>:ud   r39.4<0;1,0>:ud  {I@5}
(W)     mov (1|M0)               r3.3<2>:d     r3.1<0;1,0>:d                    {I@5}
(W)     add (1|M0)               r6.3<2>:ud    r7.0<0;1,0>:ud    r3.1<0;1,0>:ud   {I@5}
        mov (8|M0)               r29.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
(W)     mov (2|M0)               r5.0<1>:ud    r3.2<1;1,0>:ud                   {A@1}
(W)     mov (2|M0)               r4.0<1>:ud    r6.2<1;1,0>:ud                   {I@2}
// Block write of one A operand of the step (64 dwords at tile + g * 128, the high one 64 dwords further).
(W)     send.ugm (1|M0)          null     r5      r30:8   0x0            0x0200E784           {A@2,$4} // wr:1+8, rd:0; store.ugm.d64x32t.a64
// Block write of the other A operand.
(W)     send.ugm (1|M0)          null     r4      r22:8   0x0            0x0200E784           {A@1,$5} // wr:1+8, rd:0; store.ugm.d64x32t.a64
// Next step of this subgroup.
(f0.1)  goto.b (8|M0)                        L13320                  L7056                
L13320:
        join (8|M0)                          L13336                                
L13336:
(W)     mov (8|M0)               r127.0<1>:f   r38.0<1;1,0>:f                   {Compacted,$0.src}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L13360:
(W)     mov (16|M0)              null<1>:ud    0x3E394B3D:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9A42A28F:ud                             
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
