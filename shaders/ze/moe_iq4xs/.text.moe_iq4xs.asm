// moe_iq4xs: dense_iq4xs over the routed experts; group x = rows / 8, group y = route slot.
// Source of truth (bootstrapped from ../moe_iq4xs.cl). SIMD16 logical, stateless 64-bit addressing.
// Arguments: r1.0 = x, r1.2 = weights, r1.4 = routes, r1.6 = y (each 64-bit), r2.0 = k, r2.1 = n, r2.2 = stride.
// Registers: r87 = r0 copy (r87.6 = slot), r88.0 = row, r88.1 = slot, r88.2 = blocks.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r87.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
// Row = group x * 8 + subgroup; rows >= n exit.
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.3<1>:d     r87.1<0;1,0>:d    3:w               {A@1}
(W)     add (1|M0)               r88.0<1>:d    r87.8<0;1,0>:ub   r2.3<0;1,0>:d    {I@1}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r88.0<0;1,0>:ud   r2.1<0;1,0>:ud   {I@1}
(~f0.0) goto (16|M0)                         L5688                  L5688                
// x += slot * stride; address of routes[slot].
L176:
(W)     mov (1|M0)               r88.1<1>:d    r87.6<0;1,0>:d                  
(W)     shr (1|M0)               r88.2<1>:ud   r2.0<0;1,0>:ud    8:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r88.1<0;1,0>:ud   r2.4<0;1,0>:uw   {I@2}
(W)     shl (1|M0)               r5.0<1>:d     r88.1<0;1,0>:d    2:w               {Compacted}
(W)     mach (1|M0)              r4.0<1>:ud    r88.1<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r6.0<1>:ud    r88.1<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@4}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r88.2<0;1,0>:d    0:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r8.0<0;0>:ud      r6.0<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     mov (8|M0)               r89.0<1>:w    0x76543210:v                              
// send: load routes[slot], the expert index.
(W)     send.ugm (1|M0)          r11      r10     null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     mov (1|M0)               r88.5<1>:d    r1.0<0;1,0>:d                   
// Weight address = weights + (expert * n + row) * blocks * 136.
(W)     mov (1|M0)               r88.6<1>:d    r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r88.4<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r88.3<1>:ud   r3.0<0;1,0>:ud                  
(W)     add (8|M0)               r89.8<1>:w    r89.0<1;1,0>:w    8:w               {I@5}
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   r2.2<0;1,0>:uw   {$1.dst}
(W)     mach (1|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   r88.0<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r14.0<0;1,0>:ud   r88.4<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r18.0<1>:ud   r14.0<0;1,0>:ud   r88.2<0;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r16.0<1>:ud   r15.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted,I@3}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r88.2<0;1,0>:ud   r16.0<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r19.0<1>:d    r88.2<0;1,0>:ud   r16.0<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:ud  r17.0<0;1,0>:ud   0x88:uw              {I@3}
(W)     mach (1|M0)              r22.0<1>:ud   r17.0<0;1,0>:ud   0x88:ud              {AccWrEn}
(W)     add (1|M0)               r20.0<1>:d    r18.0<0;1,0>:d    r19.0<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r23.0<1>:d    r20.0<0;1,0>:d    0x88:uw              {I@2}
(W)     addc (1|M0)              r90.0<1>:ud   r21.0<0;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r24.0<1>:d    r22.0<0;1,0>:d    r23.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r25.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r88.7<1>:ud   r25.0<0;0>:ud     r24.0<0;0>:ud     r1.3<0>:ud       {I@1}
(~f1.1) goto (16|M0)                         L752                  L752                
L720:
        mov (16|M0)              r91.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L752                  L5360                
L752:
        join (16|M0)                         L5360                                
L768:
        shl (16|M0)              r3.0<1>:d     r89.0<1;1,0>:uw   2:w              
        and (16|M0)              r5.0<1>:d     r3.0<1;1,0>:d     12:w               {Compacted,I@1}
        shl (16|M0)              r105.0<1>:d   r5.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (16|M0)              r9.0<1>:d     r89.0<1;1,0>:uw   16:w              
(W)     mov (1|M0)               r13.0<1>:hf   0.0:hf                             
        shr (16|M0)              r107.0<1>:ud  r5.0<1;1,0>:ud    30:w              
        addc (8|M0)              r109.0<1>:ud  r105.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted,I@3}
        shr (16|M0)              r7.0<1>:ud    r89.0<1;1,0>:uw   2:w              
        shr (16|M0)              r11.0<1>:ud   r9.0<1;1,0>:ud    2:w               {I@4}
        add3 (8|M0)              r111.0<1>:ud  acc0.0<1;0>:ud    r13.0<0;0>:uw     r107.0<1>:ud     {A@1}
        addc (8|M8)              r110.0<1>:ud  r106.0<1;1,0>:ud  0x40:ud              {AccWrEn}
        and (16|M0)              r93.0<1>:d    r89.0<1;1,0>:uw   28:w              
        mov (16|M0)              r91.0<1>:f    0.0:f                               {Compacted}
        and (16|M0)              r99.0<1>:d    r9.0<1;1,0>:d     28:w               {Compacted}
        shl (16|M0)              r95.0<1>:d    r7.0<1;1,0>:d     1:w               {Compacted,I@6}
        shl (16|M0)              r97.0<1>:d    r7.0<1;1,0>:d     7:w               {Compacted}
        shl (16|M0)              r101.0<1>:d   r11.0<1;1,0>:d    1:w               {Compacted,I@7}
        shl (16|M0)              r103.0<1>:d   r11.0<1;1,0>:d    7:w               {Compacted}
