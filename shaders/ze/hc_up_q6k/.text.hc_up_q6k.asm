// hc_up_q6k(x, weights, residual, w, norms, mixed, width): the hyper-connection up projection (Q6_K, one block
// wide) with the stream mix folded in, one token. Row s * width + c gives gate[s][c]; mixed[c] = mean over s of
// residual[s][c] * norms[s] * w[s][c] * sigmoid(gate[s][c]). SIMD16; group of 8 subgroups takes 16 values of c of
// all four streams: subgroup g takes stream g / 2, 8 rows, two per iteration; the gates meet in SLM. Baseline
// ../hc_up_q6k.cl. r66-r97 hold the lane's 16 activations for all rows.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r98.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (8|M0)               r2.0<1>:w     0x76543210:v                               {A@1}
(W)     mov (1|M0)               r5.5<1>:d     7:w                               {$2.dst}
(W)     add (8|M0)               r2.8<1>:w     r2.0<1;1,0>:w     8:w               {I@2}
(W)     mov (1|M0)               r116.4<1>:d   8:w                              
        mov (16|M0)              r6.0<1>:d     r2.0<1;1,0>:uw                   {I@2}
        shl (16|M0)              r8.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (16|M0)              r10.0<1>:ud   r6.0<1;1,0>:ud    3:w              
        and (16|M0)              r12.0<1>:d    r8.0<1;1,0>:d     28:w               {Compacted,I@2}
        shl (16|M0)              r16.0<1>:d    r10.0<1;1,0>:d    7:w               {Compacted,I@2}
        shl (16|M0)              r14.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@2}
        or (16|M0)               r18.0<1>:d    r14.0<1;1,0>:d    r16.0<1;1,0>:d   {Compacted,I@1}
        addc (8|M0)              r20.0<1>:ud   r4.0<0;1,0>:ud    r18.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        shl (16|M0)              r62.0<1>:d    r10.0<1;1,0>:d    1:w               {Compacted}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r4.0<0;1,0>:ud    r19.0<1;1,0>:ud  {AccWrEn}
        shr (16|M0)              r40.0<1>:ud   r12.0<1;1,0>:ud   4:w              
        mov (8|M8)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r4.0<0;1,0>:ud    0x100:ud              {AccWrEn,$1.dst}
        add (16|M0)              r64.0<1>:d    r62.0<1;1,0>:d    4:w               {Compacted,I@6}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r3.0<0;1,0>:ud    r18.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r3.1<1>:ud    r23.0<0;1,0>:ud   r4.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r3.0<0;1,0>:ud    r19.0<1;1,0>:ud  {AccWrEn}
(W)     shr (1|M0)               r3.0<1>:ud    r98.8<0;1,0>:ub   1:w              
        mov (8|M8)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r4.0<0;1,0>:ud    0x200:ud              {AccWrEn}
        add (16|M0)              r42.0<1>:d    r62.0<1;1,0>:d    12:w               {Compacted}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r9.0<0;1,0>:ud    r18.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r3.2<1>:ud    r14.0<0;1,0>:ud   r4.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r9.0<0;1,0>:ud    r19.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r44.1<2>:ud   r22.0<1;1,0>:ud   r4.1<0;1,0>:ud  
        mov (8|M8)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r15.0<1>:ud   r4.0<0;1,0>:ud    0x300:ud              {AccWrEn}
        add (8|M8)               r46.1<2>:ud   r24.0<1;1,0>:ud   r4.1<0;1,0>:ud  
(W)     mov (1|M0)               r25.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r34.0<1>:ud   r15.0<0;1,0>:ud   r18.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r3.3<1>:ud    r25.0<0;1,0>:ud   r4.1<0;1,0>:ud   {I@2}
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r35.0<1>:ud   r15.0<0;1,0>:ud   r19.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r48.1<2>:ud   r28.0<1;1,0>:ud   r3.1<0;1,0>:ud  
        mov (8|M8)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M8)               r50.1<2>:ud   r8.0<1;1,0>:ud    r3.1<0;1,0>:ud  
        add (8|M0)               r52.1<2>:ud   r30.0<1;1,0>:ud   r3.2<0;1,0>:ud  
        mov (8|M0)               r44.0<2>:d    r20.0<1;1,0>:d                  
        add (8|M8)               r54.1<2>:ud   r32.0<1;1,0>:ud   r3.2<0;1,0>:ud  
        mov (8|M8)               r46.0<2>:d    r21.0<1;1,0>:d                  
        add (8|M0)               r9.1<2>:ud    r36.0<1;1,0>:ud   r3.3<0;1,0>:ud   {I@7}
        mov (8|M0)               r48.0<2>:d    r26.0<1;1,0>:d                  
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r5.8<0;1,0>:uw   {Compacted}
        mov (8|M8)               r50.0<2>:d    r27.0<1;1,0>:d                  
        add (8|M8)               r11.1<2>:ud   r38.0<1;1,0>:ud   r3.3<0;1,0>:ud   {I@7}
        mov (8|M0)               r52.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M8)               r54.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r9.0<2>:d     r34.0<1;1,0>:d                  
        mov (8|M8)               r11.0<2>:d    r35.0<1;1,0>:d                  
