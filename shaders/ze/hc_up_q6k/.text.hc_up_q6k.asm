// hc_up_q6k(x, weights, y, n): y = W x for a Q6_K matrix one block wide. SIMD16; 16 rows per thread,
// two rows per iteration. Baseline hc_up_q6k.cl. r66-r97 hold the lane's 16 activations for all rows.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r62.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r62.1<0;1,0>:d    7:w               {Compacted,A@1}
(W)     shl (1|M0)               r2.1<1>:d     r62.8<0;1,0>:ub   4:w              
(W)     add (1|M0)               r63.0<1>:d    r2.0<0;1,0>:d     r2.1<0;1,0>:d    {Compacted,I@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r63.0<0;1,0>:ud   r1.6<0;1,0>:ud   {I@1}
(~f0.1) goto (16|M0)                         L6656                  L6656                
L160:
(W)     mov (8|M0)               r64.0<1>:w    0x76543210:v                              
(W)     add (1|M0)               r63.1<1>:d    r1.6<0;1,0>:d     -1:w              
(W)     add (8|M0)               r64.8<1>:w    r64.0<1;1,0>:w    8:w               {I@2}
(W)     mov (1|M0)               r63.2<1>:f    r1.2<0;1,0>:f                   
        mov (16|M0)              r2.0<1>:d     r64.0<1;1,0>:uw                  {I@1}
        shl (16|M0)              r4.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (16|M0)              r6.0<1>:ud    r2.0<1;1,0>:ud    3:w              
        and (16|M0)              r8.0<1>:d     r4.0<1;1,0>:d     28:w               {Compacted,I@2}
        shl (16|M0)              r12.0<1>:d    r6.0<1;1,0>:d     7:w               {Compacted,I@2}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        or (16|M0)               r14.0<1>:d    r10.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@1}
        addc (8|M0)              r16.0<1>:ud   r1.0<0;1,0>:ud    r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        shl (16|M0)              r100.0<1>:d   r6.0<1;1,0>:d     1:w               {Compacted}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r1.0<0;1,0>:ud    r15.0<1;1,0>:ud  {AccWrEn}
        shr (16|M0)              r36.0<1>:ud   r8.0<1;1,0>:ud    4:w              
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r19.0<1>:ud   r1.0<0;1,0>:ud    0x100:ud              {AccWrEn}
        add (16|M0)              r104.0<1>:d   r100.0<1;1,0>:d   4:w               {Compacted,I@6}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r19.0<0;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r10.1<1>:ud   r21.0<0;1,0>:ud   r1.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r19.0<0;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn}
        add (16|M0)              r38.0<1>:d    r100.0<1;1,0>:d   12:w               {Compacted}
        mov (8|M8)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r1.0<0;1,0>:ud    0x200:ud              {AccWrEn}
        add (8|M0)               r40.1<2>:ud   r18.0<1;1,0>:ud   r1.1<0;1,0>:ud  
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r5.0<0;1,0>:ud    r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r19.0<1>:ud   r10.0<0;1,0>:ud   r1.1<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r5.0<0;1,0>:ud    r15.0<1;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r9.0<1>:d     7:w                              
        mov (8|M8)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r1.0<0;1,0>:ud    0x300:ud              {AccWrEn}
(W)     mov (1|M0)               r9.1<1>:d     8:w                              
(W)     mov (1|M0)               r25.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r11.0<0;1,0>:ud   r14.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r19.1<1>:ud   r25.0<0;1,0>:ud   r1.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r11.0<0;1,0>:ud   r15.0<1;1,0>:ud  {AccWrEn}
        add (8|M8)               r42.1<2>:ud   r20.0<1;1,0>:ud   r1.1<0;1,0>:ud  
        mov (8|M8)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r44.1<2>:ud   r24.0<1;1,0>:ud   r10.1<0;1,0>:ud 
        add (8|M8)               r46.1<2>:ud   r4.0<1;1,0>:ud    r10.1<0;1,0>:ud 
        mov (8|M0)               r40.0<2>:d    r16.0<1;1,0>:d                  
        add (8|M0)               r48.1<2>:ud   r26.0<1;1,0>:ud   r19.0<0;1,0>:ud  {Compacted}
        add (8|M8)               r50.1<2>:ud   r28.0<1;1,0>:ud   r19.0<0;1,0>:ud  {Compacted}
        add (8|M0)               r5.1<2>:ud    r32.0<1;1,0>:ud   r19.1<0;1,0>:ud  {I@7}
        mov (8|M8)               r42.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r44.0<2>:d    r22.0<1;1,0>:d                  
        add (8|M8)               r7.1<2>:ud    r34.0<1;1,0>:ud   r19.1<0;1,0>:ud  {I@7}
        mov (8|M8)               r46.0<2>:d    r23.0<1;1,0>:d                  
        mov (8|M0)               r48.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r50.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r5.0<2>:d     r30.0<1;1,0>:d                  
        mov (8|M8)               r7.0<2>:d     r31.0<1;1,0>:d                  
// Load four of the lane's activations.
        send.ugm (16|M0)         r66      r40     null:0  0x0            0x08803580           {A@7,$0} // wr:4+0, rd:8; load.ugm.d32x4.a64
// Load four of the lane's activations.
        send.ugm (16|M0)         r74      r44     null:0  0x0            0x08803580           {A@5,$1} // wr:4+0, rd:8; load.ugm.d32x4.a64
