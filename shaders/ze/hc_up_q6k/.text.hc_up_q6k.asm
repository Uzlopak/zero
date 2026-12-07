// hc_up_q6k(x, weights, y, n): y = W x for a Q6_K matrix one block of 256 wide (blocks padded to 212
// bytes: 128 low-nibble bytes, 64 top-bit-pair bytes, 16 int8 scales, f16 d). 16 rows per thread,
// two per loop pass. SIMD16, eight threads per group; baseline hc_up_q6k.cl.
// Registers: r1 arguments (r1.0 x, r1.2 weights, r1.4 y, r1.6 n); r59.0 first row; r59.1 n - 1;
// r60 lane ids; r61.2 row offset r; r94/r96/r102 bit shifts and byte offsets of the lane's parts;
// r98/r100 offsets of the lane's top-bit word and scales; r62-r93 the 16 values of x per lane,
// loaded once; per pass r30/r40 low words, r38/r42 top words, r22/r23 d, r32/r14/r18/r2 scales.
// first = (group*8 + thread)*16; threads past n end at once.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r58.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r58.1<0;1,0>:d    7:w               {Compacted,A@1}
(W)     shl (1|M0)               r2.1<1>:d     r58.8<0;1,0>:ub   4:w              
(W)     add (1|M0)               r59.0<1>:d    r2.0<0;1,0>:d     r2.1<0;1,0>:d    {Compacted,I@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r59.0<0;1,0>:ud   r1.6<0;1,0>:ud   {I@1}
(~f0.1) goto (16|M0)                         L7136                  L7136                
// Lane layout: part = lane/8, at = 4*(lane%8), and the addresses of its x values.
L144:
(W)     mov (8|M0)               r60.0<1>:w    0x76543210:v                              
(W)     add (1|M0)               r59.1<1>:d    r1.6<0;1,0>:d     -1:w              
(W)     add (8|M0)               r60.8<1>:w    r60.0<1;1,0>:w    8:w               {I@2}
(W)     mov (1|M0)               r59.2<1>:f    r1.2<0;1,0>:f                   
        shl (16|M0)              r2.0<1>:d     r60.0<1;1,0>:uw   2:w               {I@1}
        shr (16|M0)              r4.0<1>:ud    r60.0<1;1,0>:uw   3:w              
        and (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     28:w               {Compacted,I@2}
        shl (16|M0)              r10.0<1>:d    r4.0<1;1,0>:d     7:w               {Compacted,I@2}
        shl (16|M0)              r8.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@2}
        or (16|M0)               r12.0<1>:d    r8.0<1;1,0>:d     r10.0<1;1,0>:d   {Compacted,I@1}
        addc (8|M0)              r14.0<1>:ud   r1.0<0;1,0>:ud    r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        shl (16|M0)              r94.0<1>:d    r4.0<1;1,0>:d     1:w               {Compacted}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r1.0<0;1,0>:ud    r13.0<1;1,0>:ud  {AccWrEn}
        shr (16|M0)              r34.0<1>:ud   r6.0<1;1,0>:ud    4:w              
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r17.0<1>:ud   r1.0<0;1,0>:ud    0x100:ud              {AccWrEn}
        add (8|M0)               r36.1<2>:ud   r16.0<1;1,0>:ud   r1.1<0;1,0>:ud   {I@5}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r17.0<0;1,0>:ud   r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r8.1<1>:ud    r19.0<0;1,0>:ud   r1.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r17.0<0;1,0>:ud   r13.0<1;1,0>:ud  {AccWrEn}
        add (8|M8)               r38.1<2>:ud   r18.0<1;1,0>:ud   r1.1<0;1,0>:ud  
        mov (8|M8)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r1.0<0;1,0>:ud    0x200:ud              {AccWrEn}
        mov (8|M0)               r36.0<2>:d    r14.0<1;1,0>:d                  
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r3.0<0;1,0>:ud    r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r17.0<1>:ud   r8.0<0;1,0>:ud    r1.1<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r3.0<0;1,0>:ud    r13.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r40.1<2>:ud   r22.0<1;1,0>:ud   r8.1<0;1,0>:ud  
        mov (8|M8)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r1.0<0;1,0>:ud    0x300:ud              {AccWrEn}
        mov (8|M8)               r38.0<2>:d    r15.0<1;1,0>:d                  
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r28.0<1>:ud   r9.0<0;1,0>:ud    r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r17.1<1>:ud   r23.0<0;1,0>:ud   r1.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r9.0<0;1,0>:ud    r13.0<1;1,0>:ud  {AccWrEn}
        add (8|M8)               r42.1<2>:ud   r2.0<1;1,0>:ud    r8.1<0;1,0>:ud  
        mov (8|M8)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r44.1<2>:ud   r24.0<1;1,0>:ud   r17.0<0;1,0>:ud  {Compacted}
        mov (8|M0)               r40.0<2>:d    r20.0<1;1,0>:d                  
        add (8|M8)               r46.1<2>:ud   r26.0<1;1,0>:ud   r17.0<0;1,0>:ud  {Compacted}
        add (8|M0)               r48.1<2>:ud   r30.0<1;1,0>:ud   r17.1<0;1,0>:ud  {I@7}
        mov (8|M8)               r42.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r44.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M8)               r50.1<2>:ud   r32.0<1;1,0>:ud   r17.1<0;1,0>:ud  {I@7}
        mov (8|M8)               r46.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r48.0<2>:d    r28.0<1;1,0>:d                  
        mov (8|M8)               r50.0<2>:d    r29.0<1;1,0>:d                  
