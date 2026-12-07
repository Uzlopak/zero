// dense_q5k_f16(words, low, weights, y, m, k, n): a batch's Q5_K projection on the matrix engine with FP16
// activations (words) and their FP16 rounding errors (low), y[token * n + row]. Work-group of 16 subgroups of 8
// = 64 tokens x 128 rows; k in steps of 32 (one sub-block), double buffered in SLM (two Step structs, 35 KB).
// Each step every subgroup sg decodes row tile sg (lane = row) into B operands plus d * scale and -dmin * min,
// and copies token tile sg % 8's values (sg < 8) or errors into SLM with their sums; then it multiplies token
// tiles 4 (sg % 2) .. + 3 by row tiles 2 (sg / 2), + 1. 256 registers per thread. Baseline ../dense_q5k_f16.cl.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
// Prologue block read: local ids, the arguments and work-group sizes.
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r113.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r114.0<2>:b   r113.8<0;1,0>:b                  {A@1}
(W)     shl (1|M0)               r114.1<1>:d   r113.1<0;1,0>:d   6:w               {Compacted}
        mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     add (1|M0)               r6.0<1>:d     r2.0<0;1,0>:d     -1:w               {Compacted,$0.dst}
(W)     shr (1|M0)               r8.0<1>:ud    r2.1<0;1,0>:ud    1:w              
(W)     and (1|M0)               r2.12<2>:b    r114.0<0;1,0>:b   7:w               {I@5}
(W)     mov (1|M0)               r2.4<1>:d     r114.0<0;1,0>:ub                
        mov (8|M0)               r115.0<1>:d   r4.0<1;1,0>:w                    {I@5}
(W)     shl (1|M0)               r114.2<1>:d   r113.6<0;1,0>:d   7:w              
(W)     mov (1|M0)               r114.4<1>:f   0xF0F0F0F:f                              
(W)     mov (1|M0)               r3.0<1>:d     r2.12<0;1,0>:ub                  {I@4}
(W)     shr (1|M0)               r2.5<1>:ud    r2.4<0;1,0>:ud    3:w               {I@4}
(W)     shl (1|M0)               r114.3<1>:d   r2.4<0;1,0>:d     3:w              
(W)     shr (1|M0)               r2.3<1>:ud    r2.1<0;1,0>:ud    8:w              
(W)     shl (1|M0)               r156.1<1>:d   r2.4<0;1,0>:d     9:w              
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     3:w               {Compacted,I@5}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.5<0;1,0>:d     0:w               {I@5}
        add (8|M0)               r159.0<1>:d   r114.3<0;1,0>:d   r115.0<1;1,0>:d  {Compacted,I@5}
(W)     shl (1|M0)               r156.2<1>:d   r3.0<0;1,0>:d     10:w               {Compacted}
(W)     shl (1|M0)               r156.3<1>:d   r2.5<0;1,0>:d     9:w              
(W)     or (1|M0)                r3.2<1>:d     r3.1<0;1,0>:d     r114.1<0;1,0>:d  {I@5}
        add (8|M0)               r160.0<1>:d   r3.1<0;1,0>:d     r115.0<1;1,0>:d  {Compacted}
        shl (8|M0)               r159.0<1>:d   r159.0<1;1,0>:d   2:w               {Compacted,I@5}
(W)     shl (1|M0)               r3.0<1>:d     r2.5<0;1,0>:d     8:w               {Compacted}
(W&f0.1) sel (1|M0)              r2.6<1>:d     r1.0<0;1,0>:d     r1.2<0;1,0>:d   
        add (8|M0)               r5.0<1>:d     r3.2<0;1,0>:d     r115.0<1;1,0>:d  {Compacted,I@5}
(W&f0.1) sel (1|M0)              r2.7<1>:d     r1.1<0;1,0>:d     r1.3<0;1,0>:d   
        shl (8|M0)               r160.0<1>:d   r160.0<1;1,0>:d   2:w               {Compacted,I@6}
(W)     shr (1|M0)               r114.5<1>:ud  r2.1<0;1,0>:ud    5:w              
(W)     add (1|M0)               r156.4<1>:d   r3.0<0;1,0>:d     268452864:d               {I@6}
        sel (8|M0)    (lt)f0.0   r7.0<1>:ud    r5.0<1;1,0>:ud    r6.0<0;1,0>:ud   {Compacted,I@5}
        mul (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    r8.0<0;1,0>:uw   {I@1}
        mach (8|M0)              r10.0<1>:ud   r7.0<1;1,0>:ud    r8.0<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@2}
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r12.0<1>:ud   r9.0<1;1,0>:ud    30:w              
        addc (8|M0)              r116.0<1>:ud  r11.0<1;1,0>:ud   r2.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r3.2<2>:d     r116.0<0;1,0>:d                  {I@2}
        add3 (8|M0)              r117.0<1>:ud  acc0.0<1;0>:ud    r13.0<1;0>:ud     r2.7<0>:ud       {I@2}
