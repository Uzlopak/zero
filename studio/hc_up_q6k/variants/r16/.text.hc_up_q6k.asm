// hc_up_q6k, R = 16: sixteen rows per subgroup (64 values of each stream a group), half the groups of the shipped R = 8.
// Compiled from the shipped .cl with `#define R 16`, no hand edits.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r77.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        mov (8|M0)               r2.0<1>:w     0x76543210:v                               {A@1}
(W)     shr (1|M0)               r35.0<1>:ud   r77.8<0;1,0>:ub   2:w               {I@3}
        sync.nop                             null                             {Compacted,$1.dst}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:w     4:w               {I@2}
(W)     shl (1|M0)               r78.1<1>:d    r77.8<0;1,0>:ub   4:w              
        addc (8|M0)              r6.0<1>:ud    r4.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     shl (1|M0)               r78.0<1>:d    r77.1<0;1,0>:d    6:w               {Compacted}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r4.0<0;1,0>:ud    0x80:ud              {AccWrEn}
(W)     and (1|M0)               r108.0<1>:d   r78.1<0;1,0>:d    48:w               {Compacted,I@5}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
        shl (8|M0)               r51.0<1>:d    r2.0<1;1,0>:w     1:w              
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r12.0<1>:ud   r4.0<0;1,0>:ud    0x100:ud              {AccWrEn}
(W)     add (1|M0)               r44.0<1>:ud   r9.0<0;1,0>:ud    r4.1<0;1,0>:ud   {Compacted,I@5}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r45.0<1>:ud   r13.0<0;1,0>:ud   r4.1<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r16.0<1>:ud   r4.0<0;1,0>:ud    0x180:ud              {AccWrEn}
        add (8|M0)               r52.1<2>:ud   r7.0<1;1,0>:ud    r4.1<0;1,0>:ud  
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r16.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r46.0<1>:ud   r17.0<0;1,0>:ud   r4.1<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r20.0<1>:ud   r4.0<0;1,0>:ud    0x200:ud              {AccWrEn}
        and (8|M0)               r79.0<1>:d    r51.0<1;1,0>:d    24:w               {Compacted}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r20.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r47.0<1>:ud   r21.0<0;1,0>:ud   r4.1<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r24.0<1>:ud   r4.0<0;1,0>:ud    0x280:ud              {AccWrEn}
        add (8|M0)               r54.1<2>:ud   r11.0<1;1,0>:ud   r44.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r25.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r24.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r48.0<1>:ud   r25.0<0;1,0>:ud   r4.1<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r28.0<1>:ud   r4.0<0;1,0>:ud    0x300:ud              {AccWrEn}
        add (8|M0)               r56.1<2>:ud   r15.0<1;1,0>:ud   r45.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r29.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r28.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r49.0<1>:ud   r29.0<0;1,0>:ud   r4.1<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r32.0<1>:ud   r4.0<0;1,0>:ud    0x380:ud              {AccWrEn}
        mov (8|M0)               r52.0<2>:d    r6.0<1;1,0>:d                   
(W)     mov (1|M0)               r33.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r34.0<1>:ud   r32.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r50.0<1>:ud   r33.0<0;1,0>:ud   r4.1<0;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r35.0<0;1,0>:d    r5.8<0;1,0>:uw   {Compacted,$2.dst}
(W)     mach (1|M0)              r38.0<1>:d    r35.0<0;1,0>:d    r5.4<0;1,0>:d    {Compacted}
        add (8|M0)               r58.1<2>:ud   r19.0<1;1,0>:ud   r46.0<0;1,0>:ud  {Compacted}
(W)     add3 (1|M0)              r39.0<1>:d    r38.0<0;0>:d      r78.0<0;0>:d      r108.0<0>:d      {I@2}
        add (8|M0)               r60.1<2>:ud   r23.0<1;1,0>:ud   r47.0<0;1,0>:ud  {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r39.0<0;1,0>:ud   0xD4:uw              {I@2}
(W)     mach (1|M0)              r43.0<1>:ud   r39.0<0;1,0>:ud   0xD4:ud              {AccWrEn}
        mov (8|M0)               r54.0<2>:d    r10.0<1;1,0>:d                  
(W)     mov (1|M0)               r42.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        add (8|M0)               r62.1<2>:ud   r27.0<1;1,0>:ud   r48.0<0;1,0>:ud  {Compacted}
(W)     addc (1|M0)              r109.0<1>:ud  r42.0<0;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,I@2}
        mov (8|M0)               r56.0<2>:d    r14.0<1;1,0>:d                  
        add (8|M0)               r64.1<2>:ud   r31.0<1;1,0>:ud   r49.0<0;1,0>:ud  {Compacted}
        add (8|M0)               r66.1<2>:ud   r36.0<1;1,0>:ud   r50.0<0;1,0>:ud  {Compacted}
        mov (8|M0)               r58.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M0)               r60.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M0)               r62.0<2>:d    r26.0<1;1,0>:d                  
