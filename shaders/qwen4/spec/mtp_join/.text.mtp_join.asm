// mtp_join(e, h, enorm, hnorm, joined, width, epsilon): per stream s, joined[s] = [norm(e) * enorm,
// norm(h[s]) * hnorm[s]], norm(v) = v * rsqrt(sum(v^2) / width + epsilon). SIMD8; four groups of 128 per
// stream, each norming the whole of e and h[s] and writing a quarter of both halves. Baseline mtp_join.cl.
// Registers: r4-r5 the arguments (e r4.0-1, h r4.2-3, enorm r4.4-5, hnorm r4.6-7, joined r5.0-1, width r5.2,
// epsilon r5.3), r74 thread payload, r75.0 group, r79 4 * local id; r75.1/r76.0 h[s], r75.2/r77.0 hnorm[s],
// r75.3/r78.0 joined[s] (high/low dwords); r84-r89 the float4 sums of squares.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// The local ids and the arguments (indirect data, oword block reads).
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r74.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// s = group >> 2; the addresses of h[s], hnorm[s] (s * width floats on) and joined[s] (2 * s * width on).
(W)     mov (1|M0)               r75.0<1>:d    r74.1<0;1,0>:d                   {A@1}
        shl (8|M0)               r79.0<1>:d    r1.0<1;1,0>:uw    2:w               {$0.dst}
