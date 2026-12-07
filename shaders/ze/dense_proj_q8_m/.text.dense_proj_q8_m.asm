// dense_proj_q8_m(x4, q8_words, q8_scales, y, k, n, m): dense_proj_q8 over m <= 4 tokens (the verify trunk).
// Each panel's weights and scale are loaded once and multiplied into every token's sums with dense_proj_q8's own
// chain in its order, so each token's result is bit-identical to dense_proj_q8 on it alone (which fixes the
// subgroup of 16 and its lane split). y[t][row] = sum over 16-byte int8 panels of dot(panel, x[t]) * scale, one
// half scale per two consecutive panels; lane l takes panels l, l + 16, ...; one subgroup per two rows, eight
// subgroups = 16 rows per group of 128. SIMD16 on SIMD8 hardware ((16|M0) is two 8-wide halves, M0 and M8).
// Source of truth (bootstrapped from ../dense_proj_q8_m.cl); stateless 64-bit addressing.
// Registers: arguments x4 r1.0-1 (copy r116.5-6), q8_words r1.2-3 (r116.2-3), q8_scales r1.4-5 (r116.0-1),
// y r1.6-7, k r2.0, n r2.1, m r2.2. first r116.7; panels = k / 16 r116.4; the lane's panel q r56; the two rows'
// first panels min(first + r, n - 1) * panels r118 and r117.0; the sums sum[t][r] r96-r110 (two registers each);
// the distances between tokens' x (k * 4, 8, 12 bytes) r2.0-7; flags m == 0 (r117.2) and m > 1, 2, 3.
L0:
// Prologue: the arguments by an oword block read.
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r47.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// first = (group * 8 + subgroup) * 2 (r116.7); the subgroup leaves if first >= n or k % 32 != 0.
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.4<1>:d     r47.1<0;1,0>:d    4:w               {A@1}
(W)     shl (1|M0)               r2.3<1>:d     r47.8<0;1,0>:ub   1:w              
(W)     add (1|M0)               r116.7<1>:d   r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@1}
(W)     and (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     31:w               {Compacted}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r2.3<0;1,0>:d     0:w               {I@1}
(W&f0.1) cmp (16|M0)  (lt)f0.1   null<1>:d     r116.7<0;1,0>:ud  r2.1<0;1,0>:ud  
(~f0.1) goto (16|M0)                         L11608                  L11608                
L216:
// panels = k / 16; a lane whose first panel is past the end keeps zero sums.
(W)     mov (8|M0)               r115.0<1>:w   0x76543210:v                              
(W)     shr (1|M0)               r116.4<1>:ud  r2.0<0;1,0>:ud    4:w              
(W)     add (8|M0)               r115.8<1>:w   r115.0<1;1,0>:w   8:w               {I@2}
        mov (16|M0)              r56.0<1>:d    r115.0<1;1,0>:uw                 {I@1}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r116.4<0;1,0>:ud  r56.0<1;1,0>:ud  {I@1}
(f0.1)  goto (16|M0)                         L424                  L424                
L312:
        mov (16|M0)              r110.0<1>:ud  0x0:ud                             
        mov (16|M0)              r108.0<1>:ud  0x0:ud                             
        mov (16|M0)              r106.0<1>:ud  0x0:ud                             
        mov (16|M0)              r104.0<1>:ud  0x0:ud                             
        mov (16|M0)              r102.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r100.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r98.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r96.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L424                  L7928                
L424:
        join (16|M0)                         L7928                                
L440:
// Loop set-up: the clamped rows' first panels, the tokens' x distances, the sums = 0, argument copies.
(W)     add (1|M0)               r2.4<1>:d     r2.1<0;1,0>:d     -1:w              
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r2.2<0;1,0>:d     0:w              
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r116.7<0;1,0>:ud  r2.4<0;1,0>:ud   {I@2}
(W)     shr (1|M0)               r117.2<1>:ud  r2.0<0;1,0>:ud    2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r116.8<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r118.0<1>:d   r2.3<0;1,0>:d     r116.4<0;1,0>:d 
(W)     or (1|M0)                r2.3<1>:d     r116.7<0;1,0>:d   1:w              
(W)     shr (1|M0)               r117.3<1>:ud  r2.0<0;1,0>:ud    1:w              
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.3<0;1,0>:ud    r2.4<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               r117.4<1>:d   r117.2<0;1,0>:d   3:w              
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r2.2<0;1,0>:ud    0x1:uw             
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r2.2<0;1,0>:ud    0x2:uw             
        mov (16|M0)              r110.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r106.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r102.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r98.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r108.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r104.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r100.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r96.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r117.2<1>:uw  f0.1<0;1,0>:uw                  
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r116.8<0;1,0>:uw {I@5}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r2.2<0;1,0>:ud    0x3:uw             
(W)     mov (1|M0)               r116.3<1>:d   r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r116.2<1>:d   r1.3<0;1,0>:d                   
(W)     mov (1|M0)               r116.1<1>:d   r1.4<0;1,0>:d                   
(W)     mov (1|M0)               r116.0<1>:d   r1.5<0;1,0>:d                   
(W)     mov (1|M0)               r116.6<1>:d   r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r116.5<1>:d   r1.1<0;1,0>:d                   
(W)     shl (1|M0)               r2.7<1>:d     r117.2<0;1,0>:d   4:w              
(W)     shr (1|M0)               r2.6<1>:ud    r117.2<0;1,0>:ud  28:w              
(W)     shl (1|M0)               r2.5<1>:d     r117.3<0;1,0>:d   4:w              
(W)     shr (1|M0)               r2.4<1>:ud    r117.3<0;1,0>:ud  28:w              
(W)     shr (1|M0)               r2.0<1>:ud    r117.4<0;1,0>:ud  28:w              
(W)     mach (1|M0)              r117.0<1>:d   r2.3<0;1,0>:d     r116.4<0;1,0>:d 
(W)     shl (1|M0)               r2.3<1>:d     r117.4<0;1,0>:d   4:w              
// Panel loop (q = lane, lane + 16, ...): both rows' panel word addresses q8_words + (row * panels + q) * 16,
// their scale dwords q8_scales + (panel / 4) * 4, and token 0's x4 + q * 64. m == 0 skips to the loop end.
L952:
        add (16|M0)              r42.0<1>:d    r118.0<0;1,0>:d   r56.0<1;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        shl (16|M0)              r6.0<1>:d     r42.0<1;1,0>:d    4:w               {Compacted,I@1}
        shr (16|M0)              r4.0<1>:ud    r42.0<1;1,0>:ud   28:w              
        addc (8|M0)              r12.0<1>:ud   r6.0<1;1,0>:ud    r116.3<0;1,0>:ud {AccWrEn,Compacted,I@2}
        add (16|M0)              r24.0<1>:d    r117.0<0;1,0>:d   r56.0<1;1,0>:d   {Compacted,$1.dst}
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r116.2<0>:ud     {I@3}
        addc (8|M8)              r13.0<1>:ud   r7.0<1;1,0>:ud    r116.3<0;1,0>:ud {AccWrEn}
        shl (16|M0)              r6.0<1>:d     r24.0<1;1,0>:d    4:w               {Compacted,I@3}
        add3 (8|M8)              r11.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r116.2<0>:ud    
        and (16|M0)              r4.0<1>:d     r42.0<1;1,0>:d    -4:w               {Compacted}
        addc (8|M0)              r68.0<1>:ud   r116.1<0;1,0>:ud  r4.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
(W)     mov (1|M0)               f0.0<1>:uw    r117.2<0;1,0>:uw                
        add (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud  r116.0<0;1,0>:ud
        addc (8|M8)              r69.0<1>:ud   r116.1<0;1,0>:ud  r5.0<1;1,0>:ud   {AccWrEn}
        shr (16|M0)              r4.0<1>:ud    r24.0<1;1,0>:ud   28:w              
        add (8|M8)               r67.0<1>:ud   acc0.0<1;1,0>:ud  r116.0<0;1,0>:ud
        addc (8|M0)              r64.0<1>:ud   r6.0<1;1,0>:ud    r116.3<0;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M0)              r62.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r116.2<0>:ud     {I@3}
        addc (8|M8)              r65.0<1>:ud   r7.0<1;1,0>:ud    r116.3<0;1,0>:ud {AccWrEn}
        shl (16|M0)              r6.0<1>:d     r56.0<1;1,0>:d    2:w               {Compacted}
        add3 (8|M8)              r63.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r116.2<0>:ud    
        and (16|M0)              r4.0<1>:d     r24.0<1;1,0>:d    -4:w               {Compacted}
        addc (8|M0)              r44.0<1>:ud   r116.1<0;1,0>:ud  r4.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud  r116.0<0;1,0>:ud
        addc (8|M8)              r45.0<1>:ud   r116.1<0;1,0>:ud  r5.0<1;1,0>:ud   {AccWrEn}
        shl (16|M0)              r4.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted}
        add (8|M8)               r41.0<1>:ud   acc0.0<1;1,0>:ud  r116.0<0;1,0>:ud
        shr (16|M0)              r6.0<1>:ud    r6.0<1;1,0>:ud    28:w              
        addc (8|M0)              r50.0<1>:ud   r4.0<1;1,0>:ud    r116.6<0;1,0>:ud {AccWrEn,Compacted,I@3}
        add3 (8|M0)              r48.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r116.5<0>:ud     {I@2}
        addc (8|M8)              r51.0<1>:ud   r5.0<1;1,0>:ud    r116.6<0;1,0>:ud {AccWrEn}
        add3 (8|M8)              r49.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r116.5<0>:ud    
