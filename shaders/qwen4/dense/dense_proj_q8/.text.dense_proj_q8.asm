// dense_proj_q8: single-token Q8_0 projection (port of the Q8_0 path of shaders/dense_proj.comp, used for decode and the output head; source shaders/qwen4/dense/dense_proj_q8.cl).
// One subgroup of 16 (lane = panel within a 16-panel stride) handles two output rows, first = (group x * 8 + subgroup) * 2 and first + 1; eight subgroups per group of 128 work-items.
// y[row] = sum over 16-byte int8 panels of dot(panel, x) * scale, one half scale per two panels. Each activation float4 is loaded once and used by both rows; each row keeps its
// own chain: word 1 first, then words 0, 2, 3, byte 3 down to byte 0, a fma per byte, then sum = fma(product, scale, sum), as the Vulkan compiler contracted it.
// Stateless 64-bit addressing: addresses are built from a low part (addc) and the carry plus the high half of the argument pointer (add3).
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
// 
// Register map: r1 arguments x, words, scales, y (pointers) r2.0 k, r2.1 n   r101.0 first row   r101.1 panels = k / 16   r101.2 x, r101.3/r101.4 words, r101.5/r101.6 scales (low/high)
// r102/r103 lane id (0..15, the loop's q - 16 * trip)   r105, r112 running sums of the two rows (one float per lane)   r107, r108 row 0 / row 1 panel base = min(first + r, n - 1) * panels
// r67.. r90 r6.. loaded weight panels (uint4) and activations (float4)   r25, r27 scale dwords of the two rows   r127 end-of-thread payload.
// 
// Prologue (compiler boilerplate): read the cross-thread arguments (k, n and the buffer pointers).
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r100.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// Leave when k % 32 != 0 or first = group x * 16 + subgroup * 2 >= n (uniform per subgroup).
(W)     and (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     31:w               {Compacted,A@1}
(W)     shl (1|M0)               r2.2<1>:d     r100.1<0;1,0>:d   4:w               {I@3}
(W)     shl (1|M0)               r3.0<1>:d     r100.8<0;1,0>:ub  1:w              
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     0:w               {I@3}
(W)     add (1|M0)               r101.0<1>:d   r2.2<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@2}
(W&f1.0) cmp (16|M0)  (lt)f1.0   null<1>:d     r101.0<0;1,0>:ud  r2.1<0;1,0>:ud   {I@1}
(~f1.0) goto (16|M0)                         L3816                  L3816                
L208:
// Lane id (r102 = 0..15, vector of 16) and panels = k / 16 (r101.1); lanes with lane >= panels skip the loop (sums stay zero).
(W)     mov (8|M0)               r102.0<1>:w   0x76543210:v                              
(W)     shr (1|M0)               r101.1<1>:ud  r2.0<0;1,0>:ud    4:w              
(W)     add (8|M0)               r102.8<1>:w   r102.0<1;1,0>:w   8:w               {I@2}
        mov (16|M0)              r103.0<1>:d   r102.0<1;1,0>:uw                 {I@1}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r101.1<0;1,0>:ud  r103.0<1;1,0>:ud {I@1}
(f0.1)  goto (16|M0)                         L344                  L344                
L304:
        mov (16|M0)              r105.0<1>:ud  0x0:ud                             
        mov (16|M0)              r112.0<1>:f   0.0:f                               {Compacted}
        goto (16|M0)                         L344                  L3016                
L344:
        join (16|M0)                         L3016                                
