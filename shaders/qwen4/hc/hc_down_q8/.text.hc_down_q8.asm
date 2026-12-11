// hc_down_q8(x, w, words, scales, y, norms, width, n, rank, scale, epsilon): one token's hyper-connection down
// projection with the per-stream RMS norm folded in. x is the residual [4][width]; y[row] = sum over streams s
// of r_s * dot(row segment s, x[s] * w[s]), r_s = rsqrt(sum(x[s]^2) / width + epsilon), then v * scale with SiLU
// below rank. Workgroup of 16 subgroups of 8 takes two rows; subgroup p takes the 128-value chunks p, p + 16, ...
// of each stream, lane l values 16l..16l+15; each subgroup also sums its values' squares per stream. The partial
// sums meet in SLM in subgroup order; group 0 stores r_s to norms. Baseline ../hc_down_q8.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// Prologue block reads: local ids, then the arguments and work-group sizes.
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
// Prologue block reads: local ids, then the arguments and work-group sizes.
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Prologue block reads: local ids, then the arguments and work-group sizes.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r85.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     shr (1|M0)               r86.6<1>:ud   r5.4<0;1,0>:ud    7:w               {A@1}
(W)     mov (1|M0)               r86.7<1>:d    r85.8<0;1,0>:ub                  {I@3}
(W)     mov (1|M0)               r86.4<1>:d    r85.1<0;1,0>:d                  
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r86.6<0;1,0>:ud   r86.7<0;1,0>:ud  {I@2}
(W)     mov (8|M0)               r86.0<1>:w    0x76543210:v                              
(W)     shl (1|M0)               r86.5<1>:d    r86.4<0;1,0>:d    1:w               {I@3}
// A subgroup whose first chunk is past width / 128 skips the loops; its sums stay zero.
(f0.0)  goto (8|M0)                          L576                  L576                
L416:
        mov (8|M0)               r87.0<1>:ud   0x0:ud                             
        mov (8|M0)               r89.0<1>:ud   0x0:ud                             
        mov (8|M0)               r90.0<1>:ud   0x0:ud                             
        mov (8|M0)               r91.0<1>:ud   0x0:ud                             
        mov (8|M0)               r93.0<1>:ud   0x0:ud                             
        mov (8|M0)               r100.0<1>:ud  0x0:ud                             
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L576                  L10864                
L576:
        join (8|M0)                          L10864                                
L592:
(W)     add (1|M0)               r2.4<1>:d     r5.5<0;1,0>:d     -1:w               {$0.dst}
(W)     and (1|M0)               r2.5<1>:d     r5.4<0;1,0>:d     1073741823:d              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     sel (1|M0)    (lt)f0.0   r3.1<1>:ud    r86.5<0;1,0>:ud   r2.4<0;1,0>:ud   {I@2}
(W)     shr (1|M0)               r2.6<1>:ud    r5.4<0;1,0>:ud    3:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r3.1<0;1,0>:ud    r2.10<0;1,0>:uw  {I@2}
(W)     and (1|M0)               r3.0<1>:d     r2.6<0;1,0>:d     134217727:d               {I@2}
(W)     mach (1|M0)              r8.0<1>:ud    r3.1<0;1,0>:ud    r2.5<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r6.1<1>:d     r86.5<0;1,0>:d    1:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.1<0;1,0>:ud    r3.0<0;1,0>:uw   {I@4}
(W)     sel (1|M0)    (lt)f0.0   r11.0<1>:ud   r6.1<0;1,0>:ud    r2.4<0;1,0>:ud   {I@3}
(W)     mach (1|M0)              r10.0<1>:ud   r3.1<0;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn}
        shl (8|M0)               r2.0<1>:w     r86.0<1;1,0>:w    4:w              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   r2.10<0;1,0>:uw  {I@4}
