L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r31.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.1<1>:d     r31.1<0;1,0>:d    5:w               {Compacted,A@1}
(W)     shl (1|M0)               r2.2<1>:d     r31.8<0;1,0>:ub   1:w              
(W)     add (1|M0)               r32.0<1>:d    r2.1<0;1,0>:d     r2.2<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r32.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L10360                  L10360                
L184:
(W)     add (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     -1:w              
(W)     or (1|M0)                r32.2<1>:d    r32.0<0;1,0>:d    1:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r32.0<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r9.0<1>:ud    r32.2<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r1.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     mov (8|M0)               r33.0<1>:w    0x76543210:v                              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     1:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     1:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    31:w              
(W)     addc (1|M0)              r7.0<1>:ud    r5.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r1.12<0;1,0>:uw 
(W)     mach (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
        shl (8|M0)               r5.0<1>:w     r33.0<1;1,0>:w    1:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r32.4<1>:ud   r1.6<0;1,0>:ud    6:w              
(W)     add3 (1|M0)              r32.1<1>:ud   r8.0<0;0>:ud      r6.0<0;0>:ud      r1.3<0>:ud       {I@6}
(W)     shl (1|M0)               r12.0<1>:d    r10.0<0;1,0>:d    1:w               {Compacted,I@3}
        mov (8|M0)               r6.0<1>:d     r5.0<1;1,0>:uw                  
(W)     mov (1|M0)               r95.1<1>:ud   r7.0<0;1,0>:ud                  
(W)     shl (1|M0)               r3.1<1>:d     r11.0<0;1,0>:d    1:w               {Compacted}
(W)     shr (1|M0)               r3.0<1>:ud    r10.0<0;1,0>:ud   31:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r32.4<0;1,0>:d    0:w               {I@7}
(W)     addc (1|M0)              r95.0<1>:ud   r12.0<0;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,I@6}
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@6}
(W)     or (1|M0)                r14.0<1>:d    r3.1<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@4}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        shr (8|M0)               r6.0<1>:ud    r6.0<1;1,0>:ud    30:w              
        addc (8|M0)              r34.0<1>:ud   r7.0<1;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
(W)     add3 (1|M0)              r32.3<1>:ud   r4.0<0;0>:ud      r14.0<0;0>:ud     r1.3<0>:ud       {I@3}
        add3 (8|M0)              r35.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r1.1<0>:ud       {I@3}
(~f0.0) goto (8|M0)                          L856                  L856                
L648:
        mov (8|M0)               r36.0<1>:ud   0x0:ud                             
        mov (8|M0)               r37.0<1>:ud   0x0:ud                             
        mov (8|M0)               r38.0<1>:ud   0x0:ud                             
        mov (8|M0)               r44.0<1>:ud   0x0:ud                             
        mov (8|M0)               r45.0<1>:ud   0x0:ud                             
        mov (8|M0)               r46.0<1>:ud   0x0:ud                             
        mov (8|M0)               r47.0<1>:ud   0x0:ud                             
        mov (8|M0)               r48.0<1>:ud   0x0:ud                             
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L856                  L6192                
L856:
        join (8|M0)                          L6192                                