L360:
// Row panel bases: min(first, n - 1) * panels (r107) and min(first + 1, n - 1) * panels (r108) as 32-bit mul/mach products (the odd last row repeats row n - 1); sums = 0; copy the argument pointers.
(W)     add (1|M0)               r2.2<1>:d     r2.1<0;1,0>:d     -1:w              
(W)     or (1|M0)                r4.0<1>:d     r101.0<0;1,0>:d   1:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r101.0<0;1,0>:ud  r2.2<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r4.0<0;1,0>:ud    r2.2<0;1,0>:ud   {I@2}
// Eight rows share a tile: 128-byte weight pieces (8 panels) and 16-byte scale pieces take turns by row.
(W)     and (1|M0)               r120.0<1>:ud  r3.0<0;1,0>:ud    7:w               {I@2}
(W)     and (1|M0)               r120.1<1>:ud  r5.0<0;1,0>:ud    7:w               {I@2}
(W)     and (1|M0)               r3.0<1>:ud    r3.0<0;1,0>:ud    -8:w
(W)     and (1|M0)               r5.0<1>:ud    r5.0<0;1,0>:ud    -8:w
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r101.2<0;1,0>:uw {Compacted,I@2}
        mov (16|M0)              r105.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r112.0<1>:f   0.0:f                               {Compacted}
(W)     mach (1|M0)              r107.0<1>:d   r3.0<0;1,0>:d     r101.1<0;1,0>:d  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r101.2<0;1,0>:uw {Compacted,I@3}
(W)     mov (1|M0)               r101.2<1>:d   r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r107.1<1>:f   r1.1<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r101.3<1>:d   r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r101.4<1>:d   r1.3<0;1,0>:d                   
(W)     mov (1|M0)               r101.5<1>:d   r1.4<0;1,0>:d                   
(W)     mov (1|M0)               r101.6<1>:d   r1.5<0;1,0>:d                   
(W)     mach (1|M0)              r108.0<1>:d   r5.0<0;1,0>:d     r101.1<0;1,0>:d  {Compacted}
(W)     shl (1|M0)               r120.4<1>:ud  r120.0<0;1,0>:ud  4:w
(W)     shl (1|M0)               r120.5<1>:ud  r120.1<0;1,0>:ud  4:w
(W)     shl (1|M0)               r120.6<1>:ud  r120.0<0;1,0>:ud  3:w
(W)     shl (1|M0)               r120.7<1>:ud  r120.1<0;1,0>:ud  3:w
// Scale bases in r120.2 and r120.3, then the panel bases.
(W)     add (1|M0)               r120.2<1>:d   r107.0<0;1,0>:d   r120.4<0;1,0>:d  {I@4}
(W)     add (1|M0)               r120.3<1>:d   r108.0<0;1,0>:d   r120.5<0;1,0>:d  {I@4}
(W)     add (1|M0)               r107.0<1>:d   r107.0<0;1,0>:d   r120.6<0;1,0>:d  {I@4}
(W)     add (1|M0)               r108.0<1>:d   r108.0<0;1,0>:d   r120.7<0;1,0>:d  {I@4}
// r116 = panel offset of lane q: q % 8 + q / 8 * 64. r118 = byte offset of its scale dword: q & 12.
        shr (16|M0)              r116.0<1>:ud  r103.0<1;1,0>:ud  3:w
        and (16|M0)              r118.0<1>:d   r103.0<1;1,0>:d   12:w
        mul (16|M0)              r116.0<1>:d   r116.0<1;1,0>:d   56:w               {I@2}
        add (16|M0)              r116.0<1>:d   r116.0<1;1,0>:d   r103.0<1;1,0>:d  {I@1}
        sync.nop                             null                             {I@1}
