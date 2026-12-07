// moe_q4k: dense_q4k over the routed experts; group x = rows / 8, group y = route slot.
// Source of truth (bootstrapped from ../moe_q4k.cl). SIMD16 logical, stateless 64-bit addressing.
// Arguments: r1.0 = x, r1.2 = weights, r1.4 = routes, r1.6 = y (each 64-bit), r2.0 = k, r2.1 = n, r2.2 = stride.
// Registers: r94 = r0 copy (r94.6 = slot), r98.4 = blocks, r98.5 = slot, r98.6 = row, r66 = lane sum.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r94.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
// Row = group x * 8 + subgroup; rows >= n exit.
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.3<1>:d     r94.1<0;1,0>:d    3:w               {A@1}
(W)     add (1|M0)               r98.6<1>:d    r94.8<0;1,0>:ub   r2.3<0;1,0>:d    {I@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r98.6<0;1,0>:ud   r2.1<0;1,0>:ud   {I@1}
(~f0.1) goto (16|M0)                         L4384                  L4384                
// x += slot * stride; address of routes[slot].
L176:
(W)     mov (1|M0)               r98.5<1>:d    r94.6<0;1,0>:d                  
(W)     shr (1|M0)               r98.4<1>:ud   r2.0<0;1,0>:ud    8:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r98.5<0;1,0>:ud   r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r98.5<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r7.0<1>:d     r98.5<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r7.1<1>:ud    r98.5<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r2.3<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.5<1>:d     r4.0<0;1,0>:d     2:w               {Compacted}
(W)     addc (1|M0)              r15.0<1>:ud   r2.3<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r2.4<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r7.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r6.0<1>:d     r2.5<0;1,0>:d     r2.4<0;1,0>:d    {I@3}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r10.1<2>:ud   r9.0<0;0>:ud      r7.1<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add3 (1|M0)              r98.0<1>:ud   r5.0<0;0>:ud      r6.0<0;0>:ud      r1.1<0>:ud      
// send: load routes[slot], the expert index.
(W)     send.ugm (1|M0)          r11      r10     null:0  0x0            0x02108580           {A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r98.4<0;1,0>:d    0:w               {Compacted}
(W)     mov (8|M0)               r95.0<1>:w    0x76543210:v                              
// Weight address = weights + (expert * n + row) * blocks * 144.
(W)     add (8|M0)               r95.8<1>:w    r95.0<1;1,0>:w    8:w               {I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   r2.2<0;1,0>:uw   {$1.dst}
(W)     mach (1|M0)              r4.0<1>:ud    r11.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r12.0<1>:ud   r3.0<0;1,0>:ud    r98.6<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r12.0<0;1,0>:ud   r98.8<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   r98.4<0;1,0>:ud  {AccWrEn}
(W)     add (1|M0)               r2.3<1>:ud    r5.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r98.4<0;1,0>:ud   r2.6<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r6.0<1>:d     r98.4<0;1,0>:ud   r2.3<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:ud  r13.0<0;1,0>:ud   0x90:uw              {I@3}
(W)     mach (1|M0)              r9.0<1>:ud    r13.0<0;1,0>:ud   0x90:ud              {AccWrEn}
(W)     add (1|M0)               r7.0<1>:d     r14.0<0;1,0>:d    r6.0<0;1,0>:d    {Compacted,I@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r10.0<1>:d    r7.0<0;1,0>:d     0x90:uw              {I@2}
(W)     addc (1|M0)              r2.0<1>:ud    r8.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r11.0<1>:d    r9.0<0;1,0>:d     r10.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r98.2<1>:ud   r3.0<0;0>:ud      r11.0<0;0>:ud     r1.3<0>:ud       {I@1}
(~f0.0) goto (16|M0)                         L768                  L768                
L736:
        mov (16|M0)              r66.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L768                  L4040                
L768:
        join (16|M0)                         L4040                                
// Per-lane offsets into x and into the packed scale bytes.
L784:
        shl (16|M0)              r4.0<1>:d     r95.0<1;1,0>:uw   4:w              
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     112:w               {Compacted,I@1}
        addc (8|M0)              r74.0<1>:ud   r15.0<0;1,0>:ud   r4.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r6.0<1>:ud    r95.0<1;1,0>:uw   2:w              
        add (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud  r98.0<0;1,0>:ud 
        addc (8|M8)              r75.0<1>:ud   r15.0<0;1,0>:ud   r5.0<1;1,0>:ud   {AccWrEn}
        add (16|M0)              r4.0<1>:d     r95.0<1;1,0>:uw   16:w              
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    2:w               {I@1}
        and (16|M0)              r8.0<1>:d     r6.0<1;1,0>:d     6:w               {Compacted}
        or (16|M0)               r10.0<1>:d    r6.0<1;1,0>:d     1:w               {Compacted}
        shl (16|M0)              r12.0<1>:d    r4.0<1;1,0>:d     3:w               {Compacted,I@3}
        shl (16|M0)              r14.0<1>:d    r4.0<1;1,0>:d     7:w               {Compacted}
        or (16|M0)               r4.0<1>:d     r4.0<1;1,0>:d     1:w               {Compacted}
        shl (16|M0)              r70.0<1>:d    r8.0<1;1,0>:d     3:w               {Compacted,I@5}
        shl (16|M0)              r82.0<1>:d    r8.0<1;1,0>:d     7:w               {Compacted}
        shl (16|M0)              r68.0<1>:d    r10.0<1;1,0>:d    3:w               {Compacted,I@6}
        shl (16|M0)              r8.0<1>:d     r4.0<1;1,0>:d     3:w               {Compacted,I@4}
        cmp (16|M0)   (lt)f0.0   null<1>:w     r95.0<1;1,0>:uw   0x10:uw             
        mov (16|M0)              r66.0<1>:f    0.0:f                               {Compacted}
        shl (16|M0)              r80.0<1>:d    r10.0<1;1,0>:d    7:w               {Compacted}
        and (16|M0)              r60.0<1>:d    r12.0<1;1,0>:d    16:w               {Compacted}
        and (16|M0)              r78.0<1>:d    r14.0<1;1,0>:d    1792:w               {Compacted}
        shl (16|M0)              r76.0<1>:d    r4.0<1;1,0>:d     7:w               {Compacted}
        and (16|M0)              r64.0<1>:d    r70.0<1;1,0>:d    16:w               {Compacted,I@7}
        and (16|M0)              r62.0<1>:d    r68.0<1;1,0>:d    24:w               {Compacted,I@7}
        and (16|M0)              r58.0<1>:d    r8.0<1;1,0>:d     24:w               {Compacted,I@7}
(W)     mov (1|M0)               r98.3<1>:d    0:w                              
(W)     mov (1|M0)               r98.1<1>:d    r2.0<0;1,0>:d                   
        add (8|M8)               r73.0<1>:ud   acc0.0<1;1,0>:ud  r98.0<0;1,0>:ud 
(W)     mov (1|M0)               r98.0<1>:d    15:w                              
// Block loop (144-byte blocks; decoding as dense_q4k).
L1112:
(W)     addc (1|M0)              r3.0<1>:ud    r98.1<0;1,0>:ud   0x4:ud              {AccWrEn,I@3}
(W)     mov (1|M0)               r8.0<2>:d     r98.1<0;1,0>:d                  
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r98.1<0;1,0>:ud   0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r8.1<2>:d     r98.2<0;1,0>:d                  
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r2.5<2>:ud    r6.0<0;1,0>:ud    r98.2<0;1,0>:ud  {I@2}
// send: load d and dmin.
(W)     send.ugm (1|M0)          r10      r8      null:0  0x0            0x04100580           {$2} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (2|M0)               r7.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     shl (1|M0)               r3.1<1>:d     r98.3<0;1,0>:d    8:w              
// send: block read of the 32 nibble words.
(W)     send.ugm (1|M0)          r46      r7      null:0  0x0            0x0240E580           {A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     shl (1|M0)               r3.2<1>:d     r3.1<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r4.1<1>:ud    r3.1<0;1,0>:ud    30:w              
        addc (8|M0)              r52.0<1>:ud   r74.0<1;1,0>:ud   r3.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r12.0<2>:f    r3.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r12.1<2>:ud   r4.0<0;1,0>:ud    r98.2<0;1,0>:ud 
        add3 (8|M0)              r50.0<1>:ud   acc0.0<1;0>:ud    r72.0<1;0>:ud     r4.1<0>:ud       {I@3}
        addc (8|M8)              r53.0<1>:ud   r75.0<1;1,0>:ud   r3.2<0;1,0>:ud   {AccWrEn}
// send: load the 12 scale bytes.
(W)     send.ugm (1|M0)          r3       r12     null:0  0x0            0x0210A580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x3t.a64
        add3 (8|M8)              r51.0<1>:ud   acc0.0<1;0>:ud    r73.0<1;0>:ud     r4.1<0>:ud      
(W)     mov (1|M0)               r2.0<1>:hf    r10.0<0;1,0>:hf                  {$2.dst}
(W)     mov (1|M0)               r2.1<1>:hf    r10.1<0;1,0>:hf                 
        shr (16|M0)              r16.0<1>:ud   r46.0<1;1,0>:ud   8:w               {$3.dst}
        shr (16|M0)              r14.0<1>:ud   r46.0<1;1,0>:ud   16:w              
        shr (16|M0)              r12.0<1>:ud   r46.0<1;1,0>:ud   24:w               {$4.src}
        shr (16|M0)              r88.0<1>:ud   r46.0<1;1,0>:ud   4:w              
        shr (16|M0)              r86.0<1>:ud   r46.0<1;1,0>:ud   12:w              
        shr (16|M0)              r84.0<1>:ud   r46.0<1;1,0>:ud   20:w              
        shr (16|M0)              r44.0<1>:ud   r46.0<1;1,0>:ud   28:w              
(f0.0)  goto (16|M0)                         L1736                  L1736                
L1576:
        shr (16|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    r64.0<1;1,0>:d   {$4.dst}
        shr (16|M0)              r10.0<1>:ud   r3.1<0;1,0>:ud    r64.0<1;1,0>:d   {A@1}
        shr (16|M0)              r4.0<1>:ud    r3.2<0;1,0>:ud    r64.0<1;1,0>:d  
        shr (16|M0)              r6.0<1>:ud    r6.0<1;1,0>:ud    2:w               {I@3}
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   2:w               {I@3}
        shr (16|M0)              r8.0<1>:ud    r4.0<1;1,0>:ud    4:w               {I@3}
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r20.0<1>:ud   r4.0<1;0>:ud      r98.0<0;0>:ud     r6.0<1>:ud       {I@2} // s0&s1|s2
        bfn.0xF8 (16|M0)         r24.0<1>:ud   r8.0<1;0>:ud      r98.0<0;0>:ud     r10.0<1>:ud      {I@2} // s0&s1|s2
        goto (16|M0)                         L1736                  L1800                
L1736:
        join (16|M0)                         L1800                                
L1752:
        shr (16|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    r70.0<1;1,0>:d   {$4.dst}
        shr (16|M0)              r6.0<1>:ud    r3.1<0;1,0>:ud    r70.0<1;1,0>:d  
        and (16|M0)              r20.0<1>:d    r4.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (16|M0)              r24.0<1>:d    r6.0<1;1,0>:d     63:w               {Compacted,I@2}
L1800:
        join (16|M0)                         L4040                                
L1816:
        and (16|M0)              r10.0<1>:d    r14.0<1;1,0>:d    15:w               {Compacted}
        and (16|M0)              r4.0<1>:d     r12.0<1;1,0>:d    15:w               {Compacted}
        and (16|M0)              r8.0<1>:d     r16.0<1;1,0>:d    15:w               {Compacted}
        mov (16|M0)              r16.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,A@1}
        addc (8|M0)              r10.0<1>:ud   r52.0<1;1,0>:ud   r82.0<1;1,0>:ud  {AccWrEn,Compacted,F@1}
        mov (16|M0)              r20.0<1>:f    r20.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r2.2<1>:f     r2.0<0;1,0>:hf                  
        mov (16|M0)              r18.0<1>:f    r4.0<1;1,0>:ud                   {Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r11.0<1>:ud   r53.0<1;1,0>:ud   r83.0<1;1,0>:ud  {AccWrEn}
        mul (16|M0)              acc2.0<1>:f   r2.2<0;1,0>:f     r20.0<1;1,0>:f   {Compacted}
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add (8|M0)               r32.1<2>:ud   r4.0<1;1,0>:ud    r50.0<1;1,0>:ud  {Compacted,I@3}
        add (8|M8)               r34.1<2>:ud   r20.0<1;1,0>:ud   r51.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r32.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r34.0<2>:d    r11.0<1;1,0>:d                  
        and (16|M0)              r6.0<1>:d     r46.0<1;1,0>:d    15:w               {Compacted}
// send: x for word half 0, low nibbles.
        send.ugm (16|M0)         r36      r32     null:0  0x0            0x08803580           {A@2,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (16|M0)              r24.0<1>:f    r24.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r2.0<1>:f     r2.1<0;1,0>:hf                  
        mov (16|M0)              r14.0<1>:f    r8.0<1;1,0>:ud                   {Compacted}
        mov (16|M0)              r12.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@1}
        mul (16|M0)              acc0.0<1>:f   r2.0<0;1,0>:f     -r24.0<1;1,0>:f  {Compacted,F@3}
        mad (16|M0)              r28.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r12.0<1>:f       {F@2}
        mad (16|M0)              r30.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r14.0<1>:f      
        mad (16|M0)              r6.0<1>:f     acc0.0<1;0>:f     acc2.0<1;0>:f     r16.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r18.0<1>:f      
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r42.0<1;1,0>:f   {Compacted,$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r40.0<1>:f       {F@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r38.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r36.0<1>:f      
        add (16|M0)              r66.0<1>:f    r66.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.0)  goto (16|M0)                         L2360                  L2360                
L2200:
        shr (16|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    r62.0<1;1,0>:d   {F@4}
        shr (16|M0)              r10.0<1>:ud   r3.1<0;1,0>:ud    r62.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r3.2<0;1,0>:ud    r62.0<1;1,0>:d  
        shr (16|M0)              r6.0<1>:ud    r6.0<1;1,0>:ud    2:w               {I@3}
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   2:w               {I@3}
        shr (16|M0)              r8.0<1>:ud    r4.0<1;1,0>:ud    4:w               {I@3}
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r18.0<1>:ud   r4.0<1;0>:ud      r98.0<0;0>:ud     r6.0<1>:ud       {I@2} // s0&s1|s2
        bfn.0xF8 (16|M0)         r22.0<1>:ud   r8.0<1;0>:ud      r98.0<0;0>:ud     r10.0<1>:ud      {I@2} // s0&s1|s2
        goto (16|M0)                         L2360                  L2424                
L2360:
        join (16|M0)                         L2424                                
L2376:
        shr (16|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    r68.0<1;1,0>:d  
        shr (16|M0)              r6.0<1>:ud    r3.1<0;1,0>:ud    r68.0<1;1,0>:d  
        and (16|M0)              r18.0<1>:d    r4.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (16|M0)              r22.0<1>:d    r6.0<1;1,0>:d     63:w               {Compacted,I@2}
L2424:
        join (16|M0)                         L4040                                
L2440:
        and (16|M0)              r4.0<1>:d     r88.0<1;1,0>:d    15:w               {Compacted}
        and (16|M0)              r6.0<1>:d     r86.0<1;1,0>:d    15:w               {Compacted}
        mov (16|M0)              r10.0<1>:f    r4.0<1;1,0>:ud                   {Compacted,I@2}
        addc (8|M0)              r4.0<1>:ud    r52.0<1;1,0>:ud   r80.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        and (16|M0)              r8.0<1>:d     r84.0<1;1,0>:d    15:w               {Compacted}
        mov (16|M0)              r12.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r5.0<1>:ud    r53.0<1;1,0>:ud   r81.0<1;1,0>:ud  {AccWrEn}
        mov (16|M0)              r14.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,I@3}
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add (8|M0)               r34.1<2>:ud   r6.0<1;1,0>:ud    r50.0<1;1,0>:ud  {Compacted,I@3}
        add (8|M8)               r36.1<2>:ud   r8.0<1;1,0>:ud    r51.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r34.0<2>:d    r4.0<1;1,0>:d                   
        mov (8|M8)               r36.0<2>:d    r5.0<1;1,0>:d                   
        mov (16|M0)              r16.0<1>:f    r44.0<1;1,0>:ud                  {Compacted}
// send: x for word half 0, high nibbles.
        send.ugm (16|M0)         r38      r34     null:0  0x0            0x08803580           {A@1,$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (16|M0)              r18.0<1>:f    r18.0<1;1,0>:ud                  {Compacted}
        mov (16|M0)              r22.0<1>:f    r22.0<1;1,0>:ud                  {Compacted}
        mul (16|M0)              acc0.0<1>:f   r2.2<0;1,0>:f     r18.0<1;1,0>:f   {Compacted,F@2}
        mul (16|M0)              acc2.0<1>:f   r2.0<0;1,0>:f     -r22.0<1;1,0>:f  {Compacted,F@2}
        mad (16|M0)              r26.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r10.0<1>:f      
        mad (16|M0)              r28.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r12.0<1>:f      
        mad (16|M0)              r30.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r14.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r16.0<1>:f      
(W)     mov (1|M0)               f1.1<1>:uw    0x0:uw                             
        shr (16|M0)              r90.0<1>:ud   r48.0<1;1,0>:ud   4:w              
        shr (16|M0)              r88.0<1>:ud   r48.0<1;1,0>:ud   12:w              
        shr (16|M0)              r86.0<1>:ud   r48.0<1;1,0>:ud   20:w              
        shr (16|M0)              r84.0<1>:ud   r48.0<1;1,0>:ud   28:w              
        shr (16|M0)              r18.0<1>:ud   r48.0<1;1,0>:ud   16:w               {F@6}
        shr (16|M0)              r20.0<1>:ud   r48.0<1;1,0>:ud   8:w              
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted,$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r42.0<1>:f       {F@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r40.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r38.0<1>:f      
        add (16|M0)              r66.0<1>:f    r66.0<1;1,0>:f    acc0.0<1;1,0>:f 
        shr (16|M0)              r16.0<1>:ud   r48.0<1;1,0>:ud   24:w               {F@6}
(f1.1)  goto (16|M0)                         L3080                  L3080                
L2912:
        shr (16|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    r60.0<1;1,0>:d  
        shr (16|M0)              r12.0<1>:ud   r3.1<0;1,0>:ud    r60.0<1;1,0>:d  
        shr (16|M0)              r6.0<1>:ud    r6.0<1;1,0>:ud    2:w               {I@2}
        shr (16|M0)              r4.0<1>:ud    r3.2<0;1,0>:ud    r60.0<1;1,0>:d  
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   2:w               {I@3}
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted,I@3}
        shr (16|M0)              r10.0<1>:ud   r4.0<1;1,0>:ud    4:w               {I@3}
        and (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r8.0<1>:ud    r4.0<1;0>:ud      r98.0<0;0>:ud     r6.0<1>:ud       {I@3} // s0&s1|s2
        bfn.0xF8 (16|M0)         r12.0<1>:ud   r10.0<1;0>:ud     r98.0<0;0>:ud     r12.0<1>:ud      {I@2} // s0&s1|s2
        mov (16|M0)              r14.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,I@2}
        mov (16|M0)              r96.0<1>:f    r12.0<1;1,0>:ud                  {Compacted,I@1}
        mul (16|M0)              r56.0<1>:f    r14.0<1;1,0>:f    r2.2<0;1,0>:f    {Compacted,F@2}
L3080:
        join (16|M0)                         L4040                                
L3096:
        addc (8|M0)              r30.0<1>:ud   r52.0<1;1,0>:ud   r78.0<1;1,0>:ud  {AccWrEn,Compacted}
        and (16|M0)              r6.0<1>:d     r48.0<1;1,0>:d    15:w               {Compacted}
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r53.0<1;1,0>:ud   r79.0<1;1,0>:ud  {AccWrEn}
        mov (16|M0)              r12.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@3}
        mov (8|M8)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add (8|M0)               r33.1<2>:ud   r32.0<1;1,0>:ud   r50.0<1;1,0>:ud  {Compacted,I@3}
        add (8|M8)               r35.1<2>:ud   r6.0<1;1,0>:ud    r51.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r33.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M8)               r35.0<2>:d    r31.0<1;1,0>:d                  
        and (16|M0)              r4.0<1>:d     r16.0<1;1,0>:d    15:w               {Compacted}
// send: x for word half 1, low nibbles.
        send.ugm (16|M0)         r38      r33     null:0  0x0            0x08803580           {A@2,$7} // wr:4+0, rd:8; load.ugm.d32x4.a64
        and (16|M0)              r8.0<1>:d     r20.0<1;1,0>:d    15:w               {Compacted}
        and (16|M0)              r10.0<1>:d    r18.0<1;1,0>:d    15:w               {Compacted}
        mov (16|M0)              r14.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,I@2}
        mul (16|M0)              acc0.0<1>:f   r2.0<0;1,0>:f     -r96.0<1;1,0>:f  {Compacted}
        mov (16|M0)              r16.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@1}
        mov (16|M0)              r18.0<1>:f    r4.0<1;1,0>:ud                   {Compacted}
        mad (16|M0)              r22.0<1>:f    acc0.0<1;0>:f     r56.0<1;0>:f      r12.0<1>:f      
        mad (16|M0)              r24.0<1>:f    acc0.0<1;0>:f     r56.0<1;0>:f      r14.0<1>:f       {F@5}
        mad (16|M0)              acc2.0<1>:f   acc0.0<1;0>:f     r56.0<1;0>:f      r16.0<1>:f       {F@4}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r56.0<1;0>:f      r18.0<1>:f       {F@4}
(W)     mov (1|M0)               f1.0<1>:uw    0x0:uw                             
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted,$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r42.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r40.0<1>:f       {F@5}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r38.0<1>:f      
        add (16|M0)              r44.0<1>:f    r66.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  goto (16|M0)                         L3608                  L3608                
L3440:
        shr (16|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    r58.0<1;1,0>:d  
        shr (16|M0)              r12.0<1>:ud   r3.1<0;1,0>:ud    r58.0<1;1,0>:d  
        shr (16|M0)              r6.0<1>:ud    r6.0<1;1,0>:ud    2:w               {I@2}
        shr (16|M0)              r4.0<1>:ud    r3.2<0;1,0>:ud    r58.0<1;1,0>:d  
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   2:w               {I@3}
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted,I@3}
        shr (16|M0)              r10.0<1>:ud   r4.0<1;1,0>:ud    4:w               {I@3}
        and (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r8.0<1>:ud    r4.0<1;0>:ud      r98.0<0;0>:ud     r6.0<1>:ud       {I@3} // s0&s1|s2
        bfn.0xF8 (16|M0)         r12.0<1>:ud   r10.0<1;0>:ud     r98.0<0;0>:ud     r12.0<1>:ud      {I@2} // s0&s1|s2
        mov (16|M0)              r14.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,I@2}
        mov (16|M0)              r92.0<1>:f    r12.0<1;1,0>:ud                  {Compacted,I@1}
        mul (16|M0)              r54.0<1>:f    r14.0<1;1,0>:f    r2.2<0;1,0>:f    {Compacted,F@2}
L3608:
        join (16|M0)                         L4040                                
L3624:
        addc (8|M0)              r28.0<1>:ud   r52.0<1;1,0>:ud   r76.0<1;1,0>:ud  {AccWrEn,Compacted}
        and (16|M0)              r4.0<1>:d     r90.0<1;1,0>:d    15:w               {Compacted}
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r53.0<1;1,0>:ud   r77.0<1;1,0>:ud  {AccWrEn}
        mov (16|M0)              r10.0<1>:f    r4.0<1;1,0>:ud                   {Compacted,I@3}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add (8|M0)               r31.1<2>:ud   r30.0<1;1,0>:ud   r50.0<1;1,0>:ud  {Compacted,I@3}
        add (8|M8)               r33.1<2>:ud   r4.0<1;1,0>:ud    r51.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r31.0<2>:d    r28.0<1;1,0>:d                  
        mov (8|M8)               r33.0<2>:d    r29.0<1;1,0>:d                  
        and (16|M0)              r6.0<1>:d     r88.0<1;1,0>:d    15:w               {Compacted}
// send: x for word half 1, high nibbles.
        send.ugm (16|M0)         r36      r31     null:0  0x0            0x08803580           {A@2,$8} // wr:4+0, rd:8; load.ugm.d32x4.a64
        and (16|M0)              r8.0<1>:d     r86.0<1;1,0>:d    15:w               {Compacted}
        mov (16|M0)              r16.0<1>:f    r84.0<1;1,0>:ud                  {Compacted}
        mul (16|M0)              acc0.0<1>:f   r2.0<0;1,0>:f     -r92.0<1;1,0>:f  {Compacted}
        mov (16|M0)              r12.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@2}
        mov (16|M0)              r14.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,I@1}
        mad (16|M0)              r20.0<1>:f    acc0.0<1;0>:f     r54.0<1;0>:f      r10.0<1>:f      
        mad (16|M0)              r22.0<1>:f    acc0.0<1;0>:f     r54.0<1;0>:f      r12.0<1>:f       {F@3}
        mad (16|M0)              acc2.0<1>:f   acc0.0<1;0>:f     r54.0<1;0>:f      r14.0<1>:f       {F@3}
        mad (16|M0)              r26.0<1>:f    acc0.0<1;0>:f     r54.0<1;0>:f      r16.0<1>:f      
(W)     add (1|M0)               r98.3<1>:d    r98.3<0;1,0>:d    1:w               {Compacted}
(W)     addc (1|M0)              r2.0<1>:ud    r98.1<0;1,0>:ud   0x90:ud              {AccWrEn,F@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r98.3<0;1,0>:ud   r98.4<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$4.dst}
(W)     add (1|M0)               r98.2<1>:ud   r3.0<0;1,0>:ud    r98.2<0;1,0>:ud  {I@1}
        mul (16|M0)              acc0.0<1>:f   r26.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r40.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r38.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r36.0<1>:f      
        add (16|M0)              r66.0<1>:f    r44.0<1;1,0>:f    acc0.0<1;1,0>:f 
(~f0.1) goto (16|M0)                         L4040                  L4040                
L4008:
(W)     mov (1|M0)               r98.1<1>:d    r2.0<0;1,0>:d                   
(W)     jmpi                                 L1112                                
L4040:
        join (16|M0)                         L4384                                
// Reduce the lane sums; lane 0 owns the result.
L4056:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$4.dst}
        mov (16|M0)              r3.0<1>:ud    r66.0<1;1,0>:ud                  {F@1}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r95.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.3<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.4<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r98.0<1>:f    r2.3<0;1,0>:f     r2.4<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L4384                  L4384                
L4208:
(W)     mul (1|M0)               acc0.0<1>:ud  r98.5<0;1,0>:ud   r2.2<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r98.5<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r98.6<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,A@1}
(W)     add (1|M0)               r2.3<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@2}
(W)     shr (1|M0)               r2.5<1>:ud    r5.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r8.0<1>:ud    r2.4<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@3}
(W)     shl (1|M0)               r7.0<1>:d     r2.3<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r10.0<1>:d    r7.0<0;1,0>:d     r2.5<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted}
(W)     add3 (1|M0)              r12.1<2>:ud   r9.0<0;0>:ud      r10.0<0;0>:ud     r1.7<0>:ud       {I@1}
// send: store y[slot * n + row].
(W)     send.ugm (1|M0)          null     r12     r98:1   0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4384:
        join (16|M0)                         L4400                                
L4400:
(W)     mov (8|M0)               r127.0<1>:f   r94.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4424:
(W)     mov (16|M0)              null<1>:ud    0x59C25C94:ud                             
(W)     mov (16|M0)              null<1>:ud    0x81ECC03B:ud                             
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
