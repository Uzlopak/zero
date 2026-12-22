// hc_norm variant block: a scratch .cl with intel_sub_group_block_read/write in place of the per-lane loads, same element per lane and same order (ocloc output, not hand-edited).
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
(W)     mov (8|M0)               r90.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r5.0<0;1,0>:d     0:w               {A@1}
(W)     mov (1|M0)               r91.0<1>:d    r90.1<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r91.4<2>:b    r90.8<0;1,0>:b                  
(W)     mul (1|M0)               acc0.0<1>:d   r91.0<0;1,0>:d    r4.12<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r92.0<1>:d    r91.0<0;1,0>:d    r4.6<0;1,0>:d    {Compacted}
(~f1.1) goto (16|M0)                         L416                  L416                
L384:
(W)     mov (1|M0)               r91.2<1>:d    -1:w                              
        goto (16|M0)                         L416                  L768                
L416:
        join (16|M0)                         L768                                
L432:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               r2.0<1>:f     r5.0<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r8.0<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r7.0<1>:f     r2.0<0;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r6.0<1>:f     r91.0<0;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r9.0<1>:f     r7.0<0;0>:f       r8.0<0;0>:f       r7.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:f                    {$1.dst}
(W)     mov (1|M0)               r11.0<1>:ud   r6.0<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r10.0<1>:f    r6.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r5.4<1>:d     r5.0<0;1,0>:d     -r3.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r5.5<1>:d     r91.0<0;1,0>:d    -r11.0<0;1,0>:d  {Compacted,I@2}
(W)     mov (1|M0)               r12.0<1>:ud   r10.0<0;1,0>:f                   {F@1}
(W)     mov (1|M0)               r13.0<1>:f    r5.4<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r13.1<1>:f    r5.5<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r15.0<1>:f    r12.0<0;1,0>:ud                  {Compacted,I@1}
(W)     mad (1|M0)               r16.0<1>:f    r6.0<0;0>:f       r15.0<0;0>:f      -r2.0<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r17.0<1>:f    r13.1<0;0>:f      r15.0<0;0>:f      -r13.0<0>:f      {Compacted}
(W)     add (1|M0)               r18.0<1>:f    r16.0<0;1,0>:f    r17.0<0;1,0>:f   {Compacted,F@1}
(W)     mul (1|M0)               r19.0<1>:f    r9.0<0;1,0>:f     r18.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r20.0<1>:ud   r19.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r21.0<1>:d    r20.0<0;1,0>:d    r12.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r21.0<0;1,0>:d    r5.0<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r22.0<1>:d    r21.0<0;1,0>:d    r5.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r23.0<1>:d    r91.0<0;1,0>:d    -r22.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:ud    r23.0<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(W&~f1.0) sel (1|M0)             r24.0<1>:d    r5.0<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r91.2<1>:d    r91.0<0;0>:d      -r22.0<0;0>:d     -r24.0<0>:d      {I@1}
L768:
        join (16|M0)                         L784                                
L784:
(W)     mul (1|M0)               acc0.0<1>:ud  r91.2<0;1,0>:ud   r4.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r91.2<0;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,$1.dst}
(W)     shl (1|M0)               r91.4<1>:d    r92.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$0.dst}
(W)     shl (1|M0)               r7.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r93.0<1>:ud   r5.1<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r4.6<0;1,0>:ud    0x780:uw             
(W)     or (1|M0)                r9.0<1>:d     r7.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     subb (1|M0)              r94.0<1>:ud   r93.0<0;1,0>:ud   r91.4<0;1,0>:ud  {AccWrEn,I@4}
(W)     shr (1|M0)               r91.5<1>:ud   r92.0<0;1,0>:ud   30:w              
(W)     add3 (1|M0)              r91.3<1>:ud   r11.0<0;0>:ud     r9.0<0;0>:ud      r4.3<0>:ud       {I@3}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r91.7<1>:d    r91.4<0;1,0>:ub                 
(W)     add3 (1|M0)              r91.6<1>:ud   -r12.0<0;0>:ud    r91.3<0;0>:ud     -r91.5<0>:ud     {I@2}
(f0.0)  goto (16|M0)                         L1056                  L1056                
L1016:
        mov (16|M0)              r95.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r92.1<1>:d    0:w                              
        goto (16|M0)                         L1056                  L2696                
L1056:
        join (16|M0)                         L2696                                
