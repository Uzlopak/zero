// hc_down_q8(x, words, scales, y, k, n, rank, scale): one token's hyper-connection down projection, Q8_0 rows in FP32,
// then v * scale with SiLU below rank. Workgroup of 16 subgroups of 8 takes two rows; subgroup s takes the 128-value
// chunks s, s + 16, ..., lane l values 16l..16l+15; the 16 partial sums meet in SLM in subgroup order.
// Baseline ../hc_down_q8.cl.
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
(W)     mov (8|M0)               r79.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     shr (1|M0)               r93.5<1>:ud   r5.0<0;1,0>:ud    7:w               {A@1}
(W)     mov (1|M0)               r93.6<1>:d    r79.8<0;1,0>:ub                  {I@3}
(W)     mov (8|M0)               r93.0<1>:w    0x76543210:v                              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r93.5<0;1,0>:ud   r93.6<0;1,0>:ud  {I@2}
(W)     shl (1|M0)               r93.4<1>:d    r79.1<0;1,0>:d    1:w              
// A subgroup whose first chunk is past k / 128 skips the loop; its sums stay zero.
(f1.1)  goto (8|M0)                          L440                  L440                
L400:
        mov (8|M0)               r97.0<1>:ud   0x0:ud                             
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L440                  L2968                
L440:
        join (8|M0)                          L2968                                