(W)     mach (1|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r99.0<1>:d    r7.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   r3.0<0;1,0>:uw  
(W)     mach (1|M0)              r15.0<1>:ud   r11.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r2.4<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r10.0<0;1,0>:d    1:w               {Compacted,I@7}
(W)     shl (1|M0)               r2.5<1>:d     r8.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r6.2<1>:d     r13.0<0;1,0>:d    2:w               {Compacted,I@7}
(W)     shr (1|M0)               r6.1<1>:ud    r12.0<0;1,0>:ud   30:w               {I@7}
(W)     shr (1|M0)               r3.0<1>:ud    r9.0<0;1,0>:ud    31:w              
(W)     shl (1|M0)               r7.0<1>:d     r15.0<0;1,0>:d    1:w               {Compacted,I@7}
(W)     shr (1|M0)               r11.0<1>:ud   r14.0<0;1,0>:ud   31:w               {I@7}
(W)     mov (1|M0)               r98.0<1>:f    r4.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r98.1<1>:f    r4.1<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r98.2<1>:f    r4.2<0;1,0>:f                   
(W)     mov (1|M0)               r98.3<1>:f    r4.3<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r98.4<1>:f    r4.4<0;1,0>:f                   
(W)     mov (1|M0)               r98.5<1>:f    r4.5<0;1,0>:f                   
(W)     mov (1|M0)               r98.6<1>:f    r4.6<0;1,0>:f                   
(W)     mov (1|M0)               r98.7<1>:f    r4.7<0;1,0>:f                   
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r101.0<1>:d   r86.7<0;1,0>:d                  
        mov (8|M0)               r106.0<1>:d   r2.0<1;1,0>:uw                  
(W)     shl (1|M0)               r99.2<1>:d    r9.0<0;1,0>:d     1:w               {Compacted}
(W)     shl (1|M0)               r99.4<1>:d    r12.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r99.6<1>:d    r14.0<0;1,0>:d    1:w               {Compacted}
(W)     or (1|M0)                r99.1<1>:d    r2.5<0;1,0>:d     r2.4<0;1,0>:d    {I@7}
(W)     or (1|M0)                r99.5<1>:d    r6.2<0;1,0>:d     r6.1<0;1,0>:d    {I@7}
(W)     or (1|M0)                r99.3<1>:d    r3.1<0;1,0>:d     r3.0<0;1,0>:d    {I@7}
(W)     or (1|M0)                r99.7<1>:d    r7.0<0;1,0>:d     r11.0<0;1,0>:d   {Compacted,I@7}
// Stream 0: loop over this subgroup's chunks c of the stream (one for width 2048): its 16 residual values and norm weights per lane, the squares, then each row's 16 weights and scale.
L1232:
(W)     shl (1|M0)               r2.0<1>:d     r101.0<0;1,0>:d   7:w               {Compacted,I@7}
(W)     add (1|M0)               r101.1<1>:d   r101.0<0;1,0>:d   16:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r106.0<1;1,0>:d  {Compacted,I@2}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r101.1<0;1,0>:ud  r86.6<0;1,0>:ud  {I@2}
        shl (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    r98.0<0;1,0>:ud  {AccWrEn,Compacted,A@2}
        shr (8|M0)               r16.0<1>:ud   r3.0<1;1,0>:ud    4:w              
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r98.1<0>:ud      {A@3}
        addc (8|M0)              r11.0<1>:ud   r9.0<1;1,0>:ud    0x20:ud              {AccWrEn,Compacted,I@3}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    268435454:d               {I@3}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r7.0<1;1,0>:ud    r98.2<0;1,0>:ud  {AccWrEn,Compacted,F@7}
        mov (8|M0)               r28.0<2>:d    r9.0<1;1,0>:d                   
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r98.3<0>:ud      {F@7}
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r28.1<2>:d    r10.0<1;1,0>:d                  
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r2.0<1>:ud    r98.4<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,F@7}
        mov (8|M0)               r40.0<2>:d    r13.0<1;1,0>:d                  
        add (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r98.5<0;1,0>:ud  {F@6}
        addc (8|M0)              r18.0<1>:ud   r98.6<0;1,0>:ud   r16.0<1;1,0>:ud  {AccWrEn,Compacted,F@5}
        mov (8|M0)               r40.1<2>:d    r14.0<1;1,0>:d                   {I@7}
        add (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud  r98.7<0;1,0>:ud  {F@4}
        addc (8|M0)              r19.0<1>:ud   r2.0<1;1,0>:ud    r99.0<0;1,0>:ud  {AccWrEn,Compacted,I@6}
// Load eight floats per lane of the chunk: the residual or the norm weights, values 16l..+7 or 16l + 8..+15.
        send.ugm (8|M0)          r44      r28     null:0  0x0            0x04804580           {$3} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r18.0<1;1,0>:ud   r99.2<0;1,0>:ud  {AccWrEn,Compacted,I@5}
        add3 (8|M0)              r22.1<2>:ud   r26.0<1;0>:ud     r20.0<1;0>:ud     r99.1<0>:ud      {I@2}
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r2.0<1;1,0>:ud    r99.4<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r22.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load a row's 16 int8 weights of the chunk (four dwords per lane; 128 contiguous bytes per row).
        send.ugm (8|M0)          r31      r22     null:0  0x0            0x04403580           {A@2,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add3 (8|M0)              r24.1<2>:ud   r30.0<1;0>:ud     r20.0<1;0>:ud     r99.5<0>:ud      {I@1}
        mov (8|M0)               r24.0<2>:d    r8.0<1;1,0>:d                   
// Load eight floats per lane of the chunk: the residual or the norm weights, values 16l..+7 or 16l + 8..+15.
        send.ugm (8|M0)          r52      r40     null:0  0x0            0x04804580           {$5} // wr:2+0, rd:8; load.ugm.d32x8.a64
// Load a row's 16 int8 weights of the chunk (four dwords per lane; 128 contiguous bytes per row).
        send.ugm (8|M0)          r35      r24     null:0  0x0            0x04403580           {A@1,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r42.1<2>:ud   r17.0<1;1,0>:ud   r14.0<1;1,0>:ud  {Compacted}
        add (8|M0)               r2.1<2>:ud    r12.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r42.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r2.0<2>:d     r11.0<1;1,0>:d                  
// Load eight floats per lane of the chunk: the residual or the norm weights, values 16l..+7 or 16l + 8..+15.
        send.ugm (8|M0)          r68      r42     null:0  0x0            0x04804580           {A@2,$7} // wr:2+0, rd:8; load.ugm.d32x8.a64
// Load eight floats per lane of the chunk: the residual or the norm weights, values 16l..+7 or 16l + 8..+15.
        send.ugm (8|M0)          r60      r2      null:0  0x0            0x04804580           {A@1,$8} // wr:2+0, rd:8; load.ugm.d32x8.a64
        addc (8|M0)              r8.0<1>:ud    r18.0<1;1,0>:ud   r99.6<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r22.1<2>:ud   r27.0<1;0>:ud     r21.0<1;0>:ud     r99.3<0>:ud      {$4.src}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r7.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r24.1<2>:ud   r26.0<1;0>:ud     r21.0<1;0>:ud     r99.7<0>:ud      {I@2}
        mov (8|M0)               r24.0<2>:d    r8.0<1;1,0>:d                   
// Load a row's FP16 scale of the lane's 32-value block.
        send.ugm (8|M0)          r9       r22     null:0  0x0            0x04100B80           {A@3,$9} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load a row's FP16 scale of the lane's 32-value block.
        send.ugm (8|M0)          r10      r24     null:0  0x0            0x04100B80           {A@1,$10} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mul (8|M0)               r76.0<1>:f    r47.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,$3.dst}
        mov (8|M0)               r11.0<4>:ub   r31.3<4;1,0>:ub                  {$4.dst}
        mov (8|M0)               r12.0<4>:ub   r32.3<4;1,0>:ub                 
        mov (8|M0)               r16.0<4>:ub   r31.2<4;1,0>:ub                 
        mov (8|M0)               r17.0<4>:ub   r32.2<4;1,0>:ub                 
        mov (8|M0)               r13.0<4>:ub   r35.3<4;1,0>:ub                  {$6.dst}
        mov (8|M0)               r2.0<4>:ub    r36.3<4;1,0>:ub                  {$8.src}
        mov (8|M0)               r8.0<4>:ub    r33.3<4;1,0>:ub                 
        mov (8|M0)               r15.0<1>:f    r11.0<4;1,0>:b                   {I@7}
        mul (8|M0)               acc1.0<1>:f   r47.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               acc2.0<1>:f   r51.0<1;1,0>:f    r59.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r7.0<1>:f     r12.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r19.0<4>:ub   r35.2<4;1,0>:ub                 
        mov (8|M0)               r21.0<4>:ub   r36.2<4;1,0>:ub                 
        mov (8|M0)               r22.0<4>:ub   r37.3<4;1,0>:ub                  {$9.src}
        mov (8|M0)               r18.0<1>:f    r13.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r20.0<1>:f    r2.0<4;1,0>:b                    {I@5}
        mov (8|M0)               r24.0<4>:ub   r31.1<4;1,0>:ub                  {$10.src}
        mov (8|M0)               r25.0<4>:ub   r32.1<4;1,0>:ub                 
        mov (8|M0)               r27.0<4>:ub   r33.2<4;1,0>:ub                 
        mov (8|M0)               r28.0<4>:ub   r34.3<4;1,0>:ub                 
        mul (8|M0)               acc3.0<1>:f   r46.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r26.0<1>:f    r50.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r30.0<4>:ub   r35.1<4;1,0>:ub                 
        mov (8|M0)               r39.0<4>:ub   r36.1<4;1,0>:ub                 
        mov (8|M0)               r41.0<4>:ub   r38.3<4;1,0>:ub                 
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   r63.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r12.0<1>:f    r16.0<4;1,0>:b                  
        mul (8|M0)               r7.0<1>:f     acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@7}
        mov (8|M0)               r29.0<1>:f    r19.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r13.0<1>:f    r17.0<4;1,0>:b                  
        mov (8|M0)               r40.0<1>:f    r22.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r2.0<1>:f     r8.0<4;1,0>:b                   
        mul (8|M0)               r18.0<1>:f    acc1.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r20.0<1>:f    acc2.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r16.0<1>:f    r21.0<4;1,0>:b                  
        mov (8|M0)               r17.0<4>:ub   r37.2<4;1,0>:ub                  {F@6}
        mul (8|M0)               r8.0<1>:f     r51.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r79.0<4>:ub   r34.2<4;1,0>:ub                 
        mul (8|M0)               r42.0<1>:f    r45.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r43.0<1>:f    r67.0<1;1,0>:f    r75.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r80.0<1>:f    r25.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r88.0<1>:f    r27.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r78.0<1>:f    r28.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r84.0<1>:f    r30.0<4;1,0>:b                   {I@5}
        mul (8|M0)               r19.0<1>:f    r62.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r77.0<1>:f    r7.0<1;0>:f       r26.0<1;0>:f      r13.0<1>:f       {Compacted}
        mov (8|M0)               r22.0<4>:ub   r33.1<4;1,0>:ub                 
        mul (8|M0)               r40.0<1>:f    acc0.0<1;1,0>:f   r40.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r49.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r2.0<1>:f     acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        mad (8|M0)               r14.0<1>:f    r15.0<1;0>:f      acc3.0<1;0>:f     r12.0<1>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r18.0<1;0>:f      acc3.0<1;0>:f     r29.0<1>:f       {Compacted}
        mov (8|M0)               r21.0<1>:f    r24.0<4;1,0>:b                  
        mad (8|M0)               r82.0<1>:f    r20.0<1;0>:f      r26.0<1;0>:f      r16.0<1>:f       {Compacted}
        mad (8|M0)               r83.0<1>:f    r8.0<1;0>:f       r50.0<1;0>:f      r50.0<1>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r76.0<1;0>:f      r46.0<1;0>:f      r46.0<1>:f       {Compacted}
        mul (8|M0)               r28.0<1>:f    r63.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r13.0<1>:f    r17.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r7.0<4>:ub    r37.1<4;1,0>:ub                 
        mov (8|M0)               r12.0<1>:f    r39.0<4;1,0>:b                  
        mov (8|M0)               r15.0<1>:f    r41.0<4;1,0>:b                  
        mov (8|M0)               r24.0<4>:ub   r38.2<4;1,0>:ub                  {F@7}
        mov (8|M0)               r92.0<1>:f    r36.0<4;1,0>:b                  
        mov (8|M0)               r25.0<4>:ub   r34.1<4;1,0>:ub                 
        mul (8|M0)               acc3.0<1>:f   r66.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r78.0<1>:f    r43.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r18.0<1>:f    r44.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r23.0<1>:f    r48.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r29.0<1>:f    r2.0<1;0>:f       r19.0<1;0>:f      r88.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r61.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r11.0<1>:f    r14.0<1;0>:f      r42.0<1;0>:f      r21.0<1>:f       {Compacted}
        mov (8|M0)               r20.0<1>:f    r31.0<4;1,0>:b                  
        mad (8|M0)               r16.0<1>:f    r77.0<1;0>:f      acc2.0<1;0>:f     r80.0<1>:f       {Compacted}
        mov (8|M0)               r8.0<1>:f     r79.0<4;1,0>:b                   {I@5}
        mad (8|M0)               r54.0<1>:f    r83.0<1;0>:f      r49.0<1;0>:f      r49.0<1>:f       {Compacted}
        mov (8|M0)               r17.0<1>:f    r32.0<4;1,0>:b                  
        mad (8|M0)               r39.0<1>:f    r81.0<1;0>:f      r42.0<1;0>:f      r84.0<1>:f       {Compacted}
        mov (8|M0)               r41.0<1>:f    r22.0<4;1,0>:b                   {I@4}
        mad (8|M0)               r76.0<1>:f    r82.0<1;0>:f      acc2.0<1;0>:f     r12.0<1>:f       {Compacted}
        mul (8|M0)               r15.0<1>:f    r43.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r53.0<1>:f    r24.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r52.0<1>:f    r35.0<4;1,0>:b                  
        mul (8|M0)               r56.0<1>:f    r67.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r2.0<4>:ub    r38.1<4;1,0>:ub                 
        mad (8|M0)               r14.0<1>:f    r40.0<1;0>:f      r19.0<1;0>:f      r13.0<1>:f       {Compacted}
        mov (8|M0)               r21.0<1>:f    r7.0<4;1,0>:b                   
        mad (8|M0)               r79.0<1>:f    r28.0<1;0>:f      r62.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r27.0<1;0>:f      r45.0<1;0>:f      r45.0<1>:f       {Compacted}
        mov (8|M0)               r57.0<1>:f    r33.0<4;1,0>:b                  
        mov (8|M0)               r77.0<1>:f    r37.0<4;1,0>:b                  
        mul (8|M0)               acc2.0<1>:f   r60.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r65.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r12.0<1>:f    r11.0<1;0>:f      r18.0<1;0>:f      r20.0<1>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r78.0<1;0>:f      acc3.0<1;0>:f     r8.0<1>:f        {Compacted}
        mad (8|M0)               r43.0<1>:f    r15.0<1;0>:f      acc3.0<1;0>:f     r53.0<1>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r56.0<1;0>:f      r66.0<1;0>:f      r66.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r16.0<1;0>:f      r23.0<1;0>:f      r17.0<1>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r29.0<1;0>:f      acc1.0<1;0>:f     r41.0<1>:f       {Compacted}
        mov (8|M0)               r40.0<1>:f    r25.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r80.0<1>:f    r2.0<4;1,0>:b                    {I@1}
        mad (8|M0)               r7.0<1>:f     r39.0<1;0>:f      r18.0<1;0>:f      r52.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r14.0<1;0>:f      acc1.0<1;0>:f     r21.0<1>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r76.0<1;0>:f      r23.0<1;0>:f      r92.0<1>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    r79.0<1;0>:f      r61.0<1;0>:f      r61.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r22.0<1;0>:f      r44.0<1;0>:f      r44.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r54.0<1;0>:f      r48.0<1;0>:f      r48.0<1>:f       {Compacted}
        mul (8|M0)               acc1.0<1>:f   r64.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r20.0<1>:f    r34.0<4;1,0>:b                  
        mad (8|M0)               r30.0<1>:f    r82.0<1;0>:f      r65.0<1;0>:f      r65.0<1>:f       {Compacted}
        add (8|M0)               r8.0<1>:f     r12.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r17.0<1>:f    r19.0<1;0>:f      acc2.0<1;0>:f     r57.0<1>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r24.0<1;0>:f      acc0.0<1;0>:f     r40.0<1>:f       {Compacted}
        mad (8|M0)               r2.0<1>:f     r43.0<1;0>:f      acc0.0<1;0>:f     r80.0<1>:f       {Compacted}
        mov (8|M0)               r21.0<1>:f    r38.0<4;1,0>:b                  
        mad (8|M0)               r15.0<1>:f    r28.0<1;0>:f      acc2.0<1;0>:f     r77.0<1>:f       {Compacted}
        add (8|M0)               r14.0<1>:f    r7.0<1;1,0>:f     r27.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r22.0<1>:f    r55.0<1;0>:f      r60.0<1;0>:f      r60.0<1>:f       {Compacted}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$9.dst}
        mov (8|M0)               r19.0<1>:uw   r9.0<2;1,0>:uw                   {F@7}
        add (8|M0)               r12.0<1>:f    r8.0<1;1,0>:f     r17.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   r18.0<1;0>:f      acc1.0<1;0>:f     r20.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r3.0<1>:f     r30.0<1;0>:f      r64.0<1;0>:f      r64.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r2.0<1;0>:f       acc1.0<1;0>:f     r21.0<1>:f       {Compacted,F@7}
        sync.nop                             null                             {Compacted,$10.dst}
        mov (8|M0)               r7.0<1>:uw    r10.0<2;1,0>:uw                  {F@7}
        add (8|M0)               acc3.0<1>:f   r14.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,F@6}
        mov (8|M0)               r26.0<1>:f    r19.0<1;1,0>:hf                  {I@2}
        add (8|M0)               acc2.0<1>:f   r12.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@7}
        mov (8|M0)               r31.0<1>:f    r7.0<1;1,0>:hf                   {I@1}
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      acc2.0<1;0>:f     r26.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     acc1.0<1;0>:f     r31.0<1>:f       {Compacted,F@4}
        add (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    acc0.0<1;1,0>:f 
// Next chunk of the stream (c + 16).
(~f0.1) goto (8|M0)                          L3560                  L3560                
L3528:
(W)     mov (1|M0)               r101.0<1>:d   r101.1<0;1,0>:d                 
(W)     jmpi                                 L1232                                
L3560:
        join (8|M0)                          L10864                                
L3576:
        mov (8|M0)               r94.0<1>:ud   0x0:ud                             
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r101.2<1>:d   r86.7<0;1,0>:d                  
// Stream 1: loop over this subgroup's chunks c of the stream (one for width 2048): its 16 residual values and norm weights per lane, the squares, then each row's 16 weights and scale.
L3624:
(W)     shl (1|M0)               r8.0<1>:d     r101.2<0;1,0>:d   7:w               {Compacted,I@1}
(W)     add (1|M0)               r101.3<1>:d   r101.2<0;1,0>:d   16:w              
        add3 (8|M0)              r2.0<1>:d     r8.0<0;0>:d       r5.4<0;0>:d       r106.0<1>:d      {I@2}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r101.3<0;1,0>:ud  r86.6<0;1,0>:ud  {I@2}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,A@2}
        shr (8|M0)               r9.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    r98.0<0;1,0>:ud  {AccWrEn,Compacted,A@2}
        and (8|M0)               r16.0<1>:d    r2.0<1;1,0>:d     -4:w               {Compacted}
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r98.1<0>:ud      {I@3}
        addc (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    0x20:ud              {AccWrEn,Compacted,I@3}
        shr (8|M0)               r17.0<1>:ud   r2.0<1;1,0>:ud    4:w              
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r3.0<1;1,0>:ud    r98.2<0;1,0>:ud  {AccWrEn,Compacted}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    268435454:d               {I@3}
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r98.3<0>:ud     
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r38.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r98.4<0;1,0>:ud   r16.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r38.1<2>:d    r14.0<1;1,0>:d                   {I@5}
        add (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r98.5<0;1,0>:ud 
        addc (8|M0)              r19.0<1>:ud   r98.6<0;1,0>:ud   r17.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud  r98.7<0;1,0>:ud 
        addc (8|M0)              r22.0<1>:ud   r18.0<1;1,0>:ud   r99.0<0;1,0>:ud  {AccWrEn,Compacted,I@6}
        mov (8|M0)               r16.1<2>:d    r10.0<1;1,0>:d                  
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r19.0<1;1,0>:ud   r99.2<0;1,0>:ud  {AccWrEn,Compacted,I@6}
        add3 (8|M0)              r24.1<2>:ud   r3.0<1;0>:ud      r20.0<1;0>:ud     r99.1<0>:ud      {I@2}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r23.0<1>:ud   r18.0<1;1,0>:ud   r99.4<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r24.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Load a row's 16 int8 weights of the chunk (four dwords per lane; 128 contiguous bytes per row).
        send.ugm (8|M0)          r30      r24     null:0  0x0            0x04403580           {A@2,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add3 (8|M0)              r28.1<2>:ud   r2.0<1;0>:ud      r20.0<1;0>:ud     r99.5<0>:ud      {I@1}
        mov (8|M0)               r28.0<2>:d    r23.0<1;1,0>:d                  
// Load eight floats per lane of the chunk: the residual or the norm weights, values 16l..+7 or 16l + 8..+15.
        send.ugm (8|M0)          r48      r38     null:0  0x0            0x04804580           {$12} // wr:2+0, rd:8; load.ugm.d32x8.a64
// Load a row's 16 int8 weights of the chunk (four dwords per lane; 128 contiguous bytes per row).
        send.ugm (8|M0)          r34      r28     null:0  0x0            0x04403580           {A@1,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
// Load eight floats per lane of the chunk: the residual or the norm weights, values 16l..+7 or 16l + 8..+15.
        send.ugm (8|M0)          r40      r16     null:0  0x0            0x04804580           {$14} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r56.1<2>:ud   r12.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted}
        add (8|M0)               r58.1<2>:ud   r8.0<1;1,0>:ud    r14.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r56.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r58.0<2>:d    r15.0<1;1,0>:d                  
// Load eight floats per lane of the chunk: the residual or the norm weights, values 16l..+7 or 16l + 8..+15.
        send.ugm (8|M0)          r60      r56     null:0  0x0            0x04804580           {A@2,$15} // wr:2+0, rd:8; load.ugm.d32x8.a64
// Load eight floats per lane of the chunk: the residual or the norm weights, values 16l..+7 or 16l + 8..+15.
        send.ugm (8|M0)          r68      r58     null:0  0x0            0x04804580           {A@1,$2} // wr:2+0, rd:8; load.ugm.d32x8.a64
        addc (8|M0)              r2.0<1>:ud    r19.0<1;1,0>:ud   r99.6<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r22.1<2>:ud   r26.0<1;0>:ud     r21.0<1;0>:ud     r99.3<0>:ud     
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r9.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r24.1<2>:ud   r3.0<1;0>:ud      r21.0<1;0>:ud     r99.7<0>:ud      {I@2}
        mov (8|M0)               r24.0<2>:d    r2.0<1;1,0>:d                   
// Load a row's FP16 scale of the lane's 32-value block.
        send.ugm (8|M0)          r7       r22     null:0  0x0            0x04100B80           {A@3,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load a row's FP16 scale of the lane's 32-value block.
        send.ugm (8|M0)          r10      r24     null:0  0x0            0x04100B80           {A@1,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r11.0<4>:ub   r30.3<4;1,0>:ub                  {$11.dst}
        mov (8|M0)               r8.0<4>:ub    r31.3<4;1,0>:ub                 
        mov (8|M0)               r17.0<4>:ub   r30.2<4;1,0>:ub                  {$14.src}
        mov (8|M0)               r3.0<4>:ub    r31.2<4;1,0>:ub                 
        mov (8|M0)               r12.0<4>:ub   r34.3<4;1,0>:ub                  {$13.dst}
        mov (8|M0)               r13.0<4>:ub   r35.3<4;1,0>:ub                 
        mov (8|M0)               r2.0<4>:ub    r32.3<4;1,0>:ub                 
        mov (8|M0)               r16.0<1>:f    r11.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r9.0<1>:f     r8.0<4;1,0>:b                    {I@6}
        mov (8|M0)               r19.0<4>:ub   r34.2<4;1,0>:ub                 
        mov (8|M0)               r21.0<4>:ub   r35.2<4;1,0>:ub                 
        mov (8|M0)               r22.0<4>:ub   r36.3<4;1,0>:ub                  {$3.src}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               acc0.0<1>:f   r43.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r47.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r18.0<1>:f    r12.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r20.0<1>:f    r13.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r24.0<4>:ub   r30.1<4;1,0>:ub                  {$4.src}
        mov (8|M0)               r25.0<4>:ub   r31.1<4;1,0>:ub                 
        mov (8|M0)               r27.0<4>:ub   r32.2<4;1,0>:ub                 
        mov (8|M0)               r28.0<4>:ub   r33.3<4;1,0>:ub                 
        mov (8|M0)               r38.0<4>:ub   r34.1<4;1,0>:ub                 
        mov (8|M0)               r39.0<4>:ub   r35.1<4;1,0>:ub                 
        mov (8|M0)               r57.0<4>:ub   r37.3<4;1,0>:ub                  {$15.src}
        mul (8|M0)               acc2.0<1>:f   r42.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r26.0<1>:f    r46.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r76.0<1>:f    r43.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r77.0<1>:f    r47.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r8.0<1>:f     r17.0<4;1,0>:b                  
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted,$15.dst}
        mov (8|M0)               r29.0<1>:f    r19.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r56.0<1>:f    r22.0<4;1,0>:b                   {I@7}
        mul (8|M0)               r16.0<1>:f    acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r12.0<1>:f    r3.0<4;1,0>:b                   
        mov (8|M0)               r13.0<1>:f    r2.0<4;1,0>:b                   
        mul (8|M0)               r18.0<1>:f    acc0.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r20.0<1>:f    acc1.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r17.0<1>:f    r21.0<4;1,0>:b                  
        mov (8|M0)               r3.0<4>:ub    r36.2<4;1,0>:ub                  {F@5}
        mov (8|M0)               r79.0<4>:ub   r33.2<4;1,0>:ub                 
        mul (8|M0)               r58.0<1>:f    r67.0<1;1,0>:f    r75.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r80.0<1>:f    r25.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r88.0<1>:f    r27.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r78.0<1>:f    r28.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r84.0<1>:f    r38.0<4;1,0>:b                   {I@5}
        mad (8|M0)               r83.0<1>:f    r77.0<1;0>:f      r46.0<1;0>:f      r46.0<1>:f       {Compacted}
        mul (8|M0)               r19.0<1>:f    r62.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r22.0<4>:ub   r32.1<4;1,0>:ub                 
        mul (8|M0)               r56.0<1>:f    acc3.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r2.0<1>:f     r41.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r59.0<1>:f    r9.0<1;0>:f       r26.0<1;0>:f      r12.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r13.0<1>:f    acc3.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r15.0<1>:f    r16.0<1;0>:f      acc2.0<1;0>:f     r8.0<1>:f        {Compacted}
        mad (8|M0)               r81.0<1>:f    r18.0<1;0>:f      acc2.0<1;0>:f     r29.0<1>:f       {Compacted}
        mov (8|M0)               r21.0<1>:f    r24.0<4;1,0>:b                  
        mad (8|M0)               r82.0<1>:f    r20.0<1;0>:f      r26.0<1;0>:f      r17.0<1>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r76.0<1;0>:f      r42.0<1;0>:f      r42.0<1>:f       {Compacted}
        mul (8|M0)               r28.0<1>:f    r63.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r9.0<1>:f     r3.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r12.0<4>:ub   r36.1<4;1,0>:ub                  {F@7}
        mov (8|M0)               r8.0<1>:f     r39.0<4;1,0>:b                  
        mov (8|M0)               r16.0<1>:f    r57.0<4;1,0>:b                  
        mov (8|M0)               r24.0<4>:ub   r37.2<4;1,0>:ub                  {F@7}
        mov (8|M0)               r25.0<1>:f    r79.0<4;1,0>:b                   {I@4}
        mul (8|M0)               r38.0<1>:f    r66.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r78.0<1>:f    r58.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r51.0<1>:f    r83.0<1;0>:f      r45.0<1;0>:f      r45.0<1>:f       {Compacted}
        mov (8|M0)               r49.0<1>:f    r35.0<4;1,0>:b                  
        mov (8|M0)               r53.0<1>:f    r34.0<4;1,0>:b                  
        mul (8|M0)               acc3.0<1>:f   r40.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r44.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r29.0<1>:f    r13.0<1;0>:f      r19.0<1;0>:f      r88.0<1>:f       {Compacted}
        mul (8|M0)               r26.0<1>:f    r61.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   r15.0<1;0>:f      r2.0<1;0>:f       r21.0<1>:f       {Compacted}
        mov (8|M0)               r20.0<1>:f    r30.0<4;1,0>:b                  
        mov (8|M0)               r17.0<1>:f    r31.0<4;1,0>:b                  
        mov (8|M0)               r76.0<1>:f    r22.0<4;1,0>:b                   {I@3}
        mad (8|M0)               r50.0<1>:f    r27.0<1;0>:f      r41.0<1;0>:f      r41.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r59.0<1;0>:f      acc0.0<1;0>:f     r80.0<1>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r28.0<1;0>:f      r62.0<1;0>:f      r62.0<1>:f       {Compacted}
        mov (8|M0)               r39.0<4>:ub   r33.1<4;1,0>:ub                 
        mul (8|M0)               r57.0<1>:f    r67.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r16.0<1>:f    r58.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r48.0<1>:f    r82.0<1;0>:f      acc0.0<1;0>:f     r8.0<1>:f        {Compacted}
        mad (8|M0)               r52.0<1>:f    r81.0<1;0>:f      r2.0<1;0>:f       r84.0<1>:f       {Compacted}
        mov (8|M0)               r13.0<1>:f    r24.0<4;1,0>:b                   {I@2}
        mad (8|M0)               r15.0<1>:f    r56.0<1;0>:f      r19.0<1;0>:f      r9.0<1>:f        {Compacted}
        mov (8|M0)               r21.0<1>:f    r12.0<4;1,0>:b                  
        mov (8|M0)               r22.0<4>:ub   r37.1<4;1,0>:ub                  {F@7}
        mov (8|M0)               r77.0<1>:f    r36.0<4;1,0>:b                  
        mad (8|M0)               r79.0<1>:f    r54.0<1;0>:f      r61.0<1;0>:f      r61.0<1>:f       {Compacted,F@7}
        mul (8|M0)               acc0.0<1>:f   r65.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r8.0<1>:f     acc1.0<1;0>:f     acc3.0<1;0>:f     r20.0<1>:f      
        mad (8|M0)               r82.0<1>:f    r57.0<1;0>:f      r66.0<1;0>:f      r66.0<1>:f       {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r60.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r55.0<1>:f    r48.0<1;0>:f      acc2.0<1;0>:f     r49.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r24.0<1>:f    r39.0<4;1,0>:b                   {I@2}
        mad (8|M0)               r27.0<1>:f    r52.0<1;0>:f      acc3.0<1;0>:f     r53.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r3.0<1;0>:f       acc2.0<1;0>:f     r17.0<1>:f       {Compacted}
        mov (8|M0)               r56.0<1>:f    r32.0<4;1,0>:b                  
        mad (8|M0)               r19.0<1>:f    r78.0<1;0>:f      r38.0<1;0>:f      r25.0<1>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r16.0<1;0>:f      r38.0<1;0>:f      r13.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r29.0<1;0>:f      r26.0<1;0>:f      r76.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r15.0<1;0>:f      r26.0<1;0>:f      r21.0<1>:f       {Compacted}
        mov (8|M0)               r80.0<1>:f    r22.0<4;1,0>:b                   {I@1}
        mad (8|M0)               r11.0<1>:f    r50.0<1;0>:f      r40.0<1;0>:f      r40.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r51.0<1;0>:f      r44.0<1;0>:f      r44.0<1>:f       {Compacted}
        mul (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r48.0<1>:f    r37.0<4;1,0>:b                  
        add (8|M0)               r17.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r19.0<1;0>:f      acc0.0<1;0>:f     r24.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r38.0<1>:f    r82.0<1;0>:f      r65.0<1;0>:f      r65.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r56.0<1>:f      
        mov (8|M0)               r21.0<1>:f    r33.0<4;1,0>:b                  
        add (8|M0)               r15.0<1>:f    r27.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r13.0<1>:f    r28.0<1;0>:f      acc1.0<1;0>:f     r77.0<1>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r79.0<1;0>:f      r60.0<1;0>:f      r60.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r58.0<1;0>:f      acc0.0<1;0>:f     r80.0<1>:f       {Compacted}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r12.0<1>:uw   r7.0<2;1,0>:uw                   {$3.dst}
        add (8|M0)               r8.0<1>:f     r17.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@7}
        mad (8|M0)               r9.0<1>:f     r20.0<1;0>:f      acc3.0<1;0>:f     r21.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r2.0<1>:uw    r10.0<2;1,0>:uw                  {$4.dst}
        add (8|M0)               r19.0<1>:f    r15.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   r38.0<1;0>:f      r64.0<1;0>:f      r64.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r16.0<1;0>:f      acc3.0<1;0>:f     r48.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc1.0<1>:f   r11.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,F@6}
        mov (8|M0)               r3.0<1>:f     r12.0<1;1,0>:hf                  {I@2}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@6}
        mov (8|M0)               r18.0<1>:f    r2.0<1;1,0>:hf                   {I@1}
        add (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@7}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     acc0.0<1;0>:f     r3.0<1>:f        {Compacted,F@5}
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      acc3.0<1;0>:f     r18.0<1>:f       {Compacted,F@4}
        add (8|M0)               r95.0<1>:f    r95.0<1;1,0>:f    acc1.0<1;1,0>:f 
// Next chunk of the stream (c + 16).
(~f0.0) goto (8|M0)                          L5992                  L5992                
L5960:
(W)     mov (1|M0)               r101.2<1>:d   r101.3<0;1,0>:d                 
(W)     jmpi                                 L3624                                
L5992:
        join (8|M0)                          L10864                                
L6008:
(W)     shl (1|M0)               r101.4<1>:d   r5.4<0;1,0>:d     1:w              
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r101.5<1>:d   r86.7<0;1,0>:d                  
// Stream 2: loop over this subgroup's chunks c of the stream (one for width 2048): its 16 residual values and norm weights per lane, the squares, then each row's 16 weights and scale.
L6064:
(W)     shl (1|M0)               r8.0<1>:d     r101.5<0;1,0>:d   7:w               {Compacted,I@1}
(W)     add (1|M0)               r101.6<1>:d   r101.5<0;1,0>:d   16:w              
        add3 (8|M0)              r2.0<1>:d     r8.0<0;0>:d       r101.4<0;0>:d     r106.0<1>:d      {I@2}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r101.6<0;1,0>:ud  r86.6<0;1,0>:ud  {I@2}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,A@2}
        shr (8|M0)               r9.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    r98.0<0;1,0>:ud  {AccWrEn,Compacted,A@2}
        and (8|M0)               r16.0<1>:d    r2.0<1;1,0>:d     -4:w               {Compacted}
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r98.1<0>:ud      {I@3}
        addc (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    0x20:ud              {AccWrEn,Compacted,I@3}
        shr (8|M0)               r17.0<1>:ud   r2.0<1;1,0>:ud    4:w              
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r3.0<1;1,0>:ud    r98.2<0;1,0>:ud  {AccWrEn,Compacted}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    268435454:d               {I@3}
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r98.3<0>:ud     
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r38.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r98.4<0;1,0>:ud   r16.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r38.1<2>:d    r14.0<1;1,0>:d                   {I@5}
        add (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r98.5<0;1,0>:ud 
        addc (8|M0)              r19.0<1>:ud   r98.6<0;1,0>:ud   r17.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud  r98.7<0;1,0>:ud 
        addc (8|M0)              r22.0<1>:ud   r18.0<1;1,0>:ud   r99.0<0;1,0>:ud  {AccWrEn,Compacted,I@6}
        mov (8|M0)               r16.1<2>:d    r10.0<1;1,0>:d                  
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r19.0<1;1,0>:ud   r99.2<0;1,0>:ud  {AccWrEn,Compacted,I@6}
        add3 (8|M0)              r24.1<2>:ud   r3.0<1;0>:ud      r20.0<1;0>:ud     r99.1<0>:ud      {I@2}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r23.0<1>:ud   r18.0<1;1,0>:ud   r99.4<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r24.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Load a row's 16 int8 weights of the chunk (four dwords per lane; 128 contiguous bytes per row).
        send.ugm (8|M0)          r30      r24     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add3 (8|M0)              r28.1<2>:ud   r2.0<1;0>:ud      r20.0<1;0>:ud     r99.5<0>:ud      {I@1}
        mov (8|M0)               r28.0<2>:d    r23.0<1;1,0>:d                  
// Load eight floats per lane of the chunk: the residual or the norm weights, values 16l..+7 or 16l + 8..+15.
        send.ugm (8|M0)          r48      r38     null:0  0x0            0x04804580           {$6} // wr:2+0, rd:8; load.ugm.d32x8.a64
// Load a row's 16 int8 weights of the chunk (four dwords per lane; 128 contiguous bytes per row).
        send.ugm (8|M0)          r34      r28     null:0  0x0            0x04403580           {A@1,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
// Load eight floats per lane of the chunk: the residual or the norm weights, values 16l..+7 or 16l + 8..+15.
        send.ugm (8|M0)          r40      r16     null:0  0x0            0x04804580           {$8} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r56.1<2>:ud   r12.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted}
        add (8|M0)               r58.1<2>:ud   r8.0<1;1,0>:ud    r14.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r56.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r58.0<2>:d    r15.0<1;1,0>:d                  
// Load eight floats per lane of the chunk: the residual or the norm weights, values 16l..+7 or 16l + 8..+15.
        send.ugm (8|M0)          r60      r56     null:0  0x0            0x04804580           {A@2,$9} // wr:2+0, rd:8; load.ugm.d32x8.a64
// Load eight floats per lane of the chunk: the residual or the norm weights, values 16l..+7 or 16l + 8..+15.
        send.ugm (8|M0)          r68      r58     null:0  0x0            0x04804580           {A@1,$10} // wr:2+0, rd:8; load.ugm.d32x8.a64
        addc (8|M0)              r2.0<1>:ud    r19.0<1;1,0>:ud   r99.6<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r22.1<2>:ud   r26.0<1;0>:ud     r21.0<1;0>:ud     r99.3<0>:ud     
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r9.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r24.1<2>:ud   r3.0<1;0>:ud      r21.0<1;0>:ud     r99.7<0>:ud      {I@2}
        mov (8|M0)               r24.0<2>:d    r2.0<1;1,0>:d                   
// Load a row's FP16 scale of the lane's 32-value block.
        send.ugm (8|M0)          r7       r22     null:0  0x0            0x04100B80           {A@3,$11} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load a row's FP16 scale of the lane's 32-value block.
        send.ugm (8|M0)          r10      r24     null:0  0x0            0x04100B80           {A@1,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r11.0<4>:ub   r30.3<4;1,0>:ub                  {$5.dst}
        mov (8|M0)               r8.0<4>:ub    r31.3<4;1,0>:ub                 
        mov (8|M0)               r17.0<4>:ub   r30.2<4;1,0>:ub                  {$8.src}
        mov (8|M0)               r3.0<4>:ub    r31.2<4;1,0>:ub                 
        mov (8|M0)               r12.0<4>:ub   r34.3<4;1,0>:ub                  {$7.dst}
        mov (8|M0)               r13.0<4>:ub   r35.3<4;1,0>:ub                 
        mov (8|M0)               r2.0<4>:ub    r32.3<4;1,0>:ub                 
        mov (8|M0)               r16.0<1>:f    r11.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r9.0<1>:f     r8.0<4;1,0>:b                    {I@6}
        mov (8|M0)               r19.0<4>:ub   r34.2<4;1,0>:ub                 
        mov (8|M0)               r21.0<4>:ub   r35.2<4;1,0>:ub                 
        mov (8|M0)               r22.0<4>:ub   r36.3<4;1,0>:ub                  {$11.src}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   r43.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               acc1.0<1>:f   r47.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r18.0<1>:f    r12.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r20.0<1>:f    r13.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r24.0<4>:ub   r30.1<4;1,0>:ub                  {$12.src}
        mov (8|M0)               r25.0<4>:ub   r31.1<4;1,0>:ub                 
        mov (8|M0)               r27.0<4>:ub   r32.2<4;1,0>:ub                 
        mov (8|M0)               r28.0<4>:ub   r33.3<4;1,0>:ub                 
        mov (8|M0)               r38.0<4>:ub   r34.1<4;1,0>:ub                 
        mov (8|M0)               r39.0<4>:ub   r35.1<4;1,0>:ub                 
        mov (8|M0)               r57.0<4>:ub   r37.3<4;1,0>:ub                  {$9.src}
        mul (8|M0)               acc2.0<1>:f   r42.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r26.0<1>:f    r46.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r76.0<1>:f    r43.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r77.0<1>:f    r47.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r8.0<1>:f     r17.0<4;1,0>:b                  
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted,$9.dst}
        mov (8|M0)               r29.0<1>:f    r19.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r56.0<1>:f    r22.0<4;1,0>:b                   {I@7}
        mul (8|M0)               r16.0<1>:f    acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r12.0<1>:f    r3.0<4;1,0>:b                   
        mov (8|M0)               r13.0<1>:f    r2.0<4;1,0>:b                   
        mul (8|M0)               r18.0<1>:f    acc0.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r20.0<1>:f    acc1.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r17.0<1>:f    r21.0<4;1,0>:b                  
        mov (8|M0)               r3.0<4>:ub    r36.2<4;1,0>:ub                  {F@5}
        mov (8|M0)               r79.0<4>:ub   r33.2<4;1,0>:ub                 
        mul (8|M0)               r58.0<1>:f    r67.0<1;1,0>:f    r75.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r80.0<1>:f    r25.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r88.0<1>:f    r27.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r78.0<1>:f    r28.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r84.0<1>:f    r38.0<4;1,0>:b                   {I@5}
        mad (8|M0)               r83.0<1>:f    r77.0<1;0>:f      r46.0<1;0>:f      r46.0<1>:f       {Compacted}
        mul (8|M0)               r19.0<1>:f    r62.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r22.0<4>:ub   r32.1<4;1,0>:ub                 
        mul (8|M0)               r56.0<1>:f    acc3.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r2.0<1>:f     r41.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r59.0<1>:f    r9.0<1;0>:f       r26.0<1;0>:f      r12.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r13.0<1>:f    acc3.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r15.0<1>:f    r16.0<1;0>:f      acc2.0<1;0>:f     r8.0<1>:f        {Compacted}
        mad (8|M0)               r81.0<1>:f    r18.0<1;0>:f      acc2.0<1;0>:f     r29.0<1>:f       {Compacted}
        mov (8|M0)               r21.0<1>:f    r24.0<4;1,0>:b                  
        mad (8|M0)               r82.0<1>:f    r20.0<1;0>:f      r26.0<1;0>:f      r17.0<1>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r76.0<1;0>:f      r42.0<1;0>:f      r42.0<1>:f       {Compacted}
        mul (8|M0)               r28.0<1>:f    r63.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r9.0<1>:f     r3.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r12.0<4>:ub   r36.1<4;1,0>:ub                  {F@7}
        mov (8|M0)               r8.0<1>:f     r39.0<4;1,0>:b                  
        mov (8|M0)               r16.0<1>:f    r57.0<4;1,0>:b                  
        mov (8|M0)               r24.0<4>:ub   r37.2<4;1,0>:ub                  {F@7}
        mov (8|M0)               r25.0<1>:f    r79.0<4;1,0>:b                   {I@4}
        mul (8|M0)               r38.0<1>:f    r66.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r78.0<1>:f    r58.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r51.0<1>:f    r83.0<1;0>:f      r45.0<1;0>:f      r45.0<1>:f       {Compacted}
        mov (8|M0)               r49.0<1>:f    r35.0<4;1,0>:b                  
        mov (8|M0)               r53.0<1>:f    r34.0<4;1,0>:b                  
        mul (8|M0)               acc3.0<1>:f   r40.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r44.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r29.0<1>:f    r13.0<1;0>:f      r19.0<1;0>:f      r88.0<1>:f       {Compacted}
        mul (8|M0)               r26.0<1>:f    r61.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   r15.0<1;0>:f      r2.0<1;0>:f       r21.0<1>:f       {Compacted}
        mov (8|M0)               r20.0<1>:f    r30.0<4;1,0>:b                  
        mov (8|M0)               r17.0<1>:f    r31.0<4;1,0>:b                  
        mov (8|M0)               r76.0<1>:f    r22.0<4;1,0>:b                   {I@3}
        mad (8|M0)               r50.0<1>:f    r27.0<1;0>:f      r41.0<1;0>:f      r41.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r59.0<1;0>:f      acc0.0<1;0>:f     r80.0<1>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r28.0<1;0>:f      r62.0<1;0>:f      r62.0<1>:f       {Compacted}
        mov (8|M0)               r39.0<4>:ub   r33.1<4;1,0>:ub                 
        mul (8|M0)               r57.0<1>:f    r67.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r16.0<1>:f    r58.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r48.0<1>:f    r82.0<1;0>:f      acc0.0<1;0>:f     r8.0<1>:f        {Compacted}
        mad (8|M0)               r52.0<1>:f    r81.0<1;0>:f      r2.0<1;0>:f       r84.0<1>:f       {Compacted}
        mov (8|M0)               r13.0<1>:f    r24.0<4;1,0>:b                   {I@2}
        mad (8|M0)               r15.0<1>:f    r56.0<1;0>:f      r19.0<1;0>:f      r9.0<1>:f        {Compacted}
        mov (8|M0)               r21.0<1>:f    r12.0<4;1,0>:b                  
        mov (8|M0)               r22.0<4>:ub   r37.1<4;1,0>:ub                  {F@7}
        mov (8|M0)               r77.0<1>:f    r36.0<4;1,0>:b                  
        mad (8|M0)               r79.0<1>:f    r54.0<1;0>:f      r61.0<1;0>:f      r61.0<1>:f       {Compacted,F@7}
        mul (8|M0)               acc0.0<1>:f   r65.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r8.0<1>:f     acc1.0<1;0>:f     acc3.0<1;0>:f     r20.0<1>:f      
        mad (8|M0)               r82.0<1>:f    r57.0<1;0>:f      r66.0<1;0>:f      r66.0<1>:f       {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r60.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r55.0<1>:f    r48.0<1;0>:f      acc2.0<1;0>:f     r49.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r24.0<1>:f    r39.0<4;1,0>:b                   {I@2}
        mad (8|M0)               r27.0<1>:f    r52.0<1;0>:f      acc3.0<1;0>:f     r53.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r3.0<1;0>:f       acc2.0<1;0>:f     r17.0<1>:f       {Compacted}
        mov (8|M0)               r56.0<1>:f    r32.0<4;1,0>:b                  
        mad (8|M0)               r19.0<1>:f    r78.0<1;0>:f      r38.0<1;0>:f      r25.0<1>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r16.0<1;0>:f      r38.0<1;0>:f      r13.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r29.0<1;0>:f      r26.0<1;0>:f      r76.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r15.0<1;0>:f      r26.0<1;0>:f      r21.0<1>:f       {Compacted}
        mov (8|M0)               r80.0<1>:f    r22.0<4;1,0>:b                   {I@1}
        mad (8|M0)               r11.0<1>:f    r50.0<1;0>:f      r40.0<1;0>:f      r40.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r51.0<1;0>:f      r44.0<1;0>:f      r44.0<1>:f       {Compacted}
        mul (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r48.0<1>:f    r37.0<4;1,0>:b                  
        add (8|M0)               r17.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r19.0<1;0>:f      acc0.0<1;0>:f     r24.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r38.0<1>:f    r82.0<1;0>:f      r65.0<1;0>:f      r65.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r56.0<1>:f      
        mov (8|M0)               r21.0<1>:f    r33.0<4;1,0>:b                  
        add (8|M0)               r15.0<1>:f    r27.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r13.0<1>:f    r28.0<1;0>:f      acc1.0<1;0>:f     r77.0<1>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r79.0<1;0>:f      r60.0<1;0>:f      r60.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r58.0<1;0>:f      acc0.0<1;0>:f     r80.0<1>:f       {Compacted}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r12.0<1>:uw   r7.0<2;1,0>:uw                   {$11.dst}
        add (8|M0)               r8.0<1>:f     r17.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@7}
        mad (8|M0)               r9.0<1>:f     r20.0<1;0>:f      acc3.0<1;0>:f     r21.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r2.0<1>:uw    r10.0<2;1,0>:uw                  {$12.dst}
        add (8|M0)               r19.0<1>:f    r15.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   r38.0<1;0>:f      r64.0<1;0>:f      r64.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r16.0<1;0>:f      acc3.0<1;0>:f     r48.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc1.0<1>:f   r11.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,F@6}
        mov (8|M0)               r3.0<1>:f     r12.0<1;1,0>:hf                  {I@2}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@6}
        mov (8|M0)               r18.0<1>:f    r2.0<1;1,0>:hf                   {I@1}
        add (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@7}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc0.0<1;0>:f     r3.0<1>:f        {Compacted,F@5}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc3.0<1;0>:f     r18.0<1>:f       {Compacted,F@4}
        add (8|M0)               r87.0<1>:f    r87.0<1;1,0>:f    acc1.0<1;1,0>:f 
// Next chunk of the stream (c + 16).
(~f1.1) goto (8|M0)                          L8432                  L8432                
L8400:
(W)     mov (1|M0)               r101.5<1>:d   r101.6<0;1,0>:d                 
(W)     jmpi                                 L6064                                
L8432:
        join (8|M0)                          L10864                                
L8448:
(W)     mul (1|M0)               r101.7<1>:d   r5.4<0;1,0>:d     3:w              
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r102.0<1>:d   r86.7<0;1,0>:d                  
// Stream 3: loop over this subgroup's chunks c of the stream (one for width 2048): its 16 residual values and norm weights per lane, the squares, then each row's 16 weights and scale.
L8504:
(W)     shl (1|M0)               r8.0<1>:d     r102.0<0;1,0>:d   7:w               {Compacted,I@1}
(W)     add (1|M0)               r102.1<1>:d   r102.0<0;1,0>:d   16:w               {Compacted}
        add3 (8|M0)              r2.0<1>:d     r8.0<0;0>:d       r101.7<0;0>:d     r106.0<1>:d      {I@2}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r102.1<0;1,0>:ud  r86.6<0;1,0>:ud  {I@2}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,A@2}
        shr (8|M0)               r9.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    r98.0<0;1,0>:ud  {AccWrEn,Compacted,A@2}
        and (8|M0)               r16.0<1>:d    r2.0<1;1,0>:d     -4:w               {Compacted}
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r98.1<0>:ud      {I@3}
        addc (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    0x20:ud              {AccWrEn,Compacted,I@3}
        shr (8|M0)               r17.0<1>:ud   r2.0<1;1,0>:ud    4:w              
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r3.0<1;1,0>:ud    r98.2<0;1,0>:ud  {AccWrEn,Compacted}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    268435454:d               {I@3}
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r98.3<0>:ud     
        addc (8|M0)              r15.0<1>:ud   r13.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r38.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r98.4<0;1,0>:ud   r16.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r38.1<2>:d    r14.0<1;1,0>:d                   {I@5}
        add (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r98.5<0;1,0>:ud 
        addc (8|M0)              r19.0<1>:ud   r98.6<0;1,0>:ud   r17.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud  r98.7<0;1,0>:ud 
        addc (8|M0)              r22.0<1>:ud   r18.0<1;1,0>:ud   r99.0<0;1,0>:ud  {AccWrEn,Compacted,I@6}
        mov (8|M0)               r16.1<2>:d    r10.0<1;1,0>:d                  
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r19.0<1;1,0>:ud   r99.2<0;1,0>:ud  {AccWrEn,Compacted,I@6}
        add3 (8|M0)              r24.1<2>:ud   r3.0<1;0>:ud      r20.0<1;0>:ud     r99.1<0>:ud      {I@2}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r23.0<1>:ud   r18.0<1;1,0>:ud   r99.4<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r24.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Load a row's 16 int8 weights of the chunk (four dwords per lane; 128 contiguous bytes per row).
        send.ugm (8|M0)          r30      r24     null:0  0x0            0x04403580           {A@2,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add3 (8|M0)              r28.1<2>:ud   r2.0<1;0>:ud      r20.0<1;0>:ud     r99.5<0>:ud      {I@1}
        mov (8|M0)               r28.0<2>:d    r23.0<1;1,0>:d                  
// Load eight floats per lane of the chunk: the residual or the norm weights, values 16l..+7 or 16l + 8..+15.
        send.ugm (8|M0)          r48      r38     null:0  0x0            0x04804580           {$14} // wr:2+0, rd:8; load.ugm.d32x8.a64
// Load a row's 16 int8 weights of the chunk (four dwords per lane; 128 contiguous bytes per row).
        send.ugm (8|M0)          r34      r28     null:0  0x0            0x04403580           {A@1,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
// Load eight floats per lane of the chunk: the residual or the norm weights, values 16l..+7 or 16l + 8..+15.
        send.ugm (8|M0)          r40      r16     null:0  0x0            0x04804580           {$2} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r56.1<2>:ud   r12.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted}
        add (8|M0)               r58.1<2>:ud   r8.0<1;1,0>:ud    r14.0<1;1,0>:ud  {Compacted}
        mov (8|M0)               r56.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r58.0<2>:d    r15.0<1;1,0>:d                  
// Load eight floats per lane of the chunk: the residual or the norm weights, values 16l..+7 or 16l + 8..+15.
        send.ugm (8|M0)          r60      r56     null:0  0x0            0x04804580           {A@2,$3} // wr:2+0, rd:8; load.ugm.d32x8.a64
// Load eight floats per lane of the chunk: the residual or the norm weights, values 16l..+7 or 16l + 8..+15.
        send.ugm (8|M0)          r68      r58     null:0  0x0            0x04804580           {A@1,$4} // wr:2+0, rd:8; load.ugm.d32x8.a64
        addc (8|M0)              r2.0<1>:ud    r19.0<1;1,0>:ud   r99.6<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r22.1<2>:ud   r26.0<1;0>:ud     r21.0<1;0>:ud     r99.3<0>:ud     
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r22.0<2>:d    r9.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r24.1<2>:ud   r3.0<1;0>:ud      r21.0<1;0>:ud     r99.7<0>:ud      {I@2}
        mov (8|M0)               r24.0<2>:d    r2.0<1;1,0>:d                   
// Load a row's FP16 scale of the lane's 32-value block.
        send.ugm (8|M0)          r7       r22     null:0  0x0            0x04100B80           {A@3,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load a row's FP16 scale of the lane's 32-value block.
        send.ugm (8|M0)          r10      r24     null:0  0x0            0x04100B80           {A@1,$6} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r11.0<4>:ub   r30.3<4;1,0>:ub                  {$13.dst}
        mov (8|M0)               r8.0<4>:ub    r31.3<4;1,0>:ub                 
        mov (8|M0)               r17.0<4>:ub   r30.2<4;1,0>:ub                  {$2.src}
        mov (8|M0)               r3.0<4>:ub    r31.2<4;1,0>:ub                 
        mov (8|M0)               r12.0<4>:ub   r34.3<4;1,0>:ub                  {$15.dst}
        mov (8|M0)               r13.0<4>:ub   r35.3<4;1,0>:ub                 
        mov (8|M0)               r2.0<4>:ub    r32.3<4;1,0>:ub                 
        mov (8|M0)               r16.0<1>:f    r11.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r9.0<1>:f     r8.0<4;1,0>:b                    {I@6}
        mov (8|M0)               r19.0<4>:ub   r34.2<4;1,0>:ub                 
        mov (8|M0)               r21.0<4>:ub   r35.2<4;1,0>:ub                 
        mov (8|M0)               r22.0<4>:ub   r36.3<4;1,0>:ub                  {$5.src}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   r43.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               acc1.0<1>:f   r47.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r18.0<1>:f    r12.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r20.0<1>:f    r13.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r24.0<4>:ub   r30.1<4;1,0>:ub                  {$6.src}
        mov (8|M0)               r25.0<4>:ub   r31.1<4;1,0>:ub                 
        mov (8|M0)               r27.0<4>:ub   r32.2<4;1,0>:ub                 
        mov (8|M0)               r28.0<4>:ub   r33.3<4;1,0>:ub                 
        mov (8|M0)               r38.0<4>:ub   r34.1<4;1,0>:ub                 
        mov (8|M0)               r39.0<4>:ub   r35.1<4;1,0>:ub                 
        mov (8|M0)               r57.0<4>:ub   r37.3<4;1,0>:ub                  {$3.src}
        mul (8|M0)               acc2.0<1>:f   r42.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r26.0<1>:f    r46.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r76.0<1>:f    r43.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r77.0<1>:f    r47.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r8.0<1>:f     r17.0<4;1,0>:b                  
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc3.0<1>:f   r63.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted,$3.dst}
        mov (8|M0)               r29.0<1>:f    r19.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r56.0<1>:f    r22.0<4;1,0>:b                   {I@7}
        mul (8|M0)               r16.0<1>:f    acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r12.0<1>:f    r3.0<4;1,0>:b                   
        mov (8|M0)               r13.0<1>:f    r2.0<4;1,0>:b                   
        mul (8|M0)               r18.0<1>:f    acc0.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r20.0<1>:f    acc1.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r17.0<1>:f    r21.0<4;1,0>:b                  
        mov (8|M0)               r3.0<4>:ub    r36.2<4;1,0>:ub                  {F@5}
        mov (8|M0)               r79.0<4>:ub   r33.2<4;1,0>:ub                 
        mul (8|M0)               r58.0<1>:f    r67.0<1;1,0>:f    r75.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r80.0<1>:f    r25.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r88.0<1>:f    r27.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r78.0<1>:f    r28.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r84.0<1>:f    r38.0<4;1,0>:b                   {I@5}
        mad (8|M0)               r83.0<1>:f    r77.0<1;0>:f      r46.0<1;0>:f      r46.0<1>:f       {Compacted}
        mul (8|M0)               r19.0<1>:f    r62.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r22.0<4>:ub   r32.1<4;1,0>:ub                 
        mul (8|M0)               r56.0<1>:f    acc3.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r2.0<1>:f     r41.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r59.0<1>:f    r9.0<1;0>:f       r26.0<1;0>:f      r12.0<1>:f       {Compacted}
        mul (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r13.0<1>:f    acc3.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r15.0<1>:f    r16.0<1;0>:f      acc2.0<1;0>:f     r8.0<1>:f        {Compacted}
        mad (8|M0)               r81.0<1>:f    r18.0<1;0>:f      acc2.0<1;0>:f     r29.0<1>:f       {Compacted}
        mov (8|M0)               r21.0<1>:f    r24.0<4;1,0>:b                  
        mad (8|M0)               r82.0<1>:f    r20.0<1;0>:f      r26.0<1;0>:f      r17.0<1>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r76.0<1;0>:f      r42.0<1;0>:f      r42.0<1>:f       {Compacted}
        mul (8|M0)               r28.0<1>:f    r63.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r9.0<1>:f     r3.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r12.0<4>:ub   r36.1<4;1,0>:ub                  {F@7}
        mov (8|M0)               r8.0<1>:f     r39.0<4;1,0>:b                  
        mov (8|M0)               r16.0<1>:f    r57.0<4;1,0>:b                  
        mov (8|M0)               r24.0<4>:ub   r37.2<4;1,0>:ub                  {F@7}
        mov (8|M0)               r25.0<1>:f    r79.0<4;1,0>:b                   {I@4}
        mul (8|M0)               r38.0<1>:f    r66.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r78.0<1>:f    r58.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r51.0<1>:f    r83.0<1;0>:f      r45.0<1;0>:f      r45.0<1>:f       {Compacted}
        mov (8|M0)               r49.0<1>:f    r35.0<4;1,0>:b                  
        mov (8|M0)               r53.0<1>:f    r34.0<4;1,0>:b                  
        mul (8|M0)               acc3.0<1>:f   r40.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r44.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r29.0<1>:f    r13.0<1;0>:f      r19.0<1;0>:f      r88.0<1>:f       {Compacted}
        mul (8|M0)               r26.0<1>:f    r61.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   r15.0<1;0>:f      r2.0<1;0>:f       r21.0<1>:f       {Compacted}
        mov (8|M0)               r20.0<1>:f    r30.0<4;1,0>:b                  
        mov (8|M0)               r17.0<1>:f    r31.0<4;1,0>:b                  
        mov (8|M0)               r76.0<1>:f    r22.0<4;1,0>:b                   {I@3}
        mad (8|M0)               r50.0<1>:f    r27.0<1;0>:f      r41.0<1;0>:f      r41.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r59.0<1;0>:f      acc0.0<1;0>:f     r80.0<1>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r28.0<1;0>:f      r62.0<1;0>:f      r62.0<1>:f       {Compacted}
        mov (8|M0)               r39.0<4>:ub   r33.1<4;1,0>:ub                 
        mul (8|M0)               r57.0<1>:f    r67.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r16.0<1>:f    r58.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r48.0<1>:f    r82.0<1;0>:f      acc0.0<1;0>:f     r8.0<1>:f        {Compacted}
        mad (8|M0)               r52.0<1>:f    r81.0<1;0>:f      r2.0<1;0>:f       r84.0<1>:f       {Compacted}
        mov (8|M0)               r13.0<1>:f    r24.0<4;1,0>:b                   {I@2}
        mad (8|M0)               r15.0<1>:f    r56.0<1;0>:f      r19.0<1;0>:f      r9.0<1>:f        {Compacted}
        mov (8|M0)               r21.0<1>:f    r12.0<4;1,0>:b                  
        mov (8|M0)               r22.0<4>:ub   r37.1<4;1,0>:ub                  {F@7}
        mov (8|M0)               r77.0<1>:f    r36.0<4;1,0>:b                  
        mad (8|M0)               r79.0<1>:f    r54.0<1;0>:f      r61.0<1;0>:f      r61.0<1>:f       {Compacted,F@7}
        mul (8|M0)               acc0.0<1>:f   r65.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r8.0<1>:f     acc1.0<1;0>:f     acc3.0<1;0>:f     r20.0<1>:f      
        mad (8|M0)               r82.0<1>:f    r57.0<1;0>:f      r66.0<1;0>:f      r66.0<1>:f       {Compacted,F@7}
        mul (8|M0)               acc1.0<1>:f   r60.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r55.0<1>:f    r48.0<1;0>:f      acc2.0<1;0>:f     r49.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r24.0<1>:f    r39.0<4;1,0>:b                   {I@2}
        mad (8|M0)               r27.0<1>:f    r52.0<1;0>:f      acc3.0<1;0>:f     r53.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r3.0<1;0>:f       acc2.0<1;0>:f     r17.0<1>:f       {Compacted}
        mov (8|M0)               r56.0<1>:f    r32.0<4;1,0>:b                  
        mad (8|M0)               r19.0<1>:f    r78.0<1;0>:f      r38.0<1;0>:f      r25.0<1>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r16.0<1;0>:f      r38.0<1;0>:f      r13.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r29.0<1;0>:f      r26.0<1;0>:f      r76.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r15.0<1;0>:f      r26.0<1;0>:f      r21.0<1>:f       {Compacted}
        mov (8|M0)               r80.0<1>:f    r22.0<4;1,0>:b                   {I@1}
        mad (8|M0)               r11.0<1>:f    r50.0<1;0>:f      r40.0<1;0>:f      r40.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r51.0<1;0>:f      r44.0<1;0>:f      r44.0<1>:f       {Compacted}
        mul (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r48.0<1>:f    r37.0<4;1,0>:b                  
        add (8|M0)               r17.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r19.0<1;0>:f      acc0.0<1;0>:f     r24.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r38.0<1>:f    r82.0<1;0>:f      r65.0<1;0>:f      r65.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc1.0<1;0>:f     r56.0<1>:f      
        mov (8|M0)               r21.0<1>:f    r33.0<4;1,0>:b                  
        add (8|M0)               r15.0<1>:f    r27.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r13.0<1>:f    r28.0<1;0>:f      acc1.0<1;0>:f     r77.0<1>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r79.0<1;0>:f      r60.0<1;0>:f      r60.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r58.0<1;0>:f      acc0.0<1;0>:f     r80.0<1>:f       {Compacted}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r12.0<1>:uw   r7.0<2;1,0>:uw                   {$5.dst}
        add (8|M0)               r8.0<1>:f     r17.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@7}
        mad (8|M0)               r9.0<1>:f     r20.0<1;0>:f      acc3.0<1;0>:f     r21.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r2.0<1>:uw    r10.0<2;1,0>:uw                  {$6.dst}
        add (8|M0)               r19.0<1>:f    r15.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   r38.0<1;0>:f      r64.0<1;0>:f      r64.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r16.0<1;0>:f      acc3.0<1;0>:f     r48.0<1>:f       {Compacted,F@6}
        add (8|M0)               acc1.0<1>:f   r11.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,F@6}
        mov (8|M0)               r3.0<1>:f     r12.0<1;1,0>:hf                  {I@2}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@6}
        mov (8|M0)               r18.0<1>:f    r2.0<1;1,0>:hf                   {I@1}
        add (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    acc3.0<1;1,0>:f  {F@7}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc0.0<1;0>:f     r3.0<1>:f        {Compacted,F@5}
        mad (8|M0)               r96.0<1>:f    r96.0<1;0>:f      acc3.0<1;0>:f     r18.0<1>:f       {Compacted,F@4}
        add (8|M0)               r97.0<1>:f    r97.0<1;1,0>:f    acc1.0<1;1,0>:f 
// Next chunk of the stream (c + 16).
(~f1.0) goto (8|M0)                          L10864                  L10864                
L10832:
(W)     mov (1|M0)               r102.0<1>:d   r102.1<0;1,0>:d                 
(W)     jmpi                                 L8504                                
L10864:
        join (8|M0)                          L10880                                
L10880:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$0.dst}
        mov (8|M0)               r2.0<1>:f     r91.0<1;1,0>:f                   {Compacted,I@1}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r86.0<1;1,0>:w    0:w              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
(W)     shl (1|M0)               r102.2<1>:d   r86.7<0;1,0>:d    2:w              
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r6.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r103.0<1>:f   r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
// Lane 0 stores each subgroup sum to SLM (after a reduction over the lanes): per stream its squares, then row 0's and row 1's partial dot.
(~f0.1) goto (8|M0)                          L11064                  L11064                
L11040:
(W)     add (1|M0)               r2.0<1>:d     r102.2<0;1,0>:d   512:w               {Compacted,I@2}
// Store one subgroup sum to SLM.
(W)     send.slm (1|M0)          null     r2      r103:1  0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11064:
        join (8|M0)                          L11080                                
L11080:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$7.src}
        mov (8|M0)               r2.0<1>:ud    r93.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r107.0<1>:f   r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L11240                  L11240                
L11208:
(W)     mov (1|M0)               r2.0<1>:ud    r102.2<0;1,0>:ud                
// Store one subgroup sum to SLM.
(W)     send.slm (1|M0)          null     r2      r107:1  0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11240:
        join (8|M0)                          L11256                                
L11256:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$8.src}
        mov (8|M0)               r2.0<1>:ud    r100.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r108.0<1>:f   r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L11408                  L11408                
L11384:
(W)     add (1|M0)               r2.0<1>:d     r102.2<0;1,0>:d   256:w               {Compacted}
// Store one subgroup sum to SLM.
(W)     send.slm (1|M0)          null     r2      r108:1  0x0            0x02008504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11408:
        join (8|M0)                          L11424                                
L11424:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$9.src}
        mov (8|M0)               r2.0<1>:ud    r95.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r109.0<1>:f   r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L11576                  L11576                
L11552:
(W)     add (1|M0)               r2.0<1>:d     r102.2<0;1,0>:d   576:w               {Compacted}
// Store one subgroup sum to SLM.
(W)     send.slm (1|M0)          null     r2      r109:1  0x0            0x02008504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11576:
        join (8|M0)                          L11592                                
L11592:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$10.src}
        mov (8|M0)               r2.0<1>:ud    r104.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r110.0<1>:f   r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L11744                  L11744                