(W)     mov (1|M0)               r7.0<2>:d     r116.1<0;1,0>:d                 
(W)     mov (1|M0)               r2.6<2>:d     r116.2<0;1,0>:d                 
(W)     mov (1|M0)               r3.3<2>:d     r117.0<0;1,0>:d                  {I@3}
(W)     mov (1|M0)               r7.1<2>:f     r117.1<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r2.7<2>:d     r117.2<0;1,0>:d                 
(W)     mov (2|M0)               r4.0<1>:ud    r3.2<1;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r3.3<2>:f     r117.3<0;1,0>:f                  {Compacted,I@1}
(W)     mov (1|M0)               r3.2<2>:d     r116.3<0;1,0>:d                 
(W)     mov (2|M0)               r8.0<1>:f     r7.0<1;1,0>:f                    {Compacted,F@2}
(W)     mov (2|M0)               r9.0<1>:ud    r2.6<1;1,0>:ud                  
// Step 0: block read of one token's 16 value or error dwords (address broadcast from its lane).
(W)     send.ugm (1|M0)          r5       r4      null:0  0x0            0x0220D580           {$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r2.7<2>:d     r117.5<0;1,0>:d                 
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r4.0<1>:ud    r3.2<1;1,0>:ud                   {A@2}
        sync.nop                             null                             {Compacted,F@1}
// Step 0: block read of one token's 16 value or error dwords (address broadcast from its lane).
(W)     send.ugm (1|M0)          r14      r8      null:0  0x0            0x0220D580           {$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Step 0: block read of one token's 16 value or error dwords (address broadcast from its lane).
(W)     send.ugm (1|M0)          r10      r9      null:0  0x0            0x0220D580           {A@3,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r3.3<2>:d     r117.6<0;1,0>:d                 
(W)     mov (1|M0)               r3.2<2>:d     r116.6<0;1,0>:d                 
        sync.nop                             null                             {Compacted,$2.src}
// Step 0: block read of one token's 16 value or error dwords (address broadcast from its lane).
(W)     send.ugm (1|M0)          r7       r4      null:0  0x0            0x0220D580           {A@3,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r2.6<2>:d     r116.5<0;1,0>:d                 
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r4.0<1>:ud    r3.2<1;1,0>:ud                   {I@2}
(W)     and (1|M0)               r3.8<2>:b     r114.0<0;1,0>:b   -2:w              
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r9.0<1>:ud    r2.6<1;1,0>:ud                   {I@3}
(W)     mov (1|M0)               r156.0<1>:d   r3.8<0;1,0>:ub                   {I@2}
        mov (8|M0)               r118.0<1>:f   r5.0<1;1,0>:f                    {Compacted,$1.dst}
(W)     mov (1|M0)               r5.1<2>:d     r117.4<0;1,0>:d                  {F@1}
(W)     mov (1|M0)               r5.0<2>:d     r116.4<0;1,0>:d                 
        mov (8|M0)               r126.0<1>:f   r6.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r120.0<1>:f   r10.0<1;1,0>:f                   {Compacted,$3.dst}
        mov (8|M0)               r128.0<1>:f   r11.0<1;1,0>:f                   {Compacted}
// Step 0: block read of one token's 16 value or error dwords (address broadcast from its lane).
(W)     send.ugm (1|M0)          r10      r9      null:0  0x0            0x0220D580           {A@1,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r6.0<1>:f     r5.0<1;1,0>:f                    {Compacted,A@1}
        mov (8|M0)               r121.0<1>:f   r7.0<1;1,0>:f                    {Compacted,$4.dst}
        mov (8|M0)               r129.0<1>:f   r8.0<1;1,0>:f                    {Compacted}
// Step 0: block read of one token's 16 value or error dwords (address broadcast from its lane).
(W)     send.ugm (1|M0)          r7       r4      null:0  0x0            0x0220D580           {A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r5.1<2>:d     r117.7<0;1,0>:d                 
// Step 0: block read of one token's 16 value or error dwords (address broadcast from its lane).
(W)     send.ugm (1|M0)          r12      r6      null:0  0x0            0x0220D580           {$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r5.0<2>:d     r116.7<0;1,0>:d                 
        add3 (8|M0)              r9.0<1>:d     r114.2<0;0>:d     r114.3<0;0>:d     r115.0<1>:d      {$5.src}
        mov (8|M0)               r119.0<1>:f   r14.0<1;1,0>:f                   {Compacted,$2.dst}
        mov (8|M0)               r127.0<1>:f   r15.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (2|M0)               r6.0<1>:f     r5.0<1;1,0>:f                    {Compacted,A@2}
        mul (8|M0)               acc0.0<1>:ud  r9.0<1;1,0>:ud    r2.6<0;1,0>:uw   {I@1}
        mov (8|M0)               r123.0<1>:f   r10.0<1;1,0>:f                   {Compacted,$5.dst}
        mov (8|M0)               r131.0<1>:f   r11.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r132.0<1>:f   r8.0<1;1,0>:f                    {Compacted,$6.dst}
        mach (8|M0)              r8.0<1>:ud    r9.0<1;1,0>:ud    r2.3<0;1,0>:ud   {AccWrEn,Compacted,F@1}
        mov (8|M0)               r122.0<1>:f   r12.0<1;1,0>:f                   {Compacted,$7.dst}
        mov (8|M0)               r130.0<1>:f   r13.0<1;1,0>:f                   {Compacted}
// Step 0: block read of one token's 16 value or error dwords (address broadcast from its lane).
(W)     send.ugm (1|M0)          r12      r6      null:0  0x0            0x0220D580           {A@1,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r124.0<1>:f   r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        sync.nop                             null                             {Compacted,$8.src}
        mul (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     0xB0:uw              {I@2}
(W)     shl (1|M0)               r2.3<1>:d     r2.4<0;1,0>:d     2:w              
        mul (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    0xB0:uw              {I@3}
(W)     and (1|M0)               r114.6<1>:d   r2.3<0;1,0>:d     4:w               {I@2}
        mach (8|M0)              r5.0<1>:ud    r7.0<1;1,0>:ud    0xB0:ud              {AccWrEn,Compacted}
(W)     or (1|M0)                r2.3<1>:d     r156.2<0;1,0>:d   268443648:d              
(W)     shl (1|M0)               r114.7<1>:d   r114.6<0;1,0>:d   3:w               {I@3}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r10.0<1>:d    r5.0<1;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@4}
        addc (8|M0)              r134.0<1>:ud  r4.0<1;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r135.0<1>:ud  acc0.0<1;0>:ud    r10.0<1;0>:ud     r1.5<0>:ud       {I@2}
        addc (8|M0)              r9.0<1>:ud    r134.0<1;1,0>:ud  0x30:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r4.0<1>:ud    r134.0<1;1,0>:ud  0x10:ud              {AccWrEn,Compacted}
        add (8|M0)               r16.1<2>:ud   r11.0<1;1,0>:ud   r135.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r16.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r6.1<2>:ud    r5.0<1;1,0>:ud    r135.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r4.0<1;1,0>:d                   
// Step 0: the row's 32 nibble bytes of the sub-block pair.
        send.ugm (8|M0)          r18      r16     null:0  0x0            0x04804580           {A@3,$9} // wr:2+0, rd:8; load.ugm.d32x8.a64
// Step 0: the row's 32 bytes of fifth bits.
        send.ugm (8|M0)          r26      r6      null:0  0x0            0x04804580           {A@1,$10} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r125.0<1>:f   r12.0<1;1,0>:f                   {Compacted,$8.dst}
        mov (8|M0)               r133.0<1>:f   r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r12.0<2>:d    r134.0<1;1,0>:d                  {A@1}
        mov (8|M0)               r12.1<2>:d    r135.0<1;1,0>:d                 
// Step 0: the row's block header: d and dmin (halves), then 12 bytes of 6-bit scales and mins.
        send.ugm (8|M0)          r136     r12     null:0  0x0            0x04403580           {A@1,$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r140.0<1>:f   r18.0<1;1,0>:f                   {Compacted,$9.dst}
        mov (8|M0)               r142.0<1>:f   r20.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r141.0<1>:f   r19.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r143.0<1>:f   r21.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r148.0<1>:f   r26.0<1;1,0>:f                   {Compacted,$10.dst}
        mov (8|M0)               r150.0<1>:f   r28.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r149.0<1>:f   r27.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r151.0<1>:f   r29.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r152.0<1>:f   r30.0<1;1,0>:f                   {Compacted}
        shl (8|M0)               r8.0<1>:d     r148.0<1;1,0>:d   4:w               {Compacted,F@5}
        shl (8|M0)               r5.0<1>:d     r150.0<1;1,0>:d   4:w               {Compacted,F@4}
        shl (8|M0)               r9.0<1>:d     r149.0<1;1,0>:d   4:w               {Compacted,F@3}
        mov (8|M0)               r153.0<1>:f   r31.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r154.0<1>:f   r32.0<1;1,0>:f                   {Compacted}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     269488144:d               {I@3}
        shl (8|M0)               r4.0<1>:d     r151.0<1;1,0>:d   4:w               {Compacted,F@4}
        shl (8|M0)               r6.0<1>:d     r152.0<1;1,0>:d   4:w               {Compacted,F@3}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     269488144:d               {I@5}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    r140.0<1;0>:ud    r114.4<0;0>:ud    r8.0<1>:ud       {I@5} // s0&s1|s2
        mov (8|M0)               r144.0<1>:f   r22.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r155.0<1>:f   r33.0<1;1,0>:f                   {Compacted}
        shl (8|M0)               r7.0<1>:d     r153.0<1;1,0>:d   4:w               {Compacted,F@4}
        shl (8|M0)               r10.0<1>:d    r154.0<1;1,0>:d   4:w               {Compacted,F@3}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     269488144:d               {I@7}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     269488144:d               {I@7}
        sync.nop                             null                             {Compacted,$11.src}
        bfn.0xF8 (8|M0)          r13.0<1>:ud   r142.0<1;0>:ud    r114.4<0;0>:ud    r5.0<1>:ud       {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r141.0<1;0>:ud    r114.4<0;0>:ud    r9.0<1>:ud       {I@7} // s0&s1|s2
        mov (8|M0)               r5.0<4>:ub    r8.3<4;1,0>:ub                   {I@7}
        mov (8|M0)               r145.0<1>:f   r23.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r146.0<1>:f   r24.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r31.0<4>:ub   r8.2<4;1,0>:ub                  
        shl (8|M0)               r11.0<1>:d    r155.0<1;1,0>:d   4:w               {Compacted,F@3}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     269488144:d               {I@7}
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    269488144:d               {I@7}
        bfn.0xF8 (8|M0)          r16.0<1>:ud   r143.0<1;0>:ud    r114.4<0;0>:ud    r4.0<1>:ud       {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r17.0<1>:ud   r144.0<1;0>:ud    r114.4<0;0>:ud    r6.0<1>:ud       {I@7} // s0&s1|s2
        mov (8|M0)               r4.0<2>:hf    r5.0<4;1,0>:ub                   {A@2}
        mov (8|M0)               r6.0<4>:ub    r12.1<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r13.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r147.0<1>:f   r25.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r22.0<2>:hf   r31.0<4;1,0>:ub                 
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    269488144:d              
        bfn.0xF8 (8|M0)          r18.0<1>:ud   r145.0<1;0>:ud    r114.4<0;0>:ud    r7.0<1>:ud       // s0&s1|s2
        bfn.0xF8 (8|M0)          r19.0<1>:ud   r146.0<1;0>:ud    r114.4<0;0>:ud    r10.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r21.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r29.0<4>:ub   r8.1<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r12.2<4;1,0>:ub                 
        mov (8|M0)               r22.1<2>:uw   r4.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {A@5}
        mov (8|M0)               r10.0<4>:ub   r12.3<4;1,0>:ub                 
        mov (8|M0)               r8.0<4>:ub    r13.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r4.0<2>:hf    r5.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r6.0<4>:ub    r13.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r23.0<2>:hf   r12.0<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r20.0<1>:ud   r147.0<1;0>:ud    r114.4<0;0>:ud    r11.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r25.0<2>:hf   r13.0<4;1,0>:ub                 
        mov (8|M0)               r24.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r23.1<2>:uw   r7.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {A@2}
        mov (8|M0)               r30.0<2>:hf   r29.0<4;1,0>:ub                 
        mov (8|M0)               r26.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r25.1<2>:uw   r4.0<2;1,0>:uw                   {F@5}
        mov (8|M0)               r9.0<4>:ub    r16.1<4;1,0>:ub                  {F@4}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r8.0<4>:ub    r17.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r4.0<4>:ub    r16.3<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r17.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r24.1<2>:uw   r11.0<2;1,0>:uw                 
        mov (8|M0)               r21.1<2>:uw   r30.0<2;1,0>:uw                 
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r26.1<2>:uw   r7.0<2;1,0>:uw                  
        mov (8|M0)               r11.0<4>:ub   r16.2<4;1,0>:ub                 
        mov (8|M0)               r30.0<2>:hf   r8.0<4;1,0>:ub                   {A@3}
        mov (8|M0)               r5.0<2>:hf    r4.0<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r17.3<4;1,0>:ub                  {F@3}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r8.0<4>:ub    r19.1<4;1,0>:ub                  {F@3}
        mov (8|M0)               r4.0<4>:ub    r18.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r6.0<4>:ub    r18.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r27.0<2>:hf   r16.0<4;1,0>:ub                 
        mov (8|M0)               r29.0<2>:hf   r17.0<4;1,0>:ub                 
        mov (8|M0)               r28.0<2>:hf   r11.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r27.1<2>:uw   r10.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r29.1<2>:uw   r7.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r28.1<2>:uw   r5.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r11.0<4>:ub   r18.2<4;1,0>:ub                 
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {A@4}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r5.0<2>:hf    r4.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                  
        mov (8|M0)               r6.0<4>:ub    r20.1<4;1,0>:ub                  {F@3}
        mov (8|M0)               r4.0<4>:ub    r19.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r8.0<4>:ub    r20.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r14.0<1>:f    r136.0<1;1,0>:f                  {Compacted,$11.dst}
        mov (8|M0)               r157.0<1>:f   r137.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r31.0<2>:hf   r18.0<4;1,0>:ub                 
        mov (8|M0)               r33.0<2>:hf   r19.0<4;1,0>:ub                 
        mov (8|M0)               r32.0<2>:hf   r11.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r31.1<2>:uw   r5.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r33.1<2>:uw   r9.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r32.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r11.0<4>:ub   r20.2<4;1,0>:ub                 
        mov (8|M0)               r5.0<2>:hf    r4.0<4;1,0>:ub                   {A@4}
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r30.1<2>:uw   r10.0<2;1,0>:uw                 
        and (8|M0)               r4.0<1>:d     r157.0<1;1,0>:d   63:w               {Compacted,F@3}
        mov (8|M0)               r8.0<1>:uw    r14.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r10.0<4>:ub   r19.2<4;1,0>:ub                 
        mov (8|M0)               r35.0<2>:hf   r20.0<4;1,0>:ub                 
        mov (8|M0)               r36.0<2>:hf   r11.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r35.1<2>:uw   r7.0<2;1,0>:uw                   {A@2}
        mov (8|M0)               r36.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:ud                   {Compacted,A@2}
        mov (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:hf                  
        mov (8|M0)               r34.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r34.1<2>:uw   r5.0<2;1,0>:uw                   {F@1}
(W)     or (1|M0)                r5.0<1>:d     r156.1<0;1,0>:d   268435456:d              
(W)     or (1|M0)                r6.0<1>:d     r156.1<0;1,0>:d   268435712:d              
        and (8|M0)               r158.0<1>:d   r138.0<1;1,0>:d   63:w               {Compacted}
        mov (8|M0)               r11.0<1>:uw   r14.1<2;1,0>:uw                 
        add (8|M0)               r10.0<1>:d    r159.0<1;1,0>:d   268451840:d              
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,I@7}
// SLM block write: the row tile's low B operand (k-pairs 0-7, dword i * 8 + lane).
(W)     send.slm (1|M0)          null     r5      r21:8   0x0            0x0200E704           {A@5,$12} // wr:1+8, rd:0; store.slm.d64x32t.a32
// SLM block write: the row tile's high B operand (k-pairs 8-15).
(W)     send.slm (1|M0)          null     r6      r29:8   0x0            0x0200E704           {A@4,$13} // wr:1+8, rd:0; store.slm.d64x32t.a32
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r5.0<1>:f     r158.0<1;1,0>:ud                 {Compacted,I@3}
        mov (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:hf                  {I@2}
// SLM store: the row's d * scale for this sub-block.
        send.slm (8|M0)          null     r10     r9:1    0x0            0x02000504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32.a32
(W)     mov (8|M0)               r9.0<1>:f     7.826805e-03:f                               {$14.src}
        add (8|M0)               r4.0<1>:d     r159.0<1;1,0>:d   268452352:d              
(W)     add (1|M0)               r6.0<1>:d     r2.3<0;1,0>:d     r156.3<0;1,0>:d  {$13.src}
        mul (8|M0)               r5.0<1>:f     -acc0.0<1;1,0>:f  r5.0<1;1,0>:f    {Compacted,F@3}
        mov (8|M0)               r10.0<1>:f    r9.0<0;1,0>:f                    {Compacted,F@2}
        mov (8|M0)               r11.0<1>:d    r9.1<0;1,0>:d                   
        mov (8|M0)               r12.0<1>:d    r9.2<0;1,0>:d                   
        mov (8|M0)               r13.0<1>:d    r9.3<0;1,0>:d                   
        mov (8|M0)               r14.0<1>:d    r9.4<0;1,0>:d                   
        mov (8|M0)               r15.0<1>:d    r9.5<0;1,0>:d                   
        mov (8|M0)               r16.0<1>:d    r9.6<0;1,0>:d                   
        mov (8|M0)               r17.0<1>:d    r9.7<0;1,0>:d                   
        mov (8|M0)               r26.0<1>:f    r9.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r27.0<1>:d    r9.1<0;1,0>:d                   
        mov (8|M0)               r28.0<1>:d    r9.2<0;1,0>:d                   
        mov (8|M0)               r29.0<1>:d    r9.3<0;1,0>:d                   
        sync.nop                             null                             {Compacted,A@2}
// DPAS with ones: the token tile's low 16 values (or errors) summed per token.
        dpas.8x8 (8|M0)          r18:f         null:f            r10:hf            r118.0:hf        {$15}
        mov (8|M0)               r30.0<1>:d    r9.4<0;1,0>:d                   
        mov (8|M0)               r31.0<1>:d    r9.5<0;1,0>:d                   
        mov (8|M0)               r32.0<1>:d    r9.6<0;1,0>:d                   
        mov (8|M0)               r33.0<1>:d    r9.7<0;1,0>:d                   
// SLM store: the row's -dmin * min for this sub-block.
        send.slm (8|M0)          null     r4      r5:1    0x0            0x02000504           {$0} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r4.0<1>:w     0x76543210:v                               {$0.src}
(W)     mov (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f                    {Compacted}
(W)     or (1|M0)                r8.0<1>:d     r6.0<0;1,0>:d     256:w               {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r4.0<1;1,0>:w     1:w               {I@2}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r4.0<1;1,0>:w     2:w              
        sync.nop                             null                             {Compacted,F@1}
// SLM block write: the token tile's low A operand (dword i * 8 + l = k-pair l of token i).
(W)     send.slm (1|M0)          null     r7      r118:8  0x0            0x0200E704           {$1} // wr:1+8, rd:0; store.slm.d64x32t.a32
        cmp (8|M0)    (eq)f1.0   null<1>:w     r4.0<1;1,0>:w     6:w              
// SLM block write: the token tile's high A operand.
(W)     send.slm (1|M0)          null     r8      r126:8  0x0            0x0200E704           {A@4,$2} // wr:1+8, rd:0; store.slm.d64x32t.a32
(W)     mov (1|M0)               r254.13<1>:uw  f0.1<0;1,0>:uw                 
(W)     mov (1|M0)               r254.12<1>:uw  f1.1<0;1,0>:uw                 
// DPAS with ones, accumulated: each token's sum of the 32 values (or errors).
        dpas.8x8 (8|M0)          r18:f         r18:f             r26:hf            r126.0:hf        {$15}
(f0.1)  sel (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r18.0<1;1,0>:f   {$15.dst}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r4.0<1;1,0>:w     3:w               {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r20.0<1;1,0>:f    acc0.0<1;1,0>:f 
        cmp (8|M0)    (eq)f1.1   null<1>:w     r4.0<1;1,0>:w     4:w               {F@1}
(W)     mov (1|M0)               r5.0<1>:f     0x10004400:f                              
(W)     mov (1|M0)               r254.11<1>:uw  f0.1<0;1,0>:uw                 
(f0.1)  sel (8|M0)               r7.0<1>:f     r21.0<1;1,0>:f    acc0.0<1;1,0>:f  {$1.src}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r4.0<1;1,0>:w     5:w               {F@1}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r160.0<1;0>:d     r5.0<0>:d       
(f1.1)  mov (8|M0)               r7.0<1>:f     r22.0<1;1,0>:f                  
(W)     mov (1|M0)               r254.10<1>:uw  f1.1<0;1,0>:uw                 
(W)     mov (1|M0)               r114.1<1>:uw  f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  mov (8|M0)               r7.0<1>:f     r23.0<1;1,0>:f                  
        cmp (8|M0)    (eq)f0.1   null<1>:w     r4.0<1;1,0>:w     7:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:f     r24.0<1;1,0>:f                  
(f0.1)  mov (8|M0)               r7.0<1>:f     r25.0<1;1,0>:f                  
// SLM store: lane i's token sum (element i of the ones product).
        send.slm (8|M0)          null     r6      r7:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$2.src}
// SLM fence, then the barrier: the step's buffer is written before anyone reads it.
(W)     send.slm (1|M0)          r8       r113    null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r9.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r9.10<1>:ub   r113.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r8.0<1;1,0>:ud                   {$4.dst}
// Signal the work-group barrier.
(W)     send.gtwy (1|M0)         null     r9      null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
// Wait at the barrier.
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r114.5<0;1,0>:d   0:w              
(~f0.0) goto (8|M0)                          L5152                  L5152                
L4368:
        mov (8|M0)               r161.0<1>:ud  0x0:ud                             
        mov (8|M0)               r162.0<1>:ud  0x0:ud                             
        mov (8|M0)               r163.0<1>:ud  0x0:ud                             
        mov (8|M0)               r164.0<1>:ud  0x0:ud                             
        mov (8|M0)               r165.0<1>:ud  0x0:ud                             
        mov (8|M0)               r166.0<1>:ud  0x0:ud                             
        mov (8|M0)               r167.0<1>:ud  0x0:ud                             
        mov (8|M0)               r168.0<1>:ud  0x0:ud                             
        mov (8|M0)               r169.0<1>:ud  0x0:ud                             
        mov (8|M0)               r170.0<1>:ud  0x0:ud                             
        mov (8|M0)               r171.0<1>:ud  0x0:ud                             
        mov (8|M0)               r172.0<1>:ud  0x0:ud                             
        mov (8|M0)               r173.0<1>:ud  0x0:ud                             
        mov (8|M0)               r174.0<1>:ud  0x0:ud                             
        mov (8|M0)               r175.0<1>:ud  0x0:ud                             
        mov (8|M0)               r176.0<1>:ud  0x0:ud                             
        mov (8|M0)               r177.0<1>:ud  0x0:ud                             
        mov (8|M0)               r178.0<1>:ud  0x0:ud                             
        mov (8|M0)               r179.0<1>:ud  0x0:ud                             
        mov (8|M0)               r180.0<1>:ud  0x0:ud                             
        mov (8|M0)               r181.0<1>:ud  0x0:ud                             
        mov (8|M0)               r182.0<1>:ud  0x0:ud                             
        mov (8|M0)               r183.0<1>:ud  0x0:ud                             
        mov (8|M0)               r184.0<1>:ud  0x0:ud                             
        mov (8|M0)               r185.0<1>:ud  0x0:ud                             
        mov (8|M0)               r186.0<1>:ud  0x0:ud                             
        mov (8|M0)               r187.0<1>:ud  0x0:ud                             
        mov (8|M0)               r188.0<1>:ud  0x0:ud                             
        mov (8|M0)               r189.0<1>:ud  0x0:ud                             
        mov (8|M0)               r190.0<1>:ud  0x0:ud                             
        mov (8|M0)               r191.0<1>:ud  0x0:ud                             
        mov (8|M0)               r192.0<1>:ud  0x0:ud                             
        mov (8|M0)               r193.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r194.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r195.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r196.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r197.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r198.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r199.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r200.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r201.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r202.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r203.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r204.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r205.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r206.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r207.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r208.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r209.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r210.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r211.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r212.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r213.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r214.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r215.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r216.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r217.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r218.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r219.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r220.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r221.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r222.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r223.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r224.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L5152                  L14296                
L5152:
        join (8|M0)                          L14296                                
L5168:
(W)     shl (1|M0)               r4.0<1>:d     r156.0<0;1,0>:d   3:w               {Compacted}
(W)     or (1|M0)                r6.0<2>:b     r114.0<0;1,0>:b   1:w               {$3.src}
        shl (8|M0)               r3.0<1>:d     r158.0<1;1,0>:d   8:w               {Compacted}
(W)     mov (1|M0)               r2.3<1>:d     63:w                              
(W)     or (1|M0)                r10.0<1>:d    r114.6<0;1,0>:d   1:w               {Compacted}
        add (8|M0)               r5.0<1>:d     r4.0<0;1,0>:d     r115.0<1;1,0>:d  {Compacted,I@5}
(W)     or (1|M0)                r12.0<1>:d    r114.6<0;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               r7.0<1>:d     r6.0<0;1,0>:ub                   {I@6}
(W)     or (1|M0)                r4.0<1>:d     r114.6<0;1,0>:d   3:w               {Compacted}
        bfn.0xEA (8|M0)          r226.0<1>:ud  r3.0<1;0>:ud      r157.0<1;0>:ud    r2.3<0>:ud       {I@6} // s0|s1&s2
(W)     shl (1|M0)               r10.1<1>:d    r10.0<0;1,0>:d    3:w               {Compacted,I@6}
(W)     shl (1|M0)               r2.3<1>:d     r12.0<0;1,0>:d    3:w               {Compacted,I@5}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     3:w               {Compacted,I@5}
(W)     shl (1|M0)               r4.1<1>:d     r4.0<0;1,0>:d     3:w               {Compacted,I@5}
        or (8|M0)                acc2.0<1>:d   r114.7<0;1,0>:d   r115.0<1;1,0>:d 
        addc (8|M0)              r227.0<1>:ud  r116.0<1;1,0>:ud  0x40:ud              {AccWrEn,Compacted}
        add (8|M0)               acc4.0<1>:d   r10.1<0;1,0>:d    r115.0<1;1,0>:d  {I@6}
        add (8|M0)               acc6.0<1>:d   r2.3<0;1,0>:d     r115.0<1;1,0>:d  {I@6}
        add (8|M0)               r8.0<1>:d     r7.1<0;1,0>:d     r115.0<1;1,0>:d  {Compacted,I@6}
        add (8|M0)               r6.0<1>:d     r4.1<0;1,0>:d     r115.0<1;1,0>:d  {Compacted,I@6}
        mov (8|M0)               r225.0<1>:d   r136.0<1;1,0>:d                 
(W)     shl (1|M0)               r156.5<1>:d   r156.0<0;1,0>:d   9:w               {Compacted}
(W)     shl (1|M0)               r156.7<1>:d   r114.6<0;1,0>:d   10:w              
(W)     add (1|M0)               r232.3<1>:d   r156.2<0;1,0>:d   268443648:d              
(W)     add (1|M0)               r232.4<1>:d   r156.2<0;1,0>:d   r156.3<0;1,0>:d 
(W)     mov (1|M0)               r232.5<1>:d   15:w                              
(W)     mov (1|M0)               r232.6<1>:d   1:w                              
        mov (8|M0)               r217.0<1>:ud  0x0:ud                              {F@7}
        mov (8|M0)               r218.0<1>:ud  0x0:ud                              {F@7}
        mov (8|M0)               r219.0<1>:ud  0x0:ud                              {F@6}
        mov (8|M0)               r220.0<1>:ud  0x0:ud                              {F@5}
        mov (8|M0)               r221.0<1>:ud  0x0:ud                              {F@4}
        mov (8|M0)               r222.0<1>:ud  0x0:ud                              {F@3}
        mov (8|M0)               r223.0<1>:ud  0x0:ud                              {F@2}
        mov (8|M0)               r224.0<1>:ud  0x0:ud                              {F@1}
        mov (8|M0)               r209.0<1>:ud  0x0:ud                             
        mov (8|M0)               r210.0<1>:ud  0x0:ud                             
        mov (8|M0)               r211.0<1>:ud  0x0:ud                             
        mov (8|M0)               r212.0<1>:ud  0x0:ud                             
        mov (8|M0)               r213.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r214.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r215.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r216.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r201.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r202.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r203.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r204.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r205.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r206.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r207.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r208.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r193.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r194.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r195.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r196.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r197.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r198.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r199.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r200.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r185.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r186.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r187.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r188.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r189.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r190.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r191.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r192.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r177.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r178.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r179.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r180.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r181.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r182.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r183.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r184.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r169.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r170.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r171.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r172.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r173.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r174.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r175.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r176.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r161.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r162.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r163.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r164.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r165.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r166.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r167.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r168.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r232.7<1>:d   0:w                              
(W)     shl (1|M0)               r232.0<1>:d   r10.0<0;1,0>:d    10:w               {Compacted}
        shl (8|M0)               r229.0<1>:d   r5.0<1;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r232.1<1>:d   r12.0<0;1,0>:d    10:w               {Compacted}
(W)     shl (1|M0)               r156.6<1>:d   r7.0<0;1,0>:d     9:w               {Compacted}
(W)     shl (1|M0)               r232.2<1>:d   r4.0<0;1,0>:d     10:w               {Compacted}
        shl (8|M0)               r231.0<1>:d   acc2.0<1;1,0>:d   2:w              
        add (8|M0)               r228.0<1>:ud  acc0.0<1;1,0>:ud  r117.0<1;1,0>:ud
        shl (8|M0)               r233.0<1>:d   acc4.0<1;1,0>:d   2:w              
        shl (8|M0)               r234.0<1>:d   acc6.0<1;1,0>:d   2:w              
        shl (8|M0)               r230.0<1>:d   r8.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r235.0<1>:d   r6.0<1;1,0>:d     2:w               {Compacted}
// Loop over the k / 32 steps: load step s + 1, multiply step s from SLM, store step s + 1, barrier.
L6232:
(W)     add (1|M0)               r236.1<1>:d   r232.7<0;1,0>:d   1:w              
(W)     and (1|M0)               r236.0<1>:d   r232.7<0;1,0>:d   1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r236.1<0;1,0>:ud  r114.5<0;1,0>:ud {I@2}
// The last step loads nothing.
(~f0.0) goto (8|M0)                          L7928                  L7928                
L6288:
(W)     shl (1|M0)               r2.3<1>:d     r232.7<0;1,0>:d   4:w              
(W)     and (1|M0)               r236.2<1>:d   r236.1<0;1,0>:d   7:w              
(W)     asr (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     31:w               {I@2}
(W)     shl (1|M0)               r2.5<1>:d     r2.3<0;1,0>:d     2:w              
(W)     shr (1|M0)               r3.0<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     shr (1|M0)               r2.3<1>:ud    r236.1<0;1,0>:ud  3:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r236.2<0;1,0>:ud  0x4:uw              {I@5}
(W)     shl (1|M0)               r3.1<1>:d     r2.4<0;1,0>:d     2:w               {I@5}
        addc (8|M0)              r5.0<1>:ud    r2.5<0;1,0>:ud    r227.0<1;1,0>:ud {AccWrEn,Compacted,I@5}
(W)     shl (1|M0)               r236.3<1>:d   r236.2<0;1,0>:d   3:w              
        sync.nop                             null                             {Compacted,$9.src}
(W)     or (1|M0)                r4.0<1>:d     r3.1<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
(W)     mov (1|M0)               r7.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@3}
(W)     mov (1|M0)               r11.0<2>:d    r5.1<0;1,0>:d                    {$6.src}
(W)     mov (1|M0)               r2.4<2>:d     r5.2<0;1,0>:d                   
        add3 (8|M0)              r6.0<1>:ud    acc0.0<1;0>:ud    r4.0<0;0>:ud      r228.0<1>:ud     {I@3}
(W)     mov (1|M0)               r4.0<2>:d     r5.3<0;1,0>:d                   
(W)     mov (1|M0)               r7.1<2>:d     r6.0<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r11.1<2>:f    r6.1<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r2.5<2>:d     r6.2<0;1,0>:d                   
(W)     mov (1|M0)               r4.1<2>:d     r6.3<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (2|M0)               r8.0<1>:f     r7.0<1;1,0>:f                    {Compacted,A@2}
(W)     mov (2|M0)               r12.0<1>:f    r11.0<1;1,0>:f                   {Compacted,F@2}
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r2.5<2>:f     r6.5<0;1,0>:f                    {I@1}
(W)     mov (1|M0)               r2.4<2>:d     r5.5<0;1,0>:d                   
        sync.allrd                           ($5,$8)                
// Step s + 1: block read of one token's 16 value or error dwords (its loads go out before this step's products).
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x0220D580           {A@3,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,F@2}
// Step s + 1: block read of one token's 16 value or error dwords (its loads go out before this step's products).
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x0220D580           {$11} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Step s + 1: block read of one token's 16 value or error dwords (its loads go out before this step's products).
(W)     send.ugm (1|M0)          r15      r3      null:0  0x0            0x0220D580           {$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r8.1<2>:d     r6.4<0;1,0>:d                    {$10.src}
(W)     mov (1|M0)               r8.0<2>:d     r5.4<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {A@1}
(W)     mov (2|M0)               r7.0<1>:f     r4.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r6.6<0;1,0>:d                    {F@1}
(W)     mov (1|M0)               r4.0<2>:d     r5.6<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$11.src}
// Step s + 1: block read of one token's 16 value or error dwords (its loads go out before this step's products).
(W)     send.ugm (1|M0)          r11      r7      null:0  0x0            0x0220D580           {$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (2|M0)               r7.0<1>:f     r4.0<1;1,0>:f                    {Compacted,A@1}
        mov (8|M0)               r118.0<1>:f   r9.0<1;1,0>:f                    {Compacted,$10.dst}
(W)     mov (2|M0)               r9.0<1>:f     r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r119.0<1>:f   r13.0<1;1,0>:f                   {Compacted,$11.dst}
        mov (8|M0)               r127.0<1>:f   r14.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r120.0<1>:f   r15.0<1;1,0>:f                   {Compacted,$12.dst}
        mov (8|M0)               r128.0<1>:f   r16.0<1;1,0>:f                   {Compacted}
// Step s + 1: block read of one token's 16 value or error dwords (its loads go out before this step's products).
(W)     send.ugm (1|M0)          r13      r9      null:0  0x0            0x0220D580           {A@3,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
// Step s + 1: block read of one token's 16 value or error dwords (its loads go out before this step's products).
(W)     send.ugm (1|M0)          r15      r3      null:0  0x0            0x0220D580           {A@1,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mul (1|M0)               r3.0<1>:d     r2.3<0;1,0>:d     176:w               {Compacted,$15.src}
(W)     mov (1|M0)               r8.1<2>:d     r6.7<0;1,0>:d                   
(W)     mov (1|M0)               r8.0<2>:d     r5.7<0;1,0>:d                   
        mov (8|M0)               r126.0<1>:f   r10.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r121.0<1>:f   r11.0<1;1,0>:f                   {Compacted,$13.dst}
        addc (8|M0)              r237.0<1>:ud  r134.0<1;1,0>:ud  r3.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        mov (8|M0)               r129.0<1>:f   r12.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (2|M0)               r9.0<1>:f     r8.0<1;1,0>:f                    {Compacted,A@2}
// Step s + 1: block read of one token's 16 value or error dwords (its loads go out before this step's products).
(W)     send.ugm (1|M0)          r10      r7      null:0  0x0            0x0220D580           {A@3,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        add (8|M0)               r238.0<1>:ud  acc0.0<1;1,0>:ud  r135.0<1;1,0>:ud
        mov (8|M0)               r130.0<1>:f   r14.0<1;1,0>:f                   {Compacted,$14.dst}
        mov (8|M0)               r123.0<1>:f   r15.0<1;1,0>:f                   {Compacted,$15.dst}
        mov (8|M0)               r14.0<2>:d    r237.0<1;1,0>:d                  {A@1}
        mov (8|M0)               r14.1<2>:d    r238.0<1;1,0>:d                  {I@2}
        mov (8|M0)               r122.0<1>:f   r13.0<1;1,0>:f                   {Compacted}
// Step s + 1: block read of one token's 16 value or error dwords (its loads go out before this step's products).
(W)     send.ugm (1|M0)          r12      r9      null:0  0x0            0x0220D580           {A@1,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r131.0<1>:f   r16.0<1;1,0>:f                   {Compacted}
// Step s + 1: the row's block header (d, dmin, 6-bit scales and mins).
        send.ugm (8|M0)          r239     r14     null:0  0x0            0x04403580           {A@1,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r124.0<1>:f   r10.0<1;1,0>:f                   {Compacted,$0.dst}
        mov (8|M0)               r132.0<1>:f   r11.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r125.0<1>:f   r12.0<1;1,0>:f                   {Compacted,$1.dst}
        mov (8|M0)               r133.0<1>:f   r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r225.0<1>:f   r239.0<1;1,0>:f                  {Compacted,$2.dst}
        mov (8|M0)               r243.0<1>:f   r240.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r244.0<1>:f   r241.0<1;1,0>:f                  {Compacted}
(f1.1)  goto (8|M0)                          L7400                  L7400                
L7232:
(W)     add (1|M0)               r2.3<1>:d     r236.3<0;1,0>:d   -32:w               {Compacted}
        shr (8|M0)               acc0.0<1>:ud  r243.0<1;1,0>:ud  r2.3<0;1,0>:d    {A@1}
        shr (8|M0)               acc2.0<1>:ud  r244.0<1;1,0>:ud  r2.3<0;1,0>:d    {F@1}
        shr (8|M0)               acc4.0<1>:ud  r242.0<1;1,0>:ud  r2.3<0;1,0>:d   
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r245.0<1>:ud  acc4.0<1;0>:ud    r232.5<0;0>:ud    r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc4.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r246.0<1>:ud  acc0.0<1;0>:ud    r232.5<0;0>:ud    r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L7400                  L7464                
L7400:
        join (8|M0)                          L7464                                
L7416:
        shr (8|M0)               r3.0<1>:ud    r243.0<1;1,0>:ud  r236.3<0;1,0>:d 
        shr (8|M0)               r4.0<1>:ud    r244.0<1;1,0>:ud  r236.3<0;1,0>:d 
        and (8|M0)               r245.0<1>:d   r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r246.0<1>:d   r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L7464:
        join (8|M0)                          L7928                                
L7480:
(W)     shl (1|M0)               r2.3<1>:d     r236.2<0;1,0>:d   4:w              
        addc (8|M0)              r4.0<1>:ud    r237.0<1;1,0>:ud  0x30:ud              {AccWrEn,Compacted}
        shl (8|M0)               r3.0<1>:d     r246.0<1;1,0>:d   8:w               {Compacted,I@4}
(W)     shl (1|M0)               r9.0<1>:d     r236.1<0;1,0>:d   2:w               {Compacted}
(W)     and (1|M0)               r6.0<1>:d     r2.3<0;1,0>:d     96:w               {Compacted,I@4}
        add (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud  r238.0<1;1,0>:ud
        or (8|M0)                r226.0<1>:d   r245.0<1;1,0>:d   r3.0<1;1,0>:d    {Compacted,I@4}
(W)     and (1|M0)               r20.0<1>:d    r9.0<0;1,0>:d     4:w               {Compacted,I@4}
        addc (8|M0)              r7.0<1>:ud    r4.0<1;1,0>:ud    r6.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r3.0<1>:ud    r237.0<1;1,0>:ud  0x10:ud              {AccWrEn,Compacted}
        add (8|M0)               r10.1<2>:ud   r8.0<1;1,0>:ud    r5.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        add (8|M0)               r6.1<2>:ud    r4.0<1;1,0>:ud    r238.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
// Step s + 1: the row's 32 nibble bytes of the sub-block pair.
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04804580           {A@3,$4} // wr:2+0, rd:8; load.ugm.d32x8.a64
// Step s + 1: the row's 32 bytes of fifth bits.
        send.ugm (8|M0)          r21      r6      null:0  0x0            0x04804580           {A@1,$10} // wr:2+0, rd:8; load.ugm.d32x8.a64
        shr (8|M0)               r140.0<1>:ud  r12.0<1;1,0>:ud   r20.0<0;1,0>:d   {$4.dst}
        shr (8|M0)               r141.0<1>:ud  r13.0<1;1,0>:ud   r20.0<0;1,0>:d  
        shr (8|M0)               r142.0<1>:ud  r14.0<1;1,0>:ud   r20.0<0;1,0>:d  
        shr (8|M0)               r143.0<1>:ud  r15.0<1;1,0>:ud   r20.0<0;1,0>:d  
        shr (8|M0)               r144.0<1>:ud  r16.0<1;1,0>:ud   r20.0<0;1,0>:d  
        shr (8|M0)               r145.0<1>:ud  r17.0<1;1,0>:ud   r20.0<0;1,0>:d  
        shr (8|M0)               r146.0<1>:ud  r18.0<1;1,0>:ud   r20.0<0;1,0>:d  
        shr (8|M0)               r147.0<1>:ud  r19.0<1;1,0>:ud   r20.0<0;1,0>:d  
        shr (8|M0)               r148.0<1>:ud  r21.0<1;1,0>:ud   r236.2<0;1,0>:d  {$10.dst}
        shr (8|M0)               r149.0<1>:ud  r22.0<1;1,0>:ud   r236.2<0;1,0>:d 
        shr (8|M0)               r150.0<1>:ud  r23.0<1;1,0>:ud   r236.2<0;1,0>:d 
        shr (8|M0)               r151.0<1>:ud  r24.0<1;1,0>:ud   r236.2<0;1,0>:d 
        shr (8|M0)               r152.0<1>:ud  r25.0<1;1,0>:ud   r236.2<0;1,0>:d 
        shr (8|M0)               r153.0<1>:ud  r26.0<1;1,0>:ud   r236.2<0;1,0>:d 
        shr (8|M0)               r154.0<1>:ud  r27.0<1;1,0>:ud   r236.2<0;1,0>:d 
        shr (8|M0)               r155.0<1>:ud  r28.0<1;1,0>:ud   r236.2<0;1,0>:d 
// Step s from SLM: the two row tiles' B operands and coefficients, then per token tile its A operands and sums.
L7928:
        join (8|M0)                          L14296                                
L7944:
(W)     mul (1|M0)               r2.3<1>:d     r236.0<0;1,0>:d   17920:w              
(W)     mov (1|M0)               r23.0<1>:d    268451840:d                              
(W)     mov (1|M0)               r26.0<1>:d    268452352:d                              
(W)     mov (1|M0)               r80.0<1>:d    268453120:d                              
(W)     or (1|M0)                r2.4<1>:d     r2.3<0;1,0>:d     268435456:d               {I@4}
        add3 (8|M0)              r24.0<1>:d    r2.3<0;0>:d       r229.0<1;0>:d     r23.0<0>:d       {I@4}
        add3 (8|M0)              r27.0<1>:d    r2.3<0;0>:d       r229.0<1;0>:d     r26.0<0>:d       {I@4}
(W)     add (1|M0)               r2.5<1>:d     r2.4<0;1,0>:d     r156.5<0;1,0>:d  {I@3}
// SLM load, one dword per lane: a row's d * scale or -dmin * min, or token i's sum of values or errors.
        send.slm (8|M0)          r25      r24     null:0  0x0            0x02100500           {A@3,$11} // wr:1+0, rd:1; load.slm.d32.a32
// SLM load, one dword per lane: a row's d * scale or -dmin * min, or token i's sum of values or errors.
        send.slm (8|M0)          r28      r27     null:0  0x0            0x02100500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32.a32
(W)     add3 (1|M0)              r27.0<1>:d    r2.4<0;0>:d       r156.7<0;0>:d     8960:w               {$12.src}
(W)     mov (1|M0)               r3.0<1>:ud    r2.5<0;1,0>:ud                   {I@2}
(W)     or (1|M0)                r13.0<1>:d    r2.5<0;1,0>:d     256:w               {Compacted}
(W)     add (1|M0)               r2.5<1>:d     r2.4<0;1,0>:d     r156.6<0;1,0>:d 
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r72      r27     null:0  0x0            0x0240E500           {A@4,$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,$9.src}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r4       r3      null:0  0x0            0x0240E500           {A@3,$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r12.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw             
        add3 (8|M0)              r3.0<1>:d     r2.3<0;0>:d       r230.0<1;0>:d     r23.0<0>:d       {$14.src}
(W)     mov (1|M0)               r23.0<1>:d    268443648:d                              
        sync.nop                             null                             {Compacted,$7.src}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r14      r13     null:0  0x0            0x0240E500           {A@5,$15} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r22.0<1>:ud   r13.0<0;1,0>:ud   0x80:uw             
        sync.allrd                           ($5,$6,$8)                
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r8       r12     null:0  0x0            0x0240E500           {A@4,$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
// SLM load, one dword per lane: a row's d * scale or -dmin * min, or token i's sum of values or errors.
        send.slm (8|M0)          r29      r3      null:0  0x0            0x02100500           {A@3,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r12.0<1>:d    r2.3<0;0>:d       r230.0<1;0>:d     r26.0<0>:d       {$0.src}
        sync.nop                             null                             {Compacted,$1.src}
(W)     add3 (1|M0)              r3.0<1>:d     r2.3<0;0>:d       r156.7<0;0>:d     r23.0<0>:d       {I@3}
(W)     mov (1|M0)               r13.0<1>:ud   r2.5<0;1,0>:ud                   {$15.src}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r18      r22     null:0  0x0            0x0240E500           {A@4,$2} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add3 (1|M0)              r26.0<1>:d    r2.4<0;0>:d       r156.7<0;0>:d     8448:w              
// SLM load, one dword per lane: a row's d * scale or -dmin * min, or token i's sum of values or errors.
        send.slm (8|M0)          r30      r12     null:0  0x0            0x02100500           {A@4,$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r12.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@3}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r48      r3      null:0  0x0            0x0240E500           {$10} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r22.0<1>:ud   r13.0<0;1,0>:ud   0x80:uw              {I@3}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r31      r13     null:0  0x0            0x0240E500           {$3} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r13.0<1>:ud   r26.0<0;1,0>:ud   0x80:uw              {I@3}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r52      r12     null:0  0x0            0x0240E500           {A@3,$5} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r24.0<1>:d    r2.5<0;1,0>:d     256:w               {Compacted,$11.src}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r35      r22     null:0  0x0            0x0240E500           {A@3,$7} // wr:1+0, rd:4; load.slm.d32x32t.a32
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r56      r26     null:0  0x0            0x0240E500           {$8} // wr:1+0, rd:4; load.slm.d32x32t.a32
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r60      r13     null:0  0x0            0x0240E500           {A@2,$6} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add3 (1|M0)              r22.0<1>:d    r2.4<0;0>:d       r156.7<0;0>:d     8704:w               {$7.src}
(W)     add (1|M0)               r47.0<1>:ud   r24.0<0;1,0>:ud   0x80:uw              {I@2}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r39      r24     null:0  0x0            0x0240E500           {$9} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r3.0<1>:ud    r27.0<0;1,0>:ud   0x80:uw              {$10.src}
(W)     mov (1|M0)               r12.0<1>:d    268452864:d                               {$5.src}
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r24.0<1>:ud   r22.0<0;1,0>:ud   0x80:uw              {I@4}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r43      r47     null:0  0x0            0x0240E500           {A@4,$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r64      r22     null:0  0x0            0x0240E500           {$12} // wr:1+0, rd:4; load.slm.d32x32t.a32
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r76      r3      null:0  0x0            0x0240E500           {A@3,$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($5,$10,$14)                
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r84:f         null:f            r4:hf             r48.0:hf         {$0}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r68      r24     null:0  0x0            0x0240E500           {A@1,$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,$7.dst}
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r94:f         null:f            r31:hf            r48.0:hf         {$3}
        add3 (8|M0)              r13.0<1>:d    r2.3<0;0>:d       r231.0<1;0>:d     r80.0<0>:d       {$6.src}
        add3 (8|M0)              r47.0<1>:d    r2.3<0;0>:d       r231.0<1;0>:d     r12.0<0>:d       {$11.src}
(W)     add3 (1|M0)              r48.0<1>:d    r2.3<0;0>:d       r232.0<0;0>:d     r23.0<0>:d       {$3.src}
        add3 (8|M0)              r22.0<1>:d    r2.3<0;0>:d       r233.0<1;0>:d     r12.0<0>:d       {$12.src}
        add3 (8|M0)              r24.0<1>:d    r2.3<0;0>:d       r233.0<1;0>:d     r80.0<0>:d       {$14.src}
// SLM load, one dword per lane: a row's d * scale or -dmin * min, or token i's sum of values or errors.
        send.slm (8|M0)          r81      r13     null:0  0x0            0x02100500           {A@5,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$8.src}
// SLM load, one dword per lane: a row's d * scale or -dmin * min, or token i's sum of values or errors.
        send.slm (8|M0)          r26      r47     null:0  0x0            0x02100500           {A@4,$15} // wr:1+0, rd:1; load.slm.d32.a32
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r49      r48     null:0  0x0            0x0240E500           {A@3,$1} // wr:1+0, rd:4; load.slm.d32x32t.a32
// SLM load, one dword per lane: a row's d * scale or -dmin * min, or token i's sum of values or errors.
        send.slm (8|M0)          r82      r22     null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
// SLM load, one dword per lane: a row's d * scale or -dmin * min, or token i's sum of values or errors.
        send.slm (8|M0)          r83      r24     null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($0,$2,$6,$15)                
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r84:f         r84:f             r14:hf            r56.0:hf         {$8}
        add (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,$10.dst}
        sync.allwr                           ($3,$11)                
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r94:f         r94:f             r39:hf            r56.0:hf         {$9}
(W)     add (1|M0)               r57.0<1>:ud   r48.0<0;1,0>:ud   0x80:uw              {$9.src}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r53      r57     null:0  0x0            0x0240E500           {A@1,$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($8,$9,$12,$14)                
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r84:f         r84:f             r4:hf             r64.0:hf         {Atomic}
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r94:f         r94:f             r31:hf            r64.0:hf         {$12}
        sync.allwr                           ($12,$13)                
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r84:f         r84:f             r14:hf            r72.0:hf         {Atomic}
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r94:f         r94:f             r39:hf            r72.0:hf         {$13}
        mad (8|M0)               acc0.0<1>:f   r161.0<1;0>:f     r25.0<1;0>:f      r84.0<1>:f       {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   r162.0<1;0>:f     r25.0<1;0>:f      r85.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r163.0<1;0>:f     r25.0<1;0>:f      r86.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r164.0<1;0>:f     r25.0<1;0>:f      r87.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r165.0<1;0>:f     r25.0<1;0>:f      r88.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r166.0<1;0>:f     r25.0<1;0>:f      r89.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r167.0<1;0>:f     r25.0<1;0>:f      r90.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r168.0<1;0>:f     r25.0<1;0>:f      r91.0<1>:f       {Compacted}
        mad (8|M0)               r161.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r26.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r162.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r26.1<0>:f       {Compacted}
        mad (8|M0)               r163.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r26.2<0>:f       {Compacted}
        mad (8|M0)               r164.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r26.3<0>:f       {Compacted}
        mad (8|M0)               r165.0<1>:f   acc4.0<1;0>:f     r28.0<1;0>:f      r26.4<0>:f       {Compacted}
        mad (8|M0)               r166.0<1>:f   acc5.0<1;0>:f     r28.0<1;0>:f      r26.5<0>:f       {Compacted}
        mad (8|M0)               r167.0<1>:f   acc6.0<1;0>:f     r28.0<1;0>:f      r26.6<0>:f       {Compacted}
        mad (8|M0)               r168.0<1>:f   acc7.0<1;0>:f     r28.0<1;0>:f      r26.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r169.0<1;0>:f     r29.0<1;0>:f      r94.0<1>:f       {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   r170.0<1;0>:f     r29.0<1;0>:f      r95.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r171.0<1;0>:f     r29.0<1;0>:f      r96.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r172.0<1;0>:f     r29.0<1;0>:f      r97.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r173.0<1;0>:f     r29.0<1;0>:f      r98.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r174.0<1;0>:f     r29.0<1;0>:f      r99.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r175.0<1;0>:f     r29.0<1;0>:f      r100.0<1>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r176.0<1;0>:f     r29.0<1;0>:f      r101.0<1>:f      {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$1)                
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r92:f         null:f            r4:hf             r49.0:hf         {Atomic}
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r100:f        null:f            r31:hf            r49.0:hf         {$1}
(W)     add3 (1|M0)              r49.0<1>:d    r2.3<0;0>:d       r232.1<0;0>:d     r23.0<0>:d       {$1.src}
        mad (8|M0)               r169.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r26.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               r170.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r26.1<0>:f       {Compacted}
        mad (8|M0)               r171.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r26.2<0>:f       {Compacted}
        mad (8|M0)               r172.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r26.3<0>:f       {Compacted}
        mad (8|M0)               r173.0<1>:f   acc4.0<1;0>:f     r30.0<1;0>:f      r26.4<0>:f       {Compacted}
        mad (8|M0)               r174.0<1>:f   acc5.0<1;0>:f     r30.0<1;0>:f      r26.5<0>:f       {Compacted}
        mad (8|M0)               r175.0<1>:f   acc6.0<1;0>:f     r30.0<1;0>:f      r26.6<0>:f       {Compacted}
        mad (8|M0)               r176.0<1>:f   acc7.0<1;0>:f     r30.0<1;0>:f      r26.7<0>:f       {Compacted}
(W)     add3 (1|M0)              r3.0<1>:d     r2.4<0;0>:d       r232.0<0;0>:d     8448:w              
(W)     add3 (1|M0)              r13.0<1>:d    r2.4<0;0>:d       r232.0<0;0>:d     8704:w              
(W)     add3 (1|M0)              r24.0<1>:d    r2.4<0;0>:d       r232.0<0;0>:d     8960:w               {$4.src}
(W)     add (1|M0)               r50.0<1>:ud   r49.0<0;1,0>:ud   0x80:uw              {I@4}
        add (8|M0)               r47.0<1>:f    r82.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$4.dst}
(W)     add (1|M0)               r27.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@4}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r58      r3      null:0  0x0            0x0240E500           {$10} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r22.0<1>:ud   r13.0<0;1,0>:ud   0x80:uw              {I@4}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r66      r13     null:0  0x0            0x0240E500           {$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r26.0<1>:ud   r24.0<0;1,0>:ud   0x80:uw              {A@4}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r62      r27     null:0  0x0            0x0240E500           {A@3,$12} // wr:1+0, rd:4; load.slm.d32x32t.a32
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r84      r24     null:0  0x0            0x0240E500           {$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r70      r22     null:0  0x0            0x0240E500           {A@2,$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r88      r26     null:0  0x0            0x0240E500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($1,$10,$12)                
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r92:f         r92:f             r14:hf            r58.0:hf         {Atomic}
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r100:f        r100:f            r39:hf            r58.0:hf         {$1}
        sync.nop                             null                             {Compacted,$1.src}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r58      r49     null:0  0x0            0x0240E500           {$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r62      r50     null:0  0x0            0x0240E500           {$2} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($1,$11,$14)                
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r92:f         r92:f             r4:hf             r66.0:hf         {Atomic}
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r100:f        r100:f            r31:hf            r66.0:hf         {$11}
        sync.allwr                           ($11,$13,$15)                
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r92:f         r92:f             r14:hf            r84.0:hf         {Atomic}
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r100:f        r100:f            r39:hf            r84.0:hf         {$13}
        mad (8|M0)               acc0.0<1>:f   r177.0<1;0>:f     r25.0<1;0>:f      r92.0<1>:f       {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   r178.0<1;0>:f     r25.0<1;0>:f      r93.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r179.0<1;0>:f     r25.0<1;0>:f      r94.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r180.0<1;0>:f     r25.0<1;0>:f      r95.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r181.0<1;0>:f     r25.0<1;0>:f      r96.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r182.0<1;0>:f     r25.0<1;0>:f      r97.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r183.0<1;0>:f     r25.0<1;0>:f      r98.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r184.0<1;0>:f     r25.0<1;0>:f      r99.0<1>:f       {Compacted}
        mad (8|M0)               r177.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r47.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r178.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r47.1<0>:f       {Compacted}
        mad (8|M0)               r179.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r47.2<0>:f       {Compacted}
        mad (8|M0)               r180.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r47.3<0>:f       {Compacted}
        mad (8|M0)               r181.0<1>:f   acc4.0<1;0>:f     r28.0<1;0>:f      r47.4<0>:f       {Compacted}
        mad (8|M0)               r182.0<1>:f   acc5.0<1;0>:f     r28.0<1;0>:f      r47.5<0>:f       {Compacted}
        mad (8|M0)               r183.0<1>:f   acc6.0<1;0>:f     r28.0<1;0>:f      r47.6<0>:f       {Compacted}
        mad (8|M0)               r184.0<1>:f   acc7.0<1;0>:f     r28.0<1;0>:f      r47.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r185.0<1;0>:f     r29.0<1;0>:f      r100.0<1>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   r186.0<1;0>:f     r29.0<1;0>:f      r101.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r187.0<1;0>:f     r29.0<1;0>:f      r102.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r188.0<1;0>:f     r29.0<1;0>:f      r103.0<1>:f      {Compacted}
        mad (8|M0)               acc4.0<1>:f   r189.0<1;0>:f     r29.0<1;0>:f      r104.0<1>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   r190.0<1;0>:f     r29.0<1;0>:f      r105.0<1>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r191.0<1;0>:f     r29.0<1;0>:f      r106.0<1>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r192.0<1;0>:f     r29.0<1;0>:f      r107.0<1>:f      {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2)                
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r97:f         null:f            r4:hf             r58.0:hf         {Atomic}
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r105:f        null:f            r31:hf            r58.0:hf         {$0}
        mad (8|M0)               r185.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r47.0<0>:f       {Compacted}
        mad (8|M0)               r186.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r47.1<0>:f       {Compacted}
        mad (8|M0)               r187.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r47.2<0>:f       {Compacted}
        mad (8|M0)               r188.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r47.3<0>:f       {Compacted}
        mad (8|M0)               r189.0<1>:f   acc4.0<1;0>:f     r30.0<1;0>:f      r47.4<0>:f       {Compacted}
        mad (8|M0)               r190.0<1>:f   acc5.0<1;0>:f     r30.0<1;0>:f      r47.5<0>:f       {Compacted}
        mad (8|M0)               r191.0<1>:f   acc6.0<1;0>:f     r30.0<1;0>:f      r47.6<0>:f       {Compacted}
        mad (8|M0)               r192.0<1>:f   acc7.0<1;0>:f     r30.0<1;0>:f      r47.7<0>:f       {Compacted}
(W)     add3 (1|M0)              r3.0<1>:d     r2.4<0;0>:d       r232.1<0;0>:d     8448:w              
(W)     add3 (1|M0)              r22.0<1>:d    r2.4<0;0>:d       r232.1<0;0>:d     8704:w              
(W)     add3 (1|M0)              r26.0<1>:d    r2.4<0;0>:d       r232.1<0;0>:d     8960:w              
        add3 (8|M0)              r47.0<1>:d    r2.3<0;0>:d       r234.0<1;0>:d     r12.0<0>:d       {A@1}
(W)     add (1|M0)               r13.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@4}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r66      r3      null:0  0x0            0x0240E500           {$4} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r24.0<1>:ud   r22.0<0;1,0>:ud   0x80:uw              {I@4}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r81      r22     null:0  0x0            0x0240E500           {$10} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r27.0<1>:ud   r26.0<0;1,0>:ud   0x80:uw              {I@4}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r70      r13     null:0  0x0            0x0240E500           {A@3,$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r89      r26     null:0  0x0            0x0240E500           {$12} // wr:1+0, rd:4; load.slm.d32x32t.a32
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r85      r24     null:0  0x0            0x0240E500           {A@2,$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
        add3 (8|M0)              r3.0<1>:d     r2.3<0;0>:d       r234.0<1;0>:d     r80.0<0>:d       {$4.src}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r93      r27     null:0  0x0            0x0240E500           {A@2,$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
// SLM load, one dword per lane: a row's d * scale or -dmin * min, or token i's sum of values or errors.
        send.slm (8|M0)          r48      r47     null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r22.0<1>:d    r2.3<0;0>:d       r235.0<1;0>:d     r80.0<0>:d       {$10.src}
        add3 (8|M0)              r13.0<1>:d    r2.3<0;0>:d       r235.0<1;0>:d     r12.0<0>:d       {$11.src}
// SLM load, one dword per lane: a row's d * scale or -dmin * min, or token i's sum of values or errors.
        send.slm (8|M0)          r49      r3      null:0  0x0            0x02100500           {A@3,$1} // wr:1+0, rd:1; load.slm.d32.a32
// SLM load, one dword per lane: a row's d * scale or -dmin * min, or token i's sum of values or errors.
        send.slm (8|M0)          r51      r22     null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
// SLM load, one dword per lane: a row's d * scale or -dmin * min, or token i's sum of values or errors.
        send.slm (8|M0)          r50      r13     null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($0,$4,$11)                
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r97:f         r97:f             r14:hf            r66.0:hf         {Atomic}
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r105:f        r105:f            r39:hf            r66.0:hf         {$0}
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               r48.0<1>:f    r48.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$15.dst}
(W)     add3 (1|M0)              r49.0<1>:d    r2.3<0;0>:d       r232.2<0;0>:d     r23.0<0>:d       {F@1}
        sync.allwr                           ($2,$5)                
        add (8|M0)               r23.0<1>:f    r50.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,I@1}
(W)     add (1|M0)               r60.0<1>:ud   r49.0<0;1,0>:ud   0x80:uw             
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r52      r49     null:0  0x0            0x0240E500           {$4} // wr:1+0, rd:4; load.slm.d32x32t.a32
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r56      r60     null:0  0x0            0x0240E500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($0,$10,$13)                
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r97:f         r97:f             r4:hf             r81.0:hf         {Atomic}
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r105:f        r105:f            r31:hf            r81.0:hf         {$10}
        sync.allwr                           ($10,$12,$14)                
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r97:f         r97:f             r14:hf            r89.0:hf         {Atomic}
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r105:f        r105:f            r39:hf            r89.0:hf         {$12}
        sync.nop                             null                             {Compacted,$11.dst}
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r85:f         null:f            r4:hf             r52.0:hf         {$4}
        mad (8|M0)               acc0.0<1>:f   r193.0<1;0>:f     r25.0<1;0>:f      r97.0<1>:f       {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   r194.0<1;0>:f     r25.0<1;0>:f      r98.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r195.0<1;0>:f     r25.0<1;0>:f      r99.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r196.0<1;0>:f     r25.0<1;0>:f      r100.0<1>:f      {Compacted}
        mad (8|M0)               acc4.0<1>:f   r197.0<1;0>:f     r25.0<1;0>:f      r101.0<1>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   r198.0<1;0>:f     r25.0<1;0>:f      r102.0<1>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r199.0<1;0>:f     r25.0<1;0>:f      r103.0<1>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r200.0<1;0>:f     r25.0<1;0>:f      r104.0<1>:f      {Compacted}
        mad (8|M0)               r193.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r48.0<0>:f       {Compacted}
        mad (8|M0)               r194.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r48.1<0>:f       {Compacted}
        mad (8|M0)               r195.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r48.2<0>:f       {Compacted}
        mad (8|M0)               r196.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r48.3<0>:f       {Compacted}
        mad (8|M0)               r197.0<1>:f   acc4.0<1;0>:f     r28.0<1;0>:f      r48.4<0>:f       {Compacted}
        mad (8|M0)               r198.0<1>:f   acc5.0<1;0>:f     r28.0<1;0>:f      r48.5<0>:f       {Compacted}
        mad (8|M0)               r199.0<1>:f   acc6.0<1;0>:f     r28.0<1;0>:f      r48.6<0>:f       {Compacted}
        mad (8|M0)               r200.0<1>:f   acc7.0<1;0>:f     r28.0<1;0>:f      r48.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r201.0<1;0>:f     r29.0<1;0>:f      r105.0<1>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   r202.0<1;0>:f     r29.0<1;0>:f      r106.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r203.0<1;0>:f     r29.0<1;0>:f      r107.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r204.0<1;0>:f     r29.0<1;0>:f      r108.0<1>:f      {Compacted}
        mad (8|M0)               acc4.0<1>:f   r205.0<1;0>:f     r29.0<1;0>:f      r109.0<1>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   r206.0<1;0>:f     r29.0<1;0>:f      r110.0<1>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r207.0<1;0>:f     r29.0<1;0>:f      r111.0<1>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r208.0<1;0>:f     r29.0<1;0>:f      r112.0<1>:f      {Compacted}
        mad (8|M0)               r201.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r48.0<0>:f       {Compacted}
        mad (8|M0)               r202.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r48.1<0>:f       {Compacted}
        mad (8|M0)               r203.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r48.2<0>:f       {Compacted}
        mad (8|M0)               r204.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r48.3<0>:f       {Compacted}
        mad (8|M0)               r205.0<1>:f   acc4.0<1;0>:f     r30.0<1;0>:f      r48.4<0>:f       {Compacted}
        mad (8|M0)               r206.0<1>:f   acc5.0<1;0>:f     r30.0<1;0>:f      r48.5<0>:f       {Compacted}
        mad (8|M0)               r207.0<1>:f   acc6.0<1;0>:f     r30.0<1;0>:f      r48.6<0>:f       {Compacted}
        mad (8|M0)               r208.0<1>:f   acc7.0<1;0>:f     r30.0<1;0>:f      r48.7<0>:f       {Compacted}
(W)     add3 (1|M0)              r24.0<1>:d    r2.4<0;0>:d       r232.2<0;0>:d     8448:w              
(W)     add3 (1|M0)              r3.0<1>:d     r2.4<0;0>:d       r232.2<0;0>:d     8704:w              
(W)     add3 (1|M0)              r13.0<1>:d    r2.4<0;0>:d       r232.2<0;0>:d     8960:w              
(W)     add (1|M0)               r26.0<1>:ud   r24.0<0;1,0>:ud   0x80:uw              {I@3}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r61      r24     null:0  0x0            0x0240E500           {$15} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r12.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@3}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r69      r3      null:0  0x0            0x0240E500           {$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r22.0<1>:ud   r13.0<0;1,0>:ud   0x80:uw              {I@3}
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r65      r26     null:0  0x0            0x0240E500           {A@3,$1} // wr:1+0, rd:4; load.slm.d32x32t.a32
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r77      r13     null:0  0x0            0x0240E500           {$2} // wr:1+0, rd:4; load.slm.d32x32t.a32
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r73      r12     null:0  0x0            0x0240E500           {A@2,$10} // wr:1+0, rd:4; load.slm.d32x32t.a32
// SLM block read of 8 registers: a B operand (row tile, low or high) or an A operand (token tile, values or errors, low or high).
(W)     send.slm (1|M0)          r81      r22     null:0  0x0            0x0240E500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($1,$15)                
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r85:f         r85:f             r14:hf            r61.0:hf         {$4}
        sync.allwr                           ($0,$4,$10)                
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r85:f         r85:f             r4:hf             r69.0:hf         {Atomic}
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r4:f          null:f            r31:hf            r52.0:hf         {$0}
        sync.allwr                           ($0,$2,$11)                
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r85:f         r85:f             r14:hf            r77.0:hf         {Atomic}
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r4:f          r4:f              r39:hf            r61.0:hf         {$2}
        mad (8|M0)               acc0.0<1>:f   r209.0<1;0>:f     r25.0<1;0>:f      r85.0<1>:f       {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   r210.0<1;0>:f     r25.0<1;0>:f      r86.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r211.0<1;0>:f     r25.0<1;0>:f      r87.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r212.0<1;0>:f     r25.0<1;0>:f      r88.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r213.0<1;0>:f     r25.0<1;0>:f      r89.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r214.0<1;0>:f     r25.0<1;0>:f      r90.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r215.0<1;0>:f     r25.0<1;0>:f      r91.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r216.0<1;0>:f     r25.0<1;0>:f      r92.0<1>:f       {Compacted}
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r4:f          r4:f              r31:hf            r69.0:hf         {$12}
        mad (8|M0)               r209.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r23.0<0>:f       {Compacted}
        mad (8|M0)               r210.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r23.1<0>:f       {Compacted}
        mad (8|M0)               r211.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r23.2<0>:f       {Compacted}
        mad (8|M0)               r212.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r23.3<0>:f       {Compacted}
        mad (8|M0)               r213.0<1>:f   acc4.0<1;0>:f     r28.0<1;0>:f      r23.4<0>:f       {Compacted}
        mad (8|M0)               r214.0<1>:f   acc5.0<1;0>:f     r28.0<1;0>:f      r23.5<0>:f       {Compacted}
        mad (8|M0)               r215.0<1>:f   acc6.0<1;0>:f     r28.0<1;0>:f      r23.6<0>:f       {Compacted}
        mad (8|M0)               r216.0<1>:f   acc7.0<1;0>:f     r28.0<1;0>:f      r23.7<0>:f       {Compacted}
// DPAS: one token tile x one row tile x 16 values (values or errors, low or high), into the step's product.
        dpas.8x8 (8|M0)          r4:f          r4:f              r39:hf            r77.0:hf         {$12}
        mad (8|M0)               acc0.0<1>:f   r217.0<1;0>:f     r29.0<1;0>:f      r4.0<1>:f        {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   r218.0<1;0>:f     r29.0<1;0>:f      r5.0<1>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   r219.0<1;0>:f     r29.0<1;0>:f      r6.0<1>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   r220.0<1;0>:f     r29.0<1;0>:f      r7.0<1>:f        {Compacted}
        mad (8|M0)               acc4.0<1>:f   r221.0<1;0>:f     r29.0<1;0>:f      r8.0<1>:f        {Compacted}
        mad (8|M0)               acc5.0<1>:f   r222.0<1;0>:f     r29.0<1;0>:f      r9.0<1>:f        {Compacted}
        mad (8|M0)               acc6.0<1>:f   r223.0<1;0>:f     r29.0<1;0>:f      r10.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r224.0<1;0>:f     r29.0<1;0>:f      r11.0<1>:f       {Compacted}
        mad (8|M0)               r217.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r23.0<0>:f       {Compacted}
        mad (8|M0)               r218.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r23.1<0>:f       {Compacted}
        mad (8|M0)               r219.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r23.2<0>:f       {Compacted}
        mad (8|M0)               r220.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r23.3<0>:f       {Compacted}
        mad (8|M0)               r221.0<1>:f   acc4.0<1;0>:f     r30.0<1;0>:f      r23.4<0>:f       {Compacted}
        mad (8|M0)               r222.0<1>:f   acc5.0<1;0>:f     r30.0<1;0>:f      r23.5<0>:f       {Compacted}
        mad (8|M0)               r223.0<1>:f   acc6.0<1;0>:f     r30.0<1;0>:f      r23.6<0>:f       {Compacted}
        mad (8|M0)               r224.0<1>:f   acc7.0<1;0>:f     r30.0<1;0>:f      r23.7<0>:f       {Compacted}
// The last step stores nothing.
(~f0.0) goto (8|M0)                          L14144                  L14144                
L11720:
        shl (8|M0)               r5.0<1>:d     r148.0<1;1,0>:d   4:w               {Compacted}
        shl (8|M0)               r6.0<1>:d     r149.0<1;1,0>:d   4:w               {Compacted}
        shl (8|M0)               r7.0<1>:d     r150.0<1;1,0>:d   4:w               {Compacted}
        shl (8|M0)               r11.0<1>:d    r154.0<1;1,0>:d   4:w               {Compacted,F@7}
        shl (8|M0)               r8.0<1>:d     r151.0<1;1,0>:d   4:w               {Compacted}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     269488144:d               {I@5}
        shl (8|M0)               r10.0<1>:d    r153.0<1;1,0>:d   4:w               {Compacted}
        shl (8|M0)               r12.0<1>:d    r155.0<1;1,0>:d   4:w               {Compacted}
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    269488144:d               {I@7}
        bfn.0xF8 (8|M0)          r5.0<1>:ud    r140.0<1;0>:ud    r114.4<0;0>:ud    r5.0<1>:ud       {I@6} // s0&s1|s2
        bfn.0xF8 (8|M0)          r13.0<1>:ud   r141.0<1;0>:ud    r114.4<0;0>:ud    r6.0<1>:ud       {I@6} // s0&s1|s2
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r142.0<1;0>:ud    r114.4<0;0>:ud    r7.0<1>:ud       {I@6} // s0&s1|s2
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     269488144:d              
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    269488144:d               {I@7}
        shl (8|M0)               r9.0<1>:d     r152.0<1;1,0>:d   4:w               {Compacted}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    269488144:d               {I@7}
        bfn.0xF8 (8|M0)          r18.0<1>:ud   r146.0<1;0>:ud    r114.4<0;0>:ud    r11.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r20.0<2>:hf   r5.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r28.0<4>:ub   r5.1<4;1,0>:ub                  
        mov (8|M0)               r30.0<4>:ub   r5.2<4;1,0>:ub                   {F@2}
        mov (8|M0)               r6.0<4>:ub    r5.3<4;1,0>:ub                  
        mov (8|M0)               r11.0<4>:ub   r13.3<4;1,0>:ub                  {I@7}
        mov (8|M0)               r5.0<4>:ub    r14.1<4;1,0>:ub                  {A@1}
        bfn.0xF8 (8|M0)          r15.0<1>:ud   r143.0<1;0>:ud    r114.4<0;0>:ud    r8.0<1>:ud       {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r17.0<1>:ud   r145.0<1;0>:ud    r114.4<0;0>:ud    r10.0<1>:ud      {I@7} // s0&s1|s2
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     269488144:d               {I@7}
        bfn.0xF8 (8|M0)          r19.0<1>:ud   r147.0<1;0>:ud    r114.4<0;0>:ud    r12.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r10.0<4>:ub   r13.2<4;1,0>:ub                 
        mov (8|M0)               r8.0<4>:ub    r13.1<4;1,0>:ub                 
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r12.0<2>:hf   r11.0<4;1,0>:ub                  {A@3}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                  
        mov (8|M0)               r5.0<4>:ub    r15.3<4;1,0>:ub                  {F@1}
        bfn.0xF8 (8|M0)          r16.0<1>:ud   r144.0<1;0>:ud    r114.4<0;0>:ud    r9.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r23.0<2>:hf   r10.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r24.0<2>:hf   r14.0<4;1,0>:ub                 
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {A@1}
        mov (8|M0)               r23.1<2>:uw   r12.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r24.1<2>:uw   r6.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r8.0<4>:ub    r14.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r12.0<4>:ub   r15.2<4;1,0>:ub                 
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r21.0<2>:hf   r30.0<4;1,0>:ub                 
        mov (8|M0)               r5.0<4>:ub    r17.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r22.0<2>:hf   r13.0<4;1,0>:ub                 
        mov (8|M0)               r21.1<2>:uw   r7.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r22.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r7.0<4>:ub    r14.2<4;1,0>:ub                 
        mov (8|M0)               r10.0<4>:ub   r15.1<4;1,0>:ub                 
        mov (8|M0)               r27.0<2>:hf   r12.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r27.1<2>:uw   r6.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r5.0<4>:ub    r18.3<4;1,0>:ub                  {F@1}
(W)     bfn.0x78 (1|M0)          r2.3<1>:ud    r232.7<0;0>:ud    r232.6<0;0>:ud    r232.6<0>:ud     // (~s0|~s1)^~s2
        mov (8|M0)               r25.0<2>:hf   r7.0<4;1,0>:ub                  
        mov (8|M0)               r29.0<2>:hf   r28.0<4;1,0>:ub                 
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r25.1<2>:uw   r9.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r30.0<2>:hf   r17.0<4;1,0>:ub                 
        mov (8|M0)               r10.0<4>:ub   r16.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r9.0<4>:ub    r16.2<4;1,0>:ub                 
        mov (8|M0)               r7.0<4>:ub    r16.1<4;1,0>:ub                 
        mov (8|M0)               r30.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r6.0<2>:hf    r5.0<4;1,0>:ub                   {A@1}
        mov (8|M0)               r26.0<2>:hf   r15.0<4;1,0>:ub                 
(W)     mul (1|M0)               r5.0<1>:d     r2.3<0;1,0>:d     17920:w               {F@2}
        mov (8|M0)               r20.1<2>:uw   r29.0<2;1,0>:uw                 
        mov (8|M0)               r26.1<2>:uw   r11.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r29.0<2>:hf   r9.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                  
        mov (8|M0)               r9.0<4>:ub    r18.1<4;1,0>:ub                  {F@3}
        mov (8|M0)               r7.0<4>:ub    r17.3<4;1,0>:ub                  {F@1}
(W)     or (1|M0)                r5.1<1>:d     r5.0<0;1,0>:d     268435456:d              
        mov (8|M0)               r28.0<2>:hf   r16.0<4;1,0>:ub                 
        mov (8|M0)               r29.1<2>:uw   r11.0<2;1,0>:uw                 
        mov (8|M0)               r12.0<4>:ub   r17.2<4;1,0>:ub                 
        mov (8|M0)               r28.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {I@6}
        mov (8|M0)               r11.0<4>:ub   r18.2<4;1,0>:ub                 
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                   {A@2}
        mov (8|M0)               r9.0<4>:ub    r19.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r3.0<1>:f     r225.0<1;1,0>:f                  {Compacted}
(W)     add (1|M0)               r5.2<1>:d     r5.1<0;1,0>:d     r156.1<0;1,0>:d 
        mov (8|M0)               r7.0<4>:ub    r19.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r32.0<2>:hf   r18.0<4;1,0>:ub                 
        mov (8|M0)               r31.0<2>:hf   r12.0<4;1,0>:ub                 
        mov (8|M0)               r33.0<2>:hf   r11.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r32.1<2>:uw   r10.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r31.1<2>:uw   r8.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r12.0<4>:ub   r19.2<4;1,0>:ub                 
        mov (8|M0)               r33.1<2>:uw   r6.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {A@4}
        mov (8|M0)               r14.0<1>:uw   r3.1<2;1,0>:uw                  
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                   {I@4}
(W)     mov (1|M0)               r6.0<1>:ud    r5.2<0;1,0>:ud                  
        mov (8|M0)               r9.0<1>:uw    r3.0<2;1,0>:uw                   {F@2}
(W)     mov (8|M0)               r3.0<1>:f     7.826805e-03:f                               {A@1}
        mov (8|M0)               r34.0<2>:hf   r19.0<4;1,0>:ub                 
        mov (8|M0)               r35.0<2>:hf   r12.0<4;1,0>:ub                 
// SLM block write: the row tile's low B operand (k-pairs 0-7, dword i * 8 + lane).
(W)     send.slm (1|M0)          null     r6      r20:8   0x0            0x0200E704           {$13} // wr:1+8, rd:0; store.slm.d64x32t.a32
(W)     or (1|M0)                r7.0<1>:d     r5.2<0;1,0>:d     256:w               {Compacted,F@4}
        mov (8|M0)               r34.1<2>:uw   r8.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r35.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r17.0<1>:f    r3.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r18.0<1>:d    r3.1<0;1,0>:d                   
        mov (8|M0)               r19.0<1>:d    r3.2<0;1,0>:d                   
        mov (8|M0)               r20.0<1>:d    r3.3<0;1,0>:d                    {$13.src}
        mov (8|M0)               r21.0<1>:d    r3.4<0;1,0>:d                   
        mov (8|M0)               r22.0<1>:d    r3.5<0;1,0>:d                   
        mov (8|M0)               r23.0<1>:d    r3.6<0;1,0>:d                   
        mov (8|M0)               r24.0<1>:d    r3.7<0;1,0>:d                   
// SLM block write: the row tile's high B operand (k-pairs 8-15).
(W)     send.slm (1|M0)          null     r7      r28:8   0x0            0x0200E704           {A@7,$14} // wr:1+8, rd:0; store.slm.d64x32t.a32
        mov (8|M0)               r36.0<1>:d    r3.3<0;1,0>:d                   
        mov (8|M0)               r37.0<1>:d    r3.4<0;1,0>:d                   
        mov (8|M0)               r38.0<1>:d    r3.5<0;1,0>:d                   
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$14.src}
// DPAS with ones: the token tile's low 16 values (or errors) summed per token.
        dpas.8x8 (8|M0)          r25:f         null:f            r17:hf            r118.0:hf        {$15}
        mov (8|M0)               r39.0<1>:d    r3.6<0;1,0>:d                   
        mov (8|M0)               r40.0<1>:d    r3.7<0;1,0>:d                   
        mov (8|M0)               r33.0<1>:f    r3.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r34.0<1>:d    r3.1<0;1,0>:d                   
        mov (8|M0)               r35.0<1>:d    r3.2<0;1,0>:d                   
(W)     mov (1|M0)               f1.1<1>:uw    r254.13<0;1,0>:uw               
        shr (8|M0)               r6.0<1>:ud    r226.0<1;1,0>:ud  8:w              
        and (8|M0)               r8.0<1>:d     r226.0<1;1,0>:d   255:w               {Compacted}
(W)     mov (1|M0)               r7.0<1>:f     0x10004200:f                              
(W)     mov (1|M0)               r12.0<1>:f    0x10004000:f                              
        mov (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:hf                  
        mov (8|M0)               r16.0<1>:f    r6.0<1;1,0>:ud                   {Compacted,I@2}
        mov (8|M0)               r11.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,I@1}
        mov (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:hf                 
        add3 (8|M0)              r8.0<1>:d     r5.0<0;0>:d       r159.0<1;0>:d     r7.0<0>:d        {A@2}
        add3 (8|M0)              r13.0<1>:d    r5.0<0;0>:d       r159.0<1;0>:d     r12.0<0>:d      
(W)     add3 (1|M0)              r9.0<1>:d     r5.0<0;0>:d       r232.3<0;0>:d     r156.3<0>:d     
        mul (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r16.0<1>:f    -acc1.0<1;1,0>:f  r16.0<1;1,0>:f   {Compacted}
(W)     add3 (1|M0)              r11.0<1>:d    r5.1<0;0>:d       r232.4<0;0>:d     8448:w               {F@2}
// DPAS with ones, accumulated: each token's sum of the 32 values (or errors).
        dpas.8x8 (8|M0)          r25:f         r25:f             r33:hf            r126.0:hf        {$15}
// SLM store: the row's d * scale for this sub-block.
        send.slm (8|M0)          null     r13     r10:1   0x0            0x02000504           {A@3,$0} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,F@1}
// SLM store: the row's -dmin * min for this sub-block.
        send.slm (8|M0)          null     r8      r16:1   0x0            0x02000504           {$7} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@2}
// SLM block write: the token tile's low A operand (dword i * 8 + l = k-pair l of token i).
(W)     send.slm (1|M0)          null     r9      r118:8  0x0            0x0200E704           {$8} // wr:1+8, rd:0; store.slm.d64x32t.a32
// SLM block write: the token tile's high A operand.
(W)     send.slm (1|M0)          null     r11     r126:8  0x0            0x0200E704           {A@1,$1} // wr:1+8, rd:0; store.slm.d64x32t.a32
        add3 (8|M0)              r11.0<1>:d    r5.0<0;0>:d       r156.4<0;0>:d     r160.0<1>:d      {$1.src}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    r25.0<1;1,0>:f   {$15.dst}
(W)     mov (1|M0)               f1.1<1>:uw    r254.12<0;1,0>:uw                {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r27.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               f1.1<1>:uw    r254.11<0;1,0>:uw                {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r28.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               f1.1<1>:uw    r254.10<0;1,0>:uw                {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r29.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               f1.1<1>:uw    r114.1<0;1,0>:uw                 {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r30.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  sel (8|M0)               acc0.0<1>:f   r31.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.1)  sel (8|M0)               r10.0<1>:f    r32.0<1;1,0>:f    acc0.0<1;1,0>:f  {$0.src}
// SLM store: lane i's token sum (element i of the ones product).
        send.slm (8|M0)          null     r11     r10:1   0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
L14144:
        join (8|M0)                          L14296                                
L14160:
// SLM fence, then the barrier: the step's buffer is written before anyone reads it.
(W)     send.slm (1|M0)          r3       r113    null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r4.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r4.10<1>:ub   r113.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$2.dst}
// Signal the work-group barrier.
(W)     send.gtwy (1|M0)         null     r4      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
// Wait at the barrier.
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L14296                  L14296                
L14264:
(W)     mov (1|M0)               r232.7<1>:d   r236.1<0;1,0>:d                 
// Next step.
(W)     jmpi                                 L6232                                
L14296:
        join (8|M0)                          L14312                                
L14312:
(W)     or (1|M0)                r236.4<1>:d   r114.7<0;1,0>:d   r114.1<0;1,0>:d 
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r236.4<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
// Store each live token's 16 row values: y[token * n + row], lane = row, token tile by token tile.
(~f0.0) goto (8|M0)                          L27312                  L27312                
L14360:
        or (8|M0)                r247.0<1>:d   r114.2<0;1,0>:d   r115.0<1;1,0>:d  {Compacted}
(W)     shl (1|M0)               r2.3<1>:d     r156.0<0;1,0>:d   3:w               {Compacted}
(W)     mov (1|M0)               r236.6<1>:f   r1.6<0;1,0>:f                   
(W)     mov (1|M0)               r236.7<1>:f   r1.7<0;1,0>:f                   
(W)     add (1|M0)               r236.5<1>:d   r2.0<0;1,0>:d     -r236.4<0;1,0>:d
        add (8|M0)               r3.0<1>:d     r2.3<0;1,0>:d     r247.0<1;1,0>:d  {Compacted,I@2}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r236.5<0;1,0>:ud  0x1:uw              {I@2}
        sync.nop                             null                             {Compacted,$9.src}
        shl (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r248.0<1>:ud  r4.0<1;1,0>:ud    r236.6<0;1,0>:ud {AccWrEn,Compacted,A@2}
        add3 (8|M0)              r249.0<1>:ud  acc0.0<1;0>:ud    r3.0<1;0>:ud      r236.7<0>:ud     {A@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r236.4<0;1,0>:ud  r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r6.0<1>:ud    r236.4<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn,$3.src}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.3<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r250.0<1>:d   r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r7.0<1>:ud    r5.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$7.src}
        addc (8|M0)              r8.0<1>:ud    r248.0<1;1,0>:ud  r250.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r250.1<1>:d   r2.3<0;1,0>:d     r7.0<0;1,0>:d    {I@2}
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$5.src}
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r249.0<1;0>:ud    r250.1<0>:ud     {I@1}
        mov (8|M0)               r10.0<2>:d    r8.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r161:1  0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L16120                  L16120                
L14696:
(W)     or (1|M0)                r2.3<1>:d     r236.4<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r236.5<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r162:1  0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L16120                  L16120                
L14904:
(W)     or (1|M0)                r2.3<1>:d     r236.4<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r236.5<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r163:1  0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L16120                  L16120                
L15112:
(W)     or (1|M0)                r2.3<1>:d     r236.4<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r236.5<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r164:1  0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L16120                  L16120                
L15320:
(W)     or (1|M0)                r2.3<1>:d     r236.4<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r236.5<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r165:1  0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L16120                  L16120                
L15528:
(W)     or (1|M0)                r2.3<1>:d     r236.4<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r236.5<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r166:1  0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L16120                  L16120                
L15736:
(W)     or (1|M0)                r2.3<1>:d     r236.4<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r236.5<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r167:1  0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L16120                  L16120                
L15944:
(W)     or (1|M0)                r2.3<1>:d     r236.4<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r168:1  0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
L16120:
        join (8|M0)                          L27312                                
L16136:
(W)     or (1|M0)                r2.3<1>:d     r114.3<0;1,0>:d   8:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r2.3<0;1,0>:d     r247.0<1;1,0>:d  {Compacted,I@1}
        shl (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r251.0<1>:ud  r4.0<1;1,0>:ud    r236.6<0;1,0>:ud {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r252.0<1>:ud  acc0.0<1;0>:ud    r3.0<1;0>:ud      r236.7<0>:ud     {I@2}
        addc (8|M0)              r5.0<1>:ud    r251.0<1;1,0>:ud  r250.0<0;1,0>:ud {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r8.1<2>:ud    r6.0<1;0>:ud      r252.0<1;0>:ud    r250.1<0>:ud     {I@1}
        mov (8|M0)               r8.0<2>:d     r5.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r8      r169:1  0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L17712                  L17712                
L16280:
(W)     or (1|M0)                r2.3<1>:d     r236.4<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r236.5<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$12.src}
        sync.allrd                           ($4,$5,$6,$7,$8,$9,$10,$11)                
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r170:1  0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L17712                  L17712                
L16496:
(W)     or (1|M0)                r2.3<1>:d     r236.4<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r236.5<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r171:1  0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L17712                  L17712                
L16704:
(W)     or (1|M0)                r2.3<1>:d     r236.4<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r236.5<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r172:1  0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L17712                  L17712                
L16912:
(W)     or (1|M0)                r2.3<1>:d     r236.4<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r236.5<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r173:1  0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L17712                  L17712                
L17120:
(W)     or (1|M0)                r2.3<1>:d     r236.4<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r236.5<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r174:1  0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L17712                  L17712                
L17328:
(W)     or (1|M0)                r2.3<1>:d     r236.4<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r236.5<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r175:1  0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L17712                  L17712                
L17536:
(W)     or (1|M0)                r2.3<1>:d     r236.4<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r176:1  0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
L17712:
        join (8|M0)                          L27312                                
L17728:
(W)     shl (1|M0)               r250.2<1>:d   r114.6<0;1,0>:d   3:w              
(W)     mov (1|M0)               r2.3<1>:d     8:w                              
(W)     bfn.0xFE (1|M0)          r250.3<1>:ud  r250.2<0;0>:ud    r2.3<0;0>:ud      r114.1<0>:ud     {I@1} // s0|s1|s2
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r250.3<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L27312                  L27312                
L17808:
(W)     mul (1|M0)               acc0.0<1>:ud  r250.3<0;1,0>:ud  r2.4<0;1,0>:uw  
(W)     add (1|M0)               r250.4<1>:d   r2.0<0;1,0>:d     -r250.3<0;1,0>:d
(W)     mach (1|M0)              r4.0<1>:ud    r250.3<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r250.4<0;1,0>:ud  0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r250.5<1>:d   r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r5.0<1>:ud    r248.0<1;1,0>:ud  r250.5<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r250.6<1>:d   r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r8.1<2>:ud    r6.0<1;0>:ud      r249.0<1;0>:ud    r250.6<0>:ud     {I@1}
        mov (8|M0)               r8.0<2>:d     r5.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r8      r177:1  0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L18096                  L18096                
L18016:
        addc (8|M0)              r3.0<1>:ud    r251.0<1;1,0>:ud  r250.5<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r6.1<2>:ud    r4.0<1;0>:ud      r252.0<1;0>:ud    r250.6<0>:ud     {I@1}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r6      r185:1  0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
        goto (8|M0)                          L18096                  L20840                
L18096:
        join (8|M0)                          L20840                                
L18112:
(W)     or (1|M0)                r2.3<1>:d     r250.3<0;1,0>:d   1:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r250.4<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r250.7<1>:d   r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$4.src}
        addc (8|M0)              r6.0<1>:ud    r248.0<1;1,0>:ud  r250.7<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r253.0<1>:d   r5.1<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r249.0<1;0>:ud    r253.0<0>:ud     {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r8      r178:1  0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L19488                  L19488                
L18312:
(W)     or (1|M0)                r2.3<1>:d     r250.3<0;1,0>:d   2:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r250.4<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$5.src}
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r179:1  0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L19488                  L19488                
L18520:
(W)     or (1|M0)                r2.3<1>:d     r250.3<0;1,0>:d   3:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r250.4<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r180:1  0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L19488                  L19488                
L18720:
(W)     or (1|M0)                r2.3<1>:d     r250.3<0;1,0>:d   4:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r250.4<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r181:1  0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L19488                  L19488                
L18920:
(W)     or (1|M0)                r2.3<1>:d     r250.3<0;1,0>:d   5:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r250.4<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r182:1  0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L19488                  L19488                
L19120:
(W)     or (1|M0)                r2.3<1>:d     r250.3<0;1,0>:d   6:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r250.4<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r183:1  0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L19488                  L19488                
L19320:
(W)     or (1|M0)                r2.3<1>:d     r250.3<0;1,0>:d   7:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r184:1  0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
L19488:
        join (8|M0)                          L20840                                
L19504:
        addc (8|M0)              r3.0<1>:ud    r251.0<1;1,0>:ud  r250.5<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r251.0<1;1,0>:ud  r250.7<0;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M0)              r6.1<2>:ud    r4.0<1;0>:ud      r252.0<1;0>:ud    r250.6<0>:ud     {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$5.src}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r253.0<0>:ud     {I@2}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r6      r185:1  0x0            0x04000584           {A@3,$13} // wr:2+1, rd:0; store.ugm.d32.a64
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r186:1  0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L20840                  L20840                
L19664:
(W)     or (1|M0)                r2.3<1>:d     r250.3<0;1,0>:d   2:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r250.4<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$13.src}
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r187:1  0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L20840                  L20840                
L19872:
(W)     or (1|M0)                r2.3<1>:d     r250.3<0;1,0>:d   3:w               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r250.4<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r188:1  0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L20840                  L20840                
L20072:
(W)     or (1|M0)                r2.3<1>:d     r250.3<0;1,0>:d   4:w               {Compacted}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r250.4<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r189:1  0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L20840                  L20840                
L20272:
(W)     or (1|M0)                r2.3<1>:d     r250.3<0;1,0>:d   5:w               {Compacted}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r250.4<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r190:1  0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L20840                  L20840                
L20472:
(W)     or (1|M0)                r2.3<1>:d     r250.3<0;1,0>:d   6:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r250.4<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r191:1  0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L20840                  L20840                
L20672:
(W)     or (1|M0)                r2.3<1>:d     r250.3<0;1,0>:d   7:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r192:1  0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
L20840:
        join (8|M0)                          L27312                                
L20856:
(W)     mov (1|M0)               r2.3<1>:d     16:w                              
(W)     bfn.0xFE (1|M0)          r253.1<1>:ud  r250.2<0;0>:ud    r2.3<0;0>:ud      r114.1<0>:ud     {I@1} // s0|s1|s2
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r253.1<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L27312                  L27312                
L20920:
(W)     mul (1|M0)               acc0.0<1>:ud  r253.1<0;1,0>:ud  r2.4<0;1,0>:uw  
(W)     add (1|M0)               r253.2<1>:d   r2.0<0;1,0>:d     -r253.1<0;1,0>:d
(W)     mach (1|M0)              r4.0<1>:ud    r253.1<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r253.2<0;1,0>:ud  0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r253.3<1>:d   r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r5.0<1>:ud    r248.0<1;1,0>:ud  r253.3<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r253.4<1>:d   r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        sync.allrd                           ($5,$12)                
        add3 (8|M0)              r8.1<2>:ud    r6.0<1;0>:ud      r249.0<1;0>:ud    r253.4<0>:ud     {I@1}
        mov (8|M0)               r8.0<2>:d     r5.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r8      r193:1  0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L21224                  L21224                
L21144:
        addc (8|M0)              r3.0<1>:ud    r251.0<1;1,0>:ud  r253.3<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r6.1<2>:ud    r4.0<1;0>:ud      r252.0<1;0>:ud    r253.4<0>:ud     {I@1}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r6      r201:1  0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
        goto (8|M0)                          L21224                  L24080                
L21224:
        join (8|M0)                          L24080                                
L21240:
(W)     or (1|M0)                r2.3<1>:d     r253.1<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r253.2<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r253.5<1>:d   r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$5.src}
        addc (8|M0)              r6.0<1>:ud    r248.0<1;1,0>:ud  r253.5<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r253.6<1>:d   r5.1<0;1,0>:d     r5.0<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r249.0<1;0>:ud    r253.6<0>:ud     {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r8      r194:1  0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L22680                  L22680                
L21456:
(W)     or (1|M0)                r2.3<1>:d     r253.1<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r253.2<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$6.src}
        sync.allrd                           null                            
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r195:1  0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L22680                  L22680                
L21672:
(W)     or (1|M0)                r2.3<1>:d     r253.1<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r253.2<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r196:1  0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L22680                  L22680                
L21880:
(W)     or (1|M0)                r2.3<1>:d     r253.1<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r253.2<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r197:1  0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.1) goto (8|M0)                          L22680                  L22680                
L22088:
(W)     or (1|M0)                r2.3<1>:d     r253.1<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r253.2<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r198:1  0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L22680                  L22680                
L22296:
(W)     or (1|M0)                r2.3<1>:d     r253.1<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r253.2<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r199:1  0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L22680                  L22680                
L22504:
(W)     or (1|M0)                r2.3<1>:d     r253.1<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r200:1  0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
L22680:
        join (8|M0)                          L24080                                
L22696:
        addc (8|M0)              r3.0<1>:ud    r251.0<1;1,0>:ud  r253.3<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r251.0<1;1,0>:ud  r253.5<0;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M0)              r6.1<2>:ud    r4.0<1;0>:ud      r252.0<1;0>:ud    r253.4<0>:ud     {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$6.src}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        sync.allrd                           null                            
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r253.6<0>:ud     {I@2}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r6      r201:1  0x0            0x04000584           {A@3,$14} // wr:2+1, rd:0; store.ugm.d32.a64
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r202:1  0x0            0x04000584           {A@1,$15} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L24080                  L24080                
L22856:
(W)     or (1|M0)                r2.3<1>:d     r253.1<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r253.2<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$14.src}
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r203:1  0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L24080                  L24080                
L23072:
(W)     or (1|M0)                r2.3<1>:d     r253.1<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r253.2<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r204:1  0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L24080                  L24080                
L23280:
(W)     or (1|M0)                r2.3<1>:d     r253.1<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r253.2<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r205:1  0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L24080                  L24080                
L23488:
(W)     or (1|M0)                r2.3<1>:d     r253.1<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r253.2<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r206:1  0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L24080                  L24080                
L23696:
(W)     or (1|M0)                r2.3<1>:d     r253.1<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r253.2<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r207:1  0x0            0x04000584           {A@1,$12} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L24080                  L24080                
L23904:
(W)     or (1|M0)                r2.3<1>:d     r253.1<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r208:1  0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
L24080:
        join (8|M0)                          L27312                                
L24096:
(W)     mov (1|M0)               r2.3<1>:d     24:w                              
(W)     bfn.0xFE (1|M0)          r253.7<1>:ud  r250.2<0;0>:ud    r2.3<0;0>:ud      r114.1<0>:ud     {I@1} // s0|s1|s2
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r253.7<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L27312                  L27312                
L24160:
(W)     mul (1|M0)               acc0.0<1>:ud  r253.7<0;1,0>:ud  r2.4<0;1,0>:uw  
(W)     add (1|M0)               r254.0<1>:d   r2.0<0;1,0>:d     -r253.7<0;1,0>:d {Compacted}
(W)     mach (1|M0)              r4.0<1>:ud    r253.7<0;1,0>:ud  r2.2<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r254.0<0;1,0>:ud  0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r254.1<1>:d   r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r5.0<1>:ud    r248.0<1;1,0>:ud  r254.1<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r254.2<1>:d   r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$5.src}
        sync.allrd                           ($4,$6)                
        add3 (8|M0)              r8.1<2>:ud    r6.0<1;0>:ud      r249.0<1;0>:ud    r254.2<0>:ud     {I@1}
        mov (8|M0)               r8.0<2>:d     r5.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r8      r209:1  0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.0)  goto (8|M0)                          L24456                  L24456                
L24376:
        addc (8|M0)              r3.0<1>:ud    r251.0<1;1,0>:ud  r254.1<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r6.1<2>:ud    r4.0<1;0>:ud      r252.0<1;0>:ud    r254.2<0>:ud     {I@1}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r6      r217:1  0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
        goto (8|M0)                          L24456                  L27312                
L24456:
        join (8|M0)                          L27312                                
L24472:
(W)     or (1|M0)                r2.3<1>:d     r253.7<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r254.0<0;1,0>:d   2:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r254.3<1>:d   r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$6.src}
        addc (8|M0)              r6.0<1>:ud    r248.0<1;1,0>:ud  r254.3<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r254.4<1>:d   r5.1<0;1,0>:d     r5.0<0;1,0>:d    {I@2}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r8.1<2>:ud    r7.0<1;0>:ud      r249.0<1;0>:ud    r254.4<0>:ud     {I@1}
        mov (8|M0)               r8.0<2>:d     r6.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r8      r210:1  0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L25912                  L25912                
L24688:
(W)     or (1|M0)                r2.3<1>:d     r253.7<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r254.0<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$7.src}
        sync.allrd                           null                            
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r211:1  0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L25912                  L25912                
L24904:
(W)     or (1|M0)                r2.3<1>:d     r253.7<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r254.0<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r212:1  0x0            0x04000584           {A@1,$9} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.0)  goto (8|M0)                          L25912                  L25912                
L25112:
(W)     or (1|M0)                r2.3<1>:d     r253.7<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r254.0<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r213:1  0x0            0x04000584           {A@1,$10} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L25912                  L25912                
L25320:
(W)     or (1|M0)                r2.3<1>:d     r253.7<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r254.0<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r214:1  0x0            0x04000584           {A@1,$11} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L25912                  L25912                
L25528:
(W)     or (1|M0)                r2.3<1>:d     r253.7<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r254.0<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r215:1  0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L25912                  L25912                
L25736:
(W)     or (1|M0)                r2.3<1>:d     r253.7<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r248.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r249.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r216:1  0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
L25912:
        join (8|M0)                          L27312                                
L25928:
        addc (8|M0)              r3.0<1>:ud    r251.0<1;1,0>:ud  r254.1<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r5.0<1>:ud    r251.0<1;1,0>:ud  r254.3<0;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M0)              r6.1<2>:ud    r4.0<1;0>:ud      r252.0<1;0>:ud    r254.2<0>:ud     {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$7.src}
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                   
        sync.allrd                           null                            
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r254.4<0>:ud     {I@2}
        mov (8|M0)               r10.0<2>:d    r5.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r6      r217:1  0x0            0x04000584           {A@3,$15} // wr:2+1, rd:0; store.ugm.d32.a64
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r218:1  0x0            0x04000584           {A@1,$0} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L27312                  L27312                
L26088:
(W)     or (1|M0)                r2.3<1>:d     r253.7<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r254.0<0;1,0>:ud  0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$15.src}
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r219:1  0x0            0x04000584           {A@1,$1} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L27312                  L27312                
L26304:
(W)     or (1|M0)                r2.3<1>:d     r253.7<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r254.0<0;1,0>:d   4:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r220:1  0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(f0.1)  goto (8|M0)                          L27312                  L27312                
L26512:
(W)     or (1|M0)                r2.3<1>:d     r253.7<0;1,0>:d   4:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r254.0<0;1,0>:ud  0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r221:1  0x0            0x04000584           {A@1,$3} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L27312                  L27312                
L26720:
(W)     or (1|M0)                r2.3<1>:d     r253.7<0;1,0>:d   5:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r254.0<0;1,0>:d   6:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r222:1  0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
(f1.1)  goto (8|M0)                          L27312                  L27312                
L26928:
(W)     or (1|M0)                r2.3<1>:d     r253.7<0;1,0>:d   6:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r254.0<0;1,0>:ud  0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r223:1  0x0            0x04000584           {A@1,$5} // wr:2+1, rd:0; store.ugm.d32.a64
(~f1.0) goto (8|M0)                          L27312                  L27312                
L27136:
(W)     or (1|M0)                r2.3<1>:d     r253.7<0;1,0>:d   7:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r251.0<1;1,0>:ud  r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r252.0<1;0>:ud    r6.0<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
// Store y[token * n + row] for one live token.
        send.ugm (8|M0)          null     r10     r224:1  0x0            0x04000584           {A@1,$6} // wr:2+1, rd:0; store.ugm.d32.a64
L27312:
        join (8|M0)                          L27328                                
L27328:
(W)     mov (8|M0)               r255.0<1>:f   r113.0<1;1,0>:f                  {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L27352:
(W)     mov (16|M0)              null<1>:ud    0x95FC9D69:ud                             
(W)     mov (16|M0)              null<1>:ud    0xEB6665D1:ud                             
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