L872:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.6<0;1,0>:ud    0xC:uw             
(W)     mach (1|M0)              r4.0<1>:ud    r1.6<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r1.6<0;1,0>:ud    0x14:uw             
(W)     mach (1|M0)              r6.0<1>:ud    r1.6<0;1,0>:ud    0x14:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.0<0;1,0>:ud    0x1:uw             
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r1.6<0;1,0>:ud    0x18:uw             
(W)     mach (1|M0)              r8.0<1>:ud    r1.6<0;1,0>:ud    0x18:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x2:uw             
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r1.6<0;1,0>:ud    0x1C:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x3:uw             
(W)     mov (1|M0)               r33.6<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r41.6<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mach (1|M0)              r4.0<1>:ud    r1.6<0;1,0>:ud    0x1C:ud              {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x4:uw             
(W)     mov (1|M0)               r33.5<1>:ud   r3.0<0;1,0>:ud                  
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r32.5<1>:d    r1.6<0;1,0>:d     2:w              
(W)     shr (1|M0)               r32.6<1>:ud   r1.6<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r32.7<1>:d    r1.6<0;1,0>:d     3:w              
(W)     shr (1|M0)               r33.4<1>:ud   r1.6<0;1,0>:ud    29:w              
(W)     shl (1|M0)               r33.7<1>:d    r1.6<0;1,0>:d     4:w              
(W)     shr (1|M0)               r40.0<1>:ud   r1.6<0;1,0>:ud    28:w              
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r37.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r38.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r41.4<1>:d    r95.0<1;1,0>:d                  
(W)     mov (1|M0)               r39.3<1>:d    0:w                              
(W)     mov (1|M0)               r40.1<1>:d    r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r39.0<1>:f    r5.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r41.5<1>:uw   f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               r40.2<1>:d    r8.0<0;1,0>:d                   
(W)     mov (1|M0)               r39.1<1>:ud   r7.0<0;1,0>:ud                  
(W)     mov (1|M0)               r41.4<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r41.3<1>:uw   f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               r40.3<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r41.2<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r39.2<1>:ud   r3.0<0;1,0>:ud                  
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x5:uw             
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x6:uw             
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x7:uw             
L1592:
(W)     mov (1|M0)               r2.2<2>:d     r41.5<0;1,0>:d                  
(W)     mov (1|M0)               r2.3<2>:d     r32.1<0;1,0>:d                  
(W)     mov (1|M0)               r2.4<2>:f     r41.4<0;1,0>:f                  
(W)     mov (1|M0)               r2.5<2>:d     r32.3<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r4.0<1>:ud    r2.2<1;1,0>:ud                   {I@2}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (2|M0)               r5.0<1>:ud    r2.4<1;1,0>:ud                   {A@1}
(W)     send.ugm (1|M0)          r57      r4      null:0  0x0            0x0240E580           {A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     send.ugm (1|M0)          r61      r5      null:0  0x0            0x0240E580           {A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a64
(W)     addc (1|M0)              r41.0<1>:ud   r41.5<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     mov (1|M0)               f1.1<1>:uw    r41.6<0;1,0>:uw                 
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r42.0<1>:ud   r41.4<0;1,0>:ud   0x80:ud              {AccWrEn}
(W)     add (1|M0)               r32.1<1>:ud   r3.0<0;1,0>:ud    r32.1<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r32.3<1>:ud   r6.0<0;1,0>:ud    r32.3<0;1,0>:ud  {I@1}
(f1.1)  goto (8|M0)                          L6056                  L6056                
L1848:
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r4.0<2>:d     r34.0<1;1,0>:d                   {$1.src}
        addc (8|M0)              r3.0<1>:ud    r34.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r4.1<2>:d     r35.0<1;1,0>:d                  
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r8       r4      null:0  0x0            0x04201580           {A@2,$3} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r7.0<1>:ud    r34.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               r10.1<2>:ud   r6.0<1;1,0>:ud    r35.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04201580           {A@2,$4} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r15.0<1>:ud   r34.0<1;1,0>:ud   0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r16.1<2>:ud   r14.0<1;1,0>:ud   r35.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r16     null:0  0x0            0x04201580           {A@2,$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r22.1<2>:ud   r18.0<1;1,0>:ud   r35.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r22.0<2>:d    r15.0<1;1,0>:d                  
        shl (8|M0)               r66.0<1>:d    r57.0<1;1,0>:d    16:w               {Compacted,$1.dst}
        send.ugm (8|M0)          r4       r22     null:0  0x0            0x04201580           {A@2,$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
        shl (8|M0)               r70.0<1>:d    r61.0<1;1,0>:d    16:w               {Compacted,$2.dst}
        and (8|M0)               r65.0<1>:d    r57.0<1;1,0>:d    -65536:d              
        and (8|M0)               r76.0<1>:d    r61.0<1;1,0>:d    -65536:d              
        shl (8|M0)               r67.0<1>:d    r58.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r71.0<1>:d    r62.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r68.0<1>:d    r58.0<1;1,0>:d    -65536:d              
        and (8|M0)               r84.0<1>:d    r62.0<1;1,0>:d    -65536:d              
        shl (8|M0)               r43.0<1>:d    r59.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r74.0<1>:d    r63.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r69.0<1>:d    r59.0<1;1,0>:d    -65536:d              
        and (8|M0)               r75.0<1>:d    r63.0<1;1,0>:d    -65536:d              
        shl (8|M0)               r72.0<1>:d    r60.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r77.0<1>:d    r64.0<1;1,0>:d    16:w               {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r41.5<0;1,0>:uw                 
        and (8|M0)               r73.0<1>:d    r60.0<1;1,0>:d    -65536:d              
        and (8|M0)               r78.0<1>:d    r64.0<1;1,0>:d    -65536:d              
        mad (8|M0)               acc0.0<1>:f   r54.0<1;0>:f      r8.0<1;0>:f       r66.0<1>:f       {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   r53.0<1;0>:f      r8.0<1;0>:f       r70.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r65.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r67.0<1>:f       {$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r12.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r68.0<1>:f       {I@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r13.0<1;0>:f      r84.0<1>:f       {I@7}
        sync.nop                             null                             {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r43.0<1>:f       {I@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f       {I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r69.0<1>:f       {I@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r75.0<1>:f       {I@6}
        sync.nop                             null                             {Compacted,$6.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r72.0<1>:f       {I@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r4.0<1;0>:f       r77.0<1>:f       {I@4}
        mad (8|M0)               r54.0<1>:f    acc0.0<1;0>:f     r5.0<1;0>:f       r73.0<1>:f       {I@2}
        mad (8|M0)               r53.0<1>:f    acc1.0<1;0>:f     r5.0<1;0>:f       r78.0<1>:f       {I@1}
(~f1.1) goto (8|M0)                          L6056                  L6056                
L2552:
        addc (8|M0)              r3.0<1>:ud    r34.0<1;1,0>:ud   r32.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r41.4<0;1,0>:uw                 
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r35.0<1;0>:ud     r32.6<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {I@3}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@2,$7} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04201580           {A@2,$8} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r15.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r18.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$9} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r28      r24     null:0  0x0            0x04201580           {A@1,$10} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r52.0<1;0>:f      r8.0<1;0>:f       r66.0<1>:f       {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   r51.0<1;0>:f      r8.0<1;0>:f       r70.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r65.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r67.0<1>:f       {$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r43.0<1>:f       {$9.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r72.0<1>:f       {$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r77.0<1>:f      
        mad (8|M0)               r52.0<1>:f    acc0.0<1;0>:f     r29.0<1;0>:f      r73.0<1>:f      
        mad (8|M0)               r51.0<1>:f    acc1.0<1;0>:f     r29.0<1;0>:f      r78.0<1>:f      
(~f1.1) goto (8|M0)                          L6056                  L6056                
L3064:
        addc (8|M0)              r3.0<1>:ud    r34.0<1;1,0>:ud   r32.7<0;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r41.3<0;1,0>:uw                 
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r35.0<1;0>:ud     r33.4<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {I@3}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@2,$11} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04201580           {A@2,$12} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r15.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r18.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$13} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r28      r24     null:0  0x0            0x04201580           {A@1,$14} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r50.0<1;0>:f      r8.0<1;0>:f       r66.0<1>:f       {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   r49.0<1;0>:f      r8.0<1;0>:f       r70.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r65.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r67.0<1>:f       {$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r43.0<1>:f       {$13.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r72.0<1>:f       {$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r77.0<1>:f      
        mad (8|M0)               r50.0<1>:f    acc0.0<1;0>:f     r29.0<1;0>:f      r73.0<1>:f      
        mad (8|M0)               r49.0<1>:f    acc1.0<1;0>:f     r29.0<1;0>:f      r78.0<1>:f      
(~f1.1) goto (8|M0)                          L6056                  L6056                
L3576:
        addc (8|M0)              r3.0<1>:ud    r34.0<1;1,0>:ud   r33.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r41.2<0;1,0>:uw                 
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r35.0<1;0>:ud     r33.6<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {I@3}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@2,$15} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04201580           {A@2,$0} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r15.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r18.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$3} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r28      r24     null:0  0x0            0x04201580           {A@1,$4} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r48.0<1;0>:f      r8.0<1;0>:f       r66.0<1>:f       {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   r47.0<1;0>:f      r8.0<1;0>:f       r70.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r65.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r67.0<1>:f       {$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r43.0<1>:f       {$3.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r72.0<1>:f       {$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r77.0<1>:f      
        mad (8|M0)               r48.0<1>:f    acc0.0<1;0>:f     r29.0<1;0>:f      r73.0<1>:f      
        mad (8|M0)               r47.0<1>:f    acc1.0<1;0>:f     r29.0<1;0>:f      r78.0<1>:f      
(~f1.1) goto (8|M0)                          L6056                  L6056                
L4088:
        addc (8|M0)              r3.0<1>:ud    r34.0<1;1,0>:ud   r33.7<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r35.0<1;0>:ud     r40.0<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {I@2}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@2,$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04201580           {A@2,$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r15.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r18.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$7} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r28      r24     null:0  0x0            0x04201580           {A@1,$8} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r46.0<1;0>:f      r8.0<1;0>:f       r66.0<1>:f       {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   r45.0<1;0>:f      r8.0<1;0>:f       r70.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r65.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r67.0<1>:f       {$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r43.0<1>:f       {$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r72.0<1>:f       {$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r77.0<1>:f      
        mad (8|M0)               r46.0<1>:f    acc0.0<1;0>:f     r29.0<1;0>:f      r73.0<1>:f      
        mad (8|M0)               r45.0<1>:f    acc1.0<1;0>:f     r29.0<1;0>:f      r78.0<1>:f      
(~f1.0) goto (8|M0)                          L6056                  L6056                
L4584:
        addc (8|M0)              r3.0<1>:ud    r34.0<1;1,0>:ud   r39.0<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r35.0<1;0>:ud     r40.1<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {I@2}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@2,$9} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04201580           {A@2,$10} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r15.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r18.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$11} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r28      r24     null:0  0x0            0x04201580           {A@1,$12} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r44.0<1;0>:f      r8.0<1;0>:f       r66.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               acc1.0<1>:f   r38.0<1;0>:f      r8.0<1;0>:f       r70.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r65.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r67.0<1>:f       {$10.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r43.0<1>:f       {$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r72.0<1>:f       {$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r77.0<1>:f      
        mad (8|M0)               r44.0<1>:f    acc0.0<1;0>:f     r29.0<1;0>:f      r73.0<1>:f      
        mad (8|M0)               r38.0<1>:f    acc1.0<1;0>:f     r29.0<1;0>:f      r78.0<1>:f      
(~f0.1) goto (8|M0)                          L6056                  L6056                
L5080:
        addc (8|M0)              r3.0<1>:ud    r34.0<1;1,0>:ud   r39.1<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r35.0<1;0>:ud     r40.2<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {I@2}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@2,$13} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04201580           {A@2,$14} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r15.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r18.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$15} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r28      r24     null:0  0x0            0x04201580           {A@1,$0} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r37.0<1;0>:f      r8.0<1;0>:f       r66.0<1>:f       {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   r36.0<1;0>:f      r8.0<1;0>:f       r70.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r65.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r67.0<1>:f       {$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r43.0<1>:f       {$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r72.0<1>:f       {$0.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r77.0<1>:f      
        mad (8|M0)               r37.0<1>:f    acc0.0<1;0>:f     r29.0<1;0>:f      r73.0<1>:f      
        mad (8|M0)               r36.0<1>:f    acc1.0<1;0>:f     r29.0<1;0>:f      r78.0<1>:f      
(~f0.0) goto (8|M0)                          L6056                  L6056                
L5576:
        addc (8|M0)              r3.0<1>:ud    r34.0<1;1,0>:ud   r39.2<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r4.0<1>:ud    acc0.0<1;0>:ud    r35.0<1;0>:ud     r40.3<0>:ud     
        mov (8|M0)               r6.0<2>:d     r3.0<1;1,0>:d                    {I@2}
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    0x40:ud              {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:d     r4.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04201580           {A@2,$3} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r11.0<1>:ud   r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r5.0<1;1,0>:d                   
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r16      r12     null:0  0x0            0x04201580           {A@2,$4} // wr:2+0, rd:2; load.ugm.d32x2.a64
        addc (8|M0)              r15.0<1>:ud   r3.0<1;1,0>:ud    0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r18.1<2>:ud   r14.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r18.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r20      r18     null:0  0x0            0x04201580           {A@2,$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r24.1<2>:ud   r22.0<1;1,0>:ud   r4.0<1;1,0>:ud   {Compacted,I@1}
        mov (8|M0)               r24.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          r28      r24     null:0  0x0            0x04201580           {A@1,$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mad (8|M0)               acc0.0<1>:f   r55.0<1;0>:f      r8.0<1;0>:f       r66.0<1>:f       {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   r56.0<1;0>:f      r8.0<1;0>:f       r70.0<1>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r9.0<1;0>:f       r65.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r9.0<1;0>:f       r76.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r67.0<1>:f       {$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r17.0<1;0>:f      r84.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r43.0<1>:f       {$5.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r69.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r72.0<1>:f       {$6.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r77.0<1>:f      
        mad (8|M0)               r55.0<1>:f    acc0.0<1;0>:f     r29.0<1;0>:f      r73.0<1>:f      
        mad (8|M0)               r56.0<1>:f    acc1.0<1;0>:f     r29.0<1;0>:f      r78.0<1>:f      
L6056:
        join (8|M0)                          L6192                                
L6072:
(W)     add (1|M0)               r39.3<1>:d    r39.3<0;1,0>:d    1:w               {Compacted}
        addc (8|M0)              r79.0<1>:ud   r34.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted,A@1}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r39.3<0;1,0>:ud   r32.4<0;1,0>:ud  {I@2}
        add (8|M0)               r35.0<1>:ud   acc0.0<1;1,0>:ud  r35.0<1;1,0>:ud 
(~f1.1) goto (8|M0)                          L6192                  L6192                
L6136:
(W)     mov (1|M0)               r41.4<1>:d    r42.0<0;1,0>:d                  
(W)     mov (1|M0)               r41.5<1>:d    r41.0<0;1,0>:d                  
        mov (8|M0)               r34.0<1>:f    r79.0<1;1,0>:f                   {Compacted,I@6}
(W)     jmpi                                 L1592                                
L6192:
        join (8|M0)                          L10360                                
L6208:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     0:w              
(f0.0)  goto (8|M0)                          L10360                  L10360                
L6240:
(W)     mov (8|M0)               r4.0<1>:f     0.0:f                               {Compacted,$1.src}
        mov (8|M0)               r4.0<1>:f     r54.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r32.0<0;1,0>:d    2:w               {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (4|M0)               r5.0<1>:ud    r4.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r80.0<1>:ud   r2.1<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r2.2<1>:ud    r32.0<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add3 (1|M0)              r39.4<1>:ud   r3.0<0;0>:ud      r2.2<0;0>:ud      r1.5<0>:ud       {I@1}
(W)     add (1|M0)               r82.0<1>:f    r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L6480                  L6480                
L6440:
(W)     mov (1|M0)               r4.0<2>:f     r80.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r39.4<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r82:1   0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6480:
        join (8|M0)                          L10360                                
L6496:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r32.2<0;1,0>:ud   r1.7<0;1,0>:ud  
        cmp (8|M0)    (eq)f1.1   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted}
(W)     mov (1|M0)               r6.0<1>:uw    0x1:uw                             
        mov (8|M0)               r3.0<1>:f     r53.0<1;1,0>:f                   {Compacted}
(f1.1)  sel (8|M0)               r7.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r6.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
        and (8|M0)    (ne)f1.1   null<1>:uw    r7.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r86.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L6776                  L6776                
L6712:
(W)     addc (1|M0)              r3.0<1>:ud    r80.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r39.4<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r86:1   0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6776:
        join (8|M0)                          L10360                                
L6792:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     1:w              
(f1.0)  goto (8|M0)                          L10360                  L10360                
L6824:
(W)     mov (8|M0)               r5.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r5.0<1>:f     r52.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     2:w              
        sync.nop                             null                             {Compacted,$8.src}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r81.0<1>:ud   r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r4.0<1>:ud    r1.7<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add3 (1|M0)              r39.5<1>:ud   r3.0<0;0>:ud      r39.4<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     add (1|M0)               r88.0<1>:f    r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L7072                  L7072                
L7032:
(W)     mov (1|M0)               r4.0<2>:f     r81.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r4.1<2>:d     r39.5<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r88:1   0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7072:
        join (8|M0)                          L10360                                
L7088:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r51.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r90.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L7288                  L7288                
L7224:
(W)     addc (1|M0)              r3.0<1>:ud    r81.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r39.5<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r90:1   0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7288:
        join (8|M0)                          L10360                                
L7304:
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r2.0<0;1,0>:ud    0x2:uw             
(~f0.0) goto (8|M0)                          L10360                  L10360                
L7336:
(W)     mov (8|M0)               r5.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r5.0<1>:f     r50.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     3:w              
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r83.0<1>:ud   r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r4.0<1>:ud    r1.7<0;1,0>:ud    29:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add3 (1|M0)              r39.6<1>:ud   r3.0<0;0>:ud      r39.4<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     add (1|M0)               r92.0<1>:f    r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f1.0) goto (8|M0)                          L7584                  L7584                
L7544:
(W)     mov (1|M0)               r4.0<2>:f     r83.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r4.1<2>:d     r39.6<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r92:1   0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7584:
        join (8|M0)                          L10360                                
L7600:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r49.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r94.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L7800                  L7800                
L7736:
(W)     addc (1|M0)              r3.0<1>:ud    r83.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r39.6<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r94:1   0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7800:
        join (8|M0)                          L10360                                
L7816:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.0<0;1,0>:d     3:w              
(f0.1)  goto (8|M0)                          L10360                  L10360                
L7848:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0xC:uw             
(W)     mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted,$12.src}
(W)     mach (1|M0)              r5.0<1>:ud    r1.7<0;1,0>:ud    0xC:ud              {AccWrEn}
        mov (8|M0)               r6.0<1>:f     r48.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r85.0<1>:ud   r80.0<0;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.1<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add3 (1|M0)              r39.7<1>:ud   r3.0<0;0>:ud      r39.4<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     add (1|M0)               r96.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L8096                  L8096                
L8056:
(W)     mov (1|M0)               r4.0<2>:f     r85.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r39.7<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r96:1   0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8096:
        join (8|M0)                          L10360                                
L8112:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r47.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r98.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L8312                  L8312                
L8248:
(W)     addc (1|M0)              r3.0<1>:ud    r85.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r39.7<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r98:1   0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8312:
        join (8|M0)                          L10360                                
L8328:
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r2.0<0;1,0>:ud    0x4:uw             
(~f1.0) goto (8|M0)                          L10360                  L10360                
L8360:
(W)     mov (8|M0)               r5.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r5.0<1>:f     r46.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r1.7<0;1,0>:d     4:w              
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r87.0<1>:ud   r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@3}
(W)     shr (1|M0)               r4.0<1>:ud    r1.7<0;1,0>:ud    28:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add3 (1|M0)              r40.4<1>:ud   r3.0<0;0>:ud      r39.4<0;0>:ud     r4.0<0>:ud       {I@1}
(W)     add (1|M0)               r100.0<1>:f   r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L8608                  L8608                
L8568:
(W)     mov (1|M0)               r4.0<2>:f     r87.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r4.1<2>:d     r40.4<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r100:1  0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8608:
        join (8|M0)                          L10360                                
L8624:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r45.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r102.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L8824                  L8824                
L8760:
(W)     addc (1|M0)              r3.0<1>:ud    r87.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r40.4<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r102:1  0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8824:
        join (8|M0)                          L10360                                
L8840:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.0<0;1,0>:d     5:w              
(f0.0)  goto (8|M0)                          L10360                  L10360                
L8872:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0x14:uw             
(W)     mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted,$0.src}
(W)     mach (1|M0)              r5.0<1>:ud    r1.7<0;1,0>:ud    0x14:ud              {AccWrEn}
        mov (8|M0)               r6.0<1>:f     r44.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r89.0<1>:ud   r80.0<0;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.1<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add3 (1|M0)              r40.5<1>:ud   r3.0<0;0>:ud      r39.4<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     add (1|M0)               r104.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.0) goto (8|M0)                          L9120                  L9120                
L9080:
(W)     mov (1|M0)               r4.0<2>:f     r89.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r40.5<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r104:1  0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9120:
        join (8|M0)                          L10360                                
L9136:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r38.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r106.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L9336                  L9336                
L9272:
(W)     addc (1|M0)              r3.0<1>:ud    r89.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r40.5<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r106:1  0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9336:
        join (8|M0)                          L10360                                
L9352:
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    0x6:uw             
(~f0.1) goto (8|M0)                          L10360                  L10360                
L9384:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0x18:uw             
(W)     mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted,$4.src}
(W)     mach (1|M0)              r5.0<1>:ud    r1.7<0;1,0>:ud    0x18:ud              {AccWrEn}
        mov (8|M0)               r6.0<1>:f     r37.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r91.0<1>:ud   r80.0<0;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.1<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add3 (1|M0)              r40.6<1>:ud   r3.0<0;0>:ud      r39.4<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     add (1|M0)               r108.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L9632                  L9632                
L9592:
(W)     mov (1|M0)               r4.0<2>:f     r91.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r40.6<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r108:1  0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9632:
        join (8|M0)                          L10360                                
L9648:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r36.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r110.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L9848                  L9848                
L9784:
(W)     addc (1|M0)              r3.0<1>:ud    r91.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r40.6<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r110:1  0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9848:
        join (8|M0)                          L10360                                
L9864:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.0<0;1,0>:d     7:w              
(f1.0)  goto (8|M0)                          L10360                  L10360                
L9896:
(W)     mul (1|M0)               acc0.0<1>:ud  r1.7<0;1,0>:ud    0x1C:uw             
(W)     mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted,$6.src}
(W)     mach (1|M0)              r5.0<1>:ud    r1.7<0;1,0>:ud    0x1C:ud              {AccWrEn}
        mov (8|M0)               r6.0<1>:f     r55.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r33.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r93.0<1>:ud   r80.0<0;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.1<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add3 (1|M0)              r40.7<1>:ud   r3.0<0;0>:ud      r39.4<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     add (1|M0)               r112.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L10144                  L10144                
L10104:
(W)     mov (1|M0)               r4.0<2>:f     r93.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r40.7<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r112:1  0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10144:
        join (8|M0)                          L10360                                
L10160:
(W)     mov (8|M0)               r3.0<1>:ud    0x0:ud                             
        mov (8|M0)               r3.0<1>:ud    r56.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (4|M0)               r4.0<1>:ud    r3.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.1<1>:f     r5.0<0;1,0>:f     r5.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r5.1<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r114.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L10360                  L10360                
L10296:
(W)     addc (1|M0)              r3.0<1>:ud    r93.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r40.7<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r114:1  0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10360:
        join (8|M0)                          L10376                                
L10376:
(W)     mov (8|M0)               r127.0<1>:f   r31.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L10400:
(W)     mov (16|M0)              null<1>:ud    0xCD48E740:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC682C493:ud                             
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