L11720:
(W)     add (1|M0)               r2.0<1>:d     r102.2<0;1,0>:d   64:w               {Compacted}
// Store one subgroup sum to SLM.
(W)     send.slm (1|M0)          null     r2      r110:1  0x0            0x02008504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11744:
        join (8|M0)                          L11760                                
L11760:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$11.src}
        mov (8|M0)               r2.0<1>:ud    r94.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r111.0<1>:f   r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L11912                  L11912                
L11888:
(W)     add (1|M0)               r2.0<1>:d     r102.2<0;1,0>:d   320:w               {Compacted}
// Store one subgroup sum to SLM.
(W)     send.slm (1|M0)          null     r2      r111:1  0x0            0x02008504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32x1t.a32
L11912:
        join (8|M0)                          L11928                                
L11928:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$12.src}
        mov (8|M0)               r2.0<1>:ud    r87.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r112.0<1>:f   r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L12080                  L12080                
L12056:
(W)     add (1|M0)               r2.0<1>:d     r102.2<0;1,0>:d   640:w               {Compacted}
// Store one subgroup sum to SLM.
(W)     send.slm (1|M0)          null     r2      r112:1  0x0            0x02008504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12080:
        join (8|M0)                          L12096                                
L12096:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$13.src}
        mov (8|M0)               r2.0<1>:ud    r89.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r113.0<1>:f   r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L12248                  L12248                
