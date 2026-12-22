// As ocloc compiled the shipped .cl with intel_reqd_sub_group_size(16) instead of 8: SIMD16 logical subgroups, same 128-lane groups and dispatch, same arithmetic and stores. Not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r42.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r42.1<0;1,0>:d    7:w               {Compacted,A@1}
(W)     shr (1|M0)               r43.0<1>:ud   r5.6<0;1,0>:ud    5:w               {$2.dst}
        add3 (16|M0)             r48.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r43.0<0;1,0>:d    0:w               {I@2}
(W)     mul (8|M0)               acc0.0<1>:ud  r48.0<1;1,0>:ud   0xAAAB:uw              {I@2}
        mach (8|M0)              r50.0<1>:ud   r48.0<1;1,0>:ud   0xAAAAAAAB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:ud  r49.0<1;1,0>:ud   0xAAAB:uw             
        mach (8|M8)              r51.0<1>:ud   r49.0<1;1,0>:ud   0xAAAAAAAB:ud              {AccWrEn}
        shr (16|M0)              r52.0<1>:ud   r50.0<1;1,0>:ud   9:w               {I@1}
(~f0.1) goto (16|M0)                         L504                  L504                
L456:
        mov (16|M0)              r54.0<1>:d    -32:w                              
        mov (16|M0)              r56.0<1>:d    -32:w                              
        goto (16|M0)                         L504                  L912                
L504:
        join (16|M0)                         L912                                
L520:
        shr (16|M0)              r2.0<1>:ud    r50.0<1;1,0>:ud   11:w               {$1.dst}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r43.0<0;1,0>:ud                  {Compacted,A@1}
