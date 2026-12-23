// Four rows a subgroup (R 4) in the compiled order of the shipped .cl, one 128-byte block read per row a chunk; compiled from a throwaway .cl, not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r37.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.1<1>:d     r37.1<0;1,0>:d    6:w               {Compacted,A@1}
(W)     shl (1|M0)               r3.0<1>:d     r37.8<0;1,0>:ub   2:w              
(W)     add (1|M0)               r44.0<1>:d    r2.1<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r44.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L3504                  L3504                
L176:
(W)     add (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     -1:w              
(W)     or (1|M0)                r44.2<1>:d    r44.0<0;1,0>:d    1:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r44.0<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r12.0<1>:ud   r44.2<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    r1.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r44.4<1>:d    r44.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r20.0<1>:ud   r44.4<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(W)     shl (1|M0)               r6.0<1>:d     r4.0<0;1,0>:d     1:w               {Compacted,I@2}
(W)     or (1|M0)                r44.6<1>:d    r44.0<0;1,0>:d    3:w               {Compacted}
(W)     addc (1|M0)              r51.0<1>:ud   r6.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     sel (1|M0)    (lt)f0.0   r28.0<1>:ud   r44.6<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r12.0<0;1,0>:ud   r1.12<0;1,0>:uw 
(W)     mach (1|M0)              r14.0<1>:ud   r12.0<0;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn}
(W)     mov (8|M0)               r45.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        shl (8|M0)               r36.0<1>:w    r45.0<1;1,0>:w    1:w               {I@2}
(W)     shl (1|M0)               r15.0<1>:d    r13.0<0;1,0>:d    1:w               {Compacted,I@2}
(W)     shr (1|M0)               r45.4<1>:ud   r1.6<0;1,0>:ud    6:w              
(W)     addc (1|M0)              r58.0<1>:ud   r15.0<0;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,I@2}
        mov (8|M0)               r38.0<1>:d    r36.0<1;1,0>:uw                 
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r20.0<0;1,0>:ud   r1.12<0;1,0>:uw 
(W)     mach (1|M0)              r22.0<1>:ud   r20.0<0;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r8.0<1>:d     r5.0<0;1,0>:d     1:w               {Compacted}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r7.0<1>:ud    r4.0<0;1,0>:ud    31:w              
(W)     shl (1|M0)               r23.0<1>:d    r21.0<0;1,0>:d    1:w               {Compacted,I@2}
(W)     shl (1|M0)               r17.0<1>:d    r14.0<0;1,0>:d    1:w               {Compacted}
(W)     addc (1|M0)              r59.0<1>:ud   r23.0<0;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r16.0<1>:ud   r13.0<0;1,0>:ud   31:w              
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r28.0<0;1,0>:ud   r1.12<0;1,0>:uw 
(W)     mach (1|M0)              r30.0<1>:ud   r28.0<0;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r45.4<0;1,0>:d    0:w              
(W)     mov (1|M0)               r29.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        shl (8|M0)               r39.0<1>:d    r38.0<1;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r31.0<1>:d    r29.0<0;1,0>:d    1:w               {Compacted,I@2}
(W)     shl (1|M0)               r25.0<1>:d    r22.0<0;1,0>:d    1:w               {Compacted}
(W)     shr (1|M0)               r24.0<1>:ud   r21.0<0;1,0>:ud   31:w              
(W)     shl (1|M0)               r33.0<1>:d    r30.0<0;1,0>:d    1:w               {Compacted}
(W)     shr (1|M0)               r32.0<1>:ud   r29.0<0;1,0>:ud   31:w              
(W)     addc (1|M0)              r62.0<1>:ud   r31.0<0;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,I@5}
(W)     or (1|M0)                r10.0<1>:d    r8.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted}
(W)     or (1|M0)                r18.0<1>:d    r17.0<0;1,0>:d    r16.0<0;1,0>:d   {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r38.0<1;1,0>:ud   30:w              
(W)     or (1|M0)                r26.0<1>:d    r25.0<0;1,0>:d    r24.0<0;1,0>:d   {Compacted,I@7}
(W)     or (1|M0)                r34.0<1>:d    r33.0<0;1,0>:d    r32.0<0;1,0>:d   {Compacted,I@6}
(W)     mov (1|M0)               r35.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r63.0<1>:ud   r39.0<1;1,0>:ud   r1.0<0;1,0>:ud   {AccWrEn,Compacted}
(W)     add3 (1|M0)              r44.1<1>:ud   r11.0<0;0>:ud     r10.0<0;0>:ud     r1.3<0>:ud       {I@7}
(W)     add3 (1|M0)              r44.3<1>:ud   r19.0<0;0>:ud     r18.0<0;0>:ud     r1.3<0>:ud       {I@7}
(W)     add3 (1|M0)              r44.5<1>:ud   r27.0<0;0>:ud     r26.0<0;0>:ud     r1.3<0>:ud       {I@6}
(W)     add3 (1|M0)              r44.7<1>:ud   r35.0<0;0>:ud     r34.0<0;0>:ud     r1.3<0>:ud       {I@5}
        add3 (8|M0)              r67.0<1>:ud   acc0.0<1;0>:ud    acc2.0<1;0>:ud    r1.1<0>:ud      
(~f0.1) goto (8|M0)                          L968                  L968                
L904:
        mov (8|M0)               r71.0<1>:ud   0x0:ud                             
        mov (8|M0)               r74.0<1>:ud   0x0:ud                             
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L968                  L2648                
L968:
        join (8|M0)                          L2648                                
L984:
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r51.4<1>:d    r62.0<0;1,0>:d                  
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r51.5<1>:d    r59.0<0;1,0>:d                  
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted,I@5}
(W)     mov (1|M0)               r51.6<1>:d    r58.0<0;1,0>:d                  
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r51.7<1>:d    r51.0<0;1,0>:d                  
(W)     mov (1|M0)               r45.5<1>:d    0:w                              
L1096:
(W)     mov (1|M0)               r2.2<2>:d     r51.7<0;1,0>:d                   {I@2}
(W)     mov (1|M0)               r2.3<2>:d     r44.1<0;1,0>:d                  
(W)     mov (1|M0)               r3.0<2>:d     r51.6<0;1,0>:d                  
(W)     mov (1|M0)               r3.1<2>:d     r44.3<0;1,0>:d                  
(W)     mov (1|M0)               r4.0<2>:d     r51.5<0;1,0>:d                  
(W)     mov (1|M0)               r4.1<2>:d     r44.5<0;1,0>:d                  
(W)     mov (1|M0)               r5.0<2>:d     r51.4<0;1,0>:d                  
(W)     mov (1|M0)               r5.1<2>:d     r44.7<0;1,0>:d                  
(W)     mov (2|M0)               r6.0<1>:ud    r2.2<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r7.0<1>:f     r3.0<1;1,0>:f                    {Compacted,A@6}
(W)     mov (2|M0)               r8.0<1>:f     r4.0<1;1,0>:f                    {Compacted,A@4}
(W)     mov (2|M0)               r9.0<1>:f     r5.0<1;1,0>:f                    {Compacted,A@2}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r10      r6      null:0  0x0            0x0240E580           {$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r14      r7      null:0  0x0            0x0240E580           {A@3,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r18      r8      null:0  0x0            0x0240E580           {A@2,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r22      r9      null:0  0x0            0x0240E580           {A@1,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        mov (8|M0)               r26.0<2>:d    r63.0<1;1,0>:d                  
        addc (8|M0)              r28.0<1>:ud   r63.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r26.1<2>:d    r67.0<1;1,0>:d                  
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r30      r26     null:0  0x0            0x04201580           {A@2,$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r35.0<1>:ud   r63.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               r33.1<2>:ud   r32.0<1;1,0>:ud   r67.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r33.0<2>:d    r28.0<1;1,0>:d                  
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r38      r33     null:0  0x0            0x04201580           {A@2,$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r43.0<1>:ud   r63.0<1;1,0>:ud   0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r41.1<2>:ud   r40.0<1;1,0>:ud   r67.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r41.0<2>:d    r35.0<1;1,0>:d                  
        mov (8|M0)               r48.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r46      r41     null:0  0x0            0x04201580           {A@2,$7} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r49.1<2>:ud   r48.0<1;1,0>:ud   r67.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r49.0<2>:d    r43.0<1;1,0>:d                  
(W)     addc (1|M0)              r3.0<1>:ud    r51.7<0;1,0>:ud   0x80:ud              {AccWrEn}
        send.ugm (8|M0)          r54      r49     null:0  0x0            0x04201580           {A@2,$8} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     mov (1|M0)               r41.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     addc (1|M0)              r49.0<1>:ud   r51.6<0;1,0>:ud   0x80:ud              {AccWrEn,$8.src}
(W)     add (1|M0)               r45.5<1>:d    r45.5<0;1,0>:d    1:w              
(W)     mov (1|M0)               r82.3<1>:ud   r3.0<0;1,0>:ud                   {I@4}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r45.5<0;1,0>:ud   r45.4<0;1,0>:ud  {I@2}
(W)     add (1|M0)               r44.1<1>:ud   r41.0<0;1,0>:ud   r44.1<0;1,0>:ud 
(W)     mov (1|M0)               r82.2<1>:ud   r49.0<0;1,0>:ud                 
        shl (8|M0)               r56.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted,$1.dst}
        shl (8|M0)               r57.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted,$2.dst}
        shl (8|M0)               r64.0<1>:d    r18.0<1;1,0>:d    16:w               {Compacted,$3.dst}
        shl (8|M0)               r65.0<1>:d    r22.0<1;1,0>:d    16:w               {Compacted,$4.dst}
        and (8|M0)               r68.0<1>:d    r10.0<1;1,0>:d    -65536:d              
        and (8|M0)               r72.0<1>:d    r14.0<1;1,0>:d    -65536:d              
        and (8|M0)               r76.0<1>:d    r18.0<1;1,0>:d    -65536:d              
        and (8|M0)               r80.0<1>:d    r22.0<1;1,0>:d    -65536:d              
        sync.nop                             null                             {Compacted,$5.dst}
        mad (8|M0)               acc2.0<1>:f   r71.0<1;0>:f      r30.0<1;0>:f      r56.0<1>:f       {Compacted,I@7}
        mad (8|M0)               acc3.0<1>:f   r74.0<1;0>:f      r30.0<1;0>:f      r57.0<1>:f       {Compacted,I@7}
        mad (8|M0)               r73.0<1>:f    r75.0<1;0>:f      r30.0<1;0>:f      r64.0<1>:f       {Compacted,I@6}
        mad (8|M0)               r77.0<1>:f    r78.0<1;0>:f      r30.0<1;0>:f      r65.0<1>:f       {Compacted,I@5}
        shl (8|M0)               r84.0<1>:d    r11.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r88.0<1>:d    r15.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r92.0<1>:d    r19.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r96.0<1>:d    r23.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r68.0<1>:f       {I@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r31.0<1;0>:f      r72.0<1>:f       {I@7}
        mad (8|M0)               r89.0<1>:f    r73.0<1;0>:f      r31.0<1;0>:f      r76.0<1>:f       {Compacted,A@4}
        mad (8|M0)               r93.0<1>:f    r77.0<1;0>:f      r31.0<1;0>:f      r80.0<1>:f       {Compacted,A@4}
        and (8|M0)               r9.0<1>:d     r11.0<1;1,0>:d    -65536:d              
        and (8|M0)               r28.0<1>:d    r15.0<1;1,0>:d    -65536:d              
        and (8|M0)               r32.0<1>:d    r19.0<1;1,0>:d    -65536:d              
        and (8|M0)               r40.0<1>:d    r23.0<1;1,0>:d    -65536:d              
        sync.nop                             null                             {Compacted,$6.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r84.0<1>:f       {I@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r38.0<1;0>:f      r88.0<1>:f       {I@7}
        mad (8|M0)               r29.0<1>:f    r89.0<1;0>:f      r38.0<1;0>:f      r92.0<1>:f       {Compacted,A@4}
        mad (8|M0)               r33.0<1>:f    r93.0<1;0>:f      r38.0<1;0>:f      r96.0<1>:f       {Compacted,A@4}
        shl (8|M0)               r48.0<1>:d    r12.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r52.0<1>:d    r16.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r60.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r56.0<1>:d    r20.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r9.0<1>:f        {I@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r39.0<1;0>:f      r28.0<1>:f       {I@7}
        mad (8|M0)               r53.0<1>:f    r29.0<1;0>:f      r39.0<1;0>:f      r32.0<1>:f       {Compacted,A@4}
        mad (8|M0)               r57.0<1>:f    r33.0<1;0>:f      r39.0<1;0>:f      r40.0<1>:f       {Compacted,A@4}
        and (8|M0)               r64.0<1>:d    r12.0<1;1,0>:d    -65536:d              
(W)     mov (1|M0)               r65.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        and (8|M0)               r68.0<1>:d    r16.0<1;1,0>:d    -65536:d              
        and (8|M0)               r72.0<1>:d    r20.0<1;1,0>:d    -65536:d              
        and (8|M0)               r80.0<1>:d    r24.0<1;1,0>:d    -65536:d              
        sync.nop                             null                             {Compacted,$7.dst}
        mad (8|M0)               r61.0<1>:f    acc2.0<1;0>:f     r46.0<1;0>:f      r48.0<1>:f       {I@7}
        mad (8|M0)               r66.0<1>:f    acc3.0<1;0>:f     r46.0<1;0>:f      r52.0<1>:f       {I@7}
        mad (8|M0)               acc2.0<1>:f   r53.0<1;0>:f      r46.0<1;0>:f      r56.0<1>:f       {Compacted,A@4}
        mad (8|M0)               acc3.0<1>:f   r57.0<1;0>:f      r46.0<1;0>:f      r60.0<1>:f       {Compacted,F@4}
(W)     addc (1|M0)              r69.0<1>:ud   r51.5<0;1,0>:ud   0x80:ud              {AccWrEn}
        shl (8|M0)               r5.0<1>:d     r25.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r88.0<1>:d    r13.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r92.0<1>:d    r17.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r96.0<1>:d    r21.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               r81.0<1>:f    r61.0<1;0>:f      r47.0<1;0>:f      r64.0<1>:f       {Compacted,A@4}
        mad (8|M0)               r89.0<1>:f    r66.0<1;0>:f      r47.0<1;0>:f      r68.0<1>:f       {Compacted,A@4}
        mad (8|M0)               r94.0<1>:f    acc2.0<1;0>:f     r47.0<1;0>:f      r72.0<1>:f       {I@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r47.0<1;0>:f      r80.0<1>:f       {I@6}
(W)     mov (1|M0)               r93.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r82.0<1>:ud   r51.4<0;1,0>:ud   0x80:ud              {AccWrEn}
        and (8|M0)               r8.0<1>:d     r13.0<1;1,0>:d    -65536:d              
        and (8|M0)               r12.0<1>:d    r17.0<1;1,0>:d    -65536:d              
        and (8|M0)               r16.0<1>:d    r21.0<1;1,0>:d    -65536:d              
        and (8|M0)               r24.0<1>:d    r25.0<1;1,0>:d    -65536:d              
        sync.nop                             null                             {Compacted,$8.dst}
        mad (8|M0)               acc2.0<1>:f   r81.0<1;0>:f      r54.0<1;0>:f      r88.0<1>:f       {Compacted,A@4}
        mad (8|M0)               r9.0<1>:f     r89.0<1;0>:f      r54.0<1;0>:f      r92.0<1>:f       {Compacted,A@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r54.0<1;0>:f      r5.0<1>:f       
        mad (8|M0)               r13.0<1>:f    r94.0<1;0>:f      r54.0<1;0>:f      r96.0<1>:f       {Compacted,A@4}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r79.0<1>:ud   r63.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted}
(W)     add (1|M0)               r44.3<1>:ud   r65.0<0;1,0>:ud   r44.3<0;1,0>:ud 
(W)     mov (1|M0)               r82.1<1>:ud   r69.0<0;1,0>:ud                 
(W)     add (1|M0)               r44.5<1>:ud   r93.0<0;1,0>:ud   r44.5<0;1,0>:ud 
        mad (8|M0)               r71.0<1>:f    acc2.0<1;0>:f     r55.0<1;0>:f      r8.0<1>:f       
        mad (8|M0)               r74.0<1>:f    r9.0<1;0>:f       r55.0<1;0>:f      r12.0<1>:f       {Compacted,A@4}
        mad (8|M0)               r78.0<1>:f    acc3.0<1;0>:f     r55.0<1;0>:f      r24.0<1>:f       {I@6}
        mad (8|M0)               r75.0<1>:f    r13.0<1;0>:f      r55.0<1;0>:f      r16.0<1>:f       {Compacted,F@4}
(W)     add (1|M0)               r44.7<1>:ud   r17.0<0;1,0>:ud   r44.7<0;1,0>:ud  {I@5}
        add (8|M0)               r67.0<1>:ud   acc0.0<1;1,0>:ud  r67.0<1;1,0>:ud 
(~f1.1) goto (8|M0)                          L2648                  L2648                
L2608:
(W)     mov (4|M0)               r51.4<1>:d    r82.0<1;1,0>:d                   {I@5}
        mov (8|M0)               r63.0<1>:f    r79.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L1096                                
L2648:
        join (8|M0)                          L3504                                
L2664:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r71.0<1;1,0>:ud                  {F@5}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r45.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r6.1<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r45.6<1>:f    r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L2856                  L2856                
L2800:
(W)     mov (1|M0)               a0.0<1>:ud    r2.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r44.0<0;1,0>:d    2:w              
(W)     mov (1|M0)               r4.0<1>:f     r45.6<0;1,0>:f                   {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L2856:
        join (8|M0)                          L3504                                
L2872:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                              {$9.src}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r44.2<0;1,0>:ud   r1.7<0;1,0>:ud  
        mov (8|M0)               r3.0<1>:f     r74.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:w     r45.0<1;1,0>:w    0:w              
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r6.1<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r45.7<1>:f    r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(~f1.0) goto (8|M0)                          L3072                  L3072                
L3016:
(W)     mov (1|M0)               a0.0<1>:ud    r2.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r44.2<0;1,0>:d    2:w              
(W)     mov (1|M0)               r4.0<1>:f     r45.7<0;1,0>:f                   {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L3072:
        join (8|M0)                          L3504                                
L3088:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                              {$10.src}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r44.4<0;1,0>:ud   r1.7<0;1,0>:ud  
        mov (8|M0)               r3.0<1>:f     r75.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:w     r45.0<1;1,0>:w    0:w              
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r6.1<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r51.1<1>:f    r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L3288                  L3288                
L3232:
(W)     mov (1|M0)               a0.0<1>:ud    r2.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r44.4<0;1,0>:d    2:w              
(W)     mov (1|M0)               r4.0<1>:f     r51.1<0;1,0>:f                   {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L3288:
        join (8|M0)                          L3504                                
L3304:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                              {$11.src}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r44.6<0;1,0>:ud   r1.7<0;1,0>:ud  
        mov (8|M0)               r3.0<1>:f     r78.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:w     r45.0<1;1,0>:w    0:w              
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r6.1<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r51.2<1>:f    r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L3504                  L3504                
L3448:
(W)     mov (1|M0)               a0.0<1>:ud    r2.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r44.6<0;1,0>:d    2:w              
(W)     mov (1|M0)               r4.0<1>:f     r51.2<0;1,0>:f                   {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L3504:
        join (8|M0)                          L3520                                
L3520:
(W)     mov (8|M0)               r127.0<1>:f   r37.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3544:
(W)     mov (16|M0)              null<1>:ud    0xD45D28F1:ud                             
(W)     mov (16|M0)              null<1>:ud    0x2BF74944:ud                             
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
