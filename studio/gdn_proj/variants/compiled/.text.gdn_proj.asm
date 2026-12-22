// Variant compiled: ocloc compile of the shipped gdn_proj.cl for arl-h, then ocloc disasm. Not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r116.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r117.0<1>:d   r116.1<0;1,0>:d   5:w               {Compacted,A@1}
(W)     shl (1|M0)               r119.0<1>:d   r116.8<0;1,0>:ub  1:w              
        mov (8|M0)               r2.0<1>:w     0x76543210:v                               {$0.dst}
(W)     add (1|M0)               r3.1<1>:d     r117.0<0;1,0>:d   r119.0<0;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r120.0<1>:f   0.0:f                               {Compacted}
(W)     shl (1|M0)               r119.1<1>:d   r3.1<0;1,0>:d     8:w               {Compacted,I@1}
        mov (8|M0)               r124.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r121.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r122.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r117.1<1>:d   0:w                              
        mov (8|M0)               r118.0<1>:d   r2.0<1;1,0>:w                   
(W)     or (1|M0)                r119.2<1>:d   r119.1<0;1,0>:d   256:w               {I@3}
L232:
(W)     shl (1|M0)               r2.0<1>:d     r117.1<0;1,0>:d   4:w               {Compacted,I@3}
(W)     mov (1|M0)               a0.2<1>:ud    r2.5<0;1,0>:d                    {A@1}
        or (8|M0)                acc0.0<1>:d   r2.0<0;1,0>:d     r118.0<1;1,0>:d  {I@2}
