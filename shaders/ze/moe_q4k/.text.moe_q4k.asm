// moe_q4k(x, weights, routes, y, k, n, stride): one token's Q4_K down projections over the routed experts.
// SIMD8; eight rows per thread, lane = row, one 256-weight block per outer step. Baseline moe_q4k.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Load the arguments.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r59.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.3<1>:d     r59.1<0;1,0>:d    7:w               {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r59.8<0;1,0>:ub   3:w              
(W)     add (1|M0)               r61.0<1>:d    r2.3<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r61.0<0;1,0>:ud   r2.1<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L6992                  L6992                
L184:
(W)     mov (1|M0)               r61.1<1>:d    r59.6<0;1,0>:d                  
(W)     shr (1|M0)               r61.2<1>:ud   r2.0<0;1,0>:ud    8:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r61.1<0;1,0>:ud   r2.4<0;1,0>:uw   {I@2}
(W)     shl (1|M0)               r5.0<1>:d     r61.1<0;1,0>:d    2:w               {Compacted}
(W)     mach (1|M0)              r4.0<1>:ud    r61.1<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r6.0<1>:ud    r61.1<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@4}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r61.2<0;1,0>:d    0:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r6.0<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     mov (8|M0)               r63.0<1>:w    0x76543210:v                              
// Load routes[slot], the group's expert.
(W)     send.ugm (1|M0)          r11      r10     null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r61.5<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r61.6<1>:d    r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r61.4<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r61.3<1>:ud   r3.0<0;1,0>:ud                  
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   r2.2<0;1,0>:uw   {$1.dst}
(W)     mach (1|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   r61.0<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r19.0<1>:ud   r14.0<0;1,0>:ud   3:w               {I@2}
(W)     add (1|M0)               r16.0<1>:ud   r15.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted,I@2}
(W)     shl (1|M0)               r18.0<1>:d    r16.0<0;1,0>:d    29:w               {Compacted,I@1}
(W)     shr (1|M0)               r17.0<1>:ud   r16.0<0;1,0>:ud   3:w              
(W)     or (1|M0)                r20.0<1>:d    r19.0<0;1,0>:d    r18.0<0;1,0>:d   {Compacted,I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r20.0<0;1,0>:ud   r61.4<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r22.0<1>:ud   r20.0<0;1,0>:ud   r61.2<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r61.2<0;1,0>:ud   r17.0<0;1,0>:uw 
(W)     mach (1|M0)              r23.0<1>:d    r61.2<0;1,0>:ud   r17.0<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:ud  r21.0<0;1,0>:ud   0x480:uw              {I@3}
(W)     mach (1|M0)              r26.0<1>:ud   r21.0<0;1,0>:ud   0x480:ud              {AccWrEn}
(W)     add (1|M0)               r24.0<1>:d    r22.0<0;1,0>:d    r23.0<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r25.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r27.0<1>:d    r24.0<0;1,0>:d    0x480:uw              {I@2}
(W)     addc (1|M0)              r79.0<1>:ud   r25.0<0;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r30.0<1>:d    r26.0<0;1,0>:d    r27.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r31.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r61.7<1>:ud   r31.0<0;0>:ud     r30.0<0;0>:ud     r1.3<0>:ud       {I@1}
(~f0.1) goto (8|M0)                          L784                  L784                
L760:
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L784                  L6752                
L784:
        join (8|M0)                          L6752                                
L800:
(W)     mov (1|M0)               r63.4<1>:d    0:w                              
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r63.5<1>:d    r79.0<0;1,0>:d                  
// Loop over the k / 256 blocks.
L840:
(W)     addc (1|M0)              r3.0<1>:ud    r63.5<0;1,0>:ud   0x10:ud              {AccWrEn,I@1}
(W)     mov (1|M0)               r5.0<2>:d     r63.5<0;1,0>:d                  
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.1<2>:d     r61.7<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@4}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r61.7<0;1,0>:ud  {I@2}
(W)     mov (2|M0)               r7.0<1>:f     r5.0<1;1,0>:f                    {Compacted,I@2}
(W)     mov (2|M0)               r8.0<1>:f     r6.0<1;1,0>:f                    {Compacted,A@1}
        sync.nop                             null                             {Compacted,$3.src}
