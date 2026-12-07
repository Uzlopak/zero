// dense_q5k(x, weights, y, k, n): y[row] = dot(Q5_K row, x). SIMD16; one row per thread, one 256-weight
// block per step. Baseline dense_q5k.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r100.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r100.1<0;1,0>:d   3:w               {Compacted,A@1}
(W)     add (1|M0)               r111.3<1>:d   r100.8<0;1,0>:ub  r2.0<0;1,0>:d    {I@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r111.3<0;1,0>:ud  r1.7<0;1,0>:ud   {I@1}
(~f0.1) goto (16|M0)                         L4784                  L4784                
L152:
(W)     shr (1|M0)               r111.2<1>:ud  r1.6<0;1,0>:ud    8:w              
(W)     mov (8|M0)               r110.0<1>:w   0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r111.3<0;1,0>:ud  r111.4<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r111.3<0;1,0>:ud  r111.2<0;1,0>:ud {AccWrEn}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r111.2<0;1,0>:d   0:w               {Compacted}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r6.0<1>:d     r3.0<0;1,0>:d     0xB0:uw              {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xB0:uw              {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    0xB0:ud              {AccWrEn}
(W)     add (8|M0)               r110.8<1>:w   r110.0<1;1,0>:w   8:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@3}
(W)     addc (1|M0)              r101.0<1>:ud  r4.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r101.5<1>:ud  r8.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@1}
(~f0.0) goto (16|M0)                         L400                  L400                
L368:
        mov (16|M0)              r82.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L400                  L4528                
L400:
        join (16|M0)                         L4528                                
L416:
        shl (16|M0)              r2.0<1>:d     r110.0<1;1,0>:uw  4:w              
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     112:w               {Compacted,I@1}
        addc (8|M0)              r90.0<1>:ud   r1.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r4.0<1>:ud    r110.0<1;1,0>:uw  2:w              
        add (8|M0)               r88.0<1>:ud   acc0.0<1;1,0>:ud  r1.1<0;1,0>:ud  
        addc (8|M8)              r91.0<1>:ud   r1.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
        add (16|M0)              r2.0<1>:d     r110.0<1;1,0>:uw  16:w              
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    2:w               {I@1}
        and (16|M0)              r70.0<1>:d    r4.0<1;1,0>:d     6:w               {Compacted}
        or (16|M0)               r68.0<1>:d    r4.0<1;1,0>:d     1:w               {Compacted}
        or (16|M0)               r66.0<1>:d    r2.0<1;1,0>:d     1:w               {Compacted,I@3}
        and (16|M0)              r72.0<1>:d    r2.0<1;1,0>:d     14:w               {Compacted}
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     3:w               {Compacted}
        shl (16|M0)              r86.0<1>:d    r70.0<1;1,0>:d    3:w               {Compacted,I@5}
        shl (16|M0)              r84.0<1>:d    r68.0<1;1,0>:d    3:w               {Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r66.0<1;1,0>:d    3:w               {Compacted,I@5}
        and (16|M0)              r112.0<1>:d   r110.0<1;1,0>:uw  7:w              
        cmp (16|M0)   (lt)f0.0   null<1>:w     r110.0<1;1,0>:uw  0x10:uw             
        mov (16|M0)              r82.0<1>:f    0.0:f                               {Compacted}
        shl (16|M0)              r98.0<1>:d    r70.0<1;1,0>:d    7:w               {Compacted}
        shl (16|M0)              r96.0<1>:d    r68.0<1;1,0>:d    7:w               {Compacted}
        shl (16|M0)              r92.0<1>:d    r66.0<1;1,0>:d    7:w               {Compacted}
        shl (16|M0)              r94.0<1>:d    r72.0<1;1,0>:d    7:w               {Compacted,I@7}
        and (16|M0)              r76.0<1>:d    r6.0<1;1,0>:d     16:w               {Compacted,I@7}
        and (16|M0)              r80.0<1>:d    r86.0<1;1,0>:d    16:w               {Compacted,I@7}
        and (16|M0)              r78.0<1>:d    r84.0<1;1,0>:d    24:w               {Compacted,I@7}
        and (16|M0)              r74.0<1>:d    r8.0<1;1,0>:d     24:w               {Compacted,I@7}
(W)     mov (1|M0)               r111.1<1>:d   16:w                              
(W)     mov (1|M0)               r101.3<1>:d   15:w                              
(W)     mov (1|M0)               r111.0<1>:d   0:w                              
(W)     mov (1|M0)               r101.4<1>:d   r101.0<0;1,0>:d                 
        add (8|M8)               r89.0<1>:ud   acc0.0<1;1,0>:ud  r1.1<0;1,0>:ud  
// Loop over the k / 256 blocks.
L776:
(W)     addc (1|M0)              r3.0<1>:ud    r101.4<0;1,0>:ud  0x4:ud              {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<2>:d     r101.4<0;1,0>:d                 
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r101.4<0;1,0>:ud  0x30:ud              {AccWrEn}
(W)     mov (1|M0)               r2.1<2>:d     r101.5<0;1,0>:d                 
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r101.4<0;1,0>:ud  0x10:ud              {AccWrEn}
(W)     mov (1|M0)               r3.2<2>:d     r6.0<0;1,0>:d                    {I@4}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r3.4<2>:d     r8.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r3.5<2>:ud    r9.0<0;1,0>:ud    r101.5<0;1,0>:ud {I@2}
(W)     add (1|M0)               r3.3<2>:ud    r7.0<0;1,0>:ud    r101.5<0;1,0>:ud
(W)     mov (2|M0)               r12.0<1>:ud   r3.4<1;1,0>:ud                   {I@2}
// Load the block's f16 d and dmin.
(W)     send.ugm (1|M0)          r4       r2      null:0  0x0            0x04100580           {A@2,$0} // wr:2+0, rd:1; load.ugm.d32.a64
// Block read: the 32 bytes of fifth bits (lanes 0-7) and 32 bytes past them, shuffled to lanes by lane & 7.
(W)     send.ugm (1|M0)          r114     r12     null:0  0x0            0x0220D580           {A@1,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r11.0<1>:ud   r3.2<1;1,0>:ud                  
(W)     add (1|M0)               r2.1<2>:ud    r5.0<0;1,0>:ud    r101.5<0;1,0>:ud {$0.src}
(W)     mov (1|M0)               r2.0<2>:f     r3.0<0;1,0>:f                    {Compacted}
// Block read: the block's 32 nibble words (two per lane).
(W)     send.ugm (1|M0)          r46      r11     null:0  0x0            0x0240E580           {A@2,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
// Load the block's 12 bytes of 6-bit scales and mins.
(W)     send.ugm (1|M0)          r101     r2      null:0  0x0            0x0210A580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x3t.a64
        shl (16|M0)              r10.0<1>:uw   r112.0<2;1,0>:uw  0x2:uw              {Compacted}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        add (16|M0)              a0.0<1>:uw    r10.0<1;1,0>:uw   0xE40:uw              {A@1}
(W)     shl (1|M0)               r6.0<1>:d     r111.0<0;1,0>:d   8:w               {Compacted}
(W)     shl (1|M0)               r6.1<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r5.0<1>:ud    r6.0<0;1,0>:ud    30:w              
        addc (8|M0)              r52.0<1>:ud   r90.0<1;1,0>:ud   r6.1<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r50.0<1>:ud   acc0.0<1;0>:ud    r88.0<1;0>:ud     r5.0<0>:ud       {I@2}
        addc (8|M8)              r53.0<1>:ud   r91.0<1;1,0>:ud   r6.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r51.0<1>:ud   acc0.0<1;0>:ud    r89.0<1;0>:ud     r5.0<0>:ud      
(W)     mov (1|M0)               r111.8<1>:hf  r4.0<0;1,0>:hf                   {$0.dst}
        mov (16|M0)              r54.0<1>:d    r[a0.0]<1,0>:d                   {$1.dst}
(W)     mov (1|M0)               r111.9<1>:hf  r4.1<0;1,0>:hf                  
        shr (16|M0)              r14.0<1>:ud   r46.0<1;1,0>:ud   8:w               {$2.dst}
        shr (16|M0)              r12.0<1>:ud   r46.0<1;1,0>:ud   16:w              
        shr (16|M0)              r10.0<1>:ud   r46.0<1;1,0>:ud   24:w              
        shr (16|M0)              r104.0<1>:ud  r46.0<1;1,0>:ud   4:w              
        shr (16|M0)              r102.0<1>:ud  r46.0<1;1,0>:ud   12:w              
        shr (16|M0)              r44.0<1>:ud   r46.0<1;1,0>:ud   20:w              
        shr (16|M0)              r42.0<1>:ud   r46.0<1;1,0>:ud   28:w              
        shr (16|M0)              r60.0<1>:ud   r54.0<1;1,0>:ud   8:w               {I@7}
        shr (16|M0)              r58.0<1>:ud   r54.0<1;1,0>:ud   16:w              
        shr (16|M0)              r56.0<1>:ud   r54.0<1;1,0>:ud   24:w              
(f0.0)  goto (16|M0)                         L1584                  L1584                
L1416:
        sync.nop                             null                             {Compacted,$3.dst}
        shr (16|M0)              r4.0<1>:ud    r101.0<0;1,0>:ud  r80.0<1;1,0>:d   {A@1}
        shr (16|M0)              r8.0<1>:ud    r101.1<0;1,0>:ud  r80.0<1;1,0>:d  
        shr (16|M0)              r2.0<1>:ud    r101.2<0;1,0>:ud  r80.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    2:w               {I@3}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    2:w               {I@3}
        shr (16|M0)              r6.0<1>:ud    r2.0<1;1,0>:ud    4:w               {I@3}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r18.0<1>:ud   r2.0<1;0>:ud      r101.3<0;0>:ud    r4.0<1>:ud       {I@2} // s0&s1|s2
        bfn.0xF8 (16|M0)         r22.0<1>:ud   r6.0<1;0>:ud      r101.3<0;0>:ud    r8.0<1>:ud       {I@2} // s0&s1|s2
        goto (16|M0)                         L1584                  L1648                
L1584:
        join (16|M0)                         L1648                                
L1600:
        shr (16|M0)              r2.0<1>:ud    r101.0<0;1,0>:ud  r86.0<1;1,0>:d   {$3.dst}
        shr (16|M0)              r4.0<1>:ud    r101.1<0;1,0>:ud  r86.0<1;1,0>:d  
        and (16|M0)              r18.0<1>:d    r2.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (16|M0)              r22.0<1>:d    r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L1648:
        join (16|M0)                         L4528                                
L1664:
        shr (16|M0)              r6.0<1>:ud    r58.0<1;1,0>:ud   r70.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r60.0<1;1,0>:ud   r70.0<1;1,0>:d  
        shr (16|M0)              r8.0<1>:ud    r56.0<1;1,0>:ud   r70.0<1;1,0>:d  
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@3}
        shl (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@3}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@3}
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     16:w               {Compacted,I@3}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     16:w               {Compacted,I@3}
        and (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     16:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r12.0<1;0>:ud     r101.3<0;0>:ud    r6.0<1>:ud       {I@3} // s0&s1|s2
        bfn.0xF8 (16|M0)         r4.0<1>:ud    r14.0<1;0>:ud     r101.3<0;0>:ud    r4.0<1>:ud       {I@3} // s0&s1|s2
        bfn.0xF8 (16|M0)         r8.0<1>:ud    r10.0<1;0>:ud     r101.3<0;0>:ud    r8.0<1>:ud       {I@3} // s0&s1|s2
        mov (16|M0)              r14.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,A@2}
        addc (8|M0)              r6.0<1>:ud    r52.0<1;1,0>:ud   r98.0<1;1,0>:ud  {AccWrEn,Compacted,F@1}
        mov (16|M0)              r18.0<1>:f    r18.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r101.7<1>:f   r111.8<0;1,0>:hf                 {$3.dst}
        mov (16|M0)              r16.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r7.0<1>:ud    r53.0<1;1,0>:ud   r99.0<1;1,0>:ud  {AccWrEn}
        mul (16|M0)              acc2.0<1>:f   r101.7<0;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add (8|M0)               r30.1<2>:ud   r8.0<1;1,0>:ud    r50.0<1;1,0>:ud  {Compacted,I@3}
        add (8|M8)               r32.1<2>:ud   r18.0<1;1,0>:ud   r51.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r30.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M8)               r32.0<2>:d    r7.0<1;1,0>:d                   
        shr (16|M0)              r2.0<1>:ud    r54.0<1;1,0>:ud   r70.0<1;1,0>:d  
// Load four activations per lane for one sub-block.
        send.ugm (16|M0)         r34      r30     null:0  0x0            0x08803580           {A@2,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@1}
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted,I@1}
        mov (16|M0)              r22.0<1>:f    r22.0<1;1,0>:ud                  {Compacted}
(W)     mov (1|M0)               r101.6<1>:f   r111.9<0;1,0>:hf                
        bfn.0xF8 (16|M0)         r2.0<1>:ud    r46.0<1;0>:ud     r101.3<0;0>:ud    r2.0<1>:ud       {I@1} // s0&s1|s2
        mov (16|M0)              r12.0<1>:f    r4.0<1;1,0>:ud                   {Compacted}
        mul (16|M0)              acc0.0<1>:f   r101.6<0;1,0>:f   -r22.0<1;1,0>:f  {Compacted,F@2}
        mov (16|M0)              r10.0<1>:f    r2.0<1;1,0>:ud                   {Compacted,I@1}
        mad (16|M0)              r26.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r10.0<1>:f       {F@1}
        mad (16|M0)              r28.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r12.0<1>:f      
        mad (16|M0)              r2.0<1>:f     acc0.0<1;0>:f     acc2.0<1;0>:f     r14.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r16.0<1>:f      
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r40.0<1;1,0>:f   {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r38.0<1>:f       {F@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r36.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r34.0<1>:f      
        add (16|M0)              r82.0<1>:f    r82.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.0)  goto (16|M0)                         L2368                  L2368                
L2208:
        shr (16|M0)              r4.0<1>:ud    r101.0<0;1,0>:ud  r78.0<1;1,0>:d  
        shr (16|M0)              r8.0<1>:ud    r101.1<0;1,0>:ud  r78.0<1;1,0>:d  
        shr (16|M0)              r2.0<1>:ud    r101.2<0;1,0>:ud  r78.0<1;1,0>:d   {F@4}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    2:w               {I@3}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    2:w               {I@3}
        shr (16|M0)              r6.0<1>:ud    r2.0<1;1,0>:ud    4:w               {I@3}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        and (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r20.0<1>:ud   r2.0<1;0>:ud      r101.3<0;0>:ud    r4.0<1>:ud       {I@2} // s0&s1|s2
        bfn.0xF8 (16|M0)         r24.0<1>:ud   r6.0<1;0>:ud      r101.3<0;0>:ud    r8.0<1>:ud       {I@2} // s0&s1|s2
        goto (16|M0)                         L2368                  L2432                
L2368:
        join (16|M0)                         L2432                                
L2384:
        shr (16|M0)              r2.0<1>:ud    r101.0<0;1,0>:ud  r84.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r101.1<0;1,0>:ud  r84.0<1;1,0>:d  
        and (16|M0)              r20.0<1>:d    r2.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (16|M0)              r24.0<1>:d    r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L2432:
        join (16|M0)                         L4528                                
L2448:
        shr (16|M0)              r2.0<1>:ud    r54.0<1;1,0>:ud   r68.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r60.0<1;1,0>:ud   r68.0<1;1,0>:d  
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (16|M0)              r6.0<1>:ud    r58.0<1;1,0>:ud   r68.0<1;1,0>:d  
        shl (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@3}
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted,I@3}
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@3}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     16:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r2.0<1>:ud    r104.0<1;0>:ud    r101.3<0;0>:ud    r2.0<1>:ud       {I@3} // s0&s1|s2
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     16:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r4.0<1>:ud    r102.0<1;0>:ud    r101.3<0;0>:ud    r4.0<1>:ud       {I@3} // s0&s1|s2
        mov (16|M0)              r12.0<1>:f    r2.0<1;1,0>:ud                   {Compacted,I@3}
        addc (8|M0)              r2.0<1>:ud    r52.0<1;1,0>:ud   r96.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r44.0<1;0>:ud     r101.3<0;0>:ud    r6.0<1>:ud       {I@3} // s0&s1|s2
        mov (16|M0)              r14.0<1>:f    r4.0<1;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r3.0<1>:ud    r53.0<1;1,0>:ud   r97.0<1;1,0>:ud  {AccWrEn}
        shr (16|M0)              r8.0<1>:ud    r56.0<1;1,0>:ud   r68.0<1;1,0>:d  
        mov (16|M0)              r16.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@4}
        mov (8|M8)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add (8|M0)               r34.1<2>:ud   r4.0<1;1,0>:ud    r50.0<1;1,0>:ud  {Compacted,I@4}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@3}
        add (8|M8)               r36.1<2>:ud   r6.0<1;1,0>:ud    r51.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r34.0<2>:d    r2.0<1;1,0>:d                   
        mov (8|M8)               r36.0<2>:d    r3.0<1;1,0>:d                   
        bfn.0xEA (16|M0)         r10.0<1>:ud   r42.0<1;0>:ud     r8.0<1;0>:ud      r111.1<0>:ud     {I@4} // s0|s1&s2