(W)     shl (1|M0)               r117.0<1>:d   r98.1<0;1,0>:d    4:w               {Compacted}
(W)     shl (1|M0)               r116.5<1>:d   r98.8<0;1,0>:ub   3:w              
(W)     mach (1|M0)              r8.0<1>:d     r3.0<0;1,0>:d     r5.4<0;1,0>:d    {Compacted}
// Load four of the lane's activations.
        send.ugm (16|M0)         r90      r44     null:0  0x0            0x08803580           {$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
// Load four of the lane's activations.
        send.ugm (16|M0)         r82      r48     null:0  0x0            0x08803580           {A@7,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
// Load four of the lane's activations.
        send.ugm (16|M0)         r74      r52     null:0  0x0            0x08803580           {A@6,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
// Load four of the lane's activations.
        send.ugm (16|M0)         r66      r9      null:0  0x0            0x08803580           {A@4,$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
        cmp (16|M0)   (eq)f1.0   null<1>:w     r2.0<1;1,0>:w     0:w              
        and (16|M0)              r110.0<1>:d   r6.0<1;1,0>:d     7:w               {Compacted}
        bfn.0xF8 (16|M0)         r104.0<1>:ud  r6.0<1;0>:ud      r5.5<0;0>:ud      r116.4<0>:ud     // s0&s1|s2
        or (16|M0)               r108.0<1>:d   r40.0<1;1,0>:d    r62.0<1;1,0>:d   {Compacted}
        bfn.0xFE (16|M0)         r102.0<1>:ud  r62.0<1;0>:ud     r40.0<1;0>:ud     r116.4<0>:ud     // s0|s1|s2
        or (16|M0)               r106.0<1>:d   r40.0<1;1,0>:d    r64.0<1;1,0>:d   {Compacted}
        or (16|M0)               r100.0<1>:d   r42.0<1;1,0>:d    r40.0<1;1,0>:d   {Compacted}
(W)     mov (1|M0)               r99.4<1>:d    r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r99.3<1>:f    r4.3<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r99.1<1>:d    48:w                              
(W)     mov (1|M0)               r99.0<1>:d    15:w                              
(W)     mov (1|M0)               r116.7<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r116.6<1>:d   0:w                              
(W)     shl (1|M0)               r99.5<1>:d    r3.0<0;1,0>:d     6:w               {Compacted}
(W)     and (1|M0)               r99.7<1>:d    r116.5<0;1,0>:d   8:w              
(W)     add (1|M0)               r99.6<1>:d    r8.0<0;1,0>:d     r117.0<0;1,0>:d  {Compacted}
// Loop over the subgroup's 8 rows, two at a time.
L1344:
(W)     add3 (1|M0)              r2.0<1>:d     r99.6<0;0>:d      r99.7<0;0>:d      r116.6<0>:d      {I@1}
        shl (16|M0)              r14.0<1>:uw   r110.0<2;1,0>:uw  0x2:uw              {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xD4:uw              {I@2}
(W)     mach (1|M0)              r7.0<1>:ud    r2.0<0;1,0>:ud    0xD4:ud              {AccWrEn,$7.src}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        add (16|M0)              a0.0<1>:uw    r14.0<1;1,0>:uw   0xE40:uw              {A@1}
(W)     addc (1|M0)              r3.0<1>:ud    r6.0<0;1,0>:ud    r99.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(W)     addc (1|M0)              r9.0<1>:ud    r3.0<0;1,0>:ud    0xD0:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r3.1<1>:ud    r8.0<0;0>:ud      r7.0<0;0>:ud      r99.3<0>:ud      {A@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r3.0<0;1,0>:ud    0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r2.0<2>:f     r3.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.2<2>:d     r11.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r2.3<2>:ud    r12.0<0;1,0>:ud   r3.1<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r2.1<2>:f     r3.1<0;1,0>:f                    {Compacted}
(W)     mov (2|M0)               r7.0<1>:ud    r2.2<1;1,0>:ud                   {I@1}
(W)     addc (1|M0)              r13.0<1>:ud   r3.0<0;1,0>:ud    0xC0:ud              {AccWrEn}
// Block read: a row's 16 top-bit words (one per lane).
(W)     send.ugm (1|M0)          r114     r7      null:0  0x0            0x0220D580           {A@2,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r6.0<1>:f     r2.0<1;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
// Block read: a row's 32 low-nibble words (two per lane).
(W)     send.ugm (1|M0)          r19      r6      null:0  0x0            0x0240E580           {$9} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r8.0<2>:f     r13.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r15.0<0;1,0>:ud   r3.1<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r16.0<2>:f    r9.0<0;1,0>:f                    {Compacted}
// One load of the row's 16 int8 scales (same address on every lane).
(W)     send.ugm (1|M0)          r116     r8      null:0  0x0            0x0210B580           {A@1,$10} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     add (1|M0)               r16.1<2>:ud   r10.0<0;1,0>:ud   r3.1<0;1,0>:ud  
// Load the row's f16 block scale d.
(W)     send.ugm (1|M0)          r18      r16     null:0  0x0            0x04100B80           {A@1,$11} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (16|M0)              r24.0<1>:d    r[a0.0]<1,0>:d                   {$8.dst}
        shr (16|M0)              r28.0<1>:ud   r24.0<1;1,0>:ud   24:w               {I@1}
        shr (16|M0)              r10.0<1>:ud   r24.0<1;1,0>:ud   16:w              
        shr (16|M0)              r12.0<1>:ud   r28.0<1;1,0>:ud   r62.0<1;1,0>:d   {I@2}
        shr (16|M0)              r26.0<1>:ud   r24.0<1;1,0>:ud   8:w              
        shr (16|M0)              r2.0<1>:ud    r10.0<1;1,0>:ud   r62.0<1;1,0>:d   {I@3}
        shl (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@3}
        shr (16|M0)              r14.0<1>:ud   r19.0<1;1,0>:ud   24:w               {$9.dst}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        shr (16|M0)              r32.0<1>:ud   r26.0<1;1,0>:ud   r62.0<1;1,0>:d   {I@5}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@5}
        and (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@5}
        add (16|M0)              a0.0<1>:uw    r108.0<2;1,0>:uw  0xE80:uw              {A@1}
        shr (16|M0)              r8.0<1>:ud    r19.0<1;1,0>:ud   16:w               {$10.src}
        shl (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted,I@5}
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     48:w               {Compacted,I@5}
        sync.nop                             null                             {Compacted,$3.src}
        bfn.0xF8 (16|M0)         r46.0<1>:ud   r14.0<1;0>:ud     r99.0<0;0>:ud     r12.0<1>:ud      {I@5} // s0&s1|s2
        shr (16|M0)              r6.0<1>:ud    r19.0<1;1,0>:ud   8:w              
        mov (16|M0)              r23.0<1>:b    r[a0.0]<1,0>:b                   {$10.dst}
        and (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (16|M0)         r44.0<1>:ud   r8.0<1;0>:ud      r99.0<0;0>:ud     r2.0<1>:ud       {I@5} // s0&s1|s2
        sync.nop                             null                             {Compacted,$4.src}
        add (16|M0)              r48.0<1>:d    r46.0<1;1,0>:d    -32:w               {Compacted,I@5}
        bfn.0xF8 (16|M0)         r42.0<1>:ud   r6.0<1;0>:ud      r99.0<0;0>:ud     r32.0<1>:ud      {I@3} // s0&s1|s2
        add (16|M0)              r50.0<1>:d    r44.0<1;1,0>:d    -32:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$5.src}
        mov (16|M0)              r52.0<1>:f    r48.0<1;1,0>:d                   {Compacted,I@3}
        shr (16|M0)              r30.0<1>:ud   r24.0<1;1,0>:ud   r62.0<1;1,0>:d  
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        add (16|M0)              r54.0<1>:d    r42.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (16|M0)              r56.0<1>:f    r50.0<1;1,0>:d                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (16|M0)              acc0.0<1>:f   r96.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,F@2}
        add (16|M0)              a0.0<1>:uw    r106.0<2;1,0>:uw  0xE80:uw              {A@1}
        shl (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    4:w               {Compacted,I@4}
        mov (16|M0)              r12.0<1>:f    r54.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:f      r56.0<1>:f       {F@3}
        shr (16|M0)              r58.0<1>:ud   r24.0<1;1,0>:ud   r64.0<1;1,0>:d  
        shr (16|M0)              r6.0<1>:ud    r10.0<1;1,0>:ud   r64.0<1;1,0>:d  
        shr (16|M0)              r32.0<1>:ud   r28.0<1;1,0>:ud   r64.0<1;1,0>:d  
        and (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    48:w               {Compacted,I@4}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r12.0<1>:f       {F@2}
        mov (16|M0)              r14.0<1>:b    r[a0.0]<1,0>:b                  
        shr (16|M0)              r38.0<1>:ud   r19.0<1;1,0>:ud   28:w              
        mov (16|M0)              r2.0<4>:ub    r23.0<1;1,0>:ub                 
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@6}
        shl (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted,I@6}
        bfn.0xF8 (16|M0)         r40.0<1>:ud   r19.0<1;0>:ud     r99.0<0;0>:ud     r30.0<1>:ud      {I@6} // s0&s1|s2
        shl (16|M0)              r15.0<1>:uw   r104.0<2;1,0>:uw  0x2:uw              {Compacted}
        shr (16|M0)              r30.0<1>:ud   r26.0<1;1,0>:ud   r64.0<1;1,0>:d  
        shr (16|M0)              r36.0<1>:ud   r19.0<1;1,0>:ud   20:w              
(W)     mov (1|M0)               r5.5<1>:f     r18.0<0;1,0>:hf                  {$11.dst}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        mov (16|M0)              r42.0<1>:f    r2.0<4;1,0>:b                    {I@7}
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted,I@7}
        bfn.0xEA (16|M0)         r12.0<1>:ud   r38.0<1;0>:ud     r32.0<1;0>:ud     r99.1<0>:ud      {A@3} // s0|s1&s2
        add (16|M0)              r8.0<1>:d     r40.0<1;1,0>:d    -32:w               {Compacted,I@7}
        shl (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    4:w               {Compacted,I@6}
        add (16|M0)              a0.0<1>:uw    r15.0<1;1,0>:uw   0xE40:uw              {A@1}
        shr (16|M0)              r34.0<1>:ud   r19.0<1;1,0>:ud   12:w              
        shl (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    4:w               {Compacted}
        mul (16|M0)              r26.0<1>:f    r5.5<0;1,0>:f     r42.0<1;1,0>:f   {Compacted,F@1}
        mov (16|M0)              r10.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@5}
        and (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    48:w               {Compacted,I@4}
        add (16|M0)              r42.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,F@2}
        bfn.0xF8 (16|M0)         r8.0<1>:ud    r36.0<1;0>:ud     r99.0<0;0>:ud     r6.0<1>:ud       {F@1} // s0&s1|s2
        shr (16|M0)              r16.0<1>:ud   r19.0<1;1,0>:ud   4:w              
        mov (16|M0)              r38.0<1>:d    r[a0.0]<1,0>:d                  
        and (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    48:w               {Compacted,I@6}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r10.0<1>:f      
        bfn.0xF8 (16|M0)         r44.0<1>:ud   r34.0<1;0>:ud     r99.0<0;0>:ud     r30.0<1>:ud      {I@6} // s0&s1|s2
        add (16|M0)              r46.0<1>:d    r8.0<1;1,0>:d     -32:w               {Compacted,I@5}
        mov (16|M0)              r10.0<1>:f    r42.0<1;1,0>:d                   {Compacted}
        bfn.0xF8 (16|M0)         r40.0<1>:ud   r16.0<1;0>:ud     r99.0<0;0>:ud     r58.0<1>:ud      {I@3} // s0&s1|s2
        add (16|M0)              r24.0<1>:d    r44.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (16|M0)              r48.0<1>:f    r46.0<1;1,0>:d                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (16|M0)              acc2.0<1>:f   r88.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@2}
        mad (16|M0)              acc0.0<1>:f   r116.7<0;0>:f     acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        add (16|M0)              r16.0<1>:d    r40.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r86.0<1;0>:f      r48.0<1>:f       {F@3}
        mov (16|M0)              r28.0<1>:f    r24.0<1;1,0>:d                   {Compacted,I@2}
        shr (16|M0)              r40.0<1>:ud   r38.0<1;1,0>:ud   24:w              
        shr (16|M0)              r10.0<1>:ud   r38.0<1;1,0>:ud   16:w               {F@4}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r84.0<1;0>:f      r28.0<1>:f       {F@1}
        shr (16|M0)              r6.0<1>:ud    r40.0<1;1,0>:ud   r62.0<1;1,0>:d   {I@2}
        mov (16|M0)              r26.0<4>:ub   r14.0<1;1,0>:ub                 
        mov (16|M0)              r8.0<1>:f     r16.0<1;1,0>:d                   {Compacted}
        shr (16|M0)              r24.0<1>:ud   r38.0<1;1,0>:ud   8:w              
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@3}
        shr (16|M0)              r16.0<1>:ud   r10.0<1;1,0>:ud   r62.0<1;1,0>:d   {F@1}
        mov (16|M0)              r30.0<1>:f    r26.0<4;1,0>:b                   {I@4}
        mad (16|M0)              r34.0<1>:f    acc2.0<1;0>:f     r82.0<1;0>:f      r8.0<1>:f       
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted,I@2}
        shl (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    4:w               {Compacted,I@2}
        shr (16|M0)              r26.0<1>:ud   r24.0<1;1,0>:ud   r62.0<1;1,0>:d   {F@2}
        shr (16|M0)              r12.0<1>:ud   r21.0<1;1,0>:ud   24:w              
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        shr (16|M0)              r42.0<1>:ud   r38.0<1;1,0>:ud   r62.0<1;1,0>:d  
        mul (16|M0)              acc2.0<1>:f   r5.5<0;1,0>:f     r30.0<1;1,0>:f   {Compacted}
        shr (16|M0)              r8.0<1>:ud    r21.0<1;1,0>:ud   16:w               {F@2}
        and (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    48:w               {Compacted,I@6}
        shl (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    4:w               {Compacted,I@6}
        bfn.0xF8 (16|M0)         r48.0<1>:ud   r12.0<1;0>:ud     r99.0<0;0>:ud     r6.0<1>:ud       {I@6} // s0&s1|s2
        add (16|M0)              a0.0<1>:uw    r102.0<2;1,0>:uw  0xE80:uw              {A@1}
        shl (16|M0)              r42.0<1>:d    r42.0<1;1,0>:d    4:w               {Compacted,I@6}
        mad (16|M0)              r36.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r34.0<1>:f      
        bfn.0xF8 (16|M0)         r46.0<1>:ud   r8.0<1;0>:ud      r99.0<0;0>:ud     r16.0<1>:ud      {I@5} // s0&s1|s2
        and (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    48:w               {Compacted,I@5}
        add (16|M0)              r50.0<1>:d    r48.0<1;1,0>:d    -32:w               {Compacted,I@5}
        shr (16|M0)              r2.0<1>:ud    r21.0<1;1,0>:ud   8:w              
        and (16|M0)              r42.0<1>:d    r42.0<1;1,0>:d    48:w               {Compacted,I@5}
        mov (16|M0)              r18.0<1>:b    r[a0.0]<1,0>:b                  
        add (16|M0)              r52.0<1>:d    r46.0<1;1,0>:d    -32:w               {Compacted,I@6}
        mov (16|M0)              r54.0<1>:f    r50.0<1;1,0>:d                   {Compacted,I@5}
        bfn.0xF8 (16|M0)         r44.0<1>:ud   r2.0<1;0>:ud      r99.0<0;0>:ud     r26.0<1>:ud      {I@4} // s0&s1|s2
        shr (16|M0)              r28.0<1>:ud   r21.0<1;1,0>:ud   12:w              
        shr (16|M0)              r14.0<1>:ud   r21.0<1;1,0>:ud   4:w              
        shr (16|M0)              r30.0<1>:ud   r21.0<1;1,0>:ud   20:w               {F@3}
        shr (16|M0)              r32.0<1>:ud   r21.0<1;1,0>:ud   28:w              
        bfn.0xF8 (16|M0)         r34.0<1>:ud   r21.0<1;0>:ud     r99.0<0;0>:ud     r42.0<1>:ud      {A@2} // s0&s1|s2
        mov (16|M0)              r58.0<1>:f    r52.0<1;1,0>:d                   {Compacted,I@7}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (16|M0)              acc2.0<1>:f   r80.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@2}
        add (16|M0)              r56.0<1>:d    r44.0<1;1,0>:d    -32:w               {Compacted,I@6}
        shr (16|M0)              r2.0<1>:ud    r10.0<1;1,0>:ud   r64.0<1;1,0>:d  
        shr (16|M0)              r20.0<1>:ud   r40.0<1;1,0>:ud   r64.0<1;1,0>:d  
        mov (16|M0)              r8.0<4>:ub    r18.0<1;1,0>:ub                 
        shr (16|M0)              r42.0<1>:ud   r24.0<1;1,0>:ud   r64.0<1;1,0>:d  
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r78.0<1;0>:f      r58.0<1>:f       {F@2}
        mov (16|M0)              r12.0<1>:f    r56.0<1;1,0>:d                   {Compacted,I@5}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@4}
        shl (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,I@4}
        shr (16|M0)              r60.0<1>:ud   r38.0<1;1,0>:ud   r64.0<1;1,0>:d  
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        add (16|M0)              r6.0<1>:d     r34.0<1;1,0>:d    -32:w               {Compacted}
        mov (16|M0)              r22.0<1>:f    r8.0<4;1,0>:b                    {I@7}
        shl (16|M0)              r42.0<1>:d    r42.0<1;1,0>:d    4:w               {Compacted,I@6}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r76.0<1;0>:f      r12.0<1>:f       {F@2}
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     48:w               {Compacted,I@6}
        add (16|M0)              a0.0<1>:uw    r100.0<2;1,0>:uw  0xE80:uw              {A@1}
        bfn.0xEA (16|M0)         r12.0<1>:ud   r32.0<1;0>:ud     r20.0<1;0>:ud     r99.1<0>:ud      {A@1} // s0|s1&s2
        shl (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    4:w               {Compacted,I@7}
        mov (16|M0)              r24.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@6}
        mul (16|M0)              r26.0<1>:f    r5.5<0;1,0>:f     r22.0<1;1,0>:f   {Compacted}
        and (16|M0)              r42.0<1>:d    r42.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r30.0<1;0>:ud     r99.0<0;0>:ud     r2.0<1>:ud       {A@2} // s0&s1|s2
        add (16|M0)              r22.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,A@1}
        mov (16|M0)              r16.0<1>:b    r[a0.0]<1,0>:b                  
        and (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    48:w               {Compacted,I@5}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r74.0<1;0>:f      r24.0<1>:f      
        bfn.0xF8 (16|M0)         r38.0<1>:ud   r28.0<1;0>:ud     r99.0<0;0>:ud     r42.0<1>:ud      {I@5} // s0&s1|s2
        add (16|M0)              r40.0<1>:d    r6.0<1;1,0>:d     -32:w               {Compacted,I@5}
        mov (16|M0)              r10.0<1>:f    r22.0<1;1,0>:d                   {Compacted,I@5}
        bfn.0xF8 (16|M0)         r34.0<1>:ud   r14.0<1;0>:ud     r99.0<0;0>:ud     r60.0<1>:ud      {I@3} // s0&s1|s2
        add (16|M0)              r24.0<1>:d    r38.0<1;1,0>:d    -32:w               {Compacted,A@2}
        mov (16|M0)              r44.0<1>:f    r40.0<1;1,0>:d                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              acc0.0<1>:f   r72.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@2}
        mad (16|M0)              acc2.0<1>:f   r36.0<1;0>:f      acc2.0<1;0>:f     r26.0<1>:f       {Compacted}
        add (16|M0)              r14.0<1>:d    r34.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r44.0<1>:f       {F@3}
        mov (16|M0)              r17.0<4>:ub   r16.0<1;1,0>:ub                 
        mov (16|M0)              r26.0<1>:f    r24.0<1;1,0>:d                   {Compacted,I@3}
        mov (16|M0)              r28.0<1>:f    r14.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r20.0<1>:f    r17.0<4;1,0>:b                   {I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r26.0<1>:f       {F@3}
        mul (16|M0)              r6.0<1>:f     r5.5<0;1,0>:f     r20.0<1;1,0>:f   {Compacted,F@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r28.0<1>:f      
(W)     mov (16|M0)              r30.0<1>:f    0.0:f                               {Compacted}
        mad (16|M0)              r30.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r6.0<1>:f        {F@3}
(W)     add (8|M0)               r19.0<1>:f    r30.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,F@1}
(W)     mov (4|M0)               r32.0<1>:ud   r19.4<1;1,0>:ud                  {F@1}
(W)     add (4|M0)               r16.0<1>:f    r19.0<1;1,0>:f    r32.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r16.4<1>:f    r16.0<0;1,0>:f    r16.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r16.5<1>:f    r16.1<0;1,0>:f    r16.3<0;1,0>:f  
(W)     add (1|M0)               r7.0<1>:f     r16.4<0;1,0>:f    r16.5<0;1,0>:f   {F@1}
(~f1.0) goto (16|M0)                         L4008                  L4008                
L3960:
(W)     bfn.0xF8 (1|M0)          r2.0<1>:ud    r116.5<0;0>:ud    r116.4<0;0>:ud    r116.6<0>:ud     // s0&s1|s2
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r99.5<0;1,0>:d    r3.0<0;1,0>:d    {Compacted,I@1}
// Lane 0 stores the row's sum (after a reduction over the lanes) to gates[stream][row] in SLM.
(W)     send.slm (1|M0)          null     r6      r7:1    0x0            0x02008504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4008:
        join (16|M0)                         L6720                                
L4024:
(W)     or (1|M0)                r99.2<1>:d    r116.6<0;1,0>:d   1:w              
        shl (16|M0)              r14.0<1>:uw   r110.0<2;1,0>:uw  0x2:uw              {Compacted}
(W)     add3 (1|M0)              r2.0<1>:d     r99.6<0;0>:d      r99.7<0;0>:d      r99.2<0>:d       {I@2}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    0xD4:uw              {I@2}
(W)     mach (1|M0)              r7.0<1>:ud    r2.0<0;1,0>:ud    0xD4:ud              {AccWrEn,$12.src}
        add (16|M0)              a0.0<1>:uw    r14.0<1;1,0>:uw   0xE00:uw              {A@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r6.0<0;1,0>:ud    r99.4<0;1,0>:ud  {AccWrEn,I@1}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r3.0<0;1,0>:ud    0xD0:ud              {AccWrEn,I@2}
(W)     add3 (1|M0)              r3.1<1>:ud    r8.0<0;0>:ud      r7.0<0;0>:ud      r99.3<0>:ud      {I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r3.0<0;1,0>:ud    0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r2.0<2>:f     r3.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.2<2>:d     r11.0<0;1,0>:d                   {I@2}
(W)     add (1|M0)               r2.3<2>:ud    r12.0<0;1,0>:ud   r3.1<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r2.1<2>:f     r3.1<0;1,0>:f                    {Compacted}
(W)     mov (2|M0)               r7.0<1>:ud    r2.2<1;1,0>:ud                   {I@1}
(W)     addc (1|M0)              r13.0<1>:ud   r3.0<0;1,0>:ud    0xC0:ud              {AccWrEn}
// Block read: a row's 16 top-bit words (one per lane).
(W)     send.ugm (1|M0)          r112     r7      null:0  0x0            0x0220D580           {A@2,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r6.0<1>:f     r2.0<1;1,0>:f                    {Compacted,F@1}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
// Block read: a row's 32 low-nibble words (two per lane).
(W)     send.ugm (1|M0)          r19      r6      null:0  0x0            0x0240E580           {$14} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     mov (1|M0)               r8.0<2>:f     r13.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r15.0<0;1,0>:ud   r3.1<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r16.0<2>:f    r9.0<0;1,0>:f                    {Compacted}
// One load of the row's 16 int8 scales (same address on every lane).
(W)     send.ugm (1|M0)          r116     r8      null:0  0x0            0x0210B580           {A@1,$15} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     add (1|M0)               r16.1<2>:ud   r10.0<0;1,0>:ud   r3.1<0;1,0>:ud  
// Load the row's f16 block scale d.
(W)     send.ugm (1|M0)          r18      r16     null:0  0x0            0x04100B80           {A@1,$0} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (16|M0)              r24.0<1>:d    r[a0.0]<1,0>:d                   {$13.dst}
        shr (16|M0)              r28.0<1>:ud   r24.0<1;1,0>:ud   24:w               {I@1}
        shr (16|M0)              r10.0<1>:ud   r24.0<1;1,0>:ud   16:w              
        shr (16|M0)              r12.0<1>:ud   r28.0<1;1,0>:ud   r62.0<1;1,0>:d   {I@2}
        shr (16|M0)              r26.0<1>:ud   r24.0<1;1,0>:ud   8:w              
        shr (16|M0)              r2.0<1>:ud    r10.0<1;1,0>:ud   r62.0<1;1,0>:d   {I@3}
        shl (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@3}
        shr (16|M0)              r14.0<1>:ud   r19.0<1;1,0>:ud   24:w               {$14.dst}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        shr (16|M0)              r32.0<1>:ud   r26.0<1;1,0>:ud   r62.0<1;1,0>:d   {I@5}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@5}
        and (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    48:w               {Compacted,I@5}
        add (16|M0)              a0.0<1>:uw    r108.0<2;1,0>:uw  0xE80:uw              {A@1}
        shr (16|M0)              r8.0<1>:ud    r19.0<1;1,0>:ud   16:w               {$15.src}
        shl (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted,I@5}
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     48:w               {Compacted,I@5}
        bfn.0xF8 (16|M0)         r46.0<1>:ud   r14.0<1;0>:ud     r99.0<0;0>:ud     r12.0<1>:ud      {I@5} // s0&s1|s2
        shr (16|M0)              r6.0<1>:ud    r19.0<1;1,0>:ud   8:w              
        mov (16|M0)              r23.0<1>:b    r[a0.0]<1,0>:b                   {$15.dst}
        and (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (16|M0)         r44.0<1>:ud   r8.0<1;0>:ud      r99.0<0;0>:ud     r2.0<1>:ud       {I@5} // s0&s1|s2
        add (16|M0)              r48.0<1>:d    r46.0<1;1,0>:d    -32:w               {Compacted,I@5}
        bfn.0xF8 (16|M0)         r42.0<1>:ud   r6.0<1;0>:ud      r99.0<0;0>:ud     r32.0<1>:ud      {I@3} // s0&s1|s2
        add (16|M0)              r50.0<1>:d    r44.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (16|M0)              r52.0<1>:f    r48.0<1;1,0>:d                   {Compacted,I@3}
        shr (16|M0)              r30.0<1>:ud   r24.0<1;1,0>:ud   r62.0<1;1,0>:d  
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        add (16|M0)              r54.0<1>:d    r42.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (16|M0)              r56.0<1>:f    r50.0<1;1,0>:d                   {Compacted,I@4}
        mul (16|M0)              acc0.0<1>:f   r96.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,F@2}
        add (16|M0)              a0.0<1>:uw    r106.0<2;1,0>:uw  0xE80:uw              {A@1}
        shl (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    4:w               {Compacted,I@4}
        mov (16|M0)              r12.0<1>:f    r54.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:f      r56.0<1>:f       {F@3}
        shr (16|M0)              r58.0<1>:ud   r24.0<1;1,0>:ud   r64.0<1;1,0>:d  
        shr (16|M0)              r6.0<1>:ud    r10.0<1;1,0>:ud   r64.0<1;1,0>:d  
        shr (16|M0)              r32.0<1>:ud   r28.0<1;1,0>:ud   r64.0<1;1,0>:d  
        and (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    48:w               {Compacted,I@4}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r12.0<1>:f       {F@2}
        mov (16|M0)              r14.0<1>:b    r[a0.0]<1,0>:b                  
        shr (16|M0)              r38.0<1>:ud   r19.0<1;1,0>:ud   28:w              
        mov (16|M0)              r2.0<4>:ub    r23.0<1;1,0>:ub                 
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@6}
        shl (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    4:w               {Compacted,I@6}
        bfn.0xF8 (16|M0)         r40.0<1>:ud   r19.0<1;0>:ud     r99.0<0;0>:ud     r30.0<1>:ud      {I@6} // s0&s1|s2
        shl (16|M0)              r15.0<1>:uw   r104.0<2;1,0>:uw  0x2:uw              {Compacted}
        shr (16|M0)              r30.0<1>:ud   r26.0<1;1,0>:ud   r64.0<1;1,0>:d  
        shr (16|M0)              r36.0<1>:ud   r19.0<1;1,0>:ud   20:w              
(W)     mov (1|M0)               r5.5<1>:f     r18.0<0;1,0>:hf                  {$0.dst}
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        mov (16|M0)              r42.0<1>:f    r2.0<4;1,0>:b                    {I@7}
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted,I@7}
        bfn.0xEA (16|M0)         r12.0<1>:ud   r38.0<1;0>:ud     r32.0<1;0>:ud     r99.1<0>:ud      {A@3} // s0|s1&s2
        add (16|M0)              r8.0<1>:d     r40.0<1;1,0>:d    -32:w               {Compacted,I@7}
        shl (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    4:w               {Compacted,I@6}
        add (16|M0)              a0.0<1>:uw    r15.0<1;1,0>:uw   0xE00:uw              {A@1}
        shr (16|M0)              r34.0<1>:ud   r19.0<1;1,0>:ud   12:w              
        shl (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    4:w               {Compacted}
        mul (16|M0)              r26.0<1>:f    r5.5<0;1,0>:f     r42.0<1;1,0>:f   {Compacted,F@1}
        mov (16|M0)              r10.0<1>:f    r8.0<1;1,0>:d                    {Compacted,I@5}
        and (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    48:w               {Compacted,I@4}
        add (16|M0)              r42.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,F@2}
        bfn.0xF8 (16|M0)         r8.0<1>:ud    r36.0<1;0>:ud     r99.0<0;0>:ud     r6.0<1>:ud       {F@1} // s0&s1|s2
        shr (16|M0)              r16.0<1>:ud   r19.0<1;1,0>:ud   4:w              
        mov (16|M0)              r38.0<1>:d    r[a0.0]<1,0>:d                  
        and (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    48:w               {Compacted,I@6}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r10.0<1>:f      
        bfn.0xF8 (16|M0)         r44.0<1>:ud   r34.0<1;0>:ud     r99.0<0;0>:ud     r30.0<1>:ud      {I@6} // s0&s1|s2
        add (16|M0)              r46.0<1>:d    r8.0<1;1,0>:d     -32:w               {Compacted,I@5}
        mov (16|M0)              r10.0<1>:f    r42.0<1;1,0>:d                   {Compacted}
        bfn.0xF8 (16|M0)         r40.0<1>:ud   r16.0<1;0>:ud     r99.0<0;0>:ud     r58.0<1>:ud      {I@3} // s0&s1|s2
        add (16|M0)              r24.0<1>:d    r44.0<1;1,0>:d    -32:w               {Compacted,I@3}
        mov (16|M0)              r48.0<1>:f    r46.0<1;1,0>:d                   {Compacted,I@3}
        mul (16|M0)              acc2.0<1>:f   r88.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@2}
        mad (16|M0)              acc0.0<1>:f   r116.7<0;0>:f     acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        add (16|M0)              r16.0<1>:d    r40.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r86.0<1;0>:f      r48.0<1>:f       {F@3}
        mov (16|M0)              r28.0<1>:f    r24.0<1;1,0>:d                   {Compacted,I@2}
        shr (16|M0)              r40.0<1>:ud   r38.0<1;1,0>:ud   24:w              
        shr (16|M0)              r10.0<1>:ud   r38.0<1;1,0>:ud   16:w               {F@4}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r84.0<1;0>:f      r28.0<1>:f       {F@1}
        shr (16|M0)              r6.0<1>:ud    r40.0<1;1,0>:ud   r62.0<1;1,0>:d   {I@2}
        mov (16|M0)              r26.0<4>:ub   r14.0<1;1,0>:ub                 
        mov (16|M0)              r8.0<1>:f     r16.0<1;1,0>:d                   {Compacted}
        shr (16|M0)              r24.0<1>:ud   r38.0<1;1,0>:ud   8:w              
        shl (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@3}
        shr (16|M0)              r16.0<1>:ud   r10.0<1;1,0>:ud   r62.0<1;1,0>:d   {F@1}
        mov (16|M0)              r30.0<1>:f    r26.0<4;1,0>:b                   {I@4}
        mad (16|M0)              r34.0<1>:f    acc2.0<1;0>:f     r82.0<1;0>:f      r8.0<1>:f       
        and (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     48:w               {Compacted,I@2}
        shl (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    4:w               {Compacted,I@2}
        shr (16|M0)              r26.0<1>:ud   r24.0<1;1,0>:ud   r62.0<1;1,0>:d   {F@2}
        shr (16|M0)              r12.0<1>:ud   r21.0<1;1,0>:ud   24:w              
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        shr (16|M0)              r42.0<1>:ud   r38.0<1;1,0>:ud   r62.0<1;1,0>:d  
        mul (16|M0)              acc2.0<1>:f   r5.5<0;1,0>:f     r30.0<1;1,0>:f   {Compacted}
        shr (16|M0)              r8.0<1>:ud    r21.0<1;1,0>:ud   16:w               {F@2}
        and (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    48:w               {Compacted,I@6}
        shl (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    4:w               {Compacted,I@6}
        bfn.0xF8 (16|M0)         r48.0<1>:ud   r12.0<1;0>:ud     r99.0<0;0>:ud     r6.0<1>:ud       {I@6} // s0&s1|s2
        add (16|M0)              a0.0<1>:uw    r102.0<2;1,0>:uw  0xE80:uw              {A@1}
        shl (16|M0)              r42.0<1>:d    r42.0<1;1,0>:d    4:w               {Compacted,I@6}
        mad (16|M0)              r36.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r34.0<1>:f      
        bfn.0xF8 (16|M0)         r46.0<1>:ud   r8.0<1;0>:ud      r99.0<0;0>:ud     r16.0<1>:ud      {I@5} // s0&s1|s2
        and (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    48:w               {Compacted,I@5}
        add (16|M0)              r50.0<1>:d    r48.0<1;1,0>:d    -32:w               {Compacted,I@5}
        shr (16|M0)              r2.0<1>:ud    r21.0<1;1,0>:ud   8:w              
        and (16|M0)              r42.0<1>:d    r42.0<1;1,0>:d    48:w               {Compacted,I@5}
        mov (16|M0)              r18.0<1>:b    r[a0.0]<1,0>:b                  
        add (16|M0)              r52.0<1>:d    r46.0<1;1,0>:d    -32:w               {Compacted,I@6}
        mov (16|M0)              r54.0<1>:f    r50.0<1;1,0>:d                   {Compacted,I@5}
        bfn.0xF8 (16|M0)         r44.0<1>:ud   r2.0<1;0>:ud      r99.0<0;0>:ud     r26.0<1>:ud      {I@4} // s0&s1|s2
        shr (16|M0)              r28.0<1>:ud   r21.0<1;1,0>:ud   12:w              
        shr (16|M0)              r14.0<1>:ud   r21.0<1;1,0>:ud   4:w              
        shr (16|M0)              r30.0<1>:ud   r21.0<1;1,0>:ud   20:w               {F@3}
        shr (16|M0)              r32.0<1>:ud   r21.0<1;1,0>:ud   28:w              
        bfn.0xF8 (16|M0)         r34.0<1>:ud   r21.0<1;0>:ud     r99.0<0;0>:ud     r42.0<1>:ud      {A@2} // s0&s1|s2
        mov (16|M0)              r58.0<1>:f    r52.0<1;1,0>:d                   {Compacted,I@7}
        mul (16|M0)              acc2.0<1>:f   r80.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@2}
        add (16|M0)              r56.0<1>:d    r44.0<1;1,0>:d    -32:w               {Compacted,I@6}
        shr (16|M0)              r2.0<1>:ud    r10.0<1;1,0>:ud   r64.0<1;1,0>:d  
        shr (16|M0)              r20.0<1>:ud   r40.0<1;1,0>:ud   r64.0<1;1,0>:d  
        mov (16|M0)              r8.0<4>:ub    r18.0<1;1,0>:ub                 
        shr (16|M0)              r42.0<1>:ud   r24.0<1;1,0>:ud   r64.0<1;1,0>:d  
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r78.0<1;0>:f      r58.0<1>:f       {F@2}
        mov (16|M0)              r12.0<1>:f    r56.0<1;1,0>:d                   {Compacted,I@5}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     4:w               {Compacted,I@4}
        shl (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,I@4}
        shr (16|M0)              r60.0<1>:ud   r38.0<1;1,0>:ud   r64.0<1;1,0>:d  
(W)     mov (16|M0)              a0.0<1>:uw    0x0:uw                              {A@1}
        add (16|M0)              r6.0<1>:d     r34.0<1;1,0>:d    -32:w               {Compacted}
        mov (16|M0)              r22.0<1>:f    r8.0<4;1,0>:b                    {I@7}
        shl (16|M0)              r42.0<1>:d    r42.0<1;1,0>:d    4:w               {Compacted,I@6}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r76.0<1;0>:f      r12.0<1>:f       {F@2}
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     48:w               {Compacted,I@6}
        add (16|M0)              a0.0<1>:uw    r100.0<2;1,0>:uw  0xE80:uw              {A@1}
        bfn.0xEA (16|M0)         r12.0<1>:ud   r32.0<1;0>:ud     r20.0<1;0>:ud     r99.1<0>:ud      {A@1} // s0|s1&s2
        shl (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    4:w               {Compacted,I@7}
        mov (16|M0)              r24.0<1>:f    r6.0<1;1,0>:d                    {Compacted,I@6}
        mul (16|M0)              r26.0<1>:f    r5.5<0;1,0>:f     r22.0<1;1,0>:f   {Compacted}
        and (16|M0)              r42.0<1>:d    r42.0<1;1,0>:d    48:w               {Compacted,I@5}
        bfn.0xF8 (16|M0)         r6.0<1>:ud    r30.0<1;0>:ud     r99.0<0;0>:ud     r2.0<1>:ud       {A@2} // s0&s1|s2
        add (16|M0)              r22.0<1>:d    r12.0<1;1,0>:d    -32:w               {Compacted,A@1}
        mov (16|M0)              r16.0<1>:b    r[a0.0]<1,0>:b                  
        and (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    48:w               {Compacted,I@5}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r74.0<1;0>:f      r24.0<1>:f      
        bfn.0xF8 (16|M0)         r38.0<1>:ud   r28.0<1;0>:ud     r99.0<0;0>:ud     r42.0<1>:ud      {I@5} // s0&s1|s2
        add (16|M0)              r40.0<1>:d    r6.0<1;1,0>:d     -32:w               {Compacted,I@5}
        mov (16|M0)              r10.0<1>:f    r22.0<1;1,0>:d                   {Compacted,I@5}
        bfn.0xF8 (16|M0)         r34.0<1>:ud   r14.0<1;0>:ud     r99.0<0;0>:ud     r60.0<1>:ud      {I@3} // s0&s1|s2
        add (16|M0)              r24.0<1>:d    r38.0<1;1,0>:d    -32:w               {Compacted,A@2}
        mov (16|M0)              r44.0<1>:f    r40.0<1;1,0>:d                   {Compacted,I@3}
        mul (16|M0)              acc0.0<1>:f   r72.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@2}
        mad (16|M0)              acc2.0<1>:f   r36.0<1;0>:f      acc2.0<1;0>:f     r26.0<1>:f       {Compacted}
        add (16|M0)              r14.0<1>:d    r34.0<1;1,0>:d    -32:w               {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r44.0<1>:f       {F@3}
        mov (16|M0)              r17.0<4>:ub   r16.0<1;1,0>:ub                 
        mov (16|M0)              r26.0<1>:f    r24.0<1;1,0>:d                   {Compacted,I@3}
        mov (16|M0)              r28.0<1>:f    r14.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r20.0<1>:f    r17.0<4;1,0>:b                   {I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r26.0<1>:f       {F@3}
        mul (16|M0)              r6.0<1>:f     r5.5<0;1,0>:f     r20.0<1;1,0>:f   {Compacted,F@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r28.0<1>:f      
(W)     mov (16|M0)              r30.0<1>:f    0.0:f                               {Compacted}
        mad (16|M0)              r30.0<1>:f    acc2.0<1;0>:f     acc0.0<1;0>:f     r6.0<1>:f        {F@3}
(W)     add (8|M0)               r19.0<1>:f    r30.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,F@1}
(W)     mov (4|M0)               r32.0<1>:ud   r19.4<1;1,0>:ud                  {F@1}
(W)     add (4|M0)               r16.0<1>:f    r19.0<1;1,0>:f    r32.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r16.4<1>:f    r16.0<0;1,0>:f    r16.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r16.5<1>:f    r16.1<0;1,0>:f    r16.3<0;1,0>:f  
(W)     add (1|M0)               r7.0<1>:f     r16.4<0;1,0>:f    r16.5<0;1,0>:f   {F@1}
(~f1.0) goto (16|M0)                         L6640                  L6640                
L6592:
(W)     bfn.0xF8 (1|M0)          r2.0<1>:ud    r116.5<0;0>:ud    r116.4<0;0>:ud    r99.2<0>:ud      // s0&s1|s2
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r99.5<0;1,0>:d    r3.0<0;1,0>:d    {Compacted,I@1}
// Lane 0 stores the row's sum (after a reduction over the lanes) to gates[stream][row] in SLM.
(W)     send.slm (1|M0)          null     r6      r7:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L6640:
        join (16|M0)                         L6720                                
L6656:
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r99.2<0;1,0>:ud   0x7:uw             
(~f0.1) goto (16|M0)                         L6720                  L6720                
L6688:
(W)     add (1|M0)               r116.6<1>:d   r116.6<0;1,0>:d   2:w              
// Next pair of rows.
(W)     jmpi                                 L1344                                
L6720:
        join (16|M0)                         L6736                                
L6736:
// SLM fence and barrier: every gate is written before any is read.
(W)     send.slm (1|M0)          r2       r98     null:0  0x0            0x0210001F           {$1} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r98.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$1.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$2} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (16|M0)   (lt)f0.0   null<1>:w     r1.0<1;1,0>:uw    0x10:uw             
// Work-items 0..15 (one SIMD16 thread): value c of the group mixes its four streams.
(~f0.0) goto (16|M0)                         L10176                  L10176                
L6856:
        or (16|M0)               r2.0<1>:d     r117.0<0;1,0>:d   r1.0<1;1,0>:uw   {$2.src}
        sync.allrd                           ($7,$12)                
        shl (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (16|M0)              r12.0<1>:d    r5.4<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r18.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r6.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted}
(W)     shl (1|M0)               r5.5<1>:d     r5.4<0;1,0>:d     1:w              
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r7.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        add (16|M0)              r28.0<1>:d    r5.5<0;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@3}
        mov (8|M8)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r18.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        shl (16|M0)              r34.0<1>:d    r28.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r19.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r11.0<1>:w    r1.0<1;1,0>:w     2:w              
        mov (8|M8)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r32.0<1>:ud   r18.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
(W)     mov (2|M0)               r15.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r33.0<1>:ud   r19.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r54.0<1>:ud   r2.0<1;1,0>:ud    30:w              
        mov (8|M8)               r38.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r40.0<1>:ud   r34.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@7}
        mov (16|M0)              r64.0<1>:ud   r11.0<1;1,0>:uw                  {I@7}
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r41.0<1>:ud   r35.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        mad (16|M0)              r44.0<1>:d    r2.0<1;0>:d       r5.4<0;0>:d       3:w              
        mov (8|M8)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r48.0<1>:ud   r34.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
// Load norms[0..3] (same address on every lane).
(W)     send.ugm (1|M0)          r19      r15     null:0  0x0            0x0210B580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        shr (16|M0)              r62.0<1>:ud   r12.0<1;1,0>:ud   30:w              
// Load the four streams' gates of value c from SLM.
        send.slm (16|M0)         r12      r64     null:0  0x0            0x04200500           {A@1,$4} // wr:2+0, rd:2; load.slm.d32.a32
        add3 (8|M8)              r60.1<2>:ud   r14.0<1;0>:ud     r55.0<1;0>:ud     r4.5<0>:ud      
        or (16|M0)               r14.0<1>:d    r11.0<1;1,0>:uw   64:w               {$3.src}
        shl (16|M0)              r50.0<1>:d    r44.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r49.0<1>:ud   r35.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r58.1<2>:ud   r10.0<1;0>:ud     r54.0<1;0>:ud     r4.5<0>:ud      
        add3 (8|M0)              r70.1<2>:ud   r26.0<1;0>:ud     r62.0<1;0>:ud     r4.5<0>:ud      
        send.slm (16|M0)         r26      r14     null:0  0x0            0x04200500           {A@1,$5} // wr:2+0, rd:2; load.slm.d32.a32
        mov (8|M8)               r60.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               r58.0<2>:d    r8.0<1;1,0>:d                   
        shr (16|M0)              r8.0<1>:ud    r28.0<1;1,0>:ud   30:w              
        or (16|M0)               r28.0<1>:d    r11.0<1;1,0>:uw   128:w              
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r56.0<1>:ud   r50.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        send.slm (16|M0)         r14      r28     null:0  0x0            0x04200500           {A@3,$6} // wr:2+0, rd:2; load.slm.d32.a32
        add3 (8|M8)              r76.1<2>:ud   r38.0<1;0>:ud     r63.0<1;0>:ud     r4.7<0>:ud      
        or (16|M0)               r38.0<1>:d    r11.0<1;1,0>:uw   192:w              
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r57.0<1>:ud   r51.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
// Load residual[s][c] or w[s][c] (one float per lane).
        send.ugm (16|M0)         r2       r58     null:0  0x0            0x08200580           {$7} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r72.1<2>:ud   r30.0<1;0>:ud     r63.0<1;0>:ud     r4.5<0>:ud      
        add3 (8|M0)              r74.1<2>:ud   r36.0<1;0>:ud     r62.0<1;0>:ud     r4.7<0>:ud      
        add3 (8|M0)              r78.1<2>:ud   r42.0<1;0>:ud     r8.0<1;0>:ud      r4.5<0>:ud      
        add3 (8|M8)              r80.1<2>:ud   r46.0<1;0>:ud     r9.0<1;0>:ud      r4.5<0>:ud      
        add3 (8|M0)              r60.1<2>:ud   r52.0<1;0>:ud     r8.0<1;0>:ud      r4.7<0>:ud       {$7.src}
        add3 (8|M8)              r62.1<2>:ud   r18.0<1;0>:ud     r9.0<1;0>:ud      r4.7<0>:ud       {I@7}
        send.slm (16|M0)         r8       r38     null:0  0x0            0x04200500           {A@1,$8} // wr:2+0, rd:2; load.slm.d32.a32
        add3 (8|M0)              r66.1<2>:ud   r20.0<1;0>:ud     r54.0<1;0>:ud     r4.7<0>:ud      
        add3 (8|M8)              r68.1<2>:ud   r22.0<1;0>:ud     r55.0<1;0>:ud     r4.7<0>:ud      
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r78.0<2>:d    r40.0<1;1,0>:d                  
        mov (8|M8)               r80.0<2>:d    r41.0<1;1,0>:d                  
        mov (8|M0)               r66.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M8)               r68.0<2>:d    r17.0<1;1,0>:d                  
        addc (8|M0)              r58.0<1>:ud   r50.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        mul (16|M0)              acc2.0<1>:f   r12.0<1;1,0>:f    -1.442695e+00:f               {$4.dst}
        shr (16|M0)              r16.0<1>:ud   r44.0<1;1,0>:ud   30:w              
(W)     mov (1|M0)               r5.5<1>:f     0xBF317200:f                              
        mov (8|M0)               r70.0<2>:d    r24.0<1;1,0>:d                  
        mul (16|M0)              r46.0<1>:f    r26.0<1;1,0>:f    -1.442695e+00:f               {$5.dst}
        add3 (8|M0)              r64.1<2>:ud   r34.0<1;0>:ud     r16.0<1;0>:ud     r4.5<0>:ud       {I@2}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        rndz (16|M0)             r34.0<1>:f    acc2.0<1;1,0>:f                  {Compacted,I@2}
        addc (8|M8)              r59.0<1>:ud   r51.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
// Load residual[s][c] or w[s][c] (one float per lane).
        send.ugm (16|M0)         r20      r66     null:0  0x0            0x08200580           {$9} // wr:4+0, rd:2; load.ugm.d32.a64
(W)     mov (1|M0)               r5.6<1>:f     0xB5BFBE8E:f                              
        mov (8|M0)               r74.0<2>:d    r32.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$6.src}
        rndz (16|M0)             r28.0<1>:f    r46.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r64.0<2>:d    r56.0<1;1,0>:d                  
        add3 (8|M8)              r66.1<2>:ud   r10.0<1;0>:ud     r17.0<1;0>:ud     r4.5<0>:ud       {$9.src}
        mov (8|M8)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r66.0<2>:d    r57.0<1;1,0>:d                  
        mad (16|M0)              acc0.0<1>:f   -r12.0<1;0>:f     r34.0<1;0>:f      r5.5<0>:f        {Compacted,A@2}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              r56.0<1>:f    r14.0<1;1,0>:f    -1.442695e+00:f               {I@1}
        mov (8|M8)               r76.0<2>:d    r33.0<1;1,0>:d                  
        mov (8|M8)               r72.0<2>:d    r25.0<1;1,0>:d                  
        add3 (8|M0)              r50.1<2>:ud   r24.0<1;0>:ud     r16.0<1;0>:ud     r4.7<0>:ud      
        add3 (8|M8)              r52.1<2>:ud   r32.0<1;0>:ud     r17.0<1;0>:ud     r4.7<0>:ud      
        mov (8|M0)               r50.0<2>:d    r58.0<1;1,0>:d                  
        mad (16|M0)              r24.0<1>:f    acc0.0<1;0>:f     r34.0<1;0>:f      r5.6<0>:f        {Compacted,A@3}
        mov (8|M8)               r52.0<2>:d    r59.0<1;1,0>:d                  
        mad (16|M0)              acc2.0<1>:f   -r26.0<1;0>:f     r28.0<1;0>:f      r5.5<0>:f        {Compacted,F@4}
        rndz (16|M0)             r32.0<1>:f    r56.0<1;1,0>:f                   {Compacted,A@3}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (16|M0)              r58.0<1>:f    r8.0<1;1,0>:f     -1.442695e+00:f               {A@1}
        mov (8|M0)               r60.0<2>:d    r48.0<1;1,0>:d                  
        mov (8|M8)               r62.0<2>:d    r49.0<1;1,0>:d                  
// Load residual[s][c] or w[s][c] (one float per lane).
        send.ugm (16|M0)         r48      r50     null:0  0x0            0x08200580           {A@1,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        mul (16|M0)              r24.0<1>:f    r24.0<1;1,0>:f    1.442695e+00:f               {F@4}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r5.6<0>:f        {Compacted}
        mad (16|M0)              acc0.0<1>:f   -r14.0<1;0>:f     r32.0<1;0>:f      r5.5<0>:f        {Compacted,F@4}
        sync.nop                             null                             {Compacted,$10.src}
        rndz (16|M0)             r50.0<1>:f    r58.0<1;1,0>:f                   {Compacted,F@4}
// Load residual[s][c] or w[s][c] (one float per lane).
        send.ugm (16|M0)         r42      r60     null:0  0x0            0x08200580           {$11} // wr:4+0, rd:2; load.ugm.d32.a64
// sigmoid(gate) as 1 / (1 + exp(-gate)), exp and the division to full precision; the sum over streams, then / 4.
        math.exp (16|M0)         r52.0<1>:f    r34.0<1;1,0>:f                   {$12}
        mul (16|M0)              r38.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f              
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r5.6<0>:f        {Compacted}
        mad (16|M0)              acc2.0<1>:f   -r8.0<1;0>:f      r50.0<1;0>:f      r5.5<0>:f        {Compacted,F@3}
        sync.nop                             null                             {Compacted,$11.src}
        math.exp (16|M0)         r60.0<1>:f    r24.0<1;1,0>:f                   {$13}
// Load residual[s][c] or w[s][c] (one float per lane).
        send.ugm (16|M0)         r44      r64     null:0  0x0            0x08200580           {$14} // wr:4+0, rd:2; load.ugm.d32.a64
        math.exp (16|M0)         r62.0<1>:f    r28.0<1;1,0>:f                   {$15}
        mul (16|M0)              r46.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (16|M0)         r56.0<1>:f    r38.0<1;1,0>:f                   {@4,$0}
        mad (16|M0)              acc0.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r5.6<0>:f        {Compacted}
// Load residual[s][c] or w[s][c] (one float per lane).
        send.ugm (16|M0)         r22      r70     null:0  0x0            0x08200580           {$1} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (gt)f1.0   null<1>:f     r12.0<1;1,0>:f    105.0:f              
        math.exp (16|M0)         r16.0<1>:f    r32.0<1;1,0>:f                   {$2}
        mul (16|M0)              r64.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f               {$14.src}
        math.exp (16|M0)         r58.0<1>:f    r46.0<1;1,0>:f                   {@4,$4}
// Load residual[s][c] or w[s][c] (one float per lane).
        send.ugm (16|M0)         r36      r78     null:0  0x0            0x08200580           {$5} // wr:4+0, rd:2; load.ugm.d32.a64
// Load residual[s][c] or w[s][c] (one float per lane).
        send.ugm (16|M0)         r30      r74     null:0  0x0            0x08200580           {$6} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f0.1   null<1>:f     r12.0<1;1,0>:f    -105.0:f              
        cmp (16|M0)   (gt)f0.0   null<1>:f     r26.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$13.dst}
        mul (16|M0)              acc0.0<1>:f   r52.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted,$12.dst}
        math.exp (16|M0)         r24.0<1>:f    r50.0<1;1,0>:f                   {$8}
        cmp (16|M0)   (gt)f1.1   null<1>:f     r14.0<1;1,0>:f    105.0:f              
        math.exp (16|M0)         r28.0<1>:f    r64.0<1;1,0>:f                   {@5,$12}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (16|M0)              acc2.0<1>:f   r62.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted,$15.dst}
        add (16|M0)              r52.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.0)  mov (16|M0)              r52.0<1>:f    1.0:f                               {Compacted}
        cmp (16|M0)   (lt)f1.0   null<1>:f     r26.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$4.dst}
        mul (16|M0)              acc0.0<1>:f   r16.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,$2.dst}
        add (16|M0)              r62.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
(~f0.1) sel (16|M0)              r10.0<1>:f    r52.0<1;1,0>:f    inf:f               {F@4}
(f0.0)  mov (16|M0)              r62.0<1>:f    1.0:f                               {Compacted}
        cmp (16|M0)   (gt)f0.0   null<1>:f     r8.0<1;1,0>:f     105.0:f              
        sync.nop                             null                             {Compacted,$12.dst}
        mul (16|M0)              acc2.0<1>:f   r24.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted,$8.dst}
        add (16|M0)              r16.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(~f1.0) sel (16|M0)              r12.0<1>:f    r62.0<1;1,0>:f    inf:f               {F@4}
(f1.1)  mov (16|M0)              r16.0<1>:f    1.0:f                               {Compacted}
        and (16|M0)   (eq)f1.0   r32.0<1>:d    r10.0<1;1,0>:d    2139095040:d               {F@2}
        cmp (16|M0)   (lt)f1.1   null<1>:f     r8.0<1;1,0>:f     -105.0:f              
        add (16|M0)              r24.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
(f0.0)  mov (16|M0)              r24.0<1>:f    1.0:f                               {Compacted}
        cmp (16|M0)   (lt)f0.1   null<1>:f     r14.0<1;1,0>:f    -105.0:f              
(~f1.1) sel (16|M0)              r28.0<1>:f    r24.0<1;1,0>:f    inf:f               {F@2}
        cmp (16|M0)   (eq)f1.1   null<1>:d     r32.0<1;1,0>:d    0:w               {A@1}
(W)     mov (1|M0)               r5.12<1>:hf   0x1:hf                             
        cmp (16|M0)   (ge)f0.0   null<1>:d     r32.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r5.5<1>:f     0x4F800000:f                               {Compacted}
(~f0.1) sel (16|M0)              r26.0<1>:f    r16.0<1;1,0>:f    inf:f              
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r5.12<0;1,0>:uw   0x0:uw              {F@3}
        and (16|M0)   (eq)f1.1   null<1>:d     r12.0<1;1,0>:d    8388607:d              
(f1.0)  sel (16|M0)              r14.0<1>:f    r5.5<0;1,0>:f     1.0:f               {Compacted,F@2}
        and (16|M0)   (eq)f0.1   r34.0<1>:d    r12.0<1;1,0>:d    2139095040:d               {F@2}
(f0.0)  mov (16|M0)              r14.0<1>:f    0x2F800000:f                               {Compacted}
        and (16|M0)   (eq)f0.0   r8.0<1>:d     r26.0<1;1,0>:d    2139095040:d               {F@1}
(W)     mov (1|M0)               r5.13<1>:uw   f1.1<0;1,0>:uw                  
(f0.1)  sel (16|M0)              r38.0<1>:f    r5.5<0;1,0>:f     1.0:f               {Compacted}
(f0.0)  sel (16|M0)              r40.0<1>:f    r5.5<0;1,0>:f     1.0:f               {Compacted}
        cmp (16|M0)   (ge)f0.1   null<1>:d     r34.0<1;1,0>:ud   0x64000000:ud              {A@2}
(W)     mov (1|M0)               f0.0<1>:uw    r5.13<0;1,0>:uw                  {A@1}
        and (16|M0)   (eq)f1.0   null<1>:d     r10.0<1;1,0>:d    8388607:d              
(f0.1)  mov (16|M0)              r38.0<1>:f    0x2F800000:f                               {Compacted}
(f0.0)  sel (16|M0)              r46.0<1>:uw   r5.12<0;1,0>:uw   0x0:uw              {Compacted}
        and (16|M0)   (eq)f0.1   r32.0<1>:d    r28.0<1;1,0>:d    2139095040:d               {F@1}
        cmp (16|M0)   (eq)f0.0   null<1>:d     r8.0<1;1,0>:d     0:w               {Compacted}
        cmp (16|M0)   (ge)f1.1   null<1>:d     r8.0<1;1,0>:ud    0x64000000:ud             
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r5.12<0;1,0>:uw   0x0:uw             
(f0.1)  sel (16|M0)              r52.0<1>:f    r5.5<0;1,0>:f     1.0:f               {Compacted}
(W)     mov (1|M0)               r19.8<1>:uw   f0.0<0;1,0>:uw                   {Compacted,$3.dst}
        cmp (16|M0)   (eq)f1.0   null<1>:d     r34.0<1;1,0>:d    0:w              
        cmp (16|M0)   (ge)f0.1   null<1>:d     r32.0<1;1,0>:ud   0x64000000:ud              {A@1}
        and (16|M0)   (eq)f0.0   null<1>:d     r28.0<1;1,0>:d    8388607:d              
(f1.1)  mov (16|M0)              r40.0<1>:f    0x2F800000:f                               {Compacted}
        or (16|M0)    (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw {F@1}
(f1.0)  sel (16|M0)              r18.0<1>:uw   r5.12<0;1,0>:uw   0x0:uw              {Compacted}
(W)     mov (1|M0)               r19.9<1>:uw   f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               r8.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        and (16|M0)   (eq)f1.0   null<1>:d     r26.0<1;1,0>:d    8388607:d              
(W)     mov (1|M0)               f0.0<1>:uw    r19.8<0;1,0>:uw                  {I@7}
(W)     not (1|M0)               f0.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r19.9<0;1,0>:uw                  {I@5}
        mul (16|M0)              r34.0<1>:f    r2.0<1;1,0>:f     r19.0<0;1,0>:f   {Compacted,$7.dst}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r5.12<0;1,0>:uw   0x0:uw             
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r5.12<0;1,0>:uw   0x0:uw             
(f1.1)  mov (16|M0)              r52.0<1>:f    0x2F800000:f                               {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r19.8<0;1,0>:uw                  {F@1}
        or (16|M0)    (ne)f1.1   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
        cmp (16|M0)   (eq)f0.0   null<1>:d     r32.0<1;1,0>:d    0:w               {Compacted}
(W)     mov (1|M0)               r19.8<1>:uw   f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               f1.1<1>:uw    r8.0<0;1,0>:uw                   {I@7}
        mul (16|M0)              r24.0<1>:f    r10.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted}
        or (16|M0)    (ne)f1.0   null<1>:uw    r18.0<1;1,0>:uw   r46.0<1;1,0>:uw 
        mul (16|M0)              r50.0<1>:f    r12.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        math.inv (16|M0)         r24.0<1>:f    r24.0<1;1,0>:f                   {@2,$13}
(f0.0)  sel (16|M0)              r9.0<1>:uw    r5.12<0;1,0>:uw   0x0:uw              {Compacted}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r5.12<0;1,0>:uw   0x0:uw             
        mul (16|M0)              r58.0<1>:f    r26.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,F@2}
        math.inv (16|M0)         r50.0<1>:f    r50.0<1;1,0>:f                   {$15}
        mul (16|M0)              r56.0<1>:f    r22.0<1;1,0>:f    r19.1<0;1,0>:f   {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (16|M0)              acc0.0<1>:f   r34.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,A@7}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        or (16|M0)    (ne)f0.0   null<1>:uw    r9.0<1;1,0>:uw    acc2.0<1;1,0>:uw {I@3}
        mul (16|M0)              r32.0<1>:f    r28.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
        math.inv (16|M0)         r58.0<1>:f    r58.0<1;1,0>:f                   {@4,$0}
(W)     not (1|M0)               f1.1<1>:uw    r19.8<0;1,0>:uw                 
        mul (16|M0)              r22.0<1>:f    r36.0<1;1,0>:f    r19.2<0;1,0>:f   {Compacted,$5.dst}
        mul (16|M0)              r24.0<1>:f    r24.0<1;1,0>:f    acc0.0<1;1,0>:f  {$13.dst}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              acc2.0<1>:f   r56.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,A@2}
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r10.0<1;1,0>:f  
        math.inv (16|M0)         r32.0<1>:f    r32.0<1;1,0>:f                   {@5,$1}
        mul (16|M0)              r46.0<1>:f    r44.0<1;1,0>:f    r19.3<0;1,0>:f   {Compacted,$14.dst}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (16|M0)              acc0.0<1>:f   r22.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,F@5}
        mul (16|M0)              r2.0<1>:f     r24.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,F@5}
        mul (16|M0)              r50.0<1>:f    r50.0<1;1,0>:f    acc2.0<1;1,0>:f  {$15.dst}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:f     acc2.0<1;1,0>:f   r12.0<1;1,0>:f  
        sync.nop                             null                             {Compacted,$10.dst}
        mul (16|M0)              acc2.0<1>:f   r46.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted,F@5}
        mul (16|M0)              r58.0<1>:f    r58.0<1;1,0>:f    acc0.0<1;1,0>:f  {$0.dst}
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r26.0<1;1,0>:f   {I@2}
(~f0.1) sel (16|M0)              acc0.0<1>:f   r2.0<1;1,0>:f     1.0:f               {F@6}
        mul (16|M0)              r36.0<1>:f    r50.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,F@6}
        mul (16|M0)              r32.0<1>:f    r32.0<1;1,0>:f    acc2.0<1;1,0>:f  {$1.dst}
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:f     acc2.0<1;1,0>:f   r28.0<1;1,0>:f   {I@1}
        mul (16|M0)              r16.0<1>:f    r58.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,F@6}
        add (16|M0)              r8.0<1>:f     acc0.0<1;1,0>:f   0.0:f               {Compacted}
(~f1.0) sel (16|M0)              acc2.0<1>:f   r36.0<1;1,0>:f    1.0:f               {F@5}
        addc (8|M0)              r20.0<1>:ud   r6.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,Compacted,F@2}
        mul (16|M0)              r18.0<1>:f    r32.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
(~f1.1) sel (16|M0)              r2.0<1>:f     r16.0<1;1,0>:f    1.0:f              
        add (16|M0)              acc2.0<1>:f   r8.0<1;1,0>:f     acc2.0<1;1,0>:f 
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(~f0.0) sel (16|M0)              r24.0<1>:f    r18.0<1;1,0>:f    1.0:f               {F@3}
        add (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@3}
        addc (8|M8)              r21.0<1>:ud   r7.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn}
        add (16|M0)              acc2.0<1>:f   acc2.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted,F@2}
        mov (8|M8)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r36.1<2>:ud   r26.0<1;0>:ud     r54.0<1;0>:ud     r5.3<0>:ud       {I@3}
        mul (16|M0)              r34.0<1>:f    acc2.0<1;1,0>:f   0.25:f               {Compacted}
        add3 (8|M8)              r38.1<2>:ud   r30.0<1;0>:ud     r55.0<1;0>:ud     r5.3<0>:ud       {I@2}
        mov (8|M0)               r36.0<2>:d    r20.0<1;1,0>:d                  
        mov (8|M8)               r38.0<2>:d    r21.0<1;1,0>:d                  
// Store mixed[c].
        send.ugm (16|M0)         null     r36     r34:2   0x0            0x08000584           {A@1,$2} // wr:4+2, rd:0; store.ugm.d32.a64
L10176:
        join (16|M0)                         L10192                                
L10192:
(W)     mov (8|M0)               r127.0<1>:f   r98.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L10216:
(W)     mov (16|M0)              null<1>:ud    0x28E618D0:ud                             
(W)     mov (16|M0)              null<1>:ud    0xB421A6A1:ud                             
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