(f0.0)  goto (16|M0)                         L7872                  L7872                
// Row 0, token 0: load.ugm.d32x4 row 0's panel words (r31) and token 0's activations a1, a0, a2, a3
// (x4 + q * 64 + 16, + 0, + 32, + 48); load.ugm.d32 both rows' scale dwords (the half by block & 1). The chain:
// word 1 first, then words 0, 2, 3, each byte 3 down to 0 sign-extended by shifts (asr, or a byte move),
// converted and fma'd into one product; sum[0][0] = fma(product, scale, sum). Row 1's panel words are
// loaded at the end (r19), for the second pass.
L1384:
        addc (8|M0)              r8.0<1>:ud    r50.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@5}
        mov (8|M8)               r5.1<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r3.1<2>:d     r10.0<1;1,0>:d                  
        mov (8|M8)               r5.0<2>:d     r13.0<1;1,0>:d                  
        mov (8|M0)               r3.0<2>:d     r12.0<1;1,0>:d                  
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r51.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@7}
        send.ugm (16|M0)         r31      r3      null:0  0x0            0x08803580           {A@3,$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$2.src}
        add (8|M0)               r11.1<2>:ud   r10.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted,I@3}
        add (8|M8)               r13.1<2>:ud   r3.0<1;1,0>:ud    r49.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M8)               r29.1<2>:d    r49.0<1;1,0>:d                  
        send.ugm (16|M0)         r3       r11     null:0  0x0            0x08803580           {A@2,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r27.1<2>:d    r48.0<1;1,0>:d                  
        addc (8|M0)              r58.0<1>:ud   r50.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        mov (8|M8)               r29.0<2>:d    r51.0<1;1,0>:d                  
        mov (8|M0)               r27.0<2>:d    r50.0<1;1,0>:d                  
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r15      r27     null:0  0x0            0x08803580           {A@2,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M8)              r59.0<1>:ud   r51.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        mov (8|M8)               r60.1<2>:d    r67.0<1;1,0>:d                  
        mov (8|M8)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r52.1<2>:ud   r26.0<1;1,0>:ud   r48.0<1;1,0>:ud  {Compacted,I@4}
        mov (8|M8)               r60.0<2>:d    r69.0<1;1,0>:d                  
        add (8|M8)               r54.1<2>:ud   r23.0<1;1,0>:ud   r49.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r52.0<2>:d    r58.0<1;1,0>:d                  
        mov (8|M8)               r54.0<2>:d    r59.0<1;1,0>:d                  
        mov (8|M0)               r58.1<2>:d    r66.0<1;1,0>:d                  
        mov (8|M0)               r58.0<2>:d    r68.0<1;1,0>:d                  
        and (16|M0)   (eq)f0.0   null<1>:d     r42.0<1;1,0>:d    2:w               {Compacted}
        send.ugm (16|M0)         r66      r58     null:0  0x0            0x08200580           {A@2,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r60.1<2>:d    r41.0<1;1,0>:d                   {$5.src}
        mov (8|M0)               r58.1<2>:d    r40.0<1;1,0>:d                  
        mov (8|M8)               r60.0<2>:d    r45.0<1;1,0>:d                  
        mov (8|M0)               r58.0<2>:d    r44.0<1;1,0>:d                  
        send.ugm (16|M0)         r44      r58     null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$6.src}
        asr (16|M0)              r60.0<1>:d    r33.0<1;1,0>:d    24:w               {Compacted,$2.dst}
        shl (16|M0)              r68.0<1>:d    r33.0<1;1,0>:d    8:w               {Compacted}
        shl (16|M0)              r58.0<1>:d    r33.0<1;1,0>:d    16:w               {Compacted}
        mov (16|M0)              r40.0<1>:f    r60.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r68.0<1>:d    r68.0<1;1,0>:d    24:w               {Compacted,I@2}
        asr (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    24:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (16|M0)              acc0.0<1>:f   r9.0<1;1,0>:f     r40.0<1;1,0>:f   {Compacted,F@1}
        mov (16|M0)              r72.0<1>:f    r68.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r70.0<1>:f    r58.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r72.0<1>:f       {F@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r70.0<1>:f       {F@2}
        shl (16|M0)              r6.0<1>:d     r31.0<1;1,0>:d    16:w               {Compacted,F@1}
        asr (16|M0)              r68.0<1>:d    r31.0<1;1,0>:d    24:w               {Compacted}
        shl (16|M0)              r8.0<1>:d     r31.0<1;1,0>:d    8:w               {Compacted}
        mov (16|M0)              r60.0<1>:f    r33.0<4;1,0>:b                  
        asr (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@3}
        mov (16|M0)              r58.0<1>:f    r68.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@2}
        mov (16|M0)              r80.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r60.0<1>:f       {F@3}
        shl (16|M0)              r6.0<1>:d     r35.0<1;1,0>:d    8:w               {Compacted,F@2}
        mov (16|M0)              r82.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r58.0<1>:f       {$4.dst}
        asr (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r19.0<1;0>:f      r82.0<1>:f       {F@2}
        mov (16|M0)              r90.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@1}
        shl (16|M0)              r4.0<1>:d     r35.0<1;1,0>:d    16:w               {Compacted}
        shl (16|M0)              r6.0<1>:d     r37.0<1;1,0>:d    8:w               {Compacted,F@1}
        asr (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     24:w               {Compacted,I@2}
        asr (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@2}
        mov (16|M0)              r3.0<1>:uw    r66.1<2;1,0>:uw                  {$5.dst}
        mov (16|M0)              r88.0<1>:f    r4.0<1;1,0>:d                    {Compacted,I@3}
        mov (16|M0)              r92.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@2}
        shl (16|M0)              r4.0<1>:d     r37.0<1;1,0>:d    16:w               {Compacted,F@2}
        mov (16|M0)              r6.0<1>:uw    r66.0<2;1,0>:uw                  {F@1}
        asr (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     24:w               {Compacted,I@2}
(f0.0)  sel (16|M0)              r3.0<1>:hf    r6.0<1;1,0>:hf    r3.0<1;1,0>:hf   {I@2}
        and (16|M0)   (eq)f0.0   null<1>:d     r24.0<1;1,0>:d    2:w               {Compacted,F@1}
        asr (16|M0)              r20.0<1>:d    r35.0<1;1,0>:d    24:w               {Compacted}
        mov (16|M0)              r84.0<1>:f    r4.0<1;1,0>:d                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$6.dst}
        mov (16|M0)              r4.0<1>:uw    r44.1<2;1,0>:uw                  {F@1}
        mov (16|M0)              r5.0<1>:uw    r44.0<2;1,0>:uw                 
        mad (16|M0)              r68.0<1>:f    acc0.0<1;0>:f     r17.0<1;0>:f      r80.0<1>:f      
        mov (16|M0)              r74.0<1>:f    r20.0<1;1,0>:d                   {Compacted,I@3}
        send.ugm (16|M0)         r18      r52     null:0  0x0            0x08803580           {A@1,$7} // wr:4+0, rd:8; load.ugm.d32x4.a64
(f0.0)  sel (16|M0)              r114.0<1>:hf  r5.0<1;1,0>:hf    r4.0<1;1,0>:hf   {I@1}
        addc (8|M0)              r4.0<1>:ud    r50.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted,F@1}
        mov (16|M0)              r76.0<1>:f    r31.0<4;1,0>:b                  
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r5.0<1>:ud    r51.0<1;1,0>:ud   0x30:ud              {AccWrEn}
        mov (8|M8)               r17.0<1>:f    r3.8<1;1,0>:hf                  
        mad (16|M0)              acc2.0<1>:f   r68.0<1;0>:f      r15.0<1;0>:f      r76.0<1>:f       {Compacted,F@2}
        mov (8|M0)               r16.0<1>:f    r3.0<1;1,0>:hf                  
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,A@1}
        asr (16|M0)              r8.0<1>:d     r37.0<1;1,0>:d    24:w               {Compacted}
        add (8|M0)               r43.1<2>:ud   r6.0<1;1,0>:ud    r48.0<1;1,0>:ud  {Compacted,I@4}
        add (8|M8)               r45.1<2>:ud   r3.0<1;1,0>:ud    r49.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r43.0<2>:d    r4.0<1;1,0>:d                   
        mov (8|M8)               r45.0<2>:d    r5.0<1;1,0>:d                   
        mov (16|M0)              r94.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@5}
        send.ugm (16|M0)         r3       r43     null:0  0x0            0x08803580           {A@1,$8} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (16|M0)              r86.0<1>:f    r35.0<4;1,0>:b                  
        mov (16|M0)              r78.0<1>:f    r37.0<4;1,0>:b                  
        mad (16|M0)              acc0.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r74.0<1>:f       {$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r90.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r88.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r86.0<1>:f       {F@5}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r94.0<1>:f       {$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r92.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r84.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r78.0<1>:f       {F@7}
        mov (8|M8)               r5.1<2>:d     r63.0<1;1,0>:d                   {F@2}
        mov (8|M0)               r3.1<2>:d     r62.0<1;1,0>:d                   {F@1}
        mov (8|M8)               r5.0<2>:d     r65.0<1;1,0>:d                  
        mov (8|M0)               r3.0<2>:d     r64.0<1;1,0>:d                  
        mad (16|M0)              r96.0<1>:f    r96.0<1;0>:f      acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
        send.ugm (16|M0)         r19      r3      null:0  0x0            0x08803580           {A@1,$1} // wr:4+0, rd:8; load.ugm.d32x4.a64
(~f1.1) goto (16|M0)                         L4952                  L4952                
// Row 0, token 1 (m > 1): load.ugm.d32x4 the activations at x + k (from cache), the same chain.
L2848:
        addc (8|M0)              r68.0<1>:ud   r50.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,F@1}
        add3 (8|M0)              r66.0<1>:ud   acc0.0<1;0>:ud    r48.0<1;0>:ud     r2.6<0>:ud      
        addc (8|M8)              r69.0<1>:ud   r51.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r62.1<2>:d    r66.0<1;1,0>:d                   {I@2}
        add3 (8|M8)              r67.0<1>:ud   acc0.0<1;0>:ud    r49.0<1;0>:ud     r2.6<0>:ud      
        addc (8|M0)              r4.0<1>:ud    r68.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,$1.src}
        mov (8|M0)               r62.0<2>:d    r68.0<1;1,0>:d                  
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r5.0<1>:ud    r69.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@6}
        add (8|M0)               r31.1<2>:ud   r6.0<1;1,0>:ud    r66.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r33.0<2>:d    r5.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r31.0<2>:d    r4.0<1;1,0>:d                   
        add (8|M8)               r33.1<2>:ud   r3.0<1;1,0>:ud    r67.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r64.1<2>:d    r67.0<1;1,0>:d                  
        send.ugm (16|M0)         r3       r31     null:0  0x0            0x08803580           {A@2,$9} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M8)               r64.0<2>:d    r69.0<1;1,0>:d                  
        send.ugm (16|M0)         r31      r62     null:0  0x0            0x08803580           {A@1,$10} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mul (16|M0)              acc0.0<1>:f   r9.0<1;1,0>:f     r40.0<1;1,0>:f   {Compacted,$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r72.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r70.0<1>:f      
        mad (16|M0)              r64.0<1>:f    acc0.0<1;0>:f     r3.0<1;0>:f       r60.0<1>:f       {$10.src}
        addc (8|M0)              r4.0<1>:ud    r68.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,A@1}
        mad (16|M0)              acc2.0<1>:f   r64.0<1;0>:f      r37.0<1;0>:f      r58.0<1>:f       {Compacted,$10.dst}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r5.0<1>:ud    r69.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        add (8|M0)               r62.1<2>:ud   r6.0<1;1,0>:ud    r66.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r64.0<2>:d    r5.0<1;1,0>:d                    {A@1}
        mov (8|M0)               r62.0<2>:d    r4.0<1;1,0>:d                   
        add (8|M8)               r64.1<2>:ud   r3.0<1;1,0>:ud    r67.0<1;1,0>:ud  {Compacted,I@3}
        send.ugm (16|M0)         r3       r62     null:0  0x0            0x08803580           {A@1,$11} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r82.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r80.0<1>:f      
        mad (16|M0)              r64.0<1>:f    acc0.0<1;0>:f     r31.0<1;0>:f      r76.0<1>:f       {$11.src}
        addc (8|M0)              r32.0<1>:ud   r68.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted,A@1}
        mad (16|M0)              acc2.0<1>:f   r64.0<1;0>:f      r9.0<1;0>:f       r74.0<1>:f       {Compacted,$11.dst}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r33.0<1>:ud   r69.0<1;1,0>:ud   0x30:ud              {AccWrEn}
        add (8|M0)               r62.1<2>:ud   r10.0<1;1,0>:ud   r66.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r64.0<2>:d    r33.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r62.0<2>:d    r32.0<1;1,0>:d                  
        add (8|M8)               r64.1<2>:ud   r9.0<1;1,0>:ud    r67.0<1;1,0>:ud  {Compacted,I@3}
        send.ugm (16|M0)         r31      r62     null:0  0x0            0x08803580           {A@1,$12} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   acc2.0<1;0>:f     r7.0<1;0>:f       r90.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r88.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r86.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r37.0<1;0>:f      r94.0<1>:f       {$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r35.0<1;0>:f      r92.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r84.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r31.0<1;0>:f      r78.0<1>:f      
        mad (16|M0)              r100.0<1>:f   r100.0<1;0>:f     acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
(~f1.0) goto (16|M0)                         L4952                  L4952                
// Row 0, token 2 (m > 2): x + 2k.
L3552:
        addc (8|M0)              r68.0<1>:ud   r50.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r66.0<1>:ud   acc0.0<1;0>:ud    r48.0<1;0>:ud     r2.4<0>:ud      
        addc (8|M8)              r69.0<1>:ud   r51.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r62.1<2>:d    r66.0<1;1,0>:d                   {I@2}
        add3 (8|M8)              r67.0<1>:ud   acc0.0<1;0>:ud    r49.0<1;0>:ud     r2.4<0>:ud      
        addc (8|M0)              r4.0<1>:ud    r68.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted}
        mov (8|M0)               r62.0<2>:d    r68.0<1;1,0>:d                  
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r5.0<1>:ud    r69.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@6}
        add (8|M0)               r31.1<2>:ud   r6.0<1;1,0>:ud    r66.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r33.0<2>:d    r5.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r31.0<2>:d    r4.0<1;1,0>:d                   
        add (8|M8)               r33.1<2>:ud   r3.0<1;1,0>:ud    r67.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r64.1<2>:d    r67.0<1;1,0>:d                  
        send.ugm (16|M0)         r3       r31     null:0  0x0            0x08803580           {A@2,$13} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M8)               r64.0<2>:d    r69.0<1;1,0>:d                  
        send.ugm (16|M0)         r31      r62     null:0  0x0            0x08803580           {A@1,$14} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mul (16|M0)              acc0.0<1>:f   r9.0<1;1,0>:f     r40.0<1;1,0>:f   {Compacted,$13.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r72.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r70.0<1>:f      
        mad (16|M0)              r64.0<1>:f    acc0.0<1;0>:f     r3.0<1;0>:f       r60.0<1>:f       {$14.src}
        addc (8|M0)              r4.0<1>:ud    r68.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,A@1}
        mad (16|M0)              acc2.0<1>:f   r64.0<1;0>:f      r37.0<1;0>:f      r58.0<1>:f       {Compacted,$14.dst}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r5.0<1>:ud    r69.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        add (8|M0)               r62.1<2>:ud   r6.0<1;1,0>:ud    r66.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r64.0<2>:d    r5.0<1;1,0>:d                    {A@1}
        mov (8|M0)               r62.0<2>:d    r4.0<1;1,0>:d                   
        add (8|M8)               r64.1<2>:ud   r3.0<1;1,0>:ud    r67.0<1;1,0>:ud  {Compacted,I@3}
        send.ugm (16|M0)         r3       r62     null:0  0x0            0x08803580           {A@1,$15} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r82.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r80.0<1>:f      
        mad (16|M0)              r64.0<1>:f    acc0.0<1;0>:f     r31.0<1;0>:f      r76.0<1>:f       {$15.src}
        addc (8|M0)              r32.0<1>:ud   r68.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted,A@1}
        mad (16|M0)              acc2.0<1>:f   r64.0<1;0>:f      r9.0<1;0>:f       r74.0<1>:f       {Compacted,$15.dst}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r33.0<1>:ud   r69.0<1;1,0>:ud   0x30:ud              {AccWrEn}
        add (8|M0)               r62.1<2>:ud   r10.0<1;1,0>:ud   r66.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r64.0<2>:d    r33.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r62.0<2>:d    r32.0<1;1,0>:d                  
        add (8|M8)               r64.1<2>:ud   r9.0<1;1,0>:ud    r67.0<1;1,0>:ud  {Compacted,I@3}
        send.ugm (16|M0)         r31      r62     null:0  0x0            0x08803580           {A@1,$0} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   acc2.0<1;0>:f     r7.0<1;0>:f       r90.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r88.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r86.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r37.0<1;0>:f      r94.0<1>:f       {$0.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r35.0<1;0>:f      r92.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r84.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r31.0<1;0>:f      r78.0<1>:f      
        mad (16|M0)              r104.0<1>:f   r104.0<1;0>:f     acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
(~f0.1) goto (16|M0)                         L4952                  L4952                
// Row 0, token 3 (m > 3): x + 3k.
L4256:
        addc (8|M0)              r64.0<1>:ud   r50.0<1;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r62.0<1>:ud   acc0.0<1;0>:ud    r48.0<1;0>:ud     r2.0<0>:ud      
        addc (8|M8)              r65.0<1>:ud   r51.0<1;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r63.0<1>:ud   acc0.0<1;0>:ud    r49.0<1;0>:ud     r2.0<0>:ud      
        addc (8|M0)              r4.0<1>:ud    r64.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@4}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r5.0<1>:ud    r65.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@4}
        add (8|M0)               r31.1<2>:ud   r6.0<1;1,0>:ud    r62.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r33.0<2>:d    r5.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r31.0<2>:d    r4.0<1;1,0>:d                   
        add (8|M8)               r33.1<2>:ud   r3.0<1;1,0>:ud    r63.0<1;1,0>:ud  {Compacted,I@3}
        send.ugm (16|M0)         r3       r31     null:0  0x0            0x08803580           {A@1,$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mul (16|M0)              acc0.0<1>:f   r9.0<1;1,0>:f     r40.0<1;1,0>:f   {Compacted,$2.dst}
        mov (8|M8)               r41.1<2>:d    r63.0<1;1,0>:d                   {F@1}
        mov (8|M0)               r39.1<2>:d    r62.0<1;1,0>:d                  
        mov (8|M8)               r41.0<2>:d    r65.0<1;1,0>:d                  
        mov (8|M0)               r39.0<2>:d    r64.0<1;1,0>:d                  
        send.ugm (16|M0)         r31      r39     null:0  0x0            0x08803580           {A@1,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r72.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r70.0<1>:f      
        mad (16|M0)              r40.0<1>:f    acc0.0<1;0>:f     r3.0<1;0>:f       r60.0<1>:f       {$3.src}
        addc (8|M0)              r4.0<1>:ud    r64.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,A@1}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r5.0<1>:ud    r65.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
        mad (16|M0)              acc0.0<1>:f   r40.0<1;0>:f      r37.0<1;0>:f      r58.0<1>:f       {Compacted,A@1}
        mov (8|M8)               r39.0<2>:d    r5.0<1;1,0>:d                    {F@1}
        add (8|M0)               r37.1<2>:ud   r6.0<1;1,0>:ud    r62.0<1;1,0>:ud  {Compacted}
        add (8|M8)               r39.1<2>:ud   r3.0<1;1,0>:ud    r63.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r37.0<2>:d    r4.0<1;1,0>:d                   
        send.ugm (16|M0)         r3       r37     null:0  0x0            0x08803580           {A@1,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r35.0<1;0>:f      r82.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r80.0<1>:f      
        mad (16|M0)              r40.0<1>:f    acc0.0<1;0>:f     r31.0<1;0>:f      r76.0<1>:f       {$4.src}
        addc (8|M0)              r32.0<1>:ud   r64.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted,A@1}
        mad (16|M0)              acc2.0<1>:f   r40.0<1;0>:f      r9.0<1;0>:f       r74.0<1>:f       {Compacted,$4.dst}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r33.0<1>:ud   r65.0<1;1,0>:ud   0x30:ud              {AccWrEn}
        add (8|M0)               r39.1<2>:ud   r10.0<1;1,0>:ud   r62.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r41.0<2>:d    r33.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r39.0<2>:d    r32.0<1;1,0>:d                  
        add (8|M8)               r41.1<2>:ud   r9.0<1;1,0>:ud    r63.0<1;1,0>:ud  {Compacted,I@3}
        send.ugm (16|M0)         r31      r39     null:0  0x0            0x08803580           {A@1,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mad (16|M0)              acc0.0<1>:f   acc2.0<1;0>:f     r7.0<1;0>:f       r90.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r88.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r86.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r37.0<1;0>:f      r94.0<1>:f       {$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r35.0<1;0>:f      r92.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r84.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r31.0<1;0>:f      r78.0<1>:f      
        mad (16|M0)              r108.0<1>:f   r108.0<1;0>:f     acc0.0<1;0>:f     r16.0<1>:f       {Compacted}
// Row 1, token 0: load.ugm.d32x4 the activations again (from cache), the chain with row 1's words and scale
// (rows outer, tokens inner keeps one row's converted weights live at a time, without spills).
L4952:
        join (16|M0)                         L7872                                
L4968:
        send.ugm (16|M0)         r3       r11     null:0  0x0            0x08803580           {A@6,$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,F@1}
        send.ugm (16|M0)         r11      r27     null:0  0x0            0x08803580           {$7} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r35      r52     null:0  0x0            0x08803580           {$8} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r27      r43     null:0  0x0            0x08803580           {$9} // wr:4+0, rd:8; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$8.src}
        shl (16|M0)              r54.0<1>:d    r21.0<1;1,0>:d    8:w               {Compacted,$1.dst}
        asr (16|M0)              r44.0<1>:d    r21.0<1;1,0>:d    24:w               {Compacted,$9.src}
        shl (16|M0)              r52.0<1>:d    r21.0<1;1,0>:d    16:w               {Compacted}
        asr (16|M0)              r54.0<1>:d    r54.0<1;1,0>:d    24:w               {Compacted,I@3}
        mov (16|M0)              r80.0<1>:f    r44.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r52.0<1>:d    r52.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r78.0<1>:f    r54.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r76.0<1>:f    r52.0<1;1,0>:d                   {Compacted,I@1}
        mov (16|M0)              r74.0<1>:f    r21.0<4;1,0>:b                  
        mov (16|M0)              r66.0<1>:f    r19.0<4;1,0>:b                  
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              acc0.0<1>:f   r9.0<1;1,0>:f     r80.0<1;1,0>:f   {Compacted,F@5}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r7.0<1;0>:f       r78.0<1>:f       {F@5}
        shl (16|M0)              r8.0<1>:d     r19.0<1;1,0>:d    8:w               {Compacted,F@1}
        asr (16|M0)              r44.0<1>:d    r19.0<1;1,0>:d    24:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r5.0<1;0>:f       r76.0<1>:f      
        asr (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@2}
        mov (16|M0)              r72.0<1>:f    r44.0<1;1,0>:d                   {Compacted,I@2}
        shl (16|M0)              r6.0<1>:d     r19.0<1;1,0>:d    16:w               {Compacted,F@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r74.0<1>:f      
        mov (16|M0)              r70.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@2}
        asr (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     24:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r72.0<1>:f       {F@3}
        mov (16|M0)              r68.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r70.0<1>:f       {F@3}
        asr (16|M0)              r6.0<1>:d     r23.0<1;1,0>:d    24:w               {Compacted,F@2}
        shl (16|M0)              r8.0<1>:d     r23.0<1;1,0>:d    8:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r68.0<1>:f      
        mov (16|M0)              r60.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@2}
        asr (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@1}
        shl (16|M0)              r4.0<1>:d     r23.0<1;1,0>:d    16:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r66.0<1>:f      
        mov (16|M0)              r58.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@2}
        asr (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     24:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r41.0<1;0>:f      r60.0<1>:f       {F@3}
        mov (16|M0)              r54.0<1>:f    r4.0<1;1,0>:d                    {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r39.0<1;0>:f      r58.0<1>:f       {F@3}
        mov (16|M0)              r52.0<1>:f    r23.0<4;1,0>:b                  
        asr (16|M0)              r6.0<1>:d     r25.0<1;1,0>:d    24:w               {Compacted}
        shl (16|M0)              r8.0<1>:d     r25.0<1;1,0>:d    8:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r37.0<1;0>:f      r54.0<1>:f       {F@3}
        mov (16|M0)              r44.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@2}
        asr (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     24:w               {Compacted,I@1}
        shl (16|M0)              r4.0<1>:d     r25.0<1;1,0>:d    16:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r35.0<1;0>:f      r52.0<1>:f       {F@3}
        mov (16|M0)              r42.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@2}
        asr (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     24:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r44.0<1>:f       {F@3}
        mov (16|M0)              r38.0<1>:f    r4.0<1;1,0>:d                    {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r31.0<1;0>:f      r42.0<1>:f       {F@3}
        mov (16|M0)              r4.0<1>:f     r25.0<4;1,0>:b                  
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r29.0<1;0>:f      r38.0<1>:f       {F@3}
        mov (8|M8)               r41.0<1>:f    r114.8<1;1,0>:hf                
        mov (8|M0)               r40.0<1>:f    r114.0<1;1,0>:hf                
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r27.0<1;0>:f      r4.0<1>:f        {F@4}
        mad (16|M0)              r98.0<1>:f    r98.0<1;0>:f      acc0.0<1;0>:f     r40.0<1>:f       {Compacted,F@2}
(~f1.1) goto (16|M0)                         L7872                  L7872                
// Row 1, token 1 (m > 1).
L5704:
        addc (8|M0)              r12.0<1>:ud   r50.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r48.0<1;0>:ud     r2.6<0>:ud      
        addc (8|M8)              r13.0<1>:ud   r51.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r11.0<1>:ud   acc0.0<1;0>:ud    r49.0<1;0>:ud     r2.6<0>:ud      
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@4}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@4}
        add (8|M0)               r6.1<2>:ud    r16.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r8.1<2>:ud    r3.0<1;1,0>:ud    r11.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r15.0<1;1,0>:d                  
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r22      r6      null:0  0x0            0x08803580           {A@2,$10} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r6.0<2>:d     r12.0<1;1,0>:d                   {$10.src}
        mov (8|M8)               r8.0<2>:d     r13.0<1;1,0>:d                  
        mov (8|M0)               r6.1<2>:d     r10.0<1;1,0>:d                  
        mov (8|M8)               r8.1<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r30      r6      null:0  0x0            0x08803580           {A@2,$11} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$11.src}
        add (8|M0)               r6.1<2>:ud    r16.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r8.1<2>:ud    r3.0<1;1,0>:ud    r11.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r15.0<1;1,0>:d                  
        send.ugm (16|M0)         r14      r6      null:0  0x0            0x08803580           {A@1,$12} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M0)              r6.0<1>:ud    r12.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted,$12.src}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r13.0<1;1,0>:ud   0x30:ud              {AccWrEn}
        add (8|M0)               r62.1<2>:ud   r8.0<1;1,0>:ud    r10.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r62.0<2>:d    r6.0<1;1,0>:d                   
        add (8|M8)               r64.1<2>:ud   r3.0<1;1,0>:ud    r11.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r64.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (16|M0)         r6       r62     null:0  0x0            0x08803580           {A@1,$13} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mul (16|M0)              acc0.0<1>:f   r28.0<1;1,0>:f    r80.0<1;1,0>:f   {Compacted,$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r78.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r76.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r72.0<1>:f       {$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r68.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r60.0<1>:f       {$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r52.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r44.0<1>:f       {$13.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r42.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r38.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r4.0<1>:f       
        mad (16|M0)              r102.0<1>:f   r102.0<1;0>:f     acc0.0<1;0>:f     r40.0<1>:f       {Compacted}
(~f1.0) goto (16|M0)                         L7872                  L7872                
// Row 1, token 2 (m > 2).
L6432:
        addc (8|M0)              r12.0<1>:ud   r50.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r48.0<1;0>:ud     r2.4<0>:ud      
        addc (8|M8)              r13.0<1>:ud   r51.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r11.0<1>:ud   acc0.0<1;0>:ud    r49.0<1;0>:ud     r2.4<0>:ud      
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@4}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@4}
        add (8|M0)               r6.1<2>:ud    r16.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r8.1<2>:ud    r3.0<1;1,0>:ud    r11.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r15.0<1;1,0>:d                  
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r22      r6      null:0  0x0            0x08803580           {A@2,$14} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r6.0<2>:d     r12.0<1;1,0>:d                   {$14.src}
        mov (8|M8)               r8.0<2>:d     r13.0<1;1,0>:d                  
        mov (8|M0)               r6.1<2>:d     r10.0<1;1,0>:d                  
        mov (8|M8)               r8.1<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r30      r6      null:0  0x0            0x08803580           {A@2,$15} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r6.1<2>:ud    r16.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r8.1<2>:ud    r3.0<1;1,0>:ud    r11.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r15.0<1;1,0>:d                  
        send.ugm (16|M0)         r14      r6      null:0  0x0            0x08803580           {A@1,$0} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M0)              r6.0<1>:ud    r12.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted,$0.src}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r13.0<1;1,0>:ud   0x30:ud              {AccWrEn}
        add (8|M0)               r62.1<2>:ud   r8.0<1;1,0>:ud    r10.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r62.0<2>:d    r6.0<1;1,0>:d                   
        add (8|M8)               r64.1<2>:ud   r3.0<1;1,0>:ud    r11.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r64.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (16|M0)         r6       r62     null:0  0x0            0x08803580           {A@1,$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mul (16|M0)              acc0.0<1>:f   r28.0<1;1,0>:f    r80.0<1;1,0>:f   {Compacted,$14.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r78.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r76.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r72.0<1>:f       {$15.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r68.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r60.0<1>:f       {$0.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r52.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r44.0<1>:f       {$2.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r42.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r38.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r4.0<1>:f       
        mad (16|M0)              r106.0<1>:f   r106.0<1;0>:f     acc0.0<1;0>:f     r40.0<1>:f       {Compacted}
(~f0.1) goto (16|M0)                         L7872                  L7872                
// Row 1, token 3 (m > 3).
L7160:
        addc (8|M0)              r12.0<1>:ud   r50.0<1;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r48.0<1;0>:ud     r2.0<0>:ud      
        addc (8|M8)              r13.0<1>:ud   r51.0<1;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r11.0<1>:ud   acc0.0<1;0>:ud    r49.0<1;0>:ud     r2.0<0>:ud      
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@4}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@4}
        add (8|M0)               r6.1<2>:ud    r16.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r8.1<2>:ud    r3.0<1;1,0>:ud    r11.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r15.0<1;1,0>:d                  
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r22      r6      null:0  0x0            0x08803580           {A@2,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r6.0<2>:d     r12.0<1;1,0>:d                   {$3.src}
        mov (8|M8)               r8.0<2>:d     r13.0<1;1,0>:d                  
        mov (8|M0)               r6.1<2>:d     r10.0<1;1,0>:d                  
        mov (8|M8)               r8.1<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r30      r6      null:0  0x0            0x08803580           {A@2,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$4.src}
        add (8|M0)               r6.1<2>:ud    r16.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r8.1<2>:ud    r3.0<1;1,0>:ud    r11.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r15.0<1;1,0>:d                  
        send.ugm (16|M0)         r14      r6      null:0  0x0            0x08803580           {A@1,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M0)              r6.0<1>:ud    r12.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted,$5.src}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r13.0<1;1,0>:ud   0x30:ud              {AccWrEn}
        add (8|M0)               r48.1<2>:ud   r8.0<1;1,0>:ud    r10.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r48.0<2>:d    r6.0<1;1,0>:d                   
        add (8|M8)               r50.1<2>:ud   r3.0<1;1,0>:ud    r11.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r50.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (16|M0)         r6       r48     null:0  0x0            0x08803580           {A@1,$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mul (16|M0)              acc0.0<1>:f   r28.0<1;1,0>:f    r80.0<1;1,0>:f   {Compacted,$3.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r78.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r76.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r72.0<1>:f       {$4.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r68.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r60.0<1>:f       {$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r52.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r44.0<1>:f       {$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r42.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r38.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r4.0<1>:f       
        mad (16|M0)              r110.0<1>:f   r110.0<1;0>:f     acc0.0<1;0>:f     r40.0<1>:f       {Compacted}
L7872:
        join (16|M0)                         L7928                                
// q += 16; loop while q < panels.
L7888:
        add (16|M0)              r56.0<1>:d    r56.0<1;1,0>:d    16:w               {Compacted}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r56.0<1;1,0>:ud   r116.4<0;1,0>:ud {I@1}
(f0.0)  goto.b (16|M0)                       L7928                  L952                
L7928:
        join (16|M0)                         L11608                                
// Epilogue, per token t < m and row r: sum16, the 16 lanes' values added pairwise in the order Vulkan's
// subgroupAdd uses (((a0+a1)+(a2+a3))+((a4+a5)+(a6+a7))) + (the same for a8..a15), from the two halves'
// registers; lane 0 stores y[t * n + first + r] (store.ugm.d32x1t). A second row past n is not stored.
L7944:
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r2.2<0;1,0>:d     0:w              
(f1.1)  goto (16|M0)                         L11608                  L11608                
L7976:
(W)     shl (1|M0)               r2.0<1>:d     r116.7<0;1,0>:d   2:w               {Compacted}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r115.0<1;1,0>:w   0:w              
        sync.nop                             null                             {Compacted,$1.src}
(W)     addc (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,A@1}
(W)     shr (1|M0)               r2.3<1>:ud    r116.7<0;1,0>:ud  30:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (4|M0)               r4.0<1>:f     r96.0<1;1,0>:f                  
(W)     mov (4|M0)               r2.4<1>:f     r96.4<1;1,0>:f                  
(W)     mov (4|M0)               r5.0<1>:f     r97.0<1;1,0>:f                  
(W)     mov (4|M0)               r3.4<1>:f     r97.4<1;1,0>:f                  
(W)     add3 (1|M0)              r2.0<1>:ud    r2.0<0;0>:ud      r2.3<0;0>:ud      r1.7<0>:ud       {I@1}
(~f1.0) goto (16|M0)                         L8432                  L8432                
L8144:
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {F@4}
(W)     add (1|M0)               r2.3<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f    {I@2}
(W)     add (1|M0)               r5.4<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@5}
(W)     add (1|M0)               r5.5<1>:f     r4.4<0;1,0>:f     r2.3<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.3<1>:f     r2.6<0;1,0>:f     r2.7<0;1,0>:f   
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r5.4<0;1,0>:f     r2.3<0;1,0>:f    {F@2}
(W)     mov (1|M0)               r6.0<2>:d     r3.0<0;1,0>:d                   
(W)     add (1|M0)               r2.6<1>:f     r5.5<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r5.2<0;1,0>:f     r5.3<0;1,0>:f   
(W)     mov (1|M0)               r6.1<2>:d     r2.0<0;1,0>:d                   
(W)     add (1|M0)               r2.5<1>:f     r2.4<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.4<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r3.6<0;1,0>:f     r3.7<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r2.4<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r2.5<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.0<1>:f     r2.6<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     send.ugm (1|M0)          null     r6      r4:1    0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8432:
        join (16|M0)                         L11608                                
// Token 0, row first + 1.
L8448:
(W)     or (1|M0)                r2.3<1>:d     r116.7<0;1,0>:d   1:w              
        cmp (16|M0)   (eq)f0.0   null<1>:w     r115.0<1;1,0>:w   0:w              
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r2.3<0;1,0>:ud    r2.1<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r5.8<1>:hf    0x1:hf                             
(W)     mov (4|M0)               r5.0<1>:f     r98.0<1;1,0>:f                  
(f0.0)  sel (16|M0)              acc0.0<1>:uw  r5.8<0;1,0>:uw    0x0:uw              {F@2}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r5.8<0;1,0>:uw    0x0:uw             
        and (16|M0)   (ne)f0.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     mov (4|M0)               r2.4<1>:f     r98.4<1;1,0>:f                  
(W)     mov (4|M0)               r6.0<1>:f     r99.0<1;1,0>:f                   {$7.src}
(W)     mov (4|M0)               r3.4<1>:f     r99.4<1;1,0>:f                  
(~f0.0) goto (16|M0)                         L8944                  L8944                
L8640:
(W)     add (1|M0)               r5.4<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f    {A@3}
(W)     add (1|M0)               r2.3<1>:f     r5.2<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r6.4<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@5}
(W)     add (1|M0)               r6.5<1>:f     r5.4<0;1,0>:f     r2.3<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.3<1>:f     r2.6<0;1,0>:f     r2.7<0;1,0>:f   
(W)     add (1|M0)               r2.4<1>:f     r6.0<0;1,0>:f     r6.1<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r6.4<0;1,0>:f     r2.3<0;1,0>:f    {F@2}
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     add (1|M0)               r2.6<1>:f     r6.5<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f   
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.5<1>:f     r2.4<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.4<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r3.6<0;1,0>:f     r3.7<0;1,0>:f   
(W)     add (1|M0)               r4.1<2>:ud    r4.0<0;1,0>:ud    r2.0<0;1,0>:ud   {Compacted,I@1}
(W)     add (1|M0)               r2.3<1>:f     r2.4<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r4.0<2>:d     r5.0<0;1,0>:d                   
(W)     add (1|M0)               r2.3<1>:f     r2.5<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.0<1>:f     r2.6<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8944:
        join (16|M0)                         L11608                                
// Token 1 (m > 1), rows first and first + 1.
L8960:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r2.2<0;1,0>:d     1:w              
(f0.1)  goto (16|M0)                         L11608                  L11608                
L8992:
(W)     shl (1|M0)               r2.3<1>:d     r2.1<0;1,0>:d     2:w              
        cmp (16|M0)   (eq)f1.1   null<1>:w     r115.0<1;1,0>:w   0:w              
(W)     addc (1|M0)              r7.0<1>:ud    r3.0<0;1,0>:ud    r2.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r2.4<1>:ud    r2.1<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$8.src}
(W)     mov (4|M0)               r5.0<1>:f     r101.0<1;1,0>:f                 
(W)     mov (4|M0)               r3.4<1>:f     r101.4<1;1,0>:f                 
(W)     add3 (1|M0)              r4.4<1>:ud    r4.0<0;0>:ud      r2.0<0;0>:ud      r2.4<0>:ud       {I@1}
(W)     mov (4|M0)               r4.0<1>:f     r100.0<1;1,0>:f                  {I@1}
(W)     mov (4|M0)               r2.4<1>:f     r100.4<1;1,0>:f                 
(~f1.1) goto (16|M0)                         L9448                  L9448                
L9160:
(W)     add (1|M0)               r4.5<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.3<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r4.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@3}
(W)     add (1|M0)               r4.1<1>:f     r4.5<0;1,0>:f     r2.3<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.3<1>:f     r2.6<0;1,0>:f     r2.7<0;1,0>:f   
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r4.0<0;1,0>:f     r2.3<0;1,0>:f    {F@2}
(W)     mov (1|M0)               r6.0<2>:d     r7.0<0;1,0>:d                   
(W)     add (1|M0)               r2.6<1>:f     r4.1<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r5.2<0;1,0>:f     r5.3<0;1,0>:f   
(W)     mov (1|M0)               r6.1<2>:d     r4.4<0;1,0>:d                   
(W)     add (1|M0)               r2.5<1>:f     r2.4<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.4<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r3.6<0;1,0>:f     r3.7<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r2.4<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r2.5<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.0<1>:f     r2.6<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     send.ugm (1|M0)          null     r6      r4:1    0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9448:
        join (16|M0)                         L11608                                
L9464:
(W)     mov (4|M0)               r4.0<1>:f     r102.0<1;1,0>:f                  {$9.src}
(W)     mov (4|M0)               r2.4<1>:ud    r102.4<1;1,0>:ud                
(W)     mov (4|M0)               r5.0<1>:f     r103.0<1;1,0>:f                 
(W)     mov (4|M0)               r3.4<1>:ud    r103.4<1;1,0>:ud                
(~f0.0) goto (16|M0)                         L9856                  L9856                
L9544:
(W)     add (1|M0)               r4.5<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.3<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r4.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {I@3}
(W)     add (1|M0)               r4.1<1>:f     r4.5<0;1,0>:f     r2.3<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.3<1>:f     r2.6<0;1,0>:f     r2.7<0;1,0>:f   
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r4.0<0;1,0>:f     r2.3<0;1,0>:f    {F@2}
(W)     addc (1|M0)              r5.0<1>:ud    r7.0<0;1,0>:ud    0x4:ud              {AccWrEn,F@2}
(W)     add (1|M0)               r2.6<1>:f     r4.1<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r5.2<0;1,0>:f     r5.3<0;1,0>:f   
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.5<1>:f     r2.4<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.4<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f    {I@4}
(W)     add (1|M0)               r2.3<1>:f     r3.6<0;1,0>:f     r3.7<0;1,0>:f   
(W)     add (1|M0)               r4.1<2>:ud    r4.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
(W)     add (1|M0)               r2.3<1>:f     r2.4<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r4.0<2>:d     r5.0<0;1,0>:d                   
(W)     add (1|M0)               r2.3<1>:f     r2.5<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.0<1>:f     r2.6<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9856:
        join (16|M0)                         L11608                                
// Token 2 (m > 2).
L9872:
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r2.2<0;1,0>:ud    0x2:uw             
(~f1.0) goto (16|M0)                         L11608                  L11608                
L9904:
(W)     shl (1|M0)               r2.3<1>:d     r2.1<0;1,0>:d     3:w              
        cmp (16|M0)   (eq)f0.1   null<1>:w     r115.0<1;1,0>:w   0:w              
(W)     addc (1|M0)              r7.0<1>:ud    r3.0<0;1,0>:ud    r2.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r2.4<1>:ud    r2.1<0;1,0>:ud    29:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$10.src}
(W)     mov (4|M0)               r5.0<1>:f     r105.0<1;1,0>:f                 
(W)     mov (4|M0)               r3.4<1>:f     r105.4<1;1,0>:f                 
(W)     add3 (1|M0)              r4.4<1>:ud    r4.0<0;0>:ud      r2.0<0;0>:ud      r2.4<0>:ud       {I@1}
(W)     mov (4|M0)               r4.0<1>:f     r104.0<1;1,0>:f                  {I@1}
(W)     mov (4|M0)               r2.4<1>:f     r104.4<1;1,0>:f                 
(~f0.1) goto (16|M0)                         L10360                  L10360                
L10072:
(W)     add (1|M0)               r4.5<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.3<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r4.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {F@3}
(W)     add (1|M0)               r4.1<1>:f     r4.5<0;1,0>:f     r2.3<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.3<1>:f     r2.6<0;1,0>:f     r2.7<0;1,0>:f   
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r4.0<0;1,0>:f     r2.3<0;1,0>:f    {F@2}
(W)     mov (1|M0)               r6.0<2>:d     r7.0<0;1,0>:d                   
(W)     add (1|M0)               r2.6<1>:f     r4.1<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r5.2<0;1,0>:f     r5.3<0;1,0>:f   
(W)     mov (1|M0)               r6.1<2>:d     r4.4<0;1,0>:d                   
(W)     add (1|M0)               r2.5<1>:f     r2.4<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.4<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r3.6<0;1,0>:f     r3.7<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r2.4<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r2.5<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.0<1>:f     r2.6<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     send.ugm (1|M0)          null     r6      r4:1    0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10360:
        join (16|M0)                         L11608                                
L10376:
(W)     mov (4|M0)               r4.0<1>:f     r106.0<1;1,0>:f                  {$11.src}
(W)     mov (4|M0)               r2.4<1>:ud    r106.4<1;1,0>:ud                
(W)     mov (4|M0)               r5.0<1>:f     r107.0<1;1,0>:f                 
(W)     mov (4|M0)               r3.4<1>:ud    r107.4<1;1,0>:ud                
(~f0.0) goto (16|M0)                         L10768                  L10768                
L10456:
(W)     add (1|M0)               r4.5<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.3<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r4.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {I@3}
(W)     add (1|M0)               r4.1<1>:f     r4.5<0;1,0>:f     r2.3<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.3<1>:f     r2.6<0;1,0>:f     r2.7<0;1,0>:f   
(W)     add (1|M0)               r2.4<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r4.0<0;1,0>:f     r2.3<0;1,0>:f    {F@2}
(W)     addc (1|M0)              r5.0<1>:ud    r7.0<0;1,0>:ud    0x4:ud              {AccWrEn,F@2}
(W)     add (1|M0)               r2.6<1>:f     r4.1<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r5.2<0;1,0>:f     r5.3<0;1,0>:f   
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.5<1>:f     r2.4<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.4<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f    {I@4}
(W)     add (1|M0)               r2.3<1>:f     r3.6<0;1,0>:f     r3.7<0;1,0>:f   
(W)     add (1|M0)               r4.1<2>:ud    r4.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@1}
(W)     add (1|M0)               r2.3<1>:f     r2.4<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     mov (1|M0)               r4.0<2>:d     r5.0<0;1,0>:d                   
(W)     add (1|M0)               r2.3<1>:f     r2.5<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.0<1>:f     r2.6<0;1,0>:f     r2.3<0;1,0>:f    {F@1}
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10768:
        join (16|M0)                         L11608                                
// Token 3 (m > 3).
L10784:
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r2.2<0;1,0>:d     3:w              
(f1.1)  goto (16|M0)                         L11608                  L11608                
L10816:
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    0xC:uw             
(W)     mach (1|M0)              r5.0<1>:ud    r2.1<0;1,0>:ud    0xC:ud              {AccWrEn}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r115.0<1;1,0>:w   0:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$12.src}
(W)     mov (4|M0)               r2.4<1>:f     r108.4<1;1,0>:f                 
(W)     addc (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (4|M0)               r3.4<1>:f     r109.4<1;1,0>:f                 
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r4.2<1>:ud    r3.0<0;0>:ud      r2.0<0;0>:ud      r5.0<0>:ud       {I@1}
(W)     mov (4|M0)               r2.0<1>:f     r108.0<1;1,0>:f                  {I@1}
(W)     mov (4|M0)               r3.0<1>:f     r109.0<1;1,0>:f                 
(~f1.0) goto (16|M0)                         L11248                  L11248                
L10992:
(W)     add (1|M0)               r4.3<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.3<0;1,0>:f   
(W)     add (1|M0)               r2.1<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {F@3}
(W)     add (1|M0)               r4.4<1>:f     r4.3<0;1,0>:f     r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r4.3<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.6<0;1,0>:f     r2.7<0;1,0>:f   
(W)     mov (1|M0)               r4.0<2>:d     r6.0<0;1,0>:d                   
(W)     add (1|M0)               r2.0<1>:f     r4.3<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r4.1<2>:d     r4.2<0;1,0>:d                   
(W)     add (1|M0)               r2.3<1>:f     r4.4<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.0<1>:f     r3.2<0;1,0>:f     r3.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r3.6<0;1,0>:f     r3.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r4      r2:1    0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11248:
        join (16|M0)                         L11608                                
L11264:
(W)     mov (4|M0)               r2.0<1>:f     r110.0<1;1,0>:f                  {$13.src}
(W)     mov (4|M0)               r2.4<1>:ud    r110.4<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:f     r111.0<1;1,0>:f                 
(W)     mov (4|M0)               r3.4<1>:ud    r111.4<1;1,0>:ud                
(~f0.0) goto (16|M0)                         L11608                  L11608                
L11344:
(W)     add (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.3<0;1,0>:f   
(W)     add (1|M0)               r2.1<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {F@3}
(W)     add (1|M0)               r4.1<1>:f     r4.0<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r4.0<1>:f     r2.4<0;1,0>:f     r2.5<0;1,0>:f    {I@3}
(W)     add (1|M0)               r2.0<1>:f     r2.6<0;1,0>:f     r2.7<0;1,0>:f   
(W)     addc (1|M0)              r3.0<1>:ud    r6.0<0;1,0>:ud    0x4:ud              {AccWrEn,F@4}
(W)     add (1|M0)               r2.0<1>:f     r4.0<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.3<1>:f     r4.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.0<1>:f     r3.2<0;1,0>:f     r3.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.1<1>:f     r3.4<0;1,0>:f     r3.5<0;1,0>:f    {I@3}
(W)     add (1|M0)               r2.0<1>:f     r3.6<0;1,0>:f     r3.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.1<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.0<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     add (1|M0)               r2.1<2>:ud    r2.0<0;1,0>:ud    r4.2<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r2.0<2>:d     r3.0<0;1,0>:d                   
(W)     send.ugm (1|M0)          null     r2      r4:1    0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
// Exit: the thread ends.
L11608:
        join (16|M0)                         L11624                                
L11624:
(W)     mov (8|M0)               r112.0<1>:f   r47.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L11648:
(W)     mov (16|M0)              null<1>:ud    0x21747F9E:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA3AB28C7:ud                             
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
