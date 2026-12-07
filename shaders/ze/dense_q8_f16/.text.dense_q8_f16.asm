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
(W)     mov (8|M0)               r82.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     shr (1|M0)               r83.1<1>:ud   r5.3<0;1,0>:ud    5:w               {A@1}
(W)     mov (1|M0)               r84.5<1>:d    r82.8<0;1,0>:ub                  {I@3}
(W)     shl (1|M0)               r83.0<1>:d    r82.6<0;1,0>:d    3:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r83.1<0;1,0>:ud   r84.5<0;1,0>:ud  {I@2}
(W)     mov (8|M0)               r118.0<1>:w   0x76543210:v                              
(W)     shl (1|M0)               r84.4<1>:d    r82.1<0;1,0>:d    4:w              
(W)     add (1|M0)               r84.6<1>:d    r5.2<0;1,0>:d     -r83.0<0;1,0>:d  {I@4}
// A subgroup whose first sub-block is past k / 32 skips the loop; its partial sums stay zero.
(f1.1)  goto (8|M0)                          L632                  L632                
L424:
        mov (8|M0)               r34.0<1>:ud   0x0:ud                             
        mov (8|M0)               r35.0<1>:ud   0x0:ud                             
        mov (8|M0)               r36.0<1>:ud   0x0:ud                             
        mov (8|M0)               r37.0<1>:ud   0x0:ud                             
        mov (8|M0)               r38.0<1>:ud   0x0:ud                             
        mov (8|M0)               r39.0<1>:ud   0x0:ud                             
        mov (8|M0)               r40.0<1>:ud   0x0:ud                             
        mov (8|M0)               r41.0<1>:ud   0x0:ud                             
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r29.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r30.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r32.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r33.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L632                  L8160                
L632:
        join (8|M0)                          L8160                                
L648:
        mov (8|M0)               r108.0<1>:d   r118.0<1;1,0>:uw                