L1072:
(W)     addc (1|M0)              r2.0<1>:ud    r91.4<0;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r6.0<1>:d     r91.7<0;1,0>:d    6:w               {Compacted,I@7}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r97.0<1>:ud   r2.0<0;1,0>:ud    r6.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     add3 (1|M0)              r5.1<1>:ud    r3.0<0;0>:ud      r91.5<0;0>:ud     r4.1<0>:ud       {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (16|M0)              r95.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r92.1<1>:d    0:w                              
(W)     add (1|M0)               r92.2<1>:ud   r7.0<0;1,0>:ud    r5.1<0;1,0>:ud   {I@2}
L1184:
(W)     shl (1|M0)               r2.0<1>:d     r92.1<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r92.1<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r3.0<1>:ud    r97.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r92.1<1>:d    r92.1<0;1,0>:d    2048:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r3.0<0;1,0>:ud    0x200:ud              {AccWrEn,I@3}
(W)     add3 (1|M0)              r7.0<1>:ud    r6.0<0;0>:ud      r92.2<0;0>:ud     r5.1<0>:ud       {I@2}
(W)     mov (1|M0)               r9.0<2>:f     r3.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r9.1<2>:d     r7.0<0;1,0>:d                    {I@2}
(W)     addc (1|M0)              r11.0<1>:ud   r3.0<0;1,0>:ud    0x400:ud              {AccWrEn}
(W)     mov (1|M0)               r13.0<2>:f    r8.0<0;1,0>:f                    {Compacted}
(W)     add (1|M0)               r13.1<2>:ud   r10.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (2|M0)               r12.0<1>:f    r9.0<1;1,0>:f                    {Compacted,A@2}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r15.0<1>:ud   r3.0<0;1,0>:ud    0x600:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r16      r12     null:0  0x0            0x0220D580           {$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r19.0<2>:f    r11.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (2|M0)               r18.0<1>:f    r13.0<1;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r19.1<2>:ud   r14.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r21.0<1>:ud   r3.0<0;1,0>:ud    0x800:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r22      r18     null:0  0x0            0x0220D580           {$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r25.0<2>:f    r15.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (2|M0)               r24.0<1>:f    r19.0<1;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r25.1<2>:ud   r20.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r27.0<1>:ud   r3.0<0;1,0>:ud    0xA00:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r28      r24     null:0  0x0            0x0220D580           {$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r31.0<2>:f    r21.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (2|M0)               r30.0<1>:f    r25.0<1;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r31.1<2>:ud   r26.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r32.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r33.0<1>:ud   r3.0<0;1,0>:ud    0xC00:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r34      r30     null:0  0x0            0x0220D580           {$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r37.0<2>:f    r27.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (2|M0)               r36.0<1>:f    r31.0<1;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r37.1<2>:ud   r32.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r38.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r39.0<1>:ud   r3.0<0;1,0>:ud    0xE00:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r40      r36     null:0  0x0            0x0220D580           {$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r43.0<2>:f    r33.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (2|M0)               r42.0<1>:f    r37.0<1;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r43.1<2>:ud   r38.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r44.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r45.0<1>:ud   r3.0<0;1,0>:ud    0x1000:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r46      r42     null:0  0x0            0x0220D580           {$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r49.0<2>:f    r39.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (2|M0)               r48.0<1>:f    r43.0<1;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r49.1<2>:ud   r44.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r50.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r51.0<1>:ud   r3.0<0;1,0>:ud    0x1200:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r52      r48     null:0  0x0            0x0220D580           {$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r55.0<2>:f    r45.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (2|M0)               r54.0<1>:f    r49.0<1;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r55.1<2>:ud   r50.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r56.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r57.0<1>:ud   r3.0<0;1,0>:ud    0x1400:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r58      r54     null:0  0x0            0x0220D580           {$11} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r61.0<2>:f    r51.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (2|M0)               r60.0<1>:f    r55.0<1;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r61.1<2>:ud   r56.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r62.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r63.0<1>:ud   r3.0<0;1,0>:ud    0x1600:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r64      r60     null:0  0x0            0x0220D580           {$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r67.0<2>:f    r57.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (2|M0)               r66.0<1>:f    r61.0<1;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r67.1<2>:ud   r62.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r68.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r69.0<1>:ud   r3.0<0;1,0>:ud    0x1800:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r70      r66     null:0  0x0            0x0220D580           {$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r73.0<2>:f    r63.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (2|M0)               r72.0<1>:f    r67.0<1;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r73.1<2>:ud   r68.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r74.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r75.0<1>:ud   r3.0<0;1,0>:ud    0x1A00:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r76      r72     null:0  0x0            0x0220D580           {$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r79.0<2>:f    r69.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (2|M0)               r78.0<1>:f    r73.0<1;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r79.1<2>:ud   r74.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r80.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r81.0<1>:ud   r3.0<0;1,0>:ud    0x1C00:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r82      r78     null:0  0x0            0x0220D580           {$15} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r85.0<2>:f    r75.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (2|M0)               r84.0<1>:f    r79.0<1;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r85.1<2>:ud   r80.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r87.0<1>:ud   r3.0<0;1,0>:ud    0x1E00:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r88      r84     null:0  0x0            0x0220D580           {$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r2.0<1>:f     r85.0<1;1,0>:f                   {Compacted,I@3}
(W)     add (1|M0)               r3.1<2>:ud    r86.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r3.0<2>:f     r81.0<0;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r8       r2      null:0  0x0            0x0220D580           {$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r11.0<2>:f    r87.0<0;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r10.0<1>:f    r3.0<1;1,0>:f                    {Compacted,A@2}
(W)     add (1|M0)               r11.1<2>:ud   r6.0<0;1,0>:ud    r7.0<0;1,0>:ud   {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@1}
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.ugm (1|M0)          r12      r10     null:0  0x0            0x0220D580           {$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r14.0<1>:f    r11.0<1;1,0>:f                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   r95.0<1;0>:f      r16.0<1;0>:f      r16.0<1>:f       {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.ugm (1|M0)          r18      r14     null:0  0x0            0x0220D580           {A@2,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r22.0<1>:f       {$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r28.0<1>:f       {$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r34.0<1>:f       {$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r40.0<1>:f       {$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r46.0<1>:f       {$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r52.0<1>:f       {$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r58.0<1>:f       {$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r64.0<1>:f       {$12.dst}
(W)     or (1|M0)                r23.0<1>:d    r92.1<0;1,0>:d    1920:w               {Compacted,F@7}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r70.0<1>:f       {$13.dst}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r23.0<0;1,0>:ud   r4.6<0;1,0>:ud   {I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r76.0<1>:f       {$14.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r82.0<1>:f       {$15.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r88.0<1>:f       {$0.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r8.0<1>:f        {$1.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r12.0<1>:f       {$2.dst}
        mad (16|M0)              r95.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r18.0<1>:f       {$3.dst}
(f1.0)  goto.b (16|M0)                       L2696                  L1184                
L2696:
        join (16|M0)                         L2712                                
L2712:
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r92.1<0;1,0>:ud   r4.6<0;1,0>:ud  
(~f0.1) goto (16|M0)                         L3048                  L3048                
L2744:
        mov (16|M0)              r98.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r92.3<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r92.4<1>:d    r4.1<0;1,0>:d                   
L2792:
(W)     add (1|M0)               r2.0<1>:d     r92.0<0;1,0>:d    r92.1<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r92.1<1>:d    r92.1<0;1,0>:d    128:w               {Compacted}
        addc (8|M0)              r6.0<1>:ud    r98.0<1;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,Compacted,A@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r92.1<0;1,0>:ud   r4.6<0;1,0>:ud   {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r99.0<1;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r10.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted,I@1}
        mov (8|M8)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r92.3<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        shr (16|M0)              r6.0<1>:ud    r6.0<1;1,0>:ud    30:w              
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@3}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r92.3<0;1,0>:ud  {AccWrEn}
        or (16|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@3}
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r16.1<2>:ud   r15.0<1;0>:ud     r8.0<1;0>:ud      r92.4<0>:ud      {I@2}
        add3 (8|M8)              r18.1<2>:ud   r20.0<1;0>:ud     r9.0<1;0>:ud      r92.4<0>:ud      {I@2}
        mov (8|M0)               r16.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r18.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         r21      r16     null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        mad (16|M0)              r95.0<1>:f    r95.0<1;0>:f      r21.0<1;0>:f      r21.0<1>:f       {Compacted,$4.dst}
(f1.1)  goto.b (16|M0)                       L3048                  L2792                
L3048:
        join (16|M0)                         L3064                                
L3064:
(W)     mov (16|M0)              r2.0<1>:ud    0x0:ud                             
        mov (16|M0)              r2.0<1>:f     r95.0<1;1,0>:f                   {Compacted,A@1}
(W)     mov (8|M0)               r10.0<1>:w    0x76543210:v                              
(W)     add (8|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
(W)     add (8|M0)               r10.8<1>:w    r10.0<1;1,0>:w    8:w               {I@1}
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r10.0<1;1,0>:w    0:w               {I@2}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r9.0<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r9.1<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add (1|M0)               r100.0<1>:f   r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(~f1.0) goto (16|M0)                         L3248                  L3248                
L3224:
(W)     shl (1|M0)               r2.0<1>:d     r91.7<0;1,0>:d    2:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r100:1  0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L3248:
        join (16|M0)                         L3264                                
L3264:
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r2       r90     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                             
(W)     mov (2|M0)               r3.10<1>:ub   r90.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r6.0<1>:ud    0x0:uw                             
(W)     mov (1|M0)               r9.0<1>:f     r4.6<0;1,0>:ud                   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.slm (1|M0)          r7       r6      null:0  0x0            0x0210C500           {$8} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     and (1|M0)    (eq)f1.0   r11.0<1>:d    r9.0<0;1,0>:d     2139095040:d               {F@1}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r9.0<0;1,0>:d     8388607:d              
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r11.0<0;1,0>:ud   0x64000000:ud              {I@3}
(W&f1.0) sel (1|M0)              r15.0<1>:f    r13.0<0;1,0>:f    1.0:f               {I@3}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     0.0:f               {Compacted,$8.dst}
(W&~f0.1) cmp (1|M0)  (eq)f0.1   null<1>:d     r11.0<0;1,0>:d    0:w              
(W)     add (1|M0)               r10.0<1>:f    r8.0<0;1,0>:f     r7.1<0;1,0>:f    {Compacted,F@1}
(W&~f1.1) sel (1|M0)             r17.0<1>:f    r15.0<0;1,0>:f    0x2F800000:f              
(W)     add (1|M0)               r12.0<1>:f    r10.0<0;1,0>:f    r7.2<0;1,0>:f    {Compacted,F@2}
(W)     mul (1|M0)               r19.0<1>:f    r9.0<0;1,0>:f     r17.0<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r7.3<0;1,0>:f    {Compacted,F@2}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(W)     add (1|M0)               r16.0<1>:f    r14.0<0;1,0>:f    r7.4<0;1,0>:f    {Compacted,F@1}
(W)     math.inv (1|M0)          r21.0<1>:f    r19.0<0;1,0>:f                   {$9}
(W)     add (1|M0)               r18.0<1>:f    r16.0<0;1,0>:f    r7.5<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r20.0<1>:f    r18.0<0;1,0>:f    r7.6<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r22.0<1>:f    r20.0<0;1,0>:f    r7.7<0;1,0>:f    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mul (1|M0)               r23.0<1>:f    r21.0<0;1,0>:f    r22.0<0;1,0>:f   {Compacted,F@1}
(W&f1.1) cmp (1|M0)   (eq)f1.1   null<1>:f     r22.0<0;1,0>:f    r9.0<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r24.0<1>:f    r23.0<0;1,0>:f    r17.0<0;1,0>:f   {Compacted,F@2}
(W&~f1.1) sel (1|M0)             r25.0<1>:f    r24.0<0;1,0>:f    1.0:f               {F@1}
(W)     add (1|M0)               r26.0<1>:f    r25.0<0;1,0>:f    r4.7<0;1,0>:f    {Compacted,F@1}
(W)     math.rsqt (1|M0)         r92.5<1>:f    r26.0<0;1,0>:f                   {@1,$10}
(f0.0)  goto (16|M0)                         L3752                  L3752                
L3720:
(W)     mov (1|M0)               r92.6<1>:d    0:w                              
        goto (16|M0)                         L3752                  L8056                
L3752:
        join (16|M0)                         L8056                                
L3768:
(W)     shl (1|M0)               r92.7<1>:d    r91.7<0;1,0>:d    4:w              
(W)     mov (1|M0)               r93.1<1>:d    r4.0<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$10.dst}
(W)     addc (1|M0)              r101.0<1>:ud  r92.0<0;1,0>:ud   r92.7<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r93.2<1>:d    r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r93.4<1>:f    r4.4<0;1,0>:f                   
(W)     mov (1|M0)               r93.5<1>:f    r4.5<0;1,0>:f                   
(W)     mov (1|M0)               r92.6<1>:d    0:w                              
(W)     mov (1|M0)               r93.3<1>:ud   r2.0<0;1,0>:ud                   {I@2}
L3912:
(W)     addc (1|M0)              r2.0<1>:ud    r101.0<0;1,0>:ud  r92.6<0;1,0>:ud  {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$7.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$15.src}
(W)     addc (1|M0)              r7.0<1>:ud    r3.0<0;1,0>:ud    r93.1<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r65.0<1>:ud   r6.0<0;1,0>:ud    r93.3<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r92.7<0;1,0>:ud   r92.6<0;1,0>:ud  {AccWrEn}
(W)     shr (1|M0)               r68.0<1>:ud   r2.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r12.0<1>:ud   r10.0<0;1,0>:ud   r93.0<0;1,0>:ud  {AccWrEn,I@2}
(W)     shl (1|M0)               r69.0<1>:d    r65.0<0;1,0>:d    2:w               {Compacted,$2.src}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r14.0<1>:ud   r7.0<0;1,0>:ud    0x200:ud              {AccWrEn}
(W)     shr (1|M0)               r76.0<1>:ud   r9.0<0;1,0>:ud    30:w               {$4.src}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r16.0<1>:ud   r12.0<0;1,0>:ud   0x200:ud              {AccWrEn,I@6}
(W)     shl (1|M0)               r77.0<1>:d    r11.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r18.0<1>:ud   r7.0<0;1,0>:ud    0x400:ud              {AccWrEn}
(W)     or (1|M0)                r73.0<1>:d    r69.0<0;1,0>:d    r68.0<0;1,0>:d   {Compacted,I@7}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r20.0<1>:ud   r12.0<0;1,0>:ud   0x400:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$5.src}
(W)     or (1|M0)                r81.0<1>:d    r77.0<0;1,0>:d    r76.0<0;1,0>:d   {Compacted,I@6}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$8.src}
(W)     addc (1|M0)              r22.0<1>:ud   r7.0<0;1,0>:ud    0x600:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$13.src}
(W)     add3 (1|M0)              r78.0<1>:ud   r8.0<0;0>:ud      r73.0<0;0>:ud     r93.2<0>:ud      {I@6}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$12.src}
(W)     addc (1|M0)              r24.0<1>:ud   r12.0<0;1,0>:ud   0x600:ud              {AccWrEn}
(W)     mov (1|M0)               r83.0<2>:f    r7.0<0;1,0>:f                    {Compacted,$14.src}
(W)     mov (1|M0)               r25.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r26.0<1>:ud   r7.0<0;1,0>:ud    0x800:ud              {AccWrEn}
(W)     add3 (1|M0)              r13.0<1>:ud   r13.0<0;0>:ud     r81.0<0;0>:ud     r91.3<0>:ud      {I@7}
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r28.0<1>:ud   r12.0<0;1,0>:ud   0x800:ud              {AccWrEn,$3.src}
(W)     mov (1|M0)               r83.1<2>:d    r78.0<0;1,0>:d                   {I@7}
(W)     mov (1|M0)               r29.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$11.src}
(W)     addc (1|M0)              r30.0<1>:ud   r7.0<0;1,0>:ud    0xA00:ud              {AccWrEn}
(W)     mov (1|M0)               r84.0<2>:f    r14.0<0;1,0>:f                   {Compacted,$6.src}
(W)     mov (1|M0)               r31.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r32.0<1>:ud   r12.0<0;1,0>:ud   0xA00:ud              {AccWrEn}
(W)     add (1|M0)               r84.1<2>:ud   r15.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r33.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r34.0<1>:ud   r7.0<0;1,0>:ud    0xC00:ud              {AccWrEn}
(W)     mov (1|M0)               r47.1<2>:d    r13.0<0;1,0>:d                   {I@7}
(W)     mov (1|M0)               r35.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$1.src}
(W)     addc (1|M0)              r36.0<1>:ud   r12.0<0;1,0>:ud   0xC00:ud              {AccWrEn,$0.src}
(W)     mov (2|M0)               r15.0<1>:f    r83.0<1;1,0>:f                   {Compacted,A@2}
(W)     mov (1|M0)               r37.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r38.0<1>:ud   r7.0<0;1,0>:ud    0xE00:ud              {AccWrEn}
(W)     mov (1|M0)               r48.2<2>:d    r16.0<0;1,0>:d                  
(W)     mov (1|M0)               r39.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r40.0<1>:ud   r12.0<0;1,0>:ud   0xE00:ud              {AccWrEn}
(W)     mov (1|M0)               r85.0<2>:f    r18.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r41.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r42.0<1>:ud   r7.0<0;1,0>:ud    0x1000:ud              {AccWrEn}
(W)     add (1|M0)               r85.1<2>:ud   r19.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r43.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r44.0<1>:ud   r12.0<0;1,0>:ud   0x1000:ud              {AccWrEn}
(W)     add (1|M0)               r48.3<2>:ud   r17.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r45.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r46.0<1>:ud   r7.0<0;1,0>:ud    0x1200:ud              {AccWrEn}
(W)     mov (1|M0)               r3.2<2>:d     r38.0<0;1,0>:d                  
(W)     mov (1|M0)               r47.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r48.0<1>:ud   r12.0<0;1,0>:ud   0x1200:ud              {AccWrEn}
(W)     add (1|M0)               r6.1<2>:ud    r47.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r49.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r50.0<1>:ud   r7.0<0;1,0>:ud    0x1400:ud              {AccWrEn}
(W)     mov (1|M0)               r47.0<2>:f    r12.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r51.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r52.0<1>:ud   r12.0<0;1,0>:ud   0x1400:ud              {AccWrEn}
(W)     add (1|M0)               r3.3<2>:ud    r39.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r53.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r54.0<1>:ud   r7.0<0;1,0>:ud    0x1600:ud              {AccWrEn}
(W)     mov (2|M0)               r18.0<1>:f    r84.0<1;1,0>:f                   {Compacted,F@4}
(W)     mov (1|M0)               r55.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r56.0<1>:ud   r12.0<0;1,0>:ud   0x1600:ud              {AccWrEn}
(W)     mov (1|M0)               r5.2<2>:d     r42.0<0;1,0>:d                  
(W)     mov (1|M0)               r57.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r58.0<1>:ud   r7.0<0;1,0>:ud    0x1800:ud              {AccWrEn}
(W)     add (1|M0)               r5.3<2>:ud    r43.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r59.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r60.0<1>:ud   r12.0<0;1,0>:ud   0x1800:ud              {AccWrEn}
(W)     add (1|M0)               r9.1<2>:ud    r59.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r61.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r62.0<1>:ud   r7.0<0;1,0>:ud    0x1A00:ud              {AccWrEn}
(W)     mov (1|M0)               r59.0<2>:f    r60.0<0;1,0>:f                   {Compacted,A@3}
(W)     mov (1|M0)               r63.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r64.0<1>:ud   r12.0<0;1,0>:ud   0x1A00:ud              {AccWrEn}
(W)     add (1|M0)               r10.1<2>:ud   r63.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r66.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r67.0<1>:ud   r7.0<0;1,0>:ud    0x1C00:ud              {AccWrEn}
(W)     mov (1|M0)               r60.0<2>:f    r64.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (1|M0)               r70.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r71.0<1>:ud   r12.0<0;1,0>:ud   0x1C00:ud              {AccWrEn}
(W)     send.ugm (1|M0)          r63      r15     null:0  0x0            0x0220D580           {A@1,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r74.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r75.0<1>:ud   r7.0<0;1,0>:ud    0x1E00:ud              {AccWrEn}
(W)     mov (1|M0)               r49.2<2>:d    r20.0<0;1,0>:d                  
(W)     mov (1|M0)               r79.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r82.0<1>:ud   r12.0<0;1,0>:ud   0x1E00:ud              {AccWrEn}
(W)     mov (2|M0)               r12.0<1>:f    r47.0<1;1,0>:f                   {Compacted,I@1}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r49.3<2>:ud   r21.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     add (1|M0)               r50.1<2>:ud   r25.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     add (1|M0)               r51.1<2>:ud   r29.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r88.0<2>:f    r30.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r88.1<2>:ud   r31.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted}
(W)     add (1|M0)               r52.3<2>:ud   r33.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     add (1|M0)               r53.3<2>:ud   r37.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     add (1|M0)               r54.1<2>:ud   r41.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     mov (2|M0)               r19.0<1>:f    r85.0<1;1,0>:f                   {Compacted}
(W)     add (1|M0)               r55.1<2>:ud   r45.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     add (1|M0)               r56.3<2>:ud   r49.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     add (1|M0)               r7.1<2>:ud    r51.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted}
(W)     add (1|M0)               r57.3<2>:ud   r53.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     add (1|M0)               r58.1<2>:ud   r57.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     add (1|M0)               r59.1<2>:ud   r61.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     add (1|M0)               r60.1<2>:ud   r66.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     send.ugm (1|M0)          r65      r18     null:0  0x0            0x0220D580           {A@1,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     add (1|M0)               r61.1<2>:ud   r74.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     add (1|M0)               r62.1<2>:ud   r14.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     mov (2|M0)               r30.0<1>:ud   r3.2<1;1,0>:ud                   {F@2}
(W)     mov (2|M0)               r31.0<1>:ud   r5.2<1;1,0>:ud                  
(W)     mov (1|M0)               r51.0<2>:f    r28.0<0;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r28      r12     null:0  0x0            0x0220D580           {A@1,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r13.0<1>:ud   r48.2<1;1,0>:ud                 
(W)     send.ugm (1|M0)          r80      r31     null:0  0x0            0x0220D580           {A@2,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     add (1|M0)               r86.1<2>:ud   r23.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted}
(W)     add (1|M0)               r87.1<2>:ud   r27.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted}
(W)     add (1|M0)               r2.1<2>:ud    r35.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted}
(W)     add (1|M0)               r8.1<2>:ud    r55.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r11.0<2>:f    r67.0<0;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r67      r19     null:0  0x0            0x0220D580           {A@1,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     add (1|M0)               r11.1<2>:ud   r70.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted}
(W)     add (1|M0)               r12.3<2>:ud   r79.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,$10.src}
(W)     send.ugm (1|M0)          r78      r30     null:0  0x0            0x0220D580           {A@1,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.allrd                           ($2,$8)                
(W)     send.ugm (1|M0)          r30      r13     null:0  0x0            0x0220D580           {$3} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r14.0<1>:ud   r49.2<1;1,0>:ud                 
(W)     mov (1|M0)               r52.2<2>:d    r32.0<0;1,0>:d                  
(W)     send.ugm (1|M0)          r32      r14     null:0  0x0            0x0220D580           {A@1,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r86.0<2>:f    r22.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r87.0<2>:f    r26.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r2.0<2>:f     r34.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r46.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r54.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r9.0<2>:f     r58.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r10.0<2>:f    r62.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r7.0<2>:f     r50.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r12.2<2>:d    r75.0<0;1,0>:d                  
(W)     mov (1|M0)               r53.2<2>:d    r36.0<0;1,0>:d                  
(W)     mov (1|M0)               r56.2<2>:d    r48.0<0;1,0>:d                  
(W)     mov (1|M0)               r57.2<2>:d    r52.0<0;1,0>:d                  
(W)     mov (1|M0)               r61.0<2>:f    r71.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r55.0<2>:f    r44.0<0;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r43.0<1>:f    r11.0<1;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r22.0<1>:f    r86.0<1;1,0>:f                   {Compacted,F@7}
(W)     mov (2|M0)               r26.0<1>:f    r88.0<1;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r23.0<1>:f    r87.0<1;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r27.0<1>:f    r2.0<1;1,0>:f                    {Compacted}
(W)     mov (2|M0)               r34.0<1>:f    r6.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r54.0<2>:f    r40.0<0;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r38.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r58.0<2>:f    r56.0<0;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r39.0<1>:f    r9.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r62.0<2>:f    r82.0<0;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r42.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r50.0<2>:f    r24.0<0;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r35.0<1>:f    r7.0<1;1,0>:f                    {Compacted}
(W)     mov (2|M0)               r46.0<1>:ud   r12.2<1;1,0>:ud                  {I@4}
(W)     send.ugm (1|M0)          r69      r22     null:0  0x0            0x0220D580           {$15} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r74      r26     null:0  0x0            0x0220D580           {$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r71      r23     null:0  0x0            0x0220D580           {A@7,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r76      r27     null:0  0x0            0x0220D580           {A@7,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r86      r38     null:0  0x0            0x0220D580           {A@7,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r8       r43     null:0  0x0            0x0220D580           {A@5,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r82      r34     null:0  0x0            0x0220D580           {A@4,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r88      r39     null:0  0x0            0x0220D580           {$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r6       r42     null:0  0x0            0x0220D580           {A@1,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r84      r35     null:0  0x0            0x0220D580           {$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r10      r46     null:0  0x0            0x0220D580           {A@1,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r25.0<1>:f    r60.0<1;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r16.0<1>:f    r51.0<1;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r17.0<1>:ud   r52.2<1;1,0>:ud                 
(W)     mov (2|M0)               r18.0<1>:ud   r53.2<1;1,0>:ud                  {$7.src}
(W)     mov (2|M0)               r21.0<1>:ud   r56.2<1;1,0>:ud                 
(W)     mov (2|M0)               r20.0<1>:f    r55.0<1;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r19.0<1>:f    r54.0<1;1,0>:f                   {Compacted,$12.src}
(W)     mov (2|M0)               r24.0<1>:f    r59.0<1;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r15.0<1>:f    r50.0<1;1,0>:f                   {Compacted,$9.src}
(W)     mov (2|M0)               r22.0<1>:ud   r57.2<1;1,0>:ud                  {$15.src}
(W)     mov (2|M0)               r26.0<1>:f    r61.0<1;1,0>:f                   {Compacted,$0.src}
(W)     mov (2|M0)               r23.0<1>:f    r58.0<1;1,0>:f                   {Compacted,$1.src}
(W)     mov (2|M0)               r27.0<1>:f    r62.0<1;1,0>:f                   {Compacted,$6.src}
(W)     send.ugm (1|M0)          r36      r16     null:0  0x0            0x0220D580           {A@7,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,I@4}
        sync.allrd                           ($4,$14)                
(W)     send.ugm (1|M0)          r38      r17     null:0  0x0            0x0220D580           {$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,I@3}
(W)     send.ugm (1|M0)          r40      r18     null:0  0x0            0x0220D580           {$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,I@2}
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.ugm (1|M0)          r46      r21     null:0  0x0            0x0220D580           {$3} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r44      r20     null:0  0x0            0x0220D580           {A@7,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r54      r25     null:0  0x0            0x0220D580           {A@6,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.allrd                           ($5,$9)                
(W)     send.ugm (1|M0)          r42      r19     null:0  0x0            0x0220D580           {$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r52      r24     null:0  0x0            0x0220D580           {A@5,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.allrd                           ($7,$13)                
(W)     send.ugm (1|M0)          r34      r15     null:0  0x0            0x0220D580           {A@4,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r48      r22     null:0  0x0            0x0220D580           {$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r56      r26     null:0  0x0            0x0220D580           {A@3,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r50      r23     null:0  0x0            0x0220D580           {A@2,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r58      r27     null:0  0x0            0x0220D580           {A@1,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     addc (1|M0)              r60.0<1>:ud   r3.0<0;1,0>:ud    r93.4<0;1,0>:ud  {AccWrEn}
        sync.allrd                           ($6,$11)                
        mul (16|M0)              r14.0<1>:f    r63.0<1;1,0>:f    r92.5<0;1,0>:f   {Compacted,$9.dst}
(W)     mov (1|M0)               r61.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r62.0<1>:ud   r60.0<0;1,0>:ud   0x200:ud              {AccWrEn,I@2}
        sync.allrd                           ($8,$12)                
        mul (16|M0)              r16.0<1>:f    r65.0<1;1,0>:f    r92.5<0;1,0>:f   {Compacted,$7.dst}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r60.0<0;1,0>:ud   0x400:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (16|M0)              r14.0<1>:f    r14.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted,F@2}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r26.0<1>:ud   r60.0<0;1,0>:ud   0x600:ud              {AccWrEn,$5.src}
        sync.allrd                           ($0,$2)                
        mul (16|M0)              r18.0<1>:f    r67.0<1;1,0>:f    r92.5<0;1,0>:f   {Compacted,$12.dst}
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$4.src}
(W)     addc (1|M0)              r28.0<1>:ud   r60.0<0;1,0>:ud   0x800:ud              {AccWrEn,F@2}
        mul (16|M0)              r16.0<1>:f    r16.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,$3.dst}
(W)     mov (1|M0)               r29.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r30.0<1>:ud   r60.0<0;1,0>:ud   0xA00:ud              {AccWrEn,F@1}
        mul (16|M0)              r18.0<1>:f    r18.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$11.dst}
(W)     mov (1|M0)               r31.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r32.0<1>:ud   r60.0<0;1,0>:ud   0xC00:ud              {AccWrEn,F@1}
(W)     add3 (1|M0)              r13.0<1>:ud   r61.0<0;0>:ud     r73.0<0;0>:ud     r93.5<0>:ud     
(W)     mov (1|M0)               r33.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r61.0<1>:ud   r60.0<0;1,0>:ud   0xE00:ud              {AccWrEn}
(W)     mov (1|M0)               r21.0<2>:f    r62.0<0;1,0>:f                   {Compacted,$3.src}
(W)     mov (1|M0)               r62.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     addc (1|M0)              r63.0<1>:ud   r60.0<0;1,0>:ud   0x1000:ud              {AccWrEn}
(W)     mov (1|M0)               r20.0<2>:f    r60.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r64.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r65.0<1>:ud   r60.0<0;1,0>:ud   0x1200:ud              {AccWrEn}
(W)     mov (1|M0)               r20.1<2>:d    r13.0<0;1,0>:d                   {I@7}
(W)     mov (1|M0)               r66.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r67.0<1>:ud   r60.0<0;1,0>:ud   0x1400:ud              {AccWrEn}
(W)     mov (1|M0)               r22.0<2>:f    r3.0<0;1,0>:f                    {Compacted,$14.src}
(W)     mov (1|M0)               r68.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r73.0<1>:ud   r60.0<0;1,0>:ud   0x1600:ud              {AccWrEn}
(W)     add (1|M0)               r21.1<2>:ud   r2.0<0;1,0>:ud    r13.0<0;1,0>:ud  {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (2|M0)               r23.0<1>:f    r20.0<1;1,0>:f                   {Compacted,A@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r60.0<0;1,0>:ud   0x1800:ud              {AccWrEn,F@2}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r23     r14:2   0x0            0x0200C784           {$9} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(W)     add (1|M0)               r22.1<2>:ud   r12.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r24.0<1>:f    r21.0<1;1,0>:f                   {Compacted,I@4}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r14.0<1>:ud   r60.0<0;1,0>:ud   0x1A00:ud              {AccWrEn,$9.src}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r24     r16:2   0x0            0x0200C784           {$7} // wr:1+2, rd:0; store.ugm.d64x8t.a64
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (2|M0)               r25.0<1>:f    r22.0<1;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r16.0<1>:ud   r60.0<0;1,0>:ud   0x1C00:ud              {AccWrEn,$7.src}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r25     r18:2   0x0            0x0200C784           {$10} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(W)     add (1|M0)               r92.6<1>:d    r92.6<0;1,0>:d    2048:w              
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r18.0<1>:ud   r60.0<0;1,0>:ud   0x1E00:ud              {AccWrEn,$10.src}
(W)     or (1|M0)                r20.0<1>:d    r92.6<0;1,0>:d    1920:w               {Compacted,I@3}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.2<2>:d    r61.0<0;1,0>:d                  
(W)     add (1|M0)               r12.3<2>:ud   r62.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r13.2<2>:d    r63.0<0;1,0>:d                  
(W)     add (1|M0)               r13.3<2>:ud   r64.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     add (1|M0)               r14.3<2>:ud   r66.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r14.2<2>:d    r65.0<0;1,0>:d                  
(W)     add (1|M0)               r15.3<2>:ud   r68.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r15.2<2>:d    r67.0<0;1,0>:d                  
        mul (16|M0)              r23.0<1>:f    r71.0<1;1,0>:f    r92.5<0;1,0>:f   {Compacted,$1.dst}
(W)     add (1|M0)               r16.3<2>:ud   r2.0<0;1,0>:ud    r13.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r16.2<2>:d    r73.0<0;1,0>:d                  
(W)     add (1|M0)               r17.3<2>:ud   r12.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r17.2<2>:d    r3.0<0;1,0>:d                   
        mul (16|M0)              r21.0<1>:f    r69.0<1;1,0>:f    r92.5<0;1,0>:f   {Compacted,$15.dst}
(W)     add (1|M0)               r18.3<2>:ud   r15.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r18.2<2>:d    r14.0<0;1,0>:d                  
(W)     mov (1|M0)               r19.2<2>:d    r16.0<0;1,0>:d                  
(W)     add (1|M0)               r19.3<2>:ud   r17.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r20.2<2>:d    r18.0<0;1,0>:d                  
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r20.0<0;1,0>:ud   r4.6<0;1,0>:ud  
(W)     add (1|M0)               r20.3<2>:ud   r19.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
        mul (16|M0)              r71.0<1>:f    r76.0<1;1,0>:f    r92.5<0;1,0>:f   {Compacted,$6.dst}
        mul (16|M0)              r69.0<1>:f    r74.0<1;1,0>:f    r92.5<0;1,0>:f   {Compacted,$0.dst}
        mul (16|M0)              r76.0<1>:f    r80.0<1;1,0>:f    r92.5<0;1,0>:f   {Compacted,$8.dst}
        mul (16|M0)              r74.0<1>:f    r78.0<1;1,0>:f    r92.5<0;1,0>:f   {Compacted,$2.dst}
        mul (16|M0)              r80.0<1>:f    r84.0<1;1,0>:f    r92.5<0;1,0>:f   {Compacted,$7.dst}
        mul (16|M0)              r78.0<1>:f    r82.0<1;1,0>:f    r92.5<0;1,0>:f   {Compacted,$13.dst}
        mul (16|M0)              r84.0<1>:f    r88.0<1;1,0>:f    r92.5<0;1,0>:f   {Compacted,$4.dst}
        mul (16|M0)              r82.0<1>:f    r86.0<1;1,0>:f    r92.5<0;1,0>:f   {Compacted,$14.dst}
        mul (16|M0)              r88.0<1>:f    r8.0<1;1,0>:f     r92.5<0;1,0>:f   {Compacted,$5.dst}
        mul (16|M0)              r86.0<1>:f    r6.0<1;1,0>:f     r92.5<0;1,0>:f   {Compacted,$9.dst}
(W)     add (1|M0)               r8.1<2>:ud    r27.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted,F@2}
(W)     mov (1|M0)               r8.0<2>:f     r26.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r9.1<2>:ud    r29.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r9.0<2>:f     r28.0<0;1,0>:f                   {Compacted}
        mul (16|M0)              r6.0<1>:f     r10.0<1;1,0>:f    r92.5<0;1,0>:f   {Compacted,$10.dst}
(W)     add (1|M0)               r10.1<2>:ud   r31.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted,F@1}
(W)     mov (1|M0)               r10.0<2>:f    r30.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r11.1<2>:ud   r33.0<0;1,0>:ud   r13.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r11.0<2>:f    r32.0<0;1,0>:f                   {Compacted}
        mul (16|M0)              r23.0<1>:f    r23.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted,$8.dst}
        mul (16|M0)              r21.0<1>:f    r21.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,$6.dst}
        mul (16|M0)              r71.0<1>:f    r71.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,$2.dst}
        mul (16|M0)              r69.0<1>:f    r69.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,$12.dst}
        mul (16|M0)              r76.0<1>:f    r76.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted,$11.dst}
        mul (16|M0)              r74.0<1>:f    r74.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,$0.dst}
        mul (16|M0)              r80.0<1>:f    r80.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted,$14.dst}
        mul (16|M0)              r78.0<1>:f    r78.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,$3.dst}
        mul (16|M0)              r84.0<1>:f    r84.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,$1.dst}
        mul (16|M0)              r82.0<1>:f    r82.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,$13.dst}
        mul (16|M0)              r88.0<1>:f    r88.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted,$5.dst}
        mul (16|M0)              r86.0<1>:f    r86.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,$15.dst}
(W)     mov (2|M0)               r25.0<1>:f    r8.0<1;1,0>:f                    {Compacted,I@4}
(W)     mov (2|M0)               r29.0<1>:ud   r12.2<1;1,0>:ud                 
(W)     mov (2|M0)               r26.0<1>:f    r9.0<1;1,0>:f                    {Compacted,I@4}
        mul (16|M0)              r6.0<1>:f     r6.0<1;1,0>:f     r58.0<1;1,0>:f   {Compacted,$4.dst}
(W)     mov (2|M0)               r31.0<1>:ud   r14.2<1;1,0>:ud                 
(W)     mov (2|M0)               r30.0<1>:ud   r13.2<1;1,0>:ud                 
(W)     mov (2|M0)               r27.0<1>:f    r10.0<1;1,0>:f                   {Compacted,I@5}
(W)     mov (2|M0)               r33.0<1>:ud   r16.2<1;1,0>:ud                 
(W)     mov (2|M0)               r32.0<1>:ud   r15.2<1;1,0>:ud                 
(W)     mov (2|M0)               r28.0<1>:f    r11.0<1;1,0>:f                   {Compacted,I@6}
(W)     mov (2|M0)               r36.0<1>:ud   r19.2<1;1,0>:ud                 
(W)     mov (2|M0)               r37.0<1>:ud   r20.2<1;1,0>:ud                 
(W)     mov (2|M0)               r34.0<1>:ud   r17.2<1;1,0>:ud                 
(W)     mov (2|M0)               r35.0<1>:ud   r18.2<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,F@5}
(W)     send.ugm (1|M0)          null     r25     r21:2   0x0            0x0200C784           {$8} // wr:1+2, rd:0; store.ugm.d64x8t.a64
        sync.nop                             null                             {Compacted,F@4}
(W)     send.ugm (1|M0)          null     r26     r23:2   0x0            0x0200C784           {$12} // wr:1+2, rd:0; store.ugm.d64x8t.a64
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          null     r27     r69:2   0x0            0x0200C784           {$2} // wr:1+2, rd:0; store.ugm.d64x8t.a64
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r28     r71:2   0x0            0x0200C784           {$3} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(W)     send.ugm (1|M0)          null     r29     r74:2   0x0            0x0200C784           {A@7,$11} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(W)     send.ugm (1|M0)          null     r30     r76:2   0x0            0x0200C784           {A@7,$4} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(W)     send.ugm (1|M0)          null     r31     r78:2   0x0            0x0200C784           {$13} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(W)     send.ugm (1|M0)          null     r32     r80:2   0x0            0x0200C784           {A@5,$5} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(W)     send.ugm (1|M0)          null     r33     r82:2   0x0            0x0200C784           {$14} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(W)     send.ugm (1|M0)          null     r34     r84:2   0x0            0x0200C784           {A@2,$6} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(W)     send.ugm (1|M0)          null     r35     r86:2   0x0            0x0200C784           {A@1,$1} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(W)     send.ugm (1|M0)          null     r36     r88:2   0x0            0x0200C784           {$0} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(W)     send.ugm (1|M0)          null     r37     r6:2    0x0            0x0200C784           {$15} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(f0.1)  goto.b (16|M0)                       L8056                  L3912                
L8056:
        join (16|M0)                         L8072                                
L8072:
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r92.6<0;1,0>:ud   r4.6<0;1,0>:ud   {$10.dst}
(~f0.1) goto (16|M0)                         L8776                  L8776                
L8104:
        mov (16|M0)              r102.0<1>:d   r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r93.6<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r93.7<1>:d    r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r94.1<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r94.2<1>:d    r4.5<0;1,0>:d                   
L8184:
(W)     add (1|M0)               r2.0<1>:d     r92.0<0;1,0>:d    r92.6<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r92.6<1>:d    r92.6<0;1,0>:d    128:w              
        sync.nop                             null                             {Compacted,$15.src}
        addc (8|M0)              r6.0<1>:ud    r102.0<1;1,0>:ud  r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r92.6<0;1,0>:ud   r4.6<0;1,0>:ud   {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r103.0<1;1,0>:ud  r2.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r10.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted,I@1}
        mov (8|M8)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r93.6<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        shr (16|M0)              r6.0<1>:ud    r6.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r93.6<0;1,0>:ud  {AccWrEn}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@5}
        mov (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r10.0<1;1,0>:ud   r94.0<0;1,0>:ud  {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        or (16|M0)               r21.0<1>:d    r8.0<1;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r11.0<1;1,0>:ud   r94.0<0;1,0>:ud  {AccWrEn}
        sync.allrd                           ($2,$12)                
        add3 (8|M0)              r26.1<2>:ud   r14.0<1;0>:ud     r21.0<1;0>:ud     r93.7<0>:ud      {I@3}
        sync.nop                             null                             {Compacted,$11.src}
        add3 (8|M8)              r28.1<2>:ud   r15.0<1;0>:ud     r22.0<1;0>:ud     r93.7<0>:ud      {$3.src}
        mov (8|M0)               r26.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        mov (8|M8)               r28.0<2>:d    r13.0<1;1,0>:d                  
        sync.allrd                           ($1,$6)                
        add3 (8|M0)              r34.1<2>:ud   r25.0<1;0>:ud     r21.0<1;0>:ud     r91.6<0>:ud      {I@7}
        sync.allrd                           ($5,$14)                
        send.ugm (16|M0)         r32      r26     null:0  0x0            0x08200580           {A@2,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r36.1<2>:ud   r31.0<1;0>:ud     r22.0<1;0>:ud     r91.6<0>:ud      {$0.src}
        mov (8|M0)               r34.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M8)               r36.0<2>:d    r17.0<1;1,0>:d                  
        addc (8|M0)              r40.0<1>:ud   r10.0<1;1,0>:ud   r94.1<0;1,0>:ud  {AccWrEn,Compacted}
        send.ugm (16|M0)         r38      r34     null:0  0x0            0x08200580           {A@2,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r43.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r41.0<1>:ud   r11.0<1;1,0>:ud   r94.1<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M0)              r48.1<2>:ud   r43.0<1;0>:ud     r21.0<1;0>:ud     r94.2<0>:ud      {I@2}
        mov (8|M8)               r47.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r48.0<2>:d    r40.0<1;1,0>:d                  
        add3 (8|M8)              r50.1<2>:ud   r47.0<1;0>:ud     r22.0<1;0>:ud     r94.2<0>:ud      {I@2}
        mov (8|M8)               r50.0<2>:d    r41.0<1;1,0>:d                  
        mul (16|M0)              acc0.0<1>:f   r32.0<1;1,0>:f    r92.5<0;1,0>:f   {Compacted,$10.dst}
        mul (16|M0)              r44.0<1>:f    acc0.0<1;1,0>:f   r38.0<1;1,0>:f   {Compacted,$11.dst}
        send.ugm (16|M0)         null     r48     r44:2   0x0            0x08000584           {A@1,$9} // wr:4+2, rd:0; store.ugm.d32.a64
(f0.0)  goto.b (16|M0)                       L8776                  L8184                
L8776:
        join (16|M0)                         L8792                                
L8792:
(W)     mov (8|M0)               r127.0<1>:f   r90.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L8816:
(W)     mov (16|M0)              null<1>:ud    0x5945F0C8:ud                             
(W)     mov (16|M0)              null<1>:ud    0xB7944FEB:ud                             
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
