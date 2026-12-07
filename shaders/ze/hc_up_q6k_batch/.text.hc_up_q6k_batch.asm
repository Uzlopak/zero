// hc_up_q6k_batch(x, weights, y, m, n, xstride, ystride): hc_up_q6k over a batch, bit-identical. SIMD16; 16
// rows and eight tokens per thread: a row is decoded once and used for the eight. Baseline hc_up_q6k_batch.cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// Load the arguments.
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r82.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.5<1>:d     r82.6<0;1,0>:d    3:w               {A@1}
(W)     shl (1|M0)               r2.3<1>:d     r82.1<0;1,0>:d    7:w              
(W)     shl (1|M0)               r2.2<1>:d     r82.8<0;1,0>:ub   4:w              
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r2.5<0;1,0>:ud    r1.6<0;1,0>:ud   {I@3}
(W)     add (1|M0)               r89.1<1>:d    r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@2}
(W&f0.1) cmp (16|M0)  (lt)f0.1   null<1>:d     r89.1<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f0.1) goto (16|M0)                         L4928                  L4928                
L240:
(W)     mov (8|M0)               r88.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r89.0<1>:hf   0.0:hf                             
(W)     add (8|M0)               r88.8<1>:w    r88.0<1;1,0>:w    8:w               {I@1}
(W)     add (1|M0)               r2.2<1>:d     r1.6<0;1,0>:d     -r2.5<0;1,0>:d  
        mov (16|M0)              r6.0<1>:d     r88.0<1;1,0>:uw                  {I@2}
        shr (16|M0)              r12.0<1>:ud   r6.0<1;1,0>:ud    3:w               {I@1}
        shl (16|M0)              r4.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted}
        shl (16|M0)              r24.0<1>:d    r12.0<1;1,0>:d    1:w               {Compacted,I@2}
        and (16|M0)              r10.0<1>:d    r4.0<1;1,0>:d     28:w               {Compacted,I@2}
        shr (16|M0)              r8.0<1>:ud    r10.0<1;1,0>:ud   4:w               {I@1}
        add (16|M0)              r4.0<1>:d     r24.0<1;1,0>:d    12:w               {Compacted}
        shl (16|M0)              r56.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
        shr (16|M0)              r54.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        or (16|M0)               r90.0<1>:d    r4.0<1;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@3}
        addc (8|M0)              r52.0<1>:ud   r56.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted,I@3}
        shl (16|M0)              r4.0<1>:d     r12.0<1;1,0>:d    5:w               {Compacted}
        add3 (8|M0)              r50.0<1>:ud   acc0.0<1;0>:ud    r89.0<0;0>:uw     r54.0<1>:ud      {A@1}
        shl (16|M0)              r60.0<1>:d    r4.0<1;1,0>:d     2:w               {Compacted,I@2}
        addc (8|M8)              r53.0<1>:ud   r57.0<1;1,0>:ud   0x100:ud              {AccWrEn}
        shr (16|M0)              r58.0<1>:ud   r4.0<1;1,0>:ud    30:w              
        add3 (8|M8)              r51.0<1>:ud   acc0.0<1;0>:ud    r89.0<0;0>:uw     r55.0<1>:ud     
        addc (8|M0)              r48.0<1>:ud   r60.0<1;1,0>:ud   0x200:ud              {AccWrEn,Compacted,I@4}
(W)     mov (1|M0)               r2.3<1>:d     7:w                              
(W)     sel (1|M0)    (lt)f0.0   r83.2<1>:ud   r2.2<0;1,0>:ud    0x8:uw             
        add (16|M0)              r26.0<1>:d    r24.0<1;1,0>:d    4:w               {Compacted}