// Load four activations per lane for one sub-block.
        send.ugm (16|M0)         r38      r34     null:0  0x0            0x08803580           {A@1,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (16|M0)              r20.0<1>:f    r20.0<1;1,0>:ud                  {Compacted}
        mov (16|M0)              r24.0<1>:f    r24.0<1;1,0>:ud                  {Compacted}
        mov (16|M0)              r18.0<1>:f    r10.0<1;1,0>:ud                  {Compacted}
        mul (16|M0)              acc0.0<1>:f   r101.7<0;1,0>:f   r20.0<1;1,0>:f   {Compacted,F@3}
        mul (16|M0)              acc2.0<1>:f   r101.6<0;1,0>:f   -r24.0<1;1,0>:f  {Compacted,F@3}
        mad (16|M0)              r28.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r12.0<1>:f      
        mad (16|M0)              r30.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r14.0<1>:f      
        mad (16|M0)              r32.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r16.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r18.0<1>:f       {F@6}
(W)     mov (1|M0)               f1.1<1>:uw    0x0:uw                             
        shr (16|M0)              r18.0<1>:ud   r48.0<1;1,0>:ud   8:w               {F@1}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted,$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r42.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r40.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r38.0<1>:f      
        shr (16|M0)              r44.0<1>:ud   r48.0<1;1,0>:ud   12:w               {F@4}
        shr (16|M0)              r42.0<1>:ud   r48.0<1;1,0>:ud   20:w               {F@3}
        shr (16|M0)              r40.0<1>:ud   r48.0<1;1,0>:ud   28:w               {F@2}
        add (16|M0)              r36.0<1>:f    r82.0<1;1,0>:f    acc0.0<1;1,0>:f 
        shr (16|M0)              r14.0<1>:ud   r48.0<1;1,0>:ud   24:w              
        shr (16|M0)              r16.0<1>:ud   r48.0<1;1,0>:ud   16:w              
        shr (16|M0)              r82.0<1>:ud   r48.0<1;1,0>:ud   4:w               {F@1}
(f1.1)  goto (16|M0)                         L3248                  L3248                
L3080:
        shr (16|M0)              r4.0<1>:ud    r101.0<0;1,0>:ud  r76.0<1;1,0>:d  
        shr (16|M0)              r10.0<1>:ud   r101.1<0;1,0>:ud  r76.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    2:w               {I@2}
        shr (16|M0)              r2.0<1>:ud    r101.2<0;1,0>:ud  r76.0<1;1,0>:d  
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   2:w               {I@3}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        shr (16|M0)              r8.0<1>:ud    r2.0<1;1,0>:ud    4:w               {I@3}
        and (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r2.0<1;0>:ud      r101.3<0;0>:ud    r4.0<1>:ud       {I@3} // s0&s1|s2
        bfn.0xF8 (16|M0)         r10.0<1>:ud   r8.0<1;0>:ud      r101.3<0;0>:ud    r10.0<1>:ud      {I@2} // s0&s1|s2
        mov (16|M0)              r12.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@2}
        mov (16|M0)              r108.0<1>:f   r10.0<1;1,0>:ud                  {Compacted,I@1}
        mul (16|M0)              r64.0<1>:f    r12.0<1;1,0>:f    r101.7<0;1,0>:f  {Compacted,F@2}
L3248:
        join (16|M0)                         L4528                                
L3264:
        shr (16|M0)              r2.0<1>:ud    r54.0<1;1,0>:ud   r72.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r60.0<1;1,0>:ud   r72.0<1;1,0>:d  
        shr (16|M0)              r6.0<1>:ud    r58.0<1;1,0>:ud   r72.0<1;1,0>:d  
        shr (16|M0)              r8.0<1>:ud    r56.0<1;1,0>:ud   r72.0<1;1,0>:d  
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@4}
        addc (8|M0)              r28.0<1>:ud   r52.0<1;1,0>:ud   r94.0<1;1,0>:ud  {AccWrEn,Compacted}
        shl (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@5}
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted,I@5}
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     16:w               {Compacted,I@5}
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     16:w               {Compacted,I@5}
        and (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     16:w               {Compacted,I@5}
        bfn.0xF8 (16|M0)         r2.0<1>:ud    r48.0<1;0>:ud     r101.3<0;0>:ud    r2.0<1>:ud       {I@5} // s0&s1|s2
        addc (8|M8)              r29.0<1>:ud   r53.0<1;1,0>:ud   r95.0<1;1,0>:ud  {AccWrEn}
        bfn.0xF8 (16|M0)         r4.0<1>:ud    r18.0<1;0>:ud     r101.3<0;0>:ud    r4.0<1>:ud       {I@5} // s0&s1|s2
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r16.0<1;0>:ud     r101.3<0;0>:ud    r6.0<1>:ud       {I@5} // s0&s1|s2
        bfn.0xF8 (16|M0)         r8.0<1>:ud    r14.0<1;0>:ud     r101.3<0;0>:ud    r8.0<1>:ud       {I@5} // s0&s1|s2
        mov (16|M0)              r10.0<1>:f    r2.0<1;1,0>:ud                   {Compacted,I@5}
        mov (8|M8)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add (8|M0)               r31.1<2>:ud   r30.0<1;1,0>:ud   r50.0<1;1,0>:ud  {Compacted}
        mov (16|M0)              r12.0<1>:f    r4.0<1;1,0>:ud                   {Compacted,I@5}
        mul (16|M0)              acc0.0<1>:f   r101.6<0;1,0>:f   -r108.0<1;1,0>:f {Compacted,I@2}
        mov (16|M0)              r14.0<1>:f    r6.0<1;1,0>:ud                   {Compacted}
        mov (16|M0)              r16.0<1>:f    r8.0<1;1,0>:ud                   {Compacted}
        add (8|M8)               r33.1<2>:ud   r2.0<1;1,0>:ud    r51.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r31.0<2>:d    r28.0<1;1,0>:d                  
        mov (8|M8)               r33.0<2>:d    r29.0<1;1,0>:d                  
        mad (16|M0)              r20.0<1>:f    acc0.0<1;0>:f     r64.0<1;0>:f      r10.0<1>:f      
        mad (16|M0)              r22.0<1>:f    acc0.0<1;0>:f     r64.0<1;0>:f      r12.0<1>:f       {F@5}
        mad (16|M0)              acc2.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r14.0<1>:f       {F@4}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r16.0<1>:f       {F@4}
// Load four activations per lane for one sub-block.
        send.ugm (16|M0)         r4       r31     null:0  0x0            0x08803580           {A@1,$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
(W)     mov (1|M0)               f1.0<1>:uw    0x0:uw                             
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r8.0<1>:f       
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r6.0<1>:f        {F@5}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r4.0<1>:f       
        add (16|M0)              r38.0<1>:f    r36.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  goto (16|M0)                         L3936                  L3936                
L3768:
        shr (16|M0)              r4.0<1>:ud    r101.0<0;1,0>:ud  r74.0<1;1,0>:d   {F@2}
        shr (16|M0)              r10.0<1>:ud   r101.1<0;1,0>:ud  r74.0<1;1,0>:d  
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    2:w               {I@2}
        shr (16|M0)              r2.0<1>:ud    r101.2<0;1,0>:ud  r74.0<1;1,0>:d  
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   2:w               {I@3}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        shr (16|M0)              r8.0<1>:ud    r2.0<1;1,0>:ud    4:w               {I@3}
        and (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@3}
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r2.0<1;0>:ud      r101.3<0;0>:ud    r4.0<1>:ud       {I@3} // s0&s1|s2
        bfn.0xF8 (16|M0)         r10.0<1>:ud   r8.0<1;0>:ud      r101.3<0;0>:ud    r10.0<1>:ud      {I@2} // s0&s1|s2
        mov (16|M0)              r12.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@2}
        mov (16|M0)              r106.0<1>:f   r10.0<1;1,0>:ud                  {Compacted,I@1}
        mul (16|M0)              r62.0<1>:f    r12.0<1;1,0>:f    r101.7<0;1,0>:f  {Compacted,F@2}
L3936:
        join (16|M0)                         L4528                                
L3952:
        shr (16|M0)              r2.0<1>:ud    r54.0<1;1,0>:ud   r66.0<1;1,0>:d  
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@1}
        shr (16|M0)              r4.0<1>:ud    r60.0<1;1,0>:ud   r66.0<1;1,0>:d  
        shr (16|M0)              r6.0<1>:ud    r58.0<1;1,0>:ud   r66.0<1;1,0>:d  
        addc (8|M0)              r30.0<1>:ud   r52.0<1;1,0>:ud   r92.0<1;1,0>:ud  {AccWrEn,Compacted}
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted,I@4}
        shr (16|M0)              r8.0<1>:ud    r56.0<1;1,0>:ud   r66.0<1;1,0>:d  
        shl (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@5}
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@5}
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        bfn.0xF8 (16|M0)         r2.0<1>:ud    r82.0<1;0>:ud     r101.3<0;0>:ud    r2.0<1>:ud       {I@5} // s0&s1|s2
        addc (8|M8)              r31.0<1>:ud   r53.0<1;1,0>:ud   r93.0<1;1,0>:ud  {AccWrEn}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@6}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     16:w               {Compacted,I@6}
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     16:w               {Compacted,I@6}
        mov (16|M0)              r12.0<1>:f    r2.0<1;1,0>:ud                   {Compacted,I@5}
        mov (8|M8)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        add (8|M0)               r33.1<2>:ud   r32.0<1;1,0>:ud   r50.0<1;1,0>:ud  {Compacted}
        bfn.0xEA (16|M0)         r10.0<1>:ud   r40.0<1;0>:ud     r8.0<1;0>:ud      r111.1<0>:ud     {I@5} // s0|s1&s2
        bfn.0xF8 (16|M0)         r4.0<1>:ud    r44.0<1;0>:ud     r101.3<0;0>:ud    r4.0<1>:ud       {I@5} // s0&s1|s2
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r42.0<1;0>:ud     r101.3<0;0>:ud    r6.0<1>:ud       {I@5} // s0&s1|s2
        add (8|M8)               r35.1<2>:ud   r2.0<1;1,0>:ud    r51.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M0)               r33.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M8)               r35.0<2>:d    r31.0<1;1,0>:d                  
        mov (16|M0)              r18.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@6}
        mov (16|M0)              r14.0<1>:f    r4.0<1;1,0>:ud                   {Compacted,I@5}
        mov (16|M0)              r16.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@4}