// Loop over q = lane, lane + 16, ... < panels: one 16-byte panel of each row per lane per trip.
// Byte offsets and 64-bit addresses of this trip's eight loads (x4[q * 4 + 0..3], weight row 0 and row 1 panel q, the two scale dwords).
L552:
        shl (16|M0)              r4.0<1>:d     r103.0<1;1,0>:d   2:w               {Compacted}
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r101.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
        add (16|M0)              r19.0<1>:d    r107.0<0;1,0>:d   r116.0<1;1,0>:d
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r107.1<0>:ud     {A@1}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r101.2<0;1,0>:ud {AccWrEn}
        shl (16|M0)              r24.0<1>:d    r19.0<1;1,0>:d    4:w               {Compacted,I@3}
        add3 (8|M8)              r11.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r107.1<0>:ud    
        addc (8|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    0x10:ud              {AccWrEn,Compacted}
        shr (16|M0)              r48.0<1>:ud   r19.0<1;1,0>:ud   28:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r9.0<1;1,0>:ud    0x10:ud              {AccWrEn,I@6}
        add (16|M0)              r31.0<1>:d    r120.2<0;1,0>:d   r118.0<1;1,0>:d
        mov (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r8.0<1;1,0>:ud    0x20:ud              {AccWrEn,Compacted}
        add (16|M0)              r33.0<1>:d    r108.0<0;1,0>:d   r116.0<1;1,0>:d
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r9.0<1;1,0>:ud    0x20:ud              {AccWrEn}
        add (8|M0)               r83.1<2>:ud   r14.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted,I@7}
        mov (8|M8)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r8.0<1;1,0>:ud    0x30:ud              {AccWrEn,Compacted}
        add (8|M8)               r85.1<2>:ud   r15.0<1;1,0>:ud   r11.0<1;1,0>:ud  {Compacted,I@7}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r9.0<1;1,0>:ud    0x30:ud              {AccWrEn}
        mov (8|M0)               r83.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r28.0<1>:ud   r24.0<1;1,0>:ud   r101.3<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M8)               r85.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r25.0<1;1,0>:ud   r101.3<0;1,0>:ud {AccWrEn}
        add3 (8|M0)              r59.1<2>:ud   r30.0<1;0>:ud     r48.0<1;0>:ud     r101.4<0>:ud     {I@2}
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r59.0<2>:d    r28.0<1;1,0>:d                  
        add3 (8|M8)              r61.1<2>:ud   r35.0<1;0>:ud     r49.0<1;0>:ud     r101.4<0>:ud     {I@2}
        mov (8|M8)               r61.0<2>:d    r29.0<1;1,0>:d                  
        addc (8|M0)              r36.0<1>:ud   r101.5<0;1,0>:ud  r31.0<1;1,0>:ud  {AccWrEn,Compacted}