// Block read: the eight rows' f16 d or dmin.
(W)     send.ugm (1|M0)          r9       r7      null:0  0x0            0x0210B580           {A@2,$7} // wr:1+0, rd:1; load.ugm.d32x4t.a64
// Block read: the eight rows' f16 d or dmin.
(W)     send.ugm (1|M0)          r10      r8      null:0  0x0            0x0210B580           {A@1,$8} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     addc (1|M0)              r11.0<1>:ud   r63.5<0;1,0>:ud   0x20:ud              {AccWrEn}
(W)     shl (1|M0)               r17.0<1>:d    r63.4<0;1,0>:d    8:w               {Compacted}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r63.5<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r23.0<2>:f    r11.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r15.0<1>:ud   r63.5<0;1,0>:ud   0x60:ud              {AccWrEn}
(W)     add (1|M0)               r23.1<2>:ud   r12.0<0;1,0>:ud   r61.7<0;1,0>:ud  {I@4}
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r89.0<1>:ud   r63.5<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r24.0<2>:f    r13.0<0;1,0>:f                   {Compacted,I@6}
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r19.0<1>:ud   r61.3<0;1,0>:ud   r17.0<0;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r24.1<2>:ud   r14.0<0;1,0>:ud   r61.7<0;1,0>:ud  {I@7}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r22.0<1>:d    r19.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     add (1|M0)               r21.0<1>:ud   r20.0<0;1,0>:ud   r61.4<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r25.0<2>:f    r15.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r25.1<2>:ud   r16.0<0;1,0>:ud   r61.7<0;1,0>:ud 
(W)     shr (1|M0)               r26.0<1>:ud   r19.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r90.0<1>:ud   r22.0<0;1,0>:ud   r61.5<0;1,0>:ud  {AccWrEn,I@4}
(W)     shl (1|M0)               r27.0<1>:d    r21.0<0;1,0>:d    2:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r28.0<1>:f    r23.0<1;1,0>:f                   {Compacted,F@3}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (2|M0)               r29.0<1>:f    r24.0<1;1,0>:f                   {Compacted,F@3}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (2|M0)               r30.0<1>:f    r25.0<1;1,0>:f                   {Compacted,A@3}
(W)     mov (1|M0)               r34.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r32.0<1>:d    r27.0<0;1,0>:d    r26.0<0;1,0>:d   {Compacted,I@2}
// Block read: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r86      r28     null:0  0x0            0x0210C580           {A@3,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,F@2}
// Block read: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r87      r29     null:0  0x0            0x0210C580           {$6} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,F@1}
// Block read: one of the eight rows' three scale words.
(W)     send.ugm (1|M0)          r88      r30     null:0  0x0            0x0210C580           {$5} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r79.1<1>:d    15:w                              
(W)     mov (1|M0)               r79.2<1>:d    0:w                              
(W)     add (1|M0)               r63.6<1>:ud   r18.0<0;1,0>:ud   r61.7<0;1,0>:ud 
(W)     add3 (1|M0)              r63.7<1>:ud   r34.0<0;0>:ud     r32.0<0;0>:ud     r61.6<0>:ud      {I@4}
        mov (8|M0)               r84.0<1>:f    r9.0<1;1,0>:hf                   {$7.dst}
        mov (8|M0)               r85.0<1>:f    r10.0<1;1,0>:hf                  {$8.dst}
