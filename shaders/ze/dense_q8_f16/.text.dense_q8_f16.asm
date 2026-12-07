// dense_q8_f16(words, low, q8, scales, y, m, k, n, rank, scale): a batch's Q8_0 projection on the matrix engine,
// each activation as an FP16 value (words) plus its FP16 rounding error (low), then y[token * n + row] = v * scale,
// through SiLU for rows below rank. Workgroup of eight subgroups of 8: eight tokens x 16 rows (two row tiles,
// lane = row); subgroup s takes the 32-value sub-blocks s, s + 8, ... and the eight partials are added in SLM in
// subgroup order. Grid x = row group of 16, y = token tile of 8. Baseline ../dense_q8_f16.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// Prologue block read: local ids, the arguments and work-group sizes.
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
// Prologue block read: local ids, the arguments and work-group sizes.
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Prologue block read: local ids, the arguments and work-group sizes.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r83.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r84.0<1>:d    r83.6<0;1,0>:d    3:w               {Compacted,A@1}
(W)     mov (8|M0)               r85.0<1>:w    0x76543210:v                              
        sync.nop                             null                             {Compacted,$2.dst}
(W)     add (1|M0)               r84.4<1>:d    r5.2<0;1,0>:d     -r84.0<0;1,0>:d  {I@2}
        mov (8|M0)               r121.0<1>:d   r85.0<1;1,0>:uw                  {I@2}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     sel (1|M0)    (lt)f0.0   r2.0<1>:ud    r84.4<0;1,0>:ud   0x8:uw              {I@2}
        add (8|M0)               r6.0<1>:d     r84.0<0;1,0>:d    r121.0<1;1,0>:d  {Compacted,I@2}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     add3 (1|M0)              r3.0<1>:d     r84.0<0;0>:d      r2.0<0;0>:d       -1:w               {I@2}
(W)     shr (1|M0)               r3.1<1>:ud    r5.3<0;1,0>:ud    1:w              
        sel (8|M0)    (lt)f0.0   r7.0<1>:ud    r6.0<1;1,0>:ud    r3.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r84.2<1>:d    r83.8<0;1,0>:ub                 
        mul (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    r3.2<0;1,0>:uw   {I@2}
        mach (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    r3.1<0;1,0>:ud   {AccWrEn,Compacted}
(W)     shl (1|M0)               r5.7<1>:d     r84.2<0;1,0>:d    4:w               {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r84.3<1>:ud   r5.3<0;1,0>:ud    5:w              
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r84.3<0;1,0>:ud   r84.2<0;1,0>:ud  {I@2}
        add (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud  r9.0<1;1,0>:ud  
        shl (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@3}
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@3}
        addc (8|M0)              r101.0<1>:ud  r11.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        or (8|M0)                r2.0<1>:d     r2.0<1;1,0>:d     r10.0<1;1,0>:d   {Compacted,I@2}
(W)     shl (1|M0)               r84.1<1>:d    r83.1<0;1,0>:d    4:w               {Compacted}
        add3 (8|M0)              r103.0<1>:ud  acc0.0<1;0>:ud    r2.0<1;0>:ud      r4.1<0>:ud       {I@2}
        addc (8|M0)              r102.0<1>:ud  r11.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r104.0<1>:ud  acc0.0<1;0>:ud    r2.0<1;0>:ud      r4.3<0>:ud      
// A subgroup whose first sub-block is past k / 32 skips the loop; its partial sums stay zero.
(f1.1)  goto (8|M0)                          L872                  L872                
L664:
        mov (8|M0)               r27.0<1>:ud   0x0:ud                             
        mov (8|M0)               r28.0<1>:ud   0x0:ud                             
        mov (8|M0)               r29.0<1>:ud   0x0:ud                             
        mov (8|M0)               r30.0<1>:ud   0x0:ud                             
        mov (8|M0)               r31.0<1>:ud   0x0:ud                             
        mov (8|M0)               r32.0<1>:ud   0x0:ud                             
        mov (8|M0)               r33.0<1>:ud   0x0:ud                             
        mov (8|M0)               r34.0<1>:ud   0x0:ud                             
        mov (8|M0)               r19.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r22.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r23.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L872                  L6080                
L872:
        join (8|M0)                          L6080                                
// Lane i: addresses of token i's activations and errors at sub-block j (tokens past m repeat the last); + PARTS * 64 bytes a step.
L888:
(W)     add (1|M0)               r2.0<1>:d     r5.4<0;1,0>:d     -1:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r84.1<0;1,0>:d    r121.0<1;1,0>:d  {Compacted}
(W)     shr (1|M0)               r5.7<1>:ud    r5.3<0;1,0>:ud    2:w              
        sel (8|M0)    (lt)f0.0   r6.0<1>:ud    r3.0<1;1,0>:ud    r2.0<0;1,0>:ud   {Compacted,I@2}
        add3 (8|M0)              r7.0<1>:d     r84.1<0;0>:d      r121.0<1;0>:d     8:w              
        mul (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    r5.14<0;1,0>:uw  {I@2}
        mach (8|M0)              r10.0<1>:ud   r6.0<1;1,0>:ud    r5.7<0;1,0>:ud   {AccWrEn,Compacted}
        sel (8|M0)    (lt)f0.0   r8.0<1>:ud    r7.0<1;1,0>:ud    r2.0<0;1,0>:ud   {Compacted,I@3}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    r84.6<0;1,0>:uw 
        mach (8|M0)              r13.0<1>:ud   r6.0<1;1,0>:ud    r84.3<0;1,0>:ud  {AccWrEn,Compacted}
        shl (8|M0)               r11.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@5}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    r5.14<0;1,0>:uw  {I@6}
        mach (8|M0)              r15.0<1>:ud   r8.0<1;1,0>:ud    r5.7<0;1,0>:ud   {AccWrEn,Compacted}
        shr (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud    30:w               {I@7}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    r84.6<0;1,0>:uw 
        or (8|M0)                r112.0<1>:d   r11.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@3}
        mach (8|M0)              r11.0<1>:ud   r8.0<1;1,0>:ud    r84.3<0;1,0>:ud  {AccWrEn,Compacted}
        shl (8|M0)               r7.0<1>:d     r13.0<1;1,0>:d    1:w               {Compacted}
        shr (8|M0)               r2.0<1>:ud    r12.0<1;1,0>:ud   31:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r113.0<1>:d   r9.0<1;1,0>:d     2:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r14.0<1;1,0>:ud   30:w               {I@7}
        shl (8|M0)               r6.0<1>:d     r11.0<1;1,0>:d    1:w               {Compacted,I@6}
        or (8|M0)                r110.0<1>:d   r7.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@5}
        shl (8|M0)               r9.0<1>:d     r15.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r2.0<1>:ud    r10.0<1;1,0>:ud   31:w               {I@6}
(W)     mov (1|M0)               r84.5<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r84.7<1>:d    r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r84.6<1>:f    r4.6<0;1,0>:f                   
(W)     mov (1|M0)               r85.5<1>:d    r4.7<0;1,0>:d                   
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r85.4<1>:d    r84.2<0;1,0>:d                  
        shl (8|M0)               r111.0<1>:d   r12.0<1;1,0>:d    1:w               {Compacted}
        shl (8|M0)               r109.0<1>:d   r14.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r107.0<1>:d   r10.0<1;1,0>:d    1:w               {Compacted}
        or (8|M0)                r108.0<1>:d   r9.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@7}
        or (8|M0)                r106.0<1>:d   r6.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@7}