L12224:
(W)     add (1|M0)               r2.0<1>:d     r102.2<0;1,0>:d   128:w               {Compacted}
// Store one subgroup sum to SLM.
(W)     send.slm (1|M0)          null     r2      r113:1  0x0            0x02008504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12248:
        join (8|M0)                          L12264                                
L12264:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$14.src}
        mov (8|M0)               r2.0<1>:ud    r90.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r114.0<1>:f   r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L12416                  L12416                
L12392:
(W)     add (1|M0)               r2.0<1>:d     r102.2<0;1,0>:d   384:w               {Compacted}
// Store one subgroup sum to SLM.
(W)     send.slm (1|M0)          null     r2      r114:1  0x0            0x02008504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12416:
        join (8|M0)                          L12432                                
L12432:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$15.src}
        mov (8|M0)               r2.0<1>:ud    r97.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r115.0<1>:f   r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L12584                  L12584                
L12560:
(W)     add (1|M0)               r2.0<1>:d     r102.2<0;1,0>:d   704:w               {Compacted}
// Store one subgroup sum to SLM.
(W)     send.slm (1|M0)          null     r2      r115:1  0x0            0x02008504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12584:
        join (8|M0)                          L12600                                
L12600:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$0.src}
        mov (8|M0)               r2.0<1>:ud    r105.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r116.0<1>:f   r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L12752                  L12752                