L456:
(W)     add (1|M0)               r3.0<1>:d     r5.1<0;1,0>:d     -1:w               {Compacted,$1.dst}
(W)     shr (1|M0)               r5.4<1>:ud    r5.0<0;1,0>:ud    2:w              
(W)     sel (1|M0)    (lt)f0.0   r7.0<1>:ud    r93.4<0;1,0>:ud   r3.0<0;1,0>:ud   {I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r5.0<0;1,0>:ud    5:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r5.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r5.4<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r12.0<1>:d    r93.4<0;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r6.0<0;1,0>:uw   {I@5}
(W)     sel (1|M0)    (lt)f0.0   r13.0<1>:ud   r12.0<0;1,0>:ud   r3.0<0;1,0>:ud   {I@3}
(W)     mach (1|M0)              r11.0<1>:ud   r7.0<0;1,0>:ud    r6.0<0;1,0>:ud   {AccWrEn}
        shl (8|M0)               r2.0<1>:w     r93.0<1;1,0>:w    4:w               {$0.dst}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r13.0<0;1,0>:ud   r5.8<0;1,0>:uw   {I@4}
(W)     mach (1|M0)              r15.0<1>:ud   r13.0<0;1,0>:ud   r5.4<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r19.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r13.0<0;1,0>:ud   r6.0<0;1,0>:uw  
(W)     mach (1|M0)              r17.0<1>:ud   r13.0<0;1,0>:ud   r6.0<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r18.0<1>:ud   r8.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r21.0<1>:d    r11.0<0;1,0>:d    1:w               {Compacted,I@7}
(W)     shr (1|M0)               r20.0<1>:ud   r10.0<0;1,0>:ud   31:w               {I@7}
(W)     shl (1|M0)               r23.0<1>:d    r15.0<0;1,0>:d    2:w               {Compacted,I@7}
(W)     shr (1|M0)               r22.0<1>:ud   r14.0<0;1,0>:ud   30:w               {I@7}
(W)     shl (1|M0)               r25.0<1>:d    r17.0<0;1,0>:d    1:w               {Compacted,I@7}
(W)     shr (1|M0)               r24.0<1>:ud   r16.0<0;1,0>:ud   31:w               {I@6}
(W)     mov (1|M0)               r93.7<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r102.0<1>:d   r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r100.0<1>:d   r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r100.1<1>:d   r4.3<0;1,0>:d                   
(W)     mov (1|M0)               r100.2<1>:d   r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r100.3<1>:d   r4.5<0;1,0>:d                   
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r101.4<1>:d   r93.6<0;1,0>:d                  
(W)     shl (1|M0)               r100.4<1>:d   r8.0<0;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r99.0<1>:d    r2.0<1;1,0>:uw                  
(W)     shl (1|M0)               r100.6<1>:d   r10.0<0;1,0>:d    1:w               {Compacted}
(W)     shl (1|M0)               r101.0<1>:d   r14.0<0;1,0>:d    2:w               {Compacted}
(W)     or (1|M0)                r100.5<1>:d   r19.0<0;1,0>:d    r18.0<0;1,0>:d   {Compacted}
(W)     shl (1|M0)               r101.2<1>:d   r16.0<0;1,0>:d    1:w               {Compacted}
(W)     or (1|M0)                r100.7<1>:d   r21.0<0;1,0>:d    r20.0<0;1,0>:d   {Compacted}
(W)     or (1|M0)                r101.1<1>:d   r23.0<0;1,0>:d    r22.0<0;1,0>:d   {Compacted}
(W)     or (1|M0)                r101.3<1>:d   r25.0<0;1,0>:d    r24.0<0;1,0>:d   {Compacted}
// Loop over this subgroup's chunks c: 16 activations per lane, then each row's 16 weights and scale.
L1016:
(W)     shl (1|M0)               r2.0<1>:d     r101.4<0;1,0>:d   7:w               {Compacted,I@7}
(W)     add (1|M0)               r101.5<1>:d   r101.4<0;1,0>:d   16:w              
        add (8|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r99.0<1;1,0>:d   {Compacted,I@2}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r101.5<0;1,0>:ud  r93.5<0;1,0>:ud  {I@2}
        shl (8|M0)               r6.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r9.0<1>:ud    r6.0<1;1,0>:ud    r93.7<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        shr (8|M0)               r12.0<1>:ud   r3.0<1;1,0>:ud    4:w              
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r102.0<0>:ud     {I@3}
        addc (8|M0)              r11.0<1>:ud   r9.0<1;1,0>:ud    0x20:ud              {AccWrEn,Compacted,I@3}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    268435454:d               {I@3}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r100.0<0;1,0>:ud  r3.0<1;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r43.0<2>:d    r9.0<1;1,0>:d                   
        add (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud  r100.1<0;1,0>:ud
        addc (8|M0)              r17.0<1>:ud   r100.2<0;1,0>:ud  r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@5}
        mov (8|M0)               r43.1<2>:d    r10.0<1;1,0>:d                  
        add (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud  r100.3<0;1,0>:ud
        addc (8|M0)              r21.0<1>:ud   r14.0<1;1,0>:ud   r100.4<0;1,0>:ud {AccWrEn,Compacted,I@6}
// Load activations 128c + 16l..+7 (eight floats per lane).
        send.ugm (8|M0)          r46      r43     null:0  0x0            0x04804580           {A@3,$3} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r23.0<1>:ud   r17.0<1;1,0>:ud   r100.6<0;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M0)              r31.1<2>:ud   r22.0<1;0>:ud     r16.0<1;0>:ud     r100.5<0>:ud     {I@2}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r27.0<1>:ud   r14.0<1;1,0>:ud   r101.0<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r31.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
// Load a row's 16 int8 weights of the chunk (four dwords per lane; 128 contiguous bytes per row).
        send.ugm (8|M0)          r35      r31     null:0  0x0            0x04403580           {A@2,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add3 (8|M0)              r33.1<2>:ud   r30.0<1;0>:ud     r16.0<1;0>:ud     r101.1<0>:ud     {I@1}
        mov (8|M0)               r33.0<2>:d    r27.0<1;1,0>:d                  
        add (8|M0)               r54.1<2>:ud   r13.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted}
// Load a row's 16 int8 weights of the chunk (four dwords per lane; 128 contiguous bytes per row).
        send.ugm (8|M0)          r39      r33     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r54.0<2>:d    r11.0<1;1,0>:d                  
        addc (8|M0)              r66.0<1>:ud   r17.0<1;1,0>:ud   r101.2<0;1,0>:ud {AccWrEn,Compacted}
// Load activations 128c + 16l + 8..+15.
        send.ugm (8|M0)          r58      r54     null:0  0x0            0x04804580           {A@2,$6} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r67.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r68.1<2>:ud   r26.0<1;0>:ud     r20.0<1;0>:ud     r100.7<0>:ud    
        mov (8|M0)               r68.0<2>:d    r23.0<1;1,0>:d                  
        add3 (8|M0)              r70.1<2>:ud   r67.0<1;0>:ud     r20.0<1;0>:ud     r101.3<0>:ud     {I@3}
        mov (8|M0)               r70.0<2>:d    r66.0<1;1,0>:d                  
// Load a row's FP16 scale of the lane's 32-value block.
        send.ugm (8|M0)          r72      r68     null:0  0x0            0x04100B80           {A@3,$7} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Load a row's FP16 scale of the lane's 32-value block.
        send.ugm (8|M0)          r73      r70     null:0  0x0            0x04100B80           {A@1,$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
        mov (8|M0)               r74.0<4>:ub   r35.3<4;1,0>:ub                  {$4.dst}
        mov (8|M0)               r75.0<4>:ub   r36.3<4;1,0>:ub                 
        mov (8|M0)               r81.0<4>:ub   r35.2<4;1,0>:ub                 
        mov (8|M0)               r83.0<4>:ub   r36.2<4;1,0>:ub                 
        mov (8|M0)               r76.0<4>:ub   r39.3<4;1,0>:ub                  {$5.dst}
        mov (8|M0)               r77.0<4>:ub   r40.3<4;1,0>:ub                 
        mov (8|M0)               r84.0<4>:ub   r37.3<4;1,0>:ub                 
        mov (8|M0)               r80.0<1>:f    r74.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r82.0<1>:f    r75.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r86.0<4>:ub   r39.2<4;1,0>:ub                 
        mov (8|M0)               r88.0<4>:ub   r40.2<4;1,0>:ub                 
        mov (8|M0)               r89.0<4>:ub   r41.3<4;1,0>:ub                 
        mov (8|M0)               r85.0<1>:f    r76.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r87.0<1>:f    r77.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r91.0<4>:ub   r35.1<4;1,0>:ub                 
        mov (8|M0)               r95.0<4>:ub   r36.1<4;1,0>:ub                 
        mov (8|M0)               r2.0<4>:ub    r37.2<4;1,0>:ub                 
        mov (8|M0)               r3.0<4>:ub    r38.3<4;1,0>:ub                 
        mov (8|M0)               r90.0<1>:f    r81.0<4;1,0>:b                  
        mov (8|M0)               r7.0<4>:ub    r39.1<4;1,0>:ub                 
        mov (8|M0)               r15.0<4>:ub   r40.1<4;1,0>:ub                 
        mov (8|M0)               r17.0<4>:ub   r41.2<4;1,0>:ub                 
        mov (8|M0)               r18.0<4>:ub   r42.3<4;1,0>:ub                 
        mov (8|M0)               r94.0<1>:f    r83.0<4;1,0>:b                  
        mov (8|M0)               r96.0<1>:f    r84.0<4;1,0>:b                  
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               r80.0<1>:f    r49.0<1;1,0>:f    r80.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r82.0<1>:f    r53.0<1;1,0>:f    r82.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r6.0<1>:f     r86.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r14.0<1>:f    r88.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r16.0<1>:f    r89.0<4;1,0>:b                   {I@7}
        mul (8|M0)               r85.0<1>:f    r49.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r87.0<1>:f    r53.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r31.0<4>:ub   r37.1<4;1,0>:ub                 
        mov (8|M0)               r33.0<4>:ub   r38.2<4;1,0>:ub                 
        mov (8|M0)               r71.0<4>:ub   r41.1<4;1,0>:ub                  {$8.src}
        mov (8|M0)               r75.0<4>:ub   r42.2<4;1,0>:ub                 
        mov (8|M0)               r20.0<1>:f    r91.0<4;1,0>:b                  
        mov (8|M0)               r24.0<1>:f    r95.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r30.0<1>:f    r2.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r32.0<1>:f    r3.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r56.0<1>:f    r7.0<4;1,0>:b                    {I@7}
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r68.0<1>:f    r15.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r70.0<1>:f    r17.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r74.0<1>:f    r18.0<4;1,0>:b                   {I@5}
        mul (8|M0)               r96.0<1>:f    r61.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc1.0<1>:f   r80.0<1;0>:f      r48.0<1;0>:f      r90.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r82.0<1;0>:f      r52.0<1;0>:f      r94.0<1>:f       {Compacted}
        mul (8|M0)               r16.0<1>:f    r61.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r34.0<1>:f    r85.0<1;0>:f      r48.0<1;0>:f      r6.0<1>:f        {Compacted}
        mad (8|M0)               r57.0<1>:f    r87.0<1;0>:f      r52.0<1;0>:f      r14.0<1>:f       {Compacted}
        mov (8|M0)               r8.0<1>:f     r39.0<4;1,0>:b                  
        mov (8|M0)               r13.0<1>:f    r40.0<4;1,0>:b                  
        mov (8|M0)               r81.0<1>:f    r35.0<4;1,0>:b                  
        mov (8|M0)               r84.0<1>:f    r36.0<4;1,0>:b                  
        mov (8|M0)               r92.0<1>:f    r31.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r95.0<4>:ub   r38.1<4;1,0>:ub                 
        mul (8|M0)               r32.0<1>:f    r65.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r18.0<1>:f    r75.0<4;1,0>:b                   {I@2}
        mul (8|M0)               r74.0<1>:f    r65.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r80.0<1>:f    acc1.0<1;0>:f     r47.0<1;0>:f      r20.0<1>:f      
        mov (8|M0)               r94.0<1>:f    r33.0<4;1,0>:b                  
        mad (8|M0)               r82.0<1>:f    acc2.0<1;0>:f     r51.0<1;0>:f      r24.0<1>:f      
        mad (8|M0)               r85.0<1>:f    r96.0<1;0>:f      r60.0<1;0>:f      r30.0<1>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r16.0<1;0>:f      r60.0<1;0>:f      r70.0<1>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r57.0<1;0>:f      r51.0<1;0>:f      r68.0<1>:f       {Compacted}
        mov (8|M0)               r19.0<4>:ub   r42.1<4;1,0>:ub                 
        mad (8|M0)               r96.0<1>:f    r34.0<1;0>:f      r47.0<1;0>:f      r56.0<1>:f       {Compacted}
        mov (8|M0)               r16.0<1>:f    r71.0<4;1,0>:b                  
        mov (8|M0)               r28.0<1>:f    r37.0<4;1,0>:b                  
        mov (8|M0)               r44.0<1>:f    r41.0<4;1,0>:b                  
        mad (8|M0)               r45.0<1>:f    r74.0<1;0>:f      r64.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r80.0<1;0>:f      r46.0<1;0>:f      r81.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r29.0<1>:f    r32.0<1;0>:f      r64.0<1;0>:f      r94.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r82.0<1;0>:f      r50.0<1;0>:f      r84.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r85.0<1;0>:f      r59.0<1;0>:f      r92.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r34.0<1>:f    r12.0<1;0>:f      r50.0<1;0>:f      r13.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r48.0<1>:f    r19.0<4;1,0>:b                   {I@1}
        mad (8|M0)               r33.0<1>:f    r96.0<1;0>:f      r46.0<1;0>:f      r8.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r43.0<1>:f    r14.0<1;0>:f      r59.0<1;0>:f      r16.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r32.0<1>:f    r95.0<4;1,0>:b                  
        mov (8|M0)               r69.0<1>:f    r42.0<4;1,0>:b                  
        mov (8|M0)               r57.0<1>:f    r38.0<4;1,0>:b                  
        add (8|M0)               r49.0<1>:f    r20.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@7}
        mad (8|M0)               r50.0<1>:f    acc3.0<1;0>:f     r58.0<1;0>:f      r28.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r45.0<1;0>:f      r63.0<1;0>:f      r48.0<1>:f       {Compacted,F@7}
        add (8|M0)               acc1.0<1>:f   r33.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r43.0<1;0>:f      r58.0<1;0>:f      r44.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r29.0<1;0>:f      r63.0<1;0>:f      r32.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r77.0<1>:uw   r72.0<2;1,0>:uw                  {$7.dst}
        mov (8|M0)               r81.0<1>:uw   r73.0<2;1,0>:uw                  {$8.dst}
        add (8|M0)               r70.0<1>:f    r49.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r69.0<1>:f      
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r57.0<1>:f      
        mov (8|M0)               r82.0<1>:f    r77.0<1;1,0>:hf                  {I@2}
        mov (8|M0)               r86.0<1>:f    r81.0<1;1,0>:hf                  {I@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   r70.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@7}
        mad (8|M0)               r97.0<1>:f    r97.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      acc1.0<1;0>:f     r82.0<1>:f       {Compacted}
// Next chunk (c + 16).
(~f0.0) goto (8|M0)                          L2968                  L2968                
L2936:
(W)     mov (1|M0)               r101.4<1>:d   r101.5<0;1,0>:d                 
(W)     jmpi                                 L1016                                
L2968:
        join (8|M0)                          L2984                                
L2984:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$0.dst}
        mov (8|M0)               r2.0<1>:f     r98.0<1;1,0>:f                   {Compacted,A@1}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r93.0<1;1,0>:w    0:w              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@1}