// Loop over this subgroup's sub-blocks j: 8 tokens' activations and errors, then each row tile's 32 weights.
L1448:
(W)     mov (1|M0)               r2.1<2>:d     r103.0<0;1,0>:d                 
(W)     mov (1|M0)               r2.0<2>:f     r101.0<0;1,0>:f                  {Compacted,I@2}
(W)     mov (1|M0)               r8.1<2>:d     r104.0<0;1,0>:d                 
(W)     mov (2|M0)               r3.0<1>:f     r2.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (1|M0)               r8.0<2>:f     r102.0<0;1,0>:f                  {Compacted}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r6       r3      null:0  0x0            0x0220D580           {A@2,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r12.1<2>:f    r103.1<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r12.0<2>:d    r101.1<0;1,0>:d                 
(W)     mov (2|M0)               r9.0<1>:f     r8.0<1;1,0>:f                    {Compacted,A@2}
(W)     mov (2|M0)               r13.0<1>:f    r12.0<1;1,0>:f                   {Compacted,A@1}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r10      r9      null:0  0x0            0x0220D580           {A@2,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r14      r13     null:0  0x0            0x0220D580           {A@1,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r16.1<2>:f    r104.1<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r16.0<2>:d    r102.1<0;1,0>:d                 
(W)     mov (1|M0)               r3.1<2>:d     r103.2<0;1,0>:d                  {$3.src}
(W)     mov (2|M0)               r2.0<1>:f     r16.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (1|M0)               r3.0<2>:d     r101.2<0;1,0>:d                 
        sync.nop                             null                             {Compacted,F@1}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r17      r2      null:0  0x0            0x0220D580           {$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r8.0<1>:f     r3.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (1|M0)               r2.1<2>:d     r104.2<0;1,0>:d                  {$6.src}
        sync.nop                             null                             {Compacted,F@1}
        sync.nop                             null                             {Compacted,$5.src}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r12      r8      null:0  0x0            0x0220D580           {$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r2.0<2>:d     r102.2<0;1,0>:d                 
(W)     mov (1|M0)               r8.1<2>:d     r104.3<0;1,0>:d                  {$7.src}
(W)     mov (1|M0)               r8.0<2>:d     r102.3<0;1,0>:d                 
(W)     shl (1|M0)               r5.7<1>:d     r85.4<0;1,0>:d    3:w              
(W)     add (1|M0)               r5.2<1>:d     r85.4<0;1,0>:d    8:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.2<0;1,0>:ud    r84.3<0;1,0>:ud  {I@1}
        mov (8|M0)               r27.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$3.dst}
(W)     mov (1|M0)               r7.1<2>:d     r103.3<0;1,0>:d                  {F@1}
(W)     mov (1|M0)               r7.0<2>:d     r101.3<0;1,0>:d                 
        mov (8|M0)               r19.0<1>:f    r6.0<1;1,0>:f                    {Compacted}
(W)     mov (2|M0)               r3.0<1>:f     r7.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (2|M0)               r6.0<1>:f     r2.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r35.0<1>:f    r10.0<1;1,0>:f                   {Compacted,$4.dst}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r9       r3      null:0  0x0            0x0220D580           {A@1,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r20.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$5.dst}
        mov (8|M0)               r28.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r14      r6      null:0  0x0            0x0220D580           {A@1,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r2.0<1>:f     r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r36.0<1>:f    r17.0<1;1,0>:f                   {Compacted,$6.dst}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r16      r2      null:0  0x0            0x0220D580           {A@1,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r6.1<2>:d     r103.4<0;1,0>:d                  {$9.src}
(W)     mov (1|M0)               r6.0<2>:d     r101.4<0;1,0>:d                 
        mov (8|M0)               r43.0<1>:f    r11.0<1;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r7.0<1>:f     r6.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (1|M0)               r2.1<2>:d     r103.5<0;1,0>:d                  {$10.src}
(W)     mov (1|M0)               r2.0<2>:d     r101.5<0;1,0>:d                 
        mov (8|M0)               r21.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$7.dst}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r11      r7      null:0  0x0            0x0220D580           {A@1,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r3.1<2>:d     r104.4<0;1,0>:d                  {$8.src}
(W)     mov (1|M0)               r3.0<2>:d     r102.4<0;1,0>:d                 
(W)     mov (2|M0)               r6.0<1>:f     r2.0<1;1,0>:f                    {Compacted,A@3}
(W)     mov (2|M0)               r8.0<1>:f     r3.0<1;1,0>:f                    {Compacted,A@1}
        mov (8|M0)               r29.0<1>:f    r13.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r7.1<2>:d     r104.5<0;1,0>:d                  {$11.src}
(W)     mov (1|M0)               r7.0<2>:d     r102.5<0;1,0>:d                 
        mov (8|M0)               r44.0<1>:f    r18.0<1;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r3.0<1>:f     r7.0<1;1,0>:f                    {Compacted,A@1}
        mov (8|M0)               r22.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$8.dst}
        mov (8|M0)               r30.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r9       r6      null:0  0x0            0x0220D580           {A@1,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r37.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$9.dst}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r13      r8      null:0  0x0            0x0220D580           {A@1,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r45.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r38.0<1>:f    r16.0<1;1,0>:f                   {Compacted,$10.dst}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r15      r3      null:0  0x0            0x0220D580           {A@1,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r8.1<2>:d     r103.6<0;1,0>:d                  {$13.src}
(W)     mov (1|M0)               r8.0<2>:d     r101.6<0;1,0>:d                 
(W)     mov (1|M0)               r3.1<2>:d     r103.7<0;1,0>:d                  {$14.src}
(W)     mov (2|M0)               r2.0<1>:f     r8.0<1;1,0>:f                    {Compacted,A@2}
(W)     mov (1|M0)               r3.0<2>:d     r101.7<0;1,0>:d                 
(W)     mov (1|M0)               r6.1<2>:d     r104.6<0;1,0>:d                  {$12.src}
        mov (8|M0)               r23.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$11.dst}
        mov (8|M0)               r31.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r11      r2      null:0  0x0            0x0220D580           {A@1,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r6.0<2>:d     r102.6<0;1,0>:d                 
(W)     mov (2|M0)               r8.0<1>:f     r3.0<1;1,0>:f                    {Compacted,A@3}
(W)     mov (2|M0)               r7.0<1>:f     r6.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (1|M0)               r2.1<2>:d     r104.7<0;1,0>:d                  {$15.src}
(W)     mov (1|M0)               r2.0<2>:d     r102.7<0;1,0>:d                 
(W)     shr (1|M0)               r3.0<1>:ud    r5.7<0;1,0>:ud    30:w               {F@2}
(W)     mov (2|M0)               r6.0<1>:f     r2.0<1;1,0>:f                    {Compacted,A@2}
(W)     shl (1|M0)               r2.0<1>:d     r85.4<0;1,0>:d    1:w               {Compacted,F@1}
        mov (8|M0)               r46.0<1>:f    r17.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r24.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$12.dst}
        mov (8|M0)               r32.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x0220D580           {A@1,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r39.0<1>:f    r13.0<1;1,0>:f                   {Compacted,$13.dst}
        mov (8|M0)               r47.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r13      r7      null:0  0x0            0x0220D580           {A@1,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r40.0<1>:f    r15.0<1;1,0>:f                   {Compacted,$14.dst}
        mov (8|M0)               r48.0<1>:f    r16.0<1;1,0>:f                   {Compacted}
// Block read of one token's 16 activation or error dwords (address broadcast from its lane): lane l gets words l and 8 + l.
(W)     send.ugm (1|M0)          r15      r6      null:0  0x0            0x0220D580           {A@1,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     shl (1|M0)               r7.0<1>:d     r5.7<0;1,0>:d     2:w               {Compacted,$1.src}
        mov (8|M0)               r25.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$15.dst}
(W)     addc (1|M0)              r11.0<1>:ud   r7.0<0;1,0>:ud    r84.5<0;1,0>:ud  {AccWrEn,A@1}
        mov (8|M0)               r33.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$0.src}
(W)     addc (1|M0)              r12.0<1>:ud   r84.6<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,F@1}
(W)     add3 (1|M0)              r11.1<1>:ud   r8.0<0;0>:ud      r3.0<0;0>:ud      r84.7<0>:ud      {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$2.src}
        mov (8|M0)               r34.0<1>:f    r10.0<1;1,0>:f                   {Compacted,$0.dst}
        addc (8|M0)              r10.0<1>:ud   r11.0<0;1,0>:ud   r113.0<1;1,0>:ud {AccWrEn,Compacted,F@1}
        mov (8|M0)               r26.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r41.0<1>:f    r13.0<1;1,0>:f                   {Compacted,$1.dst}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r49.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r11.1<0;0>:ud     r112.0<1>:ud     {A@1}
        mov (8|M0)               r50.0<1>:f    r16.0<1;1,0>:f                   {Compacted,$2.dst}
        mov (8|M0)               r16.1<2>:ud   r14.0<1;1,0>:ud                  {A@1}
        mov (8|M0)               r16.0<2>:d    r10.0<1;1,0>:d                  
(W)     add (1|M0)               r9.0<1>:ud    r6.0<0;1,0>:ud    r85.5<0;1,0>:ud  {Compacted}
// Load the row tile's 32 int8 weights of sub-block j, one row per lane (rows past n repeat the last row).
        send.ugm (8|M0)          r51      r16     null:0  0x0            0x04804580           {A@2,$3} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r42.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r2.0<4>:ub    r51.2<4;1,0>:ub                  {$3.dst}
        mov (8|M0)               r13.0<4>:ub   r52.1<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r51.3<4;1,0>:ub                 
        mov (8|M0)               r60.0<2>:hf   r2.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r10.0<2>:hf   r13.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r2.0<4>:ub    r53.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r61.0<2>:hf   r52.0<4;1,0>:b                  
        mov (8|M0)               r14.0<4>:ub   r52.2<4;1,0>:ub                 
        mov (8|M0)               r8.0<2>:hf    r6.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r61.1<2>:uw   r10.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r6.0<2>:hf    r2.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r10.0<4>:ub   r53.3<4;1,0>:ub                 
        mov (8|M0)               r2.0<4>:ub    r54.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r63.0<2>:hf   r53.0<4;1,0>:b                  
        mov (8|M0)               r62.0<2>:hf   r14.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r60.1<2>:uw   r8.0<2;1,0>:uw                  
        mov (8|M0)               r13.0<2>:hf   r10.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r63.1<2>:uw   r6.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r14.0<4>:ub   r54.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r8.0<4>:ub    r53.2<4;1,0>:ub                 
        mov (8|M0)               r6.0<2>:hf    r2.0<4;1,0>:b                    {A@3}
        mov (8|M0)               r2.0<4>:ub    r56.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r66.0<2>:hf   r14.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r64.0<2>:hf   r8.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r66.1<2>:uw   r6.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r64.1<2>:uw   r13.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r8.0<4>:ub    r55.1<4;1,0>:ub                 
        mov (8|M0)               r6.0<2>:hf    r2.0<4;1,0>:b                    {A@3}
        mov (8|M0)               r13.0<4>:ub   r55.2<4;1,0>:ub                 
        mov (8|M0)               r2.0<4>:ub    r57.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r69.0<2>:hf   r56.0<4;1,0>:b                  
        mov (8|M0)               r10.0<2>:hf   r8.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r68.0<2>:hf   r13.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r69.1<2>:uw   r6.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r8.0<4>:ub    r56.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r13.0<4>:ub   r57.2<4;1,0>:ub                  {F@1}
        mov (8|M0)               r6.0<2>:hf    r2.0<4;1,0>:b                    {A@3}
        addc (8|M0)              r2.0<1>:ud    r12.0<0;1,0>:ud   r111.0<1;1,0>:ud {AccWrEn,Compacted,F@1}
        mov (8|M0)               r3.0<4>:ub    r51.1<4;1,0>:ub                 
        mov (8|M0)               r67.0<2>:hf   r55.0<4;1,0>:b                  
        mov (8|M0)               r14.0<4>:ub   r56.2<4;1,0>:ub                 
        mov (8|M0)               r72.0<2>:hf   r13.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r67.1<2>:uw   r10.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r72.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r10.0<2>:hf   r8.0<4;1,0>:b                    {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r8.0<4>:ub    r58.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r7.0<2>:hf    r3.0<4;1,0>:b                   
        mov (8|M0)               r70.0<2>:hf   r14.0<4;1,0>:b                  
        mov (8|M0)               r3.0<4>:ub    r52.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r70.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r10.0<2>:hf   r8.0<4;1,0>:b                    {A@1}
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r9.0<0;0>:ud      r110.0<1>:ud     {F@1}
        addc (8|M0)              r6.0<1>:ud    r11.0<0;1,0>:ud   r109.0<1;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r59.0<2>:hf   r51.0<4;1,0>:b                  
        mov (8|M0)               r16.1<2>:ud   r8.0<1;1,0>:ud                   {I@2}
        mov (8|M0)               r59.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r16.0<2>:d    r2.0<1;1,0>:d                   
        mov (8|M0)               r7.0<2>:hf    r3.0<4;1,0>:b                    {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r3.0<4>:ub    r54.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r73.0<2>:hf   r58.0<4;1,0>:b                  
        mov (8|M0)               r14.0<4>:ub   r58.2<4;1,0>:ub                 
        mov (8|M0)               r62.1<2>:uw   r7.0<2;1,0>:uw                  
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r11.1<0;0>:ud     r108.0<1>:ud    
        mov (8|M0)               r73.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
// Load the row's FP16 scale of sub-block j.
        send.ugm (8|M0)          r10      r16     null:0  0x0            0x04100B80           {A@1,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r7.0<2>:hf    r3.0<4;1,0>:b                   
        mov (8|M0)               r3.0<4>:ub    r55.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r65.0<2>:hf   r54.0<4;1,0>:b                  
        mov (8|M0)               r74.0<2>:hf   r14.0<4;1,0>:b                  
        mov (8|M0)               r65.1<2>:uw   r7.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r14.1<2>:ud   r8.0<1;1,0>:ud                   {F@1}
        mov (8|M0)               r7.0<2>:hf    r3.0<4;1,0>:b                    {A@2}
        mov (8|M0)               r14.0<2>:d    r6.0<1;1,0>:d                   
        mov (8|M0)               r3.0<4>:ub    r57.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r71.0<2>:hf   r57.0<4;1,0>:b                  
        mov (8|M0)               r68.1<2>:uw   r7.0<2;1,0>:uw                  
        mov (8|M0)               r7.0<2>:hf    r3.0<4;1,0>:b                    {A@1}
        mov (8|M0)               r3.0<4>:ub    r58.3<4;1,0>:ub                  {F@1}
// Load the row tile's 32 int8 weights of sub-block j, one row per lane (rows past n repeat the last row).
        send.ugm (8|M0)          r51      r14     null:0  0x0            0x04804580           {A@1,$5} // wr:2+0, rd:8; load.ugm.d32x8.a64
// DPAS: 8 tokens x 8 rows x values 0-15 of the FP16 activations.
        dpas.8x8 (8|M0)          r75:f         null:f            r59:hf            r19.0:hf         {$6}
        mov (8|M0)               r71.1<2>:uw   r7.0<2;1,0>:uw                  
        mov (8|M0)               r7.0<2>:hf    r3.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r74.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        sync.nop                             null                             {Compacted,I@1}
// DPAS: values 16-31 of the activations.
        dpas.8x8 (8|M0)          r75:f         r75:f             r67:hf            r27.0:hf         {$6}
// DPAS: values 0-15 of the rounding errors.
        dpas.8x8 (8|M0)          r75:f         r75:f             r59:hf            r35.0:hf         {$6}
// DPAS: values 16-31 of the rounding errors; then sums = fma(product, scale, sums).
        dpas.8x8 (8|M0)          r75:f         r75:f             r67:hf            r43.0:hf         {$6}
        mov (8|M0)               r3.0<1>:uw    r10.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:hf                   {I@1}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc0.0<1;0>:f     r75.0<1>:f       {Compacted,$6.dst}
        mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      acc0.0<1;0>:f     r76.0<1>:f       {Compacted}
        mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      acc0.0<1;0>:f     r77.0<1>:f       {Compacted}
        mad (8|M0)               r97.0<1>:f    r97.0<1;0>:f      acc0.0<1;0>:f     r78.0<1>:f       {Compacted}
        mad (8|M0)               r96.0<1>:f    r96.0<1;0>:f      acc0.0<1;0>:f     r79.0<1>:f       {Compacted}
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      acc0.0<1;0>:f     r80.0<1>:f       {Compacted}
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      acc0.0<1;0>:f     r81.0<1>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      acc0.0<1;0>:f     r82.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
        mov (8|M0)               r3.0<4>:ub    r51.1<4;1,0>:ub                  {F@7}
        mov (8|M0)               r7.0<4>:ub    r51.3<4;1,0>:ub                 
        mov (8|M0)               r2.0<4>:ub    r52.1<4;1,0>:ub                 
        mov (8|M0)               r10.0<2>:hf   r3.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r16.0<2>:hf   r7.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r3.0<4>:ub    r52.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r7.0<4>:ub    r53.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r59.0<2>:hf   r51.0<4;1,0>:b                  
        mov (8|M0)               r13.0<4>:ub   r51.2<4;1,0>:ub                 
        mov (8|M0)               r8.0<4>:ub    r52.2<4;1,0>:ub                 
        mov (8|M0)               r6.0<2>:hf    r2.0<4;1,0>:b                    {I@5}
        mov (8|M0)               r59.1<2>:uw   r10.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r11.0<2>:hf   r7.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r2.0<4>:ub    r53.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r10.0<2>:hf   r3.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r7.0<4>:ub    r54.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r61.0<2>:hf   r52.0<4;1,0>:b                  
        mov (8|M0)               r63.0<2>:hf   r53.0<4;1,0>:b                  
        mov (8|M0)               r60.0<2>:hf   r13.0<4;1,0>:b                  
        mov (8|M0)               r62.0<2>:hf   r8.0<4;1,0>:b                   
        mov (8|M0)               r61.1<2>:uw   r6.0<2;1,0>:uw                   {F@4}
        mov (8|M0)               r63.1<2>:uw   r11.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r13.0<4>:ub   r53.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r62.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r6.0<2>:hf    r2.0<4;1,0>:b                    {A@4}
        mov (8|M0)               r11.0<2>:hf   r7.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r10.0<4>:ub   r54.2<4;1,0>:ub                 
        mov (8|M0)               r2.0<4>:ub    r55.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r7.0<4>:ub    r56.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r64.0<2>:hf   r13.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r66.0<2>:hf   r10.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r64.1<2>:uw   r6.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r10.0<2>:hf   r7.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r6.0<2>:hf    r2.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r7.0<4>:ub    r57.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r2.0<4>:ub    r56.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r67.0<2>:hf   r55.0<4;1,0>:b                  
        mov (8|M0)               r69.0<2>:hf   r56.0<4;1,0>:b                  
        mov (8|M0)               r66.1<2>:uw   r11.0<2;1,0>:uw                 
        mov (8|M0)               r67.1<2>:uw   r6.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r69.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r11.0<4>:ub   r56.2<4;1,0>:ub                 
        mov (8|M0)               r6.0<2>:hf    r2.0<4;1,0>:b                    {A@3}
        mov (8|M0)               r10.0<2>:hf   r7.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r2.0<4>:ub    r58.1<4;1,0>:ub                  {F@2}
        addc (8|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r107.0<1;1,0>:ud {AccWrEn,Compacted,F@1}
        mov (8|M0)               r70.0<2>:hf   r11.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r70.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r6.0<2>:hf    r2.0<4;1,0>:b                    {A@1}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r73.0<2>:hf   r58.0<4;1,0>:b                  
        mov (8|M0)               r13.0<4>:ub   r55.2<4;1,0>:ub                 
        mov (8|M0)               r73.1<2>:uw   r6.0<2;1,0>:uw                   {A@1}
        add3 (8|M0)              r6.0<1>:ud    acc0.0<1;0>:ud    r9.0<0;0>:ud      r106.0<1>:ud    
        mov (8|M0)               r68.0<2>:hf   r13.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r13.0<4>:ub   r57.2<4;1,0>:ub                  {F@1}
        mov (8|M0)               r14.1<2>:ud   r6.0<1;1,0>:ud                   {I@2}
        mov (8|M0)               r14.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r72.0<2>:hf   r13.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r72.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
// Load the row's FP16 scale of sub-block j.
        send.ugm (8|M0)          r10      r14     null:0  0x0            0x04100B80           {A@1,$7} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r3.0<4>:ub    r54.1<4;1,0>:ub                 
        mov (8|M0)               r65.0<2>:hf   r54.0<4;1,0>:b                  
        mov (8|M0)               r8.0<2>:hf    r3.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r60.1<2>:uw   r16.0<2;1,0>:uw                 
        mov (8|M0)               r65.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r3.0<4>:ub    r55.3<4;1,0>:ub                 
        sync.nop                             null                             {Compacted,A@2}
// DPAS: 8 tokens x 8 rows x values 0-15 of the FP16 activations.
        dpas.8x8 (8|M0)          r75:f         null:f            r59:hf            r19.0:hf         {$8}
        mov (8|M0)               r8.0<2>:hf    r3.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r3.0<4>:ub    r57.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r68.1<2>:uw   r8.0<2;1,0>:uw                  
        mov (8|M0)               r8.0<2>:hf    r3.0<4;1,0>:b                    {A@1}
        mov (8|M0)               r3.0<4>:ub    r58.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r71.0<2>:hf   r57.0<4;1,0>:b                  
        mov (8|M0)               r11.0<4>:ub   r58.2<4;1,0>:ub                 
        mov (8|M0)               r71.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.0<2>:hf    r3.0<4;1,0>:b                    {A@1}
        mov (8|M0)               r74.0<2>:hf   r11.0<4;1,0>:b                  
        mov (8|M0)               r74.1<2>:uw   r8.0<2;1,0>:uw                   {A@1}
        addc (8|M0)              r118.0<1>:ud  r101.0<1;1,0>:ud  0x200:ud              {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,I@2}
// DPAS: values 16-31 of the activations.
        dpas.8x8 (8|M0)          r75:f         r75:f             r67:hf            r27.0:hf         {$8}
        add (8|M0)               r103.0<1>:ud  acc0.0<1;1,0>:ud  r103.0<1;1,0>:ud
        addc (8|M0)              r117.0<1>:ud  r102.0<1;1,0>:ud  0x200:ud              {AccWrEn,Compacted}
        add (8|M0)               r104.0<1>:ud  acc0.0<1;1,0>:ud  r104.0<1;1,0>:ud
// DPAS: values 0-15 of the rounding errors.
        dpas.8x8 (8|M0)          r75:f         r75:f             r59:hf            r35.0:hf         {$8}
// DPAS: values 16-31 of the rounding errors; then sums = fma(product, scale, sums).
        dpas.8x8 (8|M0)          r75:f         r75:f             r67:hf            r43.0:hf         {$8}
        mov (8|M0)               r3.0<1>:uw    r10.0<2;1,0>:uw                  {$7.dst}
        mov (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:hf                   {I@1}
        mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     acc0.0<1;0>:f     r75.0<1>:f       {Compacted,$8.dst}
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      acc0.0<1;0>:f     r76.0<1>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc0.0<1;0>:f     r77.0<1>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r78.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc0.0<1;0>:f     r79.0<1>:f       {Compacted}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      acc0.0<1;0>:f     r80.0<1>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      acc0.0<1;0>:f     r81.0<1>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r82.0<1>:f       {Compacted}
// Next sub-block (j + 8).
(~f1.0) goto (8|M0)                          L5872                  L5872                
L5816:
(W)     mov (1|M0)               r85.4<1>:d    r5.2<0;1,0>:d                   
        mov (8|M0)               r102.0<1>:f   r117.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r101.0<1>:d   r118.0<1;1,0>:d                 
(W)     jmpi                                 L1448                                
L5872:
        join (8|M0)                          L6080                                
L5888:
        mov (8|M0)               r27.0<1>:ud   r105.0<1;1,0>:ud                
        mov (8|M0)               r28.0<1>:ud   r99.0<1;1,0>:ud                 
        mov (8|M0)               r29.0<1>:ud   r98.0<1;1,0>:ud                 
        mov (8|M0)               r30.0<1>:ud   r97.0<1;1,0>:ud                 
        mov (8|M0)               r31.0<1>:ud   r96.0<1;1,0>:ud                 
        mov (8|M0)               r32.0<1>:ud   r95.0<1;1,0>:ud                 
        mov (8|M0)               r33.0<1>:ud   r94.0<1;1,0>:ud                 
        mov (8|M0)               r34.0<1>:ud   r93.0<1;1,0>:ud                 
        mov (8|M0)               r19.0<1>:f    r100.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r20.0<1>:f    r92.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r21.0<1>:f    r91.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r22.0<1>:f    r90.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r23.0<1>:f    r89.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r24.0<1>:f    r88.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r25.0<1>:f    r87.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r26.0<1>:f    r86.0<1;1,0>:f                   {Compacted,F@7}
L6080:
        join (8|M0)                          L6096                                
L6096:
(W)     shl (1|M0)               r2.0<1>:d     r84.2<0;1,0>:d    9:w               {Compacted}
        shl (8|M0)               r6.0<1>:w     r85.0<1;1,0>:w    5:w              
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     268435456:d               {I@2}
        add (8|M0)               r7.0<1>:d     r3.0<0;1,0>:d     r6.0<1;1,0>:uw   {I@1}
        add3 (8|M0)              r8.0<1>:d     r3.0<0;0>:d       r6.0<1;0>:uw      256:w              
// Store this subgroup's partial sums of the two row tiles to SLM (lane l: row l, tokens 0-7).
        send.slm (8|M0)          null     r7      r27:8   0x0            0x02004504           {A@2,$9} // wr:1+8, rd:0; store.slm.d32x8.a32
// Store this subgroup's partial sums of the two row tiles to SLM (lane l: row l, tokens 0-7).
        send.slm (8|M0)          null     r8      r19:8   0x0            0x02004504           {A@1,$10} // wr:1+8, rd:0; store.slm.d32x8.a32
// SLM fence and barrier: every subgroup's partials are written before any is read.
(W)     send.slm (1|M0)          r9       r83     null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r10.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r10.10<1>:ub  r83.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r9.0<1;1,0>:ud                   {$11.dst}
(W)     send.gtwy (1|M0)         null     r10     null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        mov (8|M0)               r11.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r5.7<1>:d     7:w                              
        and (8|M0)               r2.0<1>:d     r11.0<1;1,0>:d    7:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r11.0<1;0>:ud     r5.7<0;0>:ud      r84.0<0>:ud      {I@2} // s0&s1|s2
        shr (8|M0)               r123.0<1>:ud  r11.0<1;1,0>:ud   3:w              
        mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    r5.8<0;1,0>:uw   {I@2}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r84.4<0;1,0>:ud   r2.0<1;1,0>:ud  
        mach (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    r5.4<0;1,0>:ud   {AccWrEn,Compacted,$9.src}
        add (8|M0)               r120.0<1>:d   r84.1<0;1,0>:d    r123.0<1;1,0>:d  {Compacted,I@4}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        shl (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted,I@3}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r120.0<1;1,0>:ud  r5.4<0;1,0>:ud   {I@3}
        sync.nop                             null                             {Compacted,$10.src}
        shl (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@3}
        shr (8|M0)               r9.0<1>:ud    r6.0<1;1,0>:ud    30:w              
        addc (8|M0)              r124.0<1>:ud  r8.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        or (8|M0)                r10.0<1>:d    r10.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r84.2<1>:f    0xB5BFBE8E:f                              
        shl (8|M0)               r114.0<1>:d   r11.0<1;1,0>:d    2:w               {Compacted}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r84.4<0;1,0>:ud   r2.0<1;1,0>:ud  
(W)     mov (1|M0)               r84.0<1>:f    0xBF317200:f                              
        add3 (8|M0)              r122.0<1>:ud  acc0.0<1;0>:ud    r10.0<1;0>:ud     r5.1<0>:ud       {I@3}
// Skip a row past n or a token past m.
(~f0.1) goto (8|M0)                          L7520                  L7520                
L6584:
        or (8|M0)                r2.0<1>:d     r114.0<1;1,0>:d   268435456:d               {I@4}
        add (8|M0)               r6.0<1>:d     r114.0<1;1,0>:d   268435968:d              
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32.a32
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r7       r6      null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r8.0<1>:d     r114.0<1;1,0>:d   268436480:d              
        add (8|M0)               r10.0<1>:d    r114.0<1;1,0>:d   268436992:d              
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r9       r8      null:0  0x0            0x02100500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32.a32
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r11      r10     null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r13.0<1>:d    r114.0<1;1,0>:d   268437504:d              
        add (8|M0)               r15.0<1>:d    r114.0<1;1,0>:d   268438016:d              
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r14      r13     null:0  0x0            0x02100500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$14.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,I@1}
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r2       r15     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r16.0<1>:d    r114.0<1;1,0>:d   268438528:d              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,I@1}
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r6       r16     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r17.0<1>:d    r114.0<1;1,0>:d   268439040:d              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,I@1}
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r8       r17     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$1.dst}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r120.0<1;1,0>:ud  r5.5<0;1,0>:ud  
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$2.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,$3.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               r116.0<1>:f   acc0.0<1;1,0>:f   r5.6<0;1,0>:f    {Compacted}
// v = total * scale; rows at or past rank skip the SiLU.
(~f0.1) goto (8|M0)                          L7392                  L7392                
// SiLU: v / (1 + exp(-v)), exp and the division to full precision.
L6968:
        mul (8|M0)               acc0.0<1>:f   r116.0<1;1,0>:f   -1.442695e+00:f               {F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r116.0<1;1,0>:f   105.0:f              
        rndz (8|M0)              r3.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r116.0<1;1,0>:f   -105.0:f              
        mad (8|M0)               acc0.0<1>:f   -r116.0<1;0>:f    r3.0<1;0>:f       r84.0<0>:f       {Compacted,F@2}
        math.exp (8|M0)          r8.0<1>:f     r3.0<1;1,0>:f                    {$5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r84.2<0>:f       {Compacted}
(W)     mov (1|M0)               r5.7<1>:f     0x4F800000:f                               {Compacted}
        mul (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r9.0<1>:f     r7.0<1;1,0>:f                    {@1,$6}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,$5.dst}
(W)     mov (1|M0)               r7.0<1>:hf    0x1:hf                             
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.1)  mov (8|M0)               r8.0<1>:f     1.0:f                              
(~f1.0) sel (8|M0)               r10.0<1>:f    r8.0<1;1,0>:f     inf:f               {F@1}
        and (8|M0)    (eq)f0.1   r2.0<1>:d     r10.0<1;1,0>:d    2139095040:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    8388607:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<1;1,0>:d     0:w               {I@2}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.7<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {F@1}
(f1.1)  sel (8|M0)               r9.0<1>:uw    r7.0<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r8.0<1>:uw    r7.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r6.0<1>:f     0x2F800000:f                              
        or (8|M0)     (ne)f1.0   null<1>:uw    r8.0<1;1,0>:uw    r9.0<1;1,0>:uw   {I@1}
        mul (8|M0)               r3.0<1>:f     r10.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$7}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r116.0<1;1,0>:f  {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r116.0<1;1,0>:f   r10.0<1;1,0>:f   {I@1}
(~f1.1) sel (8|M0)               r116.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L7392:
        join (8|M0)                          L7520                                
L7408:
        shl (8|M0)               r2.0<1>:d     r120.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r120.0<1;1,0>:ud  30:w               {F@4}
        addc (8|M0)              r6.0<1>:ud    r124.0<1;1,0>:ud  r2.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r122.0<1;0>:ud    r3.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store y[token * n + row].
        send.ugm (8|M0)          null     r10     r116:1  0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
L7520:
        join (8|M0)                          L7536                                
L7536:
        add3 (8|M0)              r119.0<1>:d   r84.1<0;0>:d      r123.0<1;0>:d     8:w              
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r119.0<1;1,0>:ud  r5.4<0;1,0>:ud   {I@1}
(f0.0)  sel (8|M0)               r6.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r6.0<1;1,0>:uw   {I@1}
// Skip a row past n or a token past m.
(~f1.0) goto (8|M0)                          L8584                  L8584                
L7648:
        add (8|M0)               r2.0<1>:d     r114.0<1;1,0>:d   268435712:d              
        add (8|M0)               r6.0<1>:d     r114.0<1;1,0>:d   268436224:d              
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r7       r6      null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r8.0<1>:d     r114.0<1;1,0>:d   268436736:d              
        add (8|M0)               r10.0<1>:d    r114.0<1;1,0>:d   268437248:d               {$8.src}
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r9       r8      null:0  0x0            0x02100500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32.a32
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r11      r10     null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r13.0<1>:d    r114.0<1;1,0>:d   268437760:d              
        add (8|M0)               r15.0<1>:d    r114.0<1;1,0>:d   268438272:d              
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r14      r13     null:0  0x0            0x02100500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,I@1}
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r2       r15     null:0  0x0            0x02100500           {$14} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r16.0<1>:d    r114.0<1;1,0>:d   268438784:d              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,I@1}
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r6       r16     null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r17.0<1>:d    r114.0<1;1,0>:d   268439296:d              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,I@1}
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r8       r17     null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$13.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r119.0<1;1,0>:ud  r5.5<0;1,0>:ud  
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$14.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,$15.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$0.dst}
        mul (8|M0)               r115.0<1>:f   acc0.0<1;1,0>:f   r5.6<0;1,0>:f    {Compacted}
// v = total * scale; rows at or past rank skip the SiLU.
(~f0.0) goto (8|M0)                          L8456                  L8456                
// SiLU: v / (1 + exp(-v)), exp and the division to full precision.
L8032:
        mul (8|M0)               acc0.0<1>:f   r115.0<1;1,0>:f   -1.442695e+00:f               {F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r115.0<1;1,0>:f   105.0:f              
        rndz (8|M0)              r3.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r115.0<1;1,0>:f   -105.0:f              
        mad (8|M0)               acc0.0<1>:f   -r115.0<1;0>:f    r3.0<1;0>:f       r84.0<0>:f       {Compacted,F@2}
        math.exp (8|M0)          r8.0<1>:f     r3.0<1;1,0>:f                    {$1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r84.2<0>:f       {Compacted}
(W)     mov (1|M0)               r5.7<1>:f     0x4F800000:f                               {Compacted}
        mul (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r9.0<1>:f     r7.0<1;1,0>:f                    {@1,$2}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,$1.dst}
(W)     mov (1|M0)               r7.0<1>:hf    0x1:hf                             
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.1)  mov (8|M0)               r8.0<1>:f     1.0:f                              
(~f1.0) sel (8|M0)               r10.0<1>:f    r8.0<1;1,0>:f     inf:f               {F@1}
        and (8|M0)    (eq)f1.1   r2.0<1>:d     r10.0<1;1,0>:d    2139095040:d               {F@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r10.0<1;1,0>:d    8388607:d              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {I@2}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.7<0;1,0>:f     1.0:f              
(f0.0)  sel (8|M0)               r9.0<1>:uw    r7.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r6.0<1>:f     0x2F800000:f                              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<1;1,0>:d     0:w               {F@1}
        mul (8|M0)               r3.0<1>:f     r10.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r7.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r115.0<1;1,0>:f  {Compacted,$3.dst}
        or (8|M0)     (ne)f0.1   null<1>:uw    r8.0<1;1,0>:uw    r9.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r115.0<1;1,0>:f   r10.0<1;1,0>:f   {I@1}
(~f0.0) sel (8|M0)               r115.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L8456:
        join (8|M0)                          L8584                                
L8472:
        shl (8|M0)               r2.0<1>:d     r119.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r119.0<1;1,0>:ud  30:w               {F@4}
        addc (8|M0)              r6.0<1>:ud    r124.0<1;1,0>:ud  r2.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r122.0<1;0>:ud    r3.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store y[token * n + row].
        send.ugm (8|M0)          null     r10     r115:1  0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
L8584:
        join (8|M0)                          L8600                                
L8600:
(W)     mov (8|M0)               r127.0<1>:f   r83.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L8624:
(W)     mov (16|M0)              null<1>:ud    0xA1B28B63:ud                             
(W)     mov (16|M0)              null<1>:ud    0xB04DC891:ud                             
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