(W)     mov (1|M0)               a0.4<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add3 (8|M0)              r8.0<1>:d     r119.1<0;0>:d     acc0.0<1;0>:d     8:w              
        add (8|M0)               r6.0<1>:d     r119.1<0;1,0>:d   acc0.0<1;1,0>:d 
        add3 (8|M0)              r9.0<1>:d     r119.2<0;0>:d     acc0.0<1;0>:d     8:w              
        shl (8|M0)               r12.0<1>:d    r8.0<1;1,0>:d     4:w               {Compacted,I@3}
        add (8|M0)               acc2.0<1>:d   r119.2<0;1,0>:d   acc0.0<1;1,0>:d 
        send.ugm (8|M0)          r22      r12     null:0  a0.2        0x22403500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        add (8|M0)               r30.0<1>:d    acc0.0<1;1,0>:d   8:w              
        shl (8|M0)               r10.0<1>:d    r6.0<1;1,0>:d     4:w               {Compacted}
        shl (8|M0)               r13.0<1>:d    r9.0<1;1,0>:d     4:w               {Compacted}
        send.ugm (8|M0)          r14      r10     null:0  a0.2        0x22403500           {ExBSO,A@2,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        send.ugm (8|M0)          r26      r13     null:0  a0.2        0x22403500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        shl (8|M0)               r11.0<1>:d    acc2.0<1;1,0>:d   4:w              
        shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    6:w               {Compacted}
        send.ugm (8|M0)          r18      r11     null:0  a0.2        0x22403500           {ExBSO,A@2,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        send.ugm (8|M0)          r42      r30     null:0  a0.4        0x22804500           {ExBSO,A@1,$5} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.4]
        shl (8|M0)               r31.0<1>:d    acc0.0<1;1,0>:d   6:w              
        add (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    32:w               {Compacted,$5.src}
        send.ugm (8|M0)          r34      r31     null:0  a0.4        0x22804500           {ExBSO,A@2,$6} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.4]
        send.ugm (8|M0)          r58      r30     null:0  a0.4        0x22804500           {ExBSO,A@1,$7} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.4]
        add (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    32:w               {Compacted,$6.src}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r50      r31     null:0  a0.4        0x22804500           {ExBSO,A@2,$8} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.4]
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     -2:w               {Compacted}
        and (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   -2:w              
        send.ugm (8|M0)          r66      r6      null:0  a0.0        0x22100B00           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          r67      r7      null:0  a0.0        0x22100B00           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     -2:w               {Compacted}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     -2:w               {Compacted}
        send.ugm (8|M0)          r68      r8      null:0  a0.0        0x22100B00           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          r69      r9      null:0  a0.0        0x22100B00           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     or (1|M0)                r5.0<1>:d     r2.0<0;1,0>:d     16:w               {Compacted}
        mov (8|M0)               r72.0<4>:ub   r23.3<4;1,0>:ub                  {$1.dst}
        mov (8|M0)               r79.0<4>:ub   r23.2<4;1,0>:ub                 
        mov (8|M0)               r78.0<1>:f    r72.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r91.0<4>:ub   r23.1<4;1,0>:ub                 
        mov (8|M0)               r70.0<4>:ub   r15.3<4;1,0>:ub                  {$2.dst}
        mov (8|M0)               r73.0<4>:ub   r27.3<4;1,0>:ub                  {$3.dst}
        mov (8|M0)               r90.0<1>:f    r79.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r75.0<4>:ub   r15.2<4;1,0>:ub                 
        mov (8|M0)               r81.0<4>:ub   r27.2<4;1,0>:ub                 
        mov (8|M0)               r74.0<1>:f    r70.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r80.0<1>:f    r73.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r71.0<4>:ub   r19.3<4;1,0>:ub                  {$4.dst}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc2.0<1>:f   r49.0<1;1,0>:f    r78.0<1;1,0>:f   {Compacted,F@4}
        mov (8|M0)               r83.0<4>:ub   r15.1<4;1,0>:ub                 
        mov (8|M0)               r95.0<4>:ub   r27.1<4;1,0>:ub                 
        mov (8|M0)               r105.0<1>:f   r91.0<4;1,0>:b                  
        mov (8|M0)               r77.0<4>:ub   r19.2<4;1,0>:ub                 
        mov (8|M0)               r82.0<1>:f    r75.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r94.0<1>:f    r81.0<4;1,0>:b                   {I@5}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc3.0<1>:f   r41.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               r80.0<1>:f    r49.0<1;1,0>:f    r80.0<1;1,0>:f   {Compacted,F@6}
        mov (8|M0)               r76.0<1>:f    r71.0<4;1,0>:b                   {I@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r90.0<1>:f      
        mov (8|M0)               r12.0<1>:f    r23.0<4;1,0>:b                  
        mov (8|M0)               r13.0<4>:ub   r22.3<4;1,0>:ub                 
        mov (8|M0)               r87.0<4>:ub   r19.1<4;1,0>:ub                 
        mov (8|M0)               r97.0<1>:f    r83.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r108.0<1>:f   r95.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r86.0<1>:f    r77.0<4;1,0>:b                   {I@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r40.0<1;0>:f      r82.0<1>:f       {F@7}
        mad (8|M0)               r106.0<1>:f   r80.0<1;0>:f      r48.0<1;0>:f      r94.0<1>:f       {Compacted,F@7}
        mul (8|M0)               r76.0<1>:f    r41.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r105.0<1>:f     
        mov (8|M0)               r112.0<1>:f   r15.0<4;1,0>:b                  
        mov (8|M0)               r113.0<4>:ub  r14.3<4;1,0>:ub                 
        mov (8|M0)               r32.0<1>:f    r27.0<4;1,0>:b                  
        mov (8|M0)               r33.0<4>:ub   r26.3<4;1,0>:ub                 
        mov (8|M0)               r79.0<4>:ub   r22.2<4;1,0>:ub                 
        mov (8|M0)               r78.0<1>:f    r13.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r100.0<1>:f   r87.0<4;1,0>:b                   {I@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r39.0<1;0>:f      r97.0<1>:f       {F@7}
        sync.nop                             null                             {Compacted,$7.src}
        mad (8|M0)               r30.0<1>:f    r106.0<1;0>:f     r47.0<1;0>:f      r108.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r98.0<1>:f    r76.0<1;0>:f      r40.0<1;0>:f      r86.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r76.0<1>:f    acc2.0<1;0>:f     r46.0<1;0>:f      r12.0<1>:f      
        mov (8|M0)               r72.0<4>:ub   r14.2<4;1,0>:ub                 
        mov (8|M0)               r8.0<1>:f     r19.0<4;1,0>:b                   {$11.src}
        mov (8|M0)               r9.0<4>:ub    r18.3<4;1,0>:ub                  {$12.src}
        mov (8|M0)               r83.0<4>:ub   r26.2<4;1,0>:ub                 
        mov (8|M0)               r95.0<4>:ub   r22.1<4;1,0>:ub                 
        mov (8|M0)               r71.0<1>:f    r113.0<4;1,0>:b                  {I@7}
        mov (8|M0)               r82.0<1>:f    r33.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r94.0<1>:f    r79.0<4;1,0>:b                   {I@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r38.0<1;0>:f      r112.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   r30.0<1;0>:f      r46.0<1;0>:f      r32.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r114.0<1>:f   r98.0<1;0>:f      r39.0<1;0>:f      r100.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r92.0<1>:f    r76.0<1;0>:f      r45.0<1;0>:f      r78.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r99.0<4>:ub   r26.1<4;1,0>:ub                 
        mov (8|M0)               r75.0<4>:ub   r18.2<4;1,0>:ub                 
        mov (8|M0)               r87.0<4>:ub   r14.1<4;1,0>:ub                 
        mov (8|M0)               r86.0<1>:f    r72.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r74.0<1>:f    r9.0<4;1,0>:b                    {I@6}
        mov (8|M0)               r109.0<1>:f   r95.0<4;1,0>:b                   {I@4}
        mad (8|M0)               r84.0<1>:f    acc3.0<1;0>:f     r37.0<1;0>:f      r71.0<1>:f       {F@7}
        mad (8|M0)               r96.0<1>:f    acc2.0<1;0>:f     r45.0<1;0>:f      r82.0<1>:f       {F@7}
        mov (8|M0)               r98.0<1>:f    r83.0<4;1,0>:b                  
        mad (8|M0)               acc3.0<1>:f   r114.0<1;0>:f     r38.0<1;0>:f      r8.0<1>:f        {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r92.0<1;0>:f      r44.0<1;0>:f      r94.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r91.0<4>:ub   r18.1<4;1,0>:ub                 
        mov (8|M0)               r33.0<4>:ub   r24.3<4;1,0>:ub                 
        mov (8|M0)               r32.0<1>:f    r22.0<4;1,0>:b                  
        mov (8|M0)               r112.0<1>:f   r99.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r90.0<1>:f    r75.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r101.0<1>:f   r87.0<4;1,0>:b                   {I@3}
        mad (8|M0)               r100.0<1>:f   r84.0<1;0>:f      r36.0<1;0>:f      r86.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r110.0<1>:f   r96.0<1;0>:f      r44.0<1;0>:f      r98.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r37.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r109.0<1>:f     
        mov (8|M0)               r77.0<4>:ub   r28.3<4;1,0>:ub                 
        mov (8|M0)               r76.0<1>:f    r26.0<4;1,0>:b                  
        mov (8|M0)               r9.0<4>:ub    r16.3<4;1,0>:ub                 
        mov (8|M0)               r95.0<4>:ub   r24.2<4;1,0>:ub                 
        mov (8|M0)               r8.0<1>:f     r14.0<4;1,0>:b                  
        mov (8|M0)               r104.0<1>:f   r91.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r94.0<1>:f    r33.0<4;1,0>:b                   {I@4}
        mad (8|M0)               r113.0<1>:f   r100.0<1;0>:f     r35.0<1;0>:f      r101.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r70.0<1>:f    r110.0<1;0>:f     r43.0<1;0>:f      r112.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r102.0<1>:f   acc3.0<1;0>:f     r36.0<1;0>:f      r90.0<1>:f      
        mad (8|M0)               r92.0<1>:f    acc2.0<1;0>:f     r42.0<1;0>:f      r32.0<1>:f      
        mov (8|M0)               r111.0<4>:ub  r24.1<4;1,0>:ub                 
        mov (8|M0)               r13.0<4>:ub   r20.3<4;1,0>:ub                 
        mov (8|M0)               r12.0<1>:f    r18.0<4;1,0>:b                  
        mov (8|M0)               r99.0<4>:ub   r28.2<4;1,0>:ub                 
        mov (8|M0)               r87.0<4>:ub   r16.2<4;1,0>:ub                 
        mov (8|M0)               r98.0<1>:f    r77.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r86.0<1>:f    r9.0<4;1,0>:b                    {I@6}
        mad (8|M0)               acc3.0<1>:f   r113.0<1;0>:f     r34.0<1;0>:f      r8.0<1>:f        {Compacted,F@7}
        mov (8|M0)               r110.0<1>:f   r95.0<4;1,0>:b                   {I@5}
        mad (8|M0)               acc2.0<1>:f   r70.0<1;0>:f      r42.0<1;0>:f      r76.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r10.0<1>:f    r102.0<1;0>:f     r35.0<1;0>:f      r104.0<1>:f      {Compacted,F@7}
        sync.nop                             null                             {Compacted,$7.dst}
        mad (8|M0)               r108.0<1>:f   r92.0<1;0>:f      r61.0<1;0>:f      r94.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r103.0<4>:ub  r16.1<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r28.1<4;1,0>:ub                  {$9.src}
        mov (8|M0)               r91.0<4>:ub   r20.2<4;1,0>:ub                 
        mov (8|M0)               r32.0<1>:f    r111.0<4;1,0>:b                  {I@7}
        mov (8|M0)               r90.0<1>:f    r13.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r114.0<1>:f   r99.0<4;1,0>:b                   {I@5}
        sync.nop                             null                             {Compacted,$8.dst}
        mad (8|M0)               r100.0<1>:f   acc3.0<1;0>:f     r53.0<1;0>:f      r86.0<1>:f       {F@7}
        mov (8|M0)               r102.0<1>:f   r87.0<4;1,0>:b                   {I@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r61.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r34.0<1;0>:f      r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r108.0<1;0>:f     r60.0<1;0>:f      r110.0<1>:f      {Compacted,F@7}
        mov (8|M0)               r107.0<4>:ub  r20.1<4;1,0>:ub                 
        mov (8|M0)               r49.0<4>:ub   r25.3<4;1,0>:ub                 
        mov (8|M0)               r48.0<1>:f    r24.0<4;1,0>:b                  
        mov (8|M0)               r8.0<1>:f     r103.0<4;1,0>:b                  {I@5}
        mov (8|M0)               r36.0<1>:f    r6.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r106.0<1>:f   r91.0<4;1,0>:b                   {I@3}
        sync.nop                             null                             {Compacted,$10.src}
        mad (8|M0)               r7.0<1>:f     r100.0<1;0>:f     r52.0<1;0>:f      r102.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r60.0<1;0>:f      r114.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r53.0<1;0>:f      r90.0<1>:f      
        mad (8|M0)               r46.0<1>:f    r13.0<1;0>:f      r59.0<1;0>:f      r32.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r41.0<4>:ub   r17.3<4;1,0>:ub                 
        mov (8|M0)               r40.0<1>:f    r16.0<4;1,0>:b                  
        mov (8|M0)               r72.0<1>:f    r28.0<4;1,0>:b                  
        mov (8|M0)               r73.0<4>:ub   r29.3<4;1,0>:ub                 
        mov (8|M0)               r12.0<1>:f    r107.0<4;1,0>:b                  {I@4}
        mov (8|M0)               r91.0<4>:ub   r25.2<4;1,0>:ub                  {F@7}
        mad (8|M0)               r37.0<1>:f    r7.0<1;0>:f       r51.0<1;0>:f      r8.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r70.0<1>:f    acc2.0<1;0>:f     r59.0<1;0>:f      r36.0<1>:f      
        mov (8|M0)               r90.0<1>:f    r49.0<4;1,0>:b                   {I@4}
        mad (8|M0)               r9.0<1>:f     acc3.0<1;0>:f     r52.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               r88.0<1>:f    r46.0<1;0>:f      r58.0<1;0>:f      r48.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r45.0<4>:ub   r21.3<4;1,0>:ub                 
        mov (8|M0)               r83.0<4>:ub   r17.2<4;1,0>:ub                 
        mov (8|M0)               r44.0<1>:f    r20.0<4;1,0>:b                  
        mov (8|M0)               r95.0<4>:ub   r29.2<4;1,0>:ub                 
        mov (8|M0)               r82.0<1>:f    r41.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r94.0<1>:f    r73.0<4;1,0>:b                   {I@5}
        mad (8|M0)               r80.0<1>:f    r37.0<1;0>:f      r50.0<1;0>:f      r40.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r92.0<1>:f    r70.0<1;0>:f      r58.0<1;0>:f      r72.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r106.0<1>:f   r91.0<4;1,0>:b                   {I@4}
        mad (8|M0)               acc2.0<1>:f   r9.0<1;0>:f       r51.0<1;0>:f      r12.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r88.0<1;0>:f      r65.0<1;0>:f      r90.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r99.0<4>:ub   r17.1<4;1,0>:ub                 
        mov (8|M0)               r87.0<4>:ub   r21.2<4;1,0>:ub                 
        mov (8|M0)               r86.0<1>:f    r45.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r98.0<1>:f    r83.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r110.0<1>:f   r95.0<4;1,0>:b                   {I@3}
        mad (8|M0)               r96.0<1>:f    r80.0<1;0>:f      r57.0<1;0>:f      r82.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r108.0<1>:f   r92.0<1;0>:f      r65.0<1;0>:f      r94.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r44.0<1>:f      
        mad (8|M0)               r9.0<1>:f     acc3.0<1;0>:f     r64.0<1;0>:f      r106.0<1>:f      {F@7}
        add (8|M0)               r104.0<1>:d   r5.0<0;1,0>:d     r118.0<1;1,0>:d  {Compacted}
        mov (8|M0)               r103.0<4>:ub  r21.1<4;1,0>:ub                 
        mov (8|M0)               r107.0<4>:ub  r25.1<4;1,0>:ub                 
        mov (8|M0)               r113.0<1>:f   r99.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r102.0<1>:f   r87.0<4;1,0>:b                   {I@4}
        mad (8|M0)               acc3.0<1>:f   r96.0<1;0>:f      r56.0<1;0>:f      r98.0<1>:f       {Compacted,F@6}
        mad (8|M0)               r13.0<1>:f    r108.0<1;0>:f     r64.0<1;0>:f      r110.0<1>:f      {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r57.0<1;0>:f      r86.0<1>:f      
        add (8|M0)               r105.0<1>:d   r119.1<0;1,0>:d   r104.0<1;1,0>:d  {Compacted,I@3}
        add3 (8|M0)              r108.0<1>:d   r119.2<0;0>:d     r104.0<1;0>:d     8:w               {F@2}
        mov (8|M0)               r111.0<4>:ub  r29.1<4;1,0>:ub                 
        add (8|M0)               r106.0<1>:d   r119.2<0;1,0>:d   r104.0<1;1,0>:d  {Compacted}
        mov (8|M0)               r8.0<1>:f     r103.0<4;1,0>:b                  {I@6}
        mov (8|M0)               r12.0<1>:f    r107.0<4;1,0>:b                  {I@5}
        mad (8|M0)               r33.0<1>:f    acc3.0<1;0>:f     r55.0<1;0>:f      r113.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r102.0<1>:f     
        shl (8|M0)               r109.0<1>:d   r105.0<1;1,0>:d   4:w               {Compacted,I@4}
        add3 (8|M0)              r107.0<1>:d   r119.1<0;0>:d     r104.0<1;0>:d     8:w               {F@3}
        shl (8|M0)               r112.0<1>:d   r108.0<1;1,0>:d   4:w               {Compacted,I@5}
        add3 (8|M0)              r22.0<1>:d    r5.0<0;0>:d       r118.0<1;0>:d     8:w              
        mov (8|M0)               r40.0<1>:f    r21.0<4;1,0>:b                  
        send.ugm (8|M0)          r18      r112    null:0  a0.2        0x22403500           {ExBSO,A@1,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        mov (8|M0)               r32.0<1>:f    r111.0<4;1,0>:b                 
        shl (8|M0)               r110.0<1>:d   r106.0<1;1,0>:d   4:w               {Compacted}
        mad (8|M0)               r42.0<1>:f    r9.0<1;0>:f       r63.0<1;0>:f      r12.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r55.0<1;0>:f      r8.0<1>:f       
        send.ugm (8|M0)          r6       r109    null:0  a0.2        0x22403500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        shl (8|M0)               r111.0<1>:d   r107.0<1;1,0>:d   4:w               {Compacted}
        mov (8|M0)               r36.0<1>:f    r17.0<4;1,0>:b                  
        send.ugm (8|M0)          r14      r111    null:0  a0.2        0x22403500           {ExBSO,A@1,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        mov (8|M0)               r41.0<1>:uw   r67.0<2;1,0>:uw                  {$10.dst}
        mov (8|M0)               r37.0<1>:uw   r66.0<2;1,0>:uw                  {$9.dst}
        shl (8|M0)               r23.0<1>:d    r104.0<1;1,0>:d   6:w               {Compacted}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    6:w               {Compacted}
        mad (8|M0)               acc3.0<1>:f   r13.0<1;0>:f      r63.0<1;0>:f      r32.0<1>:f       {Compacted}
        send.ugm (8|M0)          r10      r110    null:0  a0.2        0x22403500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        mov (8|M0)               r48.0<1>:f    r29.0<4;1,0>:b                  
        mov (8|M0)               r45.0<1>:uw   r68.0<2;1,0>:uw                  {$11.dst}
        mad (8|M0)               r76.0<1>:f    acc2.0<1;0>:f     r54.0<1;0>:f      r40.0<1>:f      
        mov (8|M0)               r82.0<1>:f    r41.0<1;1,0>:hf                  {I@5}
        mov (8|M0)               r74.0<1>:f    r37.0<1;1,0>:hf                  {I@4}
        mad (8|M0)               r68.0<1>:f    r33.0<1;0>:f      r54.0<1;0>:f      r36.0<1>:f       {Compacted,I@1}
        send.ugm (8|M0)          r26      r23     null:0  a0.4        0x22804500           {ExBSO,A@1,$1} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.4]
        send.ugm (8|M0)          r34      r22     null:0  a0.4        0x22804500           {ExBSO,$2} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.4]
        mov (8|M0)               r49.0<1>:uw   r69.0<2;1,0>:uw                  {$12.dst}
        mov (8|M0)               r44.0<1>:f    r25.0<4;1,0>:b                  
        add (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    32:w               {Compacted,$1.src}
        add (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    32:w               {Compacted,$2.src}
        mad (8|M0)               r92.0<1>:f    acc3.0<1;0>:f     r62.0<1;0>:f      r48.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r50      r22     null:0  a0.4        0x22804500           {ExBSO,$3} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.4]
        mov (8|M0)               r90.0<1>:f    r45.0<1;1,0>:hf                 
        mov (8|M0)               acc3.0<1>:f   r49.0<1;1,0>:hf                 
        mad (8|M0)               acc2.0<1>:f   r42.0<1;0>:f      r62.0<1;0>:f      r44.0<1>:f       {Compacted,F@4}
        send.ugm (8|M0)          r42      r23     null:0  a0.4        0x22804500           {ExBSO,A@1,$4} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.4]
        and (8|M0)               r105.0<1>:d   r105.0<1;1,0>:d   -2:w               {Compacted}
        and (8|M0)               r108.0<1>:d   r108.0<1;1,0>:d   -2:w               {Compacted}
        and (8|M0)               r107.0<1>:d   r107.0<1;1,0>:d   -2:w               {Compacted}
        send.ugm (8|M0)          r58      r105    null:0  a0.0        0x22100B00           {ExBSO,A@3,$5} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          r61      r108    null:0  a0.0        0x22100B00           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          r60      r107    null:0  a0.0        0x22100B00           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        and (8|M0)               r106.0<1>:d   r106.0<1;1,0>:d   -2:w               {Compacted}
        mad (8|M0)               r99.0<1>:f    r122.0<1;0>:f     r68.0<1;0>:f      r74.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r59      r106    null:0  a0.0        0x22100B00           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mad (8|M0)               r100.0<1>:f   r121.0<1;0>:f     r82.0<1;0>:f      r76.0<1>:f       {Compacted}
        mad (8|M0)               r102.0<1>:f   r120.0<1;0>:f     acc3.0<1;0>:f     r92.0<1>:f       {Compacted}
        mad (8|M0)               r101.0<1>:f   r124.0<1;0>:f     acc2.0<1;0>:f     r90.0<1>:f       {Compacted}
        mov (8|M0)               r65.0<4>:ub   r19.3<4;1,0>:ub                  {$13.dst}
        mov (8|M0)               r73.0<4>:ub   r19.2<4;1,0>:ub                 
        mov (8|M0)               r72.0<1>:f    r65.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r87.0<4>:ub   r19.1<4;1,0>:ub                 
        mov (8|M0)               r86.0<1>:f    r73.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r62.0<4>:ub   r7.3<4;1,0>:ub                   {$14.dst}
        mov (8|M0)               r67.0<4>:ub   r7.2<4;1,0>:ub                  
        mov (8|M0)               r66.0<1>:f    r62.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r64.0<4>:ub   r15.3<4;1,0>:ub                  {$15.dst}
        mov (8|M0)               r75.0<4>:ub   r7.1<4;1,0>:ub                  
        mov (8|M0)               r71.0<4>:ub   r15.2<4;1,0>:ub                 
        mov (8|M0)               r74.0<1>:f    r67.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r70.0<1>:f    r64.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r104.0<1>:f   r87.0<4;1,0>:b                  
        mov (8|M0)               r63.0<4>:ub   r11.3<4;1,0>:ub                  {$0.dst}
        mov (8|M0)               r69.0<4>:ub   r11.2<4;1,0>:ub                 
        mov (8|M0)               r68.0<1>:f    r63.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r83.0<4>:ub   r15.1<4;1,0>:ub                 
        mov (8|M0)               r89.0<1>:f    r75.0<4;1,0>:b                  
        mov (8|M0)               r82.0<1>:f    r71.0<4;1,0>:b                  
        mov (8|M0)               r79.0<4>:ub   r11.1<4;1,0>:ub                 
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               acc2.0<1>:f   r33.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               acc3.0<1>:f   r41.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted,$2.dst}
        mov (8|M0)               r78.0<1>:f    r69.0<4;1,0>:b                   {I@3}
        mul (8|M0)               r68.0<1>:f    r33.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               r70.0<1>:f    r41.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r40.0<1;0>:f      r86.0<1>:f      
        mov (8|M0)               r24.0<1>:f    r19.0<4;1,0>:b                  
        mov (8|M0)               r25.0<4>:ub   r18.3<4;1,0>:ub                 
        mov (8|M0)               r108.0<1>:f   r7.0<4;1,0>:b                    {$6.src}
        mov (8|M0)               r109.0<4>:ub  r6.3<4;1,0>:ub                  
        mov (8|M0)               r97.0<1>:f    r83.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r92.0<1>:f    r79.0<4;1,0>:b                   {I@3}
        mad (8|M0)               r90.0<1>:f    r68.0<1;0>:f      r32.0<1;0>:f      r78.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r96.0<1>:f    r70.0<1;0>:f      r40.0<1;0>:f      r82.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r39.0<1;0>:f      r104.0<1>:f     
        mov (8|M0)               r5.0<1>:f     r15.0<4;1,0>:b                  
        mov (8|M0)               r22.0<4>:ub   r14.3<4;1,0>:ub                  {$3.src}
        mov (8|M0)               r64.0<4>:ub   r6.2<4;1,0>:ub                  
        mov (8|M0)               r112.0<1>:f   r11.0<4;1,0>:b                  
        mov (8|M0)               r113.0<4>:ub  r10.3<4;1,0>:ub                 
        mov (8|M0)               r75.0<4>:ub   r18.2<4;1,0>:ub                 
        mov (8|M0)               r74.0<1>:f    r25.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r63.0<1>:f    r109.0<4;1,0>:b                  {I@5}
        mad (8|M0)               r110.0<1>:f   r90.0<1;0>:f      r31.0<1;0>:f      r92.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r114.0<1>:f   r96.0<1;0>:f      r39.0<1;0>:f      r97.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r62.0<1>:f    acc2.0<1;0>:f     r30.0<1;0>:f      r108.0<1>:f     
        mad (8|M0)               r72.0<1>:f    acc3.0<1;0>:f     r38.0<1;0>:f      r24.0<1>:f      
        mov (8|M0)               r91.0<4>:ub   r18.1<4;1,0>:ub                 
        mov (8|M0)               r67.0<4>:ub   r10.2<4;1,0>:ub                 
        mov (8|M0)               r71.0<4>:ub   r14.2<4;1,0>:ub                 
        mov (8|M0)               r79.0<4>:ub   r6.1<4;1,0>:ub                  
        mov (8|M0)               r70.0<1>:f    r22.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r78.0<1>:f    r64.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r66.0<1>:f    r113.0<4;1,0>:b                  {I@6}
        mov (8|M0)               r90.0<1>:f    r75.0<4;1,0>:b                   {I@5}
        mad (8|M0)               acc2.0<1>:f   r110.0<1;0>:f     r30.0<1;0>:f      r112.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r114.0<1;0>:f     r38.0<1;0>:f      r5.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r76.0<1>:f    r62.0<1;0>:f      r29.0<1;0>:f      r63.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r88.0<1>:f    r72.0<1;0>:f      r37.0<1;0>:f      r74.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r87.0<4>:ub   r14.1<4;1,0>:ub                 
        mov (8|M0)               r83.0<4>:ub   r10.1<4;1,0>:ub                 
        mov (8|M0)               r108.0<1>:f   r91.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r82.0<1>:f    r67.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r86.0<1>:f    r71.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r93.0<1>:f    r79.0<4;1,0>:b                   {I@3}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r66.0<1>:f       {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r37.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               r92.0<1>:f    r76.0<1;0>:f      r28.0<1;0>:f      r78.0<1>:f       {Compacted,F@7}
        sync.nop                             null                             {Compacted,$5.src}
        mad (8|M0)               r105.0<1>:f   r88.0<1;0>:f      r36.0<1;0>:f      r90.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r69.0<4>:ub   r20.3<4;1,0>:ub                 
        mov (8|M0)               r113.0<4>:ub  r8.3<4;1,0>:ub                  
        mov (8|M0)               r112.0<1>:f   r6.0<4;1,0>:b                   
        mov (8|M0)               r104.0<1>:f   r87.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r96.0<1>:f    r83.0<4;1,0>:b                   {I@3}
        mad (8|M0)               r94.0<1>:f    acc2.0<1;0>:f     r28.0<1;0>:f      r82.0<1>:f       {F@7}
        mov (8|M0)               r68.0<1>:f    r18.0<4;1,0>:b                  
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r36.0<1;0>:f      r86.0<1>:f       {F@7}
        mad (8|M0)               acc2.0<1>:f   r92.0<1;0>:f      r27.0<1;0>:f      r93.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r62.0<1>:f    r105.0<1;0>:f     r35.0<1;0>:f      r108.0<1>:f      {Compacted,F@7}
        mov (8|M0)               r25.0<4>:ub   r16.3<4;1,0>:ub                 
        mov (8|M0)               r24.0<1>:f    r14.0<4;1,0>:b                  
        mov (8|M0)               r22.0<4>:ub   r12.3<4;1,0>:ub                 
        mov (8|M0)               r5.0<1>:f     r10.0<4;1,0>:b                  
        mov (8|M0)               r91.0<4>:ub   r20.2<4;1,0>:ub                 
        mov (8|M0)               r79.0<4>:ub   r8.2<4;1,0>:ub                  
        mov (8|M0)               r90.0<1>:f    r69.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r78.0<1>:f    r113.0<4;1,0>:b                  {I@5}
        mad (8|M0)               r114.0<1>:f   r94.0<1;0>:f      r27.0<1;0>:f      r96.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r23.0<1>:f    acc3.0<1;0>:f     r35.0<1;0>:f      r104.0<1>:f      {$4.src}
        mad (8|M0)               r76.0<1>:f    acc2.0<1;0>:f     r26.0<1;0>:f      r112.0<1>:f     
        mad (8|M0)               r88.0<1>:f    r62.0<1;0>:f      r34.0<1;0>:f      r68.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r111.0<4>:ub  r20.1<4;1,0>:ub                 
        mov (8|M0)               r95.0<4>:ub   r8.1<4;1,0>:ub                  
        mov (8|M0)               r87.0<4>:ub   r16.2<4;1,0>:ub                 
        mov (8|M0)               r83.0<4>:ub   r12.2<4;1,0>:ub                 
        mov (8|M0)               r86.0<1>:f    r25.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r82.0<1>:f    r22.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r110.0<1>:f   r91.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r94.0<1>:f    r79.0<4;1,0>:b                   {I@5}
        mad (8|M0)               acc3.0<1>:f   r114.0<1;0>:f     r26.0<1;0>:f      r5.0<1>:f        {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r23.0<1;0>:f      r34.0<1;0>:f      r24.0<1>:f       {Compacted,F@7}
        sync.nop                             null                             {Compacted,$4.dst}
        mad (8|M0)               r92.0<1>:f    r76.0<1;0>:f      r45.0<1;0>:f      r78.0<1>:f       {Compacted,F@7}
        sync.nop                             null                             {Compacted,$3.dst}
        mad (8|M0)               r108.0<1>:f   r88.0<1;0>:f      r53.0<1;0>:f      r90.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r107.0<4>:ub  r16.1<4;1,0>:ub                  {$7.src}
        mov (8|M0)               r103.0<4>:ub  r12.1<4;1,0>:ub                 
        mov (8|M0)               r28.0<1>:f    r111.0<4;1,0>:b                  {I@6}
        mov (8|M0)               r113.0<1>:f   r95.0<4;1,0>:b                   {I@5}
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r106.0<1>:f   r87.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r98.0<1>:f    r83.0<4;1,0>:b                   {I@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:f      r82.0<1>:f       {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r53.0<1;0>:f      r86.0<1>:f      
        mad (8|M0)               r112.0<1>:f   r92.0<1;0>:f      r44.0<1;0>:f      r94.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r25.0<1>:f    r108.0<1;0>:f     r52.0<1;0>:f      r110.0<1>:f      {Compacted,F@7}
        mov (8|M0)               r33.0<4>:ub   r9.3<4;1,0>:ub                  
        mov (8|M0)               r32.0<1>:f    r8.0<4;1,0>:b                   
        mov (8|M0)               r64.0<1>:f    r20.0<4;1,0>:b                  
        mov (8|M0)               r65.0<4>:ub   r21.3<4;1,0>:ub                 
        mov (8|M0)               r24.0<1>:f    r107.0<4;1,0>:b                  {I@4}
        mov (8|M0)               r5.0<1>:f     r103.0<4;1,0>:b                  {I@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r44.0<1;0>:f      r98.0<1>:f       {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r52.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               r29.0<1>:f    r112.0<1;0>:f     r43.0<1;0>:f      r113.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r62.0<1>:f    r25.0<1;0>:f      r51.0<1;0>:f      r28.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r41.0<4>:ub   r17.3<4;1,0>:ub                 
        mov (8|M0)               r40.0<1>:f    r16.0<4;1,0>:b                  
        mov (8|M0)               r75.0<4>:ub   r9.2<4;1,0>:ub                  
        mov (8|M0)               r37.0<4>:ub   r13.3<4;1,0>:ub                 
        mov (8|M0)               r36.0<1>:f    r12.0<4;1,0>:b                  
        mov (8|M0)               r87.0<4>:ub   r21.2<4;1,0>:ub                 
        mov (8|M0)               r74.0<1>:f    r33.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r86.0<1>:f    r65.0<4;1,0>:b                   {I@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r43.0<1;0>:f      r5.0<1>:f        {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r51.0<1;0>:f      r24.0<1>:f      
        mad (8|M0)               r72.0<1>:f    r29.0<1;0>:f      r42.0<1;0>:f      r32.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r84.0<1>:f    r62.0<1;0>:f      r50.0<1;0>:f      r64.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r91.0<4>:ub   r9.1<4;1,0>:ub                  
        mov (8|M0)               r79.0<4>:ub   r13.2<4;1,0>:ub                 
        mov (8|M0)               r83.0<4>:ub   r17.2<4;1,0>:ub                 
        mov (8|M0)               r103.0<4>:ub  r17.1<4;1,0>:ub                 
        mov (8|M0)               r82.0<1>:f    r41.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r90.0<1>:f    r75.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r78.0<1>:f    r37.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r106.0<1>:f   r87.0<4;1,0>:b                   {I@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r42.0<1;0>:f      r36.0<1>:f       {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r40.0<1>:f      
        mad (8|M0)               r88.0<1>:f    r72.0<1;0>:f      r49.0<1;0>:f      r74.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r104.0<1>:f   r84.0<1;0>:f      r57.0<1;0>:f      r86.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r95.0<4>:ub   r13.1<4;1,0>:ub                 
        mov (8|M0)               r107.0<4>:ub  r21.1<4;1,0>:ub                 
        mov (8|M0)               r109.0<1>:f   r91.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r94.0<1>:f    r79.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r98.0<1>:f    r83.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r5.0<1>:f     r103.0<4;1,0>:b                  {I@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r49.0<1;0>:f      r78.0<1>:f       {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r57.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               r108.0<1>:f   r88.0<1;0>:f      r48.0<1;0>:f      r90.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r22.0<1>:f    r104.0<1;0>:f     r56.0<1;0>:f      r106.0<1>:f      {Compacted,F@7}
(W)     or (1|M0)                r103.0<1>:d   r117.1<0;1,0>:d   3:w               {Compacted,F@5}
        or (8|M0)                r104.0<1>:d   acc0.0<1;1,0>:d   32:w               {F@1}
        mov (8|M0)               r112.0<1>:f   r95.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r24.0<1>:f    r107.0<4;1,0>:b                  {I@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r48.0<1;0>:f      r94.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r98.0<1>:f      
        mad (8|M0)               r25.0<1>:f    r108.0<1;0>:f     r47.0<1;0>:f      r109.0<1>:f      {Compacted}
(W)     shl (1|M0)               r105.0<1>:d   r103.0<0;1,0>:d   4:w               {Compacted,I@2}
        add (8|M0)               r106.0<1>:d   r119.1<0;1,0>:d   r104.0<1;1,0>:d  {Compacted,I@2}
        add (8|M0)               r107.0<1>:d   r119.2<0;1,0>:d   r104.0<1;1,0>:d  {Compacted,F@4}
        add3 (8|M0)              r108.0<1>:d   r119.1<0;0>:d     acc0.0<1;0>:d     40:w               {F@1}
        add3 (8|M0)              r109.0<1>:d   r119.2<0;0>:d     acc0.0<1;0>:d     40:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r47.0<1;0>:f      r112.0<1>:f     
        mad (8|M0)               r34.0<1>:f    acc2.0<1;0>:f     r55.0<1;0>:f      r5.0<1>:f       
        shl (8|M0)               r114.0<1>:d   r107.0<1;1,0>:d   4:w               {Compacted,I@3}
        add (8|M0)               r112.0<1>:d   r105.0<0;1,0>:d   r118.0<1;1,0>:d  {Compacted,F@2}
        shl (8|M0)               r6.0<1>:d     r109.0<1;1,0>:d   4:w               {Compacted,I@3}
        shl (8|M0)               r113.0<1>:d   r106.0<1;1,0>:d   4:w               {Compacted}
        shl (8|M0)               r5.0<1>:d     r108.0<1;1,0>:d   4:w               {Compacted,F@1}
        mov (8|M0)               r28.0<1>:f    r9.0<4;1,0>:b                   
        send.ugm (8|M0)          r8       r113    null:0  a0.2        0x22403500           {ExBSO,A@1,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        mov (8|M0)               r32.0<1>:f    r13.0<4;1,0>:b                  
        send.ugm (8|M0)          r12      r114    null:0  a0.2        0x22403500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        mov (8|M0)               r36.0<1>:f    r17.0<4;1,0>:b                  
        send.ugm (8|M0)          r16      r5      null:0  a0.2        0x22403500           {ExBSO,A@1,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        mov (8|M0)               r40.0<1>:f    r21.0<4;1,0>:b                  
        mad (8|M0)               acc2.0<1>:f   r22.0<1;0>:f      r55.0<1;0>:f      r24.0<1>:f       {Compacted}
        send.ugm (8|M0)          r20      r6      null:0  a0.2        0x22403500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        add (8|M0)               r7.0<1>:d     r119.1<0;1,0>:d   r112.0<1;1,0>:d  {Compacted}
        add (8|M0)               acc0.0<1>:d   acc0.0<1;1,0>:d   40:w              
        mov (8|M0)               r29.0<1>:uw   r58.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r41.0<1>:uw   r61.0<2;1,0>:uw                  {$6.dst}
        mov (8|M0)               r37.0<1>:uw   r60.0<2;1,0>:uw                  {$7.dst}
        mad (8|M0)               r76.0<1>:f    acc3.0<1;0>:f     r46.0<1;0>:f      r32.0<1>:f      
        shl (8|M0)               r24.0<1>:d    acc0.0<1;1,0>:d   6:w              
        mad (8|M0)               r60.0<1>:f    r25.0<1;0>:f      r46.0<1;0>:f      r28.0<1>:f       {Compacted,I@2}
        shl (8|M0)               r30.0<1>:d    r104.0<1;1,0>:d   6:w               {Compacted}
        shl (8|M0)               r25.0<1>:d    r7.0<1;1,0>:d     4:w               {Compacted,F@1}
        send.ugm (8|M0)          r42      r24     null:0  a0.4        0x22804500           {ExBSO,A@3,$13} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.4]
        mad (8|M0)               r84.0<1>:f    r34.0<1;0>:f      r54.0<1;0>:f      r36.0<1>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    acc2.0<1;0>:f     r54.0<1;0>:f      r40.0<1>:f      
        mov (8|M0)               acc0.0<1>:f   r29.0<1;1,0>:hf                 
        send.ugm (8|M0)          r26      r25     null:0  a0.2        0x22403500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        mov (8|M0)               acc1.0<1>:f   r41.0<1;1,0>:hf                 
        mov (8|M0)               acc2.0<1>:f   r37.0<1;1,0>:hf                 
        send.ugm (8|M0)          r34      r30     null:0  a0.4        0x22804500           {ExBSO,A@1,$15} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.4]
        shl (8|M0)               r50.0<1>:d    r112.0<1;1,0>:d   6:w               {Compacted}
        mov (8|M0)               r33.0<1>:uw   r59.0<2;1,0>:uw                  {$8.dst}
        mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      acc0.0<1;0>:f     r60.0<1>:f       {Compacted}
        send.ugm (8|M0)          r54      r50     null:0  a0.4        0x22804500           {ExBSO,A@1,$0} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.4]
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    32:w               {Compacted,$13.src}
        mov (8|M0)               acc3.0<1>:f   r33.0<1;1,0>:hf                 
        add (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    32:w               {Compacted,$15.src}
        mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     acc3.0<1;0>:f     r76.0<1>:f       {Compacted}
        send.ugm (8|M0)          r70      r24     null:0  a0.4        0x22804500           {ExBSO,A@1,$1} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.4]
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r62      r30     null:0  a0.4        0x22804500           {ExBSO,$2} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.4]
        and (8|M0)               r107.0<1>:d   r107.0<1;1,0>:d   -2:w               {Compacted}
        and (8|M0)               r106.0<1>:d   r106.0<1;1,0>:d   -2:w               {Compacted}
        and (8|M0)               r108.0<1>:d   r108.0<1;1,0>:d   -2:w               {Compacted}
        send.ugm (8|M0)          r87      r107    null:0  a0.0        0x22100B00           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          r86      r106    null:0  a0.0        0x22100B00           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          r88      r108    null:0  a0.0        0x22100B00           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        and (8|M0)               r109.0<1>:d   r109.0<1;1,0>:d   -2:w               {Compacted}
        mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     acc1.0<1;0>:f     r92.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r89      r109    null:0  a0.0        0x22100B00           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        add (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    32:w               {Compacted,$0.src}
        mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     acc2.0<1;0>:f     r84.0<1>:f       {Compacted}
        send.ugm (8|M0)          r78      r50     null:0  a0.4        0x22804500           {ExBSO,A@1,$7} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.4]
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     -2:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r103.0<0;1,0>:ud  0xF:uw             
        mov (8|M0)               r91.0<4>:ub   r9.3<4;1,0>:ub                   {$9.dst}
        mov (8|M0)               r97.0<4>:ub   r9.2<4;1,0>:ub                  
        mov (8|M0)               r92.0<4>:ub   r13.3<4;1,0>:ub                  {$10.dst}
        mov (8|M0)               r96.0<1>:f    r91.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r93.0<4>:ub   r17.3<4;1,0>:ub                  {$11.dst}
        mov (8|M0)               r104.0<4>:ub  r13.2<4;1,0>:ub                 
        mov (8|M0)               r98.0<1>:f    r92.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r94.0<4>:ub   r21.3<4;1,0>:ub                  {$12.dst}
        mov (8|M0)               r107.0<4>:ub  r17.2<4;1,0>:ub                  {$3.src}
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r106.0<1>:f   r93.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r109.0<4>:ub  r21.2<4;1,0>:ub                  {$6.src}
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r108.0<1>:f   r94.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r113.0<4>:ub  r9.1<4;1,0>:ub                  
        mov (8|M0)               r4.0<4>:ub    r13.1<4;1,0>:ub                 
        mov (8|M0)               r111.0<1>:f   r97.0<4;1,0>:b                  
        mov (8|M0)               r31.0<4>:ub   r17.1<4;1,0>:ub                 
        mov (8|M0)               r114.0<1>:f   r104.0<4;1,0>:b                 
        mov (8|M0)               r51.0<4>:ub   r21.1<4;1,0>:ub                 
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r30.0<1>:f    r107.0<4;1,0>:b                  {I@6}
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r50.0<1>:f    r109.0<4;1,0>:b                  {I@5}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               acc1.0<1>:f   r49.0<1;1,0>:f    r106.0<1;1,0>:f  {Compacted,F@6}
        mul (8|M0)               acc0.0<1>:f   r49.0<1;1,0>:f    r108.0<1;1,0>:f  {Compacted,F@6}
        mov (8|M0)               r110.0<4>:ub  r27.3<4;1,0>:ub                  {$14.dst}
        mov (8|M0)               r97.0<1>:f    r113.0<4;1,0>:b                  {I@5}
        mov (8|M0)               r104.0<1>:f   r4.0<4;1,0>:b                    {I@4}
        mul (8|M0)               acc3.0<1>:f   r41.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               acc2.0<1>:f   r41.0<1;1,0>:f    r98.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r109.0<1>:f   r31.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r53.0<4>:ub   r27.2<4;1,0>:ub                 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r48.0<1;0>:f      r30.0<1>:f       {F@7}
        mov (8|M0)               r52.0<1>:f    r110.0<4;1,0>:b                  {I@2}
        mov (8|M0)               r113.0<1>:f   r51.0<4;1,0>:b                  
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r40.0<1;0>:f      r111.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r114.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r50.0<1>:f      
        send.ugm (8|M0)          r90      r7      null:0  a0.0        0x22100B00           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r5.0<1>:f     r9.0<4;1,0>:b                   
        mov (8|M0)               r6.0<4>:ub    r8.3<4;1,0>:ub                  
        mov (8|M0)               r24.0<1>:f    r13.0<4;1,0>:b                   {$1.src}
        mov (8|M0)               r25.0<4>:ub   r12.3<4;1,0>:ub                 
        mov (8|M0)               r32.0<1>:f    r17.0<4;1,0>:b                  
        mov (8|M0)               r33.0<4>:ub   r16.3<4;1,0>:ub                 
        mov (8|M0)               r91.0<4>:ub   r20.3<4;1,0>:ub                 
        mad (8|M0)               r30.0<1>:f    acc1.0<1;0>:f     r47.0<1;0>:f      r109.0<1>:f      {F@7}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (8|M0)               acc1.0<1>:f   r61.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r114.0<1>:f   r53.0<4;1,0>:b                   {I@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r39.0<1;0>:f      r97.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r47.0<1;0>:f      r113.0<1>:f     
        mov (8|M0)               r53.0<1>:f    r21.0<4;1,0>:b                  
        mov (8|M0)               r107.0<4>:ub  r8.2<4;1,0>:ub                  
        mov (8|M0)               r31.0<4>:ub   r20.2<4;1,0>:ub                 
        mov (8|M0)               r111.0<4>:ub  r12.2<4;1,0>:ub                 
        mov (8|M0)               r106.0<1>:f   r6.0<4;1,0>:b                    {I@7}
        mad (8|M0)               r92.0<1>:f    acc1.0<1;0>:f     r60.0<1;0>:f      r114.0<1>:f      {F@6}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r38.0<1;0>:f      r5.0<1>:f       
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r24.0<1>:f      
        mov (8|M0)               r110.0<1>:f   r25.0<4;1,0>:b                   {I@6}
        mad (8|M0)               acc1.0<1>:f   r30.0<1;0>:f      r46.0<1;0>:f      r32.0<1>:f       {Compacted}
        mov (8|M0)               r114.0<1>:f   r33.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r4.0<4>:ub    r16.2<4;1,0>:ub                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r53.0<1>:f       {F@7}
        mov (8|M0)               r30.0<1>:f    r91.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r93.0<4>:ub   r12.1<4;1,0>:ub                 
        mov (8|M0)               r96.0<4>:ub   r16.1<4;1,0>:ub                 
        mov (8|M0)               r51.0<1>:f    r107.0<4;1,0>:b                  {I@6}
        mov (8|M0)               r98.0<1>:f    r31.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r52.0<4>:ub   r8.1<4;1,0>:ub                  
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r45.0<1;0>:f      r114.0<1>:f      {F@5}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r37.0<1;0>:f      r106.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r37.0<1;0>:f      r110.0<1>:f     
        mov (8|M0)               r95.0<1>:f    r4.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r91.0<1>:f    r111.0<4;1,0>:b                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r45.0<1;0>:f      r30.0<1>:f       {F@7}
        mov (8|M0)               r104.0<4>:ub  r20.1<4;1,0>:ub                 
        mov (8|M0)               r113.0<1>:f   r93.0<4;1,0>:b                   {I@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r36.0<1;0>:f      r51.0<1>:f       {F@7}
        mov (8|M0)               r108.0<1>:f   r52.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r4.0<1>:f     r96.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r44.0<1;0>:f      r95.0<1>:f       {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r36.0<1;0>:f      r91.0<1>:f       {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r98.0<1>:f      
        mov (8|M0)               r24.0<1>:f    r104.0<4;1,0>:b                  {I@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r35.0<1;0>:f      r108.0<1>:f      {F@6}
        mov (8|M0)               r96.0<1>:f    r16.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r4.0<1>:f        {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r35.0<1;0>:f      r113.0<1>:f     
        mov (8|M0)               r97.0<4>:ub   r18.3<4;1,0>:ub                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r43.0<1;0>:f      r24.0<1>:f       {F@5}
        mov (8|M0)               r108.0<1>:f   r20.0<4;1,0>:b                  
        mov (8|M0)               r109.0<4>:ub  r22.3<4;1,0>:ub                 
        mov (8|M0)               r31.0<4>:ub   r18.2<4;1,0>:ub                 
        mov (8|M0)               r93.0<1>:f    r12.0<4;1,0>:b                  
        mov (8|M0)               r52.0<1>:f    r8.0<4;1,0>:b                   
        mov (8|M0)               r94.0<4>:ub   r14.3<4;1,0>:ub                 
        mov (8|M0)               r53.0<4>:ub   r10.3<4;1,0>:ub                 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r96.0<1>:f       {F@7}
        mov (8|M0)               r30.0<1>:f    r97.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r43.0<4>:ub   r22.2<4;1,0>:ub                  {F@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r108.0<1>:f      {F@5}
        mov (8|M0)               r42.0<1>:f    r109.0<4;1,0>:b                  {I@5}
        mov (8|M0)               r7.0<4>:ub    r14.2<4;1,0>:ub                  {$8.src}
        mov (8|M0)               r113.0<4>:ub  r10.2<4;1,0>:ub                 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r93.0<1>:f       {F@6}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r34.0<1;0>:f      r52.0<1>:f       {F@6}
        mov (8|M0)               r6.0<1>:f     r94.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r111.0<1>:f   r53.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r96.0<4>:ub   r22.1<4;1,0>:ub                  {F@7}
        mov (8|M0)               r95.0<1>:f    r43.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r91.0<1>:f    r31.0<4;1,0>:b                  
        mov (8|M0)               r93.0<4>:ub   r18.1<4;1,0>:ub                  {F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r73.0<1;0>:f      r30.0<1>:f       {$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r73.0<1;0>:f      r42.0<1>:f      
        mov (8|M0)               r47.0<4>:ub   r10.1<4;1,0>:ub                 
        mov (8|M0)               r51.0<4>:ub   r14.1<4;1,0>:ub                 
        mov (8|M0)               r50.0<1>:f    r7.0<4;1,0>:b                    {I@6}
        mov (8|M0)               r46.0<1>:f    r113.0<4;1,0>:b                  {I@5}
        sync.nop                             null                             {Compacted,$2.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r65.0<1;0>:f      r6.0<1>:f        {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r65.0<1;0>:f      r111.0<1>:f      {F@7}
        mov (8|M0)               r24.0<1>:f    r96.0<4;1,0>:b                   {I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r72.0<1;0>:f      r91.0<1>:f       {F@7}
        mov (8|M0)               r113.0<1>:f   r93.0<4;1,0>:b                   {I@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r95.0<1>:f      
        mov (8|M0)               r41.0<1>:f    r18.0<4;1,0>:b                  
        mov (8|M0)               r45.0<4>:ub   r23.3<4;1,0>:ub                 
        mov (8|M0)               r42.0<4>:ub   r19.3<4;1,0>:ub                  {F@7}
        mov (8|M0)               r104.0<1>:f   r47.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r108.0<1>:f   r51.0<4;1,0>:b                   {I@3}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r64.0<1;0>:f      r50.0<1>:f       {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r64.0<1;0>:f      r46.0<1>:f       {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r71.0<1;0>:f      r113.0<1>:f      {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r24.0<1>:f      
        mov (8|M0)               r44.0<1>:f    r22.0<4;1,0>:b                  
        mov (8|M0)               r32.0<1>:f    r10.0<4;1,0>:b                  
        mov (8|M0)               r33.0<4>:ub   r11.3<4;1,0>:ub                 
        mov (8|M0)               r107.0<4>:ub  r19.2<4;1,0>:ub                 
        mov (8|M0)               r37.0<4>:ub   r15.3<4;1,0>:ub                 
        mov (8|M0)               r36.0<1>:f    r14.0<4;1,0>:b                  
        mov (8|M0)               r111.0<4>:ub  r23.2<4;1,0>:ub                 
        mov (8|M0)               r110.0<1>:f   r45.0<4;1,0>:b                   {I@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r63.0<1;0>:f      r108.0<1>:f      {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r63.0<1;0>:f      r104.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r70.0<1;0>:f      r41.0<1>:f      
        mov (8|M0)               r106.0<1>:f   r42.0<4;1,0>:b                   {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r44.0<1>:f       {F@7}
        mov (8|M0)               r39.0<4>:ub   r23.1<4;1,0>:ub                 
        mov (8|M0)               r31.0<4>:ub   r19.1<4;1,0>:ub                 
        mov (8|M0)               r51.0<4>:ub   r15.2<4;1,0>:ub                 
        mov (8|M0)               r48.0<4>:ub   r11.2<4;1,0>:ub                 
        mov (8|M0)               r47.0<1>:f    r33.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r30.0<1>:f    r107.0<4;1,0>:b                  {I@7}
        mov (8|M0)               r50.0<1>:f    r37.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r38.0<1>:f    r111.0<4;1,0>:b                  {I@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r36.0<1>:f       {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r32.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r77.0<1;0>:f      r106.0<1>:f      {F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r77.0<1;0>:f      r110.0<1>:f     
        mov (8|M0)               r4.0<4>:ub    r11.1<4;1,0>:ub                 
        mov (8|M0)               r7.0<4>:ub    r15.1<4;1,0>:ub                 
        mov (8|M0)               r6.0<1>:f     r51.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r114.0<1>:f   r48.0<4;1,0>:b                   {I@3}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r69.0<1;0>:f      r50.0<1>:f       {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r69.0<1;0>:f      r47.0<1>:f      
        mov (8|M0)               r52.0<1>:f    r39.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r76.0<1;0>:f      r30.0<1>:f      
        mov (8|M0)               r48.0<1>:f    r31.0<4;1,0>:b                  
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r38.0<1>:f      
        mov (8|M0)               r41.0<1>:f    r4.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r44.0<1>:f    r7.0<4;1,0>:b                    {I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r68.0<1;0>:f      r6.0<1>:f        {F@7}
        add (8|M0)               r47.0<1>:d    r119.2<0;1,0>:d   r112.0<1;1,0>:d  {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r68.0<1;0>:f      r114.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r75.0<1;0>:f      r48.0<1>:f       {F@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:f      r52.0<1>:f      
        add3 (8|M0)              r48.0<1>:d    r119.1<0;0>:d     r112.0<1;0>:d     8:w               {F@2}
        add3 (8|M0)              r49.0<1>:d    r119.2<0;0>:d     r112.0<1;0>:d     8:w              
        mov (8|M0)               r96.0<1>:f    r15.0<4;1,0>:b                  
        mov (8|M0)               r93.0<1>:f    r11.0<4;1,0>:b                  
        mov (8|M0)               r108.0<1>:f   r19.0<4;1,0>:b                  
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r67.0<1;0>:f      r44.0<1>:f      
        mov (8|M0)               r113.0<1>:f   r23.0<4;1,0>:b                  
        shl (8|M0)               r50.0<1>:d    r47.0<1;1,0>:d    4:w               {Compacted,I@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r67.0<1;0>:f      r41.0<1>:f      
        shl (8|M0)               r51.0<1>:d    r48.0<1;1,0>:d    4:w               {Compacted,I@3}
        shl (8|M0)               r52.0<1>:d    r49.0<1;1,0>:d    4:w               {Compacted,A@3}
        send.ugm (8|M0)          r62      r50     null:0  a0.2        0x22403500           {ExBSO,A@3,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        send.ugm (8|M0)          r70      r52     null:0  a0.2        0x22403500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        mov (8|M0)               r94.0<1>:uw   r86.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r109.0<1>:uw  r88.0<2;1,0>:uw                  {$5.dst}
        mov (8|M0)               r97.0<1>:uw   r87.0<2;1,0>:uw                  {$3.dst}
        mad (8|M0)               r20.0<1>:f    acc1.0<1;0>:f     r74.0<1;0>:f      r108.0<1>:f      {F@4}
        mad (8|M0)               r12.0<1>:f    acc2.0<1;0>:f     r66.0<1;0>:f      r96.0<1>:f      
        mad (8|M0)               r32.0<1>:f    acc0.0<1;0>:f     r74.0<1;0>:f      r113.0<1>:f      {F@4}
        mad (8|M0)               r4.0<1>:f     acc3.0<1;0>:f     r66.0<1;0>:f      r93.0<1>:f      
        send.ugm (8|M0)          r66      r51     null:0  a0.2        0x22403500           {ExBSO,A@1,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.2]
        add3 (8|M0)              acc0.0<1>:d   r105.0<0;0>:d     r118.0<1;0>:d     8:w              
        mov (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:hf                  {I@4}
        mov (8|M0)               acc3.0<1>:f   r109.0<1;1,0>:hf                 {I@3}
        mov (8|M0)               r18.0<1>:f    r97.0<1;1,0>:hf                  {I@2}
        shl (8|M0)               r74.0<1>:d    acc0.0<1;1,0>:d   6:w              
        mad (8|M0)               r43.0<1>:f    r99.0<1;0>:f      acc2.0<1;0>:f     r4.0<1>:f        {Compacted}
        mad (8|M0)               r45.0<1>:f    r101.0<1;0>:f     acc3.0<1;0>:f     r20.0<1>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r100.0<1;0>:f     r18.0<1;0>:f      r12.0<1>:f       {Compacted,F@3}
        send.ugm (8|M0)          r94      r74     null:0  a0.4        0x22804500           {ExBSO,A@1,$12} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.4]
        add (8|M0)               r74.0<1>:d    r74.0<1;1,0>:d    32:w               {Compacted,$12.src}
        mov (8|M0)               r114.0<1>:uw  r89.0<2;1,0>:uw                  {$6.dst}
        send.ugm (8|M0)          r106     r74     null:0  a0.4        0x22804500           {ExBSO,A@2,$13} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.4]
        and (8|M0)               r47.0<1>:d    r47.0<1;1,0>:d    -2:w               {Compacted}
        and (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    -2:w               {Compacted}
        and (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    -2:w               {Compacted}
        send.ugm (8|M0)          r4       r48     null:0  a0.0        0x22100B00           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (8|M0)          r5       r49     null:0  a0.0        0x22100B00           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               acc3.0<1>:f   r114.0<1;1,0>:hf                
        send.ugm (8|M0)          r114     r47     null:0  a0.0        0x22100B00           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r15.0<4>:ub   r27.1<4;1,0>:ub                 
        mov (8|M0)               r77.0<4>:ub   r26.3<4;1,0>:ub                 
        mov (8|M0)               r36.0<1>:f    r15.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r76.0<1>:f    r27.0<4;1,0>:b                  
        mad (8|M0)               r46.0<1>:f    r102.0<1;0>:f     acc3.0<1;0>:f     r32.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r92.0<1;0>:f      r59.0<1;0>:f      r36.0<1>:f       {Compacted,F@3}
        mov (8|M0)               r6.0<4>:ub    r63.3<4;1,0>:ub                  {$9.dst}
        mov (8|M0)               r8.0<4>:ub    r71.3<4;1,0>:ub                  {$10.dst}
        mov (8|M0)               r10.0<4>:ub   r63.2<4;1,0>:ub                 
        mov (8|M0)               r14.0<4>:ub   r71.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<1>:f     r6.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r13.0<1>:f    r8.0<4;1,0>:b                    {I@3}
        mov (8|M0)               r23.0<4>:ub   r63.1<4;1,0>:ub                 
        mov (8|M0)               r35.0<4>:ub   r71.1<4;1,0>:ub                 
        mov (8|M0)               r22.0<1>:f    r10.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r7.0<4>:ub    r67.3<4;1,0>:ub                  {$11.dst}
        mov (8|M0)               r12.0<4>:ub   r67.2<4;1,0>:ub                 
        mov (8|M0)               r11.0<1>:f    r7.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r34.0<1>:f    r14.0<4;1,0>:b                  
        mul (8|M0)               acc1.0<1>:f   r61.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,F@5}
        mov (8|M0)               r31.0<4>:ub   r67.1<4;1,0>:ub                 
        mov (8|M0)               r30.0<1>:f    r12.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r40.0<1>:f    r23.0<4;1,0>:b                  
        mov (8|M0)               r52.0<1>:f    r35.0<4;1,0>:b                  
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc2.0<1>:f   r101.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               acc3.0<1>:f   r101.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r60.0<1;0>:f      r22.0<1>:f      
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r48.0<1>:f    r31.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r100.0<1;0>:f     r30.0<1>:f       {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r100.0<1;0>:f     r34.0<1>:f      
        mov (8|M0)               r88.0<1>:f    r63.0<4;1,0>:b                  
        mov (8|M0)               r89.0<4>:ub   r62.3<4;1,0>:ub                 
        mov (8|M0)               r105.0<1>:f   r71.0<4;1,0>:b                  
        mov (8|M0)               r115.0<4>:ub  r70.3<4;1,0>:ub                 
        mov (8|M0)               r93.0<1>:f    r67.0<4;1,0>:b                  
        mov (8|M0)               r102.0<4>:ub  r66.3<4;1,0>:ub                 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r59.0<1;0>:f      r40.0<1>:f       {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r99.0<1;0>:f      r48.0<1>:f       {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r99.0<1;0>:f      r52.0<1>:f      
        mov (8|M0)               r19.0<4>:ub   r70.2<4;1,0>:ub                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r76.0<1>:f      
        mov (8|M0)               r8.0<4>:ub    r26.2<4;1,0>:ub                 
        mov (8|M0)               r15.0<4>:ub   r66.2<4;1,0>:ub                 
        mov (8|M0)               r7.0<1>:f     r77.0<4;1,0>:b                  
        mov (8|M0)               r11.0<4>:ub   r62.2<4;1,0>:ub                 
        mov (8|M0)               r10.0<1>:f    r89.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r18.0<1>:f    r115.0<4;1,0>:b                  {I@6}
        mov (8|M0)               r14.0<1>:f    r102.0<4;1,0>:b                  {I@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r88.0<1>:f       {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r98.0<1;0>:f      r93.0<1>:f       {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r98.0<1;0>:f      r105.0<1>:f     
        mov (8|M0)               r47.0<4>:ub   r70.1<4;1,0>:ub                  {$0.src}
        mov (8|M0)               r39.0<4>:ub   r66.1<4;1,0>:ub                 
        mov (8|M0)               r35.0<4>:ub   r62.1<4;1,0>:ub                 
        mov (8|M0)               r31.0<4>:ub   r26.1<4;1,0>:ub                 
        mov (8|M0)               r42.0<1>:f    r19.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r30.0<1>:f    r8.0<4;1,0>:b                    {I@7}
        mov (8|M0)               r38.0<1>:f    r15.0<4;1,0>:b                   {I@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r57.0<1;0>:f      r7.0<1>:f        {F@7}
        mov (8|M0)               r34.0<1>:f    r11.0<4;1,0>:b                   {I@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r57.0<1;0>:f      r10.0<1>:f       {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r97.0<1;0>:f      r14.0<1>:f       {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r97.0<1;0>:f      r18.0<1>:f      
        mov (8|M0)               r104.0<1>:f   r47.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r88.0<1>:f    r39.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r76.0<1>:f    r35.0<4;1,0>:b                   {I@2}
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r49.0<1>:f    r31.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r56.0<1;0>:f      r30.0<1>:f       {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r56.0<1;0>:f      r34.0<1>:f       {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r96.0<1;0>:f      r38.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r96.0<1;0>:f      r42.0<1>:f      
        mov (8|M0)               r20.0<1>:f    r70.0<4;1,0>:b                  
        mov (8|M0)               r21.0<4>:ub   r72.3<4;1,0>:ub                 
        mov (8|M0)               r17.0<4>:ub   r68.3<4;1,0>:ub                 
        mov (8|M0)               r13.0<4>:ub   r64.3<4;1,0>:ub                 
        mov (8|M0)               r8.0<1>:f     r26.0<4;1,0>:b                  
        mov (8|M0)               r9.0<4>:ub    r28.3<4;1,0>:ub                 
        mov (8|M0)               r12.0<1>:f    r62.0<4;1,0>:b                  
        mov (8|M0)               r16.0<1>:f    r66.0<4;1,0>:b                  
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r55.0<1;0>:f      r49.0<1>:f       {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r55.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r95.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r95.0<1;0>:f      r104.0<1>:f     
        mov (8|M0)               r51.0<4>:ub   r72.2<4;1,0>:ub                 
        mov (8|M0)               r35.0<4>:ub   r68.2<4;1,0>:ub                 
        mov (8|M0)               r31.0<4>:ub   r64.2<4;1,0>:ub                 
        mov (8|M0)               r24.0<4>:ub   r28.2<4;1,0>:ub                 
        mov (8|M0)               r34.0<1>:f    r17.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r30.0<1>:f    r13.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r23.0<1>:f    r9.0<4;1,0>:b                    {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r54.0<1;0>:f      r8.0<1>:f        {F@7}
        mov (8|M0)               r50.0<1>:f    r21.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r12.0<1>:f       {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r94.0<1;0>:f      r16.0<1>:f       {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r94.0<1;0>:f      r20.0<1>:f      
        mov (8|M0)               r87.0<4>:ub   r68.1<4;1,0>:ub                 
        mov (8|M0)               r59.0<4>:ub   r64.1<4;1,0>:ub                 
        mov (8|M0)               r92.0<4>:ub   r72.1<4;1,0>:ub                 
        mov (8|M0)               r55.0<4>:ub   r28.1<4;1,0>:ub                  {F@7}
        mov (8|M0)               r91.0<1>:f    r51.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r86.0<1>:f    r35.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r58.0<1>:f    r31.0<4;1,0>:b                   {I@6}
        sync.nop                             null                             {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r81.0<1;0>:f      r23.0<1>:f       {F@7}
        mov (8|M0)               r54.0<1>:f    r24.0<4;1,0>:b                   {I@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r81.0<1;0>:f      r30.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r109.0<1;0>:f     r34.0<1>:f       {$13.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r109.0<1;0>:f     r50.0<1>:f       {F@7}
        mov (8|M0)               r12.0<1>:f    r87.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r100.0<1>:f   r59.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r16.0<1>:f    r92.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r96.0<1>:f    r55.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r80.0<1;0>:f      r54.0<1>:f       {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r80.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r108.0<1;0>:f     r86.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r108.0<1;0>:f     r91.0<1>:f      
        mov (8|M0)               r33.0<4>:ub   r69.3<4;1,0>:ub                 
        mov (8|M0)               r37.0<4>:ub   r73.3<4;1,0>:ub                 
        mov (8|M0)               r36.0<1>:f    r72.0<4;1,0>:b                  
        mov (8|M0)               r21.0<4>:ub   r29.3<4;1,0>:ub                 
        mov (8|M0)               r20.0<1>:f    r28.0<4;1,0>:b                  
        mov (8|M0)               r24.0<1>:f    r64.0<4;1,0>:b                  
        mov (8|M0)               r25.0<4>:ub   r65.3<4;1,0>:ub                 
        mov (8|M0)               r32.0<1>:f    r68.0<4;1,0>:b                  
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r79.0<1;0>:f      r96.0<1>:f       {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r79.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r107.0<1;0>:f     r12.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r107.0<1;0>:f     r16.0<1>:f      
        mov (8|M0)               r75.0<4>:ub   r73.2<4;1,0>:ub                 
        mov (8|M0)               r51.0<4>:ub   r29.2<4;1,0>:ub                 
        mov (8|M0)               r59.0<4>:ub   r69.2<4;1,0>:ub                 
        mov (8|M0)               r55.0<4>:ub   r65.2<4;1,0>:ub                 
        mov (8|M0)               r58.0<1>:f    r33.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r74.0<1>:f    r37.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r50.0<1>:f    r21.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r54.0<1>:f    r25.0<4;1,0>:b                   {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r78.0<1;0>:f      r20.0<1>:f       {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r78.0<1;0>:f      r24.0<1>:f       {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r106.0<1;0>:f     r32.0<1>:f       {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r106.0<1;0>:f     r36.0<1>:f      
        mov (8|M0)               r99.0<4>:ub   r73.1<4;1,0>:ub                 
        mov (8|M0)               r95.0<4>:ub   r69.1<4;1,0>:ub                 
        mov (8|M0)               r87.0<4>:ub   r29.1<4;1,0>:ub                 
        mov (8|M0)               r92.0<4>:ub   r65.1<4;1,0>:ub                 
        mov (8|M0)               r98.0<1>:f    r75.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r86.0<1>:f    r51.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r94.0<1>:f    r59.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r91.0<1>:f    r55.0<4;1,0>:b                   {I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r85.0<1;0>:f      r50.0<1>:f       {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r85.0<1;0>:f      r54.0<1>:f       {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r113.0<1;0>:f     r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r113.0<1;0>:f     r74.0<1>:f      
        mov (8|M0)               r20.0<1>:f    r99.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r16.0<1>:f    r95.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r101.0<1>:f   r87.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r12.0<1>:f    r92.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r86.0<1>:f       {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r84.0<1;0>:f      r91.0<1>:f       {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r112.0<1;0>:f     r94.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r112.0<1;0>:f     r98.0<1>:f      
        mov (8|M0)               r41.0<1>:uw   r5.0<2;1,0>:uw                   {$15.dst}
        mov (8|M0)               r40.0<1>:f    r73.0<4;1,0>:b                  
        mov (8|M0)               r28.0<1>:f    r65.0<4;1,0>:b                  
        mov (8|M0)               r33.0<1>:uw   r4.0<2;1,0>:uw                   {$14.dst}
        mov (8|M0)               r25.0<1>:uw   r90.0<2;1,0>:uw                  {$8.dst}
        mov (8|M0)               r24.0<1>:f    r29.0<4;1,0>:b                  
        mov (8|M0)               r32.0<1>:f    r69.0<4;1,0>:b                  
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r83.0<1;0>:f      r101.0<1>:f      {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r83.0<1;0>:f      r12.0<1>:f       {F@7}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r111.0<1;0>:f     r16.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r111.0<1;0>:f     r20.0<1>:f      
        sync.nop                             null                             {Compacted,$0.dst}
        mov (8|M0)               r29.0<1>:uw   r114.0<2;1,0>:uw                 {F@6}
        mov (8|M0)               r70.0<1>:f    r33.0<1;1,0>:hf                  {I@3}
        mov (8|M0)               r54.0<1>:f    r25.0<1;1,0>:hf                  {I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r24.0<1>:f      
        mad (8|M0)               r56.0<1>:f    acc1.0<1;0>:f     r82.0<1;0>:f      r28.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r110.0<1;0>:f     r32.0<1>:f       {F@7}
        mad (8|M0)               r72.0<1>:f    acc3.0<1;0>:f     r110.0<1;0>:f     r40.0<1>:f      
        mov (8|M0)               acc2.0<1>:f   r29.0<1;1,0>:hf                  {I@1}
        mov (8|M0)               acc3.0<1>:f   r41.0<1;1,0>:hf                 
        mad (8|M0)               r122.0<1>:f   r43.0<1;0>:f      acc0.0<1;0>:f     r54.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r124.0<1>:f   r45.0<1;0>:f      acc1.0<1;0>:f     r70.0<1>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r44.0<1;0>:f      acc2.0<1;0>:f     r56.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r120.0<1>:f   r46.0<1;0>:f      acc3.0<1;0>:f     r72.0<1>:f       {Compacted,F@6}
(~f0.0) goto (8|M0)                          L13328                  L13328                
L13304:
(W)     add (1|M0)               r117.1<1>:d   r117.1<0;1,0>:d   4:w               {Compacted}
(W)     jmpi                                 L232                                
L13328:
        join (8|M0)                          L13344                                
L13344:
        shr (8|M0)               r4.0<1>:ud    r118.0<1;1,0>:ud  1:w              
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        shl (8|M0)               r5.0<1>:d     r4.0<1;1,0>:d     11:w               {Compacted,I@2}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r8.0<1>:d     1:w                              
        send.ugm (8|M0)          r6       r4      null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r5.0<1>:d     r5.0<1;0>:d       r117.0<0;0>:d     r119.0<0>:d     
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        bfn.0xEA (8|M0)          r9.0<1>:ud    r5.0<1;0>:ud      r118.0<1;0>:ud    r8.0<0>:ud       {I@2} // s0|s1&s2
(W)     mov (1|M0)               r16.0<1>:ud   0xBF317200:ud                             
        shl (8|M0)               r10.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r20.0<1>:ud   0xB5BFBE8E:ud                             
        send.ugm (8|M0)          r12      r10     null:0  a0.0        0x22100500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               r27.0<1>:uw   0x1:uw                             
(W)     mov (1|M0)               r26.0<1>:ud   0x4F800000:ud                             
(W)     add (1|M0)               r33.0<1>:f    r122.0<0;1,0>:f   r122.1<0;1,0>:f  {Compacted,F@4}
(W)     add (1|M0)               r34.0<1>:f    r122.2<0;1,0>:f   r122.3<0;1,0>:f 
(W)     add (1|M0)               r35.0<1>:f    r122.4<0;1,0>:f   r122.5<0;1,0>:f 
(W)     add (1|M0)               r36.0<1>:f    r122.6<0;1,0>:f   r122.7<0;1,0>:f 
(W)     add (1|M0)               r37.0<1>:f    r124.0<0;1,0>:f   r124.1<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r38.0<1>:f    r124.2<0;1,0>:f   r124.3<0;1,0>:f 
(W)     add (1|M0)               r39.0<1>:f    r124.4<0;1,0>:f   r124.5<0;1,0>:f 
(W)     add (1|M0)               r40.0<1>:f    r124.6<0;1,0>:f   r124.7<0;1,0>:f 
(W)     add (1|M0)               r41.0<1>:f    r121.0<0;1,0>:f   r121.1<0;1,0>:f  {Compacted,F@7}
(W)     add (1|M0)               r42.0<1>:f    r121.2<0;1,0>:f   r121.3<0;1,0>:f 
(W)     add (1|M0)               r43.0<1>:f    r121.4<0;1,0>:f   r121.5<0;1,0>:f 
(W)     add (1|M0)               r44.0<1>:f    r121.6<0;1,0>:f   r121.7<0;1,0>:f 
(W)     add (1|M0)               r45.0<1>:f    r120.0<0;1,0>:f   r120.1<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r46.0<1>:f    r120.2<0;1,0>:f   r120.3<0;1,0>:f 
(W)     add (1|M0)               r47.0<1>:f    r120.4<0;1,0>:f   r120.5<0;1,0>:f 
(W)     add (1|M0)               r48.0<1>:f    r120.6<0;1,0>:f   r120.7<0;1,0>:f 
(W)     mov (1|M0)               r32.0<1>:ud   0x40000000:ud                             
(W)     add (1|M0)               r49.0<1>:f    r33.0<0;1,0>:f    r34.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r50.0<1>:f    r35.0<0;1,0>:f    r36.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r51.0<1>:f    r37.0<0;1,0>:f    r38.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r52.0<1>:f    r39.0<0;1,0>:f    r40.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r53.0<1>:f    r41.0<0;1,0>:f    r42.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r54.0<1>:f    r43.0<0;1,0>:f    r44.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r55.0<1>:f    r45.0<0;1,0>:f    r46.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r56.0<1>:f    r47.0<0;1,0>:f    r48.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r57.0<1>:f    r49.0<0;1,0>:f    r50.0<0;1,0>:f   {Compacted,F@7}
(W)     add (1|M0)               r58.0<1>:f    r51.0<0;1,0>:f    r52.0<0;1,0>:f   {Compacted,F@6}
(W)     add (1|M0)               r59.0<1>:f    r53.0<0;1,0>:f    r54.0<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r60.0<1>:f    r55.0<0;1,0>:f    r56.0<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r61.0<1>:f    r57.0<0;1,0>:f    r58.0<0;1,0>:f   {Compacted,F@3}
(W)     add (1|M0)               r62.0<1>:f    r59.0<0;1,0>:f    r60.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (8|M0)               r127.0<1>:ud  r116.0<1;1,0>:ud                
        mul (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     -1.442695e+00:f               {$1.dst}
        rndz (8|M0)              r14.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r6.0<1;0>:f      r14.0<1;0>:f      r16.0<0>:f       {Compacted,F@1}
        math.exp (8|M0)          r22.0<1>:f    r14.0<1;1,0>:f                   {$3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r20.0<0>:f       {Compacted,I@5}
        mul (8|M0)               r21.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r23.0<1>:f    r21.0<1;1,0>:f                   {@1,$4}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r24.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r25.0<1>:d    r24.0<1;1,0>:d    2139095040:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r24.0<1;1,0>:d    8388607:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r25.0<1;1,0>:d    0:w               {I@2}
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r25.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r30.0<1>:uw   r27.0<0;1,0>:uw   0x0:uw             
(f0.1)  sel (8|M0)               r28.0<1>:f    r26.0<0;1,0>:f    1.0:f              
(f1.0)  sel (8|M0)               r29.0<1>:uw   r27.0<0;1,0>:uw   0x0:uw             
(f0.0)  mov (8|M0)               r28.0<1>:ud   0x2F800000:ud                              {F@1}
        or (8|M0)     (ne)f1.0   null<1>:uw    r29.0<1;1,0>:uw   r30.0<1;1,0>:uw  {I@2}
        mul (8|M0)               r31.0<1>:f    r24.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted,I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r6.0<1;1,0>:f     -105.0:f              
        math.inv (8|M0)          r31.0<1>:f    r31.0<1;1,0>:f                   {@2,$5}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        and (8|M0)    (eq)f0.0   null<1>:d     r118.0<1;1,0>:d   1:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r6.0<1;1,0>:f     105.0:f               {A@2}
        mul (8|M0)               acc0.0<1>:f   r31.0<1;1,0>:f    2.0:f               {Compacted,$5.dst}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     r32.0<0;1,0>:f    r24.0<1;1,0>:f  
        mul (8|M0)               r31.0<1>:f    acc0.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted}
(f0.0)  sel (8|M0)               acc0.0<1>:f   r61.0<0;1,0>:f    r62.0<0;1,0>:f  
(f0.1)  mov (8|M0)               r31.0<1>:ud   0x3F800000:ud                              {F@2}
(f1.0)  mov (8|M0)               r31.0<1>:ud   0x40000000:ud                             
(f1.1)  mov (8|M0)               r31.0<1>:ud   0x0:ud                             
        sync.nop                             null                             {Compacted,$2.dst}
        mad (8|M0)               r69.0<1>:f    r12.0<1;0>:f      acc0.0<1;0>:f     r31.0<1>:f       {Compacted,I@1}
        send.ugm (8|M0)          null     r10     r69:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L14400:
(W)     mov (16|M0)              null<1>:ud    0xB2B2A51E:ud                             
(W)     mov (16|M0)              null<1>:ud    0x157FD25:ud                             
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