(W)     mov (1|M0)               r2.2<1>:d     8:w                              
        add3 (8|M0)              r46.0<1>:ud   acc0.0<1;0>:ud    r89.0<0;0>:uw     r58.0<1>:ud      {I@7}
        addc (8|M8)              r49.0<1>:ud   r61.0<1;1,0>:ud   0x200:ud              {AccWrEn}
        and (16|M0)              r100.0<1>:d   r6.0<1;1,0>:d     7:w               {Compacted}
        or (16|M0)               r98.0<1>:d    r8.0<1;1,0>:d     r24.0<1;1,0>:d   {Compacted}
        or (16|M0)               r96.0<1>:d    r8.0<1;1,0>:d     r26.0<1;1,0>:d   {Compacted,I@6}
        bfn.0xF8 (16|M0)         r94.0<1>:ud   r6.0<1;0>:ud      r2.3<0;0>:ud      r2.2<0>:ud       {I@6} // s0&s1|s2
        bfn.0xFE (16|M0)         r92.0<1>:ud   r24.0<1;0>:ud     r8.0<1;0>:ud      r2.2<0>:ud       // s0|s1|s2
(W)     add (1|M0)               r89.5<1>:d    r1.7<0;1,0>:d     -1:w              
(W)     mov (1|M0)               r83.6<1>:d    r1.4<0;1,0>:d                   
(W)     mov (1|M0)               r83.5<1>:f    r1.5<0;1,0>:f                   
(W)     mov (1|M0)               r89.4<1>:d    r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r89.3<1>:f    r1.3<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r83.4<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r83.3<1>:d    r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r89.2<1>:d    48:w                              
(W)     mov (1|M0)               r2.4<1>:d     15:w                              
(W)     mov (1|M0)               r83.1<1>:d    0:w                              
(W)     add (1|M0)               r83.7<1>:d    r83.2<0;1,0>:d    -1:w              
        add3 (8|M8)              r47.0<1>:ud   acc0.0<1;0>:ud    r89.0<0;0>:uw     r59.0<1>:ud     