// weights row 0: panel q, 16 bytes per lane (one uint4), contiguous across the 16 lanes
        send.ugm (16|M0)         r67      r59     null:0  0x0            0x08803580           {A@2,$1} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[q * 4 + 1] (activation float4 of word 1, same for both rows)
        send.ugm (16|M0)         r90      r83     null:0  0x0            0x08803580           {$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
        shl (16|M0)              r38.0<1>:d    r33.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r37.0<1>:ud   r101.5<0;1,0>:ud  r32.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r3.0<2>:d     r8.0<1;1,0>:d                   
        mov (8|M8)               r41.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r42.0<1>:ud   r38.0<1;1,0>:ud   r101.3<0;1,0>:ud {AccWrEn,Compacted,I@5}
        mov (8|M8)               r5.0<2>:d     r9.0<1;1,0>:d                   
        mov (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r43.0<1>:ud   r39.0<1;1,0>:ud   r101.3<0;1,0>:ud {AccWrEn}
        shr (16|M0)              r52.0<1>:ud   r33.0<1;1,0>:ud   28:w              
        mov (8|M0)               r3.1<2>:d     r10.0<1;1,0>:d                  
        mov (8|M8)               r5.1<2>:d     r11.0<1;1,0>:d                  
        mov (8|M8)               r58.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r63.1<2>:ud   r46.0<1;0>:ud     r52.0<1;0>:ud     r101.4<0>:ud     {I@4}
        add3 (8|M8)              r65.1<2>:ud   r58.0<1;0>:ud     r53.0<1;0>:ud     r101.4<0>:ud     {I@2}
        mov (8|M0)               r63.0<2>:d    r42.0<1;1,0>:d                  
        mov (8|M8)               r65.0<2>:d    r43.0<1;1,0>:d                  
// x4[q * 4 + 0]
        send.ugm (16|M0)         r42      r3      null:0  0x0            0x08803580           {A@1,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        add (8|M0)               r50.1<2>:ud   r18.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted}
        add (8|M8)               r52.1<2>:ud   r21.0<1;1,0>:ud   r11.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r50.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M8)               r52.0<2>:d    r17.0<1;1,0>:d                  
// weights row 1: panel q
        send.ugm (16|M0)         r75      r63     null:0  0x0            0x08803580           {$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
// x4[q * 4 + 2]
        send.ugm (16|M0)         r54      r50     null:0  0x0            0x08803580           {A@1,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$4.src}
        add (16|M0)              r62.0<1>:d    r120.3<0;1,0>:d   r118.0<1;1,0>:d  {$1.src}
        add (8|M0)               r83.1<2>:ud   r26.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted,$2.src}
        add (8|M8)               r85.1<2>:ud   r27.0<1;1,0>:ud   r11.0<1;1,0>:ud  {Compacted}
        addc (8|M0)              r64.0<1>:ud   r101.5<0;1,0>:ud  r62.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        mov (8|M0)               r83.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M8)               r85.0<2>:d    r23.0<1;1,0>:d                  
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// x4[q * 4 + 3]
        send.ugm (16|M0)         r6       r83     null:0  0x0            0x08803580           {A@2,$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M8)              r65.0<1>:ud   r101.5<0;1,0>:ud  r63.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r14.1<2>:ud   r40.0<1;1,0>:ud   r101.6<0;1,0>:ud
        add (8|M8)               r16.1<2>:ud   r41.0<1;1,0>:ud   r101.6<0;1,0>:ud
        mov (8|M8)               r87.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r36.0<1;1,0>:d                  
        mov (8|M8)               r16.0<2>:d    r37.0<1;1,0>:d                  
        add (8|M0)               r21.1<2>:ud   r66.0<1;1,0>:ud   r101.6<0;1,0>:ud {I@7}