(W)     mov (1|M0)               r90.1<1>:d    24:w                              
(W)     mov (1|M0)               r90.2<1>:d    15:w                              
(W)     mov (1|M0)               r90.3<1>:d    0:w                              
(W)     mov (1|M0)               r90.4<1>:d    r90.0<0;1,0>:d                  
        add3 (8|M8)              r112.0<1>:ud  acc0.0<1;0>:ud    r13.0<0;0>:uw     r108.0<1>:ud    
// Block loop (136-byte blocks; decoding as dense_iq4xs: codebook values built from immediates).
L1064:
(W)     addc (1|M0)              r3.0<1>:ud    r90.4<0;1,0>:ud   0x4:ud              {AccWrEn,I@2}
(W)     shl (1|M0)               r6.0<1>:d     r90.3<0;1,0>:d    8:w               {Compacted}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r90.4<0;1,0>:ud   0x8:ud              {AccWrEn}
(W)     mov (1|M0)               r36.0<2>:d    r90.4<0;1,0>:d                  
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r25.0<2>:f    r5.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r25.1<2>:ud   r7.0<0;1,0>:ud    r88.7<0;1,0>:ud  {I@1}
(W)     addc (1|M0)              r8.0<1>:ud    r88.3<0;1,0>:ud   r6.0<0;1,0>:ud   {AccWrEn}
(W)     mov (2|M0)               r29.0<1>:f    r25.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
// send: block read of the 32 index words.
(W)     send.ugm (1|M0)          r31      r29     null:0  0x0            0x0240E580           {$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     shl (1|M0)               r11.0<1>:d    r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r10.0<1>:ud   r9.0<0;1,0>:ud    r88.4<0;1,0>:ud  {Compacted,I@2}
(W)     shr (1|M0)               r12.0<1>:ud   r8.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r14.0<1>:ud   r11.0<0;1,0>:ud   r88.5<0;1,0>:ud  {AccWrEn,I@3}
(W)     shl (1|M0)               r13.0<1>:d    r10.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r15.0<1>:d    r13.0<0;1,0>:d    r12.0<0;1,0>:d   {Compacted,I@2}
        addc (8|M0)              r18.0<1>:ud   r14.0<0;1,0>:ud   r97.0<1;1,0>:ud  {AccWrEn,Compacted}
(W)     add3 (1|M0)              r17.0<1>:ud   r16.0<0;0>:ud     r15.0<0;0>:ud     r88.6<0>:ud      {I@2}
(W)     mov (1|M0)               r36.1<2>:d    r88.7<0;1,0>:d                  
        add (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r17.0<0;1,0>:ud  {I@2}
        addc (8|M8)              r19.0<1>:ud   r14.0<0;1,0>:ud   r98.0<1;1,0>:ud  {AccWrEn}
// send: load d and the 16 high scale bits.
(W)     send.ugm (1|M0)          r38      r36     null:0  0x0            0x04100580           {A@3,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        add (8|M8)               r21.0<1>:ud   acc0.0<1;1,0>:ud  r17.0<0;1,0>:ud 
        addc (8|M0)              r22.0<1>:ud   r18.0<1;1,0>:ud   r105.0<1;1,0>:ud {AccWrEn,Compacted}
(W)     mov (1|M0)               r44.0<2>:f    r3.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r19.0<1;1,0>:ud   r106.0<1;1,0>:ud {AccWrEn,I@4}
        add3 (8|M0)              r39.0<1>:ud   r24.0<1;0>:ud     r20.0<1;0>:ud     r107.0<1>:ud     {I@2}
        mov (8|M8)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r27.0<1>:ud   r18.0<1;1,0>:ud   r109.0<1;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M8)              r40.0<1>:ud   r26.0<1;0>:ud     r21.0<1;0>:ud     r108.0<1>:ud     {I@2}
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r28.0<1>:ud   r19.0<1;1,0>:ud   r110.0<1;1,0>:ud {AccWrEn}
        mov (8|M0)               r45.1<2>:ud   r39.0<1;1,0>:ud                 
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M8)               r47.1<2>:ud   r40.0<1;1,0>:ud                  {I@5}
        add3 (8|M0)              r41.0<1>:ud   r30.0<1;0>:ud     r20.0<1;0>:ud     r111.0<1>:ud     {I@5}
        mov (8|M0)               r45.0<2>:d    r22.0<1;1,0>:d                  
        add3 (8|M8)              r42.0<1>:ud   acc0.0<1;0>:ud    r21.0<1;0>:ud     r112.0<1>:ud    
        mov (8|M8)               r47.0<2>:d    r23.0<1;1,0>:d                  
(W)     add (1|M0)               r44.1<2>:ud   r4.0<0;1,0>:ud    r88.7<0;1,0>:ud 
// send: x, first half of the lane's first sub-block.
        send.ugm (16|M0)         r54      r45     null:0  0x0            0x08803580           {A@2,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r49.1<2>:ud   r41.0<1;1,0>:ud                 
        mov (8|M8)               r51.1<2>:ud   r42.0<1;1,0>:ud                 
        mov (8|M0)               r49.0<2>:d    r27.0<1;1,0>:d                  
        mov (8|M8)               r51.0<2>:d    r28.0<1;1,0>:d                  
// send: load the 4 low scale bytes.
(W)     send.ugm (1|M0)          r53      r44     null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// send: x, second half.
        send.ugm (16|M0)         r62      r49     null:0  0x0            0x08803580           {A@1,$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
(W)     mov (1|M0)               r86.0<1>:f    0xF6EADDCF:f                              
(W)     mov (1|M0)               r2.3<1>:f     0x71594535:f                              
(W)     add (1|M0)               r90.3<1>:d    r90.3<0;1,0>:d    1:w               {Compacted}
        shr (16|M0)              r70.0<1>:ud   r31.0<1;1,0>:ud   24:w               {$2.dst}
        and (16|M0)              r74.0<1>:d    r70.0<1;1,0>:d    15:w               {Compacted,I@1}
        shr (16|M0)              r72.0<1>:ud   r31.0<1;1,0>:ud   16:w              
        cmp (16|M0)   (gt)f1.0   null<1>:d     r74.0<1;1,0>:ud   0x3:uw              {I@2}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r74.0<1;1,0>:ud   0xB:uw             
        and (16|M0)              r82.0<1>:d    r72.0<1;1,0>:d    15:w               {Compacted,I@3}
        shr (16|M0)              r78.0<1>:ud   r31.0<1;1,0>:ud   8:w              
(f1.0)  sel (16|M0)              r15.0<1>:d    r86.0<0;1,0>:d    -1079142271:d               {F@2}
(f0.1)  sel (16|M0)              r20.0<1>:d    r2.3<0;1,0>:d     639175937:d               {F@1}
        cmp (16|M0)   (gt)f1.0   r18.0<1>:ud   r74.0<1;1,0>:ud   0x7:uw             
        cmp (16|M0)   (lt)f0.1   r22.0<1>:d    r31.0<1;1,0>:d    0:w              
        cmp (16|M0)   (gt)f1.0   null<1>:d     r82.0<1;1,0>:ud   0xB:uw              {I@6}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r82.0<1;1,0>:ud   0x3:uw             
        shr (16|M0)              r76.0<1>:ud   r31.0<1;1,0>:ud   20:w              
        cmp (16|M0)   (gt)f0.0   null<1>:d     r31.0<1;1,0>:ud   0x3FFFFFFF:ud             
        cmp (16|M0)   (gt)f1.1   null<1>:d     r31.0<1;1,0>:ud   0xBFFFFFFF:ud             
        and (16|M0)              r5.0<1>:d     r78.0<1;1,0>:d    15:w               {Compacted,I@7}
        shl (16|M0)              r9.0<1>:d     r70.0<1;1,0>:d    3:w               {Compacted}
        and (16|M0)              r84.0<1>:d    r76.0<1;1,0>:d    15:w               {Compacted,I@5}
(f0.1)  sel (16|M0)              r51.0<1>:d    r86.0<0;1,0>:d    -1079142271:d               {$6.src}
(f1.0)  sel (16|M0)              r70.0<1>:d    r2.3<0;1,0>:d     639175937:d              
        cmp (16|M0)   (gt)f0.1   null<1>:d     r5.0<1;1,0>:ud    0x3:uw              {I@5}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r5.0<1;1,0>:ud    0xB:uw             
        shr (16|M0)              r80.0<1>:ud   r31.0<1;1,0>:ud   12:w              
        and (16|M0)              r28.0<1>:d    r31.0<1;1,0>:d    15:w               {Compacted}
(f0.0)  sel (16|M0)              r24.0<1>:d    r86.0<0;1,0>:d    -1079142271:d              
(f1.1)  sel (16|M0)              r26.0<1>:d    r2.3<0;1,0>:d     639175937:d              
        cmp (16|M0)   (gt)f0.0   null<1>:d     r84.0<1;1,0>:ud   0x3:uw              {I@7}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r84.0<1;1,0>:ud   0xB:uw             
        shr (16|M0)              r11.0<1>:ud   r31.0<1;1,0>:ud   25:w              
        bfn.0xD8 (16|M0)         r39.0<1>:ud   r18.0<1;0>:ud     r20.0<1;0>:ud     r15.0<1>:ud      // s0&s1|~s0&s2
        and (16|M0)              r7.0<1>:d     r80.0<1;1,0>:d    15:w               {Compacted,I@7}
(f0.1)  sel (16|M0)              r15.0<1>:d    r86.0<0;1,0>:d    -1079142271:d              
(f1.0)  sel (16|M0)              r20.0<1>:d    r2.3<0;1,0>:d     639175937:d              
        cmp (16|M0)   (gt)f0.1   r18.0<1>:ud   r84.0<1;1,0>:ud   0x7:uw             
        cmp (16|M0)   (gt)f1.0   null<1>:d     r28.0<1;1,0>:ud   0x3:uw              {I@7}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r28.0<1;1,0>:ud   0xB:uw             
        shl (16|M0)              r41.0<1>:d    r72.0<1;1,0>:d    3:w               {Compacted}
        shl (16|M0)              r47.0<1>:d    r76.0<1;1,0>:d    3:w               {Compacted,$4.src}
        bfn.0xD8 (16|M0)         r45.0<1>:ud   r22.0<1;0>:ud     r26.0<1;0>:ud     r24.0<1>:ud      // s0&s1|~s0&s2
        bfn.0x78 (16|M0)         r49.0<1>:ud   r11.0<1;0>:ud     r90.1<0;0>:ud     r90.1<0>:ud      {I@7} // (~s0|~s1)^~s2
(f0.0)  sel (16|M0)              r72.0<1>:d    r86.0<0;1,0>:d    -1079142271:d              
(f1.1)  sel (16|M0)              r76.0<1>:d    r2.3<0;1,0>:d     639175937:d              
        cmp (16|M0)   (gt)f0.0   r74.0<1>:ud   r82.0<1;1,0>:ud   0x7:uw             
        cmp (16|M0)   (gt)f1.1   null<1>:d     r7.0<1;1,0>:ud    0xB:uw             
        cmp (16|M0)   (gt)f0.0   null<1>:d     r7.0<1;1,0>:ud    0x3:uw             
        shr (16|M0)              r3.0<1>:ud    r31.0<1;1,0>:ud   4:w              
        bfn.0x78 (16|M0)         r43.0<1>:ud   r9.0<1;0>:ud      r90.1<0;0>:ud     r90.1<0>:ud      {$5.src} // (~s0|~s1)^~s2
        shl (16|M0)              r11.0<1>:d    r80.0<1;1,0>:d    3:w               {Compacted}
        shl (16|M0)              r49.0<1>:d    r45.0<1;1,0>:d    r49.0<1;1,0>:d   {Compacted,I@7}
        shl (16|M0)              r9.0<1>:d     r78.0<1;1,0>:d    3:w               {Compacted}
(f0.1)  sel (16|M0)              r80.0<1>:d    r2.3<0;1,0>:d     639175937:d              
        bfn.0xD8 (16|M0)         r45.0<1>:ud   r18.0<1;0>:ud     r76.0<1;0>:ud     r72.0<1>:ud      {I@7} // s0&s1|~s0&s2
        cmp (16|M0)   (gt)f0.1   r83.0<1>:ud   r28.0<1;1,0>:ud   0x7:uw             
(f1.0)  sel (16|M0)              r76.0<1>:d    r86.0<0;1,0>:d    -1079142271:d              
        cmp (16|M0)   (gt)f1.0   r78.0<1>:ud   r7.0<1;1,0>:ud    0x7:uw             
        bfn.0x78 (16|M0)         r24.0<1>:ud   r41.0<1;0>:ud     r90.1<0;0>:ud     r90.1<0>:ud      // (~s0|~s1)^~s2
        sync.nop                             null                             {Compacted,$3.src}
        and (16|M0)              r35.0<1>:d    r3.0<1;1,0>:d     15:w               {Compacted,I@7}
(f0.0)  sel (16|M0)              r26.0<1>:d    r86.0<0;1,0>:d    -1079142271:d              
        shl (16|M0)              r72.0<1>:d    r31.0<1;1,0>:d    3:w               {Compacted}
(f1.1)  sel (16|M0)              r41.0<1>:d    r2.3<0;1,0>:d     639175937:d              
        shl (16|M0)              r43.0<1>:d    r39.0<1;1,0>:d    r43.0<1;1,0>:d   {Compacted}
        bfn.0x78 (16|M0)         r28.0<1>:ud   r72.0<1;0>:ud     r90.1<0;0>:ud     r90.1<0>:ud      {I@3} // (~s0|~s1)^~s2
        cmp (16|M0)   (gt)f1.1   null<1>:d     r35.0<1;1,0>:ud   0xB:uw             
        bfn.0xD8 (16|M0)         r18.0<1>:ud   r78.0<1;0>:ud     r41.0<1;0>:ud     r26.0<1>:ud      {I@4} // s0&s1|~s0&s2
        cmp (16|M0)   (gt)f0.0   r39.0<1>:ud   r5.0<1;1,0>:ud    0x7:uw             
        bfn.0xD8 (16|M0)         r26.0<1>:ud   r83.0<1;0>:ud     r80.0<1;0>:ud     r76.0<1>:ud      // s0&s1|~s0&s2
        cmp (16|M0)   (gt)f0.0   null<1>:d     r35.0<1;1,0>:ud   0x3:uw             
        bfn.0xD8 (16|M0)         r22.0<1>:ud   r74.0<1;0>:ud     r70.0<1;0>:ud     r51.0<1>:ud      // s0&s1|~s0&s2
        shl (16|M0)              r28.0<1>:d    r26.0<1;1,0>:d    r28.0<1;1,0>:d   {Compacted,I@3}
        shl (16|M0)              r74.0<1>:d    r3.0<1;1,0>:d     3:w               {Compacted}
        cmp (16|M0)   (gt)f1.0   r3.0<1>:ud    r35.0<1;1,0>:ud   0x7:uw             
        bfn.0x78 (16|M0)         r7.0<1>:ud    r9.0<1;0>:ud      r90.1<0;0>:ud     r90.1<0>:ud      // (~s0|~s1)^~s2
        bfn.0xD8 (16|M0)         r5.0<1>:ud    r39.0<1;0>:ud     r20.0<1;0>:ud     r15.0<1>:ud      // s0&s1|~s0&s2
        asr (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    24:w               {Compacted,I@5}
        addc (8|M0)              r26.0<1>:ud   r14.0<0;1,0>:ud   r103.0<1;1,0>:ud {AccWrEn,Compacted}
(f0.0)  sel (16|M0)              r9.0<1>:d     r86.0<0;1,0>:d    -1079142271:d              
(f1.1)  sel (16|M0)              r15.0<1>:d    r2.3<0;1,0>:d     639175937:d              
        bfn.0x78 (16|M0)         r39.0<1>:ud   r74.0<1;0>:ud     r90.1<0;0>:ud     r90.1<0>:ud      {I@7} // (~s0|~s1)^~s2
        mov (16|M0)              r84.0<1>:f    r28.0<1;1,0>:d                   {Compacted,I@5}
        bfn.0xD8 (16|M0)         r35.0<1>:ud   r3.0<1;0>:ud      r15.0<1;0>:ud     r9.0<1>:ud       {I@2} // s0&s1|~s0&s2
        add (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud  r17.0<0;1,0>:ud  {F@1}
        addc (8|M8)              r27.0<1>:ud   r14.0<0;1,0>:ud   r104.0<1;1,0>:ud {AccWrEn}
        shl (16|M0)              r39.0<1>:d    r35.0<1;1,0>:d    r39.0<1;1,0>:d   {Compacted,I@3}
        add (8|M8)               r29.0<1>:ud   acc0.0<1;1,0>:ud  r17.0<0;1,0>:ud 
        addc (8|M0)              r35.0<1>:ud   r26.0<1;1,0>:ud   r105.0<1;1,0>:ud {AccWrEn,Compacted}
(W)     mov (1|M0)               r82.0<1>:d    r38.1<0;1,0>:uw                  {$3.dst}
        asr (16|M0)              r43.0<1>:d    r43.0<1;1,0>:d    24:w               {Compacted}
        bfn.0x78 (16|M0)         r51.0<1>:ud   r47.0<1;0>:ud     r90.1<0;0>:ud     r90.1<0>:ud      // (~s0|~s1)^~s2
        shl (16|M0)              r24.0<1>:d    r22.0<1;1,0>:d    r24.0<1;1,0>:d   {Compacted}
        asr (16|M0)              r39.0<1>:d    r39.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (8|M0)               r37.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r36.0<1>:ud   r27.0<1;1,0>:ud   r106.0<1;1,0>:ud {AccWrEn}
        asr (16|M0)              r49.0<1>:d    r49.0<1;1,0>:d    24:w               {Compacted}
        bfn.0x78 (16|M0)         r20.0<1>:ud   r11.0<1;0>:ud     r90.1<0;0>:ud     r90.1<0>:ud      // (~s0|~s1)^~s2
        shl (16|M0)              r7.0<1>:d     r5.0<1;1,0>:d     r7.0<1;1,0>:d    {Compacted}
        shr (16|M0)              r70.0<1>:ud   r82.0<0;1,0>:ud   r95.0<1;1,0>:d   {I@7}
        mov (16|M0)              r41.0<1>:f    r43.0<1;1,0>:d                   {Compacted,I@7}
        shl (16|M0)              r51.0<1>:d    r45.0<1;1,0>:d    r51.0<1;1,0>:d   {Compacted,I@7}
        asr (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (16|M0)              r3.0<1>:f     r39.0<1;1,0>:d                   {Compacted,I@7}
(W)     mov (1|M0)               r11.0<1>:f    r38.0<0;1,0>:hf                  {I@5}
        mov (8|M8)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M0)              r39.0<1>:ud   r26.0<1;1,0>:ud   r109.0<1;1,0>:ud {AccWrEn,Compacted}
        shl (16|M0)              r20.0<1>:d    r18.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted}
        asr (16|M0)              r7.0<1>:d     r7.0<1;1,0>:d     24:w               {Compacted,I@7}
        shl (16|M0)              r70.0<1>:d    r70.0<1;1,0>:d    4:w               {Compacted,I@7}
        mov (16|M0)              r43.0<1>:f    r49.0<1;1,0>:d                   {Compacted}
        mul (16|M0)              r47.0<1>:f    r60.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$4.dst}
        asr (16|M0)              r51.0<1>:d    r51.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (16|M0)              r49.0<1>:f    r24.0<1;1,0>:d                   {Compacted,I@7}
        mov (8|M0)               r41.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@2}
        addc (8|M8)              r40.0<1>:ud   r27.0<1;1,0>:ud   r110.0<1;1,0>:ud {AccWrEn}
        shr (16|M0)              r45.0<1>:ud   r53.0<0;1,0>:ud   r93.0<1;1,0>:d   {$5.dst}
        asr (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    24:w               {Compacted,I@7}
        mov (16|M0)              r76.0<1>:f    r7.0<1;1,0>:d                    {Compacted,I@7}
        and (16|M0)              r70.0<1>:d    r70.0<1;1,0>:d    48:w               {Compacted,I@6}
        mul (16|M0)              r43.0<1>:f    r68.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,$6.dst}
        mov (16|M0)              r72.0<1>:f    r51.0<1;1,0>:d                   {Compacted,I@6}
        mad (16|M0)              acc2.0<1>:f   r47.0<1;0>:f      r58.0<1;0>:f      r49.0<1>:f       {Compacted,F@4}
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        shr (16|M0)              r22.0<1>:ud   r82.0<0;1,0>:ud   r101.0<1;1,0>:d 
        mov (16|M0)              r78.0<1>:f    r20.0<1;1,0>:d                   {Compacted,I@4}
        bfn.0xF8 (16|M0)         r70.0<1>:ud   r45.0<1;0>:ud     r90.2<0;0>:ud     r70.0<1>:ud      {I@3} // s0&s1|s2
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r76.0<1>:f       {F@5}
        mad (16|M0)              r82.0<1>:f    r43.0<1;0>:f      r66.0<1;0>:f      r72.0<1>:f       {Compacted,A@2}
        add3 (8|M0)              r45.0<1>:ud   r41.0<1;0>:ud     r28.0<1;0>:ud     r111.0<1>:ud    
        add3 (8|M8)              r46.0<1>:ud   acc0.0<1;0>:ud    r29.0<1;0>:ud     r112.0<1>:ud    
        add3 (8|M0)              r43.0<1>:ud   r37.0<1;0>:ud     r28.0<1;0>:ud     r107.0<1>:ud     {F@1}
        add3 (8|M8)              r44.0<1>:ud   r38.0<1;0>:ud     r29.0<1;0>:ud     r108.0<1>:ud    
        shr (16|M0)              r74.0<1>:ud   r53.0<0;1,0>:ud   r99.0<1;1,0>:d  
        add (16|M0)              r70.0<1>:d    r70.0<1;1,0>:d    -32:w               {Compacted,I@6}
        mad (16|M0)              acc0.0<1>:f   acc2.0<1;0>:f     r54.0<1;0>:f      r84.0<1>:f       {I@5}
        mad (16|M0)              acc2.0<1>:f   r82.0<1;0>:f      r64.0<1;0>:f      r78.0<1>:f       {Compacted}
        mov (8|M0)               r51.1<2>:ud   r45.0<1;1,0>:ud                 
        mov (8|M0)               r47.1<2>:ud   r43.0<1;1,0>:ud                  {I@5}
        mov (8|M8)               r49.1<2>:ud   r44.0<1;1,0>:ud                  {I@5}
        mov (8|M8)               r53.1<2>:ud   r46.0<1;1,0>:ud                  {F@2}
        mov (8|M0)               r51.0<2>:d    r39.0<1;1,0>:d                  
        mov (8|M0)               r47.0<2>:d    r35.0<1;1,0>:d                  
        mov (8|M8)               r49.0<2>:d    r36.0<1;1,0>:d                  
        mov (8|M8)               r53.0<2>:d    r40.0<1;1,0>:d                  
        mov (16|M0)              r9.0<1>:f     r70.0<1;1,0>:d                   {Compacted,I@7}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r3.0<1>:f       
// send: x for the lane's second word, first half.
        send.ugm (16|M0)         r55      r47     null:0  0x0            0x08803580           {A@1,$7} // wr:4+0, rd:8; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,I@1}
// send: second half.
        send.ugm (16|M0)         r63      r51     null:0  0x0            0x08803580           {$8} // wr:4+0, rd:8; load.ugm.d32x4.a64
        shl (16|M0)              r22.0<1>:d    r22.0<1;1,0>:d    4:w               {Compacted}
        shr (16|M0)              r71.0<1>:ud   r33.0<1;1,0>:ud   24:w              
        and (16|M0)              r22.0<1>:d    r22.0<1;1,0>:d    48:w               {Compacted,I@2}
        bfn.0xF8 (16|M0)         r22.0<1>:ud   r74.0<1;0>:ud     r90.2<0;0>:ud     r22.0<1>:ud      {I@1} // s0&s1|s2
        and (16|M0)              r75.0<1>:d    r71.0<1;1,0>:d    15:w               {Compacted}
        add (16|M0)              r22.0<1>:d    r22.0<1;1,0>:d    -32:w               {Compacted,I@2}
        shr (16|M0)              r73.0<1>:ud   r33.0<1;1,0>:ud   16:w              
        cmp (16|M0)   (gt)f1.1   null<1>:d     r75.0<1;1,0>:ud   0x3:uw              {I@3}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r75.0<1;1,0>:ud   0xB:uw             
        mul (16|M0)              r18.0<1>:f    r11.0<0;1,0>:f    r9.0<1;1,0>:f    {Compacted}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mov (16|M0)              r20.0<1>:f    r22.0<1;1,0>:d                   {Compacted,I@4}
        and (16|M0)              r83.0<1>:d    r73.0<1;1,0>:d    15:w               {Compacted,I@3}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r33.0<1;1,0>:ud   0x3FFFFFFF:ud             
        cmp (16|M0)   (gt)f0.0   null<1>:d     r33.0<1;1,0>:ud   0xBFFFFFFF:ud             
        shr (16|M0)              r77.0<1>:ud   r33.0<1;1,0>:ud   20:w              
        shr (16|M0)              r79.0<1>:ud   r33.0<1;1,0>:ud   8:w              
        mad (16|M0)              r24.0<1>:f    r91.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted,F@3}
(f1.1)  sel (16|M0)              r15.0<1>:d    r86.0<0;1,0>:d    -1079142271:d              
        mul (16|M0)              r22.0<1>:f    r11.0<0;1,0>:f    r20.0<1;1,0>:f   {Compacted,F@2}
        cmp (16|M0)   (gt)f1.1   r17.0<1>:ud   r75.0<1;1,0>:ud   0x7:uw              {F@2}
(f1.0)  sel (16|M0)              r19.0<1>:d    r2.3<0;1,0>:d     639175937:d               {F@1}
        cmp (16|M0)   (lt)f1.1   r26.0<1>:d    r33.0<1;1,0>:d    0:w              
        cmp (16|M0)   (gt)f1.0   null<1>:d     r83.0<1;1,0>:ud   0x3:uw              {I@7}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r83.0<1;1,0>:ud   0xB:uw             
        and (16|M0)              r3.0<1>:d     r77.0<1;1,0>:d    15:w               {Compacted,I@7}
        and (16|M0)              r7.0<1>:d     r79.0<1;1,0>:d    15:w               {Compacted,I@7}
        shr (16|M0)              r81.0<1>:ud   r33.0<1;1,0>:ud   12:w              
(f0.1)  sel (16|M0)              r28.0<1>:d    r86.0<0;1,0>:d    -1079142271:d              
(f0.0)  sel (16|M0)              r35.0<1>:d    r2.3<0;1,0>:d     639175937:d              
        shl (16|M0)              r11.0<1>:d    r71.0<1;1,0>:d    3:w               {Compacted}
(f1.0)  sel (16|M0)              r53.0<1>:d    r86.0<0;1,0>:d    -1079142271:d               {$8.src}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r3.0<1;1,0>:ud    0x3:uw              {I@7}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r3.0<1;1,0>:ud    0xB:uw             
(f1.1)  sel (16|M0)              r71.0<1>:d    r2.3<0;1,0>:d     639175937:d              
        cmp (16|M0)   (gt)f1.0   null<1>:d     r7.0<1;1,0>:ud    0x3:uw              {I@7}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r7.0<1;1,0>:ud    0xB:uw             
        and (16|M0)              r37.0<1>:d    r33.0<1;1,0>:d    15:w               {Compacted}
        shr (16|M0)              r13.0<1>:ud   r33.0<1;1,0>:ud   25:w              
        and (16|M0)              r9.0<1>:d     r81.0<1;1,0>:d    15:w               {Compacted}
        shr (16|M0)              r5.0<1>:ud    r33.0<1;1,0>:ud   4:w              
        shl (16|M0)              r43.0<1>:d    r73.0<1;1,0>:d    3:w               {Compacted}
        shl (16|M0)              r49.0<1>:d    r77.0<1;1,0>:d    3:w               {Compacted,$7.src}
        bfn.0xD8 (16|M0)         r41.0<1>:ud   r17.0<1;0>:ud     r19.0<1;0>:ud     r15.0<1>:ud      // s0&s1|~s0&s2
        bfn.0x78 (16|M0)         r51.0<1>:ud   r13.0<1;0>:ud     r90.1<0;0>:ud     r90.1<0>:ud      {I@6} // (~s0|~s1)^~s2
(f0.1)  sel (16|M0)              r73.0<1>:d    r86.0<0;1,0>:d    -1079142271:d              
(f0.0)  sel (16|M0)              r77.0<1>:d    r2.3<0;1,0>:d     639175937:d              
(f1.1)  sel (16|M0)              r17.0<1>:d    r2.3<0;1,0>:d     639175937:d              
(f1.0)  sel (16|M0)              r13.0<1>:d    r86.0<0;1,0>:d    -1079142271:d              
        cmp (16|M0)   (gt)f0.1   r75.0<1>:ud   r83.0<1;1,0>:ud   0x7:uw             
        cmp (16|M0)   (gt)f0.0   null<1>:d     r9.0<1;1,0>:ud    0xB:uw              {I@7}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r37.0<1;1,0>:ud   0x3:uw             
        cmp (16|M0)   (gt)f1.0   r15.0<1>:ud   r3.0<1;1,0>:ud    0x7:uw             
        cmp (16|M0)   (gt)f0.1   null<1>:d     r9.0<1;1,0>:ud    0x3:uw             
        bfn.0x78 (16|M0)         r45.0<1>:ud   r11.0<1;0>:ud     r90.1<0;0>:ud     r90.1<0>:ud      // (~s0|~s1)^~s2
        and (16|M0)              r39.0<1>:d    r5.0<1;1,0>:d     15:w               {Compacted}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r37.0<1;1,0>:ud   0xB:uw             
        bfn.0xD8 (16|M0)         r47.0<1>:ud   r26.0<1;0>:ud     r35.0<1;0>:ud     r28.0<1>:ud      // s0&s1|~s0&s2
        bfn.0xD8 (16|M0)         r19.0<1>:ud   r75.0<1;0>:ud     r71.0<1;0>:ud     r53.0<1>:ud      {I@7} // s0&s1|~s0&s2
        shl (16|M0)              r45.0<1>:d    r41.0<1;1,0>:d    r45.0<1;1,0>:d   {Compacted,I@5}
        bfn.0x78 (16|M0)         r26.0<1>:ud   r43.0<1;0>:ud     r90.1<0;0>:ud     r90.1<0>:ud      // (~s0|~s1)^~s2
(f0.1)  sel (16|M0)              r28.0<1>:d    r86.0<0;1,0>:d    -1079142271:d              
(f1.1)  sel (16|M0)              r71.0<1>:d    r86.0<0;1,0>:d    -1079142271:d              
(f0.0)  sel (16|M0)              r41.0<1>:d    r2.3<0;1,0>:d     639175937:d              
        bfn.0xD8 (16|M0)         r43.0<1>:ud   r15.0<1;0>:ud     r77.0<1;0>:ud     r73.0<1>:ud      // s0&s1|~s0&s2
        cmp (16|M0)   (gt)f0.1   r35.0<1>:ud   r7.0<1;1,0>:ud    0x7:uw             
        cmp (16|M0)   (gt)f0.0   null<1>:d     r39.0<1;1,0>:ud   0x3:uw              {I@7}
        cmp (16|M0)   (gt)f1.1   r73.0<1>:ud   r9.0<1;1,0>:ud    0x7:uw             
        cmp (16|M0)   (gt)f0.1   null<1>:d     r39.0<1;1,0>:ud   0xB:uw             
        shl (16|M0)              r83.0<1>:d    r79.0<1;1,0>:d    3:w               {Compacted}
        shl (16|M0)              r11.0<1>:d    r81.0<1;1,0>:d    3:w               {Compacted}
        shl (16|M0)              r51.0<1>:d    r47.0<1;1,0>:d    r51.0<1;1,0>:d   {Compacted}
(f1.0)  sel (16|M0)              r75.0<1>:d    r2.3<0;1,0>:d     639175937:d              
        cmp (16|M0)   (gt)f1.1   r77.0<1>:ud   r37.0<1;1,0>:ud   0x7:uw             
        bfn.0x78 (16|M0)         r47.0<1>:ud   r49.0<1;0>:ud     r90.1<0;0>:ud     r90.1<0>:ud      // (~s0|~s1)^~s2
        cmp (16|M0)   (gt)f1.0   r79.0<1>:ud   r39.0<1;1,0>:ud   0x7:uw             
        shl (16|M0)              r53.0<1>:d    r5.0<1;1,0>:d     3:w               {Compacted}
        asr (16|M0)              r45.0<1>:d    r45.0<1;1,0>:d    24:w               {Compacted}
        shl (16|M0)              r26.0<1>:d    r19.0<1;1,0>:d    r26.0<1;1,0>:d   {Compacted}
        bfn.0xD8 (16|M0)         r9.0<1>:ud    r73.0<1;0>:ud     r41.0<1;0>:ud     r28.0<1>:ud      // s0&s1|~s0&s2
        bfn.0x78 (16|M0)         r3.0<1>:ud    r83.0<1;0>:ud     r90.1<0;0>:ud     r90.1<0>:ud      {I@7} // (~s0|~s1)^~s2
(f0.1)  sel (16|M0)              r7.0<1>:d     r2.3<0;1,0>:d     639175937:d              
        bfn.0xD8 (16|M0)         r81.0<1>:ud   r35.0<1;0>:ud     r17.0<1;0>:ud     r13.0<1>:ud      // s0&s1|~s0&s2
        asr (16|M0)              r51.0<1>:d    r51.0<1;1,0>:d    24:w               {Compacted}
        shl (16|M0)              r49.0<1>:d    r33.0<1;1,0>:d    3:w               {Compacted}
        shl (16|M0)              r47.0<1>:d    r43.0<1;1,0>:d    r47.0<1;1,0>:d   {Compacted,I@7}
(f0.0)  sel (16|M0)              r5.0<1>:d     r86.0<0;1,0>:d    -1079142271:d              
        bfn.0x78 (16|M0)         r13.0<1>:ud   r11.0<1;0>:ud     r90.1<0;0>:ud     r90.1<0>:ud      // (~s0|~s1)^~s2
        bfn.0xD8 (16|M0)         r15.0<1>:ud   r77.0<1;0>:ud     r75.0<1;0>:ud     r71.0<1>:ud      // s0&s1|~s0&s2
        mov (16|M0)              r30.0<1>:f    r45.0<1;1,0>:d                   {Compacted}
        asr (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    24:w               {Compacted,I@7}
        bfn.0x78 (16|M0)         r28.0<1>:ud   r53.0<1;0>:ud     r90.1<0;0>:ud     r90.1<0>:ud      // (~s0|~s1)^~s2
        shl (16|M0)              r3.0<1>:d     r81.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@7}
        bfn.0x78 (16|M0)         r17.0<1>:ud   r49.0<1;0>:ud     r90.1<0;0>:ud     r90.1<0>:ud      {I@7} // (~s0|~s1)^~s2
        mov (16|M0)              r32.0<1>:f    r51.0<1;1,0>:d                   {Compacted}
        asr (16|M0)              r47.0<1>:d    r47.0<1;1,0>:d    24:w               {Compacted,I@7}
        bfn.0xD8 (16|M0)         r19.0<1>:ud   r79.0<1;0>:ud     r7.0<1;0>:ud      r5.0<1>:ud       {I@7} // s0&s1|~s0&s2
        shl (16|M0)              r13.0<1>:d    r9.0<1;1,0>:d     r13.0<1;1,0>:d   {Compacted,I@7}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (16|M0)              acc2.0<1>:f   r61.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,F@2}
        mov (16|M0)              r36.0<1>:f    r26.0<1;1,0>:d                   {Compacted,I@7}
        asr (16|M0)              r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@5}
        shl (16|M0)              r17.0<1>:d    r15.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@5}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (16|M0)              acc0.0<1>:f   r69.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,F@3}
        mov (16|M0)              r38.0<1>:f    r47.0<1;1,0>:d                   {Compacted,I@5}
        shl (16|M0)              r28.0<1>:d    r19.0<1;1,0>:d    r28.0<1;1,0>:d   {Compacted,I@4}
        asr (16|M0)              r13.0<1>:d    r13.0<1;1,0>:d    24:w               {Compacted,I@4}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r59.0<1;0>:f      r36.0<1>:f       {F@3}
        mov (16|M0)              r40.0<1>:f    r3.0<1;1,0>:d                    {Compacted,I@4}
        asr (16|M0)              r17.0<1>:d    r17.0<1;1,0>:d    24:w               {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r67.0<1;0>:f      r38.0<1>:f       {F@3}
        asr (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    24:w               {Compacted,I@3}
        mov (16|M0)              r42.0<1>:f    r13.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r57.0<1;0>:f      r40.0<1>:f       {F@3}
        mov (16|M0)              r48.0<1>:f    r17.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r50.0<1>:f    r28.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              r71.0<1>:f    acc0.0<1;0>:f     r65.0<1;0>:f      r42.0<1>:f       {F@4}
(W)     addc (1|M0)              r113.0<1>:ud  r90.4<0;1,0>:ud   0x88:ud              {AccWrEn,F@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r90.3<0;1,0>:ud   r88.2<0;1,0>:ud 
        mad (16|M0)              r73.0<1>:f    acc2.0<1;0>:f     r55.0<1;0>:f      r48.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   r71.0<1;0>:f      r63.0<1;0>:f      r50.0<1>:f       {Compacted}
(W)     mov (1|M0)               r77.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        add (16|M0)              acc0.0<1>:f   r73.0<1;1,0>:f    acc2.0<1;1,0>:f  {A@1}
(W)     add (1|M0)               r88.7<1>:ud   r77.0<0;1,0>:ud   r88.7<0;1,0>:ud 
        mad (16|M0)              r91.0<1>:f    r24.0<1;0>:f      acc0.0<1;0>:f     r22.0<1>:f       {Compacted}
(~f0.1) goto (16|M0)                         L5360                  L5360                
L5328:
(W)     mov (1|M0)               r90.4<1>:d    r113.0<0;1,0>:d                 
(W)     jmpi                                 L1064                                
L5360:
        join (16|M0)                         L5688                                
// Reduce the lane sums; lane 0 owns the result.
L5376:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r91.0<1;1,0>:ud                  {F@1}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r89.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r8.1<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r114.0<1>:f   r8.0<0;1,0>:f     r8.1<0;1,0>:f    {Compacted,F@1}
(~f1.0) goto (16|M0)                         L5688                  L5688                
L5512:
(W)     mul (1|M0)               acc0.0<1>:ud  r88.1<0;1,0>:ud   r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r88.1<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r88.0<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r8.0<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,A@1}
(W)     add (1|M0)               r7.0<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@2}
(W)     shr (1|M0)               r9.0<1>:ud    r5.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r12.0<1>:ud   r8.0<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@3}
(W)     shl (1|M0)               r10.0<1>:d    r7.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r11.0<1>:d    r10.0<0;1,0>:d    r9.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r14.0<2>:f    r12.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r14.1<2>:ud   r13.0<0;0>:ud     r11.0<0;0>:ud     r1.7<0>:ud       {I@1}
// send: store y[slot * n + row].
(W)     send.ugm (1|M0)          null     r14     r114:1  0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L5688:
        join (16|M0)                         L5704                                
L5704:
(W)     mov (8|M0)               r127.0<1>:f   r87.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5728:
(W)     mov (16|M0)              null<1>:ud    0xD628DA26:ud                             
(W)     mov (16|M0)              null<1>:ud    0x6576BF19:ud                             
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
