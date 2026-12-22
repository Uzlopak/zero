// ocloc-grf128: the throwaway compile of shaders/qwen4/dense/dense_q6k_head.cl as ocloc builds it (128 GRF, one block per
// iteration, no two-block pipelining). Not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r67.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.2<1>:d     r67.1<0;1,0>:d    3:w               {A@1}
(W)     add (1|M0)               r75.0<1>:d    r67.8<0;1,0>:ub   r2.2<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r75.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L3928                  L3928                
L176:
(W)     shr (1|M0)               r75.1<1>:ud   r1.6<0;1,0>:ud    8:w              
(W)     mov (8|M0)               r77.0<1>:w    0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:ud  r75.0<0;1,0>:ud   r75.2<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r75.0<0;1,0>:ud   r75.1<0;1,0>:ud  {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r75.1<0;1,0>:d    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r7.0<1>:d     r4.0<0;1,0>:d     0xD4:uw              {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    0xD4:uw              {I@2}
(W)     mach (1|M0)              r6.0<1>:ud    r3.0<0;1,0>:ud    0xD4:ud              {AccWrEn}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r10.0<1>:d    r6.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@2}
(W)     addc (1|M0)              r111.0<1>:ud  r5.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r75.2<1>:ud   r11.0<0;0>:ud     r10.0<0;0>:ud     r1.3<0>:ud       {I@1}
(~f0.1) goto (8|M0)                          L408                  L408                
L384:
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L408                  L3720                
L408:
        join (8|M0)                          L3720                                
L424:
        shl (8|M0)               r3.0<1>:d     r77.0<1;1,0>:uw   1:w              
        shl (8|M0)               r114.0<1>:d   r77.0<1;1,0>:uw   4:w              
        and (8|M0)               r113.0<1>:d   r3.0<1;1,0>:d     24:w               {Compacted,I@2}
(W)     mov (1|M0)               r75.3<1>:f    0xF0F0F0F:f                              
(W)     mov (1|M0)               r75.4<1>:d    0:w                              
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r75.5<1>:d    r111.0<0;1,0>:d                 
        xor (8|M0)               r115.0<1>:d   r113.0<1;1,0>:d   16:w               {Compacted,I@3}
L528:
(W)     addc (1|M0)              r3.0<1>:ud    r75.5<0;1,0>:ud   0xD0:ud              {AccWrEn,I@2}
(W)     mov (1|M0)               r13.0<2>:d    r75.5<0;1,0>:d                  
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r75.5<0;1,0>:ud   0xC0:ud              {AccWrEn}
(W)     mov (1|M0)               r13.1<2>:d    r75.2<0;1,0>:d                  
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r75.5<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (2|M0)               r16.0<1>:f    r13.0<1;1,0>:f                   {Compacted,A@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r9.0<2>:f     r7.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r9.1<2>:ud    r8.0<0;1,0>:ud    r75.2<0;1,0>:ud  {I@1}
(W)     addc (1|M0)              r11.0<1>:ud   r75.5<0;1,0>:ud   0x40:ud              {AccWrEn}
(W)     mov (2|M0)               r10.0<1>:f    r9.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r12      r10     null:0  0x0            0x0210C580           {$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     addc (1|M0)              r15.0<1>:ud   r75.5<0;1,0>:ud   0xA0:ud              {AccWrEn}
(W)     send.ugm (1|M0)          r18      r16     null:0  0x0            0x0220D580           {$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r20.0<2>:f    r15.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r20.1<2>:ud   r17.0<0;1,0>:ud   r75.2<0;1,0>:ud  {I@1}
(W)     mov (1|M0)               r23.0<2>:f    r11.0<0;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r21.0<1>:f    r20.0<1;1,0>:f                   {Compacted,A@1}
(W)     add (1|M0)               r23.1<2>:ud   r14.0<0;1,0>:ud   r75.2<0;1,0>:ud 
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r22      r21     null:0  0x0            0x0210C580           {$3} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     shl (1|M0)               r24.0<1>:d    r75.4<0;1,0>:d    10:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.0<0;1,0>:d                    {A@1}
(W)     mov (2|M0)               r25.0<1>:f    r23.0<1;1,0>:f                   {Compacted,I@3}
        add (8|M0)               r28.0<1>:d    r114.0<1;1,0>:d   r24.0<0;1,0>:d   {Compacted,I@2}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r26      r25     null:0  0x0            0x0220D580           {$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        send.ugm (8|M0)          r30      r28     null:0  a0.0        0x22403500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               r36.0<2>:f    r5.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r36.1<2>:ud   r6.0<0;1,0>:ud    r75.2<0;1,0>:ud 
        add3 (8|M0)              r34.0<1>:d    r114.0<1;0>:d     r24.0<0;0>:d      128:w              
(W)     send.ugm (1|M0)          r42      r36     null:0  0x0            0x0210B580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        send.ugm (8|M0)          r38      r34     null:0  a0.0        0x22403500           {ExBSO,A@1,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               r44.0<2>:f    r3.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r44.1<2>:ud   r4.0<0;1,0>:ud    r75.2<0;1,0>:ud 
        add3 (8|M0)              r43.0<1>:d    r114.0<1;0>:d     r24.0<0;0>:d      256:w              
(W)     send.ugm (1|M0)          r50      r44     null:0  0x0            0x04100B80           {A@1,$8} // wr:2+0, rd:1; load.ugm.d16u32.a64
        send.ugm (8|M0)          r46      r43     null:0  a0.0        0x22403500           {ExBSO,A@1,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add3 (8|M0)              r51.0<1>:d    r114.0<1;0>:d     r24.0<0;0>:d      384:w              
        add3 (8|M0)              r58.0<1>:d    r114.0<1;0>:d     r24.0<0;0>:d      512:w              
        send.ugm (8|M0)          r54      r51     null:0  a0.0        0x22403500           {ExBSO,A@2,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r62      r58     null:0  a0.0        0x22403500           {ExBSO,A@1,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add3 (8|M0)              r66.0<1>:d    r114.0<1;0>:d     r24.0<0;0>:d      640:w              
        add3 (8|M0)              r74.0<1>:d    r114.0<1;0>:d     r24.0<0;0>:d      768:w              
        send.ugm (8|M0)          r70      r66     null:0  a0.0        0x22403500           {ExBSO,A@2,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r78      r74     null:0  a0.0        0x22403500           {ExBSO,A@1,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add3 (8|M0)              r82.0<1>:d    r114.0<1;0>:d     r24.0<0;0>:d      896:w              
(W)     add (1|M0)               r75.4<1>:d    r75.4<0;1,0>:d    1:w              
        send.ugm (8|M0)          r86      r82     null:0  a0.0        0x22403500           {ExBSO,A@2,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     addc (1|M0)              r116.0<1>:ud  r75.5<0;1,0>:ud   0xD4:ud              {AccWrEn}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r75.4<0;1,0>:ud   r75.1<0;1,0>:ud  {I@2}
        shl (8|M0)               r92.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,$1.dst}
        shl (8|M0)               r93.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r92.0<1>:d    r92.0<1;1,0>:d    808464432:d               {I@2}
        and (8|M0)               r93.0<1>:d    r93.0<1;1,0>:d    808464432:d               {I@2}
        sync.nop                             null                             {Compacted,$2.dst}
        bfn.0xF8 (8|M0)          r94.0<1>:ud   r18.0<1;0>:ud     r75.3<0;0>:ud     r92.0<1>:ud      {I@2} // s0&s1|s2
        and (8|M0)               r100.0<1>:d   r12.0<1;1,0>:d    808464432:d              
        shr (8|M0)               r101.0<1>:ud  r12.0<1;1,0>:ud   2:w              
        shr (8|M0)               acc2.0<1>:ud  r18.0<1;1,0>:ud   4:w              
        bfn.0xF8 (8|M0)          r95.0<1>:ud   r19.0<1;0>:ud     r75.3<0;0>:ud     r93.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               r102.0<1>:d   r94.0<1;1,0>:d    1616928864:d               {I@5}
        shr (8|M0)               r103.0<1>:ud  r19.0<1;1,0>:ud   4:w              
        and (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   808464432:d               {I@5}
        bfn.0xF8 (8|M0)          r100.0<1>:ud  acc2.0<1;0>:ud    r75.3<0;0>:ud     r100.0<1>:ud     // s0&s1|s2
        shl (8|M0)               r108.0<1>:d   r22.0<1;1,0>:d    4:w               {Compacted,$3.dst}
        add (8|M0)               acc2.0<1>:d   r95.0<1;1,0>:d    1616928864:d               {I@6}
        xor (8|M0)               r105.0<1>:d   r102.0<1;1,0>:d   -2139062144:d               {I@6}
        shl (8|M0)               r4.0<1>:d     r22.0<1;1,0>:d    2:w               {Compacted}
        bfn.0xF8 (8|M0)          r101.0<1>:ud  r103.0<1;0>:ud    r75.3<0;0>:ud     r101.0<1>:ud     {I@6} // s0&s1|s2
        add (8|M0)               r100.0<1>:d   r100.0<1;1,0>:d   1616928864:d               {I@6}
        and (8|M0)               r108.0<1>:d   r108.0<1;1,0>:d   808464432:d               {I@6}
        xor (8|M0)               r109.0<1>:d   acc2.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r110.0<4>:ub  r105.3<4;1,0>:ub                 {I@6}
        mov (8|M0)               r7.0<4>:ub    r105.2<4;1,0>:ub                
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     808464432:d               {I@7}
        add (8|M0)               acc2.0<1>:d   r101.0<1;1,0>:d   1616928864:d               {I@7}
        xor (8|M0)               r5.0<1>:d     r100.0<1;1,0>:d   -2139062144:d               {I@7}
        sync.nop                             null                             {Compacted,$4.dst}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r26.0<1;0>:ud     r75.3<0;0>:ud     r108.0<1>:ud     {I@7} // s0&s1|s2
        mov (8|M0)               r8.0<4>:ub    r109.3<4;1,0>:ub                 {I@7}
        mov (8|M0)               r6.0<1>:f     r110.0<4;1,0>:b                  {I@7}
        and (8|M0)               r20.0<1>:d    r22.0<1;1,0>:d    808464432:d              
        shr (8|M0)               r21.0<1>:ud   r22.0<1;1,0>:ud   2:w              
        shr (8|M0)               r18.0<1>:ud   r26.0<1;1,0>:ud   4:w              
        mov (8|M0)               r12.0<4>:ub   r105.1<4;1,0>:ub                
        mov (8|M0)               r14.0<4>:ub   r109.2<4;1,0>:ub                
        mov (8|M0)               r11.0<1>:f    r7.0<4;1,0>:b                    {I@7}
        bfn.0xF8 (8|M0)          r16.0<1>:ud   r27.0<1;0>:ud     r75.3<0;0>:ud     r4.0<1>:ud       {I@7} // s0&s1|s2
        xor (8|M0)               r10.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r15.0<4>:ub   r5.3<4;1,0>:ub                   {I@7}
        mov (8|M0)               r13.0<1>:f    r8.0<4;1,0>:b                    {I@7}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc2.0<1>:f   r33.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,A@2}
        add (8|M0)               r22.0<1>:d    r9.0<1;1,0>:d     1616928864:d              
        shr (8|M0)               r51.0<1>:ud   r27.0<1;1,0>:ud   4:w               {$10.src}
        shr (8|M0)               r23.0<1>:ud   r42.0<0;1,0>:ud   r113.0<1;1,0>:d  {$6.dst}
        mov (8|M0)               r35.0<4>:ub   r109.1<4;1,0>:ub                
        mov (8|M0)               r37.0<4>:ub   r5.2<4;1,0>:ub                  
        and (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    808464432:d              
        bfn.0xF8 (8|M0)          r20.0<1>:ud   r18.0<1;0>:ud     r75.3<0;0>:ud     r20.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r25.0<1>:f    r12.0<4;1,0>:b                  
        mov (8|M0)               r34.0<1>:f    r14.0<4;1,0>:b                   {$7.src}
        add (8|M0)               r52.0<1>:d    r16.0<1;1,0>:d    1616928864:d              
        mov (8|M0)               r43.0<4>:ub   r10.3<4;1,0>:ub                  {$9.src}
        mov (8|M0)               r36.0<1>:f    r15.0<4;1,0>:b                   {I@7}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc3.0<1>:f   r41.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r11.0<1>:f      
        xor (8|M0)               r53.0<1>:d    r22.0<1;1,0>:d    -2139062144:d               {I@7}
        mov (8|M0)               r68.0<1>:f    r105.0<4;1,0>:b                 
        shr (8|M0)               r58.0<1>:ud   r42.0<0;1,0>:ud   r115.0<1;1,0>:d  {$11.src}
(W)     mov (1|M0)               r60.0<1>:f    r50.0<0;1,0>:hf                  {$8.dst}
        mov (8|M0)               r83.0<4>:ub   r5.1<4;1,0>:ub                  
        mov (8|M0)               r91.0<4>:ub   r10.2<4;1,0>:ub                 
        mov (8|M0)               r59.0<1>:f    r23.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r76.0<1>:f    r35.0<4;1,0>:b                   {I@7}
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r82.0<1>:f    r37.0<4;1,0>:b                   {I@7}
        bfn.0xF8 (8|M0)          r21.0<1>:ud   r51.0<1;0>:ud     r75.3<0;0>:ud     r21.0<1>:ud      {I@7} // s0&s1|s2
        add (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    1616928864:d               {I@7}
        xor (8|M0)               r92.0<1>:d    r52.0<1;1,0>:d    -2139062144:d               {I@7}
        mov (8|M0)               r90.0<1>:f    r43.0<4;1,0>:b                   {I@7}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               r36.0<1>:f    r49.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r40.0<1;0>:f      r34.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r25.0<1>:f      
        mov (8|M0)               r93.0<4>:ub   r53.3<4;1,0>:ub                  {I@7}
        shr (8|M0)               r94.0<1>:ud   r42.1<0;1,0>:ud   r113.0<1;1,0>:d 
        mov (8|M0)               r3.0<4>:ub    r10.1<4;1,0>:ub                 
        mov (8|M0)               r105.0<1>:f   r109.0<4;1,0>:b                 
        mov (8|M0)               r7.0<4>:ub    r53.2<4;1,0>:ub                 
        mov (8|M0)               r95.0<1>:f    r58.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r108.0<1>:f   r83.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r110.0<1>:f   r91.0<4;1,0>:b                   {I@7}
        mul (8|M0)               r98.0<1>:f    r60.0<0;1,0>:f    r59.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    1616928864:d               {I@7}
        xor (8|M0)               r4.0<1>:d     r20.0<1;1,0>:d    -2139062144:d               {I@7}
        mov (8|M0)               r8.0<4>:ub    r92.3<4;1,0>:ub                  {I@7}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               r90.0<1>:f    r57.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r106.0<1>:f   r36.0<1;0>:f      r48.0<1;0>:f      r82.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r39.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r68.0<1>:f      
        mov (8|M0)               r6.0<1>:f     r93.0<4;1,0>:b                   {I@7}
        shr (8|M0)               r9.0<1>:ud    r42.1<0;1,0>:ud   r115.0<1;1,0>:d 
        mov (8|M0)               r35.0<4>:ub   r53.1<4;1,0>:ub                 
        mov (8|M0)               r41.0<4>:ub   r92.2<4;1,0>:ub                 
        mov (8|M0)               r11.0<1>:f    r94.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r25.0<1>:f    r3.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r34.0<1>:f    r7.0<4;1,0>:b                    {I@7}
        mul (8|M0)               r14.0<1>:f    r60.0<0;1,0>:f    r95.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r20.0<1>:f    r5.0<4;1,0>:b                    {I@5}
        xor (8|M0)               r26.0<1>:d    r21.0<1;1,0>:d    -2139062144:d              
        mov (8|M0)               r43.0<4>:ub   r4.3<4;1,0>:ub                  
        mov (8|M0)               r40.0<1>:f    r8.0<4;1,0>:b                    {I@6}
        mad (8|M0)               r24.0<1>:f    r90.0<1;0>:f      r56.0<1;0>:f      r110.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r18.0<1>:f    r106.0<1;0>:f     r47.0<1;0>:f      r108.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r17.0<1>:f    acc3.0<1;0>:f     r38.0<1;0>:f      r105.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   r112.0<1;0>:f     acc2.0<1;0>:f     r98.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc3.0<1>:f   r65.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@7}
        shr (8|M0)               r69.0<1>:ud   r42.2<0;1,0>:ud   r113.0<1;1,0>:d 
        mov (8|M0)               r83.0<4>:ub   r92.1<4;1,0>:ub                 
        mov (8|M0)               r85.0<4>:ub   r4.2<4;1,0>:ub                  
        mov (8|M0)               r68.0<1>:f    r10.0<4;1,0>:b                  
        mov (8|M0)               r44.0<1>:f    r9.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r76.0<1>:f    r35.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r82.0<1>:f    r41.0<4;1,0>:b                   {I@6}
        mul (8|M0)               r50.0<1>:f    r60.0<0;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r84.0<1>:f    r43.0<4;1,0>:b                   {I@4}
        mul (8|M0)               r40.0<1>:f    r73.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,$12.dst}
        mov (8|M0)               r90.0<4>:ub   r26.3<4;1,0>:ub                 
        mad (8|M0)               r66.0<1>:f    r24.0<1;0>:f      r55.0<1;0>:f      r25.0<1>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r18.0<1;0>:f      r46.0<1;0>:f      r20.0<1>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    acc2.0<1;0>:f     r17.0<1;0>:f      r14.0<1>:f      
        mad (8|M0)               r74.0<1>:f    acc3.0<1;0>:f     r64.0<1;0>:f      r34.0<1>:f       {$13.src}
        mov (8|M0)               r101.0<1>:f   r53.0<4;1,0>:b                  
        mov (8|M0)               r107.0<4>:ub  r4.1<4;1,0>:ub                  
        mov (8|M0)               r109.0<4>:ub  r26.2<4;1,0>:ub                 
        shr (8|M0)               r98.0<1>:ud   r42.2<0;1,0>:ud   r115.0<1;1,0>:d 
        mov (8|M0)               r99.0<1>:f    r69.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r105.0<1>:f   r83.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r106.0<1>:f   r85.0<4;1,0>:b                   {I@5}
        mul (8|M0)               r91.0<1>:f    r60.0<0;1,0>:f    r44.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               r84.0<1>:f    r81.0<1;1,0>:f    r84.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r104.0<1>:f   r40.0<1;0>:f      r72.0<1;0>:f      r82.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r108.0<1>:f   r90.0<4;1,0>:b                   {I@4}
        mad (8|M0)               r97.0<1>:f    r66.0<1;0>:f      r54.0<1;0>:f      r68.0<1>:f       {Compacted}
        mad (8|M0)               r96.0<1>:f    r52.0<1;0>:f      r61.0<1;0>:f      r50.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r100.0<1>:f   r74.0<1;0>:f      r63.0<1;0>:f      r76.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r12.0<1>:f    r92.0<4;1,0>:b                  
        shr (8|M0)               r3.0<1>:ud    r42.3<0;1,0>:ud   r113.0<1;1,0>:d 
        mov (8|M0)               r19.0<4>:ub   r26.1<4;1,0>:ub                 
        mov (8|M0)               r17.0<1>:f    r107.0<4;1,0>:b                  {I@5}
        mov (8|M0)               r18.0<1>:f    r109.0<4;1,0>:b                  {I@4}
        mov (8|M0)               r5.0<1>:f     r98.0<4;1,0>:b                   {I@3}
        mul (8|M0)               r6.0<1>:f     r60.0<0;1,0>:f    r99.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r16.0<1>:f    r84.0<1;0>:f      r80.0<1;0>:f      r106.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r9.0<1>:f     r104.0<1;0>:f     r71.0<1;0>:f      r105.0<1>:f      {Compacted,F@7}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               r108.0<1>:f   r89.0<1;1,0>:f    r108.0<1;1,0>:f  {Compacted,F@7}
        mad (8|M0)               r110.0<1>:f   r96.0<1;0>:f      r97.0<1;0>:f      r91.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r8.0<1>:f     r100.0<1;0>:f     r62.0<1;0>:f      r101.0<1>:f      {Compacted,F@7}
        mov (8|M0)               r28.0<1>:f    r4.0<4;1,0>:b                   
        shr (8|M0)               r20.0<1>:ud   r42.3<0;1,0>:ud   r115.0<1;1,0>:d 
        mov (8|M0)               r21.0<1>:f    r3.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r32.0<1>:f    r19.0<4;1,0>:b                   {I@2}
        mul (8|M0)               r22.0<1>:f    r60.0<0;1,0>:f    r5.0<1;1,0>:f    {Compacted,F@7}
        mad (8|M0)               r27.0<1>:f    r16.0<1;0>:f      r79.0<1;0>:f      r17.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r25.0<1>:f    r9.0<1;0>:f       r70.0<1;0>:f      r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r108.0<1;0>:f     r88.0<1;0>:f      r18.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r110.0<1;0>:f     r8.0<1;0>:f       r6.0<1>:f        {Compacted,F@7}
        mov (8|M0)               r40.0<1>:f    r26.0<4;1,0>:b                  
        mov (8|M0)               r33.0<1>:f    r20.0<4;1,0>:b                   {I@1}
        mul (8|M0)               r34.0<1>:f    r60.0<0;1,0>:f    r21.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r37.0<1>:f    r27.0<1;0>:f      r78.0<1;0>:f      r28.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r87.0<1;0>:f      r32.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r25.0<1;0>:f      r22.0<1>:f       {F@7}
(W)     mov (1|M0)               r46.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mul (8|M0)               r42.0<1>:f    r60.0<0;1,0>:f    r33.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r86.0<1;0>:f      r40.0<1>:f       {I@1}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r37.0<1;0>:f      r34.0<1>:f       {F@5}
(W)     add (1|M0)               r75.2<1>:ud   r46.0<0;1,0>:ud   r75.2<0;1,0>:ud 
        mad (8|M0)               r112.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r42.0<1>:f       {F@3}
(~f1.1) goto (8|M0)                          L3720                  L3720                
L3688:
(W)     mov (1|M0)               r75.5<1>:d    r116.0<0;1,0>:d                 
(W)     jmpi                                 L528                                
L3720:
        join (8|M0)                          L3928                                
L3736:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r112.0<1;1,0>:ud                 {F@1}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r77.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r6.1<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r75.6<1>:f    r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L3928                  L3928                
L3872:
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r75.0<0;1,0>:d    2:w              
(W)     mov (1|M0)               r4.0<1>:f     r75.6<0;1,0>:f                   {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L3928:
        join (8|M0)                          L3944                                
L3944:
(W)     mov (8|M0)               r127.0<1>:f   r67.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3968:
(W)     mov (16|M0)              null<1>:ud    0xECE46BDD:ud                             
(W)     mov (16|M0)              null<1>:ud    0xEF8433D0:ud                             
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