(W)     mov (1|M0)               r10.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r9.0<1>:f     r4.3<0;1,0>:f                    {@2,$3}
        mov (16|M0)              r7.0<1>:f     r2.0<1;1,0>:ud                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r11.0<1>:f    r9.0<0;0>:f       r10.0<0;0>:f      r9.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r5.7<1>:ud    r4.3<0;1,0>:f                   
        mov (16|M0)              r14.0<1>:ud   r7.0<1;1,0>:f                    {F@2}
        mul (16|M0)              r12.0<1>:f    r7.0<1;1,0>:f     r11.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r6.4<1>:d     r43.0<0;1,0>:d    -r5.7<0;1,0>:d   {I@2}
        add (16|M0)              r14.0<1>:d    r2.0<1;1,0>:d     -r14.0<1;1,0>:d  {Compacted,I@2}
        mov (16|M0)              r18.0<1>:ud   r12.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r20.0<1>:f    r6.4<0;1,0>:ud                   {Compacted,I@3}
        mov (16|M0)              r21.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@2}
        mov (16|M0)              r26.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   r7.0<1;0>:f       r26.0<1;0>:f      -r4.3<0>:f       {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r21.0<1;0>:f      r26.0<1;0>:f      -r20.0<0>:f      {Compacted}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (16|M0)              r34.0<1>:f    r11.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (16|M0)              r36.0<1>:ud   r34.0<1;1,0>:f                   {A@1}
        add (16|M0)              r38.0<1>:d    r36.0<1;1,0>:d    r18.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r38.0<1;1,0>:d    r43.0<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r38.0<1>:d    r38.0<1;1,0>:d    r43.0<0;1,0>:d   {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r39.0<1;1,0>:d    r43.0<0;1,0>:uw 
        mach (8|M8)              r39.0<1>:d    r39.0<1;1,0>:d    r43.0<0;1,0>:d   {Compacted}
        add (16|M0)              r40.0<1>:d    r2.0<1;1,0>:d     -r38.0<1;1,0>:d  {Compacted,I@1}
        cmp (16|M0)   (ge)f0.0   r44.0<1>:ud   r40.0<1;1,0>:ud   r43.0<0;1,0>:ud  {Compacted,I@1}
        add3 (16|M0)             r46.0<1>:d    r36.0<1;0>:d      r18.0<1;0>:d      -r44.0<1>:d      {I@1}
        and (16|M0)              r44.0<1>:d    r43.0<0;1,0>:d    r44.0<1;1,0>:d   {Compacted}
        add3 (16|M0)             r44.0<1>:d    r2.0<1;0>:d       -r38.0<1;0>:d     -r44.0<1>:d      {I@1}
        shl (16|M0)              r56.0<1>:d    r46.0<1;1,0>:d    5:w               {Compacted}
        shl (16|M0)              r54.0<1>:d    r44.0<1;1,0>:d    5:w               {Compacted,I@2}
L912:
        join (16|M0)                         L928                                
L928:
        shl (16|M0)              r2.0<1>:d     r52.0<1;1,0>:d    4:w               {Compacted,$1.dst}
        shl (16|M0)              r10.0<1>:d    r52.0<1;1,0>:d    3:w               {Compacted}
        shr (16|M0)              r12.0<1>:ud   r48.0<1;1,0>:ud   4:w              
        and (16|M0)              r8.0<1>:d     r48.0<1;1,0>:d    15:w               {Compacted}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r6.3<0;1,0>:d     0:w              
        and (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     16:w               {Compacted,I@5}
        and (16|M0)              r10.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted,I@5}
        and (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted,I@5}
        bfn.0xFE (16|M0)         r58.0<1>:ud   r54.0<1;0>:ud     r2.0<1;0>:ud      r8.0<1>:ud       {I@3} // s0|s1|s2
        bfn.0xFE (16|M0)         r60.0<1>:ud   r56.0<1;0>:ud     r10.0<1;0>:ud     r12.0<1>:ud      {I@2} // s0|s1|s2
(f1.1)  sel (16|M0)              r62.0<1>:d    r58.0<1;1,0>:d    r60.0<1;1,0>:d   {Compacted,I@1}
        shl (16|M0)              r18.0<1>:d    r62.0<1;1,0>:d    1:w               {Compacted,I@1}
        shl (16|M0)              r20.0<1>:d    r18.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r22.0<1>:ud   r20.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r18.0<1>:ud   r18.0<1;1,0>:ud   30:w              
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r21.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r25.1<2>:ud   r24.0<1;0>:ud     r18.0<1;0>:ud     r5.1<0>:ud       {I@2}
        mov (8|M8)               r29.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r25.0<2>:d    r22.0<1;1,0>:d                  
        add3 (8|M8)              r27.1<2>:ud   r29.0<1;0>:ud     r19.0<1;0>:ud     r5.1<0>:ud       {I@2}
        mov (8|M8)               r27.0<2>:d    r23.0<1;1,0>:d                  
(W&f1.1) sel (1|M0)              r14.0<1>:d    r5.4<0;1,0>:d     r5.5<0;1,0>:d   
        send.ugm (16|M0)         r30      r25     null:0  0x0            0x08401580           {A@2,$4} // wr:4+0, rd:4; load.ugm.d32x2.a64
(W)     mov (1|M0)               r43.1<1>:d    r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r43.2<1>:d    r5.3<0;1,0>:d                   
        sel (16|M0)   (ge)f0.0   r34.0<1>:d    r30.0<1;1,0>:d    0:w               {Compacted,$4.dst}
        sel (16|M0)   (lt)f0.0   r64.0<1>:d    r34.0<1;1,0>:d    r14.0<0;1,0>:d   {Compacted,I@1}
        add (16|M0)              r36.0<1>:d    r14.0<0;1,0>:d    -r64.0<1;1,0>:d  {Compacted,I@1}
        sel (16|M0)   (ge)f0.0   r40.0<1>:d    r32.0<1;1,0>:d    0:w               {Compacted}
        sel (16|M0)   (lt)f0.0   r38.0<1>:ud   r6.2<0;1,0>:ud    r36.0<1;1,0>:ud  {Compacted,I@2}
        sel (16|M0)   (lt)f0.0   r66.0<1>:d    r40.0<1;1,0>:d    r38.0<1;1,0>:d   {Compacted,I@1}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r66.0<1;1,0>:d    0:w               {Compacted,I@1}
(f0.0)  goto (16|M0)                         L1352                  L1352                
L1320:
        mov (16|M0)              r68.0<1>:ud   0x0:ud                             
        goto (16|M0)                         L1352                  L2312                
L1352:
        join (16|M0)                         L2312                                
L1368:
        shr (16|M0)              r72.0<1>:ud   r48.0<1;1,0>:ud   8:w              
(W)     mul (8|M0)               acc0.0<1>:ud  r72.0<1;1,0>:ud   0xAAAB:uw              {I@1}
        mach (8|M0)              r2.0<1>:ud    r72.0<1;1,0>:ud   0xAAAAAAAB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:ud  r73.0<1;1,0>:ud   0xAAAB:uw             
        mach (8|M8)              r3.0<1>:ud    r73.0<1;1,0>:ud   0xAAAAAAAB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:d   r62.0<1;1,0>:d    r6.4<0;1,0>:uw   {Compacted}
        mach (8|M0)              r74.0<1>:d    r62.0<1;1,0>:d    r6.2<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r63.0<1;1,0>:d    r6.4<0;1,0>:uw  
        mach (8|M8)              r75.0<1>:d    r63.0<1;1,0>:d    r6.2<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r58.0<1;1,0>:d    r6.2<0;1,0>:uw   {Compacted}
        shr (16|M0)              r70.0<1>:ud   r2.0<1;1,0>:ud    1:w               {I@6}
        mach (8|M0)              r76.0<1>:d    r58.0<1;1,0>:d    r6.1<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r59.0<1;1,0>:d    r6.2<0;1,0>:uw  
        mach (8|M8)              r77.0<1>:d    r59.0<1;1,0>:d    r6.1<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r60.0<1;1,0>:d    r6.0<0;1,0>:uw   {Compacted}
        mov (16|M0)              r80.0<1>:f    2.938736e-39:f                               {Compacted}
        mul (16|M0)              r70.0<1>:d    r70.0<1;1,0>:d    -3:w               {Compacted,I@5}
        mach (8|M0)              r78.0<1>:d    r60.0<1;1,0>:d    r6.0<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r61.0<1;1,0>:d    r6.0<0;1,0>:uw  
(W)     mov (1|M0)               r43.3<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r43.4<1>:d    r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r43.5<1>:d    0:w                              
        mach (8|M8)              r79.0<1>:d    r61.0<1;1,0>:d    r6.0<0;1,0>:d    {Compacted}
L1648:
(f1.1)  goto (16|M0)                         L1736                  L1736                
L1664:
        add (16|M0)              r2.0<1>:d     r64.0<1;1,0>:d    r43.5<0;1,0>:d   {Compacted,I@3}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     r6.0<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r2.0<1>:d     r2.0<1;1,0>:d     r6.0<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r3.0<1;1,0>:d     r6.0<0;1,0>:uw  
        mach (8|M8)              r3.0<1>:d     r3.0<1;1,0>:d     r6.0<0;1,0>:d    {Compacted}
        add (16|M0)              r82.0<1>:d    r2.0<1;1,0>:d     r76.0<1;1,0>:d   {Compacted,I@1}
        goto (16|M0)                         L1736                  L1808                
L1736:
        join (16|M0)                         L1808                                
L1752:
        add (16|M0)              r2.0<1>:d     r64.0<1;1,0>:d    r43.5<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     r6.2<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r2.0<1>:d     r2.0<1;1,0>:d     r6.1<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r3.0<1;1,0>:d     r6.2<0;1,0>:uw  
        mach (8|M8)              r3.0<1>:d     r3.0<1;1,0>:d     r6.1<0;1,0>:d    {Compacted}
        add (16|M0)              r82.0<1>:d    r78.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
L1808:
        join (16|M0)                         L2256                                
L1824:
        add3 (16|M0)             r2.0<1>:d     r82.0<1;0>:d      r70.0<1;0>:d      r72.0<1>:d       {I@2}
        addc (8|M0)              r7.0<1>:ud    r43.3<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r8.0<1>:ud    r43.3<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
        add (8|M0)               r23.1<2>:ud   r9.0<1;1,0>:ud    r43.4<0;1,0>:ud  {I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r74.0<1;1,0>:ud   r43.5<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r23.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r12.0<1>:ud   r75.0<1;1,0>:ud   r43.5<0;1,0>:ud  {AccWrEn}
        add (8|M8)               r25.1<2>:ud   r10.0<1;1,0>:ud   r43.4<0;1,0>:ud  {I@5}
        shl (16|M0)              r18.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r18.0<1;1,0>:ud   r43.1<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        shr (16|M0)              r11.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        shl (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r19.0<1;1,0>:ud   r43.1<0;1,0>:ud  {AccWrEn}
        mov (8|M8)               r25.0<2>:d    r8.0<1;1,0>:d                   
        or (16|M0)               r16.0<1>:d    r16.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@4}
        mov (8|M8)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r28      r23     null:0  0x0            0x08200980           {A@3,$5} // wr:4+0, rd:2; load.ugm.d8u32.a64
        add3 (8|M0)              r30.1<2>:ud   r22.0<1;0>:ud     r16.0<1;0>:ud     r43.2<0>:ud      {I@2}
        add3 (8|M8)              r32.1<2>:ud   r27.0<1;0>:ud     r17.0<1;0>:ud     r43.2<0>:ud      {I@2}
        mov (8|M0)               r30.0<2>:d    r20.0<1;1,0>:d                  
        mov (8|M8)               r32.0<2>:d    r21.0<1;1,0>:d                  
(W)     add (1|M0)               r43.5<1>:d    r43.5<0;1,0>:d    1:w              
        send.ugm (16|M0)         r34      r30     null:0  0x0            0x08200580           {A@2,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f1.0   null<1>:d     r43.5<0;1,0>:d    r66.0<1;1,0>:d   {I@1}
        mov (16|M0)              r36.0<1>:uw   r28.0<4;1,0>:ub                  {$5.dst}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    r36.0<1;1,0>:uw  {I@1}
        add (16|M0)              r80.0<1>:d    r80.0<1;1,0>:d    r34.0<1;1,0>:d   {Compacted,A@1}
(f1.0)  goto.b (16|M0)                       L2256                  L1648                
L2256:
        join (16|M0)                         L2312                                
L2272:
        asr (16|M0)              r2.0<1>:d     r80.0<1;1,0>:d    22:w               {Compacted,I@3}
        sel (16|M0)   (ge)f0.0   r7.0<1>:d     r2.0<1;1,0>:d     0:w               {Compacted,I@1}
        sel (16|M0)   (lt)f0.0   r9.0<1>:ud    r7.0<1;1,0>:ud    0xFF:uw              {I@1}
        mov (16|M0)              r68.0<1>:f    r9.0<4;1,0>:ub                   {Compacted,I@1}
L2312:
        join (16|M0)                         L2328                                
L2328:
        mul (16|M0)              acc0.0<1>:f   r68.0<1;1,0>:f    3.921569e-03:f               {F@1}
        shl (16|M0)              r8.0<1>:d     r48.0<1;1,0>:d    1:w               {Compacted}
        add (16|M0)              r2.0<1>:f     acc0.0<1;1,0>:f   -0.5:f               {Compacted}
        addc (8|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        mul (16|M0)              r2.0<1>:f     r2.0<1;1,0>:f     2.0:f               {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r9.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r10.0<1>:ud   r48.0<1;1,0>:ud   31:w              
        mov (8|M0)               r7.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M8)               r7.8<1>:hf    r3.0<1;1,0>:f                   
        mov (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r10.0<1;0>:ud     r4.7<0>:ud       {I@2}
        mov (16|M0)              r20.0<1>:ud   r7.0<1;1,0>:uw                   {A@1}
        add3 (8|M8)              r17.1<2>:ud   r19.0<1;0>:ud     r11.0<1;0>:ud     r4.7<0>:ud       {I@3}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                  
(W)     mov (8|M0)               r127.0<1>:f   r42.0<1;1,0>:f                   {Compacted}
        send.ugm (16|M0)         null     r15     r20:2   0x0            0x08000B84           {A@1,$7} // wr:4+2, rd:0; store.ugm.d16u32.a64
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2576:
(W)     mov (16|M0)              null<1>:ud    0x3C6B39A2:ud                             
(W)     mov (16|M0)              null<1>:ud    0x8DEF4195:ud                             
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