// Loop over the 16 rows.
L840:
(W)     or (1|M0)                r2.3<1>:d     r89.1<0;1,0>:d    r83.1<0;1,0>:d   {I@3}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r2.3<0;1,0>:ud    r89.5<0;1,0>:ud  {I@2}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r88.0<1;1,0>:w    0:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    0xD4:uw              {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    0xD4:ud              {AccWrEn,$1.src}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r2.3<0;1,0>:ud    r1.7<0;1,0>:ud  
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.6<1>:hf    0x1:hf                              {I@2}
(W)     addc (1|M0)              r89.0<1>:ud   r3.0<0;1,0>:ud    r89.4<0;1,0>:ud  {AccWrEn,I@1}
        shl (16|M0)              r3.0<1>:uw    r100.0<2;1,0>:uw  0x2:uw              {Compacted}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r89.0<0;1,0>:ud   0xD0:ud              {AccWrEn,I@3}
(W)     add3 (1|M0)              r4.4<1>:ud    r5.0<0;0>:ud      r4.0<0;0>:ud      r89.3<0>:ud      {A@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r89.0<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     add (1|M0)               r4.1<2>:ud    r7.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.6<2>:d     r6.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r2.7<2>:ud    r4.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r4.2<2>:d     r89.0<0;1,0>:d                  
(W)     mov (2|M0)               r7.0<1>:ud    r2.6<1;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r4.3<2>:d     r4.4<0;1,0>:d                   
// Block read: the row's 16 top-bit words.
(W)     send.ugm (1|M0)          r102     r7      null:0  0x0            0x0220D580           {A@2,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     addc (1|M0)              r5.0<1>:ud    r89.0<0;1,0>:ud   0xC0:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<2>:f     r8.0<0;1,0>:f                    {Compacted}
(W)     mov (2|M0)               r9.0<1>:ud    r4.2<1;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r89.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// Load the row's f16 block scale d.
(W)     send.ugm (1|M0)          r36      r4      null:0  0x0            0x04100B80           {A@1,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (16|M0)              a0.0<1>:uw    r3.0<1;1,0>:uw    0xCC0:uw              {A@1}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r8.1<2>:ud    r89.0<0;1,0>:ud   r4.4<0;1,0>:ud   {I@2}
        sync.nop                             null                             {Compacted,$3.src}
// Block read: the row's 32 low-nibble words.
(W)     send.ugm (1|M0)          r3       r9      null:0  0x0            0x0240E580           {A@1,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
// One load of the row's 16 int8 scales.
(W)     send.ugm (1|M0)          r76      r8      null:0  0x0            0x0210B580           {$5} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     addc (1|M0)              r89.0<1>:ud   r89.1<0;1,0>:ud   r83.1<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r2.6<1>:f     0.0:f                               {Compacted}
        mov (16|M0)              r12.0<1>:d    r[a0.0]<1,0>:d                   {$2.dst}
        shr (16|M0)              r28.0<1>:ud   r12.0<1;1,0>:ud   24:w               {I@1}
        shr (16|M0)              r14.0<1>:ud   r28.0<1;1,0>:ud   r24.0<1;1,0>:d   {I@1}
        shl (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    4:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$5.src}
        shr (16|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    24:w               {$4.dst}
        and (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    48:w               {Compacted,I@2}
        shr (16|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   16:w              
        bfn.0xF8 (16|M0)         r14.0<1>:ud   r8.0<1;0>:ud      r2.4<0;0>:ud      r14.0<1>:ud      {I@2} // s0&s1|s2
        shr (16|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   8:w              
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        shr (16|M0)              r30.0<1>:ud   r16.0<1;1,0>:ud   r24.0<1;1,0>:d   {I@4}
        add (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    -32:w               {Compacted,I@4}
        add (16|M0)              a0.0<1>:uw    r98.0<2;1,0>:uw   0x980:uw              {A@1}
        shr (16|M0)              r34.0<1>:ud   r12.0<1;1,0>:ud   r24.0<1;1,0>:d  
        shr (16|M0)              r32.0<1>:ud   r10.0<1;1,0>:ud   r24.0<1;1,0>:d   {I@6}
        shl (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    4:w               {Compacted,I@5}
        mov (16|M0)              r78.0<1>:f    r14.0<1;1,0>:d                   {Compacted,I@5}
        shr (16|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   r26.0<1;1,0>:d   {F@1}
        shr (16|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r26.0<1;1,0>:d  
        shr (16|M0)              r10.0<1>:ud   r16.0<1;1,0>:ud   r26.0<1;1,0>:d  
        shr (16|M0)              r18.0<1>:ud   r3.0<1;1,0>:ud    16:w              
        mov (16|M0)              r7.0<1>:b     r[a0.0]<1,0>:b                   {$5.dst}
        and (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    48:w               {Compacted,I@6}
        shr (16|M0)              r16.0<1>:ud   r28.0<1;1,0>:ud   r26.0<1;1,0>:d  
        shl (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,I@5}
        shr (16|M0)              r8.0<1>:ud    r3.0<1;1,0>:ud    20:w              
        bfn.0xF8 (16|M0)         r30.0<1>:ud   r18.0<1;0>:ud     r2.4<0;0>:ud      r30.0<1>:ud      {I@4} // s0&s1|s2
        shl (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    4:w               {Compacted,I@4}
        and (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    48:w               {Compacted,I@4}
        shr (16|M0)              r18.0<1>:ud   r3.0<1;1,0>:ud    28:w              
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        bfn.0xF8 (16|M0)         r10.0<1>:ud   r8.0<1;0>:ud      r2.4<0;0>:ud      r10.0<1>:ud      {I@3} // s0&s1|s2
        add (16|M0)              a0.0<1>:uw    r96.0<2;1,0>:uw   0x980:uw              {A@1}
        bfn.0xEA (16|M0)         r8.0<1>:ud    r18.0<1;0>:ud     r16.0<1;0>:ud     r89.2<0>:ud      {I@4} // s0|s1&s2
        shl (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    4:w               {Compacted}
        shl (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted}
        add (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     -32:w               {Compacted,I@3}
        shr (16|M0)              r20.0<1>:ud   r3.0<1;1,0>:ud    8:w              
        and (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    48:w               {Compacted,I@4}
        and (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    48:w               {Compacted,I@4}
        mov (16|M0)              r66.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@4}
        mov (16|M0)              r8.0<1>:b     r[a0.0]<1,0>:b                   {F@1}
        shr (16|M0)              r22.0<1>:ud   r3.0<1;1,0>:ud    4:w              
        bfn.0xF8 (16|M0)         r34.0<1>:ud   r3.0<1;0>:ud      r2.4<0;0>:ud      r34.0<1>:ud      {I@4} // s0&s1|s2
        bfn.0xF8 (16|M0)         r32.0<1>:ud   r20.0<1;0>:ud     r2.4<0;0>:ud      r32.0<1>:ud      {I@4} // s0&s1|s2
        shr (16|M0)              r20.0<1>:ud   r3.0<1;1,0>:ud    12:w              
        mov (16|M0)              r3.0<4>:ub    r7.0<1;1,0>:ub                  
        shl (16|M0)              r7.0<1>:uw    r94.0<2;1,0>:uw   0x2:uw              {Compacted}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        add (16|M0)              a0.0<1>:uw    r7.0<1;1,0>:uw    0xCC0:uw              {A@1}
        shl (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    4:w               {Compacted}
        shl (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted}
        mov (16|M0)              r28.0<1>:d    r[a0.0]<1,0>:d                  
        mov (16|M0)              r16.0<1>:f    r3.0<4;1,0>:b                   
        and (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    48:w               {Compacted,I@3}
        and (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@3}
        mov (16|M0)              r3.0<4>:ub    r8.0<1;1,0>:ub                   {F@1}
(W)     mov (1|M0)               r2.2<1>:f     r36.0<0;1,0>:hf                  {$3.dst}
        add (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    -32:w               {Compacted}
        add (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    -32:w               {Compacted}
        add (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    -32:w               {Compacted}
        shr (16|M0)              r18.0<1>:ud   r28.0<1;1,0>:ud   24:w               {I@7}
        bfn.0xF8 (16|M0)         r14.0<1>:ud   r22.0<1;0>:ud     r2.4<0;0>:ud      r14.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (16|M0)         r12.0<1>:ud   r20.0<1;0>:ud     r2.4<0;0>:ud      r12.0<1>:ud      {I@7} // s0&s1|s2
        mov (16|M0)              r8.0<1>:f     r3.0<4;1,0>:b                    {I@7}
        shr (16|M0)              r22.0<1>:ud   r28.0<1;1,0>:ud   8:w              
        shr (16|M0)              r20.0<1>:ud   r28.0<1;1,0>:ud   16:w              
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        mov (16|M0)              r80.0<1>:f    r30.0<1;1,0>:d                   {Compacted,I@7}
        mov (16|M0)              r86.0<1>:f    r34.0<1;1,0>:d                   {Compacted,I@7}
        mov (16|M0)              r84.0<1>:f    r32.0<1;1,0>:d                   {Compacted,I@7}
        mul (16|M0)              r64.0<1>:f    r2.2<0;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@4}
        add (16|M0)              a0.0<1>:uw    r92.0<2;1,0>:uw   0x980:uw              {A@1}
        shr (16|M0)              r30.0<1>:ud   r20.0<1;1,0>:ud   r24.0<1;1,0>:d   {A@3}
        shr (16|M0)              r34.0<1>:ud   r28.0<1;1,0>:ud   r24.0<1;1,0>:d   {F@3}
        shr (16|M0)              r32.0<1>:ud   r22.0<1;1,0>:ud   r24.0<1;1,0>:d   {F@2}
        shr (16|M0)              r8.0<1>:ud    r18.0<1;1,0>:ud   r24.0<1;1,0>:d   {F@1}
        add (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    -32:w               {Compacted}
        add (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    -32:w               {Compacted}
        add (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted}
        shl (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    4:w               {Compacted,I@7}
        shl (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    4:w               {Compacted,I@7}
        shl (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted,I@7}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@7}
        mov (16|M0)              r3.0<1>:b     r[a0.0]<1,0>:b                  
        mov (16|M0)              r68.0<1>:f    r10.0<1;1,0>:d                   {Compacted,I@7}
        mov (16|M0)              r72.0<1>:f    r14.0<1;1,0>:d                   {Compacted,I@7}
        mov (16|M0)              r70.0<1>:f    r12.0<1;1,0>:d                   {Compacted,I@6}
        and (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    48:w               {Compacted,I@5}
        and (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    48:w               {Compacted,I@5}
        and (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    48:w               {Compacted,I@5}
        and (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@5}
        shr (16|M0)              r10.0<1>:ud   r5.0<1;1,0>:ud    24:w               {F@3}
        shr (16|M0)              r14.0<1>:ud   r5.0<1;1,0>:ud    8:w               {F@2}
        shr (16|M0)              r12.0<1>:ud   r5.0<1;1,0>:ud    16:w               {F@1}
        mul (16|M0)              r74.0<1>:f    r2.2<0;1,0>:f     r16.0<1;1,0>:f   {Compacted}
        bfn.0xF8 (16|M0)         r34.0<1>:ud   r5.0<1;0>:ud      r2.4<0;0>:ud      r34.0<1>:ud      {I@6} // s0&s1|s2
        bfn.0xF8 (16|M0)         r8.0<1>:ud    r10.0<1;0>:ud     r2.4<0;0>:ud      r8.0<1>:ud       {I@4} // s0&s1|s2
        bfn.0xF8 (16|M0)         r32.0<1>:ud   r14.0<1;0>:ud     r2.4<0;0>:ud      r32.0<1>:ud      {I@4} // s0&s1|s2
        bfn.0xF8 (16|M0)         r30.0<1>:ud   r12.0<1;0>:ud     r2.4<0;0>:ud      r30.0<1>:ud      {I@4} // s0&s1|s2
        shr (16|M0)              r16.0<1>:ud   r5.0<1;1,0>:ud    4:w               {F@1}
        shr (16|M0)              r10.0<1>:ud   r5.0<1;1,0>:ud    28:w              
        shr (16|M0)              r14.0<1>:ud   r5.0<1;1,0>:ud    12:w              
        shr (16|M0)              r12.0<1>:ud   r5.0<1;1,0>:ud    20:w              
        shr (16|M0)              r6.0<1>:ud    r22.0<1;1,0>:ud   r26.0<1;1,0>:d  
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@2}
        add (16|M0)              a0.0<1>:uw    r90.0<2;1,0>:uw   0x980:uw              {A@1}
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r14.0<1;0>:ud     r2.4<0;0>:ud      r6.0<1>:ud       {I@1} // s0&s1|s2
        mov (16|M0)              r14.0<4>:ub   r3.0<1;1,0>:ub                  
        mov (16|M0)              r3.0<1>:b     r[a0.0]<1,0>:b                  
        add (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     -32:w               {Compacted}
        shr (16|M0)              r4.0<1>:ud    r20.0<1;1,0>:ud   r26.0<1;1,0>:d  
        mov (16|M0)              r40.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@2}
        shl (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r28.0<1;1,0>:ud   r26.0<1;1,0>:d   {F@1}
        shr (16|M0)              r20.0<1>:ud   r18.0<1;1,0>:ud   r26.0<1;1,0>:d  
        and (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@3}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@3}
        add (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    -32:w               {Compacted}
        add (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     -32:w               {Compacted}
        shl (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,I@5}
        bfn.0xF8 (16|M0)         r4.0<1>:ud    r12.0<1;0>:ud     r2.4<0;0>:ud      r4.0<1>:ud       {I@5} // s0&s1|s2
        and (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     48:w               {Compacted,I@5}
        add (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    -32:w               {Compacted}
        mov (16|M0)              r62.0<1>:f    r34.0<1;1,0>:d                   {Compacted,I@6}
        bfn.0xEA (16|M0)         r12.0<1>:ud   r10.0<1;0>:ud     r20.0<1;0>:ud     r89.2<0>:ud      {I@4} // s0|s1&s2
        add (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     -32:w               {Compacted,I@4}
        bfn.0xF8 (16|M0)         r8.0<1>:ud    r16.0<1;0>:ud     r2.4<0;0>:ud      r8.0<1>:ud       {I@4} // s0&s1|s2
        mov (16|M0)              r34.0<1>:f    r6.0<1;1,0>:d                    {Compacted}
        mov (16|M0)              r6.0<4>:ub    r3.0<1;1,0>:ub                   {F@1}
        add (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    -32:w               {Compacted}
        mov (16|M0)              r44.0<1>:f    r32.0<1;1,0>:d                   {Compacted,I@6}
        add (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,I@5}
        mov (16|M0)              r10.0<1>:f    r14.0<4;1,0>:b                  
        add (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     -32:w               {Compacted,I@4}
(f0.0)  sel (16|M0)              r3.0<1>:uw    r2.6<0;1,0>:uw    0x0:uw              {Compacted}
        mov (16|M0)              r32.0<1>:f    r4.0<1;1,0>:d                    {Compacted}
        mov (16|M0)              r4.0<1>:f     r6.0<4;1,0>:b                    {I@5}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r2.6<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
        mov (16|M0)              r42.0<1>:f    r30.0<1;1,0>:d                   {Compacted,I@6}
        mul (16|M0)              r38.0<1>:f    r2.2<0;1,0>:f     r10.0<1;1,0>:f   {Compacted}
        mov (16|M0)              r36.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@4}
        mul (16|M0)              r28.0<1>:f    r2.2<0;1,0>:f     r4.0<1;1,0>:f    {Compacted}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc2.0<1;1,0>:uw  r3.0<1;1,0>:uw   {I@3}
        mov (16|M0)              r30.0<1>:f    r12.0<1;1,0>:d                   {Compacted}
(W)     mov (1|M0)               r2.7<1>:ud    r7.0<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r2.2<1>:d     0:w                               {F@2}
// Loop over the eight tokens.
L3208:
(W)     sel (1|M0)    (lt)f0.0   r89.6<1>:ud   r2.2<0;1,0>:ud    r83.7<0;1,0>:ud  {I@1}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r2.2<0;1,0>:ud    r83.2<0;1,0>:ud 
(W)     or (1|M0)                r89.6<1>:d    r2.5<0;1,0>:d     r89.6<0;1,0>:d   {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r89.6<0;1,0>:ud   r2.0<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r89.6<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,$1.src}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r89.6<1>:d    r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r89.7<1>:d    r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r83.0<1>:ud   r89.7<0;1,0>:ud   r83.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     or (1|M0)                r3.1<1>:d     r89.6<0;1,0>:d    r5.0<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r83.0<0;1,0>:ud   r60.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add3 (1|M0)              r2.3<1>:ud    r3.0<0;0>:ud      r3.1<0;0>:ud      r83.3<0>:ud      {I@2}
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r2.3<0;0>:ud      r58.0<1>:ud      {A@1}
        addc (8|M8)              r7.0<1>:ud    r83.0<0;1,0>:ud   r61.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r13.0<1>:ud   acc0.0<1;0>:ud    r2.3<0;0>:ud      r59.0<1>:ud     
        addc (8|M0)              r10.0<1>:ud   r6.0<1;1,0>:ud    r56.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r7.0<1;1,0>:ud    r57.0<1;1,0>:ud  {AccWrEn,I@4}
        add3 (8|M0)              r16.0<1>:ud   r4.0<1;0>:ud      r12.0<1;0>:ud     r54.0<1>:ud      {I@2}
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r52.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r53.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r7.0<1>:ud    r3.0<1;0>:ud      r13.0<1;0>:ud     r55.0<1>:ud      {I@4}
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r3.1<2>:ud    r16.0<1;1,0>:ud                 
        mov (8|M8)               r5.1<2>:ud    r7.0<1;1,0>:ud                   {I@3}
        mov (8|M0)               r3.0<2>:d     r10.0<1;1,0>:d                  
        mov (8|M8)               r5.0<2>:d     r11.0<1;1,0>:d                  
        add3 (8|M8)              r7.0<1>:ud    acc0.0<1;0>:ud    r13.0<1;0>:ud     r51.0<1>:ud     
        add3 (8|M0)              r10.0<1>:ud   r14.0<1;0>:ud     r12.0<1;0>:ud     r50.0<1>:ud     
// Load four of the lane's activations of one token.
        send.ugm (16|M0)         r11      r3      null:0  0x0            0x08803580           {A@1,$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M8)               r21.1<2>:ud   r7.0<1;1,0>:ud                  
        mov (8|M0)               r19.1<2>:ud   r10.0<1;1,0>:ud                 
        mov (8|M8)               r21.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               r19.0<2>:d    r8.0<1;1,0>:d                   
// Load four of the lane's activations of one token.
        send.ugm (16|M0)         r3       r19     null:0  0x0            0x08803580           {A@1,$7} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mul (16|M0)              acc0.0<1>:f   r17.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted,$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r80.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r84.0<1>:f      
        mul (16|M0)              acc2.0<1>:f   r9.0<1;1,0>:f     r66.0<1;1,0>:f   {Compacted,$7.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r7.0<1;0>:f       r68.0<1>:f      
        mad (16|M0)              r8.0<1>:f     acc0.0<1;0>:f     r11.0<1;0>:f      r86.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r5.0<1;0>:f       r70.0<1>:f      
        mad (16|M0)              r14.0<1>:f    acc2.0<1;0>:f     r3.0<1;0>:f       r72.0<1>:f      
        addc (8|M0)              r4.0<1>:ud    r83.0<0;1,0>:ud   r48.0<1;1,0>:ud  {AccWrEn,Compacted,A@1}
        mad (16|M0)              acc2.0<1>:f   r2.6<0;0>:f       r8.0<1;0>:f       r74.0<1>:f       {Compacted}
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r2.3<0;0>:ud      r46.0<1>:ud     
        addc (8|M8)              r5.0<1>:ud    r83.0<0;1,0>:ud   r49.0<1;1,0>:ud  {AccWrEn}
        mad (16|M0)              r76.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r64.0<1>:f      
        add3 (8|M8)              r13.0<1>:ud   acc0.0<1;0>:ud    r2.3<0;0>:ud      r47.0<1>:ud     
        addc (8|M0)              r10.0<1>:ud   r4.0<1;1,0>:ud    r56.0<1;1,0>:ud  {AccWrEn,Compacted,I@4}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r5.0<1;1,0>:ud    r57.0<1;1,0>:ud  {AccWrEn,I@4}
        add3 (8|M0)              r16.0<1>:ud   r6.0<1;0>:ud      r12.0<1;0>:ud     r54.0<1>:ud      {I@2}
        mov (8|M8)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r4.0<1;1,0>:ud    r52.0<1;1,0>:ud  {AccWrEn,Compacted,F@2}
        add3 (8|M8)              r7.0<1>:ud    r3.0<1;0>:ud      r13.0<1;0>:ud     r55.0<1>:ud      {I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@1}
        addc (8|M8)              r9.0<1>:ud    r5.0<1;1,0>:ud    r53.0<1;1,0>:ud  {AccWrEn}
        mov (8|M0)               r3.1<2>:ud    r16.0<1;1,0>:ud                 
        mov (8|M8)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M8)               r5.1<2>:ud    r7.0<1;1,0>:ud                   {I@5}
        mov (8|M0)               r3.0<2>:d     r10.0<1;1,0>:d                  
        mov (8|M8)               r5.0<2>:d     r11.0<1;1,0>:d                  
        add3 (8|M8)              r7.0<1>:ud    acc0.0<1;0>:ud    r13.0<1;0>:ud     r51.0<1>:ud     
        add3 (8|M0)              r10.0<1>:ud   r14.0<1;0>:ud     r12.0<1;0>:ud     r50.0<1>:ud      {I@7}
// Load four of the lane's activations of one token.
        send.ugm (16|M0)         r11      r3      null:0  0x0            0x08803580           {A@1,$8} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M8)               r21.1<2>:ud   r7.0<1;1,0>:ud                  
        mov (8|M0)               r19.1<2>:ud   r10.0<1;1,0>:ud                 
        mov (8|M8)               r21.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               r19.0<2>:d    r8.0<1;1,0>:d                   
// Load four of the lane's activations of one token.
        send.ugm (16|M0)         r3       r19     null:0  0x0            0x08803580           {A@1,$9} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mul (16|M0)              acc0.0<1>:f   r17.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r42.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r44.0<1>:f      
        mul (16|M0)              acc2.0<1>:f   r9.0<1;1,0>:f     r30.0<1;1,0>:f   {Compacted,$9.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r7.0<1;0>:f       r32.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r62.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r5.0<1;0>:f       r34.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   r76.0<1;0>:f      acc0.0<1;0>:f     r38.0<1>:f       {Compacted}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r3.0<1;0>:f       r36.0<1>:f      
(W)     mov (16|M0)              r3.0<1>:f     0.0:f                               {Compacted}
        mad (16|M0)              r3.0<1>:f     acc0.0<1;0>:f     acc2.0<1;0>:f     r28.0<1>:f      
(W)     add (8|M0)               r4.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (4|M0)               r3.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r4.8<1>:hf    0x1:hf                              {I@1}
(W)     add (4|M0)               r4.0<1>:f     r4.0<1;1,0>:f     r3.0<1;1,0>:f   
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r4.8<0;1,0>:uw    0x0:uw              {F@2}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r4.8<0;1,0>:uw    0x0:uw             
        and (16|M0)   (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r4.5<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.4<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {I@2}
(W)     add (1|M0)               r6.0<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L4776                  L4776                
L4568:
(W)     or (1|M0)                r6.1<1>:d     r2.5<0;1,0>:d     r2.2<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:ud  r6.1<0;1,0>:ud    r2.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r6.1<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r89.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r7.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add3 (1|M0)              r6.1<1>:ud    r5.0<0;0>:ud      r2.7<0;0>:ud      r4.0<0>:ud       {I@2}
(W)     shr (1|M0)               r6.2<1>:ud    r7.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r83.6<0;1,0>:ud  {AccWrEn,I@3}
(W)     shl (1|M0)               r6.1<1>:d     r6.1<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r3.1<1>:d     r6.1<0;1,0>:d     r6.2<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r4.0<2>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     add3 (1|M0)              r4.1<2>:ud    r3.0<0;0>:ud      r3.1<0;0>:ud      r83.5<0>:ud      {I@1}
// Lane 0 stores y[token * ystride + row] when inside m and n.
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4776:
        join (16|M0)                         L4856                                
L4792:
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r2.2<0;1,0>:ud    0x7:uw             
(~f0.1) goto (16|M0)                         L4856                  L4856                
L4824:
(W)     add (1|M0)               r2.2<1>:d     r2.2<0;1,0>:d     1:w              
// Next token.
(W)     jmpi                                 L3208                                
L4856:
        join (16|M0)                         L4928                                
L4872:
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r83.1<0;1,0>:ud   0xF:uw             
(~f0.0) goto (16|M0)                         L4928                  L4928                
L4904:
(W)     add (1|M0)               r83.1<1>:d    r83.1<0;1,0>:d    1:w               {Compacted}
// Next row.
(W)     jmpi                                 L840                                
L4928:
        join (16|M0)                         L4944                                
L4944:
(W)     mov (8|M0)               r112.0<1>:f   r82.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4968:
(W)     mov (16|M0)              null<1>:ud    0xF4E9218C:ud                             
(W)     mov (16|M0)              null<1>:ud    0x5BD146B9:ud                             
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