// Load four activations per lane for one sub-block.
        send.ugm (16|M0)         r4       r33     null:0  0x0            0x08803580           {A@1,$7} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mul (16|M0)              acc0.0<1>:f   r101.6<0;1,0>:f   -r106.0<1;1,0>:f {Compacted}
        mad (16|M0)              r22.0<1>:f    acc0.0<1;0>:f     r62.0<1;0>:f      r12.0<1>:f      
        mad (16|M0)              r24.0<1>:f    acc0.0<1;0>:f     r62.0<1;0>:f      r14.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r16.0<1>:f      
        mad (16|M0)              r28.0<1>:f    acc0.0<1;0>:f     r62.0<1;0>:f      r18.0<1>:f      
(W)     add (1|M0)               r111.0<1>:d   r111.0<0;1,0>:d   1:w               {Compacted}
(W)     addc (1|M0)              r101.0<1>:ud  r101.4<0;1,0>:ud  0xB0:ud              {AccWrEn,A@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r111.0<0;1,0>:ud  r111.2<0;1,0>:ud {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r101.5<1>:ud  r3.0<0;1,0>:ud    r101.5<0;1,0>:ud {I@1}
        mul (16|M0)              acc0.0<1>:f   r28.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r8.0<1>:f       
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r6.0<1>:f       
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r4.0<1>:f       
        add (16|M0)              r82.0<1>:f    r38.0<1;1,0>:f    acc0.0<1;1,0>:f 
(~f0.1) goto (16|M0)                         L4528                  L4528                
L4496:
(W)     mov (1|M0)               r101.4<1>:d   r101.0<0;1,0>:d                 
// Next block.
(W)     jmpi                                 L776                                
L4528:
        join (16|M0)                         L4784                                
L4544:
(W)     mov (16|M0)              r2.0<1>:ud    0x0:ud                              {$3.src}
        mov (16|M0)              r2.0<1>:ud    r82.0<1;1,0>:ud                  {F@1}
(W)     add (8|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,I@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r110.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r8.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L4784                  L4784                
L4696:
(W)     shl (1|M0)               r2.0<1>:d     r111.3<0;1,0>:d   2:w               {Compacted}
(W)     shr (1|M0)               r2.1<1>:ud    r111.3<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r2.1<0;0>:ud      r1.5<0>:ud       {I@1}
// Lane 0 stores the row's sum.
(W)     send.ugm (1|M0)          null     r6      r8:1    0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4784:
        join (16|M0)                         L4800                                
L4800:
(W)     mov (8|M0)               r127.0<1>:f   r100.0<1;1,0>:f                  {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4824:
(W)     mov (16|M0)              null<1>:ud    0xAFA973E8:ud                             
(W)     mov (16|M0)              null<1>:ud    0x4F27FE7A:ud                             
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
