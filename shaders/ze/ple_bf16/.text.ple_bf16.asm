// ple_bf16(x, w, y, k, n): y[row] = dot(w[row], x), BF16 weights. SIMD16; four rows per thread, 16 values
// of k per step. Baseline ple_bf16.cl. Registers: r8-r11 the four row pointers' address registers,
// advanced each step; r15-r18 the rows' 16 BF16 values; r22 the 16 floats of x.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r44.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r44.1<0;1,0>:d    5:w               {Compacted,A@1}
(W)     shl (1|M0)               r3.0<1>:d     r44.8<0;1,0>:ub   2:w              
(W)     add (1|M0)               r45.0<1>:d    r2.0<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r45.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
// Return when the thread's first row is past n.
(~f0.1) goto (16|M0)                         L2776                  L2776                
L144:
(W)     add (1|M0)               r2.0<1>:d     r1.7<0;1,0>:d     -1:w               {Compacted}
(W)     or (1|M0)                r45.2<1>:d    r45.0<0;1,0>:d    1:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r45.0<0;1,0>:ud   r2.0<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r13.0<1>:ud   r45.2<0;1,0>:ud   r2.0<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    r1.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r45.4<1>:d    r45.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r22.0<1>:ud   r45.4<0;1,0>:ud   r2.0<0;1,0>:ud   {I@2}
(W)     shl (1|M0)               r6.0<1>:d     r4.0<0;1,0>:d     1:w               {Compacted,I@2}
(W)     or (1|M0)                r45.6<1>:d    r45.0<0;1,0>:d    3:w               {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r6.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     sel (1|M0)    (lt)f0.0   r33.0<1>:ud   r45.6<0;1,0>:ud   r2.0<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r13.0<0;1,0>:ud   r1.12<0;1,0>:uw 
(W)     mach (1|M0)              r15.0<1>:ud   r13.0<0;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r1.6<0;1,0>:d     0:w               {Compacted}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r8.0<1>:d     r5.0<0;1,0>:d     1:w               {Compacted}
(W)     shl (1|M0)               r16.0<1>:d    r14.0<0;1,0>:d    1:w               {Compacted,I@2}
(W)     shr (1|M0)               r7.0<1>:ud    r4.0<0;1,0>:ud    31:w              
(W)     addc (1|M0)              r20.0<1>:ud   r16.0<0;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r18.0<1>:d    r15.0<0;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r22.0<0;1,0>:ud   r1.12<0;1,0>:uw 
(W)     mach (1|M0)              r24.0<1>:ud   r22.0<0;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r17.0<1>:ud   r14.0<0;1,0>:ud   31:w              
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r27.0<1>:d    r24.0<0;1,0>:d    1:w               {Compacted,I@3}
(W)     shl (1|M0)               r25.0<1>:d    r23.0<0;1,0>:d    1:w               {Compacted,I@2}
(W)     shr (1|M0)               r26.0<1>:ud   r23.0<0;1,0>:ud   31:w              
(W)     addc (1|M0)              r31.0<1>:ud   r25.0<0;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (8|M0)               r46.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r32.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r33.0<0;1,0>:ud   r1.12<0;1,0>:uw 
(W)     mach (1|M0)              r35.0<1>:ud   r33.0<0;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r10.0<1>:d    r8.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r34.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r38.0<1>:d    r35.0<0;1,0>:d    1:w               {Compacted,I@3}
(W)     shl (1|M0)               r36.0<1>:d    r34.0<0;1,0>:d    1:w               {Compacted,I@2}
(W)     shr (1|M0)               r37.0<1>:ud   r34.0<0;1,0>:ud   31:w              
(W)     addc (1|M0)              r61.0<1>:ud   r36.0<0;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r19.0<1>:d    r18.0<0;1,0>:d    r17.0<0;1,0>:d   {Compacted}
(W)     or (1|M0)                r30.0<1>:d    r27.0<0;1,0>:d    r26.0<0;1,0>:d   {Compacted}
(W)     or (1|M0)                r39.0<1>:d    r38.0<0;1,0>:d    r37.0<0;1,0>:d   {Compacted,I@4}
(W)     mov (1|M0)               r40.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r61.2<1>:ud   r11.0<0;1,0>:ud                 
(W)     mov (1|M0)               r61.3<1>:ud   r20.0<0;1,0>:ud                 
(W)     mov (1|M0)               r61.1<1>:ud   r31.0<0;1,0>:ud                 
(W)     add (8|M0)               r46.8<1>:w    r46.0<1;1,0>:w    8:w              
(W)     add3 (1|M0)              r45.1<1>:ud   r12.0<0;0>:ud     r10.0<0;0>:ud     r1.3<0>:ud      
(W)     add3 (1|M0)              r45.3<1>:ud   r21.0<0;0>:ud     r19.0<0;0>:ud     r1.3<0>:ud       {I@7}
(W)     add3 (1|M0)              r45.5<1>:ud   r32.0<0;0>:ud     r30.0<0;0>:ud     r1.3<0>:ud       {I@7}
(W)     add3 (1|M0)              r45.7<1>:ud   r40.0<0;0>:ud     r39.0<0;0>:ud     r1.3<0>:ud       {I@7}
(~f0.0) goto (16|M0)                         L888                  L888                
L824:
        mov (16|M0)              r47.0<1>:ud   0x0:ud                             
        mov (16|M0)              r49.0<1>:ud   0x0:ud                             
        mov (16|M0)              r56.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r58.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L888                  L1760                
L888:
        join (16|M0)                         L1760                                
L904:
        mov (16|M0)              r58.0<1>:ud   0x0:ud                              {F@1}
        mov (16|M0)              r56.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r49.0<1>:f    0.0:f                               {Compacted,I@4}
        mov (16|M0)              r47.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r51.0<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r51.1<1>:d    r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r51.2<1>:d    0:w                              
(W)     mov (4|M0)               r52.4<1>:d    r61.0<1;1,0>:d                  
// Loop over the k / 16 blocks.
L1008:
(W)     shl (1|M0)               r2.0<1>:d     r51.2<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               r3.0<2>:d     r52.7<0;1,0>:d                   {I@2}
(W)     mov (1|M0)               r3.1<2>:d     r45.3<0;1,0>:d                  
(W)     mov (1|M0)               r4.0<2>:d     r52.6<0;1,0>:d                  
(W)     mov (1|M0)               r4.1<2>:f     r45.1<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r5.0<2>:d     r52.5<0;1,0>:d                  
(W)     mov (1|M0)               r5.1<2>:d     r45.5<0;1,0>:d                  
(W)     mov (1|M0)               r6.0<2>:d     r52.4<0;1,0>:d                  
(W)     mov (1|M0)               r6.1<2>:d     r45.7<0;1,0>:d                  
(W)     addc (1|M0)              r7.0<1>:ud    r2.0<0;1,0>:ud    r51.0<0;1,0>:ud  {AccWrEn,I@7}
(W)     shr (1|M0)               r12.0<1>:ud   r51.2<0;1,0>:ud   30:w              
(W)     mov (2|M0)               r9.0<1>:f     r3.0<1;1,0>:f                    {Compacted,A@7}
(W)     mov (2|M0)               r8.0<1>:f     r4.0<1;1,0>:f                    {Compacted,A@2}
(W)     mov (2|M0)               r10.0<1>:f    r5.0<1;1,0>:f                    {Compacted,A@5}
(W)     mov (2|M0)               r11.0<1>:f    r6.0<1;1,0>:f                    {Compacted,A@3}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
// Block read: 16 BF16 values of one row (8 dwords).
(W)     send.ugm (1|M0)          r16      r9      null:0  0x0            0x0210C580           {A@4,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Block read: 16 BF16 values of one row.
(W)     send.ugm (1|M0)          r15      r8      null:0  0x0            0x0210C580           {A@3,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Block read: 16 BF16 values of one row.
(W)     send.ugm (1|M0)          r17      r10     null:0  0x0            0x0210C580           {A@2,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,F@1}
// Block read: 16 BF16 values of one row.
(W)     send.ugm (1|M0)          r18      r11     null:0  0x0            0x0210C580           {$3} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r19.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r19.1<2>:ud   r14.0<0;0>:ud     r12.0<0;0>:ud     r51.1<0>:ud      {I@1}
(W)     addc (1|M0)              r52.0<1>:ud   r52.6<0;1,0>:ud   0x20:ud              {AccWrEn}
(W)     mov (2|M0)               r20.0<1>:f    r19.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (1|M0)               r24.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
// Block read: 16 floats of x, shared by the four rows.
(W)     send.ugm (1|M0)          r22      r20     null:0  0x0            0x0220D580           {$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     addc (1|M0)              r53.0<1>:ud   r52.7<0;1,0>:ud   0x20:ud              {AccWrEn}
(W)     add (1|M0)               r51.2<1>:d    r51.2<0;1,0>:d    16:w              
(W)     mov (1|M0)               r25.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r54.0<1>:ud   r52.5<0;1,0>:ud   0x20:ud              {AccWrEn}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r51.2<0;1,0>:ud   r1.6<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r42.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r55.0<1>:ud   r52.4<0;1,0>:ud   0x20:ud              {AccWrEn}
(W)     add (1|M0)               r45.1<1>:ud   r24.0<0;1,0>:ud   r45.1<0;1,0>:ud 
(W)     mov (1|M0)               r43.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r45.3<1>:ud   r25.0<0;1,0>:ud   r45.3<0;1,0>:ud  {I@7}
(W)     add (1|M0)               r45.5<1>:ud   r42.0<0;1,0>:ud   r45.5<0;1,0>:ud  {I@5}
(W)     add (1|M0)               r45.7<1>:ud   r43.0<0;1,0>:ud   r45.7<0;1,0>:ud  {I@3}
        mov (16|M0)              r32.0<1>:d    r16.0<1;1,0>:uw                  {$0.dst}
        mov (16|M0)              r28.0<1>:d    r15.0<1;1,0>:uw                  {$1.dst}
        mov (16|M0)              r36.0<1>:d    r17.0<1;1,0>:uw                  {$2.dst}
        mov (16|M0)              r40.0<1>:d    r18.0<1;1,0>:uw                  {$3.dst}
        shl (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    16:w               {Compacted,I@4}
        shl (16|M0)              r28.0<1>:d    r28.0<1;1,0>:d    16:w               {Compacted,I@4}
        shl (16|M0)              r36.0<1>:d    r36.0<1;1,0>:d    16:w               {Compacted,I@4}
        shl (16|M0)              r40.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$4.dst}
        mad (16|M0)              r47.0<1>:f    r47.0<1;0>:f      r22.0<1;0>:f      r28.0<1>:f       {Compacted,I@3}
        mad (16|M0)              r49.0<1>:f    r49.0<1;0>:f      r22.0<1;0>:f      r32.0<1>:f       {Compacted}
        mad (16|M0)              r56.0<1>:f    r56.0<1;0>:f      r22.0<1;0>:f      r36.0<1>:f       {Compacted,I@2}
        mad (16|M0)              r58.0<1>:f    r58.0<1;0>:f      r22.0<1;0>:f      r40.0<1>:f       {Compacted,I@1}
(~f1.0) goto (16|M0)                         L1760                  L1760                
L1680:
(W)     mov (1|M0)               r52.4<1>:d    r55.0<0;1,0>:d                  
(W)     mov (1|M0)               r52.5<1>:d    r54.0<0;1,0>:d                  
(W)     mov (1|M0)               r52.6<1>:d    r52.0<0;1,0>:d                  
(W)     mov (1|M0)               r52.7<1>:d    r53.0<0;1,0>:d                  
// Next block.
(W)     jmpi                                 L1008                                
// Sum each row's lanes; lane 0 stores the rows below n.
L1760:
        join (16|M0)                         L2776                                
L1776:
(W)     mov (16|M0)              r2.0<1>:ud    0x0:ud                             
(W)     mov (16|M0)              r8.0<1>:ud    0x0:ud                             
(W)     mov (16|M0)              r14.0<1>:ud   0x0:ud                             
(W)     mov (16|M0)              r20.0<1>:ud   0x0:ud                             
        mov (16|M0)              r2.0<1>:ud    r47.0<1;1,0>:ud                  {F@4}
        mov (16|M0)              r8.0<1>:ud    r49.0<1;1,0>:ud                  {F@3}
        mov (16|M0)              r14.0<1>:ud   r56.0<1;1,0>:ud                  {F@2}
        mov (16|M0)              r20.0<1>:ud   r58.0<1;1,0>:ud                  {F@1}
(W)     add (8|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,I@4}
(W)     add (8|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,I@3}
(W)     add (8|M0)               r16.0<1>:f    r14.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,I@2}
(W)     add (8|M0)               r22.0<1>:f    r20.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,I@1}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@4}
(W)     mov (4|M0)               r11.0<1>:ud   r10.4<1;1,0>:ud                  {F@3}
(W)     mov (4|M0)               r17.0<1>:ud   r16.4<1;1,0>:ud                  {F@2}
(W)     mov (4|M0)               r23.0<1>:ud   r22.4<1;1,0>:ud                  {F@1}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r46.0<1;1,0>:w    0:w              
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@5}
(W)     add (4|M0)               r12.0<1>:f    r10.0<1;1,0>:f    r11.0<1;1,0>:f   {I@4}
(W)     add (4|M0)               r18.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f   {I@3}
(W)     add (4|M0)               r24.0<1>:f    r22.0<1;1,0>:f    r23.0<1;1,0>:f   {I@2}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {Compacted,F@4}
(W)     add (1|M0)               r7.1<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r13.0<1>:f    r12.0<0;1,0>:f    r12.2<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r13.1<1>:f    r12.1<0;1,0>:f    r12.3<0;1,0>:f  
(W)     add (1|M0)               r19.0<1>:f    r18.0<0;1,0>:f    r18.2<0;1,0>:f   {Compacted,F@6}
(W)     add (1|M0)               r19.1<1>:f    r18.1<0;1,0>:f    r18.3<0;1,0>:f  
(W)     add (1|M0)               r25.0<1>:f    r24.0<0;1,0>:f    r24.2<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r25.1<1>:f    r24.1<0;1,0>:f    r24.3<0;1,0>:f  
(W)     add (1|M0)               r60.0<1>:f    r7.0<0;1,0>:f     r7.1<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r62.0<1>:f    r13.0<0;1,0>:f    r13.1<0;1,0>:f   {Compacted,F@6}
(W)     add (1|M0)               r64.0<1>:f    r19.0<0;1,0>:f    r19.1<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r66.0<1>:f    r25.0<0;1,0>:f    r25.1<0;1,0>:f   {Compacted,F@4}
(~f1.1) goto (16|M0)                         L2776                  L2776                
L2224:
(W)     mov (1|M0)               r51.3<1>:d    r1.4<0;1,0>:d                   
(W)     shl (1|M0)               r2.0<1>:d     r45.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r51.4<1>:d    r1.5<0;1,0>:d                   
(W)     addc (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    r51.3<0;1,0>:ud  {AccWrEn,I@2}
(W)     shr (1|M0)               r4.0<1>:ud    r45.0<0;1,0>:ud   30:w              
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r45.2<0;1,0>:ud   r1.7<0;1,0>:ud  
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@4}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r51.4<0>:ud      {I@1}
// Store y[first].
(W)     send.ugm (1|M0)          null     r8      r60:1   0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(~f1.0) goto (16|M0)                         L2472                  L2472                
L2376:
(W)     shl (1|M0)               r2.0<1>:d     r45.2<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r4.0<1>:ud    r45.2<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    r51.3<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r51.4<0>:ud      {I@1}
// Store y[first + 1].
(W)     send.ugm (1|M0)          null     r8      r62:1   0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L2472:
        join (16|M0)                         L2776                                
