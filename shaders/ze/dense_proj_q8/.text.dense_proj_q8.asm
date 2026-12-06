// dense_proj_q8: single-token Q8_0 projection for decode and the output head (port of the Q8_0 path of shaders/dense_proj.comp;
// source shaders/ze/dense_proj_q8.cl). One subgroup of 16 per output row, eight rows per group of 128 (logical SIMD16: (16|M0) is two 8-wide halves).
// y[row] = sum over 16-byte int8 panels of dot(panel, x) * scale; one half scale covers two consecutive panels.
// Baseline from `ocloc compile -device arl-h -cl-intel-greater-than-4GB-buffer-required`; hand-kept from here on.
// Tokens: {$n} send scoreboard waits, {I@n}/{F@n}/{A@n} distance to the producing instruction.
//
// Arguments (inferred from use): x4*, q8_words*, q8_scales*, y*, k (r2.?), n; row = group x * 8 + subgroup id; rows >= n or k % 32 != 0 leave.
// Per panel q (lane, lane + 16, ...): the product is one fused multiply-add chain: word 1 first, then words 0, 2, 3, each byte 3 down to byte 0
// (bytes are sign-extended with shl/asr and converted to float); sum = fma(product, scale, sum). Then the 16-lane sum in Vulkan's order
// (lane 0 adds the squares as scalars) and lane 0 stores y[row].

// Prologue (compiler boilerplate): read the per-thread and cross-thread payload with block reads.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r106.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     31:w               {Compacted,A@1}
(W)     shl (1|M0)               r2.2<1>:d     r106.1<0;1,0>:d   3:w               {I@3}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r3.0<0;1,0>:d     0:w               {Compacted,I@2}
(W)     add (1|M0)               r107.0<1>:d   r106.8<0;1,0>:ub  r2.2<0;1,0>:d    {I@2}
(W&f0.0) cmp (16|M0)  (lt)f0.0   null<1>:d     r107.0<0;1,0>:ud  r2.1<0;1,0>:ud   {I@1}
(~f0.0) goto (16|M0)                         L2400                  L2400                
L192:
(W)     mov (8|M0)               r108.0<1>:w   0x76543210:v                              
(W)     shr (1|M0)               r107.1<1>:ud  r2.0<0;1,0>:ud    4:w              
(W)     add (8|M0)               r108.8<1>:w   r108.0<1;1,0>:w   8:w               {I@2}
        mov (16|M0)              r109.0<1>:d   r108.0<1;1,0>:uw                 {I@1}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r107.1<0;1,0>:ud  r109.0<1;1,0>:ud {I@1}
(f0.1)  goto (16|M0)                         L320                  L320                
L288:
        mov (16|M0)              r111.0<1>:ud  0x0:ud                             
        goto (16|M0)                         L320                  L2016                
L320:
        join (16|M0)                         L2016                                