L12728:
(W)     add (1|M0)               r2.0<1>:d     r102.2<0;1,0>:d   192:w               {Compacted}
// Store one subgroup sum to SLM.
(W)     send.slm (1|M0)          null     r2      r116:1  0x0            0x02008504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12752:
        join (8|M0)                          L12768                                
L12768:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$1.src}
        mov (8|M0)               r2.0<1>:ud    r96.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r117.0<1>:f   r6.1<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L12920                  L12920                
L12896:
(W)     add (1|M0)               r2.0<1>:d     r102.2<0;1,0>:d   448:w               {Compacted}
// Store one subgroup sum to SLM.
(W)     send.slm (1|M0)          null     r2      r117:1  0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L12920:
        join (8|M0)                          L12936                                
L12936:
        sync.nop                             null                             {Compacted,$2.src}
// SLM fence and barrier: every subgroup's partials are written before any is read.
(W)     send.slm (1|M0)          r2       r85     null:0  0x0            0x0210001F           {$3} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r85.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$3.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$4} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        or (8|M0)                r118.0<1>:d   r86.5<0;1,0>:d    r1.0<1;1,0>:uw  
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r118.0<1;1,0>:ud  r5.5<0;1,0>:ud   {I@1}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x2:uw             
// Work-items 0 and 1, for rows below n: per stream add the 16 squares and the row's 16 partial dots in subgroup order.
(~f0.1) goto (8|M0)                          L17216                  L17216                
L13096:
(W)     mov (1|M0)               r7.0<1>:ud    0x240:uw                             
(W)     mov (1|M0)               r2.0<1>:ud    0x200:uw                             
// Load the squares and partial dots from SLM.
(W)     send.slm (1|M0)          r8       r7      null:0  0x0            0x0210C500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x8t.a32
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210C500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r9.0<1>:ud    0x280:uw                             
(W)     mov (1|M0)               r11.0<1>:ud   0x2C0:uw                             
(W)     send.slm (1|M0)          r10      r9      null:0  0x0            0x0210C500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r12      r11     null:0  0x0            0x0210C500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x8t.a32
        shl (8|M0)               r13.0<1>:w    r1.0<1;1,0>:w     8:w              
