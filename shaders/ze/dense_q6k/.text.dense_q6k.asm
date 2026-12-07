// dense_q6k(x, weights, y, k, n): y[row] = dot(Q6_K row, x). SIMD16; two rows per thread, one 256-weight
// block per step. Baseline dense_q6k.cl. The lane's 16 activations are loaded once and used by both rows.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r86.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r2.1<1>:d     r86.1<0;1,0>:d    4:w               {Compacted,A@1}
(W)     shl (1|M0)               r2.0<1>:d     r86.8<0;1,0>:ub   1:w              
(W)     add (1|M0)               r87.6<1>:d    r2.1<0;1,0>:d     r2.0<0;1,0>:d    {I@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r87.6<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
// Return when the thread's first row is past n.
(~f1.1) goto (16|M0)                         L7504                  L7504                
L168:
(W)     shr (1|M0)               r87.5<1>:ud   r1.6<0;1,0>:ud    8:w              
(W)     add (1|M0)               r87.2<1>:d    r1.7<0;1,0>:d     -1:w              
(W)     mul (1|M0)               r87.1<1>:d    r87.5<0;1,0>:d    212:w               {I@2}
(W)     sel (1|M0)    (lt)f0.0   r87.0<1>:ud   r87.6<0;1,0>:ud   r87.2<0;1,0>:ud  {I@2}
(W)     or (1|M0)                r121.4<1>:d   r87.6<0;1,0>:d    1:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r87.0<0;1,0>:ud   r87.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r87.0<0;1,0>:ud   r87.1<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r87.5<0;1,0>:d    0:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (8|M0)               r120.0<1>:w   0x76543210:v                              
(W)     addc (1|M0)              r126.0<1>:ud  r2.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (8|M0)               r120.8<1>:w   r120.0<1;1,0>:w   8:w               {I@2}
(W)     mov (1|M0)               r87.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r121.3<1>:ud  r87.0<0;0>:ud     r3.0<0;0>:ud      r1.3<0>:ud       {I@1}
(W)     sel (1|M0)    (lt)f0.0   r87.0<1>:ud   r121.4<0;1,0>:ud  r87.2<0;1,0>:ud 
(W)     mul (1|M0)               acc0.0<1>:ud  r87.0<0;1,0>:ud   r87.2<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r3.0<1>:ud    r87.0<0;1,0>:ud   r87.1<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r125.0<1>:ud  r2.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r87.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r121.2<1>:ud  r87.0<0;0>:ud     r3.0<0;0>:ud      r1.3<0>:ud       {I@1}
(~f1.0) goto (16|M0)                         L528                  L528                
L488:
        mov (16|M0)              r56.0<1>:ud   0x0:ud                             
        mov (16|M0)              r54.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L528                  L6976                
L528:
        join (16|M0)                         L6976                                
L544:
        mov (16|M0)              r2.0<1>:d     r120.0<1;1,0>:uw                
        shl (16|M0)              r4.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r2.0<1;1,0>:ud    3:w              
        and (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     28:w               {Compacted,I@2}
(W)     mov (1|M0)               r87.0<1>:d    2:w                              
        and (16|M0)              r10.0<1>:d    r4.0<1;1,0>:d     12:w               {Compacted}
        shl (16|M0)              r52.0<1>:d    r8.0<1;1,0>:d     1:w               {Compacted,I@4}
        shr (16|M0)              r4.0<1>:ud    r6.0<1;1,0>:ud    4:w               {I@4}
        shl (16|M0)              r46.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
        bfn.0xF8 (16|M0)         r4.0<1>:ud    r52.0<1;0>:ud     r87.0<0;0>:ud     r4.0<1>:ud       {I@2} // s0&s1|s2
(W)     mov (1|M0)               r121.0<1>:hf  0.0:hf                             
        shr (16|M0)              r44.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        addc (8|M0)              r42.0<1>:ud   r46.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted,I@3}
        shl (16|M0)              r50.0<1>:d    r4.0<1;1,0>:d     3:w               {Compacted,I@3}
        shl (16|M0)              r4.0<1>:d     r8.0<1;1,0>:d     5:w               {Compacted}
        add3 (8|M0)              r40.0<1>:ud   acc0.0<1;0>:ud    r121.0<0;0>:uw    r44.0<1>:ud      {A@1}
        shl (16|M0)              r92.0<1>:d    r4.0<1;1,0>:d     2:w               {Compacted,I@2}
        addc (8|M8)              r43.0<1>:ud   r47.0<1;1,0>:ud   0x100:ud              {AccWrEn}
(W)     mov (1|M0)               r87.1<1>:d    7:w                              
(W)     mov (1|M0)               r87.0<1>:d    8:w                              
        shr (16|M0)              r90.0<1>:ud   r4.0<1;1,0>:ud    30:w              
        add3 (8|M8)              r41.0<1>:ud   acc0.0<1;0>:ud    r121.0<0;0>:uw    r45.0<1>:ud     
        addc (8|M0)              r102.0<1>:ud  r92.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted,I@6}
        and (16|M0)              r116.0<1>:d   r2.0<1;1,0>:d     7:w               {Compacted}
        shr (16|M0)              r104.0<1>:ud  r2.0<1;1,0>:ud    4:w              
        add (16|M0)              r48.0<1>:d    r52.0<1;1,0>:d    4:w               {Compacted}
        bfn.0xF8 (16|M0)         r112.0<1>:ud  r2.0<1;0>:ud      r87.1<0;0>:ud     r87.0<0>:ud      {I@7} // s0&s1|s2
        add (16|M0)              r2.0<1>:d     r52.0<1;1,0>:d    12:w               {Compacted}
        add3 (8|M0)              r100.0<1>:ud  acc0.0<1;0>:ud    r121.0<0;0>:uw    r90.0<1>:ud      {I@7}
        addc (8|M8)              r103.0<1>:ud  r93.0<1;1,0>:ud   0x200:ud              {AccWrEn}
        mov (16|M0)              r54.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r56.0<1>:f    0.0:f                               {Compacted}
        add (16|M0)              r38.0<1>:d    r10.0<1;1,0>:d    192:w               {Compacted}
        or (16|M0)               r110.0<1>:d   r104.0<1;1,0>:d   2:w               {Compacted,I@7}
        shr (16|M0)              r114.0<1>:ud  r48.0<1;1,0>:ud   2:w               {I@7}
        shr (16|M0)              r108.0<1>:ud  r2.0<1;1,0>:ud    2:w               {I@6}
(W)     mov (1|M0)               r121.1<1>:d   r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r87.7<1>:d    r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r87.4<1>:d    48:w                              
(W)     mov (1|M0)               r87.3<1>:d    0:w                              
(W)     mov (1|M0)               r87.0<1>:d    15:w                              
        add3 (8|M8)              r101.0<1>:ud  acc0.0<1;0>:ud    r121.0<0;0>:uw    r91.0<1>:ud     