// scale dword of row 0: the half pair of blocks (panel / 2) / 2
        send.ugm (16|M0)         r25      r14     null:0  0x0            0x08200580           {A@2,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        add (8|M8)               r23.1<2>:ud   r87.0<1;1,0>:ud   r101.6<0;1,0>:ud
        mov (8|M0)               r21.0<2>:d    r64.0<1;1,0>:d                  
        mov (8|M8)               r23.0<2>:d    r65.0<1;1,0>:d                  
        asr (16|M0)              r29.0<1>:d    r69.0<1;1,0>:d    24:w               {Compacted,$1.dst}
// scale dword of row 1
        send.ugm (16|M0)         r27      r21     null:0  0x0            0x08200580           {A@2,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r31.0<1>:d    r69.0<1;1,0>:d    8:w               {Compacted}
        shl (16|M0)              r35.0<1>:d    r69.0<1;1,0>:d    16:w               {Compacted}
        mov (16|M0)              r37.0<1>:f    r29.0<1;1,0>:d                   {Compacted,I@3}
// Row 0 then row 1: bytes to float (asr/shl sign extension), product = b3 * a.w, then fma over the remaining bytes in order word 1, 0, 2, 3; then the half scale (block & 1 picks the low or high half of the dword) and sum = fma(product, scale, sum).
        asr (16|M0)              r31.0<1>:d    r31.0<1;1,0>:d    24:w               {Compacted,I@2}
        asr (16|M0)              r35.0<1>:d    r35.0<1;1,0>:d    24:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (16|M0)              acc0.0<1>:f   r96.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,F@1}
        mov (16|M0)              r40.0<1>:f    r31.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r62.0<1>:f    r35.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:f      r40.0<1>:f       {F@2}
        asr (16|M0)              r83.0<1>:d    r67.0<1;1,0>:d    24:w               {Compacted,$6.src}
        mov (16|M0)              r4.0<1>:f     r69.0<4;1,0>:b                   {$3.src}
        shl (16|M0)              r64.0<1>:d    r67.0<1;1,0>:d    8:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r62.0<1>:f       {F@3}
        shl (16|M0)              r14.0<1>:d    r67.0<1;1,0>:d    16:w               {Compacted,$7.src}
        sync.nop                             null                             {Compacted,$8.src}
        mov (16|M0)              r22.0<1>:f    r83.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r64.0<1>:d    r64.0<1;1,0>:d    24:w               {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r4.0<1>:f        {F@3}
        asr (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r40.0<1>:f    r64.0<1;1,0>:d                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r22.0<1>:f       {F@3}
        mov (16|M0)              r62.0<1>:f    r14.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r40.0<1>:f       {F@3}
        mov (16|M0)              r88.0<1>:f    r67.0<4;1,0>:b                  
        asr (16|M0)              r83.0<1>:d    r71.0<1;1,0>:d    24:w               {Compacted}
        shl (16|M0)              r64.0<1>:d    r71.0<1;1,0>:d    8:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r62.0<1>:f       {F@3}
        shl (16|M0)              r98.0<1>:d    r71.0<1;1,0>:d    16:w               {Compacted}
        mov (16|M0)              r14.0<1>:f    r83.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r64.0<1>:d    r64.0<1;1,0>:d    24:w               {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r88.0<1>:f       {F@3}
        asr (16|M0)              r98.0<1>:d    r98.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r36.0<1>:f    r64.0<1;1,0>:d                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r14.0<1>:f       {F@3}
        mov (16|M0)              r50.0<1>:f    r98.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r36.0<1>:f       {F@3}
        shl (16|M0)              r52.0<1>:d    r73.0<1;1,0>:d    8:w               {Compacted}
        asr (16|M0)              r62.0<1>:d    r73.0<1;1,0>:d    24:w               {Compacted}
        mov (16|M0)              r88.0<1>:f    r71.0<4;1,0>:b                  
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r56.0<1;0>:f      r50.0<1>:f       {F@3}
        asr (16|M0)              r52.0<1>:d    r52.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r14.0<1>:f    r62.0<1;1,0>:d                   {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r54.0<1;0>:f      r88.0<1>:f       {F@3}
        mov (16|M0)              r36.0<1>:f    r52.0<1;1,0>:d                   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r14.0<1>:f       {F@3}
        and (16|M0)   (eq)f0.0   null<1>:d     r19.0<1;1,0>:d    2:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r36.0<1>:f       {F@2}
        shl (16|M0)              r18.0<1>:d    r77.0<1;1,0>:d    8:w               {Compacted,$4.dst}
        asr (16|M0)              r16.0<1>:d    r77.0<1;1,0>:d    24:w               {Compacted}
        mov (16|M0)              r38.0<1>:uw   r25.0<2;1,0>:uw                  {$7.dst}
        mov (16|M0)              r39.0<1>:uw   r25.1<2;1,0>:uw                 
        shl (16|M0)              r20.0<1>:d    r77.0<1;1,0>:d    16:w               {Compacted}
        asr (16|M0)              r18.0<1>:d    r18.0<1;1,0>:d    24:w               {Compacted,I@5}
        mov (16|M0)              r24.0<1>:f    r16.0<1;1,0>:d                   {Compacted,A@3}
        and (16|M0)   (eq)f1.1   null<1>:d     r33.0<1;1,0>:d    2:w              
        mov (16|M0)              r40.0<1>:uw   r27.0<2;1,0>:uw                  {$8.dst}
        mov (16|M0)              r41.0<1>:uw   r27.1<2;1,0>:uw                 
        shl (16|M0)              r98.0<1>:d    r73.0<1;1,0>:d    16:w               {Compacted}
        asr (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    24:w               {Compacted,I@6}
        mul (16|M0)              acc2.0<1>:f   r96.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,F@1}
        mov (16|M0)              r28.0<1>:f    r18.0<1;1,0>:d                   {Compacted,A@3}
        asr (16|M0)              r98.0<1>:d    r98.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r34.0<1>:f    r20.0<1;1,0>:d                   {Compacted,I@2}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r94.0<1;0>:f      r28.0<1>:f       {F@2}
        mov (16|M0)              r52.0<1>:f    r77.0<4;1,0>:b                  
        shl (16|M0)              r36.0<1>:d    r75.0<1;1,0>:d    8:w               {Compacted}
(f0.0)  sel (16|M0)              r64.0<1>:hf   r38.0<1;1,0>:hf   r39.0<1;1,0>:hf 
(f1.1)  sel (16|M0)              r65.0<1>:hf   r40.0<1;1,0>:hf   r41.0<1;1,0>:hf 
        mov (16|M0)              r62.0<1>:f    r98.0<1;1,0>:d                   {Compacted,I@2}
        asr (16|M0)              r38.0<1>:d    r75.0<1;1,0>:d    24:w               {Compacted,F@3}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r92.0<1;0>:f      r34.0<1>:f      
        mov (16|M0)              r88.0<1>:f    r73.0<4;1,0>:b                  
        asr (16|M0)              r36.0<1>:d    r36.0<1;1,0>:d    24:w               {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r62.0<1>:f       {F@3}
        mov (16|M0)              r86.0<1>:f    r38.0<1;1,0>:d                   {Compacted,I@2}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r90.0<1;0>:f      r52.0<1>:f      
        shl (16|M0)              r62.0<1>:d    r75.0<1;1,0>:d    16:w               {Compacted,F@3}
        mov (16|M0)              r92.0<1>:f    r36.0<1;1,0>:d                   {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r88.0<1>:f      
        asr (16|M0)              r62.0<1>:d    r62.0<1;1,0>:d    24:w               {Compacted,I@1}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r86.0<1>:f       {F@4}
        mov (8|M0)               r14.0<1>:f    r64.0<1;1,0>:hf                 
        mov (8|M8)               r15.0<1>:f    r64.8<1;1,0>:hf                 
        mov (16|M0)              r98.0<1>:f    r62.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r92.0<1>:f       {F@6}
        mov (16|M0)              r20.0<1>:f    r75.0<4;1,0>:b                  
        mad (16|M0)              r112.0<1>:f   r112.0<1;0>:f     acc0.0<1;0>:f     r14.0<1>:f       {Compacted,F@4}
        mad (16|M0)              acc0.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r98.0<1>:f       {F@4}
        shl (16|M0)              r3.0<1>:d     r79.0<1;1,0>:d    8:w               {Compacted}
        asr (16|M0)              r14.0<1>:d    r79.0<1;1,0>:d    24:w               {Compacted,F@2}
        shl (16|M0)              r22.0<1>:d    r79.0<1;1,0>:d    16:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r20.0<1>:f      
        asr (16|M0)              r3.0<1>:d     r3.0<1;1,0>:d     24:w               {Compacted,I@3}
        mov (16|M0)              r26.0<1>:f    r14.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r22.0<1>:d    r22.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r32.0<1>:f    r3.0<1;1,0>:d                    {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r60.0<1;0>:f      r26.0<1>:f       {F@2}
        mov (16|M0)              r38.0<1>:f    r22.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r32.0<1>:f       {F@3}
        shl (16|M0)              r40.0<1>:d    r81.0<1;1,0>:d    8:w               {Compacted}
        mov (16|M0)              r48.0<1>:f    r79.0<4;1,0>:b                  
        asr (16|M0)              r42.0<1>:d    r81.0<1;1,0>:d    24:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r56.0<1;0>:f      r38.0<1>:f       {F@3}
        shl (16|M0)              r50.0<1>:d    r81.0<1;1,0>:d    16:w               {Compacted}
        asr (16|M0)              r40.0<1>:d    r40.0<1;1,0>:d    24:w               {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r54.0<1;0>:f      r48.0<1>:f       {F@2}
        mov (16|M0)              r54.0<1>:f    r42.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r50.0<1>:d    r50.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r60.0<1>:f    r40.0<1;1,0>:d                   {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r54.0<1>:f       {F@2}
        add (16|M0)              r103.0<1>:d   r103.0<1;1,0>:d   16:w               {Compacted}
        mov (16|M0)              r66.0<1>:f    r50.0<1;1,0>:d                   {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r60.0<1>:f       {F@3}
        mov (16|M0)              r84.0<1>:f    r81.0<4;1,0>:b                  
        cmp (16|M0)   (lt)f1.0   null<1>:d     r103.0<1;1,0>:ud  r101.1<0;1,0>:ud {I@1}
// Sixteen panels on: two weight pieces of 64 panels, one scale piece of 128 bytes.
        add (16|M0)              r116.0<1>:d   r116.0<1;1,0>:d   128:w
        add (16|M0)              r118.0<1>:d   r118.0<1;1,0>:d   128:w
        sync.nop                             null                             {I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r66.0<1>:f       {F@3}
        mov (8|M0)               r94.0<1>:f    r65.0<1;1,0>:hf                 
        mov (8|M8)               r95.0<1>:f    r65.8<1;1,0>:hf                 
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r84.0<1>:f       {F@4}
        mad (16|M0)              r105.0<1>:f   r105.0<1;0>:f     acc0.0<1;0>:f     r94.0<1>:f       {Compacted,F@2}
// Next trip while q < panels.
(f1.0)  goto.b (16|M0)                       L3016                  L552                
// After the loop: reduce each row's sum over the 16 lanes in Vulkan's subgroupAdd order ((a0+a1)+(a2+a3))+((a4+a5)+(a6+a7)) plus the same for lanes 8..15; lane 0 stores.
L3016:
        join (16|M0)                         L3816                                
L3032:
        cmp (16|M0)   (eq)f0.0   null<1>:w     r102.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r109.0<1>:f   r112.0<1;1,0>:f                 
(W)     mov (4|M0)               r107.4<1>:ud  r112.4<1;1,0>:ud                
(W)     mov (4|M0)               r110.0<1>:f   r113.0<1;1,0>:f                 
(W)     mov (4|M0)               r108.4<1>:ud  r113.4<1;1,0>:ud                
(~f0.0) goto (16|M0)                         L3400                  L3400                
L3128:
(W)     add (1|M0)               r2.2<1>:f     r109.0<0;1,0>:f   r109.1<0;1,0>:f  {F@2}
(W)     add (1|M0)               r3.0<1>:f     r109.2<0;1,0>:f   r109.3<0;1,0>:f 
(W)     add (1|M0)               r5.0<1>:f     r107.4<0;1,0>:f   r107.5<0;1,0>:f  {I@3}
(W)     add (1|M0)               r6.0<1>:f     r107.6<0;1,0>:f   r107.7<0;1,0>:f 
(W)     add (1|M0)               r9.0<1>:f     r110.0<0;1,0>:f   r110.1<0;1,0>:f  {Compacted,F@5}
(W)     add (1|M0)               r10.0<1>:f    r110.2<0;1,0>:f   r110.3<0;1,0>:f 
(W)     add (1|M0)               r12.0<1>:f    r108.4<0;1,0>:f   r108.5<0;1,0>:f  {I@2}
(W)     add (1|M0)               r13.0<1>:f    r108.6<0;1,0>:f   r108.7<0;1,0>:f 
(W)     shl (1|M0)               r17.0<1>:d    r101.0<0;1,0>:d   2:w               {Compacted}
(W)     add (1|M0)               r4.0<1>:f     r2.2<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r7.0<1>:f     r5.0<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@6}
(W)     add (1|M0)               r11.0<1>:f    r9.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@4}
(W)     addc (1|M0)              r21.0<1>:ud   r17.0<0;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r20.0<1>:ud   r101.0<0;1,0>:ud  30:w              
(W)     add (1|M0)               r8.0<1>:f     r4.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r15.0<1>:f    r11.0<0;1,0>:f    r14.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r24.0<2>:d    r21.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r16.0<1>:f    r8.0<0;1,0>:f     r15.0<0;1,0>:f   {Compacted,F@1}
(W)     add3 (1|M0)              r24.1<2>:ud   r22.0<0;0>:ud     r20.0<0;0>:ud     r1.7<0>:ud       {I@2}
// Store y[first] (float, lane 0 only).
(W)     send.ugm (1|M0)          null     r24     r16:1   0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L3400:
        join (16|M0)                         L3816                                
L3416:
(W)     or (1|M0)                r101.7<1>:d   r101.0<0;1,0>:d   1:w               {Compacted}
(W)     mov (4|M0)               r111.0<1>:f   r105.0<1;1,0>:f                 
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r101.7<0;1,0>:ud  r2.1<0;1,0>:ud   {I@1}
(W)     mov (4|M0)               r109.4<1>:f   r105.4<1;1,0>:f                 
(W)     mov (4|M0)               r114.0<1>:f   r106.0<1;1,0>:f                 
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:w     r102.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r110.4<1>:ud  r106.4<1;1,0>:ud                
(~f0.1) goto (16|M0)                         L3816                  L3816                
L3536:
(W)     add (1|M0)               r2.2<1>:f     r111.0<0;1,0>:f   r111.1<0;1,0>:f  {F@3}
(W)     add (1|M0)               r3.0<1>:f     r111.2<0;1,0>:f   r111.3<0;1,0>:f 
(W)     add (1|M0)               r5.0<1>:f     r109.4<0;1,0>:f   r109.5<0;1,0>:f  {F@4}
(W)     add (1|M0)               r6.0<1>:f     r109.6<0;1,0>:f   r109.7<0;1,0>:f 
(W)     add (1|M0)               r9.0<1>:f     r114.0<0;1,0>:f   r114.1<0;1,0>:f  {Compacted,F@5}
(W)     add (1|M0)               r10.0<1>:f    r114.2<0;1,0>:f   r114.3<0;1,0>:f 
(W)     add (1|M0)               r12.0<1>:f    r110.4<0;1,0>:f   r110.5<0;1,0>:f  {I@2}
(W)     add (1|M0)               r13.0<1>:f    r110.6<0;1,0>:f   r110.7<0;1,0>:f 
(W)     shl (1|M0)               r17.0<1>:d    r101.7<0;1,0>:d   2:w               {Compacted}
(W)     add (1|M0)               r4.0<1>:f     r2.2<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r7.0<1>:f     r5.0<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@6}
(W)     add (1|M0)               r11.0<1>:f    r9.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@4}
(W)     addc (1|M0)              r21.0<1>:ud   r17.0<0;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r20.0<1>:ud   r101.7<0;1,0>:ud  30:w              
(W)     add (1|M0)               r8.0<1>:f     r4.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r15.0<1>:f    r11.0<0;1,0>:f    r14.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (1|M0)               r24.0<2>:d    r21.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r16.0<1>:f    r8.0<0;1,0>:f     r15.0<0;1,0>:f   {Compacted,F@1}
(W)     add3 (1|M0)              r24.1<2>:ud   r22.0<0;0>:ud     r20.0<0;0>:ud     r1.7<0>:ud       {I@2}
// Store y[first + 1] if first + 1 < n (lane 0 only).
(W)     send.ugm (1|M0)          null     r24     r16:1   0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L3816:
        join (16|M0)                         L3832                                
L3832:
(W)     mov (8|M0)               r127.0<1>:f   r100.0<1;1,0>:f                  {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L3856:
(W)     mov (16|M0)              null<1>:ud    0xEF0C719B:ud                             
(W)     mov (16|M0)              null<1>:ud    0x7E594765:ud                             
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
