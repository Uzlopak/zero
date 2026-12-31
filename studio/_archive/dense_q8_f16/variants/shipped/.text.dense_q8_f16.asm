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
(W)     mov (8|M0)               r87.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     shr (1|M0)               r88.4<1>:ud   r5.3<0;1,0>:ud    5:w               {A@1}
(W)     mov (1|M0)               r88.3<1>:d    r87.8<0;1,0>:ub                  {I@3}
(W)     shl (1|M0)               r88.0<1>:d    r87.6<0;1,0>:d    3:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r88.4<0;1,0>:ud   r88.3<0;1,0>:ud  {I@2}
(W)     shl (1|M0)               r88.2<1>:d    r87.1<0;1,0>:d    4:w              
        sync.nop                             null                             {Compacted,$0.dst}
(W)     add (1|M0)               r2.0<1>:d     r5.2<0;1,0>:d     -r88.0<0;1,0>:d  {Compacted,I@3}
(W)     add (1|M0)               r88.1<1>:d    r88.2<0;1,0>:d    8:w               {I@2}
(W)     sel (1|M0)    (lt)f0.0   r88.5<1>:ud   r2.0<0;1,0>:ud    0x8:uw              {I@2}
(f0.0)  goto (8|M0)                          L712                  L712                
L440:
        mov (8|M0)               r23.0<1>:d    0:w                              
        mov (8|M0)               r24.0<1>:d    0:w                              
        mov (8|M0)               r25.0<1>:d    0:w                              
        mov (8|M0)               r26.0<1>:d    0:w                              
        mov (8|M0)               r27.0<1>:d    0:w                              
        mov (8|M0)               r28.0<1>:d    0:w                              
        mov (8|M0)               r29.0<1>:d    0:w                              
        mov (8|M0)               r30.0<1>:d    0:w                              
        mov (8|M0)               r15.0<1>:d    0:w                              
        mov (8|M0)               r16.0<1>:d    0:w                              
        mov (8|M0)               r17.0<1>:d    0:w                              
        mov (8|M0)               r18.0<1>:d    0:w                              
        mov (8|M0)               r19.0<1>:d    0:w                              
        mov (8|M0)               r20.0<1>:d    0:w                              
        mov (8|M0)               r21.0<1>:d    0:w                              
        mov (8|M0)               r22.0<1>:d    0:w                              
        goto (8|M0)                          L712                  L5064                
L712:
        join (8|M0)                          L5064                                
L728:
        mov (8|M0)               r3.0<1>:w     0x76543210:v                               {$1.dst}
