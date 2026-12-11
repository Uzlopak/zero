// gdn_out_sigmoid(x, w, z, y, step, heads): Qwen4's delta-net output y = RMSNorm(x) * w * sigmoid(z) per head of
// 128 channels. Native SIMD8, 16 subgroups of 8 per group: subgroup s owns head 16 * group + s of token group.y
// whole, so there is no SLM and no barrier. Block reads give lane l channels l + 8p; the sum of squares reads
// each register's eight lanes by constant index and adds them in the SIMD16 version's tree order (an xor
// butterfly would let the compiler pick its own order). Grid ((heads + 15) / 16, tokens). Stateful 32-bit
// addressing (// ze-options: empty). Baseline ../gdn_out_sigmoid.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: the kernel arguments.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r123.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:ud    4:w                              
(W)     shl (1|M0)               r2.0<1>:d     r123.1<0;1,0>:d   4:w               {Compacted,I@4}
(W)     mov (1|M0)               r124.0<1>:d   r123.6<0;1,0>:d                 
// send: load step[1], the token count.
(W)     send.ugm (1|M0)          r5       r4      null:0  a0.0        0x22108500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r124.1<1>:d   r123.8<0;1,0>:ub  r2.0<0;1,0>:d    {I@2}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r124.1<0;1,0>:ud  r2.2<0;1,0>:ud   {I@1}
(W&f0.0) cmp (8|M0)   (lt)f0.0   null<1>:ud    r124.0<0;1,0>:ud  r5.0<0;1,0>:ud   {$1.dst}
// A token past step[1] or a head past `heads` leaves.
(~f0.0) goto (8|M0)                          L3856                  L3856                
L248:
(W)     mul (1|M0)               acc0.0<1>:ud  r124.0<0;1,0>:ud  r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r5.0<1>:ud    r124.0<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r33.0<1>:ud   8:w                              
(W)     add (1|M0)               r6.0<1>:d     r4.0<0;1,0>:d     r124.1<0;1,0>:d  {Compacted,I@2}
(W)     mov (2|M0)               r50.0<1>:ud   r1.2<1;1,0>:ud                  
(W)     shl (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     7:w               {Compacted,I@2}
(W)     addc (1|M0)              r52.0<1>:ud   r50.0<0;1,0>:ud   0x80:ud              {AccWrEn,I@2}
(W)     shl (1|M0)               r8.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r54.0<1>:ud   0x100:uw                             
(W)     add (1|M0)               r9.0<1>:d     r2.3<0;1,0>:d     r8.0<0;1,0>:d    {Compacted,I@2}
(W)     add3 (1|M0)              r19.0<1>:d    r2.3<0;0>:d       r8.0<0;0>:d       256:w              
// send: block-read 128 bytes of x, z or w (uniform; lane l gets dwords l, l + 8, ..., one register each).
(W)     send.ugm (1|M0)          r10      r9      null:0  a0.0        0x2240E500           {ExBSO,A@2,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r18.0<1>:ud   r9.0<0;1,0>:ud    0x80:uw             
// send: block-read 128 bytes of x, z or w (uniform; lane l gets dwords l, l + 8, ..., one register each).
(W)     send.ugm (1|M0)          r20      r19     null:0  a0.0        0x2240E500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
// send: block-read 128 bytes of x, z or w (uniform; lane l gets dwords l, l + 8, ..., one register each).
(W)     send.ugm (1|M0)          r14      r18     null:0  a0.0        0x2240E500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r28.0<1>:ud   r19.0<0;1,0>:ud   0x80:uw             
(W)     add (1|M0)               r29.0<1>:d    r2.4<0;1,0>:d     r8.0<0;1,0>:d    {Compacted}
// send: block-read 128 bytes of x, z or w (uniform; lane l gets dwords l, l + 8, ..., one register each).
(W)     send.ugm (1|M0)          r24      r28     null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add3 (1|M0)              r30.0<1>:d    r2.4<0;0>:d       r8.0<0;0>:d       256:w              
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r31.0<1>:ud   r29.0<0;1,0>:ud   0x80:uw              {I@3}
(W)     add (1|M0)               r32.0<1>:ud   r30.0<0;1,0>:ud   0x80:uw              {I@3}
(W)     add (1|M0)               r53.0<1>:ud   acc0.0<0;1,0>:ud  r50.1<0;1,0>:ud 
// send: block-read 128 bytes of x, z or w (uniform; lane l gets dwords l, l + 8, ..., one register each).
(W)     send.ugm (1|M0)          r34      r29     null:0  a0.0        0x2240E500           {ExBSO,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
// send: block-read 128 bytes of x, z or w (uniform; lane l gets dwords l, l + 8, ..., one register each).
(W)     send.ugm (1|M0)          r38      r31     null:0  a0.0        0x2240E500           {ExBSO,A@3,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
// send: block-read 128 bytes of x, z or w (uniform; lane l gets dwords l, l + 8, ..., one register each).
(W)     send.ugm (1|M0)          r42      r30     null:0  a0.0        0x2240E500           {ExBSO,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
// send: block-read 128 bytes of x, z or w (uniform; lane l gets dwords l, l + 8, ..., one register each).
(W)     send.ugm (1|M0)          r46      r32     null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r55.0<1>:ud   r52.0<0;1,0>:ud                 
(W)     add (1|M0)               r56.0<1>:ud   r54.0<0;1,0>:ud   0x80:uw             
(W)     mov (1|M0)               r55.1<1>:ud   r53.0<0;1,0>:ud                  {I@4}
// send: load step[2], epsilon.
(W)     send.ugm (1|M0)          r51      r33     null:0  a0.0        0x22108500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
// send: block-read 128 bytes of x, z or w (uniform; lane l gets dwords l, l + 8, ..., one register each).
(W)     send.ugm (1|M0)          r57      r50     null:0  0x0            0x0240E580           {$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
// send: block-read 128 bytes of x, z or w (uniform; lane l gets dwords l, l + 8, ..., one register each).
(W)     send.ugm (1|M0)          r61      r55     null:0  0x0            0x0240E580           {A@2,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
// send: block-read 128 bytes of x, z or w (uniform; lane l gets dwords l, l + 8, ..., one register each).
(W)     send.ugm (1|M0)          r65      r54     null:0  a0.0        0x2240E500           {ExBSO,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
// send: block-read 128 bytes of x, z or w (uniform; lane l gets dwords l, l + 8, ..., one register each).
(W)     send.ugm (1|M0)          r69      r56     null:0  a0.0        0x2240E500           {ExBSO,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
// Squares of x, then per register the tree over its eight lanes as scalar adds, the two halves of each group
// of 16 channels, and the eight group sums in order.
        mul (8|M0)               r73.0<1>:f    r10.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r74.0<1>:f    r11.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r75.0<1>:f    r12.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r76.0<1>:f    r13.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r77.0<1>:f    r73.0<0;1,0>:f    r73.1<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r78.0<1>:f    r73.2<0;1,0>:f    r73.3<0;1,0>:f  
(W)     add (1|M0)               r79.0<1>:f    r73.4<0;1,0>:f    r73.5<0;1,0>:f  
(W)     add (1|M0)               r80.0<1>:f    r73.6<0;1,0>:f    r73.7<0;1,0>:f  
(W)     add (1|M0)               r81.0<1>:f    r74.0<0;1,0>:f    r74.1<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r82.0<1>:f    r74.2<0;1,0>:f    r74.3<0;1,0>:f  
(W)     add (1|M0)               r83.0<1>:f    r74.4<0;1,0>:f    r74.5<0;1,0>:f  
(W)     add (1|M0)               r84.0<1>:f    r74.6<0;1,0>:f    r74.7<0;1,0>:f  
        mul (8|M0)               r85.0<1>:f    r14.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r86.0<1>:f    r15.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r91.0<1>:f    r75.0<0;1,0>:f    r75.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r92.0<1>:f    r75.2<0;1,0>:f    r75.3<0;1,0>:f  
(W)     add (1|M0)               r93.0<1>:f    r75.4<0;1,0>:f    r75.5<0;1,0>:f  
(W)     add (1|M0)               r94.0<1>:f    r75.6<0;1,0>:f    r75.7<0;1,0>:f  
(W)     add (1|M0)               r95.0<1>:f    r76.0<0;1,0>:f    r76.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r96.0<1>:f    r76.2<0;1,0>:f    r76.3<0;1,0>:f  
(W)     add (1|M0)               r97.0<1>:f    r76.4<0;1,0>:f    r76.5<0;1,0>:f  
(W)     add (1|M0)               r98.0<1>:f    r76.6<0;1,0>:f    r76.7<0;1,0>:f  
(W)     add (1|M0)               r87.0<1>:f    r77.0<0;1,0>:f    r78.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r88.0<1>:f    r79.0<0;1,0>:f    r80.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r89.0<1>:f    r81.0<0;1,0>:f    r82.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r90.0<1>:f    r83.0<0;1,0>:f    r84.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r99.0<1>:f    r16.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r100.0<1>:f   r17.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r107.0<1>:f   r85.0<0;1,0>:f    r85.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r108.0<1>:f   r85.2<0;1,0>:f    r85.3<0;1,0>:f  
(W)     add (1|M0)               r109.0<1>:f   r85.4<0;1,0>:f    r85.5<0;1,0>:f  
(W)     add (1|M0)               r110.0<1>:f   r85.6<0;1,0>:f    r85.7<0;1,0>:f  
(W)     add (1|M0)               r111.0<1>:f   r86.0<0;1,0>:f    r86.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r112.0<1>:f   r86.2<0;1,0>:f    r86.3<0;1,0>:f  
(W)     add (1|M0)               r113.0<1>:f   r86.4<0;1,0>:f    r86.5<0;1,0>:f  
(W)     add (1|M0)               r114.0<1>:f   r86.6<0;1,0>:f    r86.7<0;1,0>:f  
(W)     add (1|M0)               r103.0<1>:f   r91.0<0;1,0>:f    r92.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r104.0<1>:f   r93.0<0;1,0>:f    r94.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r105.0<1>:f   r95.0<0;1,0>:f    r96.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r106.0<1>:f   r97.0<0;1,0>:f    r98.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r101.0<1>:f   r87.0<0;1,0>:f    r88.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r102.0<1>:f   r89.0<0;1,0>:f    r90.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r115.0<1>:f   r20.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r116.0<1>:f   r21.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r3.0<1>:f     r99.0<0;1,0>:f    r99.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r6.0<1>:f     r99.2<0;1,0>:f    r99.3<0;1,0>:f  
(W)     add (1|M0)               r7.0<1>:f     r99.4<0;1,0>:f    r99.5<0;1,0>:f  
(W)     add (1|M0)               r8.1<1>:f     r99.6<0;1,0>:f    r99.7<0;1,0>:f  
(W)     add (1|M0)               r9.0<1>:f     r100.0<0;1,0>:f   r100.1<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r18.0<1>:f    r100.2<0;1,0>:f   r100.3<0;1,0>:f 
(W)     add (1|M0)               r19.0<1>:f    r100.4<0;1,0>:f   r100.5<0;1,0>:f 
(W)     add (1|M0)               r28.0<1>:f    r100.6<0;1,0>:f   r100.7<0;1,0>:f  {$5.src}
(W)     add (1|M0)               r120.0<1>:f   r107.0<0;1,0>:f   r108.0<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r121.0<1>:f   r109.0<0;1,0>:f   r110.0<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r122.0<1>:f   r111.0<0;1,0>:f   r112.0<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r2.0<1>:f     r113.0<0;1,0>:f   r114.0<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r118.0<1>:f   r103.0<0;1,0>:f   r104.0<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r119.0<1>:f   r105.0<0;1,0>:f   r106.0<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r117.0<1>:f   r101.0<0;1,0>:f   r102.0<0;1,0>:f  {Compacted}
        mul (8|M0)               r29.0<1>:f    r22.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$6.src}
        mul (8|M0)               r30.0<1>:f    r23.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,$8.src}
(W)     add (1|M0)               r55.0<1>:f    r115.0<0;1,0>:f   r115.1<0;1,0>:f  {Compacted,$12.src}
(W)     add (1|M0)               r56.0<1>:f    r115.2<0;1,0>:f   r115.3<0;1,0>:f  {$14.src}
(W)     add (1|M0)               r73.0<1>:f    r115.4<0;1,0>:f   r115.5<0;1,0>:f 
(W)     add (1|M0)               r74.0<1>:f    r115.6<0;1,0>:f   r115.7<0;1,0>:f 
(W)     add (1|M0)               r75.0<1>:f    r116.0<0;1,0>:f   r116.1<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r76.0<1>:f    r116.2<0;1,0>:f   r116.3<0;1,0>:f 
(W)     add (1|M0)               r77.0<1>:f    r116.4<0;1,0>:f   r116.5<0;1,0>:f 
(W)     add (1|M0)               r78.0<1>:f    r116.6<0;1,0>:f   r116.7<0;1,0>:f 
(W)     add (1|M0)               r51.1<1>:f    r3.0<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,$10.dst}
(W)     add (1|M0)               r52.0<1>:f    r7.0<0;1,0>:f     r8.1<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r53.0<1>:f    r9.0<0;1,0>:f     r18.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r54.0<1>:f    r19.0<0;1,0>:f    r28.0<0;1,0>:f   {Compacted,$13.src}
(W)     add (1|M0)               r33.0<1>:f    r120.0<0;1,0>:f   r121.0<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r50.0<1>:f    r122.0<0;1,0>:f   r2.0<0;1,0>:f    {Compacted,$11.src}
(W)     add (1|M0)               r32.0<1>:f    r118.0<0;1,0>:f   r119.0<0;1,0>:f  {Compacted,$9.src}
(W)     add (1|M0)               r31.0<1>:f    r117.0<0;1,0>:f   0.0:f               {Compacted,$7.src}
        mul (8|M0)               r79.0<1>:f    r24.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r80.0<1>:f    r25.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r89.0<1>:f    r29.0<0;1,0>:f    r29.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r90.0<1>:f    r29.2<0;1,0>:f    r29.3<0;1,0>:f  
(W)     add (1|M0)               r91.0<1>:f    r29.4<0;1,0>:f    r29.5<0;1,0>:f  
(W)     add (1|M0)               r92.0<1>:f    r29.6<0;1,0>:f    r29.7<0;1,0>:f  
(W)     add (1|M0)               r93.0<1>:f    r30.0<0;1,0>:f    r30.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r94.0<1>:f    r30.2<0;1,0>:f    r30.3<0;1,0>:f  
(W)     add (1|M0)               r95.0<1>:f    r30.4<0;1,0>:f    r30.5<0;1,0>:f  
(W)     add (1|M0)               r96.0<1>:f    r30.6<0;1,0>:f    r30.7<0;1,0>:f  
(W)     add (1|M0)               r85.0<1>:f    r55.0<0;1,0>:f    r56.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r86.0<1>:f    r73.0<0;1,0>:f    r74.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r87.0<1>:f    r75.0<0;1,0>:f    r76.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r88.0<1>:f    r77.0<0;1,0>:f    r78.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r83.0<1>:f    r51.1<0;1,0>:f    r52.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r84.0<1>:f    r53.0<0;1,0>:f    r54.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r82.0<1>:f    r33.0<0;1,0>:f    r50.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r81.0<1>:f    r31.0<0;1,0>:f    r32.0<0;1,0>:f   {Compacted}
        mul (8|M0)               r97.0<1>:f    r26.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r98.0<1>:f    r27.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r107.0<1>:f   r79.0<0;1,0>:f    r79.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r108.0<1>:f   r79.2<0;1,0>:f    r79.3<0;1,0>:f  
(W)     add (1|M0)               r109.0<1>:f   r79.4<0;1,0>:f    r79.5<0;1,0>:f  
(W)     add (1|M0)               r110.0<1>:f   r79.6<0;1,0>:f    r79.7<0;1,0>:f  
(W)     add (1|M0)               r111.0<1>:f   r80.0<0;1,0>:f    r80.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r112.0<1>:f   r80.2<0;1,0>:f    r80.3<0;1,0>:f  
(W)     add (1|M0)               r113.0<1>:f   r80.4<0;1,0>:f    r80.5<0;1,0>:f  
(W)     add (1|M0)               r114.0<1>:f   r80.6<0;1,0>:f    r80.7<0;1,0>:f  
(W)     add (1|M0)               r103.0<1>:f   r89.0<0;1,0>:f    r90.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r104.0<1>:f   r91.0<0;1,0>:f    r92.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r105.0<1>:f   r93.0<0;1,0>:f    r94.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r106.0<1>:f   r95.0<0;1,0>:f    r96.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r101.0<1>:f   r85.0<0;1,0>:f    r86.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r102.0<1>:f   r87.0<0;1,0>:f    r88.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r100.0<1>:f   r83.0<0;1,0>:f    r84.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r99.0<1>:f    r81.0<0;1,0>:f    r82.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r2.0<1>:f     r97.0<0;1,0>:f    r97.1<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r3.0<1>:f     r97.2<0;1,0>:f    r97.3<0;1,0>:f  
(W)     add (1|M0)               r6.0<1>:f     r97.4<0;1,0>:f    r97.5<0;1,0>:f  
(W)     add (1|M0)               r7.0<1>:f     r97.6<0;1,0>:f    r97.7<0;1,0>:f  
(W)     add (1|M0)               r8.1<1>:f     r98.0<0;1,0>:f    r98.1<0;1,0>:f  
(W)     add (1|M0)               r9.0<1>:f     r98.2<0;1,0>:f    r98.3<0;1,0>:f  
(W)     add (1|M0)               r18.0<1>:f    r98.4<0;1,0>:f    r98.5<0;1,0>:f  
(W)     add (1|M0)               r19.0<1>:f    r98.6<0;1,0>:f    r98.7<0;1,0>:f  
(W)     add (1|M0)               r119.0<1>:f   r107.0<0;1,0>:f   r108.0<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r120.0<1>:f   r109.0<0;1,0>:f   r110.0<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r121.0<1>:f   r111.0<0;1,0>:f   r112.0<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r122.0<1>:f   r113.0<0;1,0>:f   r114.0<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r117.0<1>:f   r103.0<0;1,0>:f   r104.0<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r118.0<1>:f   r105.0<0;1,0>:f   r106.0<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r116.0<1>:f   r101.0<0;1,0>:f   r102.0<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r115.0<1>:f   r99.0<0;1,0>:f    r100.0<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r32.0<1>:f    r2.0<0;1,0>:f     r3.0<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r33.0<1>:f    r6.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r50.0<1>:f    r8.1<0;1,0>:f     r9.0<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r51.1<1>:f    r18.0<0;1,0>:f    r19.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r30.0<1>:f    r119.0<0;1,0>:f   r120.0<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r31.0<1>:f    r121.0<0;1,0>:f   r122.0<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r29.0<1>:f    r117.0<0;1,0>:f   r118.0<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r28.0<1>:f    r115.0<0;1,0>:f   r116.0<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r54.0<1>:f    r32.0<0;1,0>:f    r33.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r55.0<1>:f    r50.0<0;1,0>:f    r51.1<0;1,0>:f   {Compacted,F@6}
(W)     add (1|M0)               r53.0<1>:f    r30.0<0;1,0>:f    r31.0<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r52.0<1>:f    r28.0<0;1,0>:f    r29.0<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r73.0<1>:f    r54.0<0;1,0>:f    r55.0<0;1,0>:f   {Compacted,F@3}
(W)     add (1|M0)               r56.0<1>:f    r52.0<0;1,0>:f    r53.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (1|M0)               r76.0<1>:ud   0x3C000000:ud                             
        mul (8|M0)               r77.0<1>:f    r34.0<1;1,0>:f    -1.442695e+00:f               {$6.dst}
        mul (8|M0)               r78.0<1>:f    r35.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r79.0<1>:f    r36.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r80.0<1>:f    r37.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r89.0<1>:f    r46.0<1;1,0>:f    -1.442695e+00:f               {$9.dst}
        mul (8|M0)               r90.0<1>:f    r47.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r91.0<1>:f    r48.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r92.0<1>:f    r49.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r85.0<1>:f    r42.0<1;1,0>:f    -1.442695e+00:f               {$8.dst}
        mul (8|M0)               r86.0<1>:f    r43.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r87.0<1>:f    r44.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r88.0<1>:f    r45.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r83.0<1>:f    r40.0<1;1,0>:f    -1.442695e+00:f               {$7.dst}
        mul (8|M0)               r84.0<1>:f    r41.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r81.0<1>:f    r38.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r82.0<1>:f    r39.0<1;1,0>:f    -1.442695e+00:f              
(W)     add (1|M0)               r74.0<1>:f    r56.0<0;1,0>:f    r73.0<0;1,0>:f   {Compacted}
// sigmoid(z) = rcp(1 + exp2(-z * log2 e)), per register.
        math.exp (8|M0)          r94.0<1>:f    r77.0<1;1,0>:f                   {$15}
        math.exp (8|M0)          r95.0<1>:f    r78.0<1;1,0>:f                   {$0}
        math.exp (8|M0)          r96.0<1>:f    r79.0<1;1,0>:f                   {$1}
        math.exp (8|M0)          r97.0<1>:f    r80.0<1;1,0>:f                   {$2}
        math.exp (8|M0)          r106.0<1>:f   r89.0<1;1,0>:f                   {$3}
        math.exp (8|M0)          r107.0<1>:f   r90.0<1;1,0>:f                   {$4}
        math.exp (8|M0)          r108.0<1>:f   r91.0<1;1,0>:f                   {@7,$5}
        math.exp (8|M0)          r109.0<1>:f   r92.0<1;1,0>:f                   {@7,$6}
        math.exp (8|M0)          r102.0<1>:f   r85.0<1;1,0>:f                   {@7,$7}
        math.exp (8|M0)          r103.0<1>:f   r86.0<1;1,0>:f                   {@7,$8}
        math.exp (8|M0)          r104.0<1>:f   r87.0<1;1,0>:f                   {@7,$9}
        math.exp (8|M0)          r105.0<1>:f   r88.0<1;1,0>:f                   {@6,$10}
        math.exp (8|M0)          r100.0<1>:f   r83.0<1;1,0>:f                   {@5,$11}
        math.exp (8|M0)          r101.0<1>:f   r84.0<1;1,0>:f                   {@4,$12}
(W)     mad (1|M0)               r93.0<1>:f    r51.0<0;0>:f      r76.0<0;0>:f      r74.0<0>:f       {Compacted,A@1}
        math.exp (8|M0)          r98.0<1>:f    r81.0<1;1,0>:f                   {$13}
        add (8|M0)               r94.0<1>:f    r94.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        math.exp (8|M0)          r99.0<1>:f    r82.0<1;1,0>:f                   {$15}
        add (8|M0)               r95.0<1>:f    r95.0<1;1,0>:f    1.0:f               {Compacted,$0.dst}
// scale = rsqrt(total / 128 + epsilon), once per head.
(W)     math.rsqt (1|M0)         r110.0<1>:f   r93.0<0;1,0>:f                   {@3,$0}
        add (8|M0)               r96.0<1>:f    r96.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        add (8|M0)               r97.0<1>:f    r97.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        add (8|M0)               r106.0<1>:f   r106.0<1;1,0>:f   1.0:f               {Compacted,$3.dst}
        add (8|M0)               r107.0<1>:f   r107.0<1;1,0>:f   1.0:f               {Compacted,$4.dst}
        add (8|M0)               r108.0<1>:f   r108.0<1;1,0>:f   1.0:f               {Compacted,$5.dst}
        add (8|M0)               r109.0<1>:f   r109.0<1;1,0>:f   1.0:f               {Compacted,$6.dst}
        add (8|M0)               r102.0<1>:f   r102.0<1;1,0>:f   1.0:f               {Compacted,$7.dst}
        add (8|M0)               r103.0<1>:f   r103.0<1;1,0>:f   1.0:f               {Compacted,$8.dst}
        add (8|M0)               r104.0<1>:f   r104.0<1;1,0>:f   1.0:f               {Compacted,$9.dst}
        add (8|M0)               r105.0<1>:f   r105.0<1;1,0>:f   1.0:f               {Compacted,$10.dst}
        add (8|M0)               r100.0<1>:f   r100.0<1;1,0>:f   1.0:f               {Compacted,$11.dst}
        add (8|M0)               r101.0<1>:f   r101.0<1;1,0>:f   1.0:f               {Compacted,$12.dst}
        add (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        add (8|M0)               r99.0<1>:f    r99.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r110.0<0;1,0>:f  {Compacted,$0.dst}
        mul (8|M0)               acc1.0<1>:f   r11.0<1;1,0>:f    r110.0<0;1,0>:f  {Compacted}
        mul (8|M0)               r113.0<1>:f   r12.0<1;1,0>:f    r110.0<0;1,0>:f  {Compacted}
        mul (8|M0)               r114.0<1>:f   r13.0<1;1,0>:f    r110.0<0;1,0>:f  {Compacted}
        mul (8|M0)               r115.0<1>:f   r14.0<1;1,0>:f    r110.0<0;1,0>:f  {Compacted}
        mul (8|M0)               r116.0<1>:f   r15.0<1;1,0>:f    r110.0<0;1,0>:f  {Compacted}
        mul (8|M0)               r117.0<1>:f   r16.0<1;1,0>:f    r110.0<0;1,0>:f  {Compacted}
        mul (8|M0)               r118.0<1>:f   r17.0<1;1,0>:f    r110.0<0;1,0>:f  {Compacted}
        mul (8|M0)               r119.0<1>:f   r20.0<1;1,0>:f    r110.0<0;1,0>:f  {Compacted}
        mul (8|M0)               r120.0<1>:f   r21.0<1;1,0>:f    r110.0<0;1,0>:f  {Compacted}
        mul (8|M0)               r121.0<1>:f   r22.0<1;1,0>:f    r110.0<0;1,0>:f  {Compacted}
        mul (8|M0)               r122.0<1>:f   r23.0<1;1,0>:f    r110.0<0;1,0>:f  {Compacted}
        mul (8|M0)               r6.0<1>:f     r24.0<1;1,0>:f    r110.0<0;1,0>:f  {Compacted}
        mul (8|M0)               r7.0<1>:f     r25.0<1;1,0>:f    r110.0<0;1,0>:f  {Compacted}
        mul (8|M0)               r9.0<1>:f     r26.0<1;1,0>:f    r110.0<0;1,0>:f  {Compacted}
        math.inv (8|M0)          r19.0<1>:f    r102.0<1;1,0>:f                  {$1}
        mul (8|M0)               r10.0<1>:f    r27.0<1;1,0>:f    r110.0<0;1,0>:f  {Compacted}
        math.inv (8|M0)          r18.0<1>:f    r101.0<1;1,0>:f                  {$2}
        math.inv (8|M0)          r11.0<1>:f    r94.0<1;1,0>:f                   {$3}
        math.inv (8|M0)          r12.0<1>:f    r95.0<1;1,0>:f                   {$4}
        math.inv (8|M0)          r13.0<1>:f    r96.0<1;1,0>:f                   {$5}
        math.inv (8|M0)          r14.0<1>:f    r97.0<1;1,0>:f                   {$6}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (8|M0)          r15.0<1>:f    r98.0<1;1,0>:f                   {$7}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (8|M0)          r16.0<1>:f    r99.0<1;1,0>:f                   {$8}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (8|M0)          r17.0<1>:f    r100.0<1;1,0>:f                  {$9}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (8|M0)          r20.0<1>:f    r103.0<1;1,0>:f                  {$10}
        sync.nop                             null                             {Compacted,F@7}
        math.inv (8|M0)          r21.0<1>:f    r104.0<1;1,0>:f                  {$15}
        sync.nop                             null                             {Compacted,F@6}
        math.inv (8|M0)          r22.0<1>:f    r105.0<1;1,0>:f                  {$0}
        sync.nop                             null                             {Compacted,F@5}
        math.inv (8|M0)          r23.0<1>:f    r106.0<1;1,0>:f                  {$14}
        sync.nop                             null                             {Compacted,F@4}
        math.inv (8|M0)          r24.0<1>:f    r107.0<1;1,0>:f                  {$11}
        mul (8|M0)               r111.0<1>:f   acc0.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,F@4}
        math.inv (8|M0)          r25.0<1>:f    r108.0<1;1,0>:f                  {$12}
        mul (8|M0)               r112.0<1>:f   acc1.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,F@4}
        math.inv (8|M0)          r26.0<1>:f    r109.0<1;1,0>:f                  {$13}
        mul (8|M0)               acc3.0<1>:f   r113.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r114.0<1;1,0>:f   r60.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r115.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r116.0<1;1,0>:f   r62.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   r63.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r118.0<1>:f   r118.0<1;1,0>:f   r64.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r119.0<1>:f   r119.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r120.0<1>:f   r120.0<1;1,0>:f   r66.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r121.0<1>:f   r121.0<1;1,0>:f   r67.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r122.0<1>:f   r122.0<1;1,0>:f   r68.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     r69.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r70.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r71.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted}
(W)     add3 (1|M0)              r36.0<1>:d    r2.5<0;0>:d       r8.0<0;0>:d       256:w              
(W)     add (1|M0)               r27.0<1>:d    r2.5<0;1,0>:d     r8.0<0;1,0>:d    {Compacted}
        mul (8|M0)               r28.0<1>:f    r111.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r29.0<1>:f    r112.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r30.0<1>:f    acc3.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r31.0<1>:f    acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r32.0<1>:f    acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r33.0<1>:f    acc1.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r34.0<1>:f    r117.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r35.0<1>:f    r118.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r37.0<1>:f    r119.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r38.0<1>:f    r120.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r39.0<1>:f    r121.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r40.0<1>:f    r122.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r41.0<1>:f    r6.0<1;1,0>:f     r23.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r42.0<1>:f    r7.0<1;1,0>:f     r24.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r43.0<1>:f    r9.0<1;1,0>:f     r25.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r44.0<1>:f    r10.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted,$13.dst}
// send: block-write one half (64 channels) of y = x * scale * w * gate.
(W)     send.ugm (1|M0)          null     r27     r28:8   a0.0        0x2200E704           {ExBSO,A@1,$3} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
// send: block-write the other half of y.
(W)     send.ugm (1|M0)          null     r36     r37:8   a0.0        0x2200E704           {ExBSO,A@1,$4} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
(W)     mov (1|M0)               r45.0<1>:d    r5.0<0;1,0>:d                   
L3856:
        join (8|M0)                          L3872                                
L3872:
(W)     mov (8|M0)               r127.0<1>:f   r123.0<1;1,0>:f                  {Compacted}
// send: end of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3896:
(W)     mov (16|M0)              null<1>:ud    0xF5EE5470:ud                             
(W)     mov (16|M0)              null<1>:ud    0x66286782:ud                             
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