// Loop over the four sub-block pairs.
L1464:
(W)     shl (1|M0)               r2.3<1>:d     r79.2<0;1,0>:d    8:w               {I@3}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r79.2<0;1,0>:ud   0x2:uw             
(W)     addc (1|M0)              r3.0<1>:ud    r89.0<0;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r79.3<1>:d    r79.2<0;1,0>:d    1:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r5.1<2>:ud    r4.0<0;1,0>:ud    r63.6<0;1,0>:ud  {I@1}
(W)     shl (1|M0)               r79.4<1>:d    r79.2<0;1,0>:d    4:w              
(W)     mov (2|M0)               r6.0<1>:f     r5.0<1;1,0>:f                    {Compacted,A@1}
(W)     addc (1|M0)              r7.0<1>:ud    r6.0<0;1,0>:ud    0x80:ud              {AccWrEn,F@1}
// Block read: 16 of the pair's 32 nibble words (two for each of the eight rows).
(W)     send.ugm (1|M0)          r91      r6      null:0  0x0            0x0240E580           {$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud  r6.1<0;1,0>:ud  
(W)     mov (1|M0)               r9.0<1>:f     r7.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r9.1<1>:ud    r8.0<0;1,0>:ud                   {I@1}
// Block read: 16 of the pair's 32 nibble words (two for each of the eight rows).
(W)     send.ugm (1|M0)          r95      r9      null:0  0x0            0x0240E580           {A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(f1.1)  goto (8|M0)                          L1872                  L1872                
L1688:
(W)     add (1|M0)               r2.3<1>:d     r79.4<0;1,0>:d    -32:w              
        sync.nop                             null                             {Compacted,$4.dst}
        shr (8|M0)               acc0.0<1>:ud  r86.0<1;1,0>:ud   r2.3<0;1,0>:d    {I@1}
        shr (8|M0)               acc2.0<1>:ud  r87.0<1;1,0>:ud   r2.3<0;1,0>:d    {$6.dst}
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r88.0<1;1,0>:ud   r2.3<0;1,0>:d    {$5.dst}
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r99.0<1>:ud   acc0.0<1;0>:ud    r79.1<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r100.0<1>:ud  acc0.0<1;0>:ud    r79.1<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L1872                  L1936                
L1872:
        join (8|M0)                          L1936                                
L1888:
        shr (8|M0)               r3.0<1>:ud    r86.0<1;1,0>:ud   r79.4<0;1,0>:d   {$4.dst}
        shr (8|M0)               r4.0<1>:ud    r87.0<1;1,0>:ud   r79.4<0;1,0>:d   {$6.dst}
        and (8|M0)               r99.0<1>:d    r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r100.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L1936:
        join (8|M0)                          L6616                                
L1952:
(W)     shl (1|M0)               r2.3<1>:d     r79.2<0;1,0>:d    6:w              
        shr (8|M0)               r25.0<1>:ud   r91.0<1;1,0>:ud   24:w               {$2.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.3<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r90.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@2}
        mov (8|M0)               r26.0<1>:f    r99.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:d     r4.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r7.0<1>:ud    r6.0<0;0>:ud      r63.7<0;0>:ud     r5.0<0>:ud       {I@2}
(W)     addc (1|M0)              r9.0<1>:ud    r4.0<0;1,0>:ud    0x20:ud              {AccWrEn,$3.src}
(W)     mov (1|M0)               r8.1<2>:d     r7.0<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// Load 8 floats of x, the same for every lane.
(W)     send.ugm (1|M0)          r12      r8      null:0  0x0            0x0210C580           {A@2,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r14.0<2>:d    r9.0<0;1,0>:d                   
(W)     addc (1|M0)              r15.0<1>:ud   r4.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     add (1|M0)               r14.1<2>:ud   r13.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// Load 8 floats of x, the same for every lane.
(W)     send.ugm (1|M0)          r16      r14     null:0  0x0            0x0210C580           {A@2,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r18.0<2>:d    r15.0<0;1,0>:d                  
(W)     addc (1|M0)              r19.0<1>:ud   r4.0<0;1,0>:ud    0x60:ud              {AccWrEn}
(W)     add (1|M0)               r18.1<2>:ud   r17.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// Load 8 floats of x, the same for every lane.
(W)     send.ugm (1|M0)          r20      r18     null:0  0x0            0x0210C580           {A@2,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r22.0<2>:d    r19.0<0;1,0>:d                  
(W)     add (1|M0)               r22.1<2>:ud   r21.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r27.0<1>:f    r100.0<1;1,0>:ud                 {Compacted}
// Load 8 floats of x, the same for every lane.
(W)     send.ugm (1|M0)          r24      r22     null:0  0x0            0x0210C580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        shr (8|M0)               r28.0<1>:ud   r91.0<1;1,0>:ud   16:w               {$4.src}
        shr (8|M0)               r29.0<1>:ud   r92.0<1;1,0>:ud   24:w               {$6.src}
        and (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r33.0<1>:ud   r91.0<1;1,0>:ud   8:w              
        shr (8|M0)               r37.0<1>:ud   r92.0<1;1,0>:ud   16:w              
        shr (8|M0)               r38.0<1>:ud   r93.0<1;1,0>:ud   24:w              
        mul (8|M0)               acc0.0<1>:f   r84.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r85.0<1;1,0>:f    -r27.0<1;1,0>:f  {Compacted,F@2}
        and (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    15:w               {Compacted,I@6}
        and (8|M0)               r29.0<1>:d    r29.0<1;1,0>:d    15:w               {Compacted,I@6}
        mov (8|M0)               r36.0<1>:f    r25.0<1;1,0>:ud                  {Compacted,I@6}
        shr (8|M0)               r42.0<1>:ud   r92.0<1;1,0>:ud   8:w              
        shr (8|M0)               r45.0<1>:ud   r93.0<1;1,0>:ud   16:w              
        shr (8|M0)               r46.0<1>:ud   r94.0<1;1,0>:ud   24:w              
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    15:w               {Compacted,I@7}
        mov (8|M0)               r40.0<1>:f    r28.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r44.0<1>:f    r29.0<1;1,0>:ud                  {Compacted,I@7}
        mad (8|M0)               acc2.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r36.0<1>:f       {F@3}
        and (8|M0)               r47.0<1>:d    r91.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r54.0<1>:ud   r93.0<1;1,0>:ud   8:w              
        shr (8|M0)               r57.0<1>:ud   r94.0<1;1,0>:ud   16:w              
        shr (8|M0)               r58.0<1>:ud   r95.0<1;1,0>:ud   24:w               {$3.dst}
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r46.0<1>:d    r46.0<1;1,0>:d    15:w               {Compacted,I@7}
        mov (8|M0)               r48.0<1>:f    r33.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r52.0<1>:f    r37.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r56.0<1>:f    r38.0<1;1,0>:ud                  {Compacted,I@7}
        mad (8|M0)               r50.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r40.0<1>:f       {F@6}
        mad (8|M0)               acc3.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r44.0<1>:f       {F@6}
        and (8|M0)               r69.0<1>:d    r92.0<1;1,0>:d    15:w               {Compacted}
        shr (8|M0)               r78.0<1>:ud   r94.0<1;1,0>:ud   8:w              
        shr (8|M0)               r81.0<1>:ud   r95.0<1;1,0>:ud   16:w              
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r12.3<0;1,0>:f   {Compacted,$9.dst}
        shr (8|M0)               r82.0<1>:ud   r96.0<1;1,0>:ud   24:w              
        mov (8|M0)               r64.0<1>:f    r47.0<1;1,0>:ud                  {Compacted,I@7}
        and (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r58.0<1>:d    r58.0<1;1,0>:d    15:w               {Compacted,I@7}
        mov (8|M0)               r72.0<1>:f    r42.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r76.0<1>:f    r45.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r80.0<1>:f    r46.0<1;1,0>:ud                  {Compacted,I@7}
        mad (8|M0)               r66.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r48.0<1>:f       {F@7}
        mad (8|M0)               r74.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r52.0<1>:f       {F@7}
        mad (8|M0)               r77.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r56.0<1>:f       {F@7}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r12.7<0;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r12.2<0>:f       {Compacted,F@7}
        shr (8|M0)               r34.0<1>:ud   r96.0<1;1,0>:ud   16:w              
        shr (8|M0)               r35.0<1>:ud   r97.0<1;1,0>:ud   24:w              
        and (8|M0)               r14.0<1>:d    r93.0<1;1,0>:d    15:w               {Compacted,$10.src}
        shr (8|M0)               r27.0<1>:ud   r95.0<1;1,0>:ud   8:w              
        mov (8|M0)               r9.0<1>:f     r69.0<1;1,0>:ud                  {Compacted,I@7}
        and (8|M0)               r78.0<1>:d    r78.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r81.0<1>:d    r81.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r82.0<1>:d    r82.0<1;1,0>:d    15:w               {Compacted,I@7}
        mad (8|M0)               r3.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r64.0<1>:f       {F@7}
        mov (8|M0)               r17.0<1>:f    r54.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r25.0<1>:f    r57.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r33.0<1>:f    r58.0<1;1,0>:ud                  {Compacted,I@7}
        mad (8|M0)               r10.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r72.0<1>:f      
        mad (8|M0)               r22.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r76.0<1>:f       {$12.src}
        mad (8|M0)               r26.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r80.0<1>:f      
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               r77.0<1>:f    r77.0<1;1,0>:f    r16.3<0;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    acc3.0<1;0>:f     r74.0<1;0>:f      r12.6<0>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     acc2.0<1;0>:f     r66.0<1;0>:f      r12.1<0>:f       {Compacted}
        shr (8|M0)               r65.0<1>:ud   r97.0<1;1,0>:ud   16:w              
        and (8|M0)               r45.0<1>:d    r94.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    15:w               {Compacted,I@7}
        mov (8|M0)               r41.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@7}
        and (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    15:w               {Compacted,I@7}
        mad (8|M0)               r38.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r9.0<1>:f       
        mov (8|M0)               r48.0<1>:f    r78.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r56.0<1>:f    r81.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r64.0<1>:f    r82.0<1;1,0>:ud                  {Compacted,I@6}
        mad (8|M0)               r42.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r17.0<1>:f      
        mad (8|M0)               r54.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r25.0<1>:f      
        shr (8|M0)               r58.0<1>:ud   r96.0<1;1,0>:ud   8:w              
        mad (8|M0)               r57.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r33.0<1>:f      
        mul (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    r16.7<0;1,0>:f   {Compacted}
        mad (8|M0)               r44.0<1>:f    r77.0<1;0>:f      r22.0<1;0>:f      r16.2<0>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    r13.0<1;0>:f      r10.0<1;0>:f      r12.5<0>:f       {Compacted}
        shr (8|M0)               r66.0<1>:ud   r98.0<1;1,0>:ud   24:w              
        mad (8|M0)               r36.0<1>:f    r8.0<1;0>:f       r3.0<1;0>:f       r12.0<0>:f       {Compacted}
        shr (8|M0)               r6.0<1>:ud    r97.0<1;1,0>:ud   8:w              
        and (8|M0)               r65.0<1>:d    r65.0<1;1,0>:d    15:w               {Compacted,I@7}
        mov (8|M0)               r73.0<1>:f    r45.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r4.0<1>:f     r34.0<1;1,0>:ud                  {Compacted,I@7}
        mad (8|M0)               r70.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r41.0<1>:f      
        mov (8|M0)               r80.0<1>:f    r27.0<1;1,0>:ud                  {Compacted,I@5}
        shr (8|M0)               r9.0<1>:ud    r98.0<1;1,0>:ud   16:w              
        mad (8|M0)               r74.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r48.0<1>:f      
        mad (8|M0)               r82.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r56.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r64.0<1>:f      
        and (8|M0)               r58.0<1>:d    r58.0<1;1,0>:d    15:w               {Compacted,I@5}
        mul (8|M0)               acc3.0<1>:f   r57.0<1;1,0>:f    r20.3<0;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               r76.0<1>:f    r26.0<1;0>:f      r54.0<1;0>:f      r16.6<0>:f       {Compacted}
        and (8|M0)               r77.0<1>:d    r95.0<1;1,0>:d    15:w               {Compacted}
        mad (8|M0)               r72.0<1>:f    r44.0<1;0>:f      r42.0<1;0>:f      r16.1<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r40.0<1;0>:f      r38.0<1;0>:f      r12.4<0>:f       {Compacted}
        mov (8|M0)               r8.0<1>:f     r35.0<1;1,0>:ud                  {Compacted}
        and (8|M0)               r66.0<1>:d    r66.0<1;1,0>:d    15:w               {Compacted,I@6}
        add (8|M0)               r67.0<1>:f    r83.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        and (8|M0)               r29.0<1>:d    r96.0<1;1,0>:d    15:w               {Compacted}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted,I@7}
        mad (8|M0)               r14.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r73.0<1>:f      
        mad (8|M0)               r34.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r4.0<1>:f       
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     15:w               {Compacted,I@6}
        mul (8|M0)               r5.0<1>:f     acc2.0<1;1,0>:f   r20.7<0;1,0>:f   {Compacted}
        mov (8|M0)               r33.0<1>:f    r58.0<1;1,0>:ud                  {Compacted,I@6}
        mad (8|M0)               r26.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r80.0<1>:f      
        mad (8|M0)               r28.0<1>:f    acc3.0<1;0>:f     r82.0<1;0>:f      r20.2<0>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r76.0<1;0>:f      r74.0<1;0>:f      r16.5<0>:f       {Compacted,F@7}
        mov (8|M0)               r21.0<1>:f    r77.0<1;1,0>:ud                  {Compacted,I@5}
        mad (8|M0)               r11.0<1>:f    r72.0<1;0>:f      r70.0<1;0>:f      r16.0<0>:f       {Compacted}
        shr (8|M0)               r38.0<1>:ud   r98.0<1;1,0>:ud   8:w              
        mad (8|M0)               r37.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r8.0<1>:f        {F@7}
        mov (8|M0)               r36.0<1>:f    r65.0<1;1,0>:ud                  {Compacted}
        mov (8|M0)               r40.0<1>:f    r66.0<1;1,0>:ud                  {Compacted,I@5}
        add (8|M0)               r10.0<1>:f    r67.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted}
        and (8|M0)               r53.0<1>:d    r97.0<1;1,0>:d    15:w               {Compacted}
        mov (8|M0)               r49.0<1>:f    r29.0<1;1,0>:ud                  {Compacted,I@5}
        mov (8|M0)               r56.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@4}
        mov (8|M0)               r64.0<1>:f    r9.0<1;1,0>:ud                   {Compacted,I@3}
        mad (8|M0)               r52.0<1>:f    r5.0<1;0>:f       r34.0<1;0>:f      r20.6<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r33.0<1>:f      
        mad (8|M0)               r48.0<1>:f    r28.0<1;0>:f      r26.0<1;0>:f      r20.1<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r17.0<1;0>:f      r14.0<1;0>:f      r16.4<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r21.0<1>:f      
        and (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    15:w               {Compacted,I@2}
        mul (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    r24.3<0;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               r62.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r36.0<1>:f      
        mad (8|M0)               r65.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r40.0<1>:f      
        add (8|M0)               r41.0<1>:f    r10.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        and (8|M0)               r77.0<1>:d    r98.0<1;1,0>:d    15:w               {Compacted}
        mov (8|M0)               r73.0<1>:f    r53.0<1;1,0>:ud                  {Compacted,I@3}
        mad (8|M0)               r70.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r49.0<1>:f      
        mad (8|M0)               r74.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r56.0<1>:f      
        mad (8|M0)               r82.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               r72.0<1>:f    r52.0<1;0>:f      r50.0<1;0>:f      r20.5<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r48.0<1;0>:f      r43.0<1;0>:f      r20.0<0>:f       {Compacted,F@7}
        mov (8|M0)               r80.0<1>:f    r38.0<1;1,0>:ud                  {Compacted,I@2}
        mad (8|M0)               r76.0<1>:f    r37.0<1;0>:f      r62.0<1;0>:f      r24.2<0>:f       {Compacted,F@7}
        mul (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    r24.7<0;1,0>:f   {Compacted,F@7}
        add (8|M0)               r66.0<1>:f    r41.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r9.0<1>:f     r77.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               r6.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r73.0<1>:f       {F@7}
        mad (8|M0)               r4.0<1>:f     r72.0<1;0>:f      r70.0<1;0>:f      r20.4<0>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r80.0<1>:f       {F@7}
        mad (8|M0)               acc3.0<1>:f   r76.0<1;0>:f      r74.0<1;0>:f      r24.1<0>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r65.0<1;0>:f      r82.0<1;0>:f      r24.6<0>:f       {Compacted,F@7}
        add (8|M0)               r3.0<1>:f     r66.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r9.0<1>:f        {F@7}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r6.0<1;0>:f       r24.0<0>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r24.5<0>:f       {Compacted,F@6}
        add (8|M0)               acc3.0<1>:f   r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@4}
(W)     add (1|M0)               r79.5<1>:d    r79.3<0;1,0>:d    1:w              
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r24.4<0>:f      
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
(W)     shl (1|M0)               r79.6<1>:d    r79.5<0;1,0>:d    3:w               {I@1}
        add (8|M0)               r101.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
(f1.1)  goto (8|M0)                          L4288                  L4288                
L4112:
(W)     add (1|M0)               r2.3<1>:d     r79.6<0;1,0>:d    -32:w               {I@2}
        shr (8|M0)               acc0.0<1>:ud  r86.0<1;1,0>:ud   r2.3<0;1,0>:d    {A@1}
        shr (8|M0)               acc2.0<1>:ud  r87.0<1;1,0>:ud   r2.3<0;1,0>:d   
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               acc0.0<1>:ud  r88.0<1;1,0>:ud   r2.3<0;1,0>:d    {$5.dst}
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r102.0<1>:ud  acc0.0<1;0>:ud    r79.1<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r103.0<1>:ud  acc0.0<1;0>:ud    r79.1<0;0>:ud     r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L4288                  L4352                
L4288:
        join (8|M0)                          L4352                                
L4304:
        shr (8|M0)               r3.0<1>:ud    r86.0<1;1,0>:ud   r79.6<0;1,0>:d  
        shr (8|M0)               r4.0<1>:ud    r87.0<1;1,0>:ud   r79.6<0;1,0>:d  
        and (8|M0)               r102.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r103.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L4352:
        join (8|M0)                          L6616                                
L4368:
(W)     shl (1|M0)               r2.3<1>:d     r79.5<0;1,0>:d    5:w              
        mov (8|M0)               r25.0<1>:f    r102.0<1;1,0>:ud                 {Compacted,I@4}
(W)     shl (1|M0)               r3.0<1>:d     r2.3<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r5.0<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r4.0<1>:ud    r90.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@2}
        mov (8|M0)               r26.0<1>:f    r103.0<1;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:d     r4.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r7.0<1>:ud    r6.0<0;0>:ud      r63.7<0;0>:ud     r5.0<0>:ud       {I@2}
(W)     addc (1|M0)              r9.0<1>:ud    r4.0<0;1,0>:ud    0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r8.1<2>:d     r7.0<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// Load 8 floats of x, the same for every lane.
(W)     send.ugm (1|M0)          r12      r8      null:0  0x0            0x0210C580           {A@2,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r14.0<2>:d    r9.0<0;1,0>:d                   
(W)     addc (1|M0)              r15.0<1>:ud   r4.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     add (1|M0)               r14.1<2>:ud   r13.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// Load 8 floats of x, the same for every lane.
(W)     send.ugm (1|M0)          r16      r14     null:0  0x0            0x0210C580           {A@2,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r18.0<2>:d    r15.0<0;1,0>:d                  
(W)     addc (1|M0)              r19.0<1>:ud   r4.0<0;1,0>:ud    0x60:ud              {AccWrEn}
(W)     add (1|M0)               r18.1<2>:ud   r17.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// Load 8 floats of x, the same for every lane.
(W)     send.ugm (1|M0)          r20      r18     null:0  0x0            0x0210C580           {A@2,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r22.0<2>:d    r19.0<0;1,0>:d                  
(W)     add (1|M0)               r22.1<2>:ud   r21.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
        shr (8|M0)               r27.0<1>:ud   r91.0<1;1,0>:ud   20:w              
// Load 8 floats of x, the same for every lane.
(W)     send.ugm (1|M0)          r24      r22     null:0  0x0            0x0210C580           {A@2,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        shr (8|M0)               r28.0<1>:ud   r91.0<1;1,0>:ud   28:w              
        shr (8|M0)               r33.0<1>:ud   r91.0<1;1,0>:ud   12:w              
        shr (8|M0)               r37.0<1>:ud   r92.0<1;1,0>:ud   20:w              
        shr (8|M0)               r38.0<1>:ud   r92.0<1;1,0>:ud   28:w              
        mul (8|M0)               acc0.0<1>:f   r84.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,F@2}
        mul (8|M0)               acc1.0<1>:f   r85.0<1;1,0>:f    -r26.0<1;1,0>:f  {Compacted,F@2}
        and (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    15:w               {Compacted,I@5}
        mov (8|M0)               r36.0<1>:f    r28.0<1;1,0>:ud                  {Compacted,I@5}
        shr (8|M0)               r39.0<1>:ud   r91.0<1;1,0>:ud   4:w              
        shr (8|M0)               r42.0<1>:ud   r92.0<1;1,0>:ud   12:w              
        shr (8|M0)               r45.0<1>:ud   r93.0<1;1,0>:ud   20:w              
        shr (8|M0)               r46.0<1>:ud   r93.0<1;1,0>:ud   28:w              
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    15:w               {Compacted,I@7}
        mov (8|M0)               r44.0<1>:f    r38.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r40.0<1>:f    r27.0<1;1,0>:ud                  {Compacted,I@7}
        mad (8|M0)               r41.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r36.0<1>:f       {F@3}
        shr (8|M0)               r51.0<1>:ud   r92.0<1;1,0>:ud   4:w              
        shr (8|M0)               r54.0<1>:ud   r93.0<1;1,0>:ud   12:w              
        shr (8|M0)               r57.0<1>:ud   r94.0<1;1,0>:ud   20:w              
        shr (8|M0)               r58.0<1>:ud   r94.0<1;1,0>:ud   28:w              
        and (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    15:w               {Compacted,I@7}
        mov (8|M0)               r56.0<1>:f    r46.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r48.0<1>:f    r33.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r52.0<1>:f    r37.0<1;1,0>:ud                  {Compacted,I@7}
        mad (8|M0)               r53.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r44.0<1>:f       {F@6}
        mad (8|M0)               acc2.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r40.0<1>:f       {F@6}
        shr (8|M0)               r71.0<1>:ud   r93.0<1;1,0>:ud   4:w              
        shr (8|M0)               r74.0<1>:ud   r94.0<1;1,0>:ud   12:w              
        shr (8|M0)               r77.0<1>:ud   r95.0<1;1,0>:ud   20:w              
        shr (8|M0)               r78.0<1>:ud   r95.0<1;1,0>:ud   28:w              
        and (8|M0)               r51.0<1>:d    r51.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r54.0<1>:d    r54.0<1;1,0>:d    15:w               {Compacted,I@7}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               acc3.0<1>:f   r41.0<1;1,0>:f    r12.3<0;1,0>:f   {Compacted,F@6}
        and (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    15:w               {Compacted,I@7}
        mov (8|M0)               r76.0<1>:f    r58.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r64.0<1>:f    r39.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r69.0<1>:f    r42.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r72.0<1>:f    r45.0<1;1,0>:ud                  {Compacted,I@7}
        mad (8|M0)               r73.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r56.0<1>:f       {F@7}
        mad (8|M0)               r66.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r48.0<1>:f       {F@7}
        mad (8|M0)               r70.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r52.0<1>:f       {F@7}
        mul (8|M0)               r53.0<1>:f    r53.0<1;1,0>:f    r12.7<0;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     acc2.0<1;0>:f     r12.2<0>:f      
        shr (8|M0)               r23.0<1>:ud   r96.0<1;1,0>:ud   28:w              
        shr (8|M0)               r15.0<1>:ud   r94.0<1;1,0>:ud   4:w              
        shr (8|M0)               r19.0<1>:ud   r95.0<1;1,0>:ud   12:w              
        shr (8|M0)               r22.0<1>:ud   r96.0<1;1,0>:ud   20:w               {$0.src}
        and (8|M0)               r71.0<1>:d    r71.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r74.0<1>:d    r74.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r77.0<1>:d    r77.0<1;1,0>:d    15:w               {Compacted,I@7}
        mov (8|M0)               r21.0<1>:f    r78.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r4.0<1>:f     r51.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r9.0<1>:f     r54.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r17.0<1>:f    r57.0<1;1,0>:ud                  {Compacted,I@7}
        mad (8|M0)               r18.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r76.0<1>:f       {$15.src}
        mad (8|M0)               r82.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               r6.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r69.0<1>:f      
        mad (8|M0)               r14.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r72.0<1>:f       {$14.src}
        mul (8|M0)               acc3.0<1>:f   r73.0<1;1,0>:f    r16.3<0;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               r8.0<1>:f     r53.0<1;0>:f      r70.0<1;0>:f      r12.6<0>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r12.1<0>:f       {Compacted}
        shr (8|M0)               r46.0<1>:ud   r97.0<1;1,0>:ud   28:w              
        shr (8|M0)               r39.0<1>:ud   r95.0<1;1,0>:ud   4:w              
        shr (8|M0)               r42.0<1>:ud   r96.0<1;1,0>:ud   12:w              
        shr (8|M0)               r45.0<1>:ud   r97.0<1;1,0>:ud   20:w              
        mov (8|M0)               r44.0<1>:f    r23.0<1;1,0>:ud                  {Compacted,I@7}
        and (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    15:w               {Compacted,I@7}
        mov (8|M0)               r33.0<1>:f    r71.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r37.0<1>:f    r74.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r40.0<1>:f    r77.0<1;1,0>:ud                  {Compacted,I@7}
        mad (8|M0)               r41.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r21.0<1>:f      
        mad (8|M0)               r26.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r4.0<1>:f       
        mad (8|M0)               r34.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r9.0<1>:f       
        mad (8|M0)               r38.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r17.0<1>:f      
        mul (8|M0)               r18.0<1>:f    r18.0<1;1,0>:f    r16.7<0;1,0>:f   {Compacted}
        mad (8|M0)               r36.0<1>:f    acc3.0<1;0>:f     r14.0<1;0>:f      r16.2<0>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r8.0<1;0>:f       r6.0<1;0>:f       r12.5<0>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    acc2.0<1;0>:f     r82.0<1;0>:f      r12.0<0>:f       {Compacted}
        shr (8|M0)               r67.0<1>:ud   r96.0<1;1,0>:ud   4:w              
        shr (8|M0)               r70.0<1>:ud   r97.0<1;1,0>:ud   12:w              
        mov (8|M0)               r72.0<1>:f    r46.0<1;1,0>:ud                  {Compacted,I@7}
        and (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    15:w               {Compacted,I@7}
        mad (8|M0)               r69.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r44.0<1>:f      
        mov (8|M0)               r57.0<1>:f    r15.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r64.0<1>:f    r19.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r68.0<1>:f    r22.0<1;1,0>:ud                  {Compacted,I@6}
        mad (8|M0)               r54.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r33.0<1>:f      
        shr (8|M0)               r74.0<1>:ud   r98.0<1;1,0>:ud   28:w              
        mad (8|M0)               r58.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r37.0<1>:f      
        mad (8|M0)               r66.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r40.0<1>:f      
        mul (8|M0)               r41.0<1>:f    r41.0<1;1,0>:f    r20.3<0;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               r60.0<1>:f    r18.0<1;0>:f      r38.0<1;0>:f      r16.6<0>:f       {Compacted}
        shr (8|M0)               r73.0<1>:ud   r98.0<1;1,0>:ud   20:w              
        mad (8|M0)               r56.0<1>:f    r36.0<1;0>:f      r34.0<1;0>:f      r16.1<0>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r28.0<1;0>:f      r26.0<1;0>:f      r12.4<0>:f       {Compacted}
        add (8|M0)               r47.0<1>:f    r101.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        shr (8|M0)               r11.0<1>:ud   r97.0<1;1,0>:ud   4:w              
        shr (8|M0)               r14.0<1>:ud   r98.0<1;1,0>:ud   12:w              
        and (8|M0)               r67.0<1>:d    r67.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (8|M0)               r70.0<1>:d    r70.0<1;1,0>:d    15:w               {Compacted,I@7}
        mad (8|M0)               r13.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r72.0<1>:f      
        mov (8|M0)               r81.0<1>:f    r39.0<1;1,0>:ud                  {Compacted,I@7}
        mov (8|M0)               r4.0<1>:f     r42.0<1;1,0>:ud                  {Compacted,I@7}
        mul (8|M0)               r69.0<1>:f    r69.0<1;1,0>:f    r20.7<0;1,0>:f   {Compacted}
        mad (8|M0)               r78.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r57.0<1>:f      
        mad (8|M0)               r82.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               r10.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r68.0<1>:f      
        mov (8|M0)               r17.0<1>:f    r74.0<1;1,0>:ud                  {Compacted,I@6}
        mad (8|M0)               r3.0<1>:f     r41.0<1;0>:f      r66.0<1;0>:f      r20.2<0>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r60.0<1;0>:f      r58.0<1;0>:f      r16.5<0>:f       {Compacted}
        and (8|M0)               r73.0<1>:d    r73.0<1;1,0>:d    15:w               {Compacted,I@5}
        mad (8|M0)               r76.0<1>:f    r56.0<1;0>:f      r54.0<1;0>:f      r16.0<0>:f       {Compacted}
        mov (8|M0)               r12.0<1>:f    r45.0<1;1,0>:ud                  {Compacted}
        add (8|M0)               r75.0<1>:f    r47.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    15:w               {Compacted,I@5}
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    15:w               {Compacted,I@5}
        mov (8|M0)               r33.0<1>:f    r67.0<1;1,0>:ud                  {Compacted,I@5}
        mov (8|M0)               r37.0<1>:f    r70.0<1;1,0>:ud                  {Compacted,I@4}
        mul (8|M0)               r13.0<1>:f    r13.0<1;1,0>:f    r24.3<0;1,0>:f   {Compacted,$0.dst}
        shr (8|M0)               r39.0<1>:ud   r98.0<1;1,0>:ud   4:w              
        mad (8|M0)               r26.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r81.0<1>:f      
        mad (8|M0)               r34.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r4.0<1>:f       
        mad (8|M0)               r36.0<1>:f    r69.0<1;0>:f      r10.0<1;0>:f      r20.6<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r17.0<1>:f      
        mad (8|M0)               r28.0<1>:f    r3.0<1;0>:f       r82.0<1;0>:f      r20.1<0>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r80.0<1;0>:f      r78.0<1;0>:f      r16.4<0>:f       {Compacted}
        mov (8|M0)               r40.0<1>:f    r73.0<1;1,0>:ud                  {Compacted,I@4}
        mad (8|M0)               r38.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r12.0<1>:f      
        add (8|M0)               r18.0<1>:f    r75.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r49.0<1>:f    r11.0<1;1,0>:ud                  {Compacted,I@3}
        mov (8|M0)               r53.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@2}
        mad (8|M0)               r46.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r33.0<1>:f      
        mad (8|M0)               r50.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r37.0<1>:f      
        and (8|M0)               r39.0<1>:d    r39.0<1;1,0>:d    15:w               {Compacted,I@1}
        mad (8|M0)               r48.0<1>:f    r36.0<1;0>:f      r34.0<1;0>:f      r20.5<0>:f       {Compacted,F@7}
        mul (8|M0)               r41.0<1>:f    r41.0<1;1,0>:f    r24.7<0;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r43.0<1>:f    r28.0<1;0>:f      r26.0<1;0>:f      r20.0<0>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r40.0<1>:f       {F@7}
        mad (8|M0)               acc3.0<1>:f   r13.0<1;0>:f      r38.0<1;0>:f      r24.2<0>:f       {Compacted,F@7}
        add (8|M0)               r42.0<1>:f    r18.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r62.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r49.0<1>:f       {F@7}
        mad (8|M0)               r66.0<1>:f    acc1.0<1;0>:f     acc0.0<1;0>:f     r53.0<1>:f       {F@7}
        mov (8|M0)               r65.0<1>:f    r39.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               r56.0<1>:f    r48.0<1;0>:f      r46.0<1;0>:f      r20.4<0>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r41.0<1;0>:f      acc2.0<1;0>:f     r24.6<0>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r50.0<1;0>:f      r24.1<0>:f       {Compacted}
        add (8|M0)               r55.0<1>:f    r42.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,F@7}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r79.2<0;1,0>:ud   0x3:uw             
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r65.0<1>:f       {F@5}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r66.0<1;0>:f      r24.5<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r24.0<0>:f       {Compacted}
        add (8|M0)               acc3.0<1>:f   r55.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted,F@4}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r24.4<0>:f      
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r83.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
(~f0.0) goto (8|M0)                          L6616                  L6616                
L6584:
(W)     add (1|M0)               r79.2<1>:d    r79.2<0;1,0>:d    1:w              
// Next pair.
(W)     jmpi                                 L1464                                
L6616:
        join (8|M0)                          L6752                                
L6632:
(W)     add (1|M0)               r63.4<1>:d    r63.4<0;1,0>:d    1:w              
(W)     addc (1|M0)              r104.0<1>:ud  r63.5<0;1,0>:ud   0x480:ud              {AccWrEn,A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r63.4<0;1,0>:ud   r61.2<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r61.7<1>:ud   r3.0<0;1,0>:ud    r61.7<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L6752                  L6752                
L6720:
(W)     mov (1|M0)               r63.5<1>:d    r104.0<0;1,0>:d                 
// Next block.
(W)     jmpi                                 L840                                
L6752:
        join (8|M0)                          L6992                                
L6768:
(W)     mul (1|M0)               acc0.0<1>:ud  r61.1<0;1,0>:ud   r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r61.1<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r8.0<1>:d     r63.0<1;1,0>:uw                 
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r61.0<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$2.src}
        sync.nop                             null                             {Compacted,$3.src}
        addc (8|M0)              r9.0<1>:ud    r5.0<0;1,0>:ud    r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r7.0<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@2}
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,I@2}
        add (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud  r7.0<0;1,0>:ud   {I@2}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r11.0<1;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        or (8|M0)                r10.0<1>:d    r10.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r14.1<2>:ud   r13.0<1;0>:ud     r10.0<1;0>:ud     r1.7<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
// Store y[slot * n + row], one per lane.
        send.ugm (8|M0)          null     r14     r83:1   0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
L6992:
        join (8|M0)                          L7008                                
L7008:
(W)     mov (8|M0)               r127.0<1>:f   r59.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L7032:
(W)     mov (16|M0)              null<1>:ud    0xE92394F5:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9F7C396:ud                             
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