// Loop over the k / 256 blocks.
L1080:
(W)     shl (1|M0)               r121.0<1>:d   r87.3<0;1,0>:d    8:w               {Compacted,I@3}
(W)     mul (1|M0)               r61.1<1>:d    r87.3<0;1,0>:d    212:w              
(W)     shl (1|M0)               r121.5<1>:d   r121.0<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r13.1<1>:ud   r121.0<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r13.0<1>:ud   r121.5<0;1,0>:ud  r121.1<0;1,0>:ud {AccWrEn,I@2}
        shl (16|M0)              r94.0<1>:uw   r116.0<2;1,0>:uw  0x2:uw              {Compacted}
(W)     mov (1|M0)               r121.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r13.0<0;1,0>:ud   r92.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add3 (1|M0)              r121.0<1>:ud  r121.0<0;0>:ud    r13.1<0;0>:ud     r87.7<0>:ud      {I@2}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        add3 (8|M0)              r6.0<1>:ud    acc0.0<1;0>:ud    r121.0<0;0>:ud    r90.0<1>:ud      {I@2}
        addc (8|M8)              r9.0<1>:ud    r13.0<0;1,0>:ud   r93.0<1;1,0>:ud  {AccWrEn}
        add (16|M0)              a0.0<1>:uw    r94.0<1;1,0>:uw   0xD40:uw              {A@1}
        add3 (8|M8)              r7.0<1>:ud    acc0.0<1;0>:ud    r121.0<0;0>:ud    r91.0<1>:ud     
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    r46.0<1;1,0>:ud  {AccWrEn,Compacted}
        shl (16|M0)              r99.0<1>:uw   r104.0<2;1,0>:uw  0x2:uw              {Compacted}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r9.0<1;1,0>:ud    r47.0<1;1,0>:ud  {AccWrEn,I@6}
        add3 (8|M0)              r12.0<1>:ud   r2.0<1;0>:ud      r6.0<1;0>:ud      r44.0<1>:ud      {I@2}
        shl (16|M0)              r97.0<1>:uw   r114.0<2;1,0>:uw  0x2:uw              {Compacted}
        mov (8|M0)               r2.1<2>:ud    r12.0<1;1,0>:ud                  {I@2}
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r2.0<2>:d     r10.0<1;1,0>:d                  
        add3 (8|M8)              r12.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r45.0<1>:ud     
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    r42.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M8)               r4.1<2>:ud    r12.0<1;1,0>:ud                  {I@2}
        mov (8|M8)               r4.0<2>:d     r11.0<1;1,0>:d                  
        shl (16|M0)              r95.0<1>:uw   r112.0<2;1,0>:uw  0x2:uw              {Compacted}
// Load four of the lane's activations, shared by the two rows.
        send.ugm (16|M0)         r26      r2      null:0  0x0            0x08803580           {A@2,$0} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$0.src}
        addc (8|M8)              r11.0<1>:ud   r9.0<1;1,0>:ud    r43.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r12.0<1>:ud   r2.0<1;0>:ud      r6.0<1;0>:ud      r40.0<1>:ud      {I@2}
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r2.1<2>:ud    r12.0<1;1,0>:ud                  {I@2}
        add3 (8|M8)              r6.0<1>:ud    acc0.0<1;0>:ud    r7.0<1;0>:ud      r41.0<1>:ud     
        addc (8|M0)              r8.0<1>:ud    r13.0<0;1,0>:ud   r102.0<1;1,0>:ud {AccWrEn,Compacted}
        mov (8|M8)               r4.1<2>:ud    r6.0<1;1,0>:ud                   {I@2}
        add3 (8|M0)              r6.0<1>:ud    acc0.0<1;0>:ud    r121.0<0;0>:ud    r100.0<1>:ud    
        addc (8|M8)              r9.0<1>:ud    r13.0<0;1,0>:ud   r103.0<1;1,0>:ud {AccWrEn}
        mov (8|M0)               r2.0<2>:d     r10.0<1;1,0>:d                  
        mov (8|M8)               r4.0<2>:d     r11.0<1;1,0>:d                  
        add3 (8|M8)              r7.0<1>:ud    acc0.0<1;0>:ud    r121.0<0;0>:ud    r101.0<1>:ud    
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    r46.0<1;1,0>:ud  {AccWrEn,Compacted,I@7}
// Load four of the lane's activations, shared by the two rows.
        send.ugm (16|M0)         r18      r2      null:0  0x0            0x08803580           {A@3,$1} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$1.src}
        addc (8|M8)              r11.0<1>:ud   r9.0<1;1,0>:ud    r47.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r12.0<1>:ud   r2.0<1;0>:ud      r6.0<1;0>:ud      r44.0<1>:ud      {I@2}
        shl (16|M0)              r98.0<1>:uw   r110.0<2;1,0>:uw  0x2:uw              {Compacted}
        mov (8|M0)               r2.1<2>:ud    r12.0<1;1,0>:ud                  {I@2}
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r2.0<2>:d     r10.0<1;1,0>:d                  
        add3 (8|M8)              r12.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r45.0<1>:ud     
(W)     add (1|M0)               r87.3<1>:d    r87.3<0;1,0>:d    1:w               {Compacted}
        mov (8|M8)               r4.1<2>:ud    r12.0<1;1,0>:ud                  {I@2}
        mov (8|M8)               r4.0<2>:d     r11.0<1;1,0>:d                  
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r87.3<0;1,0>:ud   r87.5<0;1,0>:ud  {I@3}
// Load four of the lane's activations, shared by the two rows.
        send.ugm (16|M0)         r10      r2      null:0  0x0            0x08803580           {A@2,$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M0)              r2.0<1>:ud    r8.0<1;1,0>:ud    r42.0<1;1,0>:ud  {AccWrEn,Compacted,$2.src}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r9.0<1;1,0>:ud    r43.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r4.0<1>:ud    r4.0<1;0>:ud      r6.0<1;0>:ud      r40.0<1>:ud      {I@2}
        mov (8|M0)               r34.1<2>:ud   r4.0<1;1,0>:ud                   {I@1}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r61.0<1>:ud   r126.0<0;1,0>:ud  r61.1<0;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r4.0<1>:ud    r4.0<1;0>:ud      r7.0<1;0>:ud      r41.0<1>:ud      {I@2}