(W)     shl (1|M0)               r101.6<1>:d   r93.6<0;1,0>:d    2:w              
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r7.1<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r103.0<1>:f   r7.0<0;1,0>:f     r7.1<0;1,0>:f    {Compacted,F@1}
// Lane 0 stores the subgroup's sum of row 0 (after a reduction over the lanes) to SLM.
(~f0.0) goto (8|M0)                          L3160                  L3160                
L3128:
(W)     mov (1|M0)               r2.0<1>:ud    r101.6<0;1,0>:ud                 {I@2}
(W)     send.slm (1|M0)          null     r2      r103:1  0x0            0x02008504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32x1t.a32
L3160:
        join (8|M0)                          L3176                                
L3176:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$9.src}
        mov (8|M0)               r2.0<1>:ud    r97.0<1;1,0>:ud                 
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r7.1<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r104.0<1>:f   r7.0<0;1,0>:f     r7.1<0;1,0>:f    {Compacted,F@1}
// Lane 0 stores the subgroup's sum of row 1 to SLM.
(~f0.0) goto (8|M0)                          L3312                  L3312                
L3288:
(W)     add (1|M0)               r2.0<1>:d     r101.6<0;1,0>:d   64:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r104:1  0x0            0x02008504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32x1t.a32
L3312:
        join (8|M0)                          L3328                                