// Load four of the lane's activations.
        send.ugm (16|M0)         r82      r48     null:0  0x0            0x08803580           {A@3,$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
// Load four of the lane's activations.
        send.ugm (16|M0)         r90      r5      null:0  0x0            0x08803580           {A@1,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        and (16|M0)              r98.0<1>:d    r2.0<1;1,0>:d     7:w               {Compacted}
        or (16|M0)               r102.0<1>:d   r36.0<1;1,0>:d    r100.0<1;1,0>:d  {Compacted}
        or (16|M0)               r106.0<1>:d   r36.0<1;1,0>:d    r104.0<1;1,0>:d  {Compacted}
        or (16|M0)               r112.0<1>:d   r38.0<1;1,0>:d    r36.0<1;1,0>:d   {Compacted}
        bfn.0xF8 (16|M0)         r108.0<1>:ud  r2.0<1;0>:ud      r9.0<0;0>:ud      r9.1<0>:ud       // s0&s1|s2
        bfn.0xFE (16|M0)         r110.0<1>:ud  r100.0<1;0>:ud    r36.0<1;0>:ud     r9.1<0>:ud       // s0|s1|s2
(W)     mov (1|M0)               r63.3<1>:f    r1.3<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r63.4<1>:f    r1.4<0;1,0>:f                   
(W)     mov (1|M0)               r63.5<1>:f    r1.5<0;1,0>:f                   
(W)     mov (1|M0)               r63.6<1>:d    48:w                              
(W)     mov (1|M0)               r63.7<1>:d    15:w                              
(W)     mov (1|M0)               r65.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r65.1<1>:d    1:w                              
(W)     mov (1|M0)               r65.2<1>:d    0:w                              
// Loop over the rows, two at a time.
L1120:
(W)     or (1|M0)                r65.3<1>:d    r63.0<0;1,0>:d    r65.2<0;1,0>:d   {I@1}
        shl (16|M0)              r12.0<1>:uw   r98.0<2;1,0>:uw   0x2:uw              {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r2.0<1>:ud    r65.3<0;1,0>:ud   r63.1<0;1,0>:ud  {I@2}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xD4:uw              {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.0<0;1,0>:ud    0xD4:ud              {AccWrEn}
        add (16|M0)              a0.0<1>:uw    r12.0<1;1,0>:uw   0xE40:uw              {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r65.3<0;1,0>:ud   r1.6<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$3.src}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r63.2<0;1,0>:ud  {AccWrEn,A@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$4.src}
(W)     addc (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    0xD0:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r5.1<1>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r63.3<0>:ud      {A@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r5.0<0;1,0>:ud    0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r2.0<2>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.2<2>:d     r9.0<0;1,0>:d                    {I@2}
(W)     add (1|M0)               r2.3<2>:ud    r10.0<0;1,0>:ud   r5.1<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r2.1<2>:f     r5.1<0;1,0>:f                    {Compacted}
(W)     mov (2|M0)               r4.0<1>:ud    r2.2<1;1,0>:ud                   {I@1}
(W)     addc (1|M0)              r11.0<1>:ud   r5.0<0;1,0>:ud    0xC0:ud              {AccWrEn}
// Block read: a row's 16 top-bit words (one per lane).
(W)     send.ugm (1|M0)          r114     r4      null:0  0x0            0x0220D580           {A@2,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r3.0<1>:f     r2.0<1;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
// Block read: a row's 32 low-nibble words (two per lane).
(W)     send.ugm (1|M0)          r17      r3      null:0  0x0            0x0240E580           {$6} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r6.0<2>:f     r11.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r13.0<0;1,0>:ud   r5.1<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r14.0<2>:f    r7.0<0;1,0>:f                    {Compacted}
// One load of the row's 16 int8 scales (same address on every lane).
(W)     send.ugm (1|M0)          r116     r6      null:0  0x0            0x0210B580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     add (1|M0)               r14.1<2>:ud   r8.0<0;1,0>:ud    r5.1<0;1,0>:ud  
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:w     r64.0<1;1,0>:w    0:w              
// Load the row's f16 block scale d.
(W)     send.ugm (1|M0)          r16      r14     null:0  0x0            0x04100B80           {A@1,$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (16|M0)              r22.0<1>:d    r[a0.0]<1,0>:d                   {$5.dst}
        shr (16|M0)              r26.0<1>:ud   r22.0<1;1,0>:ud   24:w               {I@1}
        shr (16|M0)              r8.0<1>:ud    r22.0<1;1,0>:ud   16:w              
        shr (16|M0)              r10.0<1>:ud   r26.0<1;1,0>:ud   r100.0<1;1,0>:d  {I@2}
        shr (16|M0)              r24.0<1>:ud   r22.0<1;1,0>:ud   8:w              
        shr (16|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    r100.0<1;1,0>:d  {I@3}
        shl (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$7.src}
        shr (16|M0)              r6.0<1>:ud    r17.0<1;1,0>:ud   24:w               {$6.dst}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        shr (16|M0)              r30.0<1>:ud   r24.0<1;1,0>:ud   r100.0<1;1,0>:d  {I@5}
        shl (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@5}
        and (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@5}
        add (16|M0)              a0.0<1>:uw    r102.0<2;1,0>:uw  0xE80:uw              {A@1}
        shr (16|M0)              r4.0<1>:ud    r17.0<1;1,0>:ud   16:w              
        shl (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    4:w               {Compacted,I@5}
        and (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@5}
        sync.nop                             null                             {Compacted,$1.src}
        bfn.0xF8 (16|M0)         r44.0<1>:ud   r6.0<1;0>:ud      r63.7<0;0>:ud     r10.0<1>:ud      {I@5} // s0&s1|s2
        shr (16|M0)              r2.0<1>:ud    r17.0<1;1,0>:ud   8:w              
        mov (16|M0)              r21.0<1>:b    r[a0.0]<1,0>:b                   {$7.dst}
        and (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    48:w               {Compacted,I@5}
        sync.nop                             null                             {Compacted,$0.src}
        bfn.0xF8 (16|M0)         r42.0<1>:ud   r4.0<1;0>:ud      r63.7<0;0>:ud     r12.0<1>:ud      {I@5} // s0&s1|s2
        add (16|M0)              r46.0<1>:d    r44.0<1;1,0>:d    -32:w               {Compacted,I@5}
        bfn.0xF8 (16|M0)         r40.0<1>:ud   r2.0<1;0>:ud      r63.7<0;0>:ud     r30.0<1>:ud      {I@3} // s0&s1|s2
        sync.nop                             null                             {Compacted,$2.src}
        add (16|M0)              r48.0<1>:d    r42.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (16|M0)              r50.0<1>:f    r46.0<1;1,0>:d                   {Compacted,I@3}
        shr (16|M0)              r28.0<1>:ud   r22.0<1;1,0>:ud   r100.0<1;1,0>:d 
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        add (16|M0)              r52.0<1>:d    r40.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (16|M0)              r54.0<1>:f    r48.0<1;1,0>:d                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (16|M0)              acc0.0<1>:f   r72.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,F@2}
        add (16|M0)              a0.0<1>:uw    r106.0<2;1,0>:uw  0xE80:uw              {A@1}
        shl (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted,I@4}
        mov (16|M0)              r10.0<1>:f    r52.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r54.0<1>:f       {F@3}
        shr (16|M0)              r56.0<1>:ud   r22.0<1;1,0>:ud   r104.0<1;1,0>:d 
        shr (16|M0)              r2.0<1>:ud    r8.0<1;1,0>:ud    r104.0<1;1,0>:d 
        shr (16|M0)              r30.0<1>:ud   r26.0<1;1,0>:ud   r104.0<1;1,0>:d 
        and (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@4}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r10.0<1>:f       {F@2}
        mov (16|M0)              r12.0<1>:b    r[a0.0]<1,0>:b                  
        shr (16|M0)              r36.0<1>:ud   r17.0<1;1,0>:ud   28:w              
        mov (16|M0)              r4.0<4>:ub    r21.0<1;1,0>:ub                 
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@6}
        shl (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    4:w               {Compacted,I@6}
        bfn.0xF8 (16|M0)         r38.0<1>:ud   r17.0<1;0>:ud     r63.7<0;0>:ud     r28.0<1>:ud      {I@6} // s0&s1|s2
        shl (16|M0)              r13.0<1>:uw   r108.0<2;1,0>:uw  0x2:uw              {Compacted}
        shr (16|M0)              r28.0<1>:ud   r24.0<1;1,0>:ud   r104.0<1;1,0>:d 
        shr (16|M0)              r34.0<1>:ud   r17.0<1;1,0>:ud   20:w              
(W)     mov (1|M0)               r42.0<1>:f    r16.0<0;1,0>:hf                  {$8.dst}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        mov (16|M0)              r40.0<1>:f    r4.0<4;1,0>:b                    {I@7}
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     48:w               {Compacted,I@7}
        bfn.0xEA (16|M0)         r10.0<1>:ud   r36.0<1;0>:ud     r30.0<1;0>:ud     r63.6<0>:ud      {A@3} // s0|s1&s2
        add (16|M0)              r6.0<1>:d     r38.0<1;1,0>:d    -32:w               {Compacted,I@7}
        shl (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted,I@6}
        add (16|M0)              a0.0<1>:uw    r13.0<1;1,0>:uw   0xE40:uw              {A@1}
        shr (16|M0)              r32.0<1>:ud   r17.0<1;1,0>:ud   12:w              
        shl (16|M0)              r56.0<1>:d    r56.0<1;1,0>:d    4:w               {Compacted}
        mul (16|M0)              r24.0<1>:f    r42.0<0;1,0>:f    r40.0<1;1,0>:f   {Compacted,F@1}
        mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:d                    {Compacted,I@5}
        and (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@4}
        add (16|M0)              r40.0<1>:d    r10.0<1;1,0>:d    -32:w               {Compacted,F@2}
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r34.0<1;0>:ud     r63.7<0;0>:ud     r2.0<1>:ud       {F@1} // s0&s1|s2
        shr (16|M0)              r14.0<1>:ud   r17.0<1;1,0>:ud   4:w              
        mov (16|M0)              r36.0<1>:d    r[a0.0]<1,0>:d                  
        and (16|M0)              r56.0<1>:d    r56.0<1;1,0>:d    48:w               {Compacted,I@6}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r8.0<1>:f       
        bfn.0xF8 (16|M0)         r44.0<1>:ud   r32.0<1;0>:ud     r63.7<0;0>:ud     r28.0<1>:ud      {I@6} // s0&s1|s2
        add (16|M0)              r46.0<1>:d    r6.0<1;1,0>:d     -32:w               {Compacted,I@5}
        mov (16|M0)              r8.0<1>:f     r40.0<1;1,0>:d                   {Compacted}
        bfn.0xF8 (16|M0)         r38.0<1>:ud   r14.0<1;0>:ud     r63.7<0;0>:ud     r56.0<1>:ud      {I@3} // s0&s1|s2
        add (16|M0)              r22.0<1>:d    r44.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (16|M0)              r48.0<1>:f    r46.0<1;1,0>:d                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (16|M0)              acc2.0<1>:f   r80.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@2}
        mad (16|M0)              acc0.0<1>:f   r65.0<0;0>:f      acc0.0<1;0>:f     r24.0<1>:f       {Compacted}
        add (16|M0)              r14.0<1>:d    r38.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r78.0<1;0>:f      r48.0<1>:f       {F@3}
        mov (16|M0)              r26.0<1>:f    r22.0<1;1,0>:d                   {Compacted,I@2}
        shr (16|M0)              r38.0<1>:ud   r36.0<1;1,0>:ud   24:w              
        shr (16|M0)              r8.0<1>:ud    r36.0<1;1,0>:ud   16:w               {F@4}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r76.0<1;0>:f      r26.0<1>:f       {F@1}
        shr (16|M0)              r2.0<1>:ud    r38.0<1;1,0>:ud   r100.0<1;1,0>:d  {I@2}
        mov (16|M0)              r24.0<4>:ub   r12.0<1;1,0>:ub                 
        mov (16|M0)              r6.0<1>:f     r14.0<1;1,0>:d                   {Compacted}
        shr (16|M0)              r22.0<1>:ud   r36.0<1;1,0>:ud   8:w              
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@3}
        shr (16|M0)              r14.0<1>:ud   r8.0<1;1,0>:ud    r100.0<1;1,0>:d  {F@1}
        mov (16|M0)              r28.0<1>:f    r24.0<4;1,0>:b                   {I@4}
        mad (16|M0)              r32.0<1>:f    acc2.0<1;0>:f     r74.0<1;0>:f      r6.0<1>:f       
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     48:w               {Compacted,I@2}
        shl (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    4:w               {Compacted,I@2}
        shr (16|M0)              r24.0<1>:ud   r22.0<1;1,0>:ud   r100.0<1;1,0>:d  {F@2}
        shr (16|M0)              r10.0<1>:ud   r19.0<1;1,0>:ud   24:w              
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        shr (16|M0)              r40.0<1>:ud   r36.0<1;1,0>:ud   r100.0<1;1,0>:d 
        mul (16|M0)              acc2.0<1>:f   r42.0<0;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        shr (16|M0)              r6.0<1>:ud    r19.0<1;1,0>:ud   16:w               {F@2}
        and (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    48:w               {Compacted,I@6}
        shl (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    4:w               {Compacted,I@6}
        bfn.0xF8 (16|M0)         r48.0<1>:ud   r10.0<1;0>:ud     r63.7<0;0>:ud     r2.0<1>:ud       {I@6} // s0&s1|s2
        add (16|M0)              a0.0<1>:uw    r110.0<2;1,0>:uw  0xE80:uw              {A@1}
        shl (16|M0)              r40.0<1>:d    r40.0<1;1,0>:d    4:w               {Compacted,I@6}
        mad (16|M0)              r34.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r32.0<1>:f      
        bfn.0xF8 (16|M0)         r46.0<1>:ud   r6.0<1;0>:ud      r63.7<0;0>:ud     r14.0<1>:ud      {I@5} // s0&s1|s2
        and (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    48:w               {Compacted,I@5}
        add (16|M0)              r50.0<1>:d    r48.0<1;1,0>:d    -32:w               {Compacted,I@5}
        shr (16|M0)              r4.0<1>:ud    r19.0<1;1,0>:ud   8:w              
        and (16|M0)              r40.0<1>:d    r40.0<1;1,0>:d    48:w               {Compacted,I@5}
        mov (16|M0)              r16.0<1>:b    r[a0.0]<1,0>:b                  
        add (16|M0)              r52.0<1>:d    r46.0<1;1,0>:d    -32:w               {Compacted,I@6}
        mov (16|M0)              r54.0<1>:f    r50.0<1;1,0>:d                   {Compacted,I@5}
        bfn.0xF8 (16|M0)         r44.0<1>:ud   r4.0<1;0>:ud      r63.7<0;0>:ud     r24.0<1>:ud      {I@4} // s0&s1|s2
        shr (16|M0)              r26.0<1>:ud   r19.0<1;1,0>:ud   12:w              
        shr (16|M0)              r12.0<1>:ud   r19.0<1;1,0>:ud   4:w              
        shr (16|M0)              r28.0<1>:ud   r19.0<1;1,0>:ud   20:w               {F@3}
        shr (16|M0)              r30.0<1>:ud   r19.0<1;1,0>:ud   28:w              
        bfn.0xF8 (16|M0)         r32.0<1>:ud   r19.0<1;0>:ud     r63.7<0;0>:ud     r40.0<1>:ud      {A@2} // s0&s1|s2
        mov (16|M0)              r58.0<1>:f    r52.0<1;1,0>:d                   {Compacted,I@7}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (16|M0)              acc2.0<1>:f   r88.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@2}
        add (16|M0)              r56.0<1>:d    r44.0<1;1,0>:d    -32:w               {Compacted,I@6}
        shr (16|M0)              r4.0<1>:ud    r8.0<1;1,0>:ud    r104.0<1;1,0>:d 
        shr (16|M0)              r18.0<1>:ud   r38.0<1;1,0>:ud   r104.0<1;1,0>:d 
        mov (16|M0)              r6.0<4>:ub    r16.0<1;1,0>:ub                 
        shr (16|M0)              r40.0<1>:ud   r22.0<1;1,0>:ud   r104.0<1;1,0>:d 
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r86.0<1;0>:f      r58.0<1>:f       {F@2}
        mov (16|M0)              r10.0<1>:f    r56.0<1;1,0>:d                   {Compacted,I@5}
        shl (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@4}
        shl (16|M0)              r18.0<1>:d    r18.0<1;1,0>:d    4:w               {Compacted,I@4}
        shr (16|M0)              r60.0<1>:ud   r36.0<1;1,0>:ud   r104.0<1;1,0>:d 
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        add (16|M0)              r2.0<1>:d     r32.0<1;1,0>:d    -32:w               {Compacted}
        mov (16|M0)              r20.0<1>:f    r6.0<4;1,0>:b                    {I@7}
        shl (16|M0)              r40.0<1>:d    r40.0<1;1,0>:d    4:w               {Compacted,I@6}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r84.0<1;0>:f      r10.0<1>:f       {F@2}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@6}
        add (16|M0)              a0.0<1>:uw    r112.0<2;1,0>:uw  0xE80:uw              {A@1}
        bfn.0xEA (16|M0)         r10.0<1>:ud   r30.0<1;0>:ud     r18.0<1;0>:ud     r63.6<0>:ud      {A@1} // s0|s1&s2
        shl (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    4:w               {Compacted,I@7}
        mov (16|M0)              r22.0<1>:f    r2.0<1;1,0>:d                    {Compacted,I@6}
        mul (16|M0)              r24.0<1>:f    r42.0<0;1,0>:f    r20.0<1;1,0>:f   {Compacted}
        and (16|M0)              r40.0<1>:d    r40.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (16|M0)         r2.0<1>:ud    r28.0<1;0>:ud     r63.7<0;0>:ud     r4.0<1>:ud       {A@2} // s0&s1|s2
        add (16|M0)              r20.0<1>:d    r10.0<1;1,0>:d    -32:w               {Compacted,A@1}
        mov (16|M0)              r14.0<1>:b    r[a0.0]<1,0>:b                  
        and (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    48:w               {Compacted,I@5}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r82.0<1;0>:f      r22.0<1>:f      
        bfn.0xF8 (16|M0)         r36.0<1>:ud   r26.0<1;0>:ud     r63.7<0;0>:ud     r40.0<1>:ud      {I@5} // s0&s1|s2
        add (16|M0)              r38.0<1>:d    r2.0<1;1,0>:d     -32:w               {Compacted,I@5}
        mov (16|M0)              r8.0<1>:f     r20.0<1;1,0>:d                   {Compacted,I@5}
        bfn.0xF8 (16|M0)         r32.0<1>:ud   r12.0<1;0>:ud     r63.7<0;0>:ud     r60.0<1>:ud      {I@3} // s0&s1|s2
        add (16|M0)              r22.0<1>:d    r36.0<1;1,0>:d    -32:w               {Compacted,A@2}
        mov (16|M0)              r44.0<1>:f    r38.0<1;1,0>:d                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (16|M0)              acc0.0<1>:f   r96.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@2}
        mad (16|M0)              acc2.0<1>:f   r34.0<1;0>:f      acc2.0<1;0>:f     r24.0<1>:f       {Compacted}
        add (16|M0)              r12.0<1>:d    r32.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:f      r44.0<1>:f       {F@3}
        mov (16|M0)              r15.0<4>:ub   r14.0<1;1,0>:ub                 
        mov (16|M0)              r24.0<1>:f    r22.0<1;1,0>:d                   {Compacted,I@3}
        mov (16|M0)              r26.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r18.0<1>:f    r15.0<4;1,0>:b                   {I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r24.0<1>:f       {F@3}
        mul (16|M0)              r2.0<1>:f     r42.0<0;1,0>:f    r18.0<1;1,0>:f   {Compacted,F@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r26.0<1>:f      
(W)     mov (16|M0)              r28.0<1>:f    0.0:f                               {Compacted}
        mad (16|M0)              r28.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r2.0<1>:f        {F@3}
(W)     add (8|M0)               r17.0<1>:f    r28.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,F@1}
(W)     mov (4|M0)               r14.0<1>:ud   r17.4<1;1,0>:ud                  {F@1}
(W)     add (4|M0)               r22.0<1>:f    r17.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r8.0<1>:f     r22.0<0;1,0>:f    r22.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r8.1<1>:f     r22.1<0;1,0>:f    r22.3<0;1,0>:f  
(W)     add (1|M0)               r118.0<1>:f   r8.0<0;1,0>:f     r8.1<0;1,0>:f    {Compacted,F@1}
(~f1.1) goto (16|M0)                         L3864                  L3864                
L3776:
(W)     shl (1|M0)               r2.0<1>:d     r65.3<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r2.1<1>:ud    r65.3<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r63.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r2.1<0;0>:ud      r63.5<0>:ud      {I@1}
// Lane 0 stores the row's sum.
(W)     send.ugm (1|M0)          null     r6      r118:1  0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L3864:
        join (16|M0)                         L6656                                
L3880:
(W)     bfn.0xFE (1|M0)          r65.5<1>:ud   r65.2<0;0>:ud     r65.1<0;0>:ud     r63.0<0>:ud      // s0|s1|s2
        shl (16|M0)              r12.0<1>:uw   r98.0<2;1,0>:uw   0x2:uw              {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r2.0<1>:ud    r65.5<0;1,0>:ud   r63.1<0;1,0>:ud  {I@2}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xD4:uw              {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.0<0;1,0>:ud    0xD4:ud              {AccWrEn}
        add (16|M0)              a0.0<1>:uw    r12.0<1;1,0>:uw   0xF00:uw              {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r65.5<0;1,0>:ud   r1.6<0;1,0>:ud  
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r63.2<0;1,0>:ud  {AccWrEn,I@2}
(W)     or (1|M0)                r65.4<1>:d    r65.2<0;1,0>:d    1:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$9.src}
(W)     addc (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    0xD0:ud              {AccWrEn,I@3}
(W)     add3 (1|M0)              r5.1<1>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r63.3<0>:ud      {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r5.0<0;1,0>:ud    0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r2.0<2>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.2<2>:d     r9.0<0;1,0>:d                    {I@2}
(W)     add (1|M0)               r2.3<2>:ud    r10.0<0;1,0>:ud   r5.1<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r2.1<2>:f     r5.1<0;1,0>:f                    {Compacted}
(W)     mov (2|M0)               r4.0<1>:ud    r2.2<1;1,0>:ud                   {I@1}
(W)     addc (1|M0)              r11.0<1>:ud   r5.0<0;1,0>:ud    0xC0:ud              {AccWrEn}
// Block read: a row's 16 top-bit words (one per lane).
(W)     send.ugm (1|M0)          r120     r4      null:0  0x0            0x0220D580           {A@2,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r3.0<1>:f     r2.0<1;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
// Block read: a row's 32 low-nibble words (two per lane).
(W)     send.ugm (1|M0)          r17      r3      null:0  0x0            0x0240E580           {$11} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r6.0<2>:f     r11.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r13.0<0;1,0>:ud   r5.1<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r14.0<2>:f    r7.0<0;1,0>:f                    {Compacted}
// One load of the row's 16 int8 scales (same address on every lane).
(W)     send.ugm (1|M0)          r122     r6      null:0  0x0            0x0210B580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     add (1|M0)               r14.1<2>:ud   r8.0<0;1,0>:ud    r5.1<0;1,0>:ud  
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r64.0<1;1,0>:w    0:w              
// Load the row's f16 block scale d.
(W)     send.ugm (1|M0)          r16      r14     null:0  0x0            0x04100B80           {A@1,$13} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (16|M0)              r22.0<1>:d    r[a0.0]<1,0>:d                   {$10.dst}
        shr (16|M0)              r26.0<1>:ud   r22.0<1;1,0>:ud   24:w               {I@1}
        shr (16|M0)              r24.0<1>:ud   r22.0<1;1,0>:ud   16:w              
        shr (16|M0)              r30.0<1>:ud   r26.0<1;1,0>:ud   r100.0<1;1,0>:d  {I@2}
        shr (16|M0)              r8.0<1>:ud    r22.0<1;1,0>:ud   8:w              
        shr (16|M0)              r10.0<1>:ud   r24.0<1;1,0>:ud   r100.0<1;1,0>:d  {I@3}
        shl (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    4:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$12.src}
        shr (16|M0)              r6.0<1>:ud    r17.0<1;1,0>:ud   24:w               {$11.dst}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        shr (16|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    r100.0<1;1,0>:d  {I@5}
        shl (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,I@5}
        and (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    48:w               {Compacted,I@5}
        add (16|M0)              a0.0<1>:uw    r102.0<2;1,0>:uw  0xF40:uw              {A@1}
        shr (16|M0)              r4.0<1>:ud    r17.0<1;1,0>:ud   16:w              
        shl (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@5}
        and (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (16|M0)         r44.0<1>:ud   r6.0<1;0>:ud      r63.7<0;0>:ud     r30.0<1>:ud      {I@5} // s0&s1|s2
        shr (16|M0)              r2.0<1>:ud    r17.0<1;1,0>:ud   8:w              
        mov (16|M0)              r21.0<1>:b    r[a0.0]<1,0>:b                   {$12.dst}
        and (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (16|M0)         r42.0<1>:ud   r4.0<1;0>:ud      r63.7<0;0>:ud     r10.0<1>:ud      {I@5} // s0&s1|s2
        add (16|M0)              r46.0<1>:d    r44.0<1;1,0>:d    -32:w               {Compacted,I@5}
        bfn.0xF8 (16|M0)         r40.0<1>:ud   r2.0<1;0>:ud      r63.7<0;0>:ud     r12.0<1>:ud      {I@3} // s0&s1|s2
        add (16|M0)              r48.0<1>:d    r42.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (16|M0)              r50.0<1>:f    r46.0<1;1,0>:d                   {Compacted,I@3}
        shr (16|M0)              r28.0<1>:ud   r22.0<1;1,0>:ud   r100.0<1;1,0>:d 
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        add (16|M0)              r52.0<1>:d    r40.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (16|M0)              r54.0<1>:f    r48.0<1;1,0>:d                   {Compacted,I@4}
        mul (16|M0)              acc0.0<1>:f   r72.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,F@2}
        add (16|M0)              a0.0<1>:uw    r106.0<2;1,0>:uw  0xF40:uw              {A@1}
        shl (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted,I@4}
        mov (16|M0)              r10.0<1>:f    r52.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r54.0<1>:f       {F@3}
        shr (16|M0)              r56.0<1>:ud   r22.0<1;1,0>:ud   r104.0<1;1,0>:d 
        shr (16|M0)              r30.0<1>:ud   r26.0<1;1,0>:ud   r104.0<1;1,0>:d 
        shr (16|M0)              r2.0<1>:ud    r24.0<1;1,0>:ud   r104.0<1;1,0>:d 
        and (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@4}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r10.0<1>:f       {F@2}
        mov (16|M0)              r12.0<1>:b    r[a0.0]<1,0>:b                  
        shr (16|M0)              r36.0<1>:ud   r17.0<1;1,0>:ud   28:w              
        mov (16|M0)              r4.0<4>:ub    r21.0<1;1,0>:ub                 
        shl (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    4:w               {Compacted,I@6}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@6}
        bfn.0xF8 (16|M0)         r38.0<1>:ud   r17.0<1;0>:ud     r63.7<0;0>:ud     r28.0<1>:ud      {I@6} // s0&s1|s2
        shl (16|M0)              r13.0<1>:uw   r108.0<2;1,0>:uw  0x2:uw              {Compacted}
        shr (16|M0)              r28.0<1>:ud   r8.0<1;1,0>:ud    r104.0<1;1,0>:d 
        shr (16|M0)              r34.0<1>:ud   r17.0<1;1,0>:ud   20:w              
(W)     mov (1|M0)               r42.0<1>:f    r16.0<0;1,0>:hf                  {$13.dst}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        mov (16|M0)              r40.0<1>:f    r4.0<4;1,0>:b                    {I@7}
        bfn.0xEA (16|M0)         r10.0<1>:ud   r36.0<1;0>:ud     r30.0<1;0>:ud     r63.6<0>:ud      {A@3} // s0|s1&s2
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     48:w               {Compacted,I@7}
        add (16|M0)              r6.0<1>:d     r38.0<1;1,0>:d    -32:w               {Compacted,I@7}
        shl (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted,I@6}
        add (16|M0)              a0.0<1>:uw    r13.0<1;1,0>:uw   0xF00:uw              {A@1}
        shr (16|M0)              r32.0<1>:ud   r17.0<1;1,0>:ud   12:w              
        shl (16|M0)              r56.0<1>:d    r56.0<1;1,0>:d    4:w               {Compacted}
        mul (16|M0)              r24.0<1>:f    r42.0<0;1,0>:f    r40.0<1;1,0>:f   {Compacted,F@1}
        mov (16|M0)              r8.0<1>:f     r6.0<1;1,0>:d                    {Compacted,I@5}
        and (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@4}
        add (16|M0)              r40.0<1>:d    r10.0<1;1,0>:d    -32:w               {Compacted,F@2}
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r34.0<1;0>:ud     r63.7<0;0>:ud     r2.0<1>:ud       {F@1} // s0&s1|s2
        shr (16|M0)              r14.0<1>:ud   r17.0<1;1,0>:ud   4:w              
        mov (16|M0)              r36.0<1>:d    r[a0.0]<1,0>:d                  
        and (16|M0)              r56.0<1>:d    r56.0<1;1,0>:d    48:w               {Compacted,I@6}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r8.0<1>:f       
        bfn.0xF8 (16|M0)         r44.0<1>:ud   r32.0<1;0>:ud     r63.7<0;0>:ud     r28.0<1>:ud      {I@6} // s0&s1|s2
        add (16|M0)              r46.0<1>:d    r6.0<1;1,0>:d     -32:w               {Compacted,I@5}
        mov (16|M0)              r8.0<1>:f     r40.0<1;1,0>:d                   {Compacted}
        bfn.0xF8 (16|M0)         r38.0<1>:ud   r14.0<1;0>:ud     r63.7<0;0>:ud     r56.0<1>:ud      {I@3} // s0&s1|s2
        add (16|M0)              r22.0<1>:d    r44.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (16|M0)              r48.0<1>:f    r46.0<1;1,0>:d                   {Compacted,I@3}
        mul (16|M0)              acc2.0<1>:f   r80.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@2}
        mad (16|M0)              acc0.0<1>:f   r65.0<0;0>:f      acc0.0<1;0>:f     r24.0<1>:f       {Compacted}
        add (16|M0)              r14.0<1>:d    r38.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r78.0<1;0>:f      r48.0<1>:f       {F@3}
        mov (16|M0)              r26.0<1>:f    r22.0<1;1,0>:d                   {Compacted,I@2}
        shr (16|M0)              r38.0<1>:ud   r36.0<1;1,0>:ud   24:w              
        shr (16|M0)              r8.0<1>:ud    r36.0<1;1,0>:ud   16:w               {F@4}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r76.0<1;0>:f      r26.0<1>:f       {F@1}
        shr (16|M0)              r2.0<1>:ud    r38.0<1;1,0>:ud   r100.0<1;1,0>:d  {I@2}
        mov (16|M0)              r24.0<4>:ub   r12.0<1;1,0>:ub                 
        mov (16|M0)              r6.0<1>:f     r14.0<1;1,0>:d                   {Compacted}
        shr (16|M0)              r22.0<1>:ud   r36.0<1;1,0>:ud   8:w              
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@3}
        shr (16|M0)              r14.0<1>:ud   r8.0<1;1,0>:ud    r100.0<1;1,0>:d  {F@1}
        mov (16|M0)              r28.0<1>:f    r24.0<4;1,0>:b                   {I@4}
        mad (16|M0)              r32.0<1>:f    acc2.0<1;0>:f     r74.0<1;0>:f      r6.0<1>:f       
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     48:w               {Compacted,I@2}
        shl (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    4:w               {Compacted,I@2}
        shr (16|M0)              r24.0<1>:ud   r22.0<1;1,0>:ud   r100.0<1;1,0>:d  {F@2}
        shr (16|M0)              r10.0<1>:ud   r19.0<1;1,0>:ud   24:w              
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        shr (16|M0)              r40.0<1>:ud   r36.0<1;1,0>:ud   r100.0<1;1,0>:d 
        mul (16|M0)              acc2.0<1>:f   r42.0<0;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        shr (16|M0)              r6.0<1>:ud    r19.0<1;1,0>:ud   16:w               {F@2}
        and (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    48:w               {Compacted,I@6}
        shl (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    4:w               {Compacted,I@6}
        bfn.0xF8 (16|M0)         r48.0<1>:ud   r10.0<1;0>:ud     r63.7<0;0>:ud     r2.0<1>:ud       {I@6} // s0&s1|s2
        add (16|M0)              a0.0<1>:uw    r110.0<2;1,0>:uw  0xF40:uw              {A@1}
        shl (16|M0)              r40.0<1>:d    r40.0<1;1,0>:d    4:w               {Compacted,I@6}
        mad (16|M0)              r34.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r32.0<1>:f      
        bfn.0xF8 (16|M0)         r46.0<1>:ud   r6.0<1;0>:ud      r63.7<0;0>:ud     r14.0<1>:ud      {I@5} // s0&s1|s2
        and (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    48:w               {Compacted,I@5}
        add (16|M0)              r50.0<1>:d    r48.0<1;1,0>:d    -32:w               {Compacted,I@5}
        shr (16|M0)              r4.0<1>:ud    r19.0<1;1,0>:ud   8:w              
        and (16|M0)              r40.0<1>:d    r40.0<1;1,0>:d    48:w               {Compacted,I@5}
        mov (16|M0)              r16.0<1>:b    r[a0.0]<1,0>:b                  
        add (16|M0)              r52.0<1>:d    r46.0<1;1,0>:d    -32:w               {Compacted,I@6}
        mov (16|M0)              r54.0<1>:f    r50.0<1;1,0>:d                   {Compacted,I@5}
        bfn.0xF8 (16|M0)         r44.0<1>:ud   r4.0<1;0>:ud      r63.7<0;0>:ud     r24.0<1>:ud      {I@4} // s0&s1|s2
        shr (16|M0)              r26.0<1>:ud   r19.0<1;1,0>:ud   12:w              
        shr (16|M0)              r12.0<1>:ud   r19.0<1;1,0>:ud   4:w              
        shr (16|M0)              r28.0<1>:ud   r19.0<1;1,0>:ud   20:w               {F@3}
        shr (16|M0)              r30.0<1>:ud   r19.0<1;1,0>:ud   28:w              
        bfn.0xF8 (16|M0)         r32.0<1>:ud   r19.0<1;0>:ud     r63.7<0;0>:ud     r40.0<1>:ud      {A@2} // s0&s1|s2
        mov (16|M0)              r58.0<1>:f    r52.0<1;1,0>:d                   {Compacted,I@7}
        mul (16|M0)              acc2.0<1>:f   r88.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@2}
        add (16|M0)              r56.0<1>:d    r44.0<1;1,0>:d    -32:w               {Compacted,I@6}
        shr (16|M0)              r4.0<1>:ud    r8.0<1;1,0>:ud    r104.0<1;1,0>:d 
        shr (16|M0)              r18.0<1>:ud   r38.0<1;1,0>:ud   r104.0<1;1,0>:d 
        mov (16|M0)              r6.0<4>:ub    r16.0<1;1,0>:ub                 
        shr (16|M0)              r40.0<1>:ud   r22.0<1;1,0>:ud   r104.0<1;1,0>:d 
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r86.0<1;0>:f      r58.0<1>:f       {F@2}
        mov (16|M0)              r10.0<1>:f    r56.0<1;1,0>:d                   {Compacted,I@5}
        shl (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@4}
        shl (16|M0)              r18.0<1>:d    r18.0<1;1,0>:d    4:w               {Compacted,I@4}
        shr (16|M0)              r60.0<1>:ud   r36.0<1;1,0>:ud   r104.0<1;1,0>:d 
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        add (16|M0)              r2.0<1>:d     r32.0<1;1,0>:d    -32:w               {Compacted}
        mov (16|M0)              r20.0<1>:f    r6.0<4;1,0>:b                    {I@7}
        shl (16|M0)              r40.0<1>:d    r40.0<1;1,0>:d    4:w               {Compacted,I@6}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r84.0<1;0>:f      r10.0<1>:f       {F@2}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@6}
        add (16|M0)              a0.0<1>:uw    r112.0<2;1,0>:uw  0xF40:uw              {A@1}
        bfn.0xEA (16|M0)         r10.0<1>:ud   r30.0<1;0>:ud     r18.0<1;0>:ud     r63.6<0>:ud      {A@1} // s0|s1&s2
        shl (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    4:w               {Compacted,I@7}
        mov (16|M0)              r22.0<1>:f    r2.0<1;1,0>:d                    {Compacted,I@6}
        mul (16|M0)              r24.0<1>:f    r42.0<0;1,0>:f    r20.0<1;1,0>:f   {Compacted}
        and (16|M0)              r40.0<1>:d    r40.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (16|M0)         r2.0<1>:ud    r28.0<1;0>:ud     r63.7<0;0>:ud     r4.0<1>:ud       {A@2} // s0&s1|s2
        add (16|M0)              r20.0<1>:d    r10.0<1;1,0>:d    -32:w               {Compacted,A@1}
        mov (16|M0)              r14.0<1>:b    r[a0.0]<1,0>:b                  
        and (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    48:w               {Compacted,I@5}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r82.0<1;0>:f      r22.0<1>:f      
        bfn.0xF8 (16|M0)         r36.0<1>:ud   r26.0<1;0>:ud     r63.7<0;0>:ud     r40.0<1>:ud      {I@5} // s0&s1|s2
        add (16|M0)              r38.0<1>:d    r2.0<1;1,0>:d     -32:w               {Compacted,I@5}
        mov (16|M0)              r8.0<1>:f     r20.0<1;1,0>:d                   {Compacted,I@5}
        bfn.0xF8 (16|M0)         r32.0<1>:ud   r12.0<1;0>:ud     r63.7<0;0>:ud     r60.0<1>:ud      {I@3} // s0&s1|s2
        add (16|M0)              r22.0<1>:d    r36.0<1;1,0>:d    -32:w               {Compacted,A@2}
        mov (16|M0)              r44.0<1>:f    r38.0<1;1,0>:d                   {Compacted,I@3}
        mul (16|M0)              acc0.0<1>:f   r96.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@2}
        mad (16|M0)              acc2.0<1>:f   r34.0<1;0>:f      acc2.0<1;0>:f     r24.0<1>:f       {Compacted}
        add (16|M0)              r12.0<1>:d    r32.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:f      r44.0<1>:f       {F@3}
        mov (16|M0)              r15.0<4>:ub   r14.0<1;1,0>:ub                 
        mov (16|M0)              r24.0<1>:f    r22.0<1;1,0>:d                   {Compacted,I@3}
        mov (16|M0)              r26.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r18.0<1>:f    r15.0<4;1,0>:b                   {I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r24.0<1>:f       {F@3}
        mul (16|M0)              r2.0<1>:f     r42.0<0;1,0>:f    r18.0<1;1,0>:f   {Compacted,F@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r26.0<1>:f      
(W)     mov (16|M0)              r28.0<1>:f    0.0:f                               {Compacted}
        mad (16|M0)              r28.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r2.0<1>:f        {F@3}
(W)     add (8|M0)               r17.0<1>:f    r28.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,F@1}
(W)     mov (4|M0)               r14.0<1>:ud   r17.4<1;1,0>:ud                  {F@1}
(W)     add (4|M0)               r22.0<1>:f    r17.0<1;1,0>:f    r14.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r8.0<1>:f     r22.0<0;1,0>:f    r22.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r8.1<1>:f     r22.1<0;1,0>:f    r22.3<0;1,0>:f  
(W)     add (1|M0)               r124.0<1>:f   r8.0<0;1,0>:f     r8.1<0;1,0>:f    {Compacted,F@1}
(~f1.0) goto (16|M0)                         L6576                  L6576                
L6488:
(W)     shl (1|M0)               r2.0<1>:d     r65.5<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r2.1<1>:ud    r65.5<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r63.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r2.1<0;0>:ud      r63.5<0>:ud      {I@1}
// Lane 0 stores the row's sum.
(W)     send.ugm (1|M0)          null     r6      r124:1  0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6576:
        join (16|M0)                         L6656                                
L6592:
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r65.4<0;1,0>:ud   0xF:uw             
(~f0.0) goto (16|M0)                         L6656                  L6656                
L6624:
(W)     add (1|M0)               r65.2<1>:d    r65.2<0;1,0>:d    2:w              
// Next pair of rows.
(W)     jmpi                                 L1120                                
L6656:
        join (16|M0)                         L6672                                
L6672:
(W)     mov (8|M0)               r127.0<1>:f   r62.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6696:
(W)     mov (16|M0)              null<1>:ud    0xD0C76346:ud                             
(W)     mov (16|M0)              null<1>:ud    0xF626CE1F:ud                             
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