(W)     add3 (1|M0)              r5.0<1>:d     r88.0<0;0>:d      r88.5<0;0>:d      -1:w              
        mov (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:w                    {I@2}
(W)     add (1|M0)               r2.0<1>:d     r5.4<0;1,0>:d     -1:w               {Compacted}
        add (8|M0)               r7.0<1>:d     r88.2<0;1,0>:d    acc0.0<1;1,0>:d 
        add3 (8|M0)              r9.0<1>:d     r88.2<0;0>:d      acc0.0<1;0>:d     8:w              
        add (8|M0)               r4.0<1>:d     r88.0<0;1,0>:d    acc0.0<1;1,0>:d 
(W)     shr (1|M0)               r5.1<1>:ud    r5.3<0;1,0>:ud    1:w              
        sel (8|M0)    (lt)f0.0   r11.0<1>:ud   r4.0<1;1,0>:ud    r5.0<0;1,0>:ud   {Compacted,I@2}
(W)     shr (1|M0)               r3.0<1>:ud    r5.3<0;1,0>:ud    2:w              
        sel (8|M0)    (lt)f0.0   r8.0<1>:ud    r7.0<1;1,0>:ud    r2.0<0;1,0>:ud   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r11.0<1;1,0>:d    r5.2<0;1,0>:uw   {Compacted,I@3}
        sel (8|M0)    (lt)f0.0   r10.0<1>:ud   r9.0<1;1,0>:ud    r2.0<0;1,0>:ud   {Compacted}
        mach (8|M0)              r11.0<1>:d    r11.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r3.0<0;1,0>:uw   {Compacted,I@4}
        mach (8|M0)              r7.0<1>:d     r8.0<1;1,0>:d     r3.0<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r88.8<0;1,0>:uw  {Compacted}
        mach (8|M0)              r114.0<1>:d   r8.0<1;1,0>:d     r88.4<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    r3.0<0;1,0>:uw   {Compacted,I@6}
(W)     shl (1|M0)               r6.5<1>:d     r88.3<0;1,0>:d    4:w              
        mach (8|M0)              r2.0<1>:d     r10.0<1;1,0>:d    r3.0<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    r88.8<0;1,0>:uw  {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        shl (8|M0)               r115.0<1>:d   r7.0<1;1,0>:d     2:w               {Compacted,I@7}
        add (8|M0)               r104.0<1>:d   r11.0<1;1,0>:d    r6.5<0;1,0>:d    {Compacted,I@4}
        shl (8|M0)               r113.0<1>:d   r2.0<1;1,0>:d     2:w               {Compacted,I@4}
        mach (8|M0)              r112.0<1>:d   r10.0<1;1,0>:d    r88.4<0;1,0>:d   {Compacted}
(W)     mov (1|M0)               r6.5<1>:d     r88.3<0;1,0>:d                  
L1152:
(W)     mov (1|M0)               a0.2<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r104.0<0;1,0>:d   2:w               {Compacted,I@5}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r9.0<1>:d     r104.1<0;1,0>:d   2:w               {Compacted}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.2        0x2220D500           {ExBSO,A@3,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.2]
(W)     mov (1|M0)               r5.0<1>:f     r2.0<0;1,0>:f                    {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r10      r9      null:0  a0.2        0x2220D500           {ExBSO,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r7       r5      null:0  a0.0        0x2220D500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     shl (1|M0)               r2.0<1>:d     r104.2<0;1,0>:d   2:w               {Compacted,$3.src}
(W)     mov (1|M0)               r12.0<1>:f    r9.0<0;1,0>:f                    {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r47      r2      null:0  a0.2        0x2220D500           {ExBSO,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.2]
(W)     mov (1|M0)               r5.0<1>:f     r2.0<0;1,0>:f                    {Compacted,$5.src}
        sync.nop                             null                             {Compacted,$6.src}
(W)     shl (1|M0)               r2.0<1>:d     r104.4<0;1,0>:d   2:w               {Compacted,F@1}
(W)     send.ugm (1|M0)          r13      r12     null:0  a0.0        0x2220D500           {ExBSO,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r49      r5      null:0  a0.0        0x2220D500           {ExBSO,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (1|M0)               r5.0<1>:f     r2.0<0;1,0>:f                    {Compacted,I@1}
(W)     add (1|M0)               r6.6<1>:d     r6.5<0;1,0>:d     8:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r6.6<0;1,0>:ud    r88.4<0;1,0>:ud  {I@1}
        mov (8|M0)               r15.0<1>:f    r3.0<1;1,0>:f                    {Compacted,$3.dst}
(W)     shl (1|M0)               r3.0<1>:d     r104.3<0;1,0>:d   2:w               {Compacted,F@1}
        mov (8|M0)               r23.0<1>:f    r4.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r4.0<1>:f     r3.0<0;1,0>:f                    {Compacted,I@1}
        mov (8|M0)               r16.0<1>:f    r10.0<1;1,0>:f                   {Compacted,$4.dst}
(W)     send.ugm (1|M0)          r9       r3      null:0  a0.2        0x2220D500           {ExBSO,A@1,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.2]
        mov (8|M0)               r31.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$5.dst}
        mov (8|M0)               r39.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
(W)     send.ugm (1|M0)          r7       r4      null:0  a0.0        0x2220D500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mov (8|M0)               r24.0<1>:f    r11.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
(W)     send.ugm (1|M0)          r11      r2      null:0  a0.2        0x2220D500           {ExBSO,A@1,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.2]
(W)     shl (1|M0)               r3.0<1>:d     r104.5<0;1,0>:d   2:w               {Compacted,$9.src}
(W)     shl (1|M0)               r2.0<1>:d     r104.6<0;1,0>:d   2:w               {Compacted,$11.src}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (1|M0)               r4.0<1>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
        mov (8|M0)               r32.0<1>:f    r13.0<1;1,0>:f                   {Compacted,$7.dst}
        mov (8|M0)               r40.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r13      r5      null:0  a0.0        0x2220D500           {ExBSO,A@1,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (1|M0)               r5.0<1>:f     r2.0<0;1,0>:f                    {Compacted,I@1}
        mov (8|M0)               r17.0<1>:f    r47.0<1;1,0>:f                   {Compacted,$6.dst}
        mov (8|M0)               r25.0<1>:f    r48.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r33.0<1>:f    r49.0<1;1,0>:f                   {Compacted,$8.dst}
        mov (8|M0)               r41.0<1>:f    r50.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r18.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$9.dst}
        mov (8|M0)               r26.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r9       r3      null:0  a0.2        0x2220D500           {ExBSO,A@1,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.2]
        mov (8|M0)               r34.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$10.dst}
        mov (8|M0)               r42.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
(W)     send.ugm (1|M0)          r7       r4      null:0  a0.0        0x2220D500           {ExBSO,A@1,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mov (8|M0)               r19.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$11.dst}
        mov (8|M0)               r27.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r11      r2      null:0  a0.2        0x2220D500           {ExBSO,A@1,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.2]
(W)     shl (1|M0)               r3.0<1>:d     r104.7<0;1,0>:d   2:w               {Compacted,$13.src}
(W)     shl (1|M0)               r2.0<1>:d     r6.5<0;1,0>:d     5:w               {Compacted,$15.src}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (1|M0)               r4.0<1>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
        mov (8|M0)               r35.0<1>:f    r13.0<1;1,0>:f                   {Compacted,$12.dst}
        mov (8|M0)               r43.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r13      r5      null:0  a0.0        0x2220D500           {ExBSO,A@1,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mov (8|M0)               r20.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$13.dst}
        mov (8|M0)               r28.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r9       r3      null:0  a0.2        0x2220D500           {ExBSO,A@1,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.2]
        mov (8|M0)               r36.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$14.dst}
        mov (8|M0)               r44.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
(W)     send.ugm (1|M0)          r7       r4      null:0  a0.0        0x2220D500           {ExBSO,A@1,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.2<1>:ud    r6.2<0;1,0>:d                    {A@1}
        mov (8|M0)               r21.0<1>:f    r11.0<1;1,0>:f                   {Compacted,$15.dst}
        add (8|M0)               r11.0<1>:d    r2.0<0;1,0>:d     r115.0<1;1,0>:d  {Compacted,A@1}
        mov (8|M0)               r29.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r47      r11     null:0  a0.2        0x22804500           {ExBSO,$4} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
        add (8|M0)               acc0.0<1>:d   r114.0<1;1,0>:d   r6.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r12.0<1>:d    acc0.0<1;1,0>:d   1:w               {F@1}
        add (8|M0)               r4.0<1>:d     r2.0<0;1,0>:d     r113.0<1;1,0>:d  {Compacted,$3.src}
        add (8|M0)               r12.0<1>:d    r5.7<0;1,0>:d     r12.0<1;1,0>:d   {Compacted,I@2}
        send.ugm (8|M0)          r55      r4      null:0  a0.2        0x22804500           {ExBSO,A@2,$5} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
        sync.nop                             null                             {Compacted,$2.src}
        send.ugm (8|M0)          r3       r12     null:0  a0.0        0x22100B00           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r37.0<1>:f    r13.0<1;1,0>:f                   {Compacted,$0.dst}
        mov (8|M0)               r45.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r22.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$2.dst}
        mov (8|M0)               r30.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r38.0<1>:f    r7.0<1;1,0>:f                    {Compacted,$3.dst}
        add (8|M0)               acc0.0<1>:d   r112.0<1;1,0>:d   r6.5<0;1,0>:d   
        mov (8|M0)               r46.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
        shl (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   1:w               {F@2}
        add (8|M0)               r7.0<1>:d     r5.7<0;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@1}
        mov (8|M0)               r9.0<4>:ub    r47.1<4;1,0>:ub                  {$4.dst}
        mov (8|M0)               r2.0<4>:ub    r47.3<4;1,0>:ub                 
        send.ugm (8|M0)          r8       r7      null:0  a0.0        0x22100B00           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r11.0<4>:ub   r47.2<4;1,0>:ub                 
        mov (8|M0)               r4.0<4>:ub    r48.1<4;1,0>:ub                  {$5.src}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:b                    {I@4}
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r12.0<2>:hf   r2.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r7.0<4>:ub    r48.2<4;1,0>:ub                  {$7.src}
        mov (8|M0)               r9.0<4>:ub    r48.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r2.0<4>:ub    r49.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r63.0<2>:hf   r47.0<4;1,0>:b                  
        mov (8|M0)               r64.0<2>:hf   r11.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r13.0<2>:hf   r4.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r66.0<2>:hf   r7.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r63.1<2>:uw   r10.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r11.0<2>:hf   r2.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r4.0<4>:ub    r49.3<4;1,0>:ub                  {F@3}
        mov (8|M0)               r7.0<4>:ub    r50.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r2.0<4>:ub    r50.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r65.0<2>:hf   r48.0<4;1,0>:b                  
        mov (8|M0)               r67.0<2>:hf   r49.0<4;1,0>:b                  
        mov (8|M0)               r64.1<2>:uw   r12.0<2;1,0>:uw                 
        mov (8|M0)               r9.0<2>:hf    r7.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r66.1<2>:uw   r10.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r65.1<2>:uw   r13.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r67.1<2>:uw   r11.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r12.0<4>:ub   r49.2<4;1,0>:ub                 
        mov (8|M0)               r10.0<4>:ub   r50.2<4;1,0>:ub                 
        mov (8|M0)               r13.0<2>:hf   r4.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r11.0<2>:hf   r2.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r69.0<2>:hf   r50.0<4;1,0>:b                  
        mov (8|M0)               r68.0<2>:hf   r12.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r70.0<2>:hf   r10.0<4;1,0>:b                   {I@1}
        mov (8|M0)               r69.1<2>:uw   r9.0<2;1,0>:uw                   {A@3}
        mov (8|M0)               r68.1<2>:uw   r13.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r70.1<2>:uw   r11.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r7.0<4>:ub    r51.3<4;1,0>:ub                 
        sync.nop                             null                             {Compacted,A@2}
        dpas.8x8 (8|M0)          r79:f         null:f            r63:hf            r15.0:hf         {$8}
        mov (8|M0)               r4.0<4>:ub    r51.1<4;1,0>:ub                 
        mov (8|M0)               r2.0<4>:ub    r52.1<4;1,0>:ub                 
        mov (8|M0)               r13.0<4>:ub   r51.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<2>:hf    r7.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r12.0<2>:hf   r4.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r7.0<4>:ub    r53.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r4.0<4>:ub    r52.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r71.0<2>:hf   r51.0<4;1,0>:b                  
        mov (8|M0)               r11.0<4>:ub   r52.2<4;1,0>:ub                 
        mov (8|M0)               r10.0<2>:hf   r2.0<4;1,0>:b                    {I@5}
        mov (8|M0)               r72.0<2>:hf   r13.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r71.1<2>:uw   r12.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r2.0<4>:ub    r53.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r72.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r12.0<2>:hf   r4.0<4;1,0>:b                    {A@3}
        mov (8|M0)               r9.0<2>:hf    r7.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r4.0<4>:ub    r54.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r7.0<4>:ub    r54.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r73.0<2>:hf   r52.0<4;1,0>:b                  
        mov (8|M0)               r75.0<2>:hf   r53.0<4;1,0>:b                  
        mov (8|M0)               r74.0<2>:hf   r11.0<4;1,0>:b                  
        mov (8|M0)               r13.0<4>:ub   r53.2<4;1,0>:ub                 
        mov (8|M0)               r73.1<2>:uw   r10.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r75.1<2>:uw   r9.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r74.1<2>:uw   r12.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r11.0<2>:hf   r4.0<4;1,0>:b                    {I@6}
        mov (8|M0)               r10.0<2>:hf   r2.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r9.0<2>:hf    r7.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r12.0<4>:ub   r54.2<4;1,0>:ub                 
        mov (8|M0)               r77.0<2>:hf   r54.0<4;1,0>:b                  
        mov (8|M0)               r76.0<2>:hf   r13.0<4;1,0>:b                  
        mov (8|M0)               r77.1<2>:uw   r11.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r78.0<2>:hf   r12.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r76.1<2>:uw   r10.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r78.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r2.0<1>:uw    r3.0<2;1,0>:uw                   {$6.dst}
        sync.nop                             null                             {Compacted,A@2}
        dpas.8x8 (8|M0)          r79:f         r79:f             r71:hf            r23.0:hf         {$8}
        mov (8|M0)               r7.0<4>:ub    r55.1<4;1,0>:ub                  {$5.dst}
        mov (8|M0)               r11.0<4>:ub   r56.1<4;1,0>:ub                 
        mov (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:hf                   {I@3}
        mov (8|M0)               r3.0<2>:hf    r7.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r2.0<4>:ub    r55.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r47.0<2>:hf   r55.0<4;1,0>:b                  
        mov (8|M0)               r9.0<4>:ub    r55.3<4;1,0>:ub                 
        mov (8|M0)               r47.1<2>:uw   r3.0<2;1,0>:uw                   {A@1}
        mov (8|M0)               r48.0<2>:hf   r2.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r3.0<4>:ub    r56.3<4;1,0>:ub                 
        dpas.8x8 (8|M0)          r79:f         r79:f             r63:hf            r31.0:hf         {$8}
        mov (8|M0)               r2.0<4>:ub    r57.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r49.0<2>:hf   r56.0<4;1,0>:b                  
        mov (8|M0)               r12.0<4>:ub   r56.2<4;1,0>:ub                 
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:b                    {I@5}
        mov (8|M0)               r7.0<2>:hf    r3.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r9.0<2>:hf    r2.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r3.0<4>:ub    r58.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r2.0<4>:ub    r58.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r51.0<2>:hf   r57.0<4;1,0>:b                  
        mov (8|M0)               r50.0<2>:hf   r12.0<4;1,0>:b                   {I@3}
        dpas.8x8 (8|M0)          r79:f         r79:f             r71:hf            r39.0:hf         {$8}
        mov (8|M0)               r48.1<2>:uw   r10.0<2;1,0>:uw                 
        mov (8|M0)               r51.1<2>:uw   r9.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r50.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r12.0<4>:ub   r58.2<4;1,0>:ub                 
        mov (8|M0)               r10.0<4>:ub   r57.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<2>:hf    r2.0<4;1,0>:b                    {A@4}
        mov (8|M0)               r7.0<2>:hf    r3.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r53.0<2>:hf   r58.0<4;1,0>:b                  
        mov (8|M0)               r54.0<2>:hf   r12.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r52.0<2>:hf   r10.0<4;1,0>:b                   {I@1}
        mad (8|M0)               r108.0<1>:f   r108.0<1;0>:f     acc0.0<1;0>:f     r79.0<1>:f       {Compacted,$8.dst}
        mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     acc0.0<1;0>:f     r80.0<1>:f       {Compacted}
        mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     acc0.0<1;0>:f     r81.0<1>:f       {Compacted}
        mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     acc0.0<1;0>:f     r82.0<1>:f       {Compacted}
        mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      acc0.0<1;0>:f     r83.0<1>:f       {Compacted}
        mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      acc0.0<1;0>:f     r84.0<1>:f       {Compacted}
        mad (8|M0)               r97.0<1>:f    r97.0<1;0>:f      acc0.0<1;0>:f     r85.0<1>:f       {Compacted}
        mad (8|M0)               r96.0<1>:f    r96.0<1;0>:f      acc0.0<1;0>:f     r86.0<1>:f       {Compacted}
        mov (8|M0)               r4.0<2>:hf    r11.0<4;1,0>:b                  
        mov (8|M0)               r53.1<2>:uw   r7.0<2;1,0>:uw                  
        mov (8|M0)               r49.1<2>:uw   r4.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r4.0<4>:ub    r57.3<4;1,0>:ub                 
        mov (8|M0)               r54.1<2>:uw   r9.0<2;1,0>:uw                  
        mov (8|M0)               r11.0<2>:hf   r4.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r3.0<4>:ub    r59.3<4;1,0>:ub                 
        mov (8|M0)               r52.1<2>:uw   r11.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r4.0<4>:ub    r59.1<4;1,0>:ub                 
        sync.nop                             null                             {Compacted,I@2}
        dpas.8x8 (8|M0)          r71:f         null:f            r47:hf            r15.0:hf         {$9}
        mov (8|M0)               r2.0<4>:ub    r60.1<4;1,0>:ub                 
        mov (8|M0)               r11.0<4>:ub   r59.2<4;1,0>:ub                 
        mov (8|M0)               r7.0<2>:hf    r3.0<4;1,0>:b                   
        mov (8|M0)               r10.0<2>:hf   r4.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r3.0<4>:ub    r61.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r4.0<4>:ub    r60.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r63.0<2>:hf   r59.0<4;1,0>:b                  
        mov (8|M0)               r12.0<4>:ub   r60.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<2>:hf    r2.0<4;1,0>:b                    {I@5}
        mov (8|M0)               r64.0<2>:hf   r11.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r63.1<2>:uw   r10.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r2.0<4>:ub    r61.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r64.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r10.0<2>:hf   r4.0<4;1,0>:b                    {A@3}
        mov (8|M0)               r7.0<2>:hf    r3.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r4.0<4>:ub    r62.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r3.0<4>:ub    r62.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r65.0<2>:hf   r60.0<4;1,0>:b                  
        mov (8|M0)               r67.0<2>:hf   r61.0<4;1,0>:b                  
        mov (8|M0)               r66.0<2>:hf   r12.0<4;1,0>:b                  
        mov (8|M0)               r11.0<4>:ub   r61.2<4;1,0>:ub                 
        mov (8|M0)               r65.1<2>:uw   r9.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r67.1<2>:uw   r7.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r66.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r12.0<4>:ub   r62.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<2>:hf    r2.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r7.0<2>:hf    r3.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r10.0<2>:hf   r4.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r69.0<2>:hf   r62.0<4;1,0>:b                  
        mov (8|M0)               r68.0<2>:hf   r11.0<4;1,0>:b                  
        mov (8|M0)               r70.0<2>:hf   r12.0<4;1,0>:b                   {I@1}
        mov (8|M0)               r69.1<2>:uw   r10.0<2;1,0>:uw                  {A@3}
        mov (8|M0)               r68.1<2>:uw   r9.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r70.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r2.0<1>:uw    r8.0<2;1,0>:uw                   {$7.dst}
        sync.nop                             null                             {Compacted,A@2}
        dpas.8x8 (8|M0)          r71:f         r71:f             r63:hf            r23.0:hf         {$9}
        mov (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:hf                   {I@1}
        dpas.8x8 (8|M0)          r71:f         r71:f             r47:hf            r31.0:hf         {$9}
        dpas.8x8 (8|M0)          r71:f         r71:f             r63:hf            r39.0:hf         {$9}
        mad (8|M0)               r103.0<1>:f   r103.0<1;0>:f     acc0.0<1;0>:f     r71.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      acc0.0<1;0>:f     r72.0<1>:f       {Compacted}
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      acc0.0<1;0>:f     r73.0<1>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      acc0.0<1;0>:f     r74.0<1>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      acc0.0<1;0>:f     r75.0<1>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc0.0<1;0>:f     r76.0<1>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r77.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc0.0<1;0>:f     r78.0<1>:f       {Compacted}
(~f1.1) goto (8|M0)                          L4856                  L4856                
L4816:
        add (8|M0)               r104.0<1>:d   r104.0<1;1,0>:d   128:w               {Compacted}
(W)     mov (1|M0)               r6.5<1>:d     r6.6<0;1,0>:d                   
(W)     jmpi                                 L1152                                
L4856:
        join (8|M0)                          L5064                                
L4872:
        mov (8|M0)               r23.0<1>:ud   r108.0<1;1,0>:ud                
        mov (8|M0)               r24.0<1>:ud   r102.0<1;1,0>:ud                
        mov (8|M0)               r25.0<1>:ud   r101.0<1;1,0>:ud                
        mov (8|M0)               r26.0<1>:ud   r100.0<1;1,0>:ud                
        mov (8|M0)               r27.0<1>:ud   r99.0<1;1,0>:ud                 
        mov (8|M0)               r28.0<1>:ud   r98.0<1;1,0>:ud                 
        mov (8|M0)               r29.0<1>:ud   r97.0<1;1,0>:ud                 
        mov (8|M0)               r30.0<1>:ud   r96.0<1;1,0>:ud                 
        mov (8|M0)               r15.0<1>:f    r103.0<1;1,0>:f                  {Compacted,F@7}
        mov (8|M0)               r16.0<1>:f    r95.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r17.0<1>:f    r94.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r18.0<1>:f    r93.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r19.0<1>:f    r92.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r20.0<1>:f    r91.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r21.0<1>:f    r90.0<1;1,0>:f                   {Compacted,F@7}
        mov (8|M0)               r22.0<1>:f    r89.0<1;1,0>:f                   {Compacted,F@7}
L5064:
        join (8|M0)                          L5080                                
L5080:
(W)     shl (1|M0)               r2.0<1>:d     r88.3<0;1,0>:d    9:w               {Compacted}
        mov (8|M0)               r4.0<1>:f     r23.0<1;1,0>:f                   {Compacted,I@7}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     268435456:d               {I@1}
        mov (8|M0)               r7.0<1>:f     r24.0<1;1,0>:f                   {Compacted}
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x0200B704           {A@1,$10} // wr:1+1, rd:0; store.slm.d64x4t.a32
        mov (8|M0)               r9.0<1>:f     r25.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r11.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r13.0<1>:f    r27.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r5.0<1>:d     r2.0<0;1,0>:d     268435488:d              
(W)     or (1|M0)                r8.0<1>:d     r2.0<0;1,0>:d     268435520:d              
(W)     or (1|M0)                r10.0<1>:d    r2.0<0;1,0>:d     268435552:d              
(W)     or (1|M0)                r12.0<1>:d    r2.0<0;1,0>:d     268435584:d              
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     268435616:d               {$10.src}
        mov (8|M0)               r4.0<1>:f     r28.0<1;1,0>:f                   {Compacted}
(W)     send.slm (1|M0)          null     r5      r7:1    0x0            0x0200B704           {A@5,$11} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r8      r9:1    0x0            0x0200B704           {A@4,$12} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r10     r11:1   0x0            0x0200B704           {A@3,$13} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r12     r13:1   0x0            0x0200B704           {A@2,$14} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x0200B704           {A@1,$15} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     or (1|M0)                r5.0<1>:d     r2.0<0;1,0>:d     268435648:d               {$11.src}
        mov (8|M0)               r7.0<1>:f     r29.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r8.0<1>:d     r2.0<0;1,0>:d     268435680:d               {$12.src}
        mov (8|M0)               r9.0<1>:f     r30.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r10.0<1>:d    r2.0<0;1,0>:d     268435712:d               {$13.src}
        mov (8|M0)               r11.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r12.0<1>:d    r2.0<0;1,0>:d     268435744:d               {$14.src}
        mov (8|M0)               r13.0<1>:f    r16.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     268435776:d               {$15.src}
        mov (8|M0)               r4.0<1>:f     r17.0<1;1,0>:f                   {Compacted}
(W)     send.slm (1|M0)          null     r5      r7:1    0x0            0x0200B704           {A@5,$0} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r8      r9:1    0x0            0x0200B704           {A@4,$1} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r10     r11:1   0x0            0x0200B704           {A@3,$2} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r12     r13:1   0x0            0x0200B704           {A@2,$3} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x0200B704           {A@1,$4} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     or (1|M0)                r5.0<1>:d     r2.0<0;1,0>:d     268435808:d               {$0.src}
        mov (8|M0)               r7.0<1>:f     r18.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r8.0<1>:d     r2.0<0;1,0>:d     268435840:d               {$1.src}
        mov (8|M0)               r9.0<1>:f     r19.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r10.0<1>:d    r2.0<0;1,0>:d     268435872:d               {$2.src}
        mov (8|M0)               r11.0<1>:f    r20.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r12.0<1>:d    r2.0<0;1,0>:d     268435904:d               {$3.src}
        mov (8|M0)               r13.0<1>:f    r21.0<1;1,0>:f                   {Compacted}
(W)     or (1|M0)                r3.0<1>:d     r2.0<0;1,0>:d     268435936:d               {$4.src}
        mov (8|M0)               r4.0<1>:f     r22.0<1;1,0>:f                   {Compacted}
(W)     send.slm (1|M0)          null     r5      r7:1    0x0            0x0200B704           {A@5,$5} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r8      r9:1    0x0            0x0200B704           {A@4,$6} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r10     r11:1   0x0            0x0200B704           {A@3,$7} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r12     r13:1   0x0            0x0200B704           {A@2,$8} // wr:1+1, rd:0; store.slm.d64x4t.a32
(W)     send.slm (1|M0)          null     r3      r4:1    0x0            0x0200B704           {A@1,$9} // wr:1+1, rd:0; store.slm.d64x4t.a32
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r7       r87     null:0  0x0            0x0210001F           {$10} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r14.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r14.10<1>:ub  r87.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r7.0<1;1,0>:ud                   {$10.dst}
(W)     send.gtwy (1|M0)         null     r14     null:0  0x0            0x02000004           {A@2,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        shr (8|M0)               r8.0<1>:ud    r1.0<1;1,0>:uw    3:w               {$6.src}
        and (8|M0)               r110.0<1>:d   r1.0<1;1,0>:uw    7:w              
        add (8|M0)               r109.0<1>:d   r88.0<0;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@2}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r8.0<1;1,0>:ud    r88.5<0;1,0>:ud 
(W)     mul (8|M0)               acc0.0<1>:d   r109.0<1;1,0>:d   r5.8<0;1,0>:uw   {Compacted,I@2}
        mach (8|M0)              r109.0<1>:d   r109.0<1;1,0>:d   r5.4<0;1,0>:d    {Compacted}
        shl (8|M0)               r105.0<1>:d   r1.0<1;1,0>:uw    2:w              
(W)     mov (1|M0)               r88.3<1>:f    0xB5BFBE8E:f                              
(W)     mov (1|M0)               r88.0<1>:f    0xBF317200:f                              
        add (8|M0)               r111.0<1>:d   r109.0<1;1,0>:d   r88.2<0;1,0>:d   {Compacted,I@2}
(~f0.0) goto (8|M0)                          L7032                  L7032                
L5976:
        or (8|M0)                r2.0<1>:d     r105.0<1;1,0>:d   268435456:d               {I@3}
        add (8|M0)               r4.0<1>:d     r105.0<1;1,0>:d   268435968:d               {$9.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r7       r4      null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r8.0<1>:d     r105.0<1;1,0>:d   268436480:d              
        add (8|M0)               r10.0<1>:d    r105.0<1;1,0>:d   268436992:d               {$7.src}
        send.slm (8|M0)          r9       r8      null:0  0x0            0x02100500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r11      r10     null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r13.0<1>:d    r105.0<1;1,0>:d   268437504:d               {$8.src}
        add (8|M0)               r15.0<1>:d    r105.0<1;1,0>:d   268438016:d              
        sync.nop                             null                             {Compacted,$11.src}
        send.slm (8|M0)          r14      r13     null:0  0x0            0x02100500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r2       r15     null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r16.0<1>:d    r105.0<1;1,0>:d   268438528:d              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r4       r16     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r17.0<1>:d    r105.0<1;1,0>:d   268439040:d              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r8       r17     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$0.dst}
        or (8|M0)                r117.0<1>:d   r88.2<0;1,0>:d    r110.0<1;1,0>:d  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$1.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r117.0<1;1,0>:ud  r5.5<0;1,0>:ud   {I@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$2.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$3.dst}
        mul (8|M0)               r107.0<1>:f   acc0.0<1;1,0>:f   r5.6<0;1,0>:f    {Compacted}
(~f1.0) goto (8|M0)                          L6808                  L6808                
L6376:
        mul (8|M0)               acc0.0<1>:f   r107.0<1;1,0>:f   -1.442695e+00:f               {F@1}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r107.0<1;1,0>:f   105.0:f              
        rndz (8|M0)              r3.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r107.0<1;1,0>:f   -105.0:f              
        mad (8|M0)               acc0.0<1>:f   -r107.0<1;0>:f    r3.0<1;0>:f       r88.0<0>:f       {Compacted,F@2}
        math.exp (8|M0)          r8.0<1>:f     r3.0<1;1,0>:f                    {$4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r88.3<0>:f       {Compacted}
(W)     mov (1|M0)               r5.0<1>:f     0x4F800000:f                               {Compacted}
        mul (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
(W)     mov (1|M0)               r6.10<1>:hf   0x1:hf                             
        math.exp (8|M0)          r9.0<1>:f     r7.0<1;1,0>:f                    {@2,$5}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,$4.dst}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f0.1)  mov (8|M0)               r8.0<1>:f     1.0:f                              
(~f1.1) sel (8|M0)               r10.0<1>:f    r8.0<1;1,0>:f     inf:f               {F@1}
        and (8|M0)    (eq)f0.1   r2.0<1>:d     r10.0<1;1,0>:d    2139095040:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r4.0<1>:f     r5.0<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<1;1,0>:d     0:w               {F@1}
(f1.0)  mov (8|M0)               r4.0<1>:f     0x2F800000:f                              
        and (8|M0)    (eq)f1.0   null<1>:d     r10.0<1;1,0>:d    8388607:d               {F@1}
(f0.1)  sel (8|M0)               r7.0<1>:uw    r6.10<0;1,0>:uw   0x0:uw             
        mul (8|M0)               r3.0<1>:f     r10.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r6.10<0;1,0>:uw   0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {$6}
        or (8|M0)     (ne)f0.1   null<1>:uw    r7.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r107.0<1;1,0>:f  {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r107.0<1;1,0>:f   r10.0<1;1,0>:f   {I@1}
(~f1.1) sel (8|M0)               r107.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L6808:
        join (8|M0)                          L7032                                
L6824:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r88.1<0;1,0>:ud   r5.4<0;1,0>:ud  
(W)     mov (1|M0)               r5.0<1>:f     r111.0<0;1,0>:f                  {Compacted}
(f0.1)  goto (8|M0)                          L6920                  L6920                
L6864:
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r2      r107:1  a0.0        0x2200B704           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
        goto (8|M0)                          L6920                  L7032                
L6920:
        join (8|M0)                          L7032                                
L6936:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r117.0<1;1,0>:ud  r5.4<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L7032                  L7032                
L6968:
        add (8|M0)               acc0.0<1>:d   r111.0<1;1,0>:d   r110.0<1;1,0>:d 
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$10.src}
        send.ugm (8|M0)          null     r2      r107:1  a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7032:
        join (8|M0)                          L7048                                
L7048:
(~f0.0) goto (8|M0)                          L8152                  L8152                
L7064:
        sync.nop                             null                             {Compacted,$12.src}
        add (8|M0)               r2.0<1>:d     r105.0<1;1,0>:d   268435712:d               {$10.src}
        add (8|M0)               r4.0<1>:d     r105.0<1;1,0>:d   268436224:d               {$9.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r7       r4      null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r8.0<1>:d     r105.0<1;1,0>:d   268436736:d              
        add (8|M0)               r10.0<1>:d    r105.0<1;1,0>:d   268437248:d               {$7.src}
        send.slm (8|M0)          r9       r8      null:0  0x0            0x02100500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r11      r10     null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r13.0<1>:d    r105.0<1;1,0>:d   268437760:d               {$8.src}
        add (8|M0)               r15.0<1>:d    r105.0<1;1,0>:d   268438272:d              
        sync.nop                             null                             {Compacted,$11.src}
        send.slm (8|M0)          r14      r13     null:0  0x0            0x02100500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$14.dst}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r2       r15     null:0  0x0            0x02100500           {$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r16.0<1>:d    r105.0<1;1,0>:d   268438784:d              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r4       r16     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r17.0<1>:d    r105.0<1;1,0>:d   268439296:d              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r8       r17     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,$1.dst}
        or (8|M0)                r116.0<1>:d   r88.1<0;1,0>:d    r110.0<1;1,0>:d  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$2.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r116.0<1;1,0>:ud  r5.5<0;1,0>:ud   {I@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,$3.dst}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$4.dst}
        mul (8|M0)               r106.0<1>:f   acc0.0<1;1,0>:f   r5.6<0;1,0>:f    {Compacted}
(~f1.0) goto (8|M0)                          L7904                  L7904                
L7472:
        mul (8|M0)               acc0.0<1>:f   r106.0<1;1,0>:f   -1.442695e+00:f               {F@1}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r106.0<1;1,0>:f   105.0:f              
        rndz (8|M0)              r3.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:f     r106.0<1;1,0>:f   -105.0:f              
        mad (8|M0)               acc0.0<1>:f   -r106.0<1;0>:f    r3.0<1;0>:f       r88.0<0>:f       {Compacted,F@2}
        math.exp (8|M0)          r8.0<1>:f     r3.0<1;1,0>:f                    {$5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r3.0<1;0>:f       r88.3<0>:f       {Compacted}
(W)     mov (1|M0)               r5.0<1>:f     0x4F800000:f                               {Compacted}
        mul (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
(W)     mov (1|M0)               r6.10<1>:hf   0x1:hf                             
        math.exp (8|M0)          r9.0<1>:f     r7.0<1;1,0>:f                    {@2,$6}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,$5.dst}
        add (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f0.1)  mov (8|M0)               r8.0<1>:f     1.0:f                              
(~f0.0) sel (8|M0)               r10.0<1>:f    r8.0<1;1,0>:f     inf:f               {F@1}
        and (8|M0)    (eq)f1.0   r2.0<1>:d     r10.0<1;1,0>:d    2139095040:d               {F@1}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r2.0<1;1,0>:ud    0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r4.0<1>:f     r5.0<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<1;1,0>:d     0:w               {F@1}
(f1.1)  mov (8|M0)               r4.0<1>:f     0x2F800000:f                              
        and (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    8388607:d               {F@1}
(f1.0)  sel (8|M0)               r7.0<1>:uw    r6.10<0;1,0>:uw   0x0:uw             
        mul (8|M0)               r3.0<1>:f     r10.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r6.10<0;1,0>:uw   0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r3.0<1>:f     r3.0<1;1,0>:f                    {$10}
        or (8|M0)     (ne)f1.0   null<1>:uw    r7.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r106.0<1;1,0>:f  {Compacted,$10.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     r106.0<1;1,0>:f   r10.0<1;1,0>:f   {I@1}
(~f0.1) sel (8|M0)               r106.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L7904:
        join (8|M0)                          L8152                                
L7920:
(W)     add (1|M0)               r3.0<1>:d     r88.2<0;1,0>:d    16:w               {Compacted,F@4}
        add3 (8|M0)              r2.0<1>:d     r109.0<1;0>:d     r88.2<0;0>:d      8:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r3.0<0;1,0>:ud    r5.4<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r5.0<1>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(f1.0)  goto (8|M0)                          L8040                  L8040                
L7984:
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r2      r106:1  a0.0        0x2200B704           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
        goto (8|M0)                          L8040                  L8152                
L8040:
        join (8|M0)                          L8152                                
L8056:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r116.0<1;1,0>:ud  r5.4<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L8152                  L8152                
L8088:
        add3 (8|M0)              acc0.0<1>:d   r111.0<1;0>:d     r110.0<1;0>:d     8:w              
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        send.ugm (8|M0)          null     r2      r106:1  a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8152:
        join (8|M0)                          L8168                                
L8168:
(W)     mov (8|M0)               r127.0<1>:f   r87.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L8192:
(W)     mov (16|M0)              null<1>:ud    0xE80019FE:ud                             
(W)     mov (16|M0)              null<1>:ud    0x542F13C5:ud                             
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