L2488:
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r45.4<0;1,0>:ud   r1.7<0;1,0>:ud  
(~f0.1) goto (16|M0)                         L2624                  L2624                
L2520:
(W)     shl (1|M0)               r2.0<1>:d     r45.4<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r4.0<1>:ud    r45.4<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    r51.3<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($5,$6)                
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r51.4<0>:ud      {I@1}
// Store y[first + 2].
(W)     send.ugm (1|M0)          null     r8      r64:1   0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L2624:
        join (16|M0)                         L2776                                
L2640:
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r45.6<0;1,0>:ud   r1.7<0;1,0>:ud  
(~f0.0) goto (16|M0)                         L2776                  L2776                
L2672:
(W)     shl (1|M0)               r2.0<1>:d     r45.6<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r4.0<1>:ud    r45.6<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r2.0<0;1,0>:ud    r51.3<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($5,$6,$7)                
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r51.4<0>:ud      {I@1}
// Store y[first + 3].
(W)     send.ugm (1|M0)          null     r8      r66:1   0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L2776:
        join (16|M0)                         L2792                                
L2792:
(W)     mov (8|M0)               r127.0<1>:f   r44.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2816:
(W)     mov (16|M0)              null<1>:ud    0xFD47405C:ud                             
(W)     mov (16|M0)              null<1>:ud    0x66311E74:ud                             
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
