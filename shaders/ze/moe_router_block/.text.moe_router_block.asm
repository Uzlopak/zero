// moe_router_block(x, w, y, k, n): y[row] = dot(w[row], x) for an FP32 matrix (expert router, shared gate).
// SIMD16 on SIMD8 hardware; one subgroup takes two rows, eight subgroups per group of 128. Each lane sums
// values i = lane, lane + 16, ... in order (moe_router_batch matches it bit for bit). Baseline ../moe_router_block.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r36.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r36.1<0;1,0>:d    4:w               {Compacted,A@1}
(W)     shl (1|M0)               r3.0<1>:d     r36.8<0;1,0>:ub   1:w              
(W)     add (1|M0)               r37.0<1>:d    r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r37.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
// Subgroups past the last row exit.
(~f1.1) goto (16|M0)                         L2864                  L2864                
L144:
(W)     add (1|M0)               r2.0<1>:d     r1.7<0;1,0>:d     -1:w               {Compacted}
(W)     or (1|M0)                r37.1<1>:d    r37.0<0;1,0>:d    1:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r37.0<0;1,0>:ud   r2.0<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r13.0<1>:ud   r37.1<0;1,0>:ud   r2.0<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    r1.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r1.6<0;1,0>:ud    0x80:uw             
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r8.0<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r6.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r7.0<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r11.0<1>:ud   r6.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (8|M0)               r105.0<1>:w   0x76543210:v                              
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r13.0<0;1,0>:ud   r1.12<0;1,0>:uw 
(W)     mach (1|M0)              r15.0<1>:ud   r13.0<0;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r10.0<1>:d    r8.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@6}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r18.0<1>:d    r15.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r16.0<1>:d    r14.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r17.0<1>:ud   r14.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r20.0<1>:ud   r16.0<0;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r19.0<1>:d    r18.0<0;1,0>:d    r17.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r37.2<2>:d    r11.0<0;1,0>:d                  
(W)     add (8|M0)               r105.8<1>:w   r105.0<1;1,0>:w   8:w              
(W)     add3 (1|M0)              r37.3<2>:ud   r12.0<0;0>:ud     r10.0<0;0>:ud     r1.3<0>:ud      
(W)     mov (1|M0)               r37.4<2>:d    r20.0<0;1,0>:d                   {I@6}
(W)     add3 (1|M0)              r37.5<2>:ud   r21.0<0;0>:ud     r19.0<0;0>:ud     r1.3<0>:ud       {I@5}
(~f1.0) goto (16|M0)                         L584                  L584                
L528:
        mov (16|M0)              r106.0<1>:ud  0x0:ud                             
        mov (16|M0)              r108.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r37.6<1>:d    0:w                              
        goto (16|M0)                         L584                  L1920                
L584:
        join (16|M0)                         L1920                                
L600:
        mov (16|M0)              r106.0<1>:ud  0x0:ud                             
        mov (16|M0)              r108.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r37.7<1>:d    128:w                              