(W)     mov (1|M0)               r121.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r34.0<2>:d    r2.0<1;1,0>:d                   
(W)     add (1|M0)               r96.1<1>:ud   r121.0<0;1,0>:ud  r121.3<0;1,0>:ud {I@2}
(W)     addc (1|M0)              r121.0<1>:ud  r61.0<0;1,0>:ud   0xD0:ud              {AccWrEn}
        mov (8|M8)               r36.1<2>:ud   r4.0<1;1,0>:ud                  
        mov (8|M8)               r36.0<2>:d    r3.0<1;1,0>:d                   
(W)     mov (1|M0)               r96.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r58.0<1>:ud   r61.0<0;1,0>:ud   r38.0<1;1,0>:ud  {AccWrEn,Compacted}
// Load four of the lane's activations, shared by the two rows.
        send.ugm (16|M0)         r2       r34     null:0  0x0            0x08803580           {A@3,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r34.1<2>:ud   r96.0<0;1,0>:ud   r96.1<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r34.0<2>:f    r121.0<0;1,0>:f                  {Compacted}
        addc (8|M8)              r59.0<1>:ud   r61.0<0;1,0>:ud   r39.0<1;1,0>:ud  {AccWrEn}
// Load a row's f16 block scale d.
(W)     send.ugm (1|M0)          r96      r34     null:0  0x0            0x04100B80           {A@1,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r34.1<2>:ud   r60.0<1;1,0>:ud   r96.1<0;1,0>:ud  {$4.dst}
        mov (8|M8)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r34.0<2>:d    r58.0<1;1,0>:d                  
(W)     addc (1|M0)              r121.0<1>:ud  r125.0<0;1,0>:ud  r61.1<0;1,0>:ud  {AccWrEn}
        add (8|M8)               r36.1<2>:ud   r60.0<1;1,0>:ud   r96.1<0;1,0>:ud  {I@3}
        mov (8|M8)               r36.0<2>:d    r59.0<1;1,0>:d                  
(W)     mov (1|M0)               r61.2<2>:d    r61.0<0;1,0>:d                  
// Load a row's scale word (lane & 3): the block's 16 int8 scales.
        send.ugm (16|M0)         r118     r34     null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     mov (1|M0)               r34.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$5.src}
(W)     addc (1|M0)              r35.0<1>:ud   r121.0<0;1,0>:ud  0xD0:ud              {AccWrEn}
(W)     add (1|M0)               r87.1<1>:ud   r34.0<0;1,0>:ud   r121.2<0;1,0>:ud {I@2}
(W)     mov (1|M0)               r34.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r58.0<1>:ud   r121.0<0;1,0>:ud  r38.0<1;1,0>:ud  {AccWrEn,Compacted}
(W)     add (1|M0)               r34.1<2>:ud   r34.0<0;1,0>:ud   r87.1<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r34.0<2>:f    r35.0<0;1,0>:f                   {Compacted,I@1}
        mov (8|M0)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r59.0<1>:ud   r121.0<0;1,0>:ud  r39.0<1;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
// Load a row's f16 block scale d.
(W)     send.ugm (1|M0)          r124     r34     null:0  0x0            0x04100B80           {$6} // wr:2+0, rd:1; load.ugm.d16u32.a64
(W)     mov (1|M0)               r61.3<2>:d    r96.1<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$6.src}
        add (8|M0)               r34.1<2>:ud   r60.0<1;1,0>:ud   r87.1<0;1,0>:ud  {I@3}
        mov (8|M8)               r60.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r34.0<2>:d    r58.0<1;1,0>:d                  
        add (8|M8)               r36.1<2>:ud   r60.0<1;1,0>:ud   r87.1<0;1,0>:ud  {I@2}
(W)     mov (2|M0)               r58.0<1>:ud   r61.2<1;1,0>:ud                 
        mov (8|M8)               r36.0<2>:d    r59.0<1;1,0>:d                  
(W)     addc (1|M0)              r59.0<1>:ud   r61.0<0;1,0>:ud   0x80:ud              {AccWrEn}
// Load a row's scale word (lane & 3): the block's 16 int8 scales.
        send.ugm (16|M0)         r122     r34     null:0  0x0            0x08200580           {A@2,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$7.src}