L3328:
        sync.nop                             null                             {Compacted,$10.src}
// SLM fence and barrier: every subgroup's partials are written before any is read.
(W)     send.slm (1|M0)          r2       r79     null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r79.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$11.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        or (8|M0)                r105.0<1>:d   r93.4<0;1,0>:d    r1.0<1;1,0>:uw  
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r105.0<1;1,0>:ud  r5.1<0;1,0>:ud   {I@1}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x2:uw             
// Work-items 0 and 1, for rows below n: add row id's 16 partials in subgroup order.
(~f1.0) goto (8|M0)                          L4368                  L4368                
L3488:
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     6:w              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r105.0<1;1,0>:ud  r5.2<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r3.0<1>:ud    r2.0<1;1,0>:uw                   {I@2}
        or (8|M0)                r10.0<1>:d    r2.0<1;1,0>:uw    16:w              
// Load four of the row's partial sums from SLM.
        send.slm (8|M0)          r6       r3      null:0  0x0            0x02403500           {A@2,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
// Load four of the row's partial sums from SLM.
        send.slm (8|M0)          r12      r10     null:0  0x0            0x02403500           {A@1,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        or (8|M0)                r16.0<1>:d    r2.0<1;1,0>:uw    32:w              
        or (8|M0)                r21.0<1>:d    r2.0<1;1,0>:uw    48:w              
// Load four of the row's partial sums from SLM.
        send.slm (8|M0)          r17      r16     null:0  0x0            0x02403500           {A@2,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
// Load four of the row's partial sums from SLM.
        send.slm (8|M0)          r22      r21     null:0  0x0            0x02403500           {A@1,$0} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,$13.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$14.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,$0.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r106.0<1>:f   acc0.0<1;1,0>:f   r5.3<0;1,0>:f    {Compacted}
// v = total * scale; rows at or past rank skip the SiLU.
(~f1.0) goto (8|M0)                          L4264                  L4264                
L3800:
        mul (8|M0)               acc0.0<1>:f   r106.0<1;1,0>:f   -1.442695e+00:f               {F@1}
(W)     mov (1|M0)               r5.4<1>:f     0xBF317200:f                              
        rndz (8|M0)              r3.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r9.0<1>:f     0xB5BFBE8E:f                              
        mad (8|M0)               acc0.0<1>:f   -r106.0<1;0>:f    r3.0<1;0>:f       r5.4<0>:f        {Compacted,F@2}
// SiLU: v / (1 + exp(-v)), exp and the division to full precision.
        math.exp (8|M0)          r11.0<1>:f    r3.0<1;1,0>:f                    {$1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r9.0<0>:f        {Compacted,F@2}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r106.0<1;1,0>:f   105.0:f               {I@1}
        mul (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f0.1   null<1>:f     r106.0<1;1,0>:f   -105.0:f              
        math.exp (8|M0)          r12.0<1>:f    r10.0<1;1,0>:f                   {@2,$2}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$1.dst}
(W)     mov (1|M0)               r15.0<1>:f    0x4F800000:f                               {Compacted}
        add (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.0)  mov (8|M0)               r11.0<1>:f    1.0:f                              
(W)     mov (1|M0)               r18.0<1>:uw   0x1:uw                             
(~f0.1) sel (8|M0)               r13.0<1>:f    r11.0<1;1,0>:f    inf:f               {F@1}
        and (8|M0)    (eq)f0.1   r14.0<1>:d    r13.0<1;1,0>:d    2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r14.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r16.0<1>:f    r15.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r14.0<1;1,0>:d    0:w              
(f0.0)  mov (8|M0)               r16.0<1>:f    0x2F800000:f                              
        and (8|M0)    (eq)f0.0   null<1>:d     r13.0<1;1,0>:d    8388607:d               {F@1}
(f1.1)  sel (8|M0)               r19.0<1>:uw   r18.0<0;1,0>:uw   0x0:uw             
        mul (8|M0)               r17.0<1>:f    r13.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
(f0.0)  sel (8|M0)               r20.0<1>:uw   r18.0<0;1,0>:uw   0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r17.0<1>:f    r17.0<1;1,0>:f                   {$3}
        or (8|M0)     (ne)f1.1   null<1>:uw    r19.0<1;1,0>:uw   r20.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    r106.0<1;1,0>:f  {Compacted,$3.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     r106.0<1;1,0>:f   r13.0<1;1,0>:f   {I@1}
(~f0.1) sel (8|M0)               r106.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L4264:
        join (8|M0)                          L4368                                
L4280:
        shl (8|M0)               r2.0<1>:d     r105.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r10.0<1>:ud   r105.0<1;1,0>:ud  30:w              
        addc (8|M0)              r11.0<1>:ud   r2.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r13.1<2>:ud   r12.0<1;0>:ud     r10.0<1;0>:ud     r4.7<0>:ud       {I@1}
        mov (8|M0)               r13.0<2>:d    r11.0<1;1,0>:d                  
// Store y[row].
        send.ugm (8|M0)          null     r13     r106:1  0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
L4368:
        join (8|M0)                          L4384                                
L4384:
(W)     mov (8|M0)               r127.0<1>:f   r79.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4408:
(W)     mov (16|M0)              null<1>:ud    0xC513794C:ud                             
(W)     mov (16|M0)              null<1>:ud    0xE38944C6:ud                             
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