(W)     sel (1|M0)    (lt)f0.0   r5.7<1>:ud    r84.6<0;1,0>:ud   0x8:uw             
(W)     add (1|M0)               r2.0<1>:d     r5.4<0;1,0>:d     -1:w               {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               r3.0<1>:d     r84.4<0;1,0>:d    r108.0<1;1,0>:d  {Compacted,I@3}
        add3 (8|M0)              r7.0<1>:d     r84.4<0;0>:d      r108.0<1;0>:d     8:w              
(W)     add3 (1|M0)              r9.0<1>:d     r83.0<0;0>:d      r5.7<0;0>:d       -1:w               {I@4}
(W)     add (1|M0)               r10.0<1>:d    r83.0<0;1,0>:d    1:w               {Compacted}
(W)     shr (1|M0)               r9.1<1>:ud    r5.3<0;1,0>:ud    1:w              
        sel (8|M0)    (lt)f0.0   r6.0<1>:ud    r3.0<1;1,0>:ud    r2.0<0;1,0>:ud   {Compacted,I@5}
        sel (8|M0)    (lt)f0.0   r8.0<1>:ud    r7.0<1;1,0>:ud    r2.0<0;1,0>:ud   {Compacted,I@5}
(W)     sel (1|M0)    (lt)f0.0   r9.3<1>:ud    r83.0<0;1,0>:ud   r9.0<0;1,0>:ud   {I@5}
(W)     add (1|M0)               r2.0<1>:d     r83.0<0;1,0>:d    2:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r10.0<0;1,0>:ud   r9.0<0;1,0>:ud   {I@6}
(W)     add (1|M0)               r7.0<1>:d     r83.0<0;1,0>:d    3:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r9.3<0;1,0>:d     r9.2<0;1,0>:uw   {I@4}
(W)     sel (1|M0)    (lt)f0.0   r5.7<1>:ud    r2.0<0;1,0>:ud    r9.0<0;1,0>:ud   {I@4}
(W)     mach (1|M0)              r91.0<1>:d    r9.3<0;1,0>:d     r9.1<0;1,0>:d   
(W)     sel (1|M0)    (lt)f0.0   r11.0<1>:ud   r7.0<0;1,0>:ud    r9.0<0;1,0>:ud   {I@4}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r9.2<0;1,0>:uw   {Compacted}
(W)     add (1|M0)               r9.3<1>:d     r83.0<0;1,0>:d    4:w               {Compacted}
(W)     mach (1|M0)              r90.0<1>:d    r3.0<0;1,0>:d     r9.1<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r9.2<0;1,0>:uw   {I@6}
(W)     add (1|M0)               r3.0<1>:d     r83.0<0;1,0>:d    5:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r10.0<1>:ud   r9.3<0;1,0>:ud    r9.0<0;1,0>:ud   {I@4}
(W)     mach (1|M0)              r89.0<1>:d    r5.7<0;1,0>:d     r9.1<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r11.0<0;1,0>:d    r9.2<0;1,0>:uw   {Compacted}
(W)     add (1|M0)               r5.7<1>:d     r83.0<0;1,0>:d    6:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r2.0<1>:ud    r3.0<0;1,0>:ud    r9.0<0;1,0>:ud   {I@5}
(W)     mach (1|M0)              r88.0<1>:d    r11.0<0;1,0>:d    r9.1<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r11.0<1>:d    r83.0<0;1,0>:d    7:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r5.7<0;1,0>:ud    r9.0<0;1,0>:ud   {I@4}
(W)     mul (1|M0)               acc0.0<1>:d   r10.0<0;1,0>:d    r9.2<0;1,0>:uw   {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r12.0<1>:ud   r11.0<0;1,0>:ud   r9.0<0;1,0>:ud   {I@3}
(W)     mach (1|M0)              r87.0<1>:d    r10.0<0;1,0>:d    r9.1<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r9.2<0;1,0>:uw   {Compacted}
(W)     shr (1|M0)               r9.2<1>:ud    r5.3<0;1,0>:ud    2:w              
(W)     mach (1|M0)              r86.0<1>:d    r2.0<0;1,0>:d     r9.1<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r9.2<0;1,0>:uw   {Compacted,I@7}
(W)     mach (1|M0)              r85.0<1>:d    r7.0<0;1,0>:d     r9.1<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r12.0<0;1,0>:d    r9.2<0;1,0>:uw   {Compacted,I@7}
(W)     mach (1|M0)              r84.0<1>:d    r12.0<0;1,0>:d    r9.1<0;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    r9.4<0;1,0>:uw   {I@6}
        mach (8|M0)              r3.0<1>:ud    r6.0<1;1,0>:ud    r9.2<0;1,0>:ud   {AccWrEn,Compacted}
(W)     mov (1|M0)               r83.2<1>:d    r4.0<0;1,0>:d                   
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    r83.2<0;1,0>:uw 
        mach (8|M0)              r12.0<1>:ud   r6.0<1;1,0>:ud    r83.1<0;1,0>:ud  {AccWrEn,Compacted}
        shl (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     2:w               {Compacted,I@5}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    r9.4<0;1,0>:uw  
        mach (8|M0)              r16.0<1>:ud   r8.0<1;1,0>:ud    r9.2<0;1,0>:ud   {AccWrEn,Compacted}
        shr (8|M0)               r7.0<1>:ud    r2.0<1;1,0>:ud    30:w               {I@7}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r8.0<1;1,0>:ud    r83.2<0;1,0>:uw 
        or (8|M0)                r116.0<1>:d   r10.0<1;1,0>:d    r7.0<1;1,0>:d    {Compacted,I@3}
        mach (8|M0)              r7.0<1>:ud    r8.0<1;1,0>:ud    r83.1<0;1,0>:ud  {AccWrEn,Compacted}
        shl (8|M0)               r117.0<1>:d   r2.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r14.0<1>:d    r12.0<1;1,0>:d    1:w               {Compacted}
        shl (8|M0)               r115.0<1>:d   r11.0<1;1,0>:d    1:w               {Compacted}
        shr (8|M0)               r13.0<1>:ud   r11.0<1;1,0>:ud   31:w              
        shl (8|M0)               r3.0<1>:d     r16.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r2.0<1>:ud    r15.0<1;1,0>:ud   30:w               {I@7}
        shr (8|M0)               r10.0<1>:ud   r6.0<1;1,0>:ud    31:w               {I@6}
        shl (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     1:w               {Compacted}
(W)     mov (1|M0)               r83.4<1>:d    r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r83.3<1>:d    r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r83.5<1>:d    r4.3<0;1,0>:d                   
(W)     mov (1|M0)               r84.3<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r84.2<1>:d    r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r84.1<1>:d    r4.6<0;1,0>:d                   
(W)     mov (1|M0)               r83.7<1>:f    r4.7<0;1,0>:f                   
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r83.6<1>:d    r84.5<0;1,0>:d                  
        add (8|M0)               r107.0<1>:d   r108.0<1;1,0>:d   8:w               {Compacted}
        shl (8|M0)               r113.0<1>:d   r15.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r111.0<1>:d   r6.0<1;1,0>:d     1:w               {Compacted}
        or (8|M0)                r114.0<1>:d   r14.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted}
        or (8|M0)                r112.0<1>:d   r3.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted}
        or (8|M0)                r110.0<1>:d   r11.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted}
// Loop over this subgroup's sub-blocks j: 8 tokens' activations and errors, then each row tile's 32 weights.
L1696:
(W)     shl (1|M0)               r2.0<1>:d     r83.6<0;1,0>:d    4:w               {Compacted,I@7}
(W)     shl (1|M0)               r5.7<1>:d     r83.6<0;1,0>:d    3:w              
        add3 (8|M0)              r3.0<1>:d     r91.0<0;0>:d      r2.0<0;0>:d       r108.0<1>:d      {I@2}
        add3 (8|M0)              r13.0<1>:d    r91.0<0;0>:d      r2.0<0;0>:d       r107.0<1>:d     
        shl (8|M0)               r6.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@2}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r83.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        shr (8|M0)               r7.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   r83.2<0;1,0>:ud  {AccWrEn,Compacted,I@4}
        shr (8|M0)               r15.0<1>:ud   r13.0<1;1,0>:ud   30:w              
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r6.0<1;1,0>:ud    r83.3<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r7.0<1;0>:ud      r83.4<0>:ud      {I@5}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r14.0<1;1,0>:ud   r83.3<0;1,0>:ud  {AccWrEn,Compacted}
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04100580           {A@3,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r18.1<2>:ud   r17.0<1;0>:ud     r15.0<1;0>:ud     r83.4<0>:ud     
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$3.src}
        mov (8|M0)               r18.0<2>:d    r16.0<1;1,0>:d                  
        add3 (8|M0)              r24.1<2>:ud   r10.0<1;0>:ud     r15.0<1;0>:ud     r83.5<0>:ud      {I@2}
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r3       r18     null:0  0x0            0x04100580           {A@2,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r24.0<2>:d    r9.0<1;1,0>:d                   
        add3 (8|M0)              r22.1<2>:ud   r21.0<1;0>:ud     r7.0<1;0>:ud      r83.5<0>:ud     
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r11      r24     null:0  0x0            0x04100580           {A@2,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r22.0<2>:d    r20.0<1;1,0>:d                  
        add3 (8|M0)              r6.0<1>:d     r90.0<0;0>:d      r2.0<0;0>:d       r108.0<1>:d     
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r8       r22     null:0  0x0            0x04100580           {A@2,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r10.0<1>:d    r90.0<0;0>:d      r2.0<0;0>:d       r107.0<1>:d     
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r13.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        addc (8|M0)              r14.0<1>:ud   r7.0<1;1,0>:ud    r83.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r5.2<1>:d     r83.6<0;1,0>:d    8:w              
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.2<0;1,0>:ud    r83.1<0;1,0>:ud  {I@2}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r18.1<2>:ud   r16.0<1;0>:ud     r13.0<1;0>:ud     r83.4<0>:ud      {I@2}
        mov (8|M0)               r18.0<2>:d    r14.0<1;1,0>:d                  
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r9       r18     null:0  0x0            0x04100580           {A@1,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r26.0<1>:f    r12.0<1;1,0>:f                   {Compacted,$3.dst}
        mov (8|M0)               r34.0<1>:f    r3.0<1;1,0>:f                    {Compacted,$4.dst}
        shl (8|M0)               r3.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,F@1}
        mov (8|M0)               r50.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$5.dst}
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    r83.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r42.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$6.dst}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shr (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud   30:w               {F@1}
        addc (8|M0)              r15.0<1>:ud   r7.0<1;1,0>:ud    r83.3<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r20.1<2>:ud   r12.0<1;0>:ud     r8.0<1;0>:ud      r83.4<0>:ud      {I@2}
        mov (8|M0)               r20.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r6       r20     null:0  0x0            0x04100580           {A@2,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r22.1<2>:ud   r17.0<1;0>:ud     r13.0<1;0>:ud     r83.5<0>:ud      {I@1}
        mov (8|M0)               r22.0<2>:d    r15.0<1;1,0>:d                  
        add3 (8|M0)              r7.0<1>:d     r89.0<0;0>:d      r2.0<0;0>:d       r108.0<1>:d     
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r14      r22     null:0  0x0            0x04100580           {A@2,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        addc (8|M0)              r16.0<1>:ud   r3.0<1;1,0>:ud    r83.3<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r27.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$7.dst}
        shl (8|M0)               r11.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted,I@2}
        add3 (8|M0)              r9.0<1>:d     r89.0<0;0>:d      r2.0<0;0>:d       r107.0<1>:d      {F@1}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r3.0<1>:ud    r11.0<1;1,0>:ud   r83.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        shr (8|M0)               r12.0<1>:ud   r7.0<1;1,0>:ud    30:w              
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r18.1<2>:ud   r10.0<1;0>:ud     r8.0<1;0>:ud      r83.5<0>:ud      {I@4}
        mov (8|M0)               r18.0<2>:d    r16.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r20.1<2>:ud   r13.0<1;0>:ud     r12.0<1;0>:ud     r83.4<0>:ud      {I@3}
        shr (8|M0)               r10.0<1>:ud   r9.0<1;1,0>:ud    30:w              
        mov (8|M0)               r20.0<2>:d    r3.0<1;1,0>:d                   
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r24      r18     null:0  0x0            0x04100580           {A@4,$10} // wr:2+0, rd:1; load.ugm.d32.a64
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r8       r20     null:0  0x0            0x04100580           {A@1,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r35.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$8.dst}
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,F@1}
        mov (8|M0)               r43.0<1>:f    r14.0<1;1,0>:f                   {Compacted,$9.dst}
        addc (8|M0)              r14.0<1>:ud   r6.0<1;1,0>:ud    r83.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r11.0<1;1,0>:ud   r83.3<0;1,0>:ud  {AccWrEn,Compacted,$10.src}
        add3 (8|M0)              r16.1<2>:ud   r15.0<1;0>:ud     r10.0<1;0>:ud     r83.4<0>:ud      {I@2}
        mov (8|M0)               r16.0<2>:d    r14.0<1;1,0>:d                  
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r7       r16     null:0  0x0            0x04100580           {A@2,$12} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r22.1<2>:ud   r19.0<1;0>:ud     r12.0<1;0>:ud     r83.5<0>:ud      {I@1}
        mov (8|M0)               r22.0<2>:d    r18.0<1;1,0>:d                  
        add3 (8|M0)              r11.0<1>:d    r88.0<0;0>:d      r2.0<0;0>:d       r108.0<1>:d     
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r3       r22     null:0  0x0            0x04100580           {A@2,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        addc (8|M0)              r13.0<1>:ud   r6.0<1;1,0>:ud    r83.3<0;1,0>:ud  {AccWrEn,Compacted}
        shl (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r28.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$11.dst}
        add3 (8|M0)              r8.0<1>:d     r88.0<0;0>:d      r2.0<0;0>:d       r107.0<1>:d      {F@1}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r12.0<1;1,0>:ud   r83.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        shr (8|M0)               r14.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r20.1<2>:ud   r9.0<1;0>:ud      r10.0<1;0>:ud     r83.5<0>:ud      {I@3}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r20.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r51.0<1>:f    r24.0<1;1,0>:f                   {Compacted,$10.dst}
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r24      r20     null:0  0x0            0x04100580           {A@1,$14} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r16.1<2>:ud   r15.0<1;0>:ud     r14.0<1;0>:ud     r83.4<0>:ud      {$12.src}
        mov (8|M0)               r16.0<2>:d    r6.0<1;1,0>:d                   
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r9       r16     null:0  0x0            0x04100580           {A@1,$15} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r36.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$12.dst}
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,F@1}
        addc (8|M0)              r10.0<1>:ud   r7.0<1;1,0>:ud    r83.2<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        mov (8|M0)               r44.0<1>:f    r3.0<1;1,0>:f                    {Compacted,$13.dst}
        shr (8|M0)               r3.0<1>:ud    r8.0<1;1,0>:ud    30:w               {F@1}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r12.0<1;1,0>:ud   r83.3<0;1,0>:ud  {AccWrEn,Compacted,$14.src}
        add3 (8|M0)              r18.1<2>:ud   r13.0<1;0>:ud     r3.0<1;0>:ud      r83.4<0>:ud      {I@2}
        mov (8|M0)               r18.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r11      r18     null:0  0x0            0x04100580           {A@2,$2} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r22.1<2>:ud   r21.0<1;0>:ud     r14.0<1;0>:ud     r83.5<0>:ud      {I@1}
        mov (8|M0)               r22.0<2>:d    r20.0<1;1,0>:d                  
        add3 (8|M0)              r10.0<1>:d    r87.0<0;0>:d      r2.0<0;0>:d       r108.0<1>:d     
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r6       r22     null:0  0x0            0x04100580           {A@2,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        addc (8|M0)              r15.0<1>:ud   r7.0<1;1,0>:ud    r83.3<0;1,0>:ud  {AccWrEn,Compacted}
        shl (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r12.0<1;1,0>:ud   r83.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r16.1<2>:ud   r8.0<1;0>:ud      r3.0<1;0>:ud      r83.5<0>:ud      {I@2}
        add3 (8|M0)              r8.0<1>:d     r87.0<0;0>:d      r2.0<0;0>:d       r107.0<1>:d     
        shr (8|M0)               r13.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        mov (8|M0)               r29.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$15.dst}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r18.1<2>:ud   r14.0<1;0>:ud     r13.0<1;0>:ud     r83.4<0>:ud      {I@2}
        mov (8|M0)               r18.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r16.0<2>:d    r15.0<1;1,0>:d                  
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r3       r18     null:0  0x0            0x04100580           {A@2,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r52.0<1>:f    r24.0<1;1,0>:f                   {Compacted,$14.dst}
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r24      r16     null:0  0x0            0x04100580           {A@1,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r37.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$2.dst}
        addc (8|M0)              r11.0<1>:ud   r9.0<1;1,0>:ud    r83.2<0;1,0>:ud  {AccWrEn,Compacted,F@1}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r45.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$3.dst}
        addc (8|M0)              r20.0<1>:ud   r12.0<1;1,0>:ud   r83.3<0;1,0>:ud  {AccWrEn,Compacted}
        shr (8|M0)               r6.0<1>:ud    r8.0<1;1,0>:ud    30:w               {F@1}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r16.1<2>:ud   r15.0<1;0>:ud     r6.0<1;0>:ud      r83.4<0>:ud      {I@2}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
        add3 (8|M0)              r22.1<2>:ud   r21.0<1;0>:ud     r13.0<1;0>:ud     r83.5<0>:ud      {I@3}
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r10      r16     null:0  0x0            0x04100580           {A@2,$6} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r22.0<2>:d    r20.0<1;1,0>:d                  
        add3 (8|M0)              r11.0<1>:d    r86.0<0;0>:d      r2.0<0;0>:d       r108.0<1>:d     
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r7       r22     null:0  0x0            0x04100580           {A@2,$7} // wr:2+0, rd:1; load.ugm.d32.a64
        addc (8|M0)              r14.0<1>:ud   r9.0<1;1,0>:ud    r83.3<0;1,0>:ud  {AccWrEn,Compacted}
        shl (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r30.0<1>:f    r3.0<1;1,0>:f                    {Compacted,$4.dst}
        addc (8|M0)              r9.0<1>:ud    r12.0<1;1,0>:ud   r83.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r3.0<1>:d     r86.0<0;0>:d      r2.0<0;0>:d       r107.0<1>:d      {F@1}
        shr (8|M0)               r13.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r18.1<2>:ud   r8.0<1;0>:ud      r6.0<1;0>:ud      r83.5<0>:ud      {I@4}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r8.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r16.1<2>:ud   r15.0<1;0>:ud     r13.0<1;0>:ud     r83.4<0>:ud      {I@2}
        mov (8|M0)               r16.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               r18.0<2>:d    r14.0<1;1,0>:d                  
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r6       r16     null:0  0x0            0x04100580           {A@2,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r53.0<1>:f    r24.0<1;1,0>:f                   {Compacted,$5.dst}
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r24      r18     null:0  0x0            0x04100580           {A@1,$9} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r38.0<1>:f    r10.0<1;1,0>:f                   {Compacted,$6.dst}
        addc (8|M0)              r10.0<1>:ud   r8.0<1;1,0>:ud    r83.2<0;1,0>:ud  {AccWrEn,Compacted,F@1}
        mov (8|M0)               r46.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$7.dst}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shr (8|M0)               r7.0<1>:ud    r3.0<1;1,0>:ud    30:w               {F@1}
        addc (8|M0)              r20.0<1>:ud   r12.0<1;1,0>:ud   r83.3<0;1,0>:ud  {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r18.1<2>:ud   r14.0<1;0>:ud     r7.0<1;0>:ud      r83.4<0>:ud      {I@2}
        mov (8|M0)               r18.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r11      r18     null:0  0x0            0x04100580           {A@2,$10} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r22.1<2>:ud   r21.0<1;0>:ud     r13.0<1;0>:ud     r83.5<0>:ud      {I@1}
        mov (8|M0)               r22.0<2>:d    r20.0<1;1,0>:d                  
        add3 (8|M0)              r10.0<1>:d    r85.0<0;0>:d      r2.0<0;0>:d       r108.0<1>:d     
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r9       r22     null:0  0x0            0x04100580           {A@2,$11} // wr:2+0, rd:1; load.ugm.d32.a64
        addc (8|M0)              r15.0<1>:ud   r8.0<1;1,0>:ud    r83.3<0;1,0>:ud  {AccWrEn,Compacted}
        shl (8|M0)               r12.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r31.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$8.dst}
        addc (8|M0)              r8.0<1>:ud    r12.0<1;1,0>:ud   r83.2<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r6.0<1>:d     r85.0<0;0>:d      r2.0<0;0>:d       r107.0<1>:d      {F@1}
        shr (8|M0)               r13.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r16.1<2>:ud   r3.0<1;0>:ud      r7.0<1;0>:ud      r83.5<0>:ud      {I@4}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r18.1<2>:ud   r14.0<1;0>:ud     r13.0<1;0>:ud     r83.4<0>:ud      {I@2}
        mov (8|M0)               r18.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r16.0<2>:d    r15.0<1;1,0>:d                  
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r3       r18     null:0  0x0            0x04100580           {A@2,$12} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r54.0<1>:f    r24.0<1;1,0>:f                   {Compacted,$9.dst}
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r24      r16     null:0  0x0            0x04100580           {A@1,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r39.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$10.dst}
        addc (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    r83.2<0;1,0>:ud  {AccWrEn,Compacted,F@1}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r47.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$11.dst}
        shr (8|M0)               r9.0<1>:ud    r6.0<1;1,0>:ud    30:w               {F@1}
        addc (8|M0)              r20.0<1>:ud   r12.0<1;1,0>:ud   r83.3<0;1,0>:ud  {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r16.1<2>:ud   r15.0<1;0>:ud     r9.0<1;0>:ud      r83.4<0>:ud      {I@2}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r10      r16     null:0  0x0            0x04100580           {A@2,$14} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r22.1<2>:ud   r21.0<1;0>:ud     r13.0<1;0>:ud     r83.5<0>:ud      {I@1}
        mov (8|M0)               r22.0<2>:d    r20.0<1;1,0>:d                  
        add3 (8|M0)              r11.0<1>:d    r84.0<0;0>:d      r2.0<0;0>:d       r108.0<1>:d     
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r8       r22     null:0  0x0            0x04100580           {A@2,$15} // wr:2+0, rd:1; load.ugm.d32.a64
        addc (8|M0)              r14.0<1>:ud   r7.0<1;1,0>:ud    r83.3<0;1,0>:ud  {AccWrEn,Compacted}
        shl (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r32.0<1>:f    r3.0<1;1,0>:f                    {Compacted,$12.dst}
        add3 (8|M0)              r3.0<1>:d     r84.0<0;0>:d      r2.0<0;0>:d       r107.0<1>:d      {F@1}
        addc (8|M0)              r7.0<1>:ud    r12.0<1;1,0>:ud   r83.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        add3 (8|M0)              r18.1<2>:ud   r6.0<1;0>:ud      r9.0<1;0>:ud      r83.5<0>:ud      {I@3}
        shl (8|M0)               r9.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@3}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r14.0<1;1,0>:d                  
        shr (8|M0)               r13.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        mov (8|M0)               r55.0<1>:f    r24.0<1;1,0>:f                   {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r16.1<2>:ud   r15.0<1;0>:ud     r13.0<1;0>:ud     r83.4<0>:ud      {I@1}
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,F@1}
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r24      r18     null:0  0x0            0x04100580           {$2} // wr:2+0, rd:1; load.ugm.d32.a64
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r6       r16     null:0  0x0            0x04100580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r40.0<1>:f    r10.0<1;1,0>:f                   {Compacted,$14.dst}
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r83.2<0;1,0>:ud  {AccWrEn,Compacted,F@1}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r12.0<1;1,0>:ud   r83.3<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r48.0<1>:f    r8.0<1;1,0>:f                    {Compacted,$15.dst}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shr (8|M0)               r8.0<1>:ud    r3.0<1;1,0>:ud    30:w               {F@1}
        add3 (8|M0)              r22.1<2>:ud   r21.0<1;0>:ud     r13.0<1;0>:ud     r83.5<0>:ud      {I@2}
        mov (8|M0)               r22.0<2>:d    r20.0<1;1,0>:d                  
        addc (8|M0)              r7.0<1>:ud    r9.0<1;1,0>:ud    r83.3<0;1,0>:ud  {AccWrEn,Compacted}
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r2       r22     null:0  0x0            0x04100580           {A@2,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r18.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r83.4<0>:ud      {$2.src}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r18.0<2>:d    r10.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r16.1<2>:ud   r3.0<1;0>:ud      r8.0<1;0>:ud      r83.5<0>:ud      {I@2}
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r11      r18     null:0  0x0            0x04100580           {A@2,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d                   
(W)     shl (1|M0)               r10.0<1>:d    r5.7<0;1,0>:d     2:w               {Compacted}
// Load one dword (two FP16 values) of a token's activations or rounding errors (tokens past m repeat the last).
        send.ugm (8|M0)          r15      r16     null:0  0x0            0x04100580           {A@2,$6} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     shl (1|M0)               r3.0<1>:d     r83.6<0;1,0>:d    1:w               {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r10.0<0;1,0>:ud   r84.3<0;1,0>:ud  {AccWrEn,I@2}
(W)     shr (1|M0)               r10.1<1>:ud   r5.7<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r84.1<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@4}
        mov (8|M0)               r33.0<1>:f    r6.0<1;1,0>:f                    {Compacted,$3.dst}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     add3 (1|M0)              r9.1<1>:ud    r12.0<0;0>:ud     r10.1<0;0>:ud     r84.2<0>:ud      {I@3}
(W)     add (1|M0)               r7.1<1>:ud    r6.0<0;1,0>:ud    r83.7<0;1,0>:ud  {I@2}
        mov (8|M0)               r56.0<1>:f    r24.0<1;1,0>:f                   {Compacted,$2.dst}
        mov (8|M0)               r49.0<1>:f    r2.0<1;1,0>:f                    {Compacted,$4.dst}
        addc (8|M0)              r2.0<1>:ud    r9.0<0;1,0>:ud    r117.0<1;1,0>:ud {AccWrEn,Compacted,F@1}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r41.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$5.dst}
        add3 (8|M0)              r11.0<1>:ud   acc0.0<1;0>:ud    r9.1<0;0>:ud      r116.0<1>:ud     {A@1}
        mov (8|M0)               r57.0<1>:f    r15.0<1;1,0>:f                   {Compacted,$6.dst}
        mov (8|M0)               r14.1<2>:ud   r11.0<1;1,0>:ud                  {A@1}
        mov (8|M0)               r14.0<2>:d    r2.0<1;1,0>:d                   
// Load the row tile's 32 int8 weights of sub-block j, one row per lane (rows past n repeat the last row).
        send.ugm (8|M0)          r16      r14     null:0  0x0            0x04804580           {A@1,$7} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r10.0<4>:ub   r16.1<4;1,0>:ub                  {$7.dst}
        mov (8|M0)               r3.0<4>:ub    r16.2<4;1,0>:ub                 
        mov (8|M0)               r8.0<4>:ub    r17.1<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r16.3<4;1,0>:ub                 
        mov (8|M0)               r12.0<2>:hf   r10.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r59.0<2>:hf   r3.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r2.0<2>:hf    r8.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r10.0<4>:ub   r17.3<4;1,0>:ub                  {F@3}
        mov (8|M0)               r3.0<4>:ub    r18.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r58.0<2>:hf   r16.0<4;1,0>:b                  
        mov (8|M0)               r60.0<2>:hf   r17.0<4;1,0>:b                  
        mov (8|M0)               r11.0<4>:ub   r17.2<4;1,0>:ub                 
        mov (8|M0)               r13.0<2>:hf   r6.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r58.1<2>:uw   r12.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r60.1<2>:uw   r2.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r6.0<2>:hf    r3.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r12.0<2>:hf   r10.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r2.0<4>:ub    r18.3<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r19.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r62.0<2>:hf   r18.0<4;1,0>:b                  
        mov (8|M0)               r61.0<2>:hf   r11.0<4;1,0>:b                  
        mov (8|M0)               r59.1<2>:uw   r13.0<2;1,0>:uw                 
        mov (8|M0)               r8.0<2>:hf    r2.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r62.1<2>:uw   r6.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r61.1<2>:uw   r12.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r13.0<4>:ub   r18.2<4;1,0>:ub                 
        mov (8|M0)               r2.0<4>:ub    r20.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r6.0<2>:hf    r3.0<4;1,0>:b                    {A@4}
        mov (8|M0)               r12.0<4>:ub   r19.2<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r21.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r63.0<2>:hf   r13.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r65.0<2>:hf   r12.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r63.1<2>:uw   r8.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r65.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.0<2>:hf    r2.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r6.0<2>:hf    r3.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r2.0<4>:ub    r21.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r3.0<4>:ub    r22.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r66.0<2>:hf   r20.0<4;1,0>:b                  
        mov (8|M0)               r68.0<2>:hf   r21.0<4;1,0>:b                  
        mov (8|M0)               r13.0<4>:ub   r20.2<4;1,0>:ub                 
        mov (8|M0)               r12.0<4>:ub   r21.2<4;1,0>:ub                 
        mov (8|M0)               r66.1<2>:uw   r8.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r68.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.0<2>:hf    r2.0<4;1,0>:b                    {A@2}
        mov (8|M0)               r6.0<2>:hf    r3.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r2.0<4>:ub    r23.1<4;1,0>:ub                  {F@2}
        addc (8|M0)              r3.0<1>:ud    r7.0<0;1,0>:ud    r115.0<1;1,0>:ud {AccWrEn,Compacted,F@1}
        mov (8|M0)               r67.0<2>:hf   r13.0<4;1,0>:b                  
        mov (8|M0)               r69.0<2>:hf   r12.0<4;1,0>:b                  
        mov (8|M0)               r13.0<4>:ub   r22.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r69.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.0<2>:hf    r2.0<4;1,0>:b                    {A@1}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r71.0<2>:hf   r13.0<4;1,0>:b                  
        mov (8|M0)               r71.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        add3 (8|M0)              r6.0<1>:ud    acc0.0<1;0>:ud    r7.1<0;0>:ud      r114.0<1>:ud    
        addc (8|M0)              r2.0<1>:ud    r9.0<0;1,0>:ud    r113.0<1;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r14.1<2>:ud   r6.0<1;1,0>:ud                   {I@2}
        mov (8|M0)               r14.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r12.0<4>:ub   r23.2<4;1,0>:ub                 
        add3 (8|M0)              r6.0<1>:ud    acc0.0<1;0>:ud    r9.1<0;0>:ud      r112.0<1>:ud    
        mov (8|M0)               r10.0<4>:ub   r19.1<4;1,0>:ub                 
        mov (8|M0)               r73.0<2>:hf   r12.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r12.1<2>:ud   r6.0<1;1,0>:ud                   {A@1}
        mov (8|M0)               r12.0<2>:d    r2.0<1;1,0>:d                   
        mov (8|M0)               r64.0<2>:hf   r19.0<4;1,0>:b                  
        mov (8|M0)               r72.0<2>:hf   r23.0<4;1,0>:b                  
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r72.1<2>:uw   r8.0<2;1,0>:uw                   {F@2}
// Load the row's FP16 scale of sub-block j.
        send.ugm (8|M0)          r8       r14     null:0  0x0            0x04100B80           {A@1,$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r10.0<4>:ub   r20.3<4;1,0>:ub                  {F@1}
// Load the row tile's 32 int8 weights of sub-block j, one row per lane (rows past n repeat the last row).
        send.ugm (8|M0)          r14      r12     null:0  0x0            0x04804580           {A@1,$9} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r64.1<2>:uw   r11.0<2;1,0>:uw                 
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:b                   {I@1}
// DPAS: 8 tokens x 8 rows x values 0-15 of the FP16 activations.
        dpas.8x8 (8|M0)          r74:f         null:f            r58:hf            r26.0:hf         {$10}
        mov (8|M0)               r10.0<4>:ub   r22.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r67.1<2>:uw   r11.0<2;1,0>:uw                 
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:b                   {A@1}
        mov (8|M0)               r10.0<4>:ub   r23.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r70.0<2>:hf   r22.0<4;1,0>:b                  
        mov (8|M0)               r70.1<2>:uw   r11.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:b                   {A@1}
        mov (8|M0)               r73.1<2>:uw   r11.0<2;1,0>:uw                  {F@1}
        sync.nop                             null                             {Compacted,I@1}
// DPAS: values 16-31 of the activations.
        dpas.8x8 (8|M0)          r74:f         r74:f             r66:hf            r34.0:hf         {$10}
// DPAS: values 0-15 of the rounding errors.
        dpas.8x8 (8|M0)          r74:f         r74:f             r58:hf            r42.0:hf         {$10}
// DPAS: values 16-31 of the rounding errors; then sums = fma(product, scale, sums).
        dpas.8x8 (8|M0)          r74:f         r74:f             r66:hf            r50.0:hf         {$10}
        mov (8|M0)               r10.0<1>:uw   r8.0<2;1,0>:uw                   {$8.dst}
        mov (8|M0)               r8.0<4>:ub    r14.1<4;1,0>:ub                  {$9.dst}
        mov (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:hf                  {I@2}
        mov (8|M0)               r3.0<4>:ub    r15.1<4;1,0>:ub                 
        mov (8|M0)               r10.0<2>:hf   r8.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r8.0<4>:ub    r15.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r6.0<4>:ub    r15.2<4;1,0>:ub                 
        mov (8|M0)               r2.0<2>:hf    r3.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r58.0<2>:hf   r14.0<4;1,0>:b                  
        mov (8|M0)               r60.0<2>:hf   r15.0<4;1,0>:b                  
        mad (8|M0)               r109.0<1>:f   r109.0<1;0>:f     acc0.0<1;0>:f     r74.0<1>:f       {Compacted,$10.dst}
        mad (8|M0)               r105.0<1>:f   r105.0<1;0>:f     acc0.0<1;0>:f     r75.0<1>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   r104.0<1;0>:f     acc0.0<1;0>:f     r76.0<1>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     acc0.0<1;0>:f     r77.0<1>:f       {Compacted}
        mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     acc0.0<1;0>:f     r78.0<1>:f       {Compacted}
        mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     acc0.0<1;0>:f     r79.0<1>:f       {Compacted}
        mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     acc0.0<1;0>:f     r80.0<1>:f       {Compacted}
        mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      acc0.0<1;0>:f     r81.0<1>:f       {Compacted}
        mov (8|M0)               r61.0<2>:hf   r6.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r58.1<2>:uw   r10.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r60.1<2>:uw   r2.0<2;1,0>:uw                   {F@7}
        mov (8|M0)               r11.0<4>:ub   r14.3<4;1,0>:ub                 
        mov (8|M0)               r61.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r10.0<4>:ub   r16.1<4;1,0>:ub                 
        mov (8|M0)               r2.0<4>:ub    r16.3<4;1,0>:ub                 
        mov (8|M0)               r9.0<4>:ub    r17.2<4;1,0>:ub                 
        mov (8|M0)               r12.0<4>:ub   r16.2<4;1,0>:ub                 
        mov (8|M0)               r23.0<2>:hf   r11.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r3.0<2>:hf    r2.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r65.0<2>:hf   r9.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:b                  
        mov (8|M0)               r2.0<4>:ub    r18.1<4;1,0>:ub                  {F@3}
        mov (8|M0)               r9.0<4>:ub    r19.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r10.0<4>:ub   r17.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r62.0<2>:hf   r16.0<4;1,0>:b                  
        mov (8|M0)               r63.0<2>:hf   r12.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r62.1<2>:uw   r11.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r63.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:b                   {A@2}
        mov (8|M0)               r3.0<2>:hf    r2.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:b                   
        mov (8|M0)               r2.0<4>:ub    r19.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r9.0<4>:ub    r20.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r66.0<2>:hf   r18.0<4;1,0>:b                  
        mov (8|M0)               r68.0<2>:hf   r19.0<4;1,0>:b                  
        mov (8|M0)               r65.1<2>:uw   r11.0<2;1,0>:uw                 
        mov (8|M0)               r66.1<2>:uw   r3.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r68.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r11.0<4>:ub   r19.2<4;1,0>:ub                 
        mov (8|M0)               r3.0<2>:hf    r2.0<4;1,0>:b                    {A@3}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r2.0<4>:ub    r21.1<4;1,0>:ub                  {F@2}
        addc (8|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r111.0<1;1,0>:ud {AccWrEn,Compacted,F@1}
        mov (8|M0)               r12.0<4>:ub   r18.2<4;1,0>:ub                 
        mov (8|M0)               r69.0<2>:hf   r11.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r69.1<2>:uw   r3.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r3.0<2>:hf    r2.0<4;1,0>:b                    {A@1}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r72.0<2>:hf   r21.0<4;1,0>:b                  
        mov (8|M0)               r67.0<2>:hf   r12.0<4;1,0>:b                  
        mov (8|M0)               r72.1<2>:uw   r3.0<2;1,0>:uw                   {A@2}
        mov (8|M0)               r12.0<4>:ub   r20.2<4;1,0>:ub                  {F@1}
        add3 (8|M0)              r3.0<1>:ud    acc0.0<1;0>:ud    r7.1<0;0>:ud      r110.0<1>:ud    
        mov (8|M0)               r71.0<2>:hf   r12.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r12.1<2>:ud   r3.0<1;1,0>:ud                   {A@1}
        mov (8|M0)               r12.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               r71.1<2>:uw   r10.0<2;1,0>:uw                 
// Load the row's FP16 scale of sub-block j.
        send.ugm (8|M0)          r10      r12     null:0  0x0            0x04100B80           {A@1,$11} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r6.0<4>:ub    r17.1<4;1,0>:ub                 
        mov (8|M0)               r22.0<4>:ub   r14.2<4;1,0>:ub                 
        mov (8|M0)               r8.0<2>:hf    r6.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r64.0<2>:hf   r17.0<4;1,0>:b                  
        mov (8|M0)               r59.0<2>:hf   r22.0<4;1,0>:b                   {I@1}
        mov (8|M0)               r64.1<2>:uw   r8.0<2;1,0>:uw                   {A@2}
        mov (8|M0)               r59.1<2>:uw   r23.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r6.0<4>:ub    r18.3<4;1,0>:ub                 
        sync.nop                             null                             {Compacted,I@2}
// DPAS: 8 tokens x 8 rows x values 0-15 of the FP16 activations.
        dpas.8x8 (8|M0)          r74:f         null:f            r58:hf            r26.0:hf         {$12}
        mov (8|M0)               r8.0<2>:hf    r6.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r6.0<4>:ub    r20.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r67.1<2>:uw   r8.0<2;1,0>:uw                  
        mov (8|M0)               r8.0<2>:hf    r6.0<4;1,0>:b                    {A@1}
        mov (8|M0)               r6.0<4>:ub    r21.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r70.0<2>:hf   r20.0<4;1,0>:b                  
        mov (8|M0)               r11.0<4>:ub   r21.2<4;1,0>:ub                 
        mov (8|M0)               r70.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.0<2>:hf    r6.0<4;1,0>:b                    {A@1}
        mov (8|M0)               r73.0<2>:hf   r11.0<4;1,0>:b                  
        mov (8|M0)               r73.1<2>:uw   r8.0<2;1,0>:uw                   {A@1}
        sync.nop                             null                             {Compacted,I@1}
// DPAS: values 16-31 of the activations.
        dpas.8x8 (8|M0)          r74:f         r74:f             r66:hf            r34.0:hf         {$12}
// DPAS: values 0-15 of the rounding errors.
        dpas.8x8 (8|M0)          r74:f         r74:f             r58:hf            r42.0:hf         {$12}
// DPAS: values 16-31 of the rounding errors; then sums = fma(product, scale, sums).
        dpas.8x8 (8|M0)          r74:f         r74:f             r66:hf            r50.0:hf         {$12}
        mov (8|M0)               r6.0<1>:uw    r10.0<2;1,0>:uw                  {$11.dst}
        mov (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:hf                   {I@1}
        mad (8|M0)               r106.0<1>:f   r106.0<1;0>:f     acc0.0<1;0>:f     r74.0<1>:f       {Compacted,$12.dst}
        mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      acc0.0<1;0>:f     r75.0<1>:f       {Compacted}
        mad (8|M0)               r97.0<1>:f    r97.0<1;0>:f      acc0.0<1;0>:f     r76.0<1>:f       {Compacted}
        mad (8|M0)               r96.0<1>:f    r96.0<1;0>:f      acc0.0<1;0>:f     r77.0<1>:f       {Compacted}
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      acc0.0<1;0>:f     r78.0<1>:f       {Compacted}
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      acc0.0<1;0>:f     r79.0<1>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      acc0.0<1;0>:f     r80.0<1>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      acc0.0<1;0>:f     r81.0<1>:f       {Compacted}
// Next sub-block (j + 8).
(~f1.0) goto (8|M0)                          L7952                  L7952                
L7920:
(W)     mov (1|M0)               r83.6<1>:d    r5.2<0;1,0>:d                   
(W)     jmpi                                 L1696                                
L7952:
        join (8|M0)                          L8160                                
L7968:
        mov (8|M0)               r34.0<1>:ud   r109.0<1;1,0>:ud                
        mov (8|M0)               r35.0<1>:ud   r105.0<1;1,0>:ud                
        mov (8|M0)               r36.0<1>:ud   r104.0<1;1,0>:ud                
        mov (8|M0)               r37.0<1>:ud   r103.0<1;1,0>:ud                
        mov (8|M0)               r38.0<1>:ud   r102.0<1;1,0>:ud                
        mov (8|M0)               r39.0<1>:ud   r101.0<1;1,0>:ud                
        mov (8|M0)               r40.0<1>:ud   r100.0<1;1,0>:ud                
        mov (8|M0)               r41.0<1>:ud   r99.0<1;1,0>:ud                 
        mov (8|M0)               r26.0<1>:f    r106.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r27.0<1>:f    r98.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r28.0<1>:f    r97.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r29.0<1>:f    r96.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r30.0<1>:f    r95.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r31.0<1>:f    r94.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r32.0<1>:f    r93.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r33.0<1>:f    r92.0<1;1,0>:f                   {Compacted,F@7}
L8160:
        join (8|M0)                          L8176                                
L8176:
(W)     shl (1|M0)               r2.0<1>:d     r84.5<0;1,0>:d    9:w               {Compacted,$0.dst}
        shl (8|M0)               r6.0<1>:w     r118.0<1;1,0>:w   5:w              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     268435456:d               {I@2}
        add (8|M0)               r7.0<1>:d     r3.0<0;1,0>:d     r6.0<1;1,0>:uw   {I@1}
        add3 (8|M0)              r8.0<1>:d     r3.0<0;0>:d       r6.0<1;0>:uw      256:w              
// Store this subgroup's partial sums of the two row tiles to SLM (lane l: row l, tokens 0-7).
        send.slm (8|M0)          null     r7      r34:8   0x0            0x02004504           {A@2,$13} // wr:1+8, rd:0; store.slm.d32x8.a32
// Store this subgroup's partial sums of the two row tiles to SLM (lane l: row l, tokens 0-7).
        send.slm (8|M0)          null     r8      r26:8   0x0            0x02004504           {A@1,$14} // wr:1+8, rd:0; store.slm.d32x8.a32
// SLM fence and barrier: every subgroup's partials are written before any is read.
(W)     send.slm (1|M0)          r9       r82     null:0  0x0            0x0210001F           {$15} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r10.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r10.10<1>:ub  r82.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r9.0<1;1,0>:ud                   {$15.dst}
(W)     send.gtwy (1|M0)         null     r10     null:0  0x0            0x02000004           {A@2,$0} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        mov (8|M0)               r11.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r5.7<1>:d     7:w                              
        and (8|M0)               r2.0<1>:d     r11.0<1;1,0>:d    7:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r11.0<1;0>:ud     r5.7<0;0>:ud      r83.0<0>:ud      {I@2} // s0&s1|s2
        shr (8|M0)               r124.0<1>:ud  r11.0<1;1,0>:ud   3:w              
        mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    r5.8<0;1,0>:uw   {I@2}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r84.6<0;1,0>:ud   r2.0<1;1,0>:ud  
        mach (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    r5.4<0;1,0>:ud   {AccWrEn,Compacted,$13.src}
        add (8|M0)               r122.0<1>:d   r84.4<0;1,0>:d    r124.0<1;1,0>:d  {Compacted,I@4}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        shl (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted,I@3}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r122.0<1;1,0>:ud  r5.4<0;1,0>:ud   {I@3}
        sync.nop                             null                             {Compacted,$14.src}
        shl (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@3}
        shr (8|M0)               r9.0<1>:ud    r6.0<1;1,0>:ud    30:w              
        addc (8|M0)              r125.0<1>:ud  r8.0<1;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        or (8|M0)                r10.0<1>:d    r10.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r84.1<1>:f    0xB5BFBE8E:f                              
(W)     mov (1|M0)               r84.0<1>:f    0xBF317200:f                              
        shl (8|M0)               r118.0<1>:d   r11.0<1;1,0>:d    2:w               {Compacted}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r84.6<0;1,0>:ud   r2.0<1;1,0>:ud  
        add3 (8|M0)              r123.0<1>:ud  acc0.0<1;0>:ud    r10.0<1;0>:ud     r5.1<0>:ud       {I@3}
// Skip a row past n or a token past m.
(~f0.1) goto (8|M0)                          L9608                  L9608                
L8672:
        or (8|M0)                r2.0<1>:d     r118.0<1;1,0>:d   268435456:d               {I@4}
        add (8|M0)               r6.0<1>:d     r118.0<1;1,0>:d   268435968:d              
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32.a32
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r7       r6      null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r8.0<1>:d     r118.0<1;1,0>:d   268436480:d              
        add (8|M0)               r10.0<1>:d    r118.0<1;1,0>:d   268436992:d              
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r9       r8      null:0  0x0            0x02100500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32.a32
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r11      r10     null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r13.0<1>:d    r118.0<1;1,0>:d   268437504:d              
        add (8|M0)               r15.0<1>:d    r118.0<1;1,0>:d   268438016:d              
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r14      r13     null:0  0x0            0x02100500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,I@1}
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r2       r15     null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r16.0<1>:d    r118.0<1;1,0>:d   268438528:d              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,I@1}
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r6       r16     null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r17.0<1>:d    r118.0<1;1,0>:d   268439040:d              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,I@1}
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r8       r17     null:0  0x0            0x02100500           {$8} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$5.dst}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r122.0<1;1,0>:ud  r5.5<0;1,0>:ud  
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$6.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,$7.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$8.dst}
        mul (8|M0)               r120.0<1>:f   acc0.0<1;1,0>:f   r5.6<0;1,0>:f    {Compacted}
// v = total * scale; rows at or past rank skip the SiLU.
(~f0.1) goto (8|M0)                          L9480                  L9480                
// SiLU: v / (1 + exp(-v)), exp and the division to full precision.
L9056:
        mul (8|M0)               acc0.0<1>:f   r120.0<1;1,0>:f   -1.442695e+00:f               {F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r120.0<1;1,0>:f   105.0:f              
        rndz (8|M0)              r3.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r120.0<1;1,0>:f   -105.0:f              
        mad (8|M0)               acc0.0<1>:f   -r120.0<1;0>:f    r3.0<1;0>:f       r84.0<0>:f       {Compacted,F@2}
        math.exp (8|M0)          r8.0<1>:f     r3.0<1;1,0>:f                    {$9}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r84.1<0>:f       {Compacted}
(W)     mov (1|M0)               r5.7<1>:f     0x4F800000:f                               {Compacted}
        mul (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r9.0<1>:f     r7.0<1;1,0>:f                    {@1,$10}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,$9.dst}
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
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$11}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r120.0<1;1,0>:f  {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r120.0<1;1,0>:f   r10.0<1;1,0>:f   {I@1}
(~f1.1) sel (8|M0)               r120.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L9480:
        join (8|M0)                          L9608                                
L9496:
        shl (8|M0)               r2.0<1>:d     r122.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r122.0<1;1,0>:ud  30:w               {F@4}
        addc (8|M0)              r6.0<1>:ud    r125.0<1;1,0>:ud  r2.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r123.0<1;0>:ud    r3.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store y[token * n + row].
        send.ugm (8|M0)          null     r10     r120:1  0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
L9608:
        join (8|M0)                          L9624                                
L9624:
        add3 (8|M0)              r121.0<1>:d   r84.4<0;0>:d      r124.0<1;0>:d     8:w              
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r121.0<1;1,0>:ud  r5.4<0;1,0>:ud   {I@1}
(f0.0)  sel (8|M0)               r6.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        and (8|M0)    (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r6.0<1;1,0>:uw   {I@1}
// Skip a row past n or a token past m.
(~f1.0) goto (8|M0)                          L10672                  L10672                
L9736:
        add (8|M0)               r2.0<1>:d     r118.0<1;1,0>:d   268435712:d              
        add (8|M0)               r6.0<1>:d     r118.0<1;1,0>:d   268436224:d              
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32.a32
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r7       r6      null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r8.0<1>:d     r118.0<1;1,0>:d   268436736:d              
        add (8|M0)               r10.0<1>:d    r118.0<1;1,0>:d   268437248:d               {$12.src}
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r9       r8      null:0  0x0            0x02100500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32.a32
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r11      r10     null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r13.0<1>:d    r118.0<1;1,0>:d   268437760:d              
        add (8|M0)               r15.0<1>:d    r118.0<1;1,0>:d   268438272:d              
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r14      r13     null:0  0x0            0x02100500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$14.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,I@1}
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r2       r15     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r16.0<1>:d    r118.0<1;1,0>:d   268438784:d              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,I@1}
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r6       r16     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r17.0<1>:d    r118.0<1;1,0>:d   268439296:d              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,I@1}
// Load one subgroup's partial of this row and token (added in subgroup order).
        send.slm (8|M0)          r8       r17     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$1.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r121.0<1;1,0>:ud  r5.5<0;1,0>:ud  
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$2.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,$3.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               r119.0<1>:f   acc0.0<1;1,0>:f   r5.6<0;1,0>:f    {Compacted}
// v = total * scale; rows at or past rank skip the SiLU.
(~f0.0) goto (8|M0)                          L10544                  L10544                
// SiLU: v / (1 + exp(-v)), exp and the division to full precision.
L10120:
        mul (8|M0)               acc0.0<1>:f   r119.0<1;1,0>:f   -1.442695e+00:f               {F@1}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r119.0<1;1,0>:f   105.0:f              
        rndz (8|M0)              r3.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r119.0<1;1,0>:f   -105.0:f              
        mad (8|M0)               acc0.0<1>:f   -r119.0<1;0>:f    r3.0<1;0>:f       r84.0<0>:f       {Compacted,F@2}
        math.exp (8|M0)          r8.0<1>:f     r3.0<1;1,0>:f                    {$5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r84.1<0>:f       {Compacted}
(W)     mov (1|M0)               r5.7<1>:f     0x4F800000:f                               {Compacted}
        mul (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r9.0<1>:f     r7.0<1;1,0>:f                    {@1,$6}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,$5.dst}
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
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {@1,$7}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r7.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r119.0<1;1,0>:f  {Compacted,$7.dst}
        or (8|M0)     (ne)f0.1   null<1>:uw    r8.0<1;1,0>:uw    r9.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r119.0<1;1,0>:f   r10.0<1;1,0>:f   {I@1}
(~f0.0) sel (8|M0)               r119.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L10544:
        join (8|M0)                          L10672                                
L10560:
        shl (8|M0)               r2.0<1>:d     r121.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r121.0<1;1,0>:ud  30:w               {F@4}
        addc (8|M0)              r6.0<1>:ud    r125.0<1;1,0>:ud  r2.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r123.0<1;0>:ud    r3.0<1>:ud       {I@3}
        mov (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// Store y[token * n + row].
        send.ugm (8|M0)          null     r10     r119:1  0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
L10672:
        join (8|M0)                          L10688                                
L10688:
(W)     mov (8|M0)               r127.0<1>:f   r82.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L10712:
(W)     mov (16|M0)              null<1>:ud    0xF7A4CFC3:ud                             
(W)     mov (16|M0)              null<1>:ud    0x5BFED915:ud                             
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