L336:
(W)     mul (1|M0)               acc0.0<1>:d   r107.0<0;1,0>:d   r107.2<0;1,0>:uw {Compacted}
(W)     mach (1|M0)              r113.0<1>:d   r107.0<0;1,0>:d   r107.1<0;1,0>:d  {Compacted}
(W)     addc (1|M0)              r114.0<1>:ud  r1.2<0;1,0>:ud    0xFFFFFFFC:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:f     -qnan(0x3FFFFF):f                              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (16|M0)              r111.0<1>:f   0.0:f                               {Compacted,I@7}
(W)     mov (1|M0)               r107.3<1>:d   r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r107.4<1>:d   r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r107.5<1>:d   r1.4<0;1,0>:d                   
(W)     mov (1|M0)               r107.6<1>:d   r1.5<0;1,0>:d                   
(W)     add3 (1|M0)              r107.2<1>:ud  r3.0<0;0>:ud      r1.3<0;0>:ud      r4.0<0>:ud       {A@2}
// Panel loop (q += 16): row/panel/block indices, then four 16-byte weight loads (words of the panel), four float4 activation loads, and the scale dword.
L480:
        add (16|M0)              r3.0<1>:d     r113.0<0;1,0>:d   r109.0<1;1,0>:d  {Compacted}
        shl (16|M0)              r8.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     1:w               {Compacted,I@1}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shl (16|M0)              r12.0<1>:d    r109.0<1;1,0>:d   2:w               {Compacted}
        addc (8|M0)              r14.0<1>:ud   r10.0<1;1,0>:ud   r114.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
        shl (16|M0)              r16.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@2}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r11.0<1;1,0>:ud   r114.0<0;1,0>:ud {AccWrEn}
        shr (16|M0)              r20.0<1>:ud   r12.0<1;1,0>:ud   28:w              
        mov (8|M8)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r23.0<1>:ud   r16.0<1;1,0>:ud   r107.3<0;1,0>:ud {AccWrEn,Compacted,I@5}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        add3 (8|M0)              r25.0<1>:ud   acc0.0<1;0>:ud    r20.0<1;0>:ud     r107.4<0>:ud     {I@4}
        addc (8|M8)              r24.0<1>:ud   r17.0<1;1,0>:ud   r107.3<0;1,0>:ud {AccWrEn}
        add3 (8|M0)              r29.1<2>:ud   r18.0<1;0>:ud     r8.0<1;0>:ud      r107.2<0>:ud     {I@3}
        add3 (8|M8)              r26.0<1>:ud   acc0.0<1;0>:ud    r21.0<1;0>:ud     r107.4<0>:ud    
        addc (8|M0)              r27.0<1>:ud   r23.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted}
        add3 (8|M8)              r31.1<2>:ud   r22.0<1;0>:ud     r9.0<1;0>:ud      r107.2<0>:ud    
        mov (8|M0)               r29.0<2>:d    r14.0<1;1,0>:d                  
        mov (8|M8)               r31.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r33.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r28.0<1>:ud   r24.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@7}
        send.ugm (16|M0)         r34      r29     null:0  0x0            0x08803580           {A@3,$1} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M8)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r43.1<2>:ud   r33.0<1;1,0>:ud   r25.0<1;1,0>:ud  {Compacted,I@3}
        add (8|M8)               r45.1<2>:ud   r42.0<1;1,0>:ud   r26.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r43.0<2>:d    r27.0<1;1,0>:d                  
        mov (8|M8)               r45.0<2>:d    r28.0<1;1,0>:d                  
        mov (8|M0)               r58.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (16|M0)         r50      r43     null:0  0x0            0x08803580           {A@2,$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M8)               r60.0<2>:d    r24.0<1;1,0>:d                  
        mov (8|M0)               r58.1<2>:d    r25.0<1;1,0>:d                  
        mov (8|M8)               r60.1<2>:d    r26.0<1;1,0>:d                  
        addc (8|M0)              r70.0<1>:ud   r23.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r62      r58     null:0  0x0            0x08803580           {A@2,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r71.0<1>:ud   r24.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        add (8|M0)               r74.1<2>:ud   r72.0<1;1,0>:ud   r25.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r73.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r74.0<2>:d    r70.0<1;1,0>:d                  
        addc (8|M0)              r78.0<1>:ud   r23.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted}
        add (8|M8)               r76.1<2>:ud   r73.0<1;1,0>:ud   r26.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r76.0<2>:d    r71.0<1;1,0>:d                  
        and (16|M0)              r91.0<1>:d    r3.0<1;1,0>:d     -4:w               {Compacted}
        send.ugm (16|M0)         r82      r74     null:0  0x0            0x08803580           {A@2,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r90.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r79.0<1>:ud   r24.0<1;1,0>:ud   0x30:ud              {AccWrEn}
        add (8|M0)               r97.1<2>:ud   r90.0<1;1,0>:ud   r25.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r93.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r94.0<1>:ud   r107.5<0;1,0>:ud  r91.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r97.0<2>:d    r78.0<1;1,0>:d                  
        mov (8|M0)               r96.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r95.0<1>:ud   r107.5<0;1,0>:ud  r92.0<1;1,0>:ud  {AccWrEn}
        add (8|M8)               r99.1<2>:ud   r93.0<1;1,0>:ud   r26.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M8)               r99.0<2>:d    r79.0<1;1,0>:d                  
        mov (8|M8)               r101.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r6       r97     null:0  0x0            0x08803580           {A@2,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r96.0<1;1,0>:ud   r107.6<0;1,0>:ud
        add (8|M8)               r16.1<2>:ud   r101.0<1;1,0>:ud  r107.6<0;1,0>:ud {I@2}
        mov (8|M0)               r14.0<2>:d    r94.0<1;1,0>:d                  
        mov (8|M8)               r16.0<2>:d    r95.0<1;1,0>:d                  
        and (16|M0)   (eq)f1.1   null<1>:d     r3.0<1;1,0>:d     2:w              
// load the scale dword q8_scales[block / 2]; the half is selected by block & 1 below
        send.ugm (16|M0)         r18      r14     null:0  0x0            0x08200580           {A@2,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        add (16|M0)              r109.0<1>:d   r109.0<1;1,0>:d   16:w               {Compacted}
// byte extraction (asr/shl), int -> float, and the fma chain over the panel's sixteen bytes
        asr (16|M0)              r20.0<1>:d    r36.0<1;1,0>:d    24:w               {Compacted,$1.dst}
        shl (16|M0)              r22.0<1>:d    r36.0<1;1,0>:d    8:w               {Compacted}
        shl (16|M0)              r24.0<1>:d    r36.0<1;1,0>:d    16:w               {Compacted}
        mov (16|M0)              r26.0<1>:f    r20.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r22.0<1>:d    r22.0<1;1,0>:d    24:w               {Compacted,I@2}
        asr (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    24:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (16|M0)              acc0.0<1>:f   r56.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted,F@1}
        mov (16|M0)              r28.0<1>:f    r22.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r42.0<1>:f    r24.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r54.0<1;0>:f      r28.0<1>:f       {F@2}
        shl (16|M0)              r44.0<1>:d    r34.0<1;1,0>:d    8:w               {Compacted}
        asr (16|M0)              r46.0<1>:d    r34.0<1;1,0>:d    24:w               {Compacted}
        mov (16|M0)              r60.0<1>:f    r36.0<4;1,0>:b                   {$3.src}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r42.0<1>:f       {F@3}
        shl (16|M0)              r70.0<1>:d    r34.0<1;1,0>:d    16:w               {Compacted}
        asr (16|M0)              r44.0<1>:d    r44.0<1;1,0>:d    24:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$4.src}
        mov (16|M0)              r74.0<1>:f    r46.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r60.0<1>:f       {F@3}
        asr (16|M0)              r70.0<1>:d    r70.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r80.0<1>:f    r44.0<1;1,0>:d                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r74.0<1>:f       {F@3}
        sync.nop                             null                             {Compacted,$5.src}
        mov (16|M0)              r98.0<1>:f    r70.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r80.0<1>:f       {F@3}
        shl (16|M0)              r100.0<1>:d   r38.0<1;1,0>:d    8:w               {Compacted}
        asr (16|M0)              r102.0<1>:d   r38.0<1;1,0>:d    24:w               {Compacted}
        mov (16|M0)              r16.0<1>:f    r34.0<4;1,0>:b                   {$6.src}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r98.0<1>:f       {F@3}
        shl (16|M0)              r20.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted}
        asr (16|M0)              r100.0<1>:d   r100.0<1;1,0>:d   24:w               {Compacted,I@3}
        mov (16|M0)              r26.0<1>:f    r102.0<1;1,0>:d                  {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r16.0<1>:f       {F@3}
        asr (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r32.0<1>:f    r100.0<1;1,0>:d                  {Compacted,I@2}
        sync.nop                             null                             {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r26.0<1>:f       {F@3}
        mov (16|M0)              r46.0<1>:f    r20.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r32.0<1>:f       {F@3}
        shl (16|M0)              r48.0<1>:d    r40.0<1;1,0>:d    8:w               {Compacted}
        mov (16|M0)              r56.0<1>:f    r38.0<4;1,0>:b                  
        asr (16|M0)              r50.0<1>:d    r40.0<1;1,0>:d    24:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r46.0<1>:f       {F@3}
        shl (16|M0)              r58.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted}
        asr (16|M0)              r48.0<1>:d    r48.0<1;1,0>:d    24:w               {Compacted,I@3}
        mov (16|M0)              r62.0<1>:f    r50.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r56.0<1>:f       {F@3}
        asr (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r72.0<1>:f    r48.0<1;1,0>:d                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r62.0<1>:f       {F@3}
        mov (16|M0)              r80.0<1>:uw   r18.0<2;1,0>:uw                  {$6.dst}
        mov (16|M0)              r81.0<1>:uw   r18.1<2;1,0>:uw                 
        mov (16|M0)              r78.0<1>:f    r58.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r72.0<1>:f       {F@3}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r109.0<1;1,0>:ud  r107.1<0;1,0>:ud
        mov (16|M0)              r84.0<1>:f    r40.0<4;1,0>:b                  
(f1.1)  sel (16|M0)              r86.0<1>:hf   r80.0<1;1,0>:hf   r81.0<1;1,0>:hf  {A@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r78.0<1>:f       {F@4}
        mov (8|M0)               r94.0<1>:f    r86.0<1;1,0>:hf                  {F@2}
        mov (8|M8)               r95.0<1>:f    r86.8<1;1,0>:hf                 
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r84.0<1>:f      
        mad (16|M0)              r111.0<1>:f   r111.0<1;0>:f     acc0.0<1;0>:f     r94.0<1>:f       {Compacted,F@2}
(f1.0)  goto.b (16|M0)                       L2016                  L480                
// After the loop: lane sum (sum16 order, as scalars on lane 0)
L2016:
        join (16|M0)                         L2400                                
L2032:
        cmp (16|M0)   (eq)f0.0   null<1>:w     r108.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r115.0<1>:f   r111.0<1;1,0>:f                  {F@1}
(W)     mov (4|M0)               r113.4<1>:ud  r111.4<1;1,0>:ud                
(W)     mov (4|M0)               r116.0<1>:f   r112.0<1;1,0>:f                 
(W)     mov (4|M0)               r114.4<1>:ud  r112.4<1;1,0>:ud                
(~f0.0) goto (16|M0)                         L2400                  L2400                
L2128:
(W)     add (1|M0)               r2.2<1>:f     r115.0<0;1,0>:f   r115.1<0;1,0>:f  {F@2}
(W)     add (1|M0)               r3.0<1>:f     r115.2<0;1,0>:f   r115.3<0;1,0>:f 
(W)     add (1|M0)               r5.0<1>:f     r113.4<0;1,0>:f   r113.5<0;1,0>:f  {I@3}
(W)     add (1|M0)               r6.0<1>:f     r113.6<0;1,0>:f   r113.7<0;1,0>:f 
(W)     add (1|M0)               r9.0<1>:f     r116.0<0;1,0>:f   r116.1<0;1,0>:f  {Compacted,F@5}
(W)     add (1|M0)               r10.0<1>:f    r116.2<0;1,0>:f   r116.3<0;1,0>:f 
(W)     add (1|M0)               r12.0<1>:f    r114.4<0;1,0>:f   r114.5<0;1,0>:f  {I@2}
(W)     add (1|M0)               r13.0<1>:f    r114.6<0;1,0>:f   r114.7<0;1,0>:f 
(W)     shl (1|M0)               r17.0<1>:d    r107.0<0;1,0>:d   2:w               {Compacted}
(W)     add (1|M0)               r4.0<1>:f     r2.2<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r7.0<1>:f     r5.0<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@6}
(W)     add (1|M0)               r11.0<1>:f    r9.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@4}
(W)     addc (1|M0)              r19.0<1>:ud   r17.0<0;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r18.0<1>:ud   r107.0<0;1,0>:ud  30:w              
(W)     add (1|M0)               r8.0<1>:f     r4.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r15.0<1>:f    r11.0<0;1,0>:f    r14.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r22.0<2>:d    r19.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r16.0<1>:f    r8.0<0;1,0>:f     r15.0<0;1,0>:f   {Compacted,F@1}
(W)     add3 (1|M0)              r22.1<2>:ud   r20.0<0;0>:ud     r18.0<0;0>:ud     r1.7<0>:ud       {I@2}
// lane 0: y[row] = sum
(W)     send.ugm (1|M0)          null     r22     r16:1   0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L2400:
        join (16|M0)                         L2416                                
L2416:
(W)     mov (8|M0)               r127.0<1>:f   r106.0<1;1,0>:f                  {Compacted}
// Exit: the thread ends.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L2440:
(W)     mov (16|M0)              null<1>:ud    0xB53367A1:ud                             
(W)     mov (16|M0)              null<1>:ud    0xB8347A58:ud                             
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