(W)     add (1|M0)               r13.5<1>:f    r8.0<0;1,0>:f     0.0:f               {Compacted,$5.dst}
(W)     add (1|M0)               r6.1<1>:f     r3.0<0;1,0>:f     0.0:f               {Compacted,$6.dst}
(W)     add (1|M0)               r2.0<1>:f     r13.5<0;1,0>:f    r8.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r13.4<1>:f    r6.1<0;1,0>:f     r3.1<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.1<1>:f     r10.0<0;1,0>:f    0.0:f               {Compacted,$7.dst}
(W)     add (1|M0)               r9.0<1>:f     r2.0<0;1,0>:f     r8.2<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r9.2<1>:f     r12.0<0;1,0>:f    0.0:f               {Compacted,$8.dst}
(W)     add (1|M0)               r15.0<1>:f    r13.4<0;1,0>:f    r3.2<0;1,0>:f    {F@4}
(W)     add (1|M0)               r9.1<1>:f     r2.1<0;1,0>:f     r10.1<0;1,0>:f   {F@4}
(W)     add (1|M0)               r6.2<1>:f     r9.0<0;1,0>:f     r8.3<0;1,0>:f    {F@4}
(W)     add (1|M0)               r6.4<1>:f     r9.2<0;1,0>:f     r12.1<0;1,0>:f   {F@4}
        or (8|M0)                r11.0<1>:d    r13.0<1;1,0>:uw   128:w               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x260:uw                             