// x at half 0, parts p: four floats per lane.
        send.ugm (16|M0)         r62      r36     null:0  0x0            0x08803580           {$0} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x at half 0, parts p + 2.
        send.ugm (16|M0)         r70      r40     null:0  0x0            0x08803580           {A@6,$1} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x at half 1, parts p.
        send.ugm (16|M0)         r78      r44     null:0  0x0            0x08803580           {A@3,$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x at half 1, parts p + 2.
        send.ugm (16|M0)         r86      r48     null:0  0x0            0x08803580           {A@1,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        add (16|M0)              r98.0<1>:d    r6.0<1;1,0>:d     128:w               {Compacted}
        add (16|M0)              r96.0<1>:d    r94.0<1;1,0>:d    4:w               {Compacted}
        add (16|M0)              r102.0<1>:d   r94.0<1;1,0>:d    8:w               {Compacted}
        add (16|M0)              r100.0<1>:d   r34.0<1;1,0>:d    192:w               {Compacted}
(W)     mov (1|M0)               r59.3<1>:f    r1.3<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r59.4<1>:f    r1.4<0;1,0>:f                   
(W)     mov (1|M0)               r59.5<1>:f    r1.5<0;1,0>:f                   
(W)     mov (1|M0)               r59.6<1>:d    48:w                              
(W)     mov (1|M0)               r59.7<1>:d    15:w                              
(W)     mov (1|M0)               r61.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r61.1<1>:d    1:w                              
(W)     mov (1|M0)               r61.2<1>:d    0:w                              
// Row loop, unrolled by two: first row of the pass, clamped to n - 1.
L1016:
(W)     or (1|M0)                r61.3<1>:d    r59.0<0;1,0>:d    r61.2<0;1,0>:d   {I@1}
(W)     sel (1|M0)    (lt)f0.0   r2.0<1>:ud    r61.3<0;1,0>:ud   r59.1<0;1,0>:ud  {I@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r61.3<0;1,0>:ud   r1.6<0;1,0>:ud  
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xD4:uw              {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.0<0;1,0>:ud    0xD4:ud              {AccWrEn}
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:w     r60.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r59.2<0;1,0>:ud  {AccWrEn,A@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$4.src}
(W)     addc (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    0xD0:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r5.1<1>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r59.3<0>:ud      {A@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r5.0<0;1,0>:ud    r98.0<1;1,0>:ud  {AccWrEn,Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r5.0<0;1,0>:d                   
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r5.1<0;1,0>:ud   {I@4}
        addc (8|M8)              r11.0<1>:ud   r5.0<0;1,0>:ud    r99.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r24.0<2>:d    r10.0<1;1,0>:d                   {I@4}
        add (8|M8)               r13.0<1>:ud   acc0.0<1;1,0>:ud  r5.1<0;1,0>:ud  
        mov (8|M8)               r26.0<2>:d    r11.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r24.1<2>:d    r12.0<1;1,0>:d                  
        addc (8|M0)              r14.0<1>:ud   r5.0<0;1,0>:ud    r100.0<1;1,0>:ud {AccWrEn,Compacted}
        mov (8|M8)               r26.1<2>:d    r13.0<1;1,0>:d                   {I@4}
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r5.1<0;1,0>:ud  
// Load this lane's top-bit word, first half of the block.
        send.ugm (16|M0)         r30      r24     null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M8)              r15.0<1>:ud   r5.0<0;1,0>:ud    r101.0<1;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r7.3<2>:d     r5.1<0;1,0>:d                   
        add (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud  r5.1<0;1,0>:ud  
        addc (8|M0)              r18.0<1>:ud   r14.0<1;1,0>:ud   r94.0<1;1,0>:ud  {AccWrEn,Compacted}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@3}
        add (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r16.0<1;1,0>:ud 
        addc (8|M8)              r19.0<1>:ud   r15.0<1;1,0>:ud   r95.0<1;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$1.src}
// Block load of the 32 low-nibble words (128 bytes); the lane gets words lane and lane + 16.
(W)     send.ugm (1|M0)          r40      r9      null:0  0x0            0x0240E580           {A@3,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        add (8|M8)               r21.0<1>:ud   acc0.0<1;1,0>:ud  r17.0<1;1,0>:ud 
        addc (8|M0)              r2.0<1>:ud    r18.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
(W)     add (1|M0)               r24.1<2>:ud   r8.0<0;1,0>:ud    r5.1<0;1,0>:ud   {$5.src}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r19.0<1;1,0>:ud   0x4:ud              {AccWrEn,I@5}
(W)     mov (1|M0)               r24.0<2>:f    r7.0<0;1,0>:f                    {Compacted}
        mov (8|M8)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r10.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        mov (8|M0)               r25.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r11.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        add (8|M0)               r33.1<2>:ud   r28.0<1;1,0>:ud   r12.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r33.0<2>:d    r22.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$0.src}
        add (8|M8)               r35.1<2>:ud   r32.0<1;1,0>:ud   r13.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r35.0<2>:d    r23.0<1;1,0>:d                  
        mov (8|M0)               r25.1<2>:d    r20.0<1;1,0>:d                  
// Load this lane's top-bit word, second half.
        send.ugm (16|M0)         r38      r33     null:0  0x0            0x08200580           {A@2,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r27.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M8)               r27.1<2>:d    r21.0<1;1,0>:d                  
// Load d (f16) of the block.
(W)     send.ugm (1|M0)          r22      r24     null:0  0x0            0x04100B80           {A@1,$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load one int8 scale per lane.
        send.ugm (16|M0)         r32      r25     null:0  0x0            0x08200980           {A@1,$9} // wr:4+0, rd:2; load.ugm.d8u32.a64
        addc (8|M0)              r10.0<1>:ud   r14.0<1;1,0>:ud   r102.0<1;1,0>:ud {AccWrEn,Compacted}
        add (8|M0)               r34.1<2>:ud   r4.0<1;1,0>:ud    r20.0<1;1,0>:ud  {Compacted,$7.src}
        add (8|M8)               r36.1<2>:ud   r6.0<1;1,0>:ud    r21.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r34.0<2>:d    r2.0<1;1,0>:d                   
        mov (8|M8)               r36.0<2>:d    r3.0<1;1,0>:d                   
        add (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud  r16.0<1;1,0>:ud  {$2.src}
        addc (8|M8)              r11.0<1>:ud   r15.0<1;1,0>:ud   r103.0<1;1,0>:ud {AccWrEn}
// Load the next scale of each lane.
        send.ugm (16|M0)         r14      r34     null:0  0x0            0x08200980           {A@1,$10} // wr:4+0, rd:2; load.ugm.d8u32.a64
        add (8|M8)               r45.0<1>:ud   acc0.0<1;1,0>:ud  r17.0<1;1,0>:ud 
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
        mov (8|M0)               r46.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   0x4:ud              {AccWrEn}
        mov (8|M8)               r48.0<2>:d    r11.0<1;1,0>:d                   {$3.src}
        mov (8|M0)               r46.1<2>:d    r44.0<1;1,0>:d                  
        mov (8|M8)               r48.1<2>:d    r45.0<1;1,0>:d                   {I@7}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load the third scale.
        send.ugm (16|M0)         r18      r46     null:0  0x0            0x08200980           {A@2,$11} // wr:4+0, rd:2; load.ugm.d8u32.a64
        add (8|M0)               r23.1<2>:ud   r8.0<1;1,0>:ud    r44.0<1;1,0>:ud  {Compacted,$8.src}
        sync.nop                             null                             {Compacted,$9.src}
        add (8|M8)               r25.1<2>:ud   r16.0<1;1,0>:ud   r45.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r23.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r25.0<2>:d    r13.0<1;1,0>:d                  
        shr (16|M0)              r4.0<1>:ud    r30.0<1;1,0>:ud   24:w               {$5.dst}
// Load the fourth scale. Below: decode nibble 
        send.ugm (16|M0)         r2       r23     null:0  0x0            0x08200980           {A@2,$12} // wr:4+0, rd:2; load.ugm.d8u32.a64
        shr (16|M0)              r6.0<1>:ud    r30.0<1;1,0>:ud   16:w              
        shr (16|M0)              r20.0<1>:ud   r4.0<1;1,0>:ud    r94.0<1;1,0>:d   {I@2}
        shr (16|M0)              r10.0<1>:ud   r30.0<1;1,0>:ud   8:w              
        shr (16|M0)              r28.0<1>:ud   r6.0<1;1,0>:ud    r94.0<1;1,0>:d   {I@3}
        shl (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$10.src}
        shr (16|M0)              r36.0<1>:ud   r40.0<1;1,0>:ud   24:w               {$6.dst}
        shr (16|M0)              r8.0<1>:ud    r10.0<1;1,0>:ud   r94.0<1;1,0>:d   {I@4}
        shl (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted,I@4}
        and (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    48:w               {Compacted,I@4}
        shr (16|M0)              r44.0<1>:ud   r40.0<1;1,0>:ud   16:w              
        shr (16|M0)              r34.0<1>:ud   r4.0<1;1,0>:ud    r96.0<1;1,0>:d  
        shr (16|M0)              r16.0<1>:ud   r6.0<1;1,0>:ud    r96.0<1;1,0>:d  
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@6}
        and (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@6}
        bfn.0xF8 (16|M0)         r4.0<1>:ud    r36.0<1;0>:ud     r59.7<0;0>:ud     r20.0<1>:ud      {I@6} // s0&s1|s2
        shr (16|M0)              r12.0<1>:ud   r40.0<1;1,0>:ud   28:w              
        shr (16|M0)              r46.0<1>:ud   r40.0<1;1,0>:ud   8:w               {$11.src}
        shr (16|M0)              r24.0<1>:ud   r30.0<1;1,0>:ud   r94.0<1;1,0>:d   {$12.src}
        shr (16|M0)              r26.0<1>:ud   r10.0<1;1,0>:ud   r96.0<1;1,0>:d  
        shl (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    4:w               {Compacted,I@7}
        shl (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    4:w               {Compacted,I@7}
        and (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@7}
        bfn.0xF8 (16|M0)         r52.0<1>:ud   r44.0<1;0>:ud     r59.7<0;0>:ud     r28.0<1>:ud      {I@7} // s0&s1|s2
        add (16|M0)              r50.0<1>:d    r4.0<1;1,0>:d     -32:w               {Compacted,I@7}
        shr (16|M0)              r48.0<1>:ud   r40.0<1;1,0>:ud   20:w              
        shr (16|M0)              r6.0<1>:ud    r30.0<1;1,0>:ud   r96.0<1;1,0>:d  
        shl (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    4:w               {Compacted,I@7}
        shl (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    4:w               {Compacted,I@7}
        bfn.0xEA (16|M0)         r10.0<1>:ud   r12.0<1;0>:ud     r34.0<1;0>:ud     r59.6<0>:ud      {I@7} // s0|s1&s2
        and (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (16|M0)         r36.0<1>:ud   r46.0<1;0>:ud     r59.7<0;0>:ud     r8.0<1>:ud       {I@7} // s0&s1|s2
        add (16|M0)              r54.0<1>:d    r52.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (16|M0)              r4.0<1>:f     r50.0<1;1,0>:d                   {Compacted,I@7}
        shr (16|M0)              r20.0<1>:ud   r40.0<1;1,0>:ud   12:w              
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@7}
        and (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    48:w               {Compacted,I@7}
        and (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    48:w               {Compacted,I@7}
        add (16|M0)              r30.0<1>:d    r10.0<1;1,0>:d    -32:w               {Compacted,I@7}
        bfn.0xF8 (16|M0)         r12.0<1>:ud   r48.0<1;0>:ud     r59.7<0;0>:ud     r16.0<1>:ud      {I@7} // s0&s1|s2
        add (16|M0)              r44.0<1>:d    r36.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (16|M0)              r46.0<1>:f    r54.0<1;1,0>:d                   {Compacted,I@7}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (16|M0)              acc0.0<1>:f   r68.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@2}
        shr (16|M0)              r34.0<1>:ud   r40.0<1;1,0>:ud   4:w              
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted,I@7}
        bfn.0xF8 (16|M0)         r28.0<1>:ud   r40.0<1;0>:ud     r59.7<0;0>:ud     r24.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (16|M0)         r10.0<1>:ud   r20.0<1;0>:ud     r59.7<0;0>:ud     r26.0<1>:ud      {I@7} // s0&s1|s2
        mov (16|M0)              r8.0<1>:f     r30.0<1;1,0>:d                   {Compacted,I@7}
        add (16|M0)              r56.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,I@6}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r46.0<1>:f       {F@3}
        mov (16|M0)              r24.0<1>:f    r44.0<1;1,0>:d                   {Compacted,A@3}
        bfn.0xF8 (16|M0)         r52.0<1>:ud   r34.0<1;0>:ud     r59.7<0;0>:ud     r6.0<1>:ud       // s0&s1|s2
        add (16|M0)              r50.0<1>:d    r28.0<1;1,0>:d    -32:w               {Compacted}
        add (16|M0)              r16.0<1>:d    r10.0<1;1,0>:d    -32:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (16|M0)              acc2.0<1>:f   r76.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@3}
        mov (16|M0)              r48.0<1>:f    r56.0<1;1,0>:d                   {Compacted,I@4}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r24.0<1>:f       {F@3}
        sync.nop                             null                             {Compacted,$7.dst}
        shr (16|M0)              r24.0<1>:ud   r38.0<1;1,0>:ud   24:w               {F@1}
(W)     mov (1|M0)               r23.0<1>:f    r22.0<0;1,0>:hf                  {$8.dst}
        mov (16|M0)              r20.0<1>:f    r32.0<4;1,0>:b                   {$9.dst}
        add (16|M0)              r12.0<1>:d    r52.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (16|M0)              r26.0<1>:f    r50.0<1;1,0>:d                   {Compacted,I@4}
        mov (16|M0)              r28.0<1>:f    r16.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r74.0<1;0>:f      r48.0<1>:f      
        shr (16|M0)              r16.0<1>:ud   r38.0<1;1,0>:ud   16:w               {F@2}
        shr (16|M0)              r8.0<1>:ud    r24.0<1;1,0>:ud   r94.0<1;1,0>:d   {I@3}
        mov (16|M0)              r34.0<1>:f    r14.0<4;1,0>:b                   {$10.dst}
        mul (16|M0)              r10.0<1>:f    r23.0<0;1,0>:f    r20.0<1;1,0>:f   {Compacted}
        mov (16|M0)              r4.0<1>:f     r12.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r26.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r72.0<1;0>:f      r28.0<1>:f      
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@1}
        shr (16|M0)              r14.0<1>:ud   r16.0<1;1,0>:ud   r94.0<1;1,0>:d   {F@5}
        shr (16|M0)              r20.0<1>:ud   r38.0<1;1,0>:ud   8:w               {F@4}
        mul (16|M0)              r54.0<1>:f    r23.0<0;1,0>:f    r34.0<1;1,0>:f   {Compacted}
        shr (16|M0)              r12.0<1>:ud   r24.0<1;1,0>:ud   r96.0<1;1,0>:d   {F@4}
        mad (16|M0)              acc0.0<1>:f   r61.0<0;0>:f      acc0.0<1;0>:f     r10.0<1>:f       {Compacted}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r4.0<1>:f       
        shr (16|M0)              r6.0<1>:ud    r42.0<1;1,0>:ud   24:w              
        and (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@5}
        shl (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    4:w               {Compacted,I@5}
        shr (16|M0)              r26.0<1>:ud   r20.0<1;1,0>:ud   r94.0<1;1,0>:d   {A@5}
        shr (16|M0)              r10.0<1>:ud   r16.0<1;1,0>:ud   r96.0<1;1,0>:d   {F@2}
        shr (16|M0)              r28.0<1>:ud   r38.0<1;1,0>:ud   r94.0<1;1,0>:d  
        shr (16|M0)              r30.0<1>:ud   r20.0<1;1,0>:ud   r96.0<1;1,0>:d  
        shl (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@7}
        mad (16|M0)              r50.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r54.0<1>:f      
        shr (16|M0)              r4.0<1>:ud    r42.0<1;1,0>:ud   28:w               {F@2}
        bfn.0xF8 (16|M0)         r24.0<1>:ud   r6.0<1;0>:ud      r59.7<0;0>:ud     r8.0<1>:ud       {I@7} // s0&s1|s2
        and (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    48:w               {Compacted,I@7}
        shl (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    4:w               {Compacted,I@7}
        shl (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,I@7}
        shr (16|M0)              r32.0<1>:ud   r42.0<1;1,0>:ud   16:w              
        shr (16|M0)              r36.0<1>:ud   r42.0<1;1,0>:ud   20:w              
        shr (16|M0)              r34.0<1>:ud   r42.0<1;1,0>:ud   8:w              
        shr (16|M0)              r16.0<1>:ud   r38.0<1;1,0>:ud   r96.0<1;1,0>:d  
        shl (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted}
        shl (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    4:w               {Compacted}
        bfn.0xEA (16|M0)         r20.0<1>:ud   r4.0<1;0>:ud      r12.0<1;0>:ud     r59.6<0>:ud      {I@7} // s0|s1&s2
        add (16|M0)              r44.0<1>:d    r24.0<1;1,0>:d    -32:w               {Compacted,I@7}
        and (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    48:w               {Compacted,I@7}
        and (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (16|M0)         r46.0<1>:ud   r32.0<1;0>:ud     r59.7<0;0>:ud     r14.0<1>:ud      {I@7} // s0&s1|s2
        shr (16|M0)              r6.0<1>:ud    r42.0<1;1,0>:ud   12:w              
        shl (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    4:w               {Compacted,I@7}
        and (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@7}
        and (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    48:w               {Compacted,I@7}
        add (16|M0)              r8.0<1>:d     r20.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (16|M0)              r24.0<1>:f    r44.0<1;1,0>:d                   {Compacted,I@7}
        bfn.0xF8 (16|M0)         r38.0<1>:ud   r34.0<1;0>:ud     r59.7<0;0>:ud     r26.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (16|M0)         r4.0<1>:ud    r36.0<1;0>:ud     r59.7<0;0>:ud     r10.0<1>:ud      {I@7} // s0&s1|s2
        add (16|M0)              r48.0<1>:d    r46.0<1;1,0>:d    -32:w               {Compacted,I@7}
        shr (16|M0)              r12.0<1>:ud   r42.0<1;1,0>:ud   4:w              
        and (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (16|M0)         r14.0<1>:ud   r42.0<1;0>:ud     r59.7<0;0>:ud     r28.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (16|M0)         r20.0<1>:ud   r6.0<1;0>:ud      r59.7<0;0>:ud     r30.0<1>:ud      {I@7} // s0&s1|s2
        sync.nop                             null                             {Compacted,$2.dst}
        mul (16|M0)              acc2.0<1>:f   r84.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,F@1}
        add (16|M0)              r32.0<1>:d    r38.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (16|M0)              r26.0<1>:f    r8.0<1;1,0>:d                    {Compacted}
        add (16|M0)              r52.0<1>:d    r4.0<1;1,0>:d     -32:w               {Compacted,I@7}
        mov (16|M0)              r34.0<1>:f    r48.0<1;1,0>:d                   {Compacted,I@7}
        bfn.0xF8 (16|M0)         r46.0<1>:ud   r12.0<1;0>:ud     r59.7<0;0>:ud     r16.0<1>:ud      {I@5} // s0&s1|s2
        add (16|M0)              r44.0<1>:d    r14.0<1;1,0>:d    -32:w               {Compacted,I@5}
        add (16|M0)              r10.0<1>:d    r20.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mov (16|M0)              r28.0<1>:f    r32.0<1;1,0>:d                   {Compacted,I@5}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (16|M0)              acc0.0<1>:f   r92.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted,F@3}
        mov (16|M0)              r38.0<1>:f    r52.0<1;1,0>:d                   {Compacted,I@4}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r82.0<1;0>:f      r34.0<1>:f       {F@4}
        mov (16|M0)              r40.0<1>:f    r18.0<4;1,0>:b                   {$11.dst}
        add (16|M0)              r6.0<1>:d     r46.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (16|M0)              r4.0<1>:f     r44.0<1;1,0>:d                   {Compacted,I@3}
        mov (16|M0)              r30.0<1>:f    r10.0<1;1,0>:d                   {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r38.0<1>:f       {F@5}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r80.0<1;0>:f      r28.0<1>:f      
        mov (16|M0)              r16.0<1>:f    r2.0<4;1,0>:b                    {$12.dst}
        mul (16|M0)              r12.0<1>:f    r23.0<0;1,0>:f    r40.0<1;1,0>:f   {Compacted,F@6}
        mov (16|M0)              r32.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r30.0<1>:f       {F@6}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r78.0<1;0>:f      r4.0<1>:f       
        mul (16|M0)              r34.0<1>:f    r23.0<0;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@5}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r32.0<1>:f       {F@4}
        mad (16|M0)              acc2.0<1>:f   r50.0<1;0>:f      acc2.0<1;0>:f     r12.0<1>:f       {Compacted}
(W)     mov (16|M0)              r44.0<1>:f    0.0:f                               {Compacted}
        mad (16|M0)              r44.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r34.0<1>:f       {F@4}
(W)     add (8|M0)               r10.0<1>:f    r44.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,F@1}
(W)     mov (4|M0)               r11.0<1>:ud   r10.4<1;1,0>:ud                  {F@1}
(W)     add (4|M0)               r2.0<1>:f     r10.0<1;1,0>:f    r11.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r2.4<1>:f     r2.0<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f   
(W)     add (1|M0)               r104.0<1>:f   r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L4048                  L4048                
// Reduce over the lanes (above); lane 0 stores y for the pass's first row.
L3960:
(W)     shl (1|M0)               r2.0<1>:d     r61.3<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r2.1<1>:ud    r61.3<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r59.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r2.1<0;0>:ud      r59.5<0>:ud      {I@1}
// Store one dword.
(W)     send.ugm (1|M0)          null     r6      r104:1  0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4048:
        join (16|M0)                         L7136                                
// Second row of the pass: same loads and arithmetic.
L4064:
(W)     bfn.0xFE (1|M0)          r61.5<1>:ud   r61.2<0;0>:ud     r61.1<0;0>:ud     r59.0<0>:ud      // s0|s1|s2
(W)     or (1|M0)                r61.4<1>:d    r61.2<0;1,0>:d    1:w              
(W)     sel (1|M0)    (lt)f0.0   r2.0<1>:ud    r61.5<0;1,0>:ud   r59.1<0;1,0>:ud  {I@2}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r61.5<0;1,0>:ud   r1.6<0;1,0>:ud  
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xD4:uw              {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.0<0;1,0>:ud    0xD4:ud              {AccWrEn}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r60.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r59.2<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$13.src}
(W)     addc (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    0xD0:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r5.1<1>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r59.3<0>:ud      {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r5.0<0;1,0>:ud    r98.0<1;1,0>:ud  {AccWrEn,Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r5.0<0;1,0>:d                   
        add (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud  r5.1<0;1,0>:ud   {I@4}
        addc (8|M8)              r11.0<1>:ud   r5.0<0;1,0>:ud    r99.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r24.0<2>:d    r10.0<1;1,0>:d                   {I@4}
        add (8|M8)               r13.0<1>:ud   acc0.0<1;1,0>:ud  r5.1<0;1,0>:ud  
        addc (8|M0)              r14.0<1>:ud   r5.0<0;1,0>:ud    r100.0<1;1,0>:ud {AccWrEn,Compacted}
        mov (8|M8)               r26.0<2>:d    r11.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r24.1<2>:d    r12.0<1;1,0>:d                  
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r5.1<0;1,0>:ud  
        mov (8|M8)               r26.1<2>:d    r13.0<1;1,0>:d                   {I@5}
        addc (8|M8)              r15.0<1>:ud   r5.0<0;1,0>:ud    r101.0<1;1,0>:ud {AccWrEn}
// Load top-bit word, first half.
        send.ugm (16|M0)         r30      r24     null:0  0x0            0x08200580           {A@2,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        add (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud  r5.1<0;1,0>:ud  
        addc (8|M0)              r18.0<1>:ud   r14.0<1;1,0>:ud   r94.0<1;1,0>:ud  {AccWrEn,Compacted}
(W)     mov (1|M0)               r7.3<2>:d     r5.1<0;1,0>:d                   
        add (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r16.0<1;1,0>:ud 
        addc (8|M8)              r19.0<1>:ud   r15.0<1;1,0>:ud   r95.0<1;1,0>:ud  {AccWrEn,I@5}
(W)     mov (2|M0)               r9.0<1>:ud    r7.2<1;1,0>:ud                   {I@3}
        add (8|M8)               r21.0<1>:ud   acc0.0<1;1,0>:ud  r17.0<1;1,0>:ud 
        addc (8|M0)              r2.0<1>:ud    r18.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
// Block load of the 32 low-nibble words.
(W)     send.ugm (1|M0)          r40      r9      null:0  0x0            0x0240E580           {A@3,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r19.0<1;1,0>:ud   0x4:ud              {AccWrEn}
(W)     add (1|M0)               r24.1<2>:ud   r8.0<0;1,0>:ud    r5.1<0;1,0>:ud   {$14.src}
        mov (8|M8)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r10.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r24.0<2>:f    r7.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r11.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        mov (8|M0)               r25.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M8)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r33.1<2>:ud   r28.0<1;1,0>:ud   r12.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M0)               r25.1<2>:d    r20.0<1;1,0>:d                  
        add (8|M8)               r35.1<2>:ud   r32.0<1;1,0>:ud   r13.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r33.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M8)               r27.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M8)               r35.0<2>:d    r23.0<1;1,0>:d                  
        mov (8|M8)               r27.1<2>:d    r21.0<1;1,0>:d                  
// Load d.
(W)     send.ugm (1|M0)          r22      r24     null:0  0x0            0x04100B80           {A@1,$0} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load top-bit word, second half.
        send.ugm (16|M0)         r38      r33     null:0  0x0            0x08200580           {A@2,$1} // wr:4+0, rd:2; load.ugm.d32.a64
// Load scale.
        send.ugm (16|M0)         r32      r25     null:0  0x0            0x08200980           {A@1,$2} // wr:4+0, rd:2; load.ugm.d8u32.a64
        addc (8|M0)              r10.0<1>:ud   r14.0<1;1,0>:ud   r102.0<1;1,0>:ud {AccWrEn,Compacted}
        add (8|M0)               r34.1<2>:ud   r4.0<1;1,0>:ud    r20.0<1;1,0>:ud  {Compacted,$1.src}
        add (8|M8)               r36.1<2>:ud   r6.0<1;1,0>:ud    r21.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r34.0<2>:d    r2.0<1;1,0>:d                   
        mov (8|M8)               r36.0<2>:d    r3.0<1;1,0>:d                   
        add (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud  r16.0<1;1,0>:ud 
        addc (8|M8)              r11.0<1>:ud   r15.0<1;1,0>:ud   r103.0<1;1,0>:ud {AccWrEn}
// Load scale.
        send.ugm (16|M0)         r14      r34     null:0  0x0            0x08200980           {A@1,$3} // wr:4+0, rd:2; load.ugm.d8u32.a64
        add (8|M8)               r45.0<1>:ud   acc0.0<1;1,0>:ud  r17.0<1;1,0>:ud 
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
        mov (8|M0)               r46.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   0x4:ud              {AccWrEn}
        mov (8|M8)               r48.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r46.1<2>:d    r44.0<1;1,0>:d                  
        mov (8|M8)               r48.1<2>:d    r45.0<1;1,0>:d                   {I@7}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load scale.
        send.ugm (16|M0)         r18      r46     null:0  0x0            0x08200980           {A@2,$5} // wr:4+0, rd:2; load.ugm.d8u32.a64
        add (8|M0)               r23.1<2>:ud   r8.0<1;1,0>:ud    r44.0<1;1,0>:ud  {Compacted,$0.src}
        sync.nop                             null                             {Compacted,$2.src}
        add (8|M8)               r25.1<2>:ud   r16.0<1;1,0>:ud   r45.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r23.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r25.0<2>:d    r13.0<1;1,0>:d                  
        shr (16|M0)              r4.0<1>:ud    r30.0<1;1,0>:ud   24:w               {$14.dst}
// Load scale.
        send.ugm (16|M0)         r2       r23     null:0  0x0            0x08200980           {A@2,$6} // wr:4+0, rd:2; load.ugm.d8u32.a64
        shr (16|M0)              r6.0<1>:ud    r30.0<1;1,0>:ud   16:w              
        shr (16|M0)              r20.0<1>:ud   r4.0<1;1,0>:ud    r94.0<1;1,0>:d   {I@2}
        shr (16|M0)              r10.0<1>:ud   r30.0<1;1,0>:ud   8:w              
        shr (16|M0)              r28.0<1>:ud   r6.0<1;1,0>:ud    r94.0<1;1,0>:d   {I@3}
        shl (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,I@3}
        shr (16|M0)              r34.0<1>:ud   r4.0<1;1,0>:ud    r96.0<1;1,0>:d   {$3.src}
        shr (16|M0)              r36.0<1>:ud   r40.0<1;1,0>:ud   24:w               {$15.dst}
        shr (16|M0)              r16.0<1>:ud   r6.0<1;1,0>:ud    r96.0<1;1,0>:d  
        shr (16|M0)              r8.0<1>:ud    r10.0<1;1,0>:ud   r94.0<1;1,0>:d   {I@6}
        shr (16|M0)              r26.0<1>:ud   r10.0<1;1,0>:ud   r96.0<1;1,0>:d   {$6.src}
        shl (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted,I@7}
        and (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    48:w               {Compacted,I@7}
        shr (16|M0)              r12.0<1>:ud   r40.0<1;1,0>:ud   28:w              
        shr (16|M0)              r44.0<1>:ud   r40.0<1;1,0>:ud   16:w              
        shr (16|M0)              r24.0<1>:ud   r30.0<1;1,0>:ud   r94.0<1;1,0>:d  
        shl (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    4:w               {Compacted,I@7}
        shl (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    4:w               {Compacted,I@7}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@7}
        shl (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    4:w               {Compacted,I@7}
        and (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (16|M0)         r4.0<1>:ud    r36.0<1;0>:ud     r59.7<0;0>:ud     r20.0<1>:ud      {I@7} // s0&s1|s2
        shr (16|M0)              r46.0<1>:ud   r40.0<1;1,0>:ud   8:w               {$5.src}
        shr (16|M0)              r48.0<1>:ud   r40.0<1;1,0>:ud   20:w              
        shr (16|M0)              r6.0<1>:ud    r30.0<1;1,0>:ud   r96.0<1;1,0>:d  
        shl (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    4:w               {Compacted,I@7}
        bfn.0xEA (16|M0)         r10.0<1>:ud   r12.0<1;0>:ud     r34.0<1;0>:ud     r59.6<0>:ud      {I@7} // s0|s1&s2
        and (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    48:w               {Compacted,I@7}
        and (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@7}
        and (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (16|M0)         r52.0<1>:ud   r44.0<1;0>:ud     r59.7<0;0>:ud     r28.0<1>:ud      {I@7} // s0&s1|s2
        add (16|M0)              r50.0<1>:d    r4.0<1;1,0>:d     -32:w               {Compacted,I@7}
        shr (16|M0)              r20.0<1>:ud   r40.0<1;1,0>:ud   12:w              
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@7}
        and (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    48:w               {Compacted,I@7}
        add (16|M0)              r30.0<1>:d    r10.0<1;1,0>:d    -32:w               {Compacted,I@7}
        bfn.0xF8 (16|M0)         r12.0<1>:ud   r48.0<1;0>:ud     r59.7<0;0>:ud     r16.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (16|M0)         r36.0<1>:ud   r46.0<1;0>:ud     r59.7<0;0>:ud     r8.0<1>:ud       {I@7} // s0&s1|s2
        add (16|M0)              r54.0<1>:d    r52.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (16|M0)              r4.0<1>:f     r50.0<1;1,0>:d                   {Compacted,I@7}
        bfn.0xF8 (16|M0)         r10.0<1>:ud   r20.0<1;0>:ud     r59.7<0;0>:ud     r26.0<1>:ud      {I@7} // s0&s1|s2
        shr (16|M0)              r34.0<1>:ud   r40.0<1;1,0>:ud   4:w              
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted,I@7}
        bfn.0xF8 (16|M0)         r28.0<1>:ud   r40.0<1;0>:ud     r59.7<0;0>:ud     r24.0<1>:ud      {I@7} // s0&s1|s2
        add (16|M0)              r56.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,I@7}
        add (16|M0)              r44.0<1>:d    r36.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (16|M0)              r8.0<1>:f     r30.0<1;1,0>:d                   {Compacted}
        mov (16|M0)              r46.0<1>:f    r54.0<1;1,0>:d                   {Compacted,I@7}
        mul (16|M0)              acc0.0<1>:f   r68.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@3}
        add (16|M0)              r16.0<1>:d    r10.0<1;1,0>:d    -32:w               {Compacted,I@6}
(W)     mov (1|M0)               r23.0<1>:f    r22.0<0;1,0>:hf                  {$0.dst}
        mov (16|M0)              r20.0<1>:f    r32.0<4;1,0>:b                   {$2.dst}
        bfn.0xF8 (16|M0)         r52.0<1>:ud   r34.0<1;0>:ud     r59.7<0;0>:ud     r6.0<1>:ud       {I@5} // s0&s1|s2
        add (16|M0)              r50.0<1>:d    r28.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mov (16|M0)              r48.0<1>:f    r56.0<1;1,0>:d                   {Compacted,I@5}
        mov (16|M0)              r24.0<1>:f    r44.0<1;1,0>:d                   {Compacted,I@4}
        mul (16|M0)              acc2.0<1>:f   r76.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,F@7}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r46.0<1>:f       {F@7}
        mov (16|M0)              r28.0<1>:f    r16.0<1;1,0>:d                   {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
        shr (16|M0)              r16.0<1>:ud   r38.0<1;1,0>:ud   24:w               {F@1}
        mul (16|M0)              r10.0<1>:f    r23.0<0;1,0>:f    r20.0<1;1,0>:f   {Compacted}
        add (16|M0)              r12.0<1>:d    r52.0<1;1,0>:d    -32:w               {Compacted}
        mov (16|M0)              r26.0<1>:f    r50.0<1;1,0>:d                   {Compacted}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r74.0<1;0>:f      r48.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r24.0<1>:f      
        shr (16|M0)              r20.0<1>:ud   r16.0<1;1,0>:ud   r94.0<1;1,0>:d   {A@2}
        shr (16|M0)              r8.0<1>:ud    r38.0<1;1,0>:ud   16:w              
        mov (16|M0)              r34.0<1>:f    r14.0<4;1,0>:b                   {$3.dst}
        mov (16|M0)              r4.0<1>:f     r12.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r72.0<1;0>:f      r28.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r26.0<1>:f       {F@6}
        shl (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,I@2}
        shr (16|M0)              r24.0<1>:ud   r8.0<1;1,0>:ud    r94.0<1;1,0>:d   {A@2}
        shr (16|M0)              r14.0<1>:ud   r38.0<1;1,0>:ud   8:w               {F@4}
        mul (16|M0)              r54.0<1>:f    r23.0<0;1,0>:f    r34.0<1;1,0>:f   {Compacted}
        shr (16|M0)              r12.0<1>:ud   r42.0<1;1,0>:ud   24:w               {F@4}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r70.0<1;0>:f      r4.0<1>:f       
        shr (16|M0)              r6.0<1>:ud    r16.0<1;1,0>:ud   r96.0<1;1,0>:d  
        mad (16|M0)              acc0.0<1>:f   r61.0<0;0>:f      acc0.0<1;0>:f     r10.0<1>:f       {Compacted}
        and (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    48:w               {Compacted,I@5}
        shl (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    4:w               {Compacted,I@5}
        shr (16|M0)              r4.0<1>:ud    r8.0<1;1,0>:ud    r96.0<1;1,0>:d   {F@2}
        shr (16|M0)              r10.0<1>:ud   r14.0<1;1,0>:ud   r94.0<1;1,0>:d   {A@1}
        shr (16|M0)              r28.0<1>:ud   r38.0<1;1,0>:ud   r94.0<1;1,0>:d  
        shr (16|M0)              r26.0<1>:ud   r42.0<1;1,0>:ud   28:w              
        shr (16|M0)              r30.0<1>:ud   r14.0<1;1,0>:ud   r96.0<1;1,0>:d  
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@7}
        mad (16|M0)              r50.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r54.0<1>:f      
        bfn.0xF8 (16|M0)         r16.0<1>:ud   r12.0<1;0>:ud     r59.7<0;0>:ud     r20.0<1>:ud      {I@7} // s0&s1|s2
        and (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    48:w               {Compacted,I@7}
        shl (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@7}
        shl (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,I@7}
        shr (16|M0)              r32.0<1>:ud   r42.0<1;1,0>:ud   16:w              
        shr (16|M0)              r36.0<1>:ud   r42.0<1;1,0>:ud   20:w              
        shr (16|M0)              r34.0<1>:ud   r42.0<1;1,0>:ud   8:w              
        shr (16|M0)              r8.0<1>:ud    r38.0<1;1,0>:ud   r96.0<1;1,0>:d  
        shl (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    4:w               {Compacted}
        shl (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    4:w               {Compacted,I@7}
        bfn.0xEA (16|M0)         r14.0<1>:ud   r26.0<1;0>:ud     r6.0<1;0>:ud      r59.6<0>:ud      {I@7} // s0|s1&s2
        add (16|M0)              r44.0<1>:d    r16.0<1;1,0>:d    -32:w               {Compacted,I@7}
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@7}
        and (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@7}
        bfn.0xF8 (16|M0)         r46.0<1>:ud   r32.0<1;0>:ud     r59.7<0;0>:ud     r24.0<1>:ud      {I@7} // s0&s1|s2
        shr (16|M0)              r12.0<1>:ud   r42.0<1;1,0>:ud   12:w              
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@7}
        and (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    48:w               {Compacted,I@7}
        and (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    48:w               {Compacted,I@7}
        add (16|M0)              r20.0<1>:d    r14.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (16|M0)              r16.0<1>:f    r44.0<1;1,0>:d                   {Compacted,I@7}
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r36.0<1;0>:ud     r59.7<0;0>:ud     r4.0<1>:ud       {I@7} // s0&s1|s2
        bfn.0xF8 (16|M0)         r38.0<1>:ud   r34.0<1;0>:ud     r59.7<0;0>:ud     r10.0<1>:ud      {I@7} // s0&s1|s2
        add (16|M0)              r48.0<1>:d    r46.0<1;1,0>:d    -32:w               {Compacted,I@7}
        shr (16|M0)              r26.0<1>:ud   r42.0<1;1,0>:ud   4:w              
        and (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@7}
        bfn.0xF8 (16|M0)         r24.0<1>:ud   r42.0<1;0>:ud     r59.7<0;0>:ud     r28.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (16|M0)         r14.0<1>:ud   r12.0<1;0>:ud     r59.7<0;0>:ud     r30.0<1>:ud      {I@7} // s0&s1|s2
        mul (16|M0)              acc2.0<1>:f   r84.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@1}
        add (16|M0)              r52.0<1>:d    r6.0<1;1,0>:d     -32:w               {Compacted,I@7}
        add (16|M0)              r32.0<1>:d    r38.0<1;1,0>:d    -32:w               {Compacted,I@7}
        mov (16|M0)              r10.0<1>:f    r20.0<1;1,0>:d                   {Compacted}
        mov (16|M0)              r34.0<1>:f    r48.0<1;1,0>:d                   {Compacted,I@7}
        bfn.0xF8 (16|M0)         r46.0<1>:ud   r26.0<1;0>:ud     r59.7<0;0>:ud     r8.0<1>:ud       {I@5} // s0&s1|s2
        add (16|M0)              r44.0<1>:d    r24.0<1;1,0>:d    -32:w               {Compacted,I@5}
        add (16|M0)              r4.0<1>:d     r14.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mov (16|M0)              r28.0<1>:f    r32.0<1;1,0>:d                   {Compacted,I@4}
        mov (16|M0)              r38.0<1>:f    r52.0<1;1,0>:d                   {Compacted}
        mul (16|M0)              acc0.0<1>:f   r92.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@4}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r82.0<1;0>:f      r34.0<1>:f       {F@4}
        mov (16|M0)              r40.0<1>:f    r18.0<4;1,0>:b                   {$5.dst}
        add (16|M0)              r12.0<1>:d    r46.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (16|M0)              r6.0<1>:f     r44.0<1;1,0>:d                   {Compacted,I@3}
        mov (16|M0)              r30.0<1>:f    r4.0<1;1,0>:d                    {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r38.0<1>:f       {F@6}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r80.0<1;0>:f      r28.0<1>:f      
        mov (16|M0)              r14.0<1>:f    r2.0<4;1,0>:b                    {$6.dst}
        mul (16|M0)              r8.0<1>:f     r23.0<0;1,0>:f    r40.0<1;1,0>:f   {Compacted,F@6}
        mov (16|M0)              r32.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r30.0<1>:f       {F@6}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r78.0<1;0>:f      r6.0<1>:f       
        mul (16|M0)              r34.0<1>:f    r23.0<0;1,0>:f    r14.0<1;1,0>:f   {Compacted,F@5}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r32.0<1>:f       {F@4}
        mad (16|M0)              acc2.0<1>:f   r50.0<1;0>:f      acc2.0<1;0>:f     r8.0<1>:f        {Compacted}
(W)     mov (16|M0)              r44.0<1>:f    0.0:f                               {Compacted}
        mad (16|M0)              r44.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r34.0<1>:f       {F@4}
(W)     add (8|M0)               r4.0<1>:f     r44.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,F@1}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r2.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.4<1>:f     r2.0<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.5<1>:f     r2.1<0;1,0>:f     r2.3<0;1,0>:f   
(W)     add (1|M0)               r106.0<1>:f   r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L7056                  L7056                
L6968:
(W)     shl (1|M0)               r2.0<1>:d     r61.5<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r2.1<1>:ud    r61.5<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r59.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<2>:ud    r4.0<0;0>:ud      r2.1<0;0>:ud      r59.5<0>:ud      {I@1}
// Store y of the pass's second row, one dword.
(W)     send.ugm (1|M0)          null     r6      r106:1  0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7056:
        join (16|M0)                         L7136                                
// Two more rows until all 16 are done.
L7072:
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r61.4<0;1,0>:ud   0xF:uw             
(~f0.0) goto (16|M0)                         L7136                  L7136                
L7104:
(W)     add (1|M0)               r61.2<1>:d    r61.2<0;1,0>:d    2:w              
(W)     jmpi                                 L1016                                
L7136:
        join (16|M0)                         L7152                                
// End of thread.
L7152:
(W)     mov (8|M0)               r127.0<1>:f   r58.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L7176:
(W)     mov (16|M0)              null<1>:ud    0xE8E7EFC1:ud                             
(W)     mov (16|M0)              null<1>:ud    0x2053BA8A:ud                             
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