(W)     mov (1|M0)               r68.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r64.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M0)               r66.0<2>:d    r34.0<1;1,0>:d                  
        send.ugm (8|M0)          r84      r52     null:0  0x0            0x04403580           {$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r80      r54     null:0  0x0            0x04403580           {$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r88      r56     null:0  0x0            0x04403580           {A@7,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r104     r58     null:0  0x0            0x04403580           {A@6,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r92      r60     null:0  0x0            0x04403580           {A@5,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r100     r62     null:0  0x0            0x04403580           {A@4,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r96      r64     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r116     r66     null:0  0x0            0x04403580           {A@1,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
(W)     mov (1|M0)               r78.4<1>:d    48:w                              
(W)     mov (1|M0)               r78.5<1>:d    1:w                              
(W)     mov (1|M0)               r78.6<1>:f    0xF0F0F0F:f                              
(W)     mov (1|M0)               r78.7<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r108.1<1>:d   0:w                              
        cmp (8|M0)    (eq)f0.1   null<1>:w     r2.0<1;1,0>:w     0:w              
(W)     shl (1|M0)               r78.3<1>:d    r35.0<0;1,0>:d    8:w               {Compacted}
        xor (8|M0)               r110.0<1>:d   r79.0<1;1,0>:d    16:w               {Compacted}
(W)     add3 (1|M0)              r78.2<1>:ud   r68.0<0;0>:ud     r43.0<0;0>:ud     r4.3<0>:ud      
L1312:
(W)     addc (1|M0)              r2.0<1>:ud    r109.0<0;1,0>:ud  0xD0:ud              {AccWrEn}
(W)     mov (1|M0)               r12.0<2>:d    r109.0<0;1,0>:d                 
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r109.0<0;1,0>:ud  0x80:ud              {AccWrEn,$11.src}
(W)     mov (1|M0)               r12.1<2>:d    r78.2<0;1,0>:d                   {I@5}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:d     r6.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r8.1<2>:ud    r7.0<0;1,0>:ud    r78.2<0;1,0>:ud  {I@2}
(W)     mov (2|M0)               r13.0<1>:ud   r12.0<1;1,0>:ud                 
(W)     mov (2|M0)               r9.0<1>:ud    r8.0<1;1,0>:ud                   {I@2}
(W)     send.ugm (1|M0)          r16      r13     null:0  0x0            0x0240E580           {A@2,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r10      r9      null:0  0x0            0x0220D580           {A@1,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     addc (1|M0)              r20.0<1>:ud   r109.0<0;1,0>:ud  0xC0:ud              {AccWrEn}
(W)     mov (1|M0)               r24.0<2>:d    r2.0<0;1,0>:d                   
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r22.0<2>:d    r20.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r22.1<2>:ud   r21.0<0;1,0>:ud   r78.2<0;1,0>:ud  {I@2}
(W)     add (1|M0)               r24.1<2>:ud   r3.0<0;1,0>:ud    r78.2<0;1,0>:ud 
(W)     send.ugm (1|M0)          r23      r22     null:0  0x0            0x0210B580           {A@2,$14} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     send.ugm (1|M0)          r26      r24     null:0  0x0            0x04100B80           {A@1,$15} // wr:2+0, rd:1; load.ugm.d16u32.a64
        shr (8|M0)               acc0.0<1>:ud  r16.0<1;1,0>:ud   4:w               {$12.dst}
        shl (8|M0)               r27.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,$13.dst}
        shl (8|M0)               r30.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    808464432:d               {I@2}
        and (8|M0)               r32.0<1>:d    r10.0<1;1,0>:d    808464432:d              
        bfn.0xF8 (8|M0)          r28.0<1>:ud   r16.0<1;0>:ud     r78.6<0;0>:ud     r27.0<1>:ud      {A@2} // s0&s1|s2
        shr (8|M0)               r33.0<1>:ud   r10.0<1;1,0>:ud   2:w              
        and (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    808464432:d              
        bfn.0xF8 (8|M0)          r32.0<1>:ud   acc0.0<1;0>:ud    r78.6<0;0>:ud     r32.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               acc0.0<1>:d   r28.0<1;1,0>:d    1616928864:d               {I@4}
        shr (8|M0)               r38.0<1>:ud   r17.0<1;1,0>:ud   4:w              
        shl (8|M0)               r40.0<1>:d    r11.0<1;1,0>:d    4:w               {Compacted}
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    808464432:d               {I@6}
        bfn.0xF8 (8|M0)          r35.0<1>:ud   r17.0<1;0>:ud     r78.6<0;0>:ud     r30.0<1>:ud      {I@6} // s0&s1|s2
        add (8|M0)               acc2.0<1>:d   r32.0<1;1,0>:d    1616928864:d               {I@6}
        xor (8|M0)               r39.0<1>:d    acc0.0<1;1,0>:d   -2139062144:d              
        and (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    808464432:d               {I@5}
        bfn.0xF8 (8|M0)          r33.0<1>:ud   r38.0<1;0>:ud     r78.6<0;0>:ud     r33.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               acc0.0<1>:d   r35.0<1;1,0>:d    1616928864:d               {I@5}
        xor (8|M0)               r42.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r43.0<4>:ub   r39.3<4;1,0>:ub                  {I@5}
        shr (8|M0)               r54.0<1>:ud   r18.0<1;1,0>:ud   4:w               {$4.src}
        shl (8|M0)               r52.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,$3.src}
        and (8|M0)               r56.0<1>:d    r11.0<1;1,0>:d    808464432:d               {$5.src}
        mov (8|M0)               r47.0<4>:ub   r39.2<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r49.0<1>:ud   r18.0<1;0>:ud     r78.6<0;0>:ud     r40.0<1>:ud      {I@7} // s0&s1|s2
        add (8|M0)               acc2.0<1>:d   r33.0<1;1,0>:d    1616928864:d               {I@7}
        xor (8|M0)               r44.0<1>:d    acc0.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r48.0<4>:ub   r42.3<4;1,0>:ub                  {I@7}
        mov (8|M0)               r46.0<1>:f    r43.0<4;1,0>:b                   {I@7}
        shr (8|M0)               r65.0<1>:ud   r11.0<1;1,0>:ud   2:w               {$9.src}
        mov (8|M0)               r61.0<4>:ub   r39.1<4;1,0>:ub                  {$7.src}
        mov (8|M0)               r63.0<4>:ub   r42.2<4;1,0>:ub                  {$8.src}
        and (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    808464432:d               {I@7}
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r54.0<1;0>:ud     r78.6<0;0>:ud     r56.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r60.0<1>:f    r47.0<4;1,0>:b                   {I@7}
        add (8|M0)               acc0.0<1>:d   r49.0<1;1,0>:d    1616928864:d               {I@7}
        xor (8|M0)               r57.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r64.0<4>:ub   r44.3<4;1,0>:ub                  {I@7}
        mov (8|M0)               r62.0<1>:f    r48.0<4;1,0>:b                   {I@7}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               acc2.0<1>:f   r87.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,A@2}
        shr (8|M0)               r7.0<1>:ud    r19.0<1;1,0>:ud   4:w              
        sync.nop                             null                             {Compacted,$14.dst}
        shr (8|M0)               r67.0<1>:ud   r23.0<0;1,0>:ud   r79.0<1;1,0>:d   {$10.src}
        mov (8|M0)               r74.0<4>:ub   r42.1<4;1,0>:ub                 
        mov (8|M0)               r2.0<4>:ub    r44.2<4;1,0>:ub                 
        and (8|M0)               r65.0<1>:d    r65.0<1;1,0>:d    808464432:d              
        mov (8|M0)               r72.0<1>:f    r61.0<4;1,0>:b                  
        mov (8|M0)               r73.0<1>:f    r63.0<4;1,0>:b                  
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r19.0<1;0>:ud     r78.6<0;0>:ud     r52.0<1>:ud      // s0&s1|s2
        add (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    1616928864:d              
        xor (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r3.0<4>:ub    r57.3<4;1,0>:ub                 
        mov (8|M0)               r75.0<1>:f    r64.0<4;1,0>:b                   {I@7}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc0.0<1>:f   r91.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,A@2}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r86.0<1;0>:f      r60.0<1>:f      
        shr (8|M0)               r9.0<1>:ud    r23.1<0;1,0>:ud   r79.0<1;1,0>:d  
        mov (8|M0)               r16.0<1>:f    r39.0<4;1,0>:b                  
        mov (8|M0)               r22.0<4>:ub   r44.1<4;1,0>:ub                 
(W)     mov (1|M0)               r11.0<1>:f    r26.0<0;1,0>:hf                  {$15.dst}
        mov (8|M0)               r27.0<4>:ub   r57.2<4;1,0>:ub                 
        mov (8|M0)               r10.0<1>:f    r67.0<4;1,0>:b                  
        mov (8|M0)               r20.0<1>:f    r74.0<4;1,0>:b                  
        mov (8|M0)               r21.0<1>:f    r2.0<4;1,0>:b                   
        bfn.0xF8 (8|M0)          r65.0<1>:ud   r7.0<1;0>:ud      r78.6<0;0>:ud     r65.0<1>:ud      // s0&s1|s2
        add (8|M0)               r28.0<1>:d    r6.0<1;1,0>:d     1616928864:d              
        xor (8|M0)               r29.0<1>:d    r56.0<1;1,0>:d    -2139062144:d              
        mov (8|M0)               r30.0<4>:ub   r8.3<4;1,0>:ub                  
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               r75.0<1>:f    r83.0<1;1,0>:f    r75.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r73.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r85.0<1;0>:f      r72.0<1>:f      
        mov (8|M0)               r26.0<1>:f    r3.0<4;1,0>:b                    {I@7}
        shr (8|M0)               r31.0<1>:ud   r23.0<0;1,0>:ud   r110.0<1;1,0>:d 
        mov (8|M0)               r40.0<1>:f    r42.0<4;1,0>:b                  
        mov (8|M0)               r49.0<4>:ub   r57.1<4;1,0>:ub                 
        mov (8|M0)               r52.0<4>:ub   r8.2<4;1,0>:ub                  
        mov (8|M0)               r32.0<1>:f    r9.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r45.0<1>:f    r22.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r48.0<1>:f    r27.0<4;1,0>:b                   {I@7}
        mul (8|M0)               r34.0<1>:f    r11.0<0;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               acc2.0<1>:d   r65.0<1;1,0>:d    1616928864:d               {I@7}
        xor (8|M0)               r50.0<1>:d    r28.0<1;1,0>:d    -2139062144:d               {I@7}
        mov (8|M0)               r53.0<4>:ub   r29.3<4;1,0>:ub                  {I@7}
        mov (8|M0)               r51.0<1>:f    r30.0<4;1,0>:b                   {I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r89.0<1;0>:f      r20.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r84.0<1;0>:f      r16.0<1>:f      
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               r26.0<1>:f    r107.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r42.0<1>:f    r75.0<1;0>:f      r82.0<1;0>:f      r21.0<1>:f       {Compacted}
        shr (8|M0)               r54.0<1>:ud   r23.1<0;1,0>:ud   r110.0<1;1,0>:d 
        mov (8|M0)               r64.0<1>:f    r44.0<4;1,0>:b                  
        mov (8|M0)               r73.0<4>:ub   r8.1<4;1,0>:ub                  
        mov (8|M0)               r55.0<1>:f    r31.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r68.0<1>:f    r49.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r72.0<1>:f    r52.0<4;1,0>:b                   {I@6}
        mul (8|M0)               r58.0<1>:f    r11.0<0;1,0>:f    r32.0<1;1,0>:f   {Compacted}
        xor (8|M0)               r69.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r2.0<4>:ub    r50.3<4;1,0>:ub                  {I@5}
        mov (8|M0)               r74.0<1>:f    r53.0<4;1,0>:b                   {I@5}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc2.0<1>:f   r95.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,A@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r40.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   r78.7<0;0>:f      acc1.0<1;0>:f     r34.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r26.0<1;0>:f      r106.0<1;0>:f     r48.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r75.0<4>:ub   r29.2<4;1,0>:ub                  {F@7}
        mad (8|M0)               r62.0<1>:f    r42.0<1;0>:f      r81.0<1;0>:f      r45.0<1>:f       {Compacted}
        shr (8|M0)               r17.0<1>:ud   r23.2<0;1,0>:ud   r79.0<1;1,0>:d  
        mov (8|M0)               r22.0<4>:ub   r29.1<4;1,0>:ub                 
        mov (8|M0)               r27.0<4>:ub   r50.2<4;1,0>:ub                 
        mov (8|M0)               r16.0<1>:f    r57.0<4;1,0>:b                  
        mov (8|M0)               r3.0<1>:f     r54.0<4;1,0>:b                  
        mov (8|M0)               r20.0<1>:f    r73.0<4;1,0>:b                  
        mul (8|M0)               r6.0<1>:f     r11.0<0;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r28.0<4>:ub   r69.3<4;1,0>:ub                 
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               r74.0<1>:f    r99.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r94.0<1;0>:f      r72.0<1>:f      
        mad (8|M0)               r9.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r58.0<1>:f      
        mov (8|M0)               r26.0<1>:f    r2.0<4;1,0>:b                    {I@6}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r105.0<1;0>:f     r68.0<1>:f      
        mov (8|M0)               r21.0<1>:f    r75.0<4;1,0>:b                   {I@5}
        mad (8|M0)               r12.0<1>:f    r62.0<1;0>:f      r80.0<1;0>:f      r64.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r46.0<4>:ub   r50.1<4;1,0>:ub                 
        mov (8|M0)               r40.0<1>:f    r8.0<4;1,0>:b                   
        shr (8|M0)               r34.0<1>:ud   r23.3<0;1,0>:ud   r79.0<1;1,0>:d  
        mov (8|M0)               r48.0<4>:ub   r69.2<4;1,0>:ub                 
        mov (8|M0)               r35.0<1>:f    r17.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r44.0<1>:f    r22.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r45.0<1>:f    r27.0<4;1,0>:b                   {I@5}
        mul (8|M0)               r30.0<1>:f    r11.0<0;1,0>:f    r3.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r47.0<1>:f    r28.0<4;1,0>:b                   {I@4}
        mad (8|M0)               r38.0<1>:f    acc2.0<1;0>:f     r93.0<1;0>:f      r20.0<1>:f      
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               r26.0<1>:f    r103.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r33.0<1>:f    acc1.0<1;0>:f     r104.0<1;0>:f     r16.0<1>:f      
        mad (8|M0)               r42.0<1>:f    r74.0<1;0>:f      r98.0<1;0>:f      r21.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r32.0<1>:f    r9.0<1;0>:f       r12.0<1;0>:f      r6.0<1>:f        {Compacted,F@7}
        shr (8|M0)               r51.0<1>:ud   r23.2<0;1,0>:ud   r110.0<1;1,0>:d 
        mov (8|M0)               r60.0<1>:f    r29.0<4;1,0>:b                  
        mov (8|M0)               r66.0<4>:ub   r69.1<4;1,0>:ub                 
        mov (8|M0)               r64.0<1>:f    r46.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r52.0<1>:f    r34.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r65.0<1>:f    r48.0<4;1,0>:b                   {I@3}
        mul (8|M0)               r54.0<1>:f    r11.0<0;1,0>:f    r35.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               acc2.0<1>:f   r119.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r56.0<1>:f    r38.0<1;0>:f      r92.0<1;0>:f      r40.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r26.0<1;0>:f      r102.0<1;0>:f     r45.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r42.0<1;0>:f      r97.0<1;0>:f      r44.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r32.0<1;0>:f      r33.0<1;0>:f      r30.0<1>:f       {Compacted,F@7}
        shr (8|M0)               r67.0<1>:ud   r23.3<0;1,0>:ud   r110.0<1;1,0>:d 
        mov (8|M0)               r76.0<1>:f    r50.0<4;1,0>:b                  
        mov (8|M0)               r68.0<1>:f    r51.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r8.0<1>:f     r66.0<4;1,0>:b                   {I@2}
        mul (8|M0)               r70.0<1>:f    r11.0<0;1,0>:f    r52.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r118.0<1;0>:f     r65.0<1>:f       {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r101.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r96.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r56.0<1;0>:f      r54.0<1>:f       {F@7}
        mov (8|M0)               r16.0<1>:f    r69.0<4;1,0>:b                  
        mov (8|M0)               r9.0<1>:f     r67.0<4;1,0>:b                   {I@1}
        mul (8|M0)               r10.0<1>:f    r11.0<0;1,0>:f    r68.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r117.0<1;0>:f     r8.0<1>:f        {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r100.0<1;0>:f     r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r70.0<1>:f       {F@7}
        mul (8|M0)               r18.0<1>:f    r11.0<0;1,0>:f    r9.0<1;1,0>:f    {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r116.0<1;0>:f     r16.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc3.0<1;0>:f     r10.0<1>:f       {F@6}
(W)     mov (8|M0)               r22.0<1>:f    0.0:f                               {Compacted}
        mad (8|M0)               r22.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r18.0<1>:f       {F@4}
(W)     mov (4|M0)               r23.0<1>:ud   r22.4<1;1,0>:ud                  {F@1}
(W)     add (4|M0)               r24.0<1>:f    r22.0<1;1,0>:f    r23.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r25.0<1>:f    r24.0<0;1,0>:f    r24.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r25.1<1>:f    r24.1<0;1,0>:f    r24.3<0;1,0>:f  
(W)     add (1|M0)               r111.0<1>:f   r25.0<0;1,0>:f    r25.1<0;1,0>:f   {Compacted,F@1}
(~f0.1) goto (8|M0)                          L4176                  L4176                
L4128:
(W)     bfn.0xF8 (1|M0)          r2.0<1>:ud    r78.1<0;0>:ud     r78.4<0;0>:ud     r108.1<0>:ud     // s0&s1|s2
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r78.3<0;1,0>:d    r3.0<0;1,0>:d    {Compacted,I@1}
(W)     send.slm (1|M0)          null     r6      r111:1  0x0            0x02008504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4176:
        join (8|M0)                          L7128                                
L4192:
(W)     addc (1|M0)              r2.0<1>:ud    r109.0<0;1,0>:ud  0xD4:ud              {AccWrEn}
(W)     or (1|M0)                r108.2<1>:d   r108.1<0;1,0>:d   1:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r6.0<1>:ud    r109.0<0;1,0>:ud  0x1A4:ud              {AccWrEn,$0.src}
(W)     mov (1|M0)               r14.0<2>:f    r2.0<0;1,0>:f                    {Compacted,I@4}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r109.0<0;1,0>:ud  0x154:ud              {AccWrEn}
(W)     add (1|M0)               r14.1<2>:ud   r3.0<0;1,0>:ud    r78.2<0;1,0>:ud  {I@4}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r10.1<2>:ud   r9.0<0;1,0>:ud    r78.2<0;1,0>:ud  {I@1}
(W)     mov (2|M0)               r15.0<1>:ud   r14.0<1;1,0>:ud                  {F@2}
(W)     mov (2|M0)               r11.0<1>:ud   r10.0<1;1,0>:ud                  {A@1}
(W)     send.ugm (1|M0)          r16      r15     null:0  0x0            0x0240E580           {A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r12      r11     null:0  0x0            0x0220D580           {A@1,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     addc (1|M0)              r20.0<1>:ud   r109.0<0;1,0>:ud  0x194:ud              {AccWrEn}
(W)     mov (1|M0)               r24.0<2>:d    r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r22.0<2>:d    r20.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r22.1<2>:ud   r21.0<0;1,0>:ud   r78.2<0;1,0>:ud  {I@2}
(W)     add (1|M0)               r24.1<2>:ud   r7.0<0;1,0>:ud    r78.2<0;1,0>:ud 
(W)     send.ugm (1|M0)          r23      r22     null:0  0x0            0x0210B580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     send.ugm (1|M0)          r26      r24     null:0  0x0            0x04100B80           {A@1,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
        shr (8|M0)               acc0.0<1>:ud  r16.0<1;1,0>:ud   4:w               {$1.dst}
        shl (8|M0)               r27.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,$2.dst}
        shl (8|M0)               r30.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    808464432:d               {I@2}
        and (8|M0)               r32.0<1>:d    r12.0<1;1,0>:d    808464432:d              
        bfn.0xF8 (8|M0)          r28.0<1>:ud   r16.0<1;0>:ud     r78.6<0;0>:ud     r27.0<1>:ud      {I@2} // s0&s1|s2
        shr (8|M0)               r33.0<1>:ud   r12.0<1;1,0>:ud   2:w              
        and (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    808464432:d              
        bfn.0xF8 (8|M0)          r32.0<1>:ud   acc0.0<1;0>:ud    r78.6<0;0>:ud     r32.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               acc0.0<1>:d   r28.0<1;1,0>:d    1616928864:d               {I@4}
        shr (8|M0)               r38.0<1>:ud   r17.0<1;1,0>:ud   4:w              
        shl (8|M0)               r40.0<1>:d    r13.0<1;1,0>:d    4:w               {Compacted}
        and (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    808464432:d               {I@6}
        bfn.0xF8 (8|M0)          r35.0<1>:ud   r17.0<1;0>:ud     r78.6<0;0>:ud     r30.0<1>:ud      {I@6} // s0&s1|s2
        add (8|M0)               acc2.0<1>:d   r32.0<1;1,0>:d    1616928864:d               {I@6}
        xor (8|M0)               r39.0<1>:d    acc0.0<1;1,0>:d   -2139062144:d              
        and (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    808464432:d               {I@5}
        bfn.0xF8 (8|M0)          r33.0<1>:ud   r38.0<1;0>:ud     r78.6<0;0>:ud     r33.0<1>:ud      {I@5} // s0&s1|s2
        add (8|M0)               acc0.0<1>:d   r35.0<1;1,0>:d    1616928864:d               {I@5}
        xor (8|M0)               r42.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r43.0<4>:ub   r39.3<4;1,0>:ub                  {I@5}
        shr (8|M0)               r54.0<1>:ud   r18.0<1;1,0>:ud   4:w              
        shl (8|M0)               r52.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted}
        and (8|M0)               r56.0<1>:d    r13.0<1;1,0>:d    808464432:d              
        mov (8|M0)               r47.0<4>:ub   r39.2<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r49.0<1>:ud   r18.0<1;0>:ud     r78.6<0;0>:ud     r40.0<1>:ud      {I@7} // s0&s1|s2
        add (8|M0)               acc2.0<1>:d   r33.0<1;1,0>:d    1616928864:d               {I@7}
        xor (8|M0)               r44.0<1>:d    acc0.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r48.0<4>:ub   r42.3<4;1,0>:ub                  {I@7}
        mov (8|M0)               r46.0<1>:f    r43.0<4;1,0>:b                   {I@7}
        shr (8|M0)               r65.0<1>:ud   r13.0<1;1,0>:ud   2:w              
        mov (8|M0)               r61.0<4>:ub   r39.1<4;1,0>:ub                 
        mov (8|M0)               r63.0<4>:ub   r42.2<4;1,0>:ub                 
        and (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    808464432:d               {I@7}
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r54.0<1;0>:ud     r78.6<0;0>:ud     r56.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r60.0<1>:f    r47.0<4;1,0>:b                   {I@7}
        add (8|M0)               acc0.0<1>:d   r49.0<1;1,0>:d    1616928864:d               {I@7}
        xor (8|M0)               r57.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r64.0<4>:ub   r44.3<4;1,0>:ub                  {I@7}
        mov (8|M0)               r62.0<1>:f    r48.0<4;1,0>:b                   {I@7}
        mul (8|M0)               acc2.0<1>:f   r87.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,A@2}
        shr (8|M0)               r7.0<1>:ud    r19.0<1;1,0>:ud   4:w              
        shr (8|M0)               r67.0<1>:ud   r23.0<0;1,0>:ud   r79.0<1;1,0>:d   {$3.dst}
        mov (8|M0)               r74.0<4>:ub   r42.1<4;1,0>:ub                 
        mov (8|M0)               r2.0<4>:ub    r44.2<4;1,0>:ub                 
        and (8|M0)               r65.0<1>:d    r65.0<1;1,0>:d    808464432:d              
        mov (8|M0)               r72.0<1>:f    r61.0<4;1,0>:b                  
        mov (8|M0)               r73.0<1>:f    r63.0<4;1,0>:b                  
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r19.0<1;0>:ud     r78.6<0;0>:ud     r52.0<1>:ud      // s0&s1|s2
        add (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    1616928864:d              
        xor (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r3.0<4>:ub    r57.3<4;1,0>:ub                 
        mov (8|M0)               r75.0<1>:f    r64.0<4;1,0>:b                   {I@7}
        mul (8|M0)               acc0.0<1>:f   r91.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,A@2}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r86.0<1;0>:f      r60.0<1>:f      
        shr (8|M0)               r9.0<1>:ud    r23.1<0;1,0>:ud   r79.0<1;1,0>:d  
(W)     mov (1|M0)               r11.0<1>:f    r26.0<0;1,0>:hf                  {$4.dst}
        mov (8|M0)               r16.0<1>:f    r39.0<4;1,0>:b                  
        mov (8|M0)               r22.0<4>:ub   r44.1<4;1,0>:ub                 
        mov (8|M0)               r27.0<4>:ub   r57.2<4;1,0>:ub                 
        mov (8|M0)               r10.0<1>:f    r67.0<4;1,0>:b                  
        mov (8|M0)               r20.0<1>:f    r74.0<4;1,0>:b                  
        mov (8|M0)               r21.0<1>:f    r2.0<4;1,0>:b                   
        bfn.0xF8 (8|M0)          r65.0<1>:ud   r7.0<1;0>:ud      r78.6<0;0>:ud     r65.0<1>:ud      // s0&s1|s2
        add (8|M0)               r28.0<1>:d    r6.0<1;1,0>:d     1616928864:d              
        xor (8|M0)               r29.0<1>:d    r56.0<1;1,0>:d    -2139062144:d              
        mov (8|M0)               r30.0<4>:ub   r8.3<4;1,0>:ub                  
        mul (8|M0)               r75.0<1>:f    r83.0<1;1,0>:f    r75.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r73.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r85.0<1;0>:f      r72.0<1>:f      
        mov (8|M0)               r26.0<1>:f    r3.0<4;1,0>:b                    {I@7}
        shr (8|M0)               r31.0<1>:ud   r23.0<0;1,0>:ud   r110.0<1;1,0>:d 
        mov (8|M0)               r40.0<1>:f    r42.0<4;1,0>:b                  
        mov (8|M0)               r49.0<4>:ub   r57.1<4;1,0>:ub                 
        mov (8|M0)               r52.0<4>:ub   r8.2<4;1,0>:ub                  
        mov (8|M0)               r32.0<1>:f    r9.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r45.0<1>:f    r22.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r48.0<1>:f    r27.0<4;1,0>:b                   {I@7}
        mul (8|M0)               r34.0<1>:f    r11.0<0;1,0>:f    r10.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               acc2.0<1>:d   r65.0<1;1,0>:d    1616928864:d               {I@7}
        xor (8|M0)               r50.0<1>:d    r28.0<1;1,0>:d    -2139062144:d               {I@7}
        mov (8|M0)               r53.0<4>:ub   r29.3<4;1,0>:ub                  {I@7}
        mov (8|M0)               r51.0<1>:f    r30.0<4;1,0>:b                   {I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r89.0<1;0>:f      r20.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r84.0<1;0>:f      r16.0<1>:f      
        mul (8|M0)               r26.0<1>:f    r107.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r42.0<1>:f    r75.0<1;0>:f      r82.0<1;0>:f      r21.0<1>:f       {Compacted}
        shr (8|M0)               r54.0<1>:ud   r23.1<0;1,0>:ud   r110.0<1;1,0>:d 
        mov (8|M0)               r64.0<1>:f    r44.0<4;1,0>:b                  
        mov (8|M0)               r73.0<4>:ub   r8.1<4;1,0>:ub                  
        mov (8|M0)               r55.0<1>:f    r31.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r68.0<1>:f    r49.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r72.0<1>:f    r52.0<4;1,0>:b                   {I@6}
        mul (8|M0)               r58.0<1>:f    r11.0<0;1,0>:f    r32.0<1;1,0>:f   {Compacted}
        xor (8|M0)               r69.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r2.0<4>:ub    r50.3<4;1,0>:ub                  {I@5}
        mov (8|M0)               r74.0<1>:f    r53.0<4;1,0>:b                   {I@5}
        mul (8|M0)               acc2.0<1>:f   r95.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,A@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r40.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   r78.7<0;0>:f      acc1.0<1;0>:f     r34.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r26.0<1;0>:f      r106.0<1;0>:f     r48.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r75.0<4>:ub   r29.2<4;1,0>:ub                  {F@7}
        mad (8|M0)               r62.0<1>:f    r42.0<1;0>:f      r81.0<1;0>:f      r45.0<1>:f       {Compacted}
        shr (8|M0)               r17.0<1>:ud   r23.2<0;1,0>:ud   r79.0<1;1,0>:d  
        mov (8|M0)               r22.0<4>:ub   r29.1<4;1,0>:ub                 
        mov (8|M0)               r27.0<4>:ub   r50.2<4;1,0>:ub                 
        mov (8|M0)               r16.0<1>:f    r57.0<4;1,0>:b                  
        mov (8|M0)               r3.0<1>:f     r54.0<4;1,0>:b                  
        mov (8|M0)               r20.0<1>:f    r73.0<4;1,0>:b                  
        mul (8|M0)               r6.0<1>:f     r11.0<0;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r28.0<4>:ub   r69.3<4;1,0>:ub                 
        mul (8|M0)               r74.0<1>:f    r99.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r94.0<1;0>:f      r72.0<1>:f      
        mad (8|M0)               r9.0<1>:f     acc1.0<1;0>:f     acc0.0<1;0>:f     r58.0<1>:f      
        mov (8|M0)               r26.0<1>:f    r2.0<4;1,0>:b                    {I@6}
        mad (8|M0)               acc1.0<1>:f   acc3.0<1;0>:f     r105.0<1;0>:f     r68.0<1>:f      
        mov (8|M0)               r21.0<1>:f    r75.0<4;1,0>:b                   {I@5}
        mad (8|M0)               r12.0<1>:f    r62.0<1;0>:f      r80.0<1;0>:f      r64.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r46.0<4>:ub   r50.1<4;1,0>:ub                 
        mov (8|M0)               r40.0<1>:f    r8.0<4;1,0>:b                   
        shr (8|M0)               r34.0<1>:ud   r23.3<0;1,0>:ud   r79.0<1;1,0>:d  
        mov (8|M0)               r48.0<4>:ub   r69.2<4;1,0>:ub                 
        mov (8|M0)               r35.0<1>:f    r17.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r44.0<1>:f    r22.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r45.0<1>:f    r27.0<4;1,0>:b                   {I@5}
        mul (8|M0)               r30.0<1>:f    r11.0<0;1,0>:f    r3.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r47.0<1>:f    r28.0<4;1,0>:b                   {I@4}
        mad (8|M0)               r38.0<1>:f    acc2.0<1;0>:f     r93.0<1;0>:f      r20.0<1>:f      
        mul (8|M0)               r26.0<1>:f    r103.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r33.0<1>:f    acc1.0<1;0>:f     r104.0<1;0>:f     r16.0<1>:f      
        mad (8|M0)               r42.0<1>:f    r74.0<1;0>:f      r98.0<1;0>:f      r21.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r32.0<1>:f    r9.0<1;0>:f       r12.0<1;0>:f      r6.0<1>:f        {Compacted,F@7}
        shr (8|M0)               r51.0<1>:ud   r23.2<0;1,0>:ud   r110.0<1;1,0>:d 
        mov (8|M0)               r60.0<1>:f    r29.0<4;1,0>:b                  
        mov (8|M0)               r66.0<4>:ub   r69.1<4;1,0>:ub                 
        mov (8|M0)               r64.0<1>:f    r46.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r52.0<1>:f    r34.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r65.0<1>:f    r48.0<4;1,0>:b                   {I@3}
        mul (8|M0)               r54.0<1>:f    r11.0<0;1,0>:f    r35.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r119.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r56.0<1>:f    r38.0<1;0>:f      r92.0<1;0>:f      r40.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r26.0<1;0>:f      r102.0<1;0>:f     r45.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r42.0<1;0>:f      r97.0<1;0>:f      r44.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r32.0<1;0>:f      r33.0<1;0>:f      r30.0<1>:f       {Compacted,F@7}
        shr (8|M0)               r67.0<1>:ud   r23.3<0;1,0>:ud   r110.0<1;1,0>:d 
        mov (8|M0)               r76.0<1>:f    r50.0<4;1,0>:b                  
        mov (8|M0)               r68.0<1>:f    r51.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r8.0<1>:f     r66.0<4;1,0>:b                   {I@2}
        mul (8|M0)               r70.0<1>:f    r11.0<0;1,0>:f    r52.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r118.0<1;0>:f     r65.0<1>:f       {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r101.0<1;0>:f     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r96.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r56.0<1;0>:f      r54.0<1>:f       {F@7}
        mov (8|M0)               r16.0<1>:f    r69.0<4;1,0>:b                  
        mov (8|M0)               r9.0<1>:f     r67.0<4;1,0>:b                   {I@1}
        mul (8|M0)               r10.0<1>:f    r11.0<0;1,0>:f    r68.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r117.0<1;0>:f     r8.0<1>:f        {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r100.0<1;0>:f     r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r70.0<1>:f       {F@7}
        mul (8|M0)               r18.0<1>:f    r11.0<0;1,0>:f    r9.0<1;1,0>:f    {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r116.0<1;0>:f     r16.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc3.0<1;0>:f     r10.0<1>:f       {F@6}
(W)     mov (8|M0)               r22.0<1>:f    0.0:f                               {Compacted}
        mad (8|M0)               r22.0<1>:f    acc0.0<1;0>:f     acc1.0<1;0>:f     r18.0<1>:f       {F@4}
(W)     mov (4|M0)               r23.0<1>:ud   r22.4<1;1,0>:ud                  {F@1}
(W)     add (4|M0)               r24.0<1>:f    r22.0<1;1,0>:f    r23.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r25.0<1>:f    r24.0<0;1,0>:f    r24.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r25.1<1>:f    r24.1<0;1,0>:f    r24.3<0;1,0>:f  
(W)     add (1|M0)               r112.0<1>:f   r25.0<0;1,0>:f    r25.1<0;1,0>:f   {Compacted,F@1}
(~f0.1) goto (8|M0)                          L7008                  L7008                
L6960:
(W)     bfn.0xFE (1|M0)          r2.0<1>:ud    r108.1<0;0>:ud    r78.5<0;0>:ud     r108.0<0>:ud     // s0|s1|s2
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r78.3<0;1,0>:d    r3.0<0;1,0>:d    {Compacted,I@1}
(W)     send.slm (1|M0)          null     r6      r112:1  0x0            0x02008504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L7008:
        join (8|M0)                          L7128                                
L7024:
(W)     addc (1|M0)              r113.0<1>:ud  r109.0<0;1,0>:ud  0x1A8:ud              {AccWrEn}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r108.2<0;1,0>:ud  0xF:uw             
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r78.2<1>:ud   r2.0<0;1,0>:ud    r78.2<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L7128                  L7128                
L7096:
(W)     add (1|M0)               r108.1<1>:d   r108.1<0;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               r109.0<1>:f   r113.0<0;1,0>:f                  {Compacted}
(W)     jmpi                                 L1312                                
L7128:
        join (8|M0)                          L7144                                
L7144:
(W)     send.slm (1|M0)          r2       r77     null:0  0x0            0x0210001F           {A@5,$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r77.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw             
(~f1.1) goto (8|M0)                          L10144                  L10144                
L7264:
        or (8|M0)                r8.0<1>:d     r78.0<0;1,0>:d    r1.0<1;1,0>:uw  
        shl (8|M0)               r33.0<1>:w    r1.0<1;1,0>:w     2:w              
        shl (8|M0)               r9.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        mov (8|M0)               r46.0<1>:ud   r33.0<1;1,0>:uw                  {I@2}
        add (8|M0)               r11.0<1>:d    r5.4<0;1,0>:d     r8.0<1;1,0>:d    {Compacted}
        addc (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        send.slm (8|M0)          r55      r46     null:0  0x0            0x02100500           {A@3,$7} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r56.0<1>:d    r33.0<1;1,0>:uw   256:w              
(W)     shl (1|M0)               r15.0<1>:d    r5.4<0;1,0>:d     1:w               {Compacted}
        shl (8|M0)               r14.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r9.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        send.slm (8|M0)          r64      r56     null:0  0x0            0x02100500           {A@5,$8} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r65.0<1>:d    r33.0<1;1,0>:uw   512:w              
        add (8|M0)               r18.0<1>:d    r15.0<0;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@5}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r14.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@6}
        send.slm (8|M0)          r70      r65     null:0  0x0            0x02100500           {A@4,$9} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r21.0<1>:d    r18.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r14.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        shr (8|M0)               r22.0<1>:ud   r8.0<1;1,0>:ud    30:w              
        mad (8|M0)               r26.0<1>:d    r8.0<1;0>:d       r5.4<0;0>:d       3:w              
        mul (8|M0)               acc2.0<1>:f   r55.0<1;1,0>:f    -1.442695e+00:f               {$7.dst}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r21.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@6}
        or (8|M0)                r71.0<1>:d    r33.0<1;1,0>:uw   768:w              
(W)     mov (2|M0)               r29.0<1>:f    r5.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r5.5<1>:f     0xBF317200:f                              
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        shr (8|M0)               r42.0<1>:ud   r18.0<1;1,0>:ud   30:w              
        mul (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    -1.442695e+00:f               {$8.dst}
        add3 (8|M0)              r27.1<2>:ud   r12.0<1;0>:ud     r22.0<1;0>:ud     r4.5<0>:ud       {I@7}
        shl (8|M0)               r32.0<1>:d    r26.0<1;1,0>:d    2:w               {Compacted,I@7}
        rndz (8|M0)              r75.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r27.0<2>:d    r10.0<1;1,0>:d                  
        addc (8|M0)              r31.0<1>:ud   r21.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        send.slm (8|M0)          r74      r71     null:0  0x0            0x02100500           {A@7,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,F@4}
(W)     send.ugm (1|M0)          r35      r29     null:0  0x0            0x0210B580           {$12} // wr:1+0, rd:1; load.ugm.d32x4t.a64
        send.ugm (8|M0)          r34      r27     null:0  0x0            0x04100580           {A@2,$13} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r36.1<2>:ud   r16.0<1;0>:ud     r22.0<1;0>:ud     r4.7<0>:ud      
        add3 (8|M0)              r38.1<2>:ud   r19.0<1;0>:ud     r11.0<1;0>:ud     r4.5<0>:ud      
        add3 (8|M0)              r49.1<2>:ud   r23.0<1;0>:ud     r11.0<1;0>:ud     r4.7<0>:ud      
        add3 (8|M0)              r51.1<2>:ud   r30.0<1;0>:ud     r42.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r36.0<2>:d    r13.0<1;1,0>:d                  
        mad (8|M0)               r16.0<1>:f    -r55.0<1;0>:f     r75.0<1;0>:f      r5.5<0>:f        {Compacted,A@1}
        mov (8|M0)               r38.0<2>:d    r17.0<1;1,0>:d                  
        rndz (8|M0)              r23.0<1>:f    acc3.0<1;1,0>:f                  {Compacted,I@5}
        mov (8|M0)               r51.0<2>:d    r24.0<1;1,0>:d                  
        addc (8|M0)              r45.0<1>:ud   r32.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
(W)     mov (1|M0)               r17.0<1>:f    0xB5BFBE8E:f                               {I@3}
        mul (8|M0)               acc2.0<1>:f   r70.0<1;1,0>:f    -1.442695e+00:f               {$9.dst}
        send.ugm (8|M0)          r47      r36     null:0  0x0            0x04100580           {$14} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r48      r38     null:0  0x0            0x04100580           {$15} // wr:2+0, rd:1; load.ugm.d32.a64
        shr (8|M0)               r26.0<1>:ud   r26.0<1;1,0>:ud   30:w              
        mov (8|M0)               r49.0<2>:d    r20.0<1;1,0>:d                  
        mad (8|M0)               acc3.0<1>:f   -r64.0<1;0>:f     r23.0<1;0>:f      r5.5<0>:f        {Compacted,F@3}
        mov (8|M0)               r53.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mad (8|M0)               r25.0<1>:f    r16.0<1;0>:f      r75.0<1;0>:f      r17.0<0>:f       {Compacted,F@3}
        rndz (8|M0)              r30.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        addc (8|M0)              r54.0<1>:ud   r32.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (8|M0)          r58      r51     null:0  0x0            0x04100580           {A@6,$1} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,I@3}
        send.ugm (8|M0)          r57      r49     null:0  0x0            0x04100580           {$2} // wr:2+0, rd:1; load.ugm.d32.a64
        add3 (8|M0)              r59.1<2>:ud   r44.0<1;0>:ud     r42.0<1;0>:ud     r4.7<0>:ud      
        add3 (8|M0)              r61.1<2>:ud   r53.0<1;0>:ud     r26.0<1;0>:ud     r4.5<0>:ud       {I@3}
        mul (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    1.442695e+00:f               {F@2}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r23.0<1;0>:f      r17.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   -r70.0<1;0>:f     r30.0<1;0>:f      r5.5<0>:f        {Compacted,F@3}
        mov (8|M0)               r63.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r59.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M0)               r61.0<2>:d    r45.0<1;1,0>:d                  
        send.ugm (8|M0)          r66      r59     null:0  0x0            0x04100580           {A@2,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r67      r61     null:0  0x0            0x04100580           {A@1,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$2.src}
        math.exp (8|M0)          r49.0<1>:f    r75.0<1;1,0>:f                   {$5}
        mul (8|M0)               r32.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r50.0<1>:f    r25.0<1;1,0>:f                   {@4,$7}
        mad (8|M0)               acc0.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r17.0<0>:f       {Compacted}
        add3 (8|M0)              r68.1<2>:ud   r63.0<1;0>:ud     r26.0<1;0>:ud     r4.7<0>:ud      
        mul (8|M0)               acc1.0<1>:f   r74.0<1;1,0>:f    -1.442695e+00:f               {$10.dst}
        mov (8|M0)               r68.0<2>:d    r54.0<1;1,0>:d                  
        cmp (8|M0)    (gt)f1.1   null<1>:f     r55.0<1;1,0>:f    105.0:f              
        send.ugm (8|M0)          r72      r68     null:0  0x0            0x04100580           {A@1,$8} // wr:2+0, rd:1; load.ugm.d32.a64
        math.exp (8|M0)          r53.0<1>:f    r23.0<1;1,0>:f                   {$9}
        mul (8|M0)               r51.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f               {$1.src}
        rndz (8|M0)              r46.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        math.exp (8|M0)          r54.0<1>:f    r32.0<1;1,0>:f                   {@6,$10}
        cmp (8|M0)    (lt)f0.1   null<1>:f     r55.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f1.0   null<1>:f     r64.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$3.src}
        math.exp (8|M0)          r59.0<1>:f    r30.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   r49.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,$5.dst}
        math.exp (8|M0)          r60.0<1>:f    r51.0<1;1,0>:f                   {@5,$5}
        mad (8|M0)               acc1.0<1>:f   -r74.0<1;0>:f     r46.0<1;0>:f      r5.5<0>:f        {Compacted,F@4}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r70.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               acc2.0<1>:f   r53.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,$9.dst}
        add (8|M0)               r49.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r17.0<0>:f       {Compacted}
(f1.1)  mov (8|M0)               r49.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.1   null<1>:f     r64.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc1.0<1>:f   r59.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted,$0.dst}
        add (8|M0)               r53.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r56.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
(~f0.1) sel (8|M0)               r63.0<1>:f    r49.0<1;1,0>:f    inf:f               {F@5}
(f1.0)  mov (8|M0)               r53.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r70.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$4.src}
        math.exp (8|M0)          r61.0<1>:f    r46.0<1;1,0>:f                   {$7}
        add (8|M0)               r59.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r62.0<1>:f    r56.0<1;1,0>:f                   {@5,$9}
(~f1.1) sel (8|M0)               r64.0<1>:f    r53.0<1;1,0>:f    inf:f               {F@3}
(f0.0)  mov (8|M0)               r59.0<1>:f    1.0:f                              
        and (8|M0)    (eq)f1.1   r65.0<1>:d    r63.0<1;1,0>:d    2139095040:d               {F@2}
(W)     mov (1|M0)               r71.0<1>:f    0x4F800000:f                               {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r74.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$8.src}
(~f1.0) sel (8|M0)               r68.0<1>:f    r59.0<1;1,0>:f    inf:f               {F@3}
        and (8|M0)    (eq)f1.0   r69.0<1>:d    r64.0<1;1,0>:d    2139095040:d               {F@1}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   r61.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,$7.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:f     r74.0<1;1,0>:f    -105.0:f              
(f1.1)  sel (8|M0)               r75.0<1>:f    r71.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r65.0<1;1,0>:ud   0x64000000:ud              {A@1}
        add (8|M0)               r61.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r70.0<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(f0.1)  mov (8|M0)               r61.0<1>:f    1.0:f                              
(f1.1)  mov (8|M0)               r75.0<1>:f    0x2F800000:f                              
(~f0.0) sel (8|M0)               r73.0<1>:f    r61.0<1;1,0>:f    inf:f               {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r70.0<0;1,0>:uw                  {A@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r65.0<1;1,0>:d    0:w               {Compacted,F@1}
(W)     mov (1|M0)               r74.0<1>:hf   0x1:hf                             
        cmp (8|M0)    (eq)f1.0   null<1>:d     r69.0<1;1,0>:d    0:w              
(f1.1)  sel (8|M0)               r8.0<1>:f     r71.0<0;1,0>:f    1.0:f              
(f0.0)  sel (8|M0)               r2.0<1>:uw    r74.0<0;1,0>:uw   0x0:uw              {F@2}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r69.0<1;1,0>:ud   0x64000000:ud              {F@1}
        and (8|M0)    (eq)f0.0   r3.0<1>:d     r68.0<1;1,0>:d    2139095040:d               {$6.src}
        and (8|M0)    (eq)f0.1   null<1>:d     r63.0<1;1,0>:d    8388607:d              
(W)     mov (1|M0)               r7.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.0)  sel (8|M0)               r10.0<1>:uw   r74.0<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f1.0   r11.0<1>:d    r73.0<1;1,0>:d    2139095040:d              
(f1.1)  mov (8|M0)               r8.0<1>:f     0x2F800000:f                              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r3.0<1;1,0>:ud    0x64000000:ud              {A@1}
        sync.nop                             null                             {Compacted,$11.src}
(f0.1)  sel (8|M0)               r6.0<1>:uw    r74.0<0;1,0>:uw   0x0:uw              {$0.src}
        and (8|M0)    (eq)f0.1   null<1>:d     r64.0<1;1,0>:d    8388607:d              
(W)     mov (1|M0)               r12.0<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
        and (8|M0)    (eq)f1.0   null<1>:d     r68.0<1;1,0>:d    8388607:d              
(f0.0)  sel (8|M0)               r15.0<1>:f    r71.0<0;1,0>:f    1.0:f              
(f1.1)  mov (8|M0)               r15.0<1>:f    0x2F800000:f                              
(W)     mov (1|M0)               f1.1<1>:uw    r12.0<0;1,0>:uw                  {A@1}
(f0.1)  sel (8|M0)               r13.0<1>:uw   r74.0<0;1,0>:uw   0x0:uw             
(f1.0)  sel (8|M0)               r18.0<1>:uw   r74.0<0;1,0>:uw   0x0:uw             
        cmp (8|M0)    (eq)f0.1   null<1>:d     r3.0<1;1,0>:d     0:w              
        and (8|M0)    (eq)f1.0   null<1>:d     r73.0<1;1,0>:d    8388607:d              
(f1.1)  sel (8|M0)               r23.0<1>:f    r71.0<0;1,0>:f    1.0:f              
(W)     mov (1|M0)               f1.1<1>:uw    r7.0<0;1,0>:uw                   {F@1}
        or (8|M0)     (ne)f1.1   null<1>:uw    r10.0<1;1,0>:uw   r13.0<1;1,0>:uw  {I@5}
(f0.1)  sel (8|M0)               r17.0<1>:uw   r74.0<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               r19.0<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r11.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r7.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r19.0<0;1,0>:uw                  {I@3}
        or (8|M0)     (ne)f0.0   null<1>:uw    r2.0<1;1,0>:uw    r6.0<1;1,0>:uw  
        cmp (8|M0)    (eq)f1.0   null<1>:d     r11.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               r21.0<1>:uw   f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  sel (8|M0)               r27.0<1>:uw   r74.0<0;1,0>:uw   0x0:uw              {$13.src}
(W)     mov (1|M0)               f1.1<1>:uw    r21.0<0;1,0>:uw                  {I@2}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               acc0.0<1>:f   r34.0<1;1,0>:f    r35.0<0;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r14.0<1>:f    r63.0<1;1,0>:f    r75.0<1;1,0>:f   {Compacted}
        or (8|M0)     (ne)f0.1   null<1>:uw    r17.0<1;1,0>:uw   r18.0<1;1,0>:uw 
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  sel (8|M0)               r26.0<1>:uw   r74.0<0;1,0>:uw   0x0:uw             
        mul (8|M0)               acc1.0<1>:f   r48.0<1;1,0>:f    r35.1<0;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r20.0<1>:f    r64.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted,$14.dst}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@4,$10}
(f1.1)  mov (8|M0)               r23.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f1.0   null<1>:uw    r26.0<1;1,0>:uw   r27.0<1;1,0>:uw  {I@1}
(W)     not (1|M0)               f1.1<1>:uw    r7.0<0;1,0>:uw                   {F@1}
        mul (8|M0)               acc2.0<1>:f   r58.0<1;1,0>:f    r35.2<0;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r28.0<1>:f    r68.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted,$2.dst}
        math.inv (8|M0)          r20.0<1>:f    r20.0<1;1,0>:f                   {$11}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r63.0<1;1,0>:f  
        mul (8|M0)               acc3.0<1>:f   r67.0<1;1,0>:f    r35.3<0;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    acc0.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               r31.0<1>:f    r73.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r66.0<1;1,0>:f   {Compacted,$3.dst}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r28.0<1>:f    r28.0<1;1,0>:f                   {@7,$12}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r64.0<1;1,0>:f   {I@3}
        mul (8|M0)               acc1.0<1>:f   r20.0<1;1,0>:f    acc1.0<1;1,0>:f  {$11.dst}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r72.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   r75.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r31.0<1>:f    r31.0<1;1,0>:f                   {@6,$13}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc2.0<1;1,0>:f   r68.0<1;1,0>:f   {I@2}
(f0.0)  mov (8|M0)               r14.0<1>:f    1.0:f                              
        mul (8|M0)               acc0.0<1>:f   r28.0<1;1,0>:f    acc2.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               r20.0<1>:f    acc1.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc3.0<1;1,0>:f   r73.0<1;1,0>:f   {I@1}
        add (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:f    0.0:f               {Compacted,F@4}
(f1.1)  mov (8|M0)               r20.0<1>:f    1.0:f                              
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    acc3.0<1;1,0>:f  {$13.dst}
        mul (8|M0)               r28.0<1>:f    acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               r36.0<1>:f    acc1.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,F@3}
(f0.1)  mov (8|M0)               r28.0<1>:f    1.0:f                              
        addc (8|M0)              r38.0<1>:ud   r9.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,Compacted,A@2}
        mul (8|M0)               r31.0<1>:f    acc2.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r36.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted,F@2}
(f1.0)  mov (8|M0)               r31.0<1>:f    1.0:f                              
        mov (8|M0)               r39.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted,A@1}
        add3 (8|M0)              r40.1<2>:ud   r39.0<1;0>:ud     r22.0<1;0>:ud     r5.3<0>:ud      
        mul (8|M0)               r31.0<1>:f    acc0.0<1;1,0>:f   0.25:f               {Compacted}
        mov (8|M0)               r40.0<2>:d    r38.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r40     r31:1   0x0            0x04000584           {A@1,$14} // wr:2+1, rd:0; store.ugm.d32.a64
L10144:
        join (8|M0)                          L10160                                
L10160:
(W)     mov (8|M0)               r127.0<1>:f   r77.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L10184:
(W)     mov (16|M0)              null<1>:ud    0x36B0094C:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDF971542:ud                             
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