(W)     add (1|M0)               r2.2<1>:f     r15.0<0;1,0>:f    r3.3<0;1,0>:f    {F@4}
(W)     add (1|M0)               r6.3<1>:f     r9.1<0;1,0>:f     r10.2<0;1,0>:f   {F@4}
(W)     add (1|M0)               r13.5<1>:f    r6.2<0;1,0>:f     r8.4<0;1,0>:f    {F@4}
(W)     add (1|M0)               r13.7<1>:f    r6.4<0;1,0>:f     r12.2<0;1,0>:f   {F@4}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r25      r11     null:0  0x0            0x02403500           {$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.slm (1|M0)          r11      r2      null:0  0x0            0x0210C500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r6.1<1>:f     r2.2<0;1,0>:f     r3.4<0;1,0>:f   
(W)     add (1|M0)               r13.6<1>:f    r6.3<0;1,0>:f     r10.3<0;1,0>:f   {F@4}
        sync.nop                             null                             {Compacted,$10.src}
(W)     add (1|M0)               r2.4<1>:f     r13.7<0;1,0>:f    r12.3<0;1,0>:f   {F@3}
(W)     add (1|M0)               r2.2<1>:f     r13.5<0;1,0>:f    r8.5<0;1,0>:f   
(W)     mov (1|M0)               r39.0<1>:ud   0x2E0:uw                             
(W)     add (1|M0)               r2.3<1>:f     r13.6<0;1,0>:f    r10.4<0;1,0>:f   {F@3}
(W)     add (1|M0)               r6.4<1>:f     r2.4<0;1,0>:f     r12.4<0;1,0>:f   {F@3}
(W)     add (1|M0)               r6.2<1>:f     r2.2<0;1,0>:f     r8.6<0;1,0>:f    {F@3}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r46      r39     null:0  0x0            0x0210C500           {$11} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r2.0<1>:f     r5.4<0;1,0>:ud                   {Compacted}
(W)     add (1|M0)               r6.3<1>:f     r2.3<0;1,0>:f     r10.5<0;1,0>:f   {F@4}
(W)     add (1|M0)               r3.2<1>:f     r6.4<0;1,0>:f     r12.5<0;1,0>:f   {F@4}
(W)     add (1|M0)               r3.0<1>:f     r6.2<0;1,0>:f     r8.7<0;1,0>:f    {F@4}
        mov (8|M0)               r14.0<1>:ud   r13.0<1;1,0>:uw                 
(W)     add (1|M0)               r3.1<1>:f     r6.3<0;1,0>:f     r10.6<0;1,0>:f   {F@3}
(W)     add (1|M0)               r2.4<1>:f     r3.2<0;1,0>:f     r12.6<0;1,0>:f   {F@3}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     add (1|M0)               r2.2<1>:f     r3.0<0;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@3}
(W)     and (1|M0)    (eq)f0.0   r3.0<1>:d     r2.0<0;1,0>:d     2139095040:d               {F@1}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r16      r14     null:0  0x0            0x02403500           {$12} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     mov (1|M0)               r33.0<1>:ud   0x2A0:uw                             
        or (8|M0)                r14.0<1>:d    r13.0<1;1,0>:uw   192:w               {$12.src}
(W)     add (1|M0)               r2.3<1>:f     r3.1<0;1,0>:f     r10.7<0;1,0>:f  
(W)     add (1|M0)               r6.4<1>:f     r2.4<0;1,0>:f     r12.7<0;1,0>:f  
(W)     mov (1|M0)               r3.1<1>:ud    0x4F800000:ud                              {F@2}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r29      r14     null:0  0x0            0x02403500           {$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,$13.src}
(W)     send.slm (1|M0)          r14      r33     null:0  0x0            0x0210C500           {$14} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r24.0<1>:ud   0x220:uw                             
        or (8|M0)                r7.0<1>:d     r13.0<1;1,0>:uw   64:w              
(W)     add (1|M0)               r6.2<1>:f     r2.2<0;1,0>:f     r11.1<0;1,0>:f  
        sync.nop                             null                             {Compacted,$11.dst}
(W)     add (1|M0)               r2.2<1>:f     r6.4<0;1,0>:f     r46.0<0;1,0>:f   {F@2}
(W&f0.0) sel (1|M0)              r6.4<1>:f     r3.1<0;1,0>:f     1.0:f               {I@3}
(W)     and (1|M0)    (eq)f0.0   r6.5<1>:d     r2.0<0;1,0>:d     2139095040:d               {F@1}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r20      r7      null:0  0x0            0x02403500           {$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.slm (1|M0)          r7       r24     null:0  0x0            0x0210C500           {$0} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r13.4<1>:f    r6.1<0;1,0>:f     r3.5<0;1,0>:f   
(W)     mov (1|M0)               r6.12<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     add (1|M0)               r2.1<1>:f     r13.4<0;1,0>:f    r3.6<0;1,0>:f    {F@1}
(W)     and (1|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     8388607:d              
        or (8|M0)                r9.0<1>:d     r13.0<1;1,0>:uw   16:w              
(W)     add (1|M0)               r6.3<1>:f     r2.3<0;1,0>:f     r14.0<0;1,0>:f   {Compacted,$14.dst}
(W)     add (1|M0)               r6.1<1>:f     r2.1<0;1,0>:f     r3.7<0;1,0>:f    {F@2}
(W)     and (1|M0)    (eq)f1.1   r2.3<1>:d     r2.0<0;1,0>:d     2139095040:d               {F@2}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r35      r9      null:0  0x0            0x02403500           {$1} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     and (1|M0)    (eq)f1.0   r2.5<1>:d     r2.0<0;1,0>:d     2139095040:d              
        add (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    0.0:f               {Compacted,$12.dst}
(W)     mov (1|M0)               r12.0<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (1|M0)               r9.0<1>:f     r6.1<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@2}
        or (8|M0)                r24.0<1>:d    r13.0<1;1,0>:uw   80:w              
        add (8|M0)               acc1.0<1>:f   r20.0<1;1,0>:f    0.0:f               {Compacted,$15.dst}
(W&f1.1) sel (1|M0)              r12.1<1>:f    r3.1<0;1,0>:f     1.0:f              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r2.1<1>:f     r9.0<0;1,0>:f     r7.1<0;1,0>:f    {F@4}
(W)     mov (1|M0)               f1.1<1>:uw    r12.0<0;1,0>:uw                  {A@2}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r41      r24     null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        or (8|M0)                r45.0<1>:d    r13.0<1;1,0>:uw   144:w              
        add (8|M0)               acc2.0<1>:f   r25.0<1;1,0>:f    0.0:f               {Compacted,$9.dst}
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r2.3<0;1,0>:ud    0x64000000:ud             
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r2.5<0;1,0>:ud    0x64000000:ud             
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r6.1<1>:f     r2.1<0;1,0>:f     r7.2<0;1,0>:f    {F@4}
(W)     add (1|M0)               r2.1<1>:f     r6.3<0;1,0>:f     r14.1<0;1,0>:f  
        sync.nop                             null                             {Compacted,I@3}
        send.slm (8|M0)          r47      r45     null:0  0x0            0x02403500           {$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        or (8|M0)                r24.0<1>:d    r13.0<1;1,0>:uw   208:w               {$2.src}
        add (8|M0)               acc3.0<1>:f   r29.0<1;1,0>:f    0.0:f               {Compacted,$13.dst}
(W&f1.0) sel (1|M0)              r2.4<1>:f     r3.1<0;1,0>:f     1.0:f              
(W&~f1.1) cmp (1|M0)  (eq)f1.1   null<1>:d     r3.0<0;1,0>:d     0:w              
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r3.2<1>:f     r6.1<0;1,0>:f     r7.3<0;1,0>:f    {F@7}
(W)     and (1|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     8388607:d               {F@5}
(W)     add (1|M0)               r6.1<1>:f     r2.1<0;1,0>:f     r14.2<0;1,0>:f  
        send.slm (8|M0)          r16      r24     null:0  0x0            0x02403500           {A@3,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        or (8|M0)                r8.0<1>:d     r13.0<1;1,0>:uw   32:w              
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted}
(W&~f0.1) sel (1|M0)             r6.3<1>:f     r2.4<0;1,0>:f     0x2F800000:f              
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$1.dst}
(W)     add (1|M0)               r3.4<1>:f     r6.1<0;1,0>:f     r14.3<0;1,0>:f   {F@6}
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r3.0<0;1,0>:ud    0x64000000:ud              {F@5}
(W&~f0.0) sel (1|M0)             r6.1<1>:f     r12.1<0;1,0>:f    0x2F800000:f              
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r6.5<0;1,0>:ud    0x64000000:ud              {F@1}
        sync.nop                             null                             {Compacted,I@3}
        send.slm (8|M0)          r20      r8      null:0  0x0            0x02403500           {$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        or (8|M0)                r9.0<1>:d     r13.0<1;1,0>:uw   96:w              
(W)     add (1|M0)               r3.3<1>:f     r6.2<0;1,0>:f     r11.2<0;1,0>:f  
(W)     mov (1|M0)               r12.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W&~f1.0) cmp (1|M0)  (eq)f1.0   null<1>:d     r2.5<0;1,0>:d     0:w              
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r6.2<1>:f     r2.2<0;1,0>:f     r46.1<0;1,0>:f  
(W)     mov (1|M0)               f1.1<1>:uw    r6.12<0;1,0>:uw                 
        sync.nop                             null                             {Compacted,I@4}
        send.slm (8|M0)          r24      r9      null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        or (8|M0)                r8.0<1>:d     r13.0<1;1,0>:uw   160:w               {$6.src}
(W)     add (1|M0)               r2.6<1>:f     r3.2<0;1,0>:f     r7.4<0;1,0>:f   
(W&~f0.1) sel (1|M0)             r3.7<1>:f     r6.4<0;1,0>:f     0x2F800000:f              
(W)     add (1|M0)               r2.7<1>:f     r3.3<0;1,0>:f     r11.3<0;1,0>:f   {F@7}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r42.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r3.5<1>:f     r6.2<0;1,0>:f     r46.2<0;1,0>:f   {F@7}
        or (8|M0)                r9.0<1>:d     r13.0<1;1,0>:uw   224:w               {$7.src}
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     8388607:d               {F@7}
(W)     mov (1|M0)               r6.4<1>:uw    f0.0<0;1,0>:uw                   {Compacted,F@1}
        sync.nop                             null                             {Compacted,I@4}
        send.slm (8|M0)          r28      r8      null:0  0x0            0x02403500           {$8} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     mul (1|M0)               r3.6<1>:f     r2.0<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r3.2<1>:f     r2.6<0;1,0>:f     r7.5<0;1,0>:f   
(W)     add (1|M0)               r3.3<1>:f     r2.7<0;1,0>:f     r11.4<0;1,0>:f  
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,$5.dst}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r43.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r38.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r35      r9      null:0  0x0            0x02403500           {A@1,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     and (1|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     8388607:d              
(W&f1.1) sel (1|M0)              r9.0<1>:f     r3.1<0;1,0>:f     1.0:f               {$9.src}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted,F@1}
(W)     mov (1|M0)               f1.0<1>:uw    r6.4<0;1,0>:uw                   {I@3}
        or (8|M0)                r32.0<1>:d    r13.0<1;1,0>:uw   48:w              
(W)     add (1|M0)               r2.4<1>:f     r3.4<0;1,0>:f     r14.4<0;1,0>:f  
(W)     add (1|M0)               r2.5<1>:f     r3.5<0;1,0>:f     r46.3<0;1,0>:f  
(W&~f0.1) cmp (1|M0)  (eq)f0.1   null<1>:d     r2.3<0;1,0>:d     0:w              
// 1 / width, for the mean square.
(W)     math.inv (1|M0)          r2.6<1>:f     r3.6<0;1,0>:f                    {$10}
(W)     add (1|M0)               r2.1<1>:f     r3.2<0;1,0>:f     r7.6<0;1,0>:f   
(W)     mul (1|M0)               r2.7<1>:f     r2.0<0;1,0>:f     r3.7<0;1,0>:f    {$10.dst}
(W)     add (1|M0)               r2.2<1>:f     r3.3<0;1,0>:f     r11.5<0;1,0>:f  
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,$6.dst}
        send.slm (8|M0)          r41      r32     null:0  0x0            0x02403500           {A@2,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        or (8|M0)                r39.0<1>:d    r13.0<1;1,0>:uw   112:w              
(W&~f0.0) cmp (1|M0)  (eq)f0.0   null<1>:d     r6.5<0;1,0>:d     0:w              
(W)     add (1|M0)               r6.4<1>:f     r2.4<0;1,0>:f     r14.5<0;1,0>:f  
(W)     add (1|M0)               r3.0<1>:f     r2.5<0;1,0>:f     r46.4<0;1,0>:f  
(W)     mul (1|M0)               r3.2<1>:f     r2.0<0;1,0>:f     r6.1<0;1,0>:f   
(W)     add (1|M0)               r9.1<1>:f     r2.1<0;1,0>:f     r7.7<0;1,0>:f   
(W)     math.inv (1|M0)          r3.1<1>:f     r2.7<0;1,0>:f                    {$12}
(W&~f1.0) sel (1|M0)             r3.3<1>:f     r9.0<0;1,0>:f     0x2F800000:f              
(W)     add (1|M0)               r9.2<1>:f     r2.2<0;1,0>:f     r11.6<0;1,0>:f  
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r50.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    r12.0<0;1,0>:uw                  {F@6}
        send.slm (8|M0)          r47      r39     null:0  0x0            0x02403500           {A@3,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        or (8|M0)                r32.0<1>:d    r13.0<1;1,0>:uw   176:w               {$11.src}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(W)     add (1|M0)               r3.6<1>:f     r6.4<0;1,0>:f     r14.6<0;1,0>:f  
(W)     add (1|M0)               r13.4<1>:f    r3.0<0;1,0>:f     r46.5<0;1,0>:f   {$12.dst}
(W)     math.inv (1|M0)          r13.5<1>:f    r3.2<0;1,0>:f                    {$14}
(W)     mul (1|M0)               r3.4<1>:f     r2.6<0;1,0>:f     r9.1<0;1,0>:f   
(W&f1.1) cmp (1|M0)   (eq)f1.1   null<1>:f     r9.1<0;1,0>:f     r2.0<0;1,0>:f   
(W)     mul (1|M0)               r13.6<1>:f    r2.0<0;1,0>:f     r3.3<0;1,0>:f   
(W)     add (1|M0)               r3.5<1>:f     r9.2<0;1,0>:f     r11.7<0;1,0>:f  
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted,$8.dst}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r16      r32     null:0  0x0            0x02403500           {A@2,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        or (8|M0)                r11.0<1>:d    r13.0<1;1,0>:uw   240:w               {$14.dst}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(W)     add (1|M0)               r2.3<1>:f     r3.6<0;1,0>:f     r14.7<0;1,0>:f  
(W)     add (1|M0)               r2.4<1>:f     r13.4<0;1,0>:f    r46.6<0;1,0>:f  
(W)     mul (1|M0)               r2.1<1>:f     r3.4<0;1,0>:f     r6.3<0;1,0>:f   
(W)     math.inv (1|M0)          r2.5<1>:f     r13.6<0;1,0>:f                   {$0}
(W)     mul (1|M0)               r2.2<1>:f     r3.1<0;1,0>:f     r3.5<0;1,0>:f   
(W&f1.0) cmp (1|M0)   (eq)f1.0   null<1>:f     r3.5<0;1,0>:f     r2.0<0;1,0>:f    {$0.dst}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$9.dst}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r20      r11     null:0  0x0            0x02403500           {A@1,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     mul (1|M0)               r6.4<1>:f     r13.5<0;1,0>:f    r2.3<0;1,0>:f   
(W&f0.1) cmp (1|M0)   (eq)f0.1   null<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f   
(W)     add (1|M0)               r6.5<1>:f     r2.4<0;1,0>:f     r46.7<0;1,0>:f  
(W&~f1.1) sel (1|M0)             r6.2<1>:f     r2.1<0;1,0>:f     1.0:f              
(W)     mul (1|M0)               r6.3<1>:f     r2.2<0;1,0>:f     r3.7<0;1,0>:f   
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r27.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r41.0<1;1,0>:f   {Compacted,$11.dst}
(W)     mul (1|M0)               r7.2<1>:f     r6.4<0;1,0>:f     r6.1<0;1,0>:f    {F@7}
(W)     mul (1|M0)               r7.3<1>:f     r2.5<0;1,0>:f     r6.5<0;1,0>:f    {F@7}
(W&f0.0) cmp (1|M0)   (eq)f0.0   null<1>:f     r6.5<0;1,0>:f     r2.0<0;1,0>:f    {I@1}
(W)     add (1|M0)               r7.0<1>:f     r6.2<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@7}
(W&~f1.0) sel (1|M0)             r7.1<1>:f     r6.3<0;1,0>:f     1.0:f               {F@7}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted,$13.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r42.0<1;1,0>:f   {Compacted}
(W&~f0.1) sel (1|M0)             r3.1<1>:f     r7.2<0;1,0>:f     1.0:f               {F@7}
(W)     mul (1|M0)               r9.1<1>:f     r7.3<0;1,0>:f     r3.3<0;1,0>:f    {F@7}
// r_s = rsqrt(squares / width + epsilon) per stream; the total accumulates partial * r_s stream by stream.
(W)     math.rsqt (1|M0)         r9.0<1>:f     r7.0<0;1,0>:f                    {@7,$2}
(W)     add (1|M0)               r3.0<1>:f     r7.1<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@7}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r38.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r48.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r43.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r9.2<1>:ud    0x0:ud                             
(W)     add (1|M0)               r2.0<1>:f     r3.1<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@7}
        sync.nop                             null                             {Compacted,$2.dst}
(W&~f0.0) sel (1|M0)             r2.1<1>:f     r9.1<0;1,0>:f     1.0:f               {F@7}
(W)     math.rsqt (1|M0)         r9.3<1>:f     r3.0<0;1,0>:f                    {@7,$3}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,$1.dst}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted}
(W)     add (1|M0)               r6.1<1>:f     r2.1<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@5}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r50.0<1;1,0>:f   {Compacted}
(W)     math.rsqt (1|M0)         r8.0<1>:f     r2.0<0;1,0>:f                    {$5}
        sync.nop                             null                             {Compacted,$3.dst}
        mad (8|M0)               acc0.0<1>:f   r9.2<0;0>:f       acc0.0<1;0>:f     r9.0<0>:f        {Compacted,I@1}