// Block read: a row's 32 low-nibble words (two per lane).
(W)     send.ugm (1|M0)          r34      r58     null:0  0x0            0x0240E580           {$8} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r58.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$8.src}
(W)     mov (1|M0)               r96.2<2>:d    r59.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r96.3<2>:ud   r58.0<0;1,0>:ud   r96.1<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r121.6<2>:d   r121.0<0;1,0>:d                 
(W)     mov (2|M0)               r58.0<1>:ud   r96.2<1;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r121.7<2>:d   r87.1<0;1,0>:d                  
// Block read: a row's 16 top-bit words (one per lane).
(W)     send.ugm (1|M0)          r106     r58     null:0  0x0            0x0220D580           {A@2,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r87.2<1>:f    r96.0<0;1,0>:hf                 
        shl (16|M0)              r96.0<1>:uw   r108.0<2;1,0>:uw  0x2:uw              {Compacted,F@1}
        shr (16|M0)              r80.0<1>:ud   r34.0<1;1,0>:ud   8:w               {$8.dst}
        shr (16|M0)              r76.0<1>:ud   r34.0<1;1,0>:ud   24:w              
        shr (16|M0)              r78.0<1>:ud   r34.0<1;1,0>:ud   16:w              
        shr (16|M0)              r68.0<1>:ud   r34.0<1;1,0>:ud   4:w              
        mov (16|M0)              r82.0<1>:d    r[a0.0]<1,0>:d                   {$9.dst}
        shr (16|M0)              r74.0<1>:ud   r82.0<1;1,0>:ud   8:w               {I@1}
        shr (16|M0)              r70.0<1>:ud   r82.0<1;1,0>:ud   24:w              
        shr (16|M0)              r72.0<1>:ud   r82.0<1;1,0>:ud   16:w              
        shr (16|M0)              r84.0<1>:ud   r82.0<1;1,0>:ud   r52.0<1;1,0>:d  
        shr (16|M0)              r62.0<1>:ud   r74.0<1;1,0>:ud   r52.0<1;1,0>:d   {I@4}
        shr (16|M0)              r58.0<1>:ud   r70.0<1;1,0>:ud   r52.0<1;1,0>:d   {I@4}
        shr (16|M0)              r60.0<1>:ud   r72.0<1;1,0>:ud   r52.0<1;1,0>:d   {I@4}
        shl (16|M0)              r84.0<1>:d    r84.0<1;1,0>:d    4:w               {Compacted,I@4}
        shl (16|M0)              r62.0<1>:d    r62.0<1;1,0>:d    4:w               {Compacted,I@4}
        shl (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    4:w               {Compacted,I@4}
        shl (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    4:w               {Compacted,I@4}
        and (16|M0)              r84.0<1>:d    r84.0<1;1,0>:d    48:w               {Compacted,I@4}
        and (16|M0)              r62.0<1>:d    r62.0<1;1,0>:d    48:w               {Compacted,I@4}
        and (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    48:w               {Compacted,I@4}
        shr (16|M0)              r66.0<1>:ud   r34.0<1;1,0>:ud   12:w              
        shr (16|M0)              r64.0<1>:ud   r34.0<1;1,0>:ud   20:w              
        shr (16|M0)              r88.0<1>:ud   r34.0<1;1,0>:ud   28:w              
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        and (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (16|M0)         r84.0<1>:ud   r34.0<1;0>:ud     r87.0<0;0>:ud     r84.0<1>:ud      {I@7} // s0&s1|s2
        add (16|M0)              a0.0<1>:uw    r99.0<1;1,0>:uw   0xEC0:uw              {A@1}
        bfn.0xF8 (16|M0)         r34.0<1>:ud   r80.0<1;0>:ud     r87.0<0;0>:ud     r62.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (16|M0)         r62.0<1>:ud   r76.0<1;0>:ud     r87.0<0;0>:ud     r58.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (16|M0)         r60.0<1>:ud   r78.0<1;0>:ud     r87.0<0;0>:ud     r60.0<1>:ud      {I@5} // s0&s1|s2
        add (16|M0)              r62.0<1>:d    r62.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mov (16|M0)              r58.0<1>:d    r[a0.0]<1,0>:d                   {$5.dst}
        add (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (16|M0)              r62.0<1>:f    r62.0<1;1,0>:d                   {Compacted,I@3}
        add (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    -32:w               {Compacted}
        mov (16|M0)              r60.0<1>:f    r60.0<1;1,0>:d                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (16|M0)              acc0.0<1>:f   r32.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,F@2}
        add (16|M0)              r76.0<1>:d    r84.0<1;1,0>:d    -32:w               {Compacted}
        shr (16|M0)              r58.0<1>:ud   r58.0<1;1,0>:ud   r50.0<1;1,0>:d  
        mov (16|M0)              r34.0<1>:f    r34.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r60.0<1>:f       {F@3}
        mov (16|M0)              r76.0<1>:f    r76.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r58.0<1>:f    r58.0<4;1,0>:b                   {I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r34.0<1>:f       {F@4}
        shr (16|M0)              r60.0<1>:ud   r72.0<1;1,0>:ud   r48.0<1;1,0>:d   {F@4}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        shr (16|M0)              r62.0<1>:ud   r70.0<1;1,0>:ud   r48.0<1;1,0>:d  
        mul (16|M0)              r58.0<1>:f    r87.2<0;1,0>:f    r58.0<1;1,0>:f   {Compacted,F@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r76.0<1>:f      
        shl (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    4:w               {Compacted,I@3}
        add (16|M0)              a0.0<1>:uw    r97.0<1;1,0>:uw   0xEC0:uw              {A@1}
        shl (16|M0)              r62.0<1>:d    r62.0<1;1,0>:d    4:w               {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   r56.0<1;0>:f      acc0.0<1;0>:f     r58.0<1>:f       {Compacted,F@2}
        and (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    48:w               {Compacted,I@3}
        shr (16|M0)              r58.0<1>:ud   r74.0<1;1,0>:ud   r48.0<1;1,0>:d   {F@1}
        shr (16|M0)              r56.0<1>:ud   r82.0<1;1,0>:ud   r48.0<1;1,0>:d  
        bfn.0xF8 (16|M0)         r60.0<1>:ud   r64.0<1;0>:ud     r87.0<0;0>:ud     r60.0<1>:ud      {I@3} // s0&s1|s2
        shl (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    4:w               {Compacted,I@3}
        bfn.0xEA (16|M0)         r64.0<1>:ud   r88.0<1;0>:ud     r62.0<1;0>:ud     r87.4<0>:ud      // s0|s1&s2
        mov (16|M0)              r62.0<1>:d    r[a0.0]<1,0>:d                  
        shl (16|M0)              r56.0<1>:d    r56.0<1;1,0>:d    4:w               {Compacted,I@5}
        and (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    48:w               {Compacted,I@4}
        add (16|M0)              r64.0<1>:d    r64.0<1;1,0>:d    -32:w               {Compacted,I@4}
        add (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    -32:w               {Compacted}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        and (16|M0)              r56.0<1>:d    r56.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (16|M0)         r58.0<1>:ud   r66.0<1;0>:ud     r87.0<0;0>:ud     r58.0<1>:ud      {I@5} // s0&s1|s2
        mov (16|M0)              r64.0<1>:f    r64.0<1;1,0>:d                   {Compacted,I@5}
        add (16|M0)              a0.0<1>:uw    r95.0<1;1,0>:uw   0xD40:uw              {A@1}
        mov (16|M0)              r60.0<1>:f    r60.0<1;1,0>:d                   {Compacted,I@5}
        bfn.0xF8 (16|M0)         r56.0<1>:ud   r68.0<1;0>:ud     r87.0<0;0>:ud     r56.0<1>:ud      {I@3} // s0&s1|s2
        add (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    -32:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (16|M0)              acc2.0<1>:f   r24.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted,F@2}
        shr (16|M0)              r62.0<1>:ud   r62.0<1;1,0>:ud   r50.0<1;1,0>:d  
        mov (16|M0)              r78.0<1>:d    r[a0.0]<1,0>:d                  
        add (16|M0)              r56.0<1>:d    r56.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (16|M0)              r58.0<1>:f    r58.0<1;1,0>:d                   {Compacted,I@4}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r22.0<1;0>:f      r60.0<1>:f       {F@3}
        mov (16|M0)              r62.0<1>:f    r62.0<4;1,0>:b                   {I@3}
        mov (16|M0)              r56.0<1>:f    r56.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r58.0<1>:f       {F@4}
        shr (16|M0)              r70.0<1>:ud   r78.0<1;1,0>:ud   8:w              
        shr (16|M0)              r66.0<1>:ud   r78.0<1;1,0>:ud   24:w              
        mul (16|M0)              r62.0<1>:f    r87.2<0;1,0>:f    r62.0<1;1,0>:f   {Compacted,F@3}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r56.0<1>:f       {F@3}
        shr (16|M0)              r68.0<1>:ud   r78.0<1;1,0>:ud   16:w              
        shr (16|M0)              r82.0<1>:ud   r78.0<1;1,0>:ud   r52.0<1;1,0>:d  
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r62.0<1>:f       {F@2}
        shr (16|M0)              r58.0<1>:ud   r70.0<1;1,0>:ud   r52.0<1;1,0>:d   {I@4}
        shr (16|M0)              r34.0<1>:ud   r66.0<1;1,0>:ud   r52.0<1;1,0>:d   {I@4}
        shl (16|M0)              r82.0<1>:d    r82.0<1;1,0>:d    4:w               {Compacted,I@3}
        shr (16|M0)              r56.0<1>:ud   r68.0<1;1,0>:ud   r52.0<1;1,0>:d   {F@2}
        shl (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    4:w               {Compacted,I@4}
        shl (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    4:w               {Compacted,I@4}
        shr (16|M0)              r72.0<1>:ud   r36.0<1;1,0>:ud   24:w              
        shr (16|M0)              r76.0<1>:ud   r36.0<1;1,0>:ud   8:w              
        and (16|M0)              r82.0<1>:d    r82.0<1;1,0>:d    48:w               {Compacted,I@6}
        shl (16|M0)              r56.0<1>:d    r56.0<1;1,0>:d    4:w               {Compacted,I@6}
        and (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    48:w               {Compacted,I@6}
        and (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    48:w               {Compacted,I@6}
        shr (16|M0)              r84.0<1>:ud   r36.0<1;1,0>:ud   28:w              
        shr (16|M0)              r74.0<1>:ud   r36.0<1;1,0>:ud   16:w              
        shr (16|M0)              r64.0<1>:ud   r36.0<1;1,0>:ud   4:w              
        shr (16|M0)              r60.0<1>:ud   r36.0<1;1,0>:ud   20:w              
        shr (16|M0)              r62.0<1>:ud   r36.0<1;1,0>:ud   12:w               {F@1}
        bfn.0xF8 (16|M0)         r82.0<1>:ud   r36.0<1;0>:ud     r87.0<0;0>:ud     r82.0<1>:ud      {I@7} // s0&s1|s2
        and (16|M0)              r56.0<1>:d    r56.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (16|M0)         r36.0<1>:ud   r76.0<1;0>:ud     r87.0<0;0>:ud     r58.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (16|M0)         r58.0<1>:ud   r72.0<1;0>:ud     r87.0<0;0>:ud     r34.0<1>:ud      {I@7} // s0&s1|s2
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        bfn.0xF8 (16|M0)         r56.0<1>:ud   r74.0<1;0>:ud     r87.0<0;0>:ud     r56.0<1>:ud      {I@4} // s0&s1|s2
        add (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    -32:w               {Compacted,I@3}
        add (16|M0)              a0.0<1>:uw    r98.0<1;1,0>:uw   0xEC0:uw              {A@1}
        add (16|M0)              r56.0<1>:d    r56.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (16|M0)              r58.0<1>:f    r58.0<1;1,0>:d                   {Compacted,I@3}
        add (16|M0)              r36.0<1>:d    r36.0<1;1,0>:d    -32:w               {Compacted}
        mov (16|M0)              r34.0<1>:d    r[a0.0]<1,0>:d                  
        mov (16|M0)              r56.0<1>:f    r56.0<1;1,0>:d                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (16|M0)              acc2.0<1>:f   r16.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,F@2}
        mov (16|M0)              r36.0<1>:f    r36.0<1;1,0>:d                   {Compacted,I@2}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r56.0<1>:f       {F@3}
        add (16|M0)              r72.0<1>:d    r82.0<1;1,0>:d    -32:w               {Compacted}
        shr (16|M0)              r34.0<1>:ud   r34.0<1;1,0>:ud   r50.0<1;1,0>:d   {I@2}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:f      r36.0<1>:f       {F@2}
        shr (16|M0)              r56.0<1>:ud   r70.0<1;1,0>:ud   r48.0<1;1,0>:d   {F@2}
        shr (16|M0)              r66.0<1>:ud   r66.0<1;1,0>:ud   r48.0<1;1,0>:d  
        shr (16|M0)              r58.0<1>:ud   r68.0<1;1,0>:ud   r48.0<1;1,0>:d  
        mov (16|M0)              r72.0<1>:f    r72.0<1;1,0>:d                   {Compacted,I@5}
        mov (16|M0)              r34.0<1>:f    r34.0<4;1,0>:b                   {I@4}
        shl (16|M0)              r56.0<1>:d    r56.0<1;1,0>:d    4:w               {Compacted,I@3}
        shl (16|M0)              r66.0<1>:d    r66.0<1;1,0>:d    4:w               {Compacted,I@3}
        shl (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    4:w               {Compacted,I@3}
        mad (16|M0)              r36.0<1>:f    acc2.0<1;0>:f     r10.0<1;0>:f      r72.0<1>:f       {F@2}
        mul (16|M0)              acc2.0<1>:f   r87.2<0;1,0>:f    r34.0<1;1,0>:f   {Compacted,F@2}
        and (16|M0)              r56.0<1>:d    r56.0<1;1,0>:d    48:w               {Compacted,I@3}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        and (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    48:w               {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r36.0<1>:f       {F@2}
        bfn.0xF8 (16|M0)         r56.0<1>:ud   r62.0<1;0>:ud     r87.0<0;0>:ud     r56.0<1>:ud      {I@3} // s0&s1|s2
        add (16|M0)              a0.0<1>:uw    r96.0<1;1,0>:uw   0xEC0:uw              {A@1}
        shr (16|M0)              r36.0<1>:ud   r78.0<1;1,0>:ud   r48.0<1;1,0>:d   {F@1}
        bfn.0xEA (16|M0)         r62.0<1>:ud   r84.0<1;0>:ud     r66.0<1;0>:ud     r87.4<0>:ud      // s0|s1&s2
        bfn.0xF8 (16|M0)         r58.0<1>:ud   r60.0<1;0>:ud     r87.0<0;0>:ud     r58.0<1>:ud      {I@5} // s0&s1|s2
        shl (16|M0)              r36.0<1>:d    r36.0<1;1,0>:d    4:w               {Compacted,I@3}
        add (16|M0)              r62.0<1>:d    r62.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (16|M0)              r60.0<1>:d    r[a0.0]<1,0>:d                  
        add (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    -32:w               {Compacted,I@4}
        and (16|M0)              r36.0<1>:d    r36.0<1;1,0>:d    48:w               {Compacted,I@4}
        mov (16|M0)              r62.0<1>:f    r62.0<1;1,0>:d                   {Compacted,I@4}
        add (16|M0)              r56.0<1>:d    r56.0<1;1,0>:d    -32:w               {Compacted}
        mov (16|M0)              r58.0<1>:f    r58.0<1;1,0>:d                   {Compacted,I@3}
        bfn.0xF8 (16|M0)         r36.0<1>:ud   r64.0<1;0>:ud     r87.0<0;0>:ud     r36.0<1>:ud      {I@2} // s0&s1|s2
        sync.nop                             null                             {Compacted,$3.dst}
        mul (16|M0)              acc2.0<1>:f   r8.0<1;1,0>:f     r62.0<1;1,0>:f   {Compacted,F@2}
        shr (16|M0)              r60.0<1>:ud   r60.0<1;1,0>:ud   r50.0<1;1,0>:d  
        mov (16|M0)              r56.0<1>:f    r56.0<1;1,0>:d                   {Compacted,I@3}
        add (16|M0)              r36.0<1>:d    r36.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r58.0<1>:f       {F@3}
        mov (16|M0)              r60.0<1>:f    r60.0<4;1,0>:b                   {I@2}
        mov (16|M0)              r36.0<1>:f    r36.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r4.0<1;0>:f       r56.0<1>:f       {F@4}
        mul (16|M0)              r60.0<1>:f    r87.2<0;1,0>:f    r60.0<1;1,0>:f   {Compacted,F@3}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r2.0<1;0>:f       r36.0<1>:f       {F@3}
(W)     mov (2|M0)               r58.0<1>:ud   r121.6<1;1,0>:ud                
        mad (16|M0)              r56.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r60.0<1>:f       {F@2}
// Block read: a row's 32 low-nibble words (two per lane).
(W)     send.ugm (1|M0)          r34      r58     null:0  0x0            0x0240E580           {A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        sync.nop                             null                             {Compacted,$10.src}
(W)     addc (1|M0)              r58.0<1>:ud   r121.0<0;1,0>:ud  0x80:ud              {AccWrEn,F@1}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     mov (1|M0)               r121.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r121.6<2>:d   r58.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r121.7<2>:ud  r121.0<0;1,0>:ud  r87.1<0;1,0>:ud  {I@2}
        add (16|M0)              a0.0<1>:uw    r94.0<1;1,0>:uw   0xD40:uw              {A@1}
(W)     mov (2|M0)               r58.0<1>:ud   r121.6<1;1,0>:ud                 {I@2}
(W)     mov (1|M0)               r87.1<1>:f    r124.0<0;1,0>:hf                 {$6.dst}
        sync.nop                             null                             {Compacted,I@1}
// Block read: a row's 16 top-bit words (one per lane).
(W)     send.ugm (1|M0)          r106     r58     null:0  0x0            0x0220D580           {$11} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        shr (16|M0)              r82.0<1>:ud   r34.0<1;1,0>:ud   8:w               {$10.dst}
        shr (16|M0)              r78.0<1>:ud   r34.0<1;1,0>:ud   24:w              
        shr (16|M0)              r80.0<1>:ud   r34.0<1;1,0>:ud   16:w              
        shr (16|M0)              r70.0<1>:ud   r34.0<1;1,0>:ud   4:w              
        shr (16|M0)              r68.0<1>:ud   r34.0<1;1,0>:ud   12:w              
        shr (16|M0)              r66.0<1>:ud   r34.0<1;1,0>:ud   20:w              
        mov (16|M0)              r84.0<1>:d    r[a0.0]<1,0>:d                   {$11.dst}
        shr (16|M0)              r76.0<1>:ud   r84.0<1;1,0>:ud   8:w               {I@1}
        shr (16|M0)              r72.0<1>:ud   r84.0<1;1,0>:ud   24:w              
        shr (16|M0)              r74.0<1>:ud   r84.0<1;1,0>:ud   16:w              
        shr (16|M0)              r88.0<1>:ud   r84.0<1;1,0>:ud   r52.0<1;1,0>:d  
        shr (16|M0)              r62.0<1>:ud   r76.0<1;1,0>:ud   r52.0<1;1,0>:d   {I@4}
        shr (16|M0)              r58.0<1>:ud   r72.0<1;1,0>:ud   r52.0<1;1,0>:d   {I@4}
        shr (16|M0)              r60.0<1>:ud   r74.0<1;1,0>:ud   r52.0<1;1,0>:d   {I@4}
        shl (16|M0)              r88.0<1>:d    r88.0<1;1,0>:d    4:w               {Compacted,I@4}
        shl (16|M0)              r62.0<1>:d    r62.0<1;1,0>:d    4:w               {Compacted,I@4}
        shl (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    4:w               {Compacted,I@4}
        shl (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    4:w               {Compacted,I@4}
        and (16|M0)              r88.0<1>:d    r88.0<1;1,0>:d    48:w               {Compacted,I@4}
        and (16|M0)              r62.0<1>:d    r62.0<1;1,0>:d    48:w               {Compacted,I@4}
        and (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    48:w               {Compacted,I@4}
        shr (16|M0)              r64.0<1>:ud   r34.0<1;1,0>:ud   28:w              
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        and (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    48:w               {Compacted,I@6}
        bfn.0xF8 (16|M0)         r88.0<1>:ud   r34.0<1;0>:ud     r87.0<0;0>:ud     r88.0<1>:ud      {I@6} // s0&s1|s2
        add (16|M0)              a0.0<1>:uw    r99.0<1;1,0>:uw   0xF40:uw              {A@1}
        bfn.0xF8 (16|M0)         r34.0<1>:ud   r82.0<1;0>:ud     r87.0<0;0>:ud     r62.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (16|M0)         r62.0<1>:ud   r78.0<1;0>:ud     r87.0<0;0>:ud     r58.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (16|M0)         r60.0<1>:ud   r80.0<1;0>:ud     r87.0<0;0>:ud     r60.0<1>:ud      {I@5} // s0&s1|s2
        add (16|M0)              r62.0<1>:d    r62.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mov (16|M0)              r58.0<1>:d    r[a0.0]<1,0>:d                   {$7.dst}
        add (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (16|M0)              r62.0<1>:f    r62.0<1;1,0>:d                   {Compacted,I@3}
        add (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    -32:w               {Compacted}
        mov (16|M0)              r60.0<1>:f    r60.0<1;1,0>:d                   {Compacted,I@2}
        mul (16|M0)              acc0.0<1>:f   r32.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,F@2}
        add (16|M0)              r78.0<1>:d    r88.0<1;1,0>:d    -32:w               {Compacted}
        shr (16|M0)              r58.0<1>:ud   r58.0<1;1,0>:ud   r50.0<1;1,0>:d  
        mov (16|M0)              r34.0<1>:f    r34.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r60.0<1>:f       {F@3}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        shr (16|M0)              r32.0<1>:ud   r74.0<1;1,0>:ud   r48.0<1;1,0>:d   {F@3}
        mov (16|M0)              r78.0<1>:f    r78.0<1;1,0>:d                   {Compacted,I@4}
        mov (16|M0)              r58.0<1>:f    r58.0<4;1,0>:b                   {I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r34.0<1>:f       {F@4}
        add (16|M0)              a0.0<1>:uw    r97.0<1;1,0>:uw   0xF40:uw              {A@1}
        shr (16|M0)              r34.0<1>:ud   r72.0<1;1,0>:ud   r48.0<1;1,0>:d   {F@1}
        shl (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted,I@3}
        mul (16|M0)              r58.0<1>:f    r87.1<0;1,0>:f    r58.0<1;1,0>:f   {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r78.0<1>:f      
        shr (16|M0)              r30.0<1>:ud   r76.0<1;1,0>:ud   r48.0<1;1,0>:d  
        shl (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    4:w               {Compacted,I@3}
        and (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    48:w               {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   r54.0<1;0>:f      acc0.0<1;0>:f     r58.0<1>:f       {Compacted,F@2}
        shr (16|M0)              r28.0<1>:ud   r84.0<1;1,0>:ud   r48.0<1;1,0>:d  
        shl (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    4:w               {Compacted,I@4}
        bfn.0xEA (16|M0)         r34.0<1>:ud   r64.0<1;0>:ud     r34.0<1;0>:ud     r87.4<0>:ud      {I@4} // s0|s1&s2
        mov (16|M0)              r54.0<1>:d    r[a0.0]<1,0>:d                   {F@1}
        bfn.0xF8 (16|M0)         r32.0<1>:ud   r66.0<1;0>:ud     r87.0<0;0>:ud     r32.0<1>:ud      {I@5} // s0&s1|s2
        shl (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted,I@5}
        and (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    48:w               {Compacted,I@5}
        add (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    -32:w               {Compacted,I@5}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        add (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    -32:w               {Compacted,I@5}
        and (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (16|M0)         r30.0<1>:ud   r68.0<1;0>:ud     r87.0<0;0>:ud     r30.0<1>:ud      {I@5} // s0&s1|s2
        mov (16|M0)              r34.0<1>:f    r34.0<1;1,0>:d                   {Compacted,I@5}
        add (16|M0)              a0.0<1>:uw    r95.0<1;1,0>:uw   0xD40:uw              {A@1}
        mov (16|M0)              r32.0<1>:f    r32.0<1;1,0>:d                   {Compacted,I@4}
        bfn.0xF8 (16|M0)         r28.0<1>:ud   r70.0<1;0>:ud     r87.0<0;0>:ud     r28.0<1>:ud      {I@3} // s0&s1|s2
        add (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mul (16|M0)              acc2.0<1>:f   r24.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,F@2}
        shr (16|M0)              r54.0<1>:ud   r54.0<1;1,0>:ud   r50.0<1;1,0>:d  
        mov (16|M0)              r66.0<1>:d    r[a0.0]<1,0>:d                  
        add (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (16|M0)              r30.0<1>:f    r30.0<1;1,0>:d                   {Compacted,I@4}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r22.0<1;0>:f      r32.0<1>:f       {F@3}
        mov (16|M0)              r54.0<1>:f    r54.0<4;1,0>:b                   {I@3}
        mov (16|M0)              r28.0<1>:f    r28.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r30.0<1>:f       {F@4}
        shr (16|M0)              r34.0<1>:ud   r66.0<1;1,0>:ud   24:w              
        mul (16|M0)              r54.0<1>:f    r87.1<0;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@3}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r28.0<1>:f       {F@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r54.0<1>:f       {F@2}
        shr (16|M0)              r20.0<1>:ud   r34.0<1;1,0>:ud   r52.0<1;1,0>:d   {I@1}
        shr (16|M0)              r54.0<1>:ud   r66.0<1;1,0>:ud   16:w               {F@1}
        shr (16|M0)              r58.0<1>:ud   r66.0<1;1,0>:ud   8:w              
        shl (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,I@3}
        shr (16|M0)              r22.0<1>:ud   r54.0<1;1,0>:ud   r52.0<1;1,0>:d   {I@3}
        shr (16|M0)              r60.0<1>:ud   r36.0<1;1,0>:ud   24:w              
        shr (16|M0)              r68.0<1>:ud   r66.0<1;1,0>:ud   r52.0<1;1,0>:d  
        shr (16|M0)              r24.0<1>:ud   r58.0<1;1,0>:ud   r52.0<1;1,0>:d   {I@5}
        and (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    48:w               {Compacted,I@5}
        shl (16|M0)              r22.0<1>:d    r22.0<1;1,0>:d    4:w               {Compacted,I@5}
        shr (16|M0)              r62.0<1>:ud   r36.0<1;1,0>:ud   16:w              
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        shl (16|M0)              r68.0<1>:d    r68.0<1;1,0>:d    4:w               {Compacted,I@6}
        shl (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    4:w               {Compacted,I@6}
        bfn.0xF8 (16|M0)         r20.0<1>:ud   r60.0<1;0>:ud     r87.0<0;0>:ud     r20.0<1>:ud      {I@6} // s0&s1|s2
        and (16|M0)              r22.0<1>:d    r22.0<1;1,0>:d    48:w               {Compacted,I@6}
        add (16|M0)              a0.0<1>:uw    r98.0<1;1,0>:uw   0xF40:uw              {A@1}
        shr (16|M0)              r64.0<1>:ud   r36.0<1;1,0>:ud   8:w              
        and (16|M0)              r68.0<1>:d    r68.0<1;1,0>:d    48:w               {Compacted,I@6}
        and (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    48:w               {Compacted,I@6}
        add (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    -32:w               {Compacted,I@6}
        bfn.0xF8 (16|M0)         r22.0<1>:ud   r62.0<1;0>:ud     r87.0<0;0>:ud     r22.0<1>:ud      {I@6} // s0&s1|s2
        shr (16|M0)              r32.0<1>:ud   r36.0<1;1,0>:ud   4:w              
        shr (16|M0)              r30.0<1>:ud   r36.0<1;1,0>:ud   12:w              
        shr (16|M0)              r28.0<1>:ud   r36.0<1;1,0>:ud   20:w              
        shr (16|M0)              r26.0<1>:ud   r36.0<1;1,0>:ud   28:w              
        bfn.0xF8 (16|M0)         r68.0<1>:ud   r36.0<1;0>:ud     r87.0<0;0>:ud     r68.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (16|M0)         r24.0<1>:ud   r64.0<1;0>:ud     r87.0<0;0>:ud     r24.0<1>:ud      {I@7} // s0&s1|s2
        mov (16|M0)              r20.0<1>:f    r20.0<1;1,0>:d                   {Compacted,I@7}
        add (16|M0)              r22.0<1>:d    r22.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (16|M0)              r36.0<1>:d    r[a0.0]<1,0>:d                  
        add (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mul (16|M0)              acc2.0<1>:f   r16.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,F@1}
        mov (16|M0)              r22.0<1>:f    r22.0<1;1,0>:d                   {Compacted,I@3}
        add (16|M0)              r60.0<1>:d    r68.0<1;1,0>:d    -32:w               {Compacted}
        shr (16|M0)              r36.0<1>:ud   r36.0<1;1,0>:ud   r50.0<1;1,0>:d   {I@3}
        mov (16|M0)              r24.0<1>:f    r24.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r22.0<1>:f       {F@2}
        mov (16|M0)              r60.0<1>:f    r60.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r36.0<1>:f    r36.0<4;1,0>:b                   {I@1}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:f      r24.0<1>:f       {F@4}
        mul (16|M0)              r36.0<1>:f    r87.1<0;1,0>:f    r36.0<1;1,0>:f   {Compacted,F@2}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r60.0<1>:f      
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        shr (16|M0)              r16.0<1>:ud   r54.0<1;1,0>:ud   r48.0<1;1,0>:d  
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r36.0<1>:f       {F@2}
        add (16|M0)              a0.0<1>:uw    r96.0<1;1,0>:uw   0xF40:uw              {A@1}
        shr (16|M0)              r18.0<1>:ud   r34.0<1;1,0>:ud   r48.0<1;1,0>:d  
        shr (16|M0)              r14.0<1>:ud   r58.0<1;1,0>:ud   r48.0<1;1,0>:d  
        shl (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    4:w               {Compacted,I@4}
        shl (16|M0)              r18.0<1>:d    r18.0<1;1,0>:d    4:w               {Compacted,I@3}
        shr (16|M0)              r12.0<1>:ud   r66.0<1;1,0>:ud   r48.0<1;1,0>:d  
        mov (16|M0)              r20.0<1>:d    r[a0.0]<1,0>:d                  
        shl (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    4:w               {Compacted,I@5}
        and (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xEA (16|M0)         r18.0<1>:ud   r26.0<1;0>:ud     r18.0<1;0>:ud     r87.4<0>:ud      {I@5} // s0|s1&s2
        shl (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@5}
        and (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (16|M0)         r16.0<1>:ud   r28.0<1;0>:ud     r87.0<0;0>:ud     r16.0<1>:ud      {I@4} // s0&s1|s2
        add (16|M0)              r18.0<1>:d    r18.0<1;1,0>:d    -32:w               {Compacted,I@4}
        and (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@4}
        bfn.0xF8 (16|M0)         r14.0<1>:ud   r30.0<1;0>:ud     r87.0<0;0>:ud     r14.0<1>:ud      {I@4} // s0&s1|s2
        add (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (16|M0)              r18.0<1>:f    r18.0<1;1,0>:d                   {Compacted,I@4}
        bfn.0xF8 (16|M0)         r12.0<1>:ud   r32.0<1;0>:ud     r87.0<0;0>:ud     r12.0<1>:ud      {I@3} // s0&s1|s2
        add (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (16|M0)              r16.0<1>:f    r16.0<1;1,0>:d                   {Compacted,I@3}
        mul (16|M0)              acc2.0<1>:f   r8.0<1;1,0>:f     r18.0<1;1,0>:f   {Compacted,F@2}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   r50.0<1;1,0>:d  
        add (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (16|M0)              r14.0<1>:f    r14.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r16.0<1>:f       {F@3}
        mov (16|M0)              r20.0<1>:f    r20.0<4;1,0>:b                   {I@2}
        mov (16|M0)              r12.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r4.0<1;0>:f       r14.0<1>:f       {F@4}
        mul (16|M0)              r20.0<1>:f    r87.1<0;1,0>:f    r20.0<1;1,0>:f   {Compacted,F@3}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r2.0<1;0>:f       r12.0<1>:f       {F@3}
        mad (16|M0)              r54.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r20.0<1>:f       {F@2}
// Next block.
(f0.1)  goto.b (16|M0)                       L6976                  L1080                
// Sum each row's lanes; lane 0 stores the rows below n.
L6976:
        join (16|M0)                         L7504                                
L6992:
(W)     mov (16|M0)              r2.0<1>:ud    0x0:ud                              {F@2}
        mov (16|M0)              r2.0<1>:ud    r56.0<1;1,0>:ud                 
(W)     add (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,I@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r120.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r87.0<1>:ud   r2.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r87.0<1>:f    r2.0<1;1,0>:f     r87.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r87.4<1>:f    r87.0<0;1,0>:f    r87.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r87.5<1>:f    r87.1<0;1,0>:f    r87.3<0;1,0>:f  
(W)     add (1|M0)               r4.0<1>:f     r87.4<0;1,0>:f    r87.5<0;1,0>:f   {F@1}
(~f0.0) goto (16|M0)                         L7232                  L7232                
L7144:
(W)     shl (1|M0)               r87.0<1>:d    r87.6<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r3.1<1>:ud    r87.6<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r87.0<0;1,0>:ud   r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r121.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r2.1<2>:ud    r121.0<0;0>:ud    r3.1<0;0>:ud      r1.5<0>:ud       {I@1}
// Store y[first].
(W)     send.ugm (1|M0)          null     r2      r4:1    0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7232:
        join (16|M0)                         L7504                                
L7248:
(W)     mov (16|M0)              r2.0<1>:ud    0x0:ud                              {$12.src}
        mov (16|M0)              r2.0<1>:ud    r54.0<1;1,0>:ud                 
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r121.4<0;1,0>:ud  r1.7<0;1,0>:ud  
(W)     add (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r121.0<1>:ud  r2.4<1;1,0>:ud                   {F@1}
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r120.0<1;1,0>:w   0:w              
(W)     add (4|M0)               r121.0<1>:f   r2.0<1;1,0>:f     r121.0<1;1,0>:f  {I@2}
(W)     add (1|M0)               r121.5<1>:f   r121.0<0;1,0>:f   r121.2<0;1,0>:f  {F@1}
(W)     add (1|M0)               r121.6<1>:f   r121.1<0;1,0>:f   r121.3<0;1,0>:f 
(W)     add (1|M0)               r4.0<1>:f     r121.5<0;1,0>:f   r121.6<0;1,0>:f  {F@1}
(~f0.0) goto (16|M0)                         L7504                  L7504                
L7416:
(W)     shl (1|M0)               r121.0<1>:d   r121.4<0;1,0>:d   2:w               {Compacted}
(W)     shr (1|M0)               r2.1<1>:ud    r121.4<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r121.0<0;1,0>:ud  r1.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r2.1<2>:ud    r2.0<0;0>:ud      r2.1<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     mov (1|M0)               r2.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@1}
// Store y[first + 1].
(W)     send.ugm (1|M0)          null     r2      r4:1    0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7504:
        join (16|M0)                         L7520                                
L7520:
(W)     mov (8|M0)               r112.0<1>:f   r86.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L7544:
(W)     mov (16|M0)              null<1>:ud    0x94516DDA:ud                             
(W)     mov (16|M0)              null<1>:ud    0x490A6584:ud                             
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