// Main loop, 128 values per row per trip: k / 128 trips.
L640:
(W)     mov (2|M0)               r2.0<1>:f     r1.0<1;1,0>:f                    {Compacted}
(W)     mov (2|M0)               r8.0<1>:ud    r37.2<1;1,0>:ud                  {I@7}
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    0x80:ud              {AccWrEn,F@1}
(W)     mov (2|M0)               r17.0<1>:ud   r37.4<1;1,0>:ud                  {I@7}
(W)     add (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud  r2.1<0;1,0>:ud  
(W)     addc (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    0x100:ud              {AccWrEn}
// Block read of 32 dwords of x (a quarter of the 128).
(W)     send.ugm (1|M0)          r20      r2      null:0  0x0            0x0240E580           {$0} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud  r2.1<0;1,0>:ud  
(W)     addc (1|M0)              r7.0<1>:ud    r2.0<0;1,0>:ud    0x180:ud              {AccWrEn}
// Block read of 32 dwords of the first row.
(W)     send.ugm (1|M0)          r38      r8      null:0  0x0            0x0240E580           {A@7,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud  r2.1<0;1,0>:ud  
(W)     addc (1|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    0x80:ud              {AccWrEn}
// Block read of 32 dwords of the second row.
(W)     send.ugm (1|M0)          r58      r17     null:0  0x0            0x0240E580           {A@7,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud  r8.1<0;1,0>:ud  
(W)     addc (1|M0)              r12.0<1>:ud   r8.0<0;1,0>:ud    0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r75.0<1>:f    r3.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud  r8.1<0;1,0>:ud  
(W)     addc (1|M0)              r14.0<1>:ud   r8.0<0;1,0>:ud    0x180:ud              {AccWrEn}
(W)     mov (1|M0)               r75.1<1>:ud   r4.0<0;1,0>:ud                   {I@7}
(W)     add (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud  r8.1<0;1,0>:ud  
(W)     addc (1|M0)              r16.0<1>:ud   r37.2<0;1,0>:ud   0x200:ud              {AccWrEn}
(W)     mov (1|M0)               r76.0<1>:f    r10.0<0;1,0>:f                   {Compacted,I@7}
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r19.0<1>:ud   r17.0<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r76.1<1>:ud   r11.0<0;1,0>:ud                  {I@7}
(W)     add (1|M0)               r74.0<1>:ud   acc0.0<0;1,0>:ud  r17.1<0;1,0>:ud 
(W)     mov (1|M0)               r77.0<1>:f    r19.0<0;1,0>:f                   {Compacted,I@3}
(W)     addc (1|M0)              r78.0<1>:ud   r17.0<0;1,0>:ud   0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r77.1<1>:ud   r74.0<0;1,0>:ud                  {I@2}
        sync.nop                             null                             {Compacted,F@3}
// Block read of 32 dwords of x (a quarter of the 128).
(W)     send.ugm (1|M0)          r24      r75     null:0  0x0            0x0240E580           {$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.nop                             null                             {Compacted,F@2}
// Block read of 32 dwords of the first row.
(W)     send.ugm (1|M0)          r42      r76     null:0  0x0            0x0240E580           {$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
// Block read of 32 dwords of the second row.
(W)     send.ugm (1|M0)          r62      r77     null:0  0x0            0x0240E580           {A@1,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r79.0<1>:ud   acc0.0<0;1,0>:ud  r17.1<0;1,0>:ud 
(W)     mov (1|M0)               r80.0<1>:f    r5.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r80.1<1>:ud   r6.0<0;1,0>:ud                  
(W)     mov (1|M0)               r81.0<1>:f    r12.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r81.1<1>:ud   r13.0<0;1,0>:ud                 
(W)     mov (1|M0)               r82.0<1>:f    r78.0<0;1,0>:f                   {Compacted}
(W)     addc (1|M0)              r83.0<1>:ud   r17.0<0;1,0>:ud   0x180:ud              {AccWrEn}
(W)     mov (1|M0)               r82.1<1>:ud   r79.0<0;1,0>:ud                  {I@4}
// Block read of 32 dwords of x (a quarter of the 128).
(W)     send.ugm (1|M0)          r28      r80     null:0  0x0            0x0240E580           {A@3,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a64
// Block read of 32 dwords of the first row.
(W)     send.ugm (1|M0)          r46      r81     null:0  0x0            0x0240E580           {A@2,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a64
// Block read of 32 dwords of the second row.
(W)     send.ugm (1|M0)          r66      r82     null:0  0x0            0x0240E580           {A@1,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r84.0<1>:ud   acc0.0<0;1,0>:ud  r17.1<0;1,0>:ud 
(W)     mov (1|M0)               r85.0<1>:f    r7.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r85.1<1>:ud   r9.0<0;1,0>:ud                  
(W)     mov (1|M0)               r86.0<1>:f    r14.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r86.1<1>:ud   r15.0<0;1,0>:ud                 
(W)     mov (1|M0)               r87.0<1>:f    r83.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r87.1<1>:ud   r84.0<0;1,0>:ud                  {I@3}
// Block read of 32 dwords of x (a quarter of the 128).
(W)     send.ugm (1|M0)          r32      r85     null:0  0x0            0x0240E580           {A@3,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a64
// Block read of 32 dwords of the first row.
(W)     send.ugm (1|M0)          r50      r86     null:0  0x0            0x0240E580           {A@2,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a64
// Block read of 32 dwords of the second row.
(W)     send.ugm (1|M0)          r70      r87     null:0  0x0            0x0240E580           {A@1,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     add (1|M0)               r110.0<1>:d   r37.7<0;1,0>:d    128:w               {Compacted}
(W)     addc (1|M0)              r104.0<1>:ud  r37.4<0;1,0>:ud   0x200:ud              {AccWrEn}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r110.0<0;1,0>:ud  r1.6<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r17.0<1>:ud   r1.0<0;1,0>:ud    0x200:ud              {AccWrEn,$2.src}
(W)     mov (1|M0)               r37.6<1>:d    r37.7<0;1,0>:d                  
(W)     mov (1|M0)               r74.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r37.2<2>:d    r16.0<0;1,0>:d                  
        sync.allwr                           ($0,$1)                
        mad (16|M0)              acc0.0<1>:f   r108.0<1;0>:f     r20.0<1;0>:f      r38.0<1>:f       {Compacted,A@2}
        mad (16|M0)              acc2.0<1>:f   r106.0<1;0>:f     r20.0<1;0>:f      r58.0<1>:f       {Compacted,$2.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r40.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r22.0<1;0>:f      r60.0<1>:f      
(W)     add (1|M0)               r37.3<2>:ud   r18.0<0;1,0>:ud   r37.3<0;1,0>:ud 
(W)     mov (1|M0)               r37.4<2>:d    r104.0<0;1,0>:d                 
(W)     add (1|M0)               r37.5<2>:ud   r6.0<0;1,0>:ud    r37.5<0;1,0>:ud 
(W)     mov (1|M0)               r1.0<2>:f     r17.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r1.1<2>:ud    r74.0<0;1,0>:ud   r1.1<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r42.0<1>:f       {$3.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r62.0<1>:f       {$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r44.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r64.0<1>:f      
        sync.nop                             null                             {Compacted,$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r46.0<1>:f       {$6.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r66.0<1>:f       {$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r48.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r68.0<1>:f      
        sync.nop                             null                             {Compacted,$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r50.0<1>:f       {$9.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r70.0<1>:f       {$11.dst}
        mad (16|M0)              r108.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r52.0<1>:f      
        mad (16|M0)              r106.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r72.0<1>:f      
(f0.1)  goto (16|M0)                         L1920                  L1920                
L1888:
(W)     mov (1|M0)               r37.7<1>:d    r110.0<0;1,0>:d                 
// Next 128 values; then the fma chains in order, eight steps per row.
(W)     jmpi                                 L640                                
L1920:
        join (16|M0)                         L2864                                
L1936:
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r37.6<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.1) goto (16|M0)                         L2360                  L2360                
// Remainder loop, 16 values per trip (k not a multiple of 128).
L1968:
(W)     mov (2|M0)               r2.0<1>:f     r1.0<1;1,0>:f                    {Compacted,I@7}
(W)     mov (2|M0)               r3.0<1>:ud    r37.2<1;1,0>:ud                 
(W)     mov (2|M0)               r4.0<1>:ud    r37.4<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,F@1}
// Block read of 16 dwords of x.
(W)     send.ugm (1|M0)          r6       r2      null:0  0x0            0x0220D580           {$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read of 16 dwords of each row.
(W)     send.ugm (1|M0)          r8       r3      null:0  0x0            0x0220D580           {A@2,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read of 16 dwords of each row.
(W)     send.ugm (1|M0)          r12      r4      null:0  0x0            0x0220D580           {A@1,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     addc (1|M0)              r111.0<1>:ud  r37.2<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     add (1|M0)               r37.6<1>:d    r37.6<0;1,0>:d    16:w              
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r112.0<1>:ud  r37.4<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r37.6<0;1,0>:ud   r1.6<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r113.0<1>:ud  r1.0<0;1,0>:ud    0x40:ud              {AccWrEn}
(W)     add (1|M0)               r110.1<1>:ud  r14.0<0;1,0>:ud   r37.3<0;1,0>:ud  {I@5}
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r110.2<1>:ud  r15.0<0;1,0>:ud   r37.5<0;1,0>:ud  {I@4}
(W)     add (1|M0)               r110.3<1>:ud  r16.0<0;1,0>:ud   r1.1<0;1,0>:ud   {I@2}
        sync.nop                             null                             {Compacted,$13.dst}
        mad (16|M0)              r108.0<1>:f   r108.0<1;0>:f     r6.0<1;0>:f       r8.0<1>:f        {Compacted,$12.dst}
        mad (16|M0)              r106.0<1>:f   r106.0<1;0>:f     r6.0<1;0>:f       r12.0<1>:f       {Compacted,$14.dst}
(~f0.0) goto (16|M0)                         L2360                  L2360                
L2256:
(W)     mov (1|M0)               r37.2<2>:d    r111.0<0;1,0>:d                 
(W)     mov (1|M0)               r37.3<2>:d    r110.1<0;1,0>:d                 
(W)     mov (1|M0)               r37.4<2>:d    r112.0<0;1,0>:d                 
(W)     mov (1|M0)               r37.5<2>:d    r110.2<0;1,0>:d                  {I@6}
(W)     mov (1|M0)               r1.0<2>:f     r113.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r1.1<2>:d     r110.3<0;1,0>:d                  {I@6}
// Next 16 values.
(W)     jmpi                                 L1968                                
L2360:
        join (16|M0)                         L2864                                
L2376:
(W)     mov (16|M0)              r2.0<1>:ud    0x0:ud                             
        mov (16|M0)              r2.0<1>:ud    r108.0<1;1,0>:ud                 {F@3}
(W)     add (8|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,I@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r105.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r7.1<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r114.0<1>:f   r7.0<0;1,0>:f     r7.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (16|M0)                         L2600                  L2600                
L2512:
(W)     shl (1|M0)               r2.0<1>:d     r37.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r4.0<1>:ud    r37.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r1.5<0>:ud       {I@1}
// Lane 0 stores a row's subgroup sum.
(W)     send.ugm (1|M0)          null     r8      r114:1  0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L2600:
        join (16|M0)                         L2864                                
L2616:
(W)     mov (16|M0)              r2.0<1>:ud    0x0:ud                             
        mov (16|M0)              r2.0<1>:ud    r106.0<1;1,0>:ud                
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r37.1<0;1,0>:ud   r1.7<0;1,0>:ud  
(W)     add (8|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r105.0<1;1,0>:w   0:w              
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r7.1<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r116.0<1>:f   r7.0<0;1,0>:f     r7.1<0;1,0>:f    {Compacted,F@1}
(~f1.0) goto (16|M0)                         L2864                  L2864                
L2768:
(W)     shl (1|M0)               r2.0<1>:d     r37.1<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r4.0<1>:ud    r37.1<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r1.5<0>:ud       {I@1}
// Lane 0 stores a row's subgroup sum.
(W)     send.ugm (1|M0)          null     r8      r116:1  0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L2864:
        join (16|M0)                         L2880                                
L2880:
(W)     mov (8|M0)               r127.0<1>:f   r36.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2904:
(W)     mov (16|M0)              null<1>:ud    0xAFAE8CD6:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDD22E645:ud                             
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