(W)     shr (1|M0)               r2.0<1>:ud    r75.0<0;1,0>:ud   2:w               {I@2}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r79.0<1;1,0>:ud   r5.2<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.4<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.2<0;1,0>:d    {Compacted,$1.dst}
(W)     shl (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted}
(W)     shl (1|M0)               r5.4<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r76.0<1>:ud   r5.4<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r77.0<1>:ud   r5.4<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r75.1<1>:ud   r7.0<0;0>:ud      r6.0<0;0>:ud      r4.3<0>:ud       {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r9.0<0;1,0>:d     r5.4<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r10.0<1>:d    r9.0<0;1,0>:d     r5.2<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r75.2<1>:ud   r8.0<0;0>:ud      r6.0<0;0>:ud      r4.7<0>:ud       {I@3}
(W)     shl (1|M0)               r11.0<1>:d    r10.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r14.0<1>:ud   r10.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r78.0<1>:ud   r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r75.3<1>:ud   r15.0<0;0>:ud     r14.0<0;0>:ud     r5.1<0>:ud       {I@1}
// width <= 4 * local id: no values, the sums stay 0.
(f0.1)  goto (8|M0)                          L624                  L624                
L584:
        mov (8|M0)               r80.0<1>:ud   0x0:ud                             
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L624                  L2000                
L624:
        join (8|M0)                          L2000                                
L640:
// Norm loop set-up: i = 4 * local id, the sums 0.
(W)     mov (1|M0)               r75.4<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r75.5<1>:d    r4.1<0;1,0>:d                   
        mov (8|M0)               r82.0<1>:d    r79.0<1;1,0>:d                  
        mov (8|M0)               r90.0<1>:ud   0x0:ud                             
        mov (8|M0)               r91.0<1>:ud   0x0:ud                             
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
// Norm loop, unrolled four times, 512 values per step: load.ugm.d32x4 of e[i..i+3] and h[s][i..i+3] (the
// next steps' loads issue before this step's sums), fma into the sums, leave once i >= width.
L768:
        shl (8|M0)               r2.0<1>:d     r82.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r8.0<1>:ud    r82.0<1;1,0>:ud   30:w              
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r75.4<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (8|M0)               r83.0<1>:d    r82.0<1;1,0>:d    512:w               {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r76.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r12.1<2>:ud   r6.0<1;0>:ud      r8.0<1;0>:ud      r75.5<0>:ud      {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r12.0<2>:d    r3.0<1;1,0>:d                   
        add3 (8|M0)              r11.0<1>:ud   acc0.0<1;0>:ud    r75.1<0;0>:ud     r8.0<1>:ud      
        send.ugm (8|M0)          r18      r12     null:0  0x0            0x04403580           {A@2,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r14.1<2>:ud   r11.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r83.0<1;1,0>:ud   r5.2<0;1,0>:ud  
        send.ugm (8|M0)          r22      r14     null:0  0x0            0x04403580           {A@2,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$3.dst}
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r18.0<1;0>:f      r18.0<1>:f       {Compacted,F@1}
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r19.0<1;0>:f      r19.0<1>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r20.0<1;0>:f      r20.0<1>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r21.0<1;0>:f      r21.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r22.0<1;0>:f      r22.0<1>:f       {Compacted,$4.dst}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r23.0<1;0>:f      r23.0<1>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r24.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r25.0<1;0>:f      r25.0<1>:f       {Compacted}
(~f0.1) goto (8|M0)                          L1936                  L1936                
L1056:
        shl (8|M0)               r2.0<1>:d     r83.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r83.0<1;1,0>:ud   30:w              
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r75.4<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (8|M0)               r92.0<1>:d    r82.0<1;1,0>:d    1024:w               {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r76.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r12.1<2>:ud   r6.0<1;0>:ud      r8.0<1;0>:ud      r75.5<0>:ud      {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r12.0<2>:d    r3.0<1;1,0>:d                   
        add3 (8|M0)              r11.0<1>:ud   acc0.0<1;0>:ud    r75.1<0;0>:ud     r8.0<1>:ud      
        send.ugm (8|M0)          r18      r12     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r14.1<2>:ud   r11.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r92.0<1;1,0>:ud   r5.2<0;1,0>:ud  
        send.ugm (8|M0)          r22      r14     null:0  0x0            0x04403580           {A@1,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r18.0<1;0>:f      r18.0<1>:f       {Compacted,$5.dst}
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r19.0<1;0>:f      r19.0<1>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r20.0<1;0>:f      r20.0<1>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r21.0<1;0>:f      r21.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r22.0<1;0>:f      r22.0<1>:f       {Compacted,$6.dst}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r23.0<1;0>:f      r23.0<1>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r24.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r25.0<1;0>:f      r25.0<1>:f       {Compacted}
(~f0.0) goto (8|M0)                          L1936                  L1936                
L1336:
        shl (8|M0)               r2.0<1>:d     r92.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r92.0<1;1,0>:ud   30:w              
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r75.4<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (8|M0)               r93.0<1>:d    r82.0<1;1,0>:d    1536:w               {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r76.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r12.1<2>:ud   r6.0<1;0>:ud      r8.0<1;0>:ud      r75.5<0>:ud      {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r12.0<2>:d    r3.0<1;1,0>:d                   
        add3 (8|M0)              r11.0<1>:ud   acc0.0<1;0>:ud    r75.1<0;0>:ud     r8.0<1>:ud      
        send.ugm (8|M0)          r18      r12     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r14.1<2>:ud   r11.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r93.0<1;1,0>:ud   r5.2<0;1,0>:ud  
        send.ugm (8|M0)          r22      r14     null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r18.0<1;0>:f      r18.0<1>:f       {Compacted,$7.dst}
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r19.0<1;0>:f      r19.0<1>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r20.0<1;0>:f      r20.0<1>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r21.0<1;0>:f      r21.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r22.0<1;0>:f      r22.0<1>:f       {Compacted,$8.dst}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r23.0<1;0>:f      r23.0<1>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r24.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r25.0<1;0>:f      r25.0<1>:f       {Compacted}
(~f1.1) goto (8|M0)                          L1936                  L1936                
L1616:
        shl (8|M0)               r2.0<1>:d     r93.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r93.0<1;1,0>:ud   30:w              
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r75.4<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (8|M0)               r94.0<1>:d    r82.0<1;1,0>:d    2048:w              
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r76.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r12.1<2>:ud   r6.0<1;0>:ud      r8.0<1;0>:ud      r75.5<0>:ud      {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r12.0<2>:d    r3.0<1;1,0>:d                   
        add3 (8|M0)              r11.0<1>:ud   acc0.0<1;0>:ud    r75.1<0;0>:ud     r8.0<1>:ud      
        send.ugm (8|M0)          r18      r12     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r14.1<2>:ud   r11.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r94.0<1;1,0>:ud   r5.2<0;1,0>:ud  
        send.ugm (8|M0)          r22      r14     null:0  0x0            0x04403580           {A@1,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r18.0<1;0>:f      r18.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r19.0<1;0>:f      r19.0<1>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r20.0<1;0>:f      r20.0<1>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r21.0<1;0>:f      r21.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r22.0<1;0>:f      r22.0<1>:f       {Compacted,$10.dst}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r23.0<1;0>:f      r23.0<1>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r24.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r25.0<1;0>:f      r25.0<1>:f       {Compacted}
(~f1.0) goto (8|M0)                          L1936                  L1936                
L1904:
        mov (8|M0)               r82.0<1>:d    r94.0<1;1,0>:d                  
// Back to the next four steps.
(W)     jmpi                                 L768                                
L1936:
        join (8|M0)                          L2000                                
L1952:
        add (8|M0)               acc0.0<1>:f   r85.0<1;1,0>:f    r84.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               acc1.0<1>:f   r89.0<1;1,0>:f    r88.0<1;1,0>:f   {Compacted,F@4}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r91.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               r81.0<1>:f    acc0.0<1;1,0>:f   r86.0<1;1,0>:f   {Compacted}
        add (8|M0)               r80.0<1>:f    acc1.0<1;1,0>:f   r90.0<1;1,0>:f   {Compacted,F@6}
L2000:
        join (8|M0)                          L2016                                
L2016:
// sub_group_reduce_add of both sums (the float4 components first): r95 for e, r96 for h[s].
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
(W)     mov (8|M0)               r8.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r81.0<1;1,0>:ud                  {F@2}
        mov (8|M0)               r8.0<1>:ud    r80.0<1;1,0>:ud                  {F@1}
        mov (8|M0)               r12.0<1>:w    0x76543210:v                              
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@3}
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {I@3}
// Lane 0 of each subgroup stores them.
        cmp (8|M0)    (eq)f0.0   null<1>:w     r12.0<1;1,0>:w    0:w               {I@3}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@3}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r7.1<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,F@3}
(W)     add (1|M0)               r11.1<1>:f    r10.1<0;1,0>:f    r10.3<0;1,0>:f  
(W)     add (1|M0)               r95.0<1>:f    r7.0<0;1,0>:f     r7.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r96.0<1>:f    r11.0<0;1,0>:f    r11.1<0;1,0>:f   {Compacted,F@2}
(~f0.0) goto (8|M0)                          L2328                  L2328                
L2256:
// store.slm.d32x1t: partial[0][subgroup] at subgroup * 4 and partial[1][subgroup] at 64 + subgroup * 4.
(W)     shl (1|M0)               r2.0<1>:d     r74.8<0;1,0>:ub   2:w              
(W)     mov (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r2.0<0;1,0>:d     64:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.slm (1|M0)          null     r3      r95:1   0x0            0x02008504           {$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r6      r96:1   0x0            0x02008504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32x1t.a32
L2328:
        join (8|M0)                          L2344                                
L2344:
// SLM fence and workgroup barrier: every subgroup's partials are written.
(W)     send.slm (1|M0)          r2       r74     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$11.src}
(W)     mov (2|M0)               r3.10<1>:ub   r74.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// span = width / 4; items with 4 * local id >= span write nothing.
(W)     shr (1|M0)               r75.6<1>:ud   r5.2<0;1,0>:ud    2:w              
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r79.0<1;1,0>:ud   r75.6<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L6224                  L6224                
L2480:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw                             
(W)     mov (1|M0)               r3.0<1>:ud    0x40:uw                              {$14.src}
        sync.nop                             null                             {Compacted,$12.src}
// load.slm.d32x8t: the sixteen partials of e (bytes 0..63) and of h[s] (64..127), eight per load.
(W)     send.slm (1|M0)          r6       r2      null:0  0x0            0x0210C500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r7       r3      null:0  0x0            0x0210C500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r18.0<1>:ud   0x20:uw                             
(W)     mov (1|M0)               r19.0<1>:ud   0x60:uw                             
(W)     send.slm (1|M0)          r22      r18     null:0  0x0            0x0210C500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r23      r19     null:0  0x0            0x0210C500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x8t.a32
// The totals, divided by width (the IEEE division sequence).
(W)     mov (1|M0)               r30.0<1>:f    r5.2<0;1,0>:ud                   {Compacted}
(W)     add (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     0.0:f               {Compacted,$15.dst}
(W)     add (1|M0)               r9.0<1>:f     r7.0<0;1,0>:f     0.0:f               {Compacted,$0.dst}
(W)     add (1|M0)               r10.0<1>:f    r8.0<0;1,0>:f     r6.1<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r11.0<1>:f    r9.0<0;1,0>:f     r7.1<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r12.0<1>:f    r10.0<0;1,0>:f    r6.2<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r13.0<1>:f    r11.0<0;1,0>:f    r7.2<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r6.3<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r15.0<1>:f    r13.0<0;1,0>:f    r7.3<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r16.0<1>:f    r14.0<0;1,0>:f    r6.4<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r17.0<1>:f    r15.0<0;1,0>:f    r7.4<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r20.0<1>:f    r16.0<0;1,0>:f    r6.5<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r21.0<1>:f    r17.0<0;1,0>:f    r7.5<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r24.0<1>:f    r20.0<0;1,0>:f    r6.6<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r25.0<1>:f    r21.0<0;1,0>:f    r7.6<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r26.0<1>:f    r24.0<0;1,0>:f    r6.7<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r27.0<1>:f    r25.0<0;1,0>:f    r7.7<0;1,0>:f    {Compacted,F@2}
(W)     and (1|M0)    (eq)f1.1   r33.0<1>:d    r30.0<0;1,0>:d    2139095040:d              
(W)     and (1|M0)    (eq)f0.0   r34.0<1>:d    r30.0<0;1,0>:d    2139095040:d              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     add (1|M0)               r28.0<1>:f    r26.0<0;1,0>:f    r22.0<0;1,0>:f   {Compacted,F@2}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     add (1|M0)               r29.0<1>:f    r27.0<0;1,0>:f    r23.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (1|M0)               r37.0<1>:ud   0x4F800000:ud                             
(W)     add (1|M0)               r31.0<1>:f    r28.0<0;1,0>:f    r22.1<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r32.0<1>:f    r29.0<0;1,0>:f    r23.1<0;1,0>:f   {Compacted,F@2}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r33.0<0;1,0>:ud   0x64000000:ud              {I@3}
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r34.0<0;1,0>:ud   0x64000000:ud              {I@3}
(W&f1.1) sel (1|M0)              r40.0<1>:f    r37.0<0;1,0>:f    1.0:f               {I@3}
(W&f0.0) sel (1|M0)              r41.0<1>:f    r37.0<0;1,0>:f    1.0:f              
(W)     add (1|M0)               r35.0<1>:f    r31.0<0;1,0>:f    r22.2<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r36.0<1>:f    r32.0<0;1,0>:f    r23.2<0;1,0>:f   {Compacted,F@4}
(W)     and (1|M0)    (eq)f1.1   null<1>:d     r30.0<0;1,0>:d    8388607:d               {F@4}
(W)     and (1|M0)    (eq)f0.0   null<1>:d     r30.0<0;1,0>:d    8388607:d               {F@3}
(W)     add (1|M0)               r38.0<1>:f    r35.0<0;1,0>:f    r22.3<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r39.0<1>:f    r36.0<0;1,0>:f    r23.3<0;1,0>:f   {Compacted,F@2}
(W&~f1.0) sel (1|M0)             r44.0<1>:f    r40.0<0;1,0>:f    0x2F800000:f              
(W&~f0.1) sel (1|M0)             r45.0<1>:f    r41.0<0;1,0>:f    0x2F800000:f              
(W)     add (1|M0)               r42.0<1>:f    r38.0<0;1,0>:f    r22.4<0;1,0>:f   {Compacted,F@4}
(W&~f1.1) cmp (1|M0)  (eq)f1.1   null<1>:d     r33.0<0;1,0>:d    0:w              
(W)     add (1|M0)               r43.0<1>:f    r39.0<0;1,0>:f    r23.4<0;1,0>:f   {Compacted,F@4}
(W&~f0.0) cmp (1|M0)  (eq)f0.0   null<1>:d     r34.0<0;1,0>:d    0:w              
(W)     mul (1|M0)               r48.0<1>:f    r30.0<0;1,0>:f    r44.0<0;1,0>:f   {Compacted,F@4}
(W)     mul (1|M0)               r49.0<1>:f    r30.0<0;1,0>:f    r45.0<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r46.0<1>:f    r42.0<0;1,0>:f    r22.5<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r47.0<1>:f    r43.0<0;1,0>:f    r23.5<0;1,0>:f   {Compacted,F@4}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     math.inv (1|M0)          r52.0<1>:f    r48.0<0;1,0>:f                   {@4,$3}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(W)     math.inv (1|M0)          r53.0<1>:f    r49.0<0;1,0>:f                   {@3,$4}
(W)     add (1|M0)               r50.0<1>:f    r46.0<0;1,0>:f    r22.6<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r51.0<1>:f    r47.0<0;1,0>:f    r23.6<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r54.0<1>:f    r50.0<0;1,0>:f    r22.7<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r55.0<1>:f    r51.0<0;1,0>:f    r23.7<0;1,0>:f   {Compacted,F@2}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mul (1|M0)               r56.0<1>:f    r52.0<0;1,0>:f    r54.0<0;1,0>:f   {Compacted,F@2}
(W&f1.1) cmp (1|M0)   (eq)f1.1   null<1>:f     r54.0<0;1,0>:f    r30.0<0;1,0>:f   {I@2}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mul (1|M0)               r57.0<1>:f    r53.0<0;1,0>:f    r55.0<0;1,0>:f   {Compacted,F@3}
(W&f1.0) cmp (1|M0)   (eq)f1.0   null<1>:f     r55.0<0;1,0>:f    r30.0<0;1,0>:f   {I@1}
(W)     mul (1|M0)               r59.0<1>:f    r56.0<0;1,0>:f    r44.0<0;1,0>:f   {Compacted,F@4}
(W)     mul (1|M0)               r60.0<1>:f    r57.0<0;1,0>:f    r45.0<0;1,0>:f   {Compacted,F@3}
// part = group & 3, first = part * span; rsqrt(total / width + epsilon) for e (r75.7) and h[s] (r76.1);
// i = first + 4 * local id, end first + span.
(W)     and (1|M0)               r58.0<1>:d    r75.0<0;1,0>:d    3:w               {Compacted}
(W&~f1.1) sel (1|M0)             r62.0<1>:f    r59.0<0;1,0>:f    1.0:f               {F@2}
(W&~f1.0) sel (1|M0)             r63.0<1>:f    r60.0<0;1,0>:f    1.0:f               {F@2}
(W)     shl (1|M0)               r61.0<1>:d    r5.2<0;1,0>:d     2:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r58.0<0;1,0>:d    r75.12<0;1,0>:uw {Compacted,I@2}
(W)     add (1|M0)               r65.0<1>:f    r62.0<0;1,0>:f    r5.3<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r66.0<1>:f    r63.0<0;1,0>:f    r5.3<0;1,0>:f    {Compacted,F@2}
(W)     mach (1|M0)              r64.0<1>:d    r58.0<0;1,0>:d    r75.6<0;1,0>:d   {Compacted}
(W)     addc (1|M0)              r98.0<1>:ud   r78.0<0;1,0>:ud   r61.0<0;1,0>:ud  {AccWrEn,I@3}
        sync.nop                             null                             {Compacted,F@2}
(W)     math.rsqt (1|M0)         r75.7<1>:f    r65.0<0;1,0>:f                   {$5}
(W)     shr (1|M0)               r68.0<1>:ud   r5.2<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,F@1}
(W)     math.rsqt (1|M0)         r76.1<1>:f    r66.0<0;1,0>:f                   {$6}
(W)     mov (1|M0)               r70.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r76.4<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r76.5<1>:d    r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r76.6<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r76.7<1>:d    r4.5<0;1,0>:d                   
        add (8|M0)               r97.0<1>:d    r64.0<0;1,0>:d    r79.0<1;1,0>:d   {Compacted,I@7}
(W)     add (1|M0)               r76.2<1>:d    r64.0<0;1,0>:d    r75.6<0;1,0>:d   {$5.dst}
(W)     add3 (1|M0)              r76.3<1>:ud   r70.0<0;0>:ud     r75.3<0;0>:ud     r68.0<0>:ud      {I@7}
// Write loop, unrolled four times, 512 values per step: load.ugm.d32x4 of e[i..] and enorm[i..], store.ugm.d32x4
// of e * re * enorm to joined[s][i..]; load.ugm.d32x4 of h[s][i..] and hnorm[s][i..], store.ugm.d32x4 of
// h * rh * hnorm to joined[s][width + i..]; leave once i >= end.
L3520:
        shl (8|M0)               r2.0<1>:d     r97.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r8.0<1>:ud    r97.0<1;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$6.dst}
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r76.4<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (8|M0)               r99.0<1>:d    r97.0<1;1,0>:d    512:w               {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r2.0<1;1,0>:ud    r76.6<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r76.5<0>:ud      {I@2}
        mov (8|M0)               r16.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r19      r16     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add3 (8|M0)              r23.1<2>:ud   r18.0<1;0>:ud     r8.0<1;0>:ud      r76.7<0>:ud      {I@1}
        mov (8|M0)               r23.0<2>:d    r15.0<1;1,0>:d                  
        addc (8|M0)              r29.0<1>:ud   r78.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (8|M0)          r25      r23     null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r42.0<1>:ud   r76.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r35.0<1>:ud   r30.0<1;0>:ud     r75.3<0;0>:ud     r8.0<1>:ud       {I@2}
        mov (8|M0)               r43.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r40.1<2>:ud   r35.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r40.0<2>:d    r29.0<1;1,0>:d                  
        addc (8|M0)              r44.0<1>:ud   r77.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r45.0<1>:ud   r43.0<1;0>:ud     r75.1<0;0>:ud     r8.0<1>:ud       {I@4}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r47.1<2>:ud   r45.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r47.0<2>:d    r42.0<1;1,0>:d                  
        add3 (8|M0)              r49.0<1>:ud   acc0.0<1;0>:ud    r75.2<0;0>:ud     r8.0<1>:ud      
        addc (8|M0)              r60.0<1>:ud   r98.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r54.1<2>:ud   r49.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r54.0<2>:d    r44.0<1;1,0>:d                  
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r99.0<1;1,0>:ud   r76.2<0;1,0>:ud 
        add3 (8|M0)              r67.0<1>:ud   acc0.0<1;0>:ud    r76.3<0;0>:ud     r8.0<1>:ud      
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r72.1<2>:ud   r67.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r72.0<2>:d    r60.0<1;1,0>:d                  
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r75.7<0;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               acc1.0<1>:f   r20.0<1;1,0>:f    r75.7<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    r75.7<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r22.0<1;1,0>:f    r75.7<0;1,0>:f   {Compacted}
        mul (8|M0)               r36.0<1>:f    acc0.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r37.0<1>:f    acc1.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r38.0<1>:f    acc2.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r39.0<1>:f    acc3.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r40     r36:4   0x0            0x04003584           {A@1,$11} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          r50      r47     null:0  0x0            0x04403580           {$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r56      r54     null:0  0x0            0x04403580           {$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    r76.1<0;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    r76.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r52.0<1;1,0>:f    r76.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r53.0<1;1,0>:f    r76.1<0;1,0>:f   {Compacted}
        mul (8|M0)               r68.0<1>:f    acc0.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r69.0<1>:f    acc1.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r70.0<1>:f    acc2.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r71.0<1>:f    acc3.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r72     r68:4   0x0            0x04003584           {A@1,$14} // wr:2+4, rd:0; store.ugm.d32x4.a64
(~f0.1) goto (8|M0)                          L6224                  L6224                
L4200:
        shl (8|M0)               r2.0<1>:d     r99.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r99.0<1;1,0>:ud   30:w              
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r76.4<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (8|M0)               r100.0<1>:d   r97.0<1;1,0>:d    1024:w               {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r2.0<1;1,0>:ud    r76.6<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r76.5<0>:ud      {I@2}
        mov (8|M0)               r16.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r19      r16     null:0  0x0            0x04403580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add3 (8|M0)              r23.1<2>:ud   r18.0<1;0>:ud     r8.0<1;0>:ud      r76.7<0>:ud      {I@1}
        mov (8|M0)               r23.0<2>:d    r15.0<1;1,0>:d                  
        addc (8|M0)              r29.0<1>:ud   r78.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (8|M0)          r25      r23     null:0  0x0            0x04403580           {A@2,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r42.0<1>:ud   r76.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r35.0<1>:ud   r30.0<1;0>:ud     r75.3<0;0>:ud     r8.0<1>:ud       {I@2}
        mov (8|M0)               r43.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r40.1<2>:ud   r35.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r40.0<2>:d    r29.0<1;1,0>:d                  
        addc (8|M0)              r44.0<1>:ud   r77.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r45.0<1>:ud   r43.0<1;0>:ud     r75.1<0;0>:ud     r8.0<1>:ud       {I@4}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r47.1<2>:ud   r45.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r47.0<2>:d    r42.0<1;1,0>:d                  
        add3 (8|M0)              r49.0<1>:ud   acc0.0<1;0>:ud    r75.2<0;0>:ud     r8.0<1>:ud      
        addc (8|M0)              r60.0<1>:ud   r98.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r54.1<2>:ud   r49.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r54.0<2>:d    r44.0<1;1,0>:d                  
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r100.0<1;1,0>:ud  r76.2<0;1,0>:ud 
        add3 (8|M0)              r67.0<1>:ud   acc0.0<1;0>:ud    r76.3<0;0>:ud     r8.0<1>:ud      
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r72.1<2>:ud   r67.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r72.0<2>:d    r60.0<1;1,0>:d                  
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r75.7<0;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               acc1.0<1>:f   r20.0<1;1,0>:f    r75.7<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    r75.7<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r22.0<1;1,0>:f    r75.7<0;1,0>:f   {Compacted}
        mul (8|M0)               r36.0<1>:f    acc0.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r37.0<1>:f    acc1.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r38.0<1>:f    acc2.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r39.0<1>:f    acc3.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r40     r36:4   0x0            0x04003584           {A@1,$1} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          r50      r47     null:0  0x0            0x04403580           {$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r56      r54     null:0  0x0            0x04403580           {$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    r76.1<0;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    r76.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r52.0<1;1,0>:f    r76.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r53.0<1;1,0>:f    r76.1<0;1,0>:f   {Compacted}
        mul (8|M0)               r68.0<1>:f    acc0.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r69.0<1>:f    acc1.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r70.0<1>:f    acc2.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r71.0<1>:f    acc3.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r72     r68:4   0x0            0x04003584           {A@1,$4} // wr:2+4, rd:0; store.ugm.d32x4.a64
(~f0.0) goto (8|M0)                          L6224                  L6224                
L4872:
        shl (8|M0)               r2.0<1>:d     r100.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r100.0<1;1,0>:ud  30:w              
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r76.4<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (8|M0)               r101.0<1>:d   r97.0<1;1,0>:d    1536:w               {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r2.0<1;1,0>:ud    r76.6<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r76.5<0>:ud      {I@2}
        mov (8|M0)               r16.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r19      r16     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add3 (8|M0)              r23.1<2>:ud   r18.0<1;0>:ud     r8.0<1;0>:ud      r76.7<0>:ud      {I@1}
        mov (8|M0)               r23.0<2>:d    r15.0<1;1,0>:d                  
        addc (8|M0)              r29.0<1>:ud   r78.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (8|M0)          r25      r23     null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r42.0<1>:ud   r76.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r35.0<1>:ud   r30.0<1;0>:ud     r75.3<0;0>:ud     r8.0<1>:ud       {I@2}
        mov (8|M0)               r43.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r40.1<2>:ud   r35.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r40.0<2>:d    r29.0<1;1,0>:d                  
        addc (8|M0)              r44.0<1>:ud   r77.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r45.0<1>:ud   r43.0<1;0>:ud     r75.1<0;0>:ud     r8.0<1>:ud       {I@4}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r47.1<2>:ud   r45.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r47.0<2>:d    r42.0<1;1,0>:d                  
        add3 (8|M0)              r49.0<1>:ud   acc0.0<1;0>:ud    r75.2<0;0>:ud     r8.0<1>:ud      
        addc (8|M0)              r60.0<1>:ud   r98.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r54.1<2>:ud   r49.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r54.0<2>:d    r44.0<1;1,0>:d                  
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r101.0<1;1,0>:ud  r76.2<0;1,0>:ud 
        add3 (8|M0)              r67.0<1>:ud   acc0.0<1;0>:ud    r76.3<0;0>:ud     r8.0<1>:ud      
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r72.1<2>:ud   r67.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r72.0<2>:d    r60.0<1;1,0>:d                  
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r75.7<0;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               acc1.0<1>:f   r20.0<1;1,0>:f    r75.7<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    r75.7<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r22.0<1;1,0>:f    r75.7<0;1,0>:f   {Compacted}
        mul (8|M0)               r36.0<1>:f    acc0.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r37.0<1>:f    acc1.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r38.0<1>:f    acc2.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r39.0<1>:f    acc3.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r40     r36:4   0x0            0x04003584           {A@1,$9} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          r50      r47     null:0  0x0            0x04403580           {$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r56      r54     null:0  0x0            0x04403580           {$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    r76.1<0;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    r76.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r52.0<1;1,0>:f    r76.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r53.0<1;1,0>:f    r76.1<0;1,0>:f   {Compacted}
        mul (8|M0)               r68.0<1>:f    acc0.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r69.0<1>:f    acc1.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r70.0<1>:f    acc2.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r71.0<1>:f    acc3.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r72     r68:4   0x0            0x04003584           {A@1,$12} // wr:2+4, rd:0; store.ugm.d32x4.a64
(~f1.1) goto (8|M0)                          L6224                  L6224                
L5544:
        shl (8|M0)               r2.0<1>:d     r101.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r101.0<1;1,0>:ud  30:w              
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r76.4<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (8|M0)               r97.0<1>:d    r97.0<1;1,0>:d    2048:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r15.0<1>:ud   r2.0<1;1,0>:ud    r76.6<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r76.5<0>:ud      {I@2}
        mov (8|M0)               r16.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r19      r16     null:0  0x0            0x04403580           {A@2,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add3 (8|M0)              r23.1<2>:ud   r18.0<1;0>:ud     r8.0<1;0>:ud      r76.7<0>:ud      {I@1}
        mov (8|M0)               r23.0<2>:d    r15.0<1;1,0>:d                  
        addc (8|M0)              r29.0<1>:ud   r78.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (8|M0)          r25      r23     null:0  0x0            0x04403580           {A@2,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r42.0<1>:ud   r76.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r35.0<1>:ud   r30.0<1;0>:ud     r75.3<0;0>:ud     r8.0<1>:ud       {I@2}
        mov (8|M0)               r43.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r40.1<2>:ud   r35.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r40.0<2>:d    r29.0<1;1,0>:d                  
        addc (8|M0)              r44.0<1>:ud   r77.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r45.0<1>:ud   r43.0<1;0>:ud     r75.1<0;0>:ud     r8.0<1>:ud       {I@4}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r47.1<2>:ud   r45.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r47.0<2>:d    r42.0<1;1,0>:d                  
        add3 (8|M0)              r49.0<1>:ud   acc0.0<1;0>:ud    r75.2<0;0>:ud     r8.0<1>:ud      
        addc (8|M0)              r60.0<1>:ud   r98.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r54.1<2>:ud   r49.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r54.0<2>:d    r44.0<1;1,0>:d                  
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r97.0<1;1,0>:ud   r76.2<0;1,0>:ud 
        add3 (8|M0)              r67.0<1>:ud   acc0.0<1;0>:ud    r76.3<0;0>:ud     r8.0<1>:ud      
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r72.1<2>:ud   r67.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r72.0<2>:d    r60.0<1;1,0>:d                  
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r75.7<0;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc1.0<1>:f   r20.0<1;1,0>:f    r75.7<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r21.0<1;1,0>:f    r75.7<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r22.0<1;1,0>:f    r75.7<0;1,0>:f   {Compacted}
        mul (8|M0)               r36.0<1>:f    acc0.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r37.0<1>:f    acc1.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r38.0<1>:f    acc2.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r39.0<1>:f    acc3.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r40     r36:4   0x0            0x04003584           {A@1,$7} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          r50      r47     null:0  0x0            0x04403580           {$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r56      r54     null:0  0x0            0x04403580           {$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    r76.1<0;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    r76.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r52.0<1;1,0>:f    r76.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r53.0<1;1,0>:f    r76.1<0;1,0>:f   {Compacted}
        mul (8|M0)               r68.0<1>:f    acc0.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r69.0<1>:f    acc1.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r70.0<1>:f    acc2.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r71.0<1>:f    acc3.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r72     r68:4   0x0            0x04003584           {A@1,$8} // wr:2+4, rd:0; store.ugm.d32x4.a64
// Back to the next four steps.
(f1.0)  goto.b (8|M0)                        L6224                  L3520                
L6224:
        join (8|M0)                          L6240                                
L6240:
(W)     mov (8|M0)               r127.0<1>:f   r74.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6264:
(W)     mov (16|M0)              null<1>:ud    0x7372EFE0:ud                             
(W)     mov (16|M0)              null<1>:ud    0x5DFD6701:ud                             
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