(W)     math.rsqt (1|M0)         r8.1<1>:f     r6.1<0;1,0>:f                    {@5,$6}
        add (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r9.3<0>:f       
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r118.0<1;1,0>:ud  r5.6<0;1,0>:ud  
        add (8|M0)               acc1.0<1>:f   acc3.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r8.0<0>:f        {$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r8.1<0>:f       
        mul (8|M0)               r119.0<1>:f   acc0.0<1;1,0>:f   r5.7<0;1,0>:f    {Compacted}
// v = total * scale; rows at or past rank skip the SiLU.
(~f1.0) goto (8|M0)                          L17112                  L17112                
L16656:
        mul (8|M0)               acc0.0<1>:f   r119.0<1;1,0>:f   -1.442695e+00:f               {F@1}
(W)     mov (1|M0)               r8.0<1>:f     0xBF317200:f                              
        rndz (8|M0)              r3.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r12.0<1>:f    0xB5BFBE8E:f                              
        mad (8|M0)               acc0.0<1>:f   -r119.0<1;0>:f    r3.0<1;0>:f       r8.0<0>:f        {Compacted,F@2}
// SiLU: v / (1 + exp(-v)), exp and the division to full precision.
        math.exp (8|M0)          r10.0<1>:f    r3.0<1;1,0>:f                    {$7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r12.0<0>:f       {Compacted,F@2}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r119.0<1;1,0>:f   105.0:f              
        mul (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r119.0<1;1,0>:f   -105.0:f               {A@1}
        math.exp (8|M0)          r11.0<1>:f    r7.0<1;1,0>:f                    {@2,$8}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$7.dst}
(W)     mov (1|M0)               r6.1<1>:f     0x4F800000:f                               {Compacted}
        add (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.1)  mov (8|M0)               r10.0<1>:f    1.0:f                              
(W)     mov (1|M0)               r7.0<1>:uw    0x1:uw                             
(~f1.0) sel (8|M0)               r2.0<1>:f     r10.0<1;1,0>:f    inf:f               {F@1}
        and (8|M0)    (eq)f0.1   r8.0<1>:d     r2.0<1;1,0>:d     2139095040:d               {F@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r2.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r8.0<1;1,0>:d     0:w               {I@2}
(f0.1)  sel (8|M0)               r9.0<1>:f     r6.1<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r8.0<1;1,0>:ud    0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r11.0<1>:uw   r7.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r10.0<1>:uw   r7.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r9.0<1>:f     0x2F800000:f                              
        or (8|M0)     (ne)f1.1   null<1>:uw    r10.0<1;1,0>:uw   r11.0<1;1,0>:uw  {I@1}
        mul (8|M0)               r3.0<1>:f     r2.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$9}
(W)     not (1|M0)               f0.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r119.0<1;1,0>:f  {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r119.0<1;1,0>:f   r2.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r119.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L17112:
        join (8|M0)                          L17216                                
L17128:
        shl (8|M0)               r2.0<1>:d     r118.0<1;1,0>:d   2:w               {Compacted,F@2}
        shr (8|M0)               r10.0<1>:ud   r118.0<1;1,0>:ud  30:w              
        addc (8|M0)              r3.0<1>:ud    r2.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r8.1<2>:ud    r12.0<1;0>:ud     r10.0<1;0>:ud     r5.1<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
// Store y[row].
        send.ugm (8|M0)          null     r8      r119:1  0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
L17216:
        join (8|M0)                          L17232                                
L17232:
        and (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     -4:w              
        cmp (8|M0)    (eq)f1.1   null<1>:w     r2.0<1;1,0>:w     32:w               {I@1}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:d     r86.4<0;1,0>:d    0:w              
// Group 0, work-items 32..35: stream id - 32 adds its 16 squares in subgroup order.
(~f1.1) goto (8|M0)                          L18024                  L18024                
L17296:
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     6:w              
(W)     mov (1|M0)               r2.4<1>:f     r5.4<0;1,0>:ud                  
        sync.nop                             null                             {Compacted,$4.src}
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:uw    -1536:w               {I@1}
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:uw    -1520:w              
        sync.nop                             null                             {Compacted,$10.src}
        send.slm (8|M0)          r7       r3      null:0  0x0            0x02403500           {A@2,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r13      r12     null:0  0x0            0x02403500           {A@1,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r17.0<1>:d    r2.0<1;1,0>:uw    -1504:w              
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:uw    -1488:w               {$11.src}
        send.slm (8|M0)          r18      r17     null:0  0x0            0x02403500           {A@2,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
(W)     and (1|M0)    (eq)f1.1   r6.1<1>:d     r2.4<0;1,0>:d     2139095040:d               {F@1}
(W)     and (1|M0)               r6.3<1>:d     r2.4<0;1,0>:d     8388607:d              
        add (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     0.0:f               {Compacted,$11.dst}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r6.3<0;1,0>:d     0:w               {I@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
(W)     mov (1|M0)               r6.2<1>:f     0x4F800000:f                               {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r6.1<0;1,0>:ud    0x64000000:ud             
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r7       r3      null:0  0x0            0x02403500           {A@1,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,$12.dst}
(W&f1.1) sel (1|M0)              r12.0<1>:f    r6.2<0;1,0>:f     1.0:f              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
(W&~f1.0) cmp (8|M0)  (eq)f1.0   null<1>:d     r6.1<0;1,0>:d     0:w              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
(W&~f0.1) sel (1|M0)             r2.0<1>:f     r12.0<0;1,0>:f    0x2F800000:f               {F@3}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
(W)     mul (1|M0)               r2.1<1>:f     r2.4<0;1,0>:f     r2.0<0;1,0>:f    {F@2}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted,$13.dst}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r13.0<1>:w    r1.0<1;1,0>:w     2:w              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
(W)     math.inv (1|M0)          r3.0<1>:f     r2.1<0;1,0>:f                    {@4,$15}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r15.0<1>:d    r13.0<1;1,0>:uw                  {I@1}
        add (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$14.dst}
        addc (8|M0)              r12.0<1>:ud   r5.2<0;1,0>:ud    r15.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        add (8|M0)               acc2.0<1>:f   r11.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted}
        add (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud  r5.3<0;1,0>:ud  
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        addc (8|M0)              r17.0<1>:ud   r12.0<1;1,0>:ud   0xFFFFFF80:ud              {AccWrEn,I@2}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r21.0<1>:f    -qnan(0x3FFFFF):f                              
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc2.0<1;1,0>:f   r2.4<0;1,0>:f   
        mul (8|M0)               acc2.0<1>:f   r3.0<0;1,0>:f     acc2.0<1;1,0>:f  {$15.dst}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mul (8|M0)               r16.0<1>:f    acc2.0<1;1,0>:f   r2.0<0;1,0>:f    {Compacted}
(f1.0)  mov (8|M0)               r16.0<1>:f    1.0:f                              
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r18.0<1;0>:ud     r21.0<0>:ud      {A@3}
        add (8|M0)               r16.0<1>:f    r16.0<1;1,0>:f    r6.0<0;1,0>:f    {Compacted,F@1}
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        sync.nop                             null                             {Compacted,F@1}
// r_s = rsqrt(squares / width + epsilon).
        math.rsqt (8|M0)         r8.0<1>:f     r16.0<1;1,0>:f                   {$0}
        mov (8|M0)               r10.0<2>:d    r17.0<1;1,0>:d                  
// Store norms[s].
        send.ugm (8|M0)          null     r10     r8:1    0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
L18024:
        join (8|M0)                          L18040                                
L18040:
(W)     mov (8|M0)               r127.0<1>:f   r85.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L18064:
(W)     mov (16|M0)              null<1>:ud    0x7401F97B:ud                             
(W)     mov (16|M0)              null<1>:ud    0x1E3559EA:ud                             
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
