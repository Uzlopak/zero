// hc_norm variant block-grf256: the block .cl compiled with -cl-intel-256-GRF-per-thread (ocloc output, not hand-edited).
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r255.2<1>:ud  r255.2<0;0>:ud    r255.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r255    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r255    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r214.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r217.0<1>:d   r214.1<0;1,0>:d                  {A@1}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r5.0<0;1,0>:d     0:w               {$2.dst}
(W)     mov (1|M0)               r217.4<2>:b   r214.8<0;1,0>:b                 
(W)     mul (1|M0)               acc0.0<1>:d   r217.0<0;1,0>:d   r4.12<0;1,0>:uw  {Compacted,I@3}
(W)     mach (1|M0)              r218.0<1>:d   r217.0<0;1,0>:d   r4.6<0;1,0>:d    {Compacted}
(~f1.1) goto (16|M0)                         L400                  L400                
L368:
(W)     mov (1|M0)               r217.2<1>:d   -1:w                              
        goto (16|M0)                         L400                  L744                
L400:
        join (16|M0)                         L744                                
L416:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               r2.0<1>:f     r5.0<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r8.0<1>:f     0xB4C00000:f                               {Compacted}
(W)     mov (1|M0)               r6.0<1>:f     r217.0<0;1,0>:ud                 {Compacted}
(W)     math.inv (1|M0)          r7.0<1>:f     r2.0<0;1,0>:f                    {@3,$3}
(W)     mov (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:f                    {$1.dst}
(W)     mov (1|M0)               r11.0<1>:ud   r6.0<0;1,0>:f                    {F@1}
(W)     mad (1|M0)               r9.0<1>:f     r7.0<0;0>:f       r8.0<0;0>:f       r7.0<0>:f        {Compacted,$3.dst}
(W)     add (1|M0)               r5.4<1>:d     r5.0<0;1,0>:d     -r3.0<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r5.5<1>:d     r217.0<0;1,0>:d   -r11.0<0;1,0>:d  {Compacted,I@2}
(W)     mul (1|M0)               r10.0<1>:f    r6.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r13.0<1>:f    r5.4<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r13.1<1>:f    r5.5<0;1,0>:ud                   {I@1}
(W)     mov (1|M0)               r12.0<1>:ud   r10.0<0;1,0>:f                   {F@3}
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
(W)     add (1|M0)               r23.0<1>:d    r217.0<0;1,0>:d   -r22.0<0;1,0>:d  {Compacted,I@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:ud    r23.0<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(W&~f1.0) sel (1|M0)             r24.0<1>:d    r5.0<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r217.2<1>:d   r217.0<0;0>:d     -r22.0<0;0>:d     -r24.0<0>:d      {I@1}
L744:
        join (16|M0)                         L760                                
L760:
(W)     mul (1|M0)               acc0.0<1>:ud  r217.2<0;1,0>:ud  r4.12<0;1,0>:uw  {I@2}
(W)     shl (1|M0)               r217.4<1>:d   r218.0<0;1,0>:d   2:w               {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r4.6<0;1,0>:ud    0x780:uw             
(W)     mach (1|M0)              r3.0<1>:ud    r217.2<0;1,0>:ud  r4.6<0;1,0>:ud   {AccWrEn,$1.dst}
(W)     shr (1|M0)               r217.5<1>:ud  r218.0<0;1,0>:ud  30:w              
(W)     mov (1|M0)               r217.7<1>:d   r217.4<0;1,0>:ub                
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$0.dst}
(W)     shl (1|M0)               r7.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@4}
(W)     shl (1|M0)               r5.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r219.0<1>:ud  r5.1<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r9.0<1>:d     r7.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     subb (1|M0)              r220.0<1>:ud  r219.0<0;1,0>:ud  r217.4<0;1,0>:ud {AccWrEn,I@3}
(W)     add3 (1|M0)              r217.3<1>:ud  r11.0<0;0>:ud     r9.0<0;0>:ud      r4.3<0>:ud       {I@2}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r217.6<1>:ud  -r12.0<0;0>:ud    r217.3<0;0>:ud    -r217.5<0>:ud    {I@1}
(f0.0)  goto (16|M0)                         L1032                  L1032                
L992:
        mov (16|M0)              r221.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r218.1<1>:d   0:w                              
        goto (16|M0)                         L1032                  L2648                
L1032:
        join (16|M0)                         L2648                                
L1048:
(W)     addc (1|M0)              r2.0<1>:ud    r217.4<0;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r6.0<1>:d     r217.7<0;1,0>:d   6:w               {Compacted}
        mov (16|M0)              r221.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r218.1<1>:d   0:w                              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r223.0<1>:ud  r2.0<0;1,0>:ud    r6.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     add3 (1|M0)              r5.1<1>:ud    r3.0<0;0>:ud      r217.5<0;0>:ud    r4.1<0>:ud       {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r218.2<1>:ud  r7.0<0;1,0>:ud    r5.1<0;1,0>:ud   {I@1}
L1160:
(W)     shl (1|M0)               r2.0<1>:d     r218.1<0;1,0>:d   2:w               {Compacted}
(W)     shr (1|M0)               r5.1<1>:ud    r218.1<0;1,0>:ud  30:w              
(W)     add (1|M0)               r218.1<1>:d   r218.1<0;1,0>:d   2048:w              
(W)     addc (1|M0)              r3.0<1>:ud    r223.0<0;1,0>:ud  r2.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     or (1|M0)                r163.0<1>:d   r218.1<0;1,0>:d   1920:w               {Compacted,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r3.0<0;1,0>:ud    0x200:ud              {AccWrEn,I@3}
(W)     mov (1|M0)               r9.0<2>:f     r3.0<0;1,0>:f                    {Compacted}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r163.0<0;1,0>:ud  r4.6<0;1,0>:ud   {I@3}
(W)     add3 (1|M0)              r7.0<1>:ud    r6.0<0;0>:ud      r218.2<0;0>:ud    r5.1<0>:ud       {I@3}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r3.0<0;1,0>:ud    0x400:ud              {AccWrEn}
(W)     mov (1|M0)               r13.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@5}
(W)     mov (1|M0)               r9.1<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add (1|M0)               r13.1<2>:ud   r10.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r15.0<1>:ud   r3.0<0;1,0>:ud    0x600:ud              {AccWrEn}
(W)     mov (1|M0)               r19.0<2>:f    r11.0<0;1,0>:f                   {Compacted,I@5}
(W)     mov (2|M0)               r12.0<1>:f    r9.0<1;1,0>:f                    {Compacted,A@3}
(W)     mov (2|M0)               r18.0<1>:f    r13.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r19.1<2>:ud   r14.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r21.0<1>:ud   r3.0<0;1,0>:ud    0x800:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r16      r12     null:0  0x0            0x0220D580           {$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r22      r18     null:0  0x0            0x0220D580           {$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r25.0<2>:f    r15.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (2|M0)               r24.0<1>:f    r19.0<1;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r27.0<1>:ud   r3.0<0;1,0>:ud    0xA00:ud              {AccWrEn}
(W)     add (1|M0)               r25.1<2>:ud   r20.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@4}
(W)     mov (1|M0)               r31.0<2>:f    r21.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r28      r24     null:0  0x0            0x0220D580           {$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     add (1|M0)               r31.1<2>:ud   r26.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               r32.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r33.0<1>:ud   r3.0<0;1,0>:ud    0xC00:ud              {AccWrEn}
(W)     mov (2|M0)               r30.0<1>:f    r25.0<1;1,0>:f                   {Compacted,I@4}
(W)     mov (1|M0)               r37.0<2>:f    r27.0<0;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r36.0<1>:f    r31.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r37.1<2>:ud   r32.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r38.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r39.0<1>:ud   r3.0<0;1,0>:ud    0xE00:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@3}
(W)     send.ugm (1|M0)          r34      r30     null:0  0x0            0x0220D580           {$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r40      r36     null:0  0x0            0x0220D580           {$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r43.0<2>:f    r33.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (2|M0)               r42.0<1>:f    r37.0<1;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r44.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r45.0<1>:ud   r3.0<0;1,0>:ud    0x1000:ud              {AccWrEn}
(W)     add (1|M0)               r43.1<2>:ud   r38.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@4}
(W)     mov (1|M0)               r49.0<2>:f    r39.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r46      r42     null:0  0x0            0x0220D580           {$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     add (1|M0)               r49.1<2>:ud   r44.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               r50.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r51.0<1>:ud   r3.0<0;1,0>:ud    0x1200:ud              {AccWrEn}
(W)     mov (2|M0)               r48.0<1>:f    r43.0<1;1,0>:f                   {Compacted,I@4}
(W)     mov (1|M0)               r55.0<2>:f    r45.0<0;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r54.0<1>:f    r49.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r55.1<2>:ud   r50.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r56.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r57.0<1>:ud   r3.0<0;1,0>:ud    0x1400:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@3}
(W)     send.ugm (1|M0)          r52      r48     null:0  0x0            0x0220D580           {$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r58      r54     null:0  0x0            0x0220D580           {$11} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r61.0<2>:f    r51.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (2|M0)               r60.0<1>:f    r55.0<1;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r62.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r63.0<1>:ud   r3.0<0;1,0>:ud    0x1600:ud              {AccWrEn}
(W)     add (1|M0)               r61.1<2>:ud   r56.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@4}
(W)     mov (1|M0)               r67.0<2>:f    r57.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r64      r60     null:0  0x0            0x0220D580           {$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     add (1|M0)               r67.1<2>:ud   r62.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               r68.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r69.0<1>:ud   r3.0<0;1,0>:ud    0x1800:ud              {AccWrEn}
(W)     mov (2|M0)               r66.0<1>:f    r61.0<1;1,0>:f                   {Compacted,I@4}
(W)     mov (1|M0)               r73.0<2>:f    r63.0<0;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r72.0<1>:f    r67.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r73.1<2>:ud   r68.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     mov (1|M0)               r74.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r75.0<1>:ud   r3.0<0;1,0>:ud    0x1A00:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@3}
(W)     send.ugm (1|M0)          r70      r66     null:0  0x0            0x0220D580           {$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r76      r72     null:0  0x0            0x0220D580           {$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r79.0<2>:f    r69.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (2|M0)               r78.0<1>:f    r73.0<1;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r80.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r81.0<1>:ud   r3.0<0;1,0>:ud    0x1C00:ud              {AccWrEn}
(W)     add (1|M0)               r79.1<2>:ud   r74.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@4}
(W)     mov (1|M0)               r85.0<2>:f    r75.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r82      r78     null:0  0x0            0x0220D580           {$15} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     add (1|M0)               r85.1<2>:ud   r80.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               r86.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (2|M0)               r84.0<1>:f    r79.0<1;1,0>:f                   {Compacted,I@3}
(W)     addc (1|M0)              r87.0<1>:ud   r3.0<0;1,0>:ud    0x1E00:ud              {AccWrEn}
(W)     mov (1|M0)               r91.0<2>:f    r81.0<0;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r90.0<1>:f    r85.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r91.1<2>:ud   r86.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     send.ugm (1|M0)          r88      r84     null:0  0x0            0x0220D580           {A@3,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r92.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r96.0<2>:f    r87.0<0;1,0>:f                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r93      r90     null:0  0x0            0x0220D580           {$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r95.0<1>:f    r91.0<1;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r96.1<2>:ud   r92.0<0;1,0>:ud   r7.0<0;1,0>:ud   {Compacted,I@1}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r97      r95     null:0  0x0            0x0220D580           {$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r99.0<1>:f    r96.0<1;1,0>:f                   {Compacted,I@1}
(W)     send.ugm (1|M0)          r100     r99     null:0  0x0            0x0220D580           {A@1,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mad (16|M0)              acc0.0<1>:f   r221.0<1;0>:f     r16.0<1;0>:f      r16.0<1>:f       {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r22.0<1>:f       {$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r28.0<1>:f       {$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r34.0<1>:f       {$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r40.0<1>:f       {$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r46.0<1>:f       {$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r52.0<1;0>:f      r52.0<1>:f       {$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r58.0<1>:f       {$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r64.0<1>:f       {$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r70.0<1>:f       {$13.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r76.0<1;0>:f      r76.0<1>:f       {$14.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r82.0<1>:f       {$15.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r88.0<1>:f       {$0.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r93.0<1;0>:f      r93.0<1>:f       {$1.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r97.0<1;0>:f      r97.0<1>:f       {$2.dst}
        mad (16|M0)              r221.0<1>:f   acc0.0<1;0>:f     r100.0<1;0>:f     r100.0<1>:f      {$3.dst}
(f1.0)  goto.b (16|M0)                       L2648                  L1160                
L2648:
        join (16|M0)                         L2664                                
L2664:
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r218.1<0;1,0>:ud  r4.6<0;1,0>:ud  
(~f0.1) goto (16|M0)                         L3000                  L3000                
L2696:
        mov (16|M0)              r224.0<1>:d   r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r218.3<1>:d   r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r218.4<1>:d   r4.1<0;1,0>:d                   
L2744:
(W)     add (1|M0)               r2.0<1>:d     r218.0<0;1,0>:d   r218.1<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r218.1<1>:d   r218.1<0;1,0>:d   128:w               {Compacted}
        addc (8|M0)              r6.0<1>:ud    r224.0<1;1,0>:ud  r2.0<0;1,0>:ud   {AccWrEn,Compacted,A@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r218.1<0;1,0>:ud  r4.6<0;1,0>:ud   {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r225.0<1;1,0>:ud  r2.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r10.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted,I@1}
        mov (8|M8)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        shr (16|M0)              r6.0<1>:ud    r6.0<1;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r218.3<0;1,0>:ud {AccWrEn,Compacted,I@3}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@3}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r218.3<0;1,0>:ud {AccWrEn}
        or (16|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@3}
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r16.1<2>:ud   r15.0<1;0>:ud     r8.0<1;0>:ud      r218.4<0>:ud     {I@2}
        mov (8|M0)               r16.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r18.1<2>:ud   r20.0<1;0>:ud     r9.0<1;0>:ud      r218.4<0>:ud     {I@3}
        mov (8|M8)               r18.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         r21      r16     null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        mad (16|M0)              r221.0<1>:f   r221.0<1;0>:f     r21.0<1;0>:f      r21.0<1>:f       {Compacted,$4.dst}
(f1.1)  goto.b (16|M0)                       L3000                  L2744                
L3000:
        join (16|M0)                         L3016                                
L3016:
(W)     mov (16|M0)              r2.0<1>:ud    0x0:ud                             
        mov (16|M0)              r2.0<1>:f     r221.0<1;1,0>:f                  {Compacted,A@1}
(W)     mov (8|M0)               r10.0<1>:w    0x76543210:v                              
(W)     add (8|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
(W)     add (8|M0)               r10.8<1>:w    r10.0<1;1,0>:w    8:w               {I@1}
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r10.0<1;1,0>:w    0:w               {I@2}
(W)     add (4|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r9.0<1>:f     r8.0<0;1,0>:f     r8.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r9.1<1>:f     r8.1<0;1,0>:f     r8.3<0;1,0>:f   
(W)     add (1|M0)               r226.0<1>:f   r9.0<0;1,0>:f     r9.1<0;1,0>:f    {Compacted,F@1}
(~f1.0) goto (16|M0)                         L3200                  L3200                
L3176:
(W)     shl (1|M0)               r2.0<1>:d     r217.7<0;1,0>:d   2:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r226:1  0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L3200:
        join (16|M0)                         L3216                                
L3216:
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.slm (1|M0)          r2       r214    null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                             
(W)     mov (2|M0)               r3.10<1>:ub   r214.11<0;1,0>:ub               
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r6.0<1>:ud    0x0:uw                             
(W)     mov (1|M0)               r9.0<1>:f     r4.6<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
(W)     send.slm (1|M0)          r7       r6      null:0  0x0            0x0210C500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     and (1|M0)    (eq)f1.0   r11.0<1>:d    r9.0<0;1,0>:d     2139095040:d               {F@1}
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r9.0<0;1,0>:d     8388607:d              
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r11.0<0;1,0>:ud   0x64000000:ud              {I@2}
(W&f1.0) sel (1|M0)              r15.0<1>:f    r13.0<0;1,0>:f    1.0:f              
(W&~f0.1) cmp (1|M0)  (eq)f0.1   null<1>:d     r11.0<0;1,0>:d    0:w              
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     0.0:f               {Compacted,$8.dst}
(W&~f1.1) sel (1|M0)             r17.0<1>:f    r15.0<0;1,0>:f    0x2F800000:f               {F@2}
(W)     add (1|M0)               r10.0<1>:f    r8.0<0;1,0>:f     r7.1<0;1,0>:f    {Compacted,F@2}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted,F@2}
(W)     mul (1|M0)               r19.0<1>:f    r9.0<0;1,0>:f     r17.0<0;1,0>:f   {Compacted}
(W)     add (1|M0)               r12.0<1>:f    r10.0<0;1,0>:f    r7.2<0;1,0>:f    {Compacted,F@2}
(W)     math.inv (1|M0)          r21.0<1>:f    r19.0<0;1,0>:f                   {@2,$9}
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r7.3<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r16.0<1>:f    r14.0<0;1,0>:f    r7.4<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r18.0<1>:f    r16.0<0;1,0>:f    r7.5<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r20.0<1>:f    r18.0<0;1,0>:f    r7.6<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r22.0<1>:f    r20.0<0;1,0>:f    r7.7<0;1,0>:f    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mul (1|M0)               r23.0<1>:f    r21.0<0;1,0>:f    r22.0<0;1,0>:f   {Compacted,F@1}
(W&f1.1) cmp (1|M0)   (eq)f1.1   null<1>:f     r22.0<0;1,0>:f    r9.0<0;1,0>:f    {I@1}
(W)     mul (1|M0)               r24.0<1>:f    r23.0<0;1,0>:f    r17.0<0;1,0>:f   {Compacted,F@2}
(W&~f1.1) sel (1|M0)             r25.0<1>:f    r24.0<0;1,0>:f    1.0:f               {F@1}
(W)     add (1|M0)               r26.0<1>:f    r25.0<0;1,0>:f    r4.7<0;1,0>:f    {Compacted,F@1}
(W)     math.rsqt (1|M0)         r218.5<1>:f   r26.0<0;1,0>:f                   {@1,$10}
(f0.0)  goto (16|M0)                         L3696                  L3696                
L3664:
(W)     mov (1|M0)               r218.6<1>:d   0:w                              
        goto (16|M0)                         L3696                  L7688                
L3696:
        join (16|M0)                         L7688                                
L3712:
(W)     shl (1|M0)               r218.7<1>:d   r217.7<0;1,0>:d   4:w              
(W)     mov (1|M0)               r219.1<1>:d   r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r219.2<1>:d   r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r219.4<1>:f   r4.4<0;1,0>:f                   
(W)     mov (1|M0)               r219.5<1>:f   r4.5<0;1,0>:f                   
        sync.nop                             null                             {Compacted,$10.dst}
(W)     addc (1|M0)              r227.0<1>:ud  r218.0<0;1,0>:ud  r218.7<0;1,0>:ud {AccWrEn,I@3}
(W)     mov (1|M0)               r218.6<1>:d   0:w                              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r219.3<1>:ud  r2.0<0;1,0>:ud                   {I@1}
L3856:
(W)     addc (1|M0)              r2.0<1>:ud    r227.0<0;1,0>:ud  r218.6<0;1,0>:ud {AccWrEn}
        sync.nop                             null                             {Compacted,$7.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r68.0<1>:ud   r2.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r3.0<0;1,0>:ud    r219.1<0;1,0>:ud {AccWrEn,I@3}
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r65.0<1>:ud   r6.0<0;1,0>:ud    r219.3<0;1,0>:ud {Compacted,I@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r218.7<0;1,0>:ud  r218.6<0;1,0>:ud {AccWrEn}
(W)     shl (1|M0)               r69.0<1>:d    r65.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     mov (1|M0)               r83.0<2>:f    r7.0<0;1,0>:f                    {Compacted,$15.src}
(W)     add (1|M0)               r218.6<1>:d   r218.6<0;1,0>:d   2048:w              
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shr (1|M0)               r76.0<1>:ud   r9.0<0;1,0>:ud    30:w              
(W)     or (1|M0)                r73.0<1>:d    r69.0<0;1,0>:d    r68.0<0;1,0>:d   {Compacted,I@5}
(W)     addc (1|M0)              r12.0<1>:ud   r10.0<0;1,0>:ud   r219.0<0;1,0>:ud {AccWrEn,I@4}
(W)     shl (1|M0)               r77.0<1>:d    r11.0<0;1,0>:d    2:w               {Compacted,I@4}
(W)     add3 (1|M0)              r78.0<1>:ud   r8.0<0;0>:ud      r73.0<0;0>:ud     r219.2<0>:ud     {I@3}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r14.0<1>:ud   r7.0<0;1,0>:ud    0x200:ud              {AccWrEn}
(W)     or (1|M0)                r81.0<1>:d    r77.0<0;1,0>:d    r76.0<0;1,0>:d   {Compacted,I@4}
(W)     mov (1|M0)               r83.1<2>:d    r78.0<0;1,0>:d                   {I@4}
(W)     mov (1|M0)               r117.0<2>:f   r12.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r16.0<1>:ud   r12.0<0;1,0>:ud   0x200:ud              {AccWrEn}
(W)     add3 (1|M0)              r99.0<1>:ud   r13.0<0;0>:ud     r81.0<0;0>:ud     r217.3<0>:ud     {I@4}
(W)     mov (1|M0)               r84.0<2>:f    r14.0<0;1,0>:f                   {Compacted,$9.src}
(W)     mov (2|M0)               r101.0<1>:f   r83.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r84.1<2>:ud   r15.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,I@3}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r18.0<1>:ud   r7.0<0;1,0>:ud    0x400:ud              {AccWrEn}
(W)     mov (1|M0)               r117.1<2>:d   r99.0<0;1,0>:d                   {I@4}
(W)     mov (1|M0)               r118.0<2>:f   r16.0<0;1,0>:f                   {Compacted}
(W)     mov (2|M0)               r102.0<1>:f   r84.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r118.1<2>:ud  r17.0<0;1,0>:ud   r99.0<0;1,0>:ud  {Compacted,I@3}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r20.0<1>:ud   r12.0<0;1,0>:ud   0x400:ud              {AccWrEn}
(W)     mov (1|M0)               r85.0<2>:f    r18.0<0;1,0>:f                   {Compacted,I@5}
        sync.nop                             null                             {Compacted,F@4}
(W)     send.ugm (1|M0)          r133     r101    null:0  0x0            0x0220D580           {$15} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r165.0<1>:f   r117.0<1;1,0>:f                  {Compacted,I@4}
(W)     add (1|M0)               r85.1<2>:ud   r19.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r21.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r22.0<1>:ud   r7.0<0;1,0>:ud    0x600:ud              {AccWrEn}
(W)     mov (1|M0)               r119.0<2>:f   r20.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,F@4}
(W)     send.ugm (1|M0)          r135     r102    null:0  0x0            0x0220D580           {$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r103.0<1>:f   r85.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r119.1<2>:ud  r21.0<0;1,0>:ud   r99.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r24.0<1>:ud   r12.0<0;1,0>:ud   0x600:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (1|M0)               r86.0<2>:f    r22.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (2|M0)               r166.0<1>:f   r118.0<1;1,0>:f                  {Compacted}
        sync.nop                             null                             {Compacted,F@3}
(W)     send.ugm (1|M0)          r137     r103    null:0  0x0            0x0220D580           {$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     add (1|M0)               r86.1<2>:ud   r23.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r25.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r26.0<1>:ud   r7.0<0;1,0>:ud    0x800:ud              {AccWrEn}
(W)     mov (1|M0)               r120.0<2>:f   r24.0<0;1,0>:f                   {Compacted,I@4}
(W)     mov (2|M0)               r167.0<1>:f   r119.0<1;1,0>:f                  {Compacted}
(W)     mov (2|M0)               r104.0<1>:f   r86.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r120.1<2>:ud  r25.0<0;1,0>:ud   r99.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r28.0<1>:ud   r12.0<0;1,0>:ud   0x800:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (1|M0)               r87.0<2>:f    r26.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r139     r104    null:0  0x0            0x0220D580           {$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r168.0<1>:f   r120.0<1;1,0>:f                  {Compacted,I@3}
(W)     add (1|M0)               r87.1<2>:ud   r27.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r29.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r30.0<1>:ud   r7.0<0;1,0>:ud    0xA00:ud              {AccWrEn}
(W)     mov (1|M0)               r121.0<2>:f   r28.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r181     r165    null:0  0x0            0x0220D580           {$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r105.0<1>:f   r87.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r121.1<2>:ud  r29.0<0;1,0>:ud   r99.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r31.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r32.0<1>:ud   r12.0<0;1,0>:ud   0xA00:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (1|M0)               r88.0<2>:f    r30.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r141     r105    null:0  0x0            0x0220D580           {$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r169.0<1>:f   r121.0<1;1,0>:f                  {Compacted,I@3}
(W)     add (1|M0)               r88.1<2>:ud   r31.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r33.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r34.0<1>:ud   r7.0<0;1,0>:ud    0xC00:ud              {AccWrEn}
(W)     mov (1|M0)               r122.0<2>:f   r32.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r183     r166    null:0  0x0            0x0220D580           {$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r106.0<1>:f   r88.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r122.1<2>:ud  r33.0<0;1,0>:ud   r99.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r35.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r36.0<1>:ud   r12.0<0;1,0>:ud   0xC00:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (1|M0)               r89.0<2>:f    r34.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r143     r106    null:0  0x0            0x0220D580           {$11} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r170.0<1>:f   r122.0<1;1,0>:f                  {Compacted,I@3}
(W)     add (1|M0)               r89.1<2>:ud   r35.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r37.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r38.0<1>:ud   r7.0<0;1,0>:ud    0xE00:ud              {AccWrEn}
(W)     mov (1|M0)               r123.0<2>:f   r36.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r185     r167    null:0  0x0            0x0220D580           {$3} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r107.0<1>:f   r89.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r123.1<2>:ud  r37.0<0;1,0>:ud   r99.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r39.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r40.0<1>:ud   r12.0<0;1,0>:ud   0xE00:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (1|M0)               r90.0<2>:f    r38.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r145     r107    null:0  0x0            0x0220D580           {$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r171.0<1>:f   r123.0<1;1,0>:f                  {Compacted,I@3}
(W)     add (1|M0)               r90.1<2>:ud   r39.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r41.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r42.0<1>:ud   r7.0<0;1,0>:ud    0x1000:ud              {AccWrEn}
(W)     mov (1|M0)               r124.0<2>:f   r40.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r187     r168    null:0  0x0            0x0220D580           {$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r108.0<1>:f   r90.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r124.1<2>:ud  r41.0<0;1,0>:ud   r99.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r43.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r44.0<1>:ud   r12.0<0;1,0>:ud   0x1000:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (1|M0)               r91.0<2>:f    r42.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r147     r108    null:0  0x0            0x0220D580           {$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r172.0<1>:f   r124.0<1;1,0>:f                  {Compacted,I@3}
(W)     add (1|M0)               r91.1<2>:ud   r43.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r45.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r46.0<1>:ud   r7.0<0;1,0>:ud    0x1200:ud              {AccWrEn}
(W)     mov (1|M0)               r125.0<2>:f   r44.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r189     r169    null:0  0x0            0x0220D580           {$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r109.0<1>:f   r91.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r125.1<2>:ud  r45.0<0;1,0>:ud   r99.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r47.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r48.0<1>:ud   r12.0<0;1,0>:ud   0x1200:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (1|M0)               r92.0<2>:f    r46.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r149     r109    null:0  0x0            0x0220D580           {$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r173.0<1>:f   r125.0<1;1,0>:f                  {Compacted,I@3}
(W)     add (1|M0)               r92.1<2>:ud   r47.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r49.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r50.0<1>:ud   r7.0<0;1,0>:ud    0x1400:ud              {AccWrEn}
(W)     mov (1|M0)               r126.0<2>:f   r48.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r191     r170    null:0  0x0            0x0220D580           {$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r110.0<1>:f   r92.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r126.1<2>:ud  r49.0<0;1,0>:ud   r99.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r51.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r52.0<1>:ud   r12.0<0;1,0>:ud   0x1400:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r93.0<2>:f    r50.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r151     r110    null:0  0x0            0x0220D580           {$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r174.0<1>:f   r126.0<1;1,0>:f                  {Compacted,I@3}
(W)     add (1|M0)               r93.1<2>:ud   r51.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r53.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r54.0<1>:ud   r7.0<0;1,0>:ud    0x1600:ud              {AccWrEn}
(W)     mov (1|M0)               r127.0<2>:f   r52.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r193     r171    null:0  0x0            0x0220D580           {$15} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r111.0<1>:f   r93.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r127.1<2>:ud  r53.0<0;1,0>:ud   r99.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r55.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r56.0<1>:ud   r12.0<0;1,0>:ud   0x1600:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (1|M0)               r94.0<2>:f    r54.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r153     r111    null:0  0x0            0x0220D580           {$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r175.0<1>:f   r127.0<1;1,0>:f                  {Compacted,I@3}
(W)     add (1|M0)               r94.1<2>:ud   r55.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r57.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r58.0<1>:ud   r7.0<0;1,0>:ud    0x1800:ud              {AccWrEn}
(W)     mov (1|M0)               r128.0<2>:f   r56.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r195     r172    null:0  0x0            0x0220D580           {$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r112.0<1>:f   r94.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r128.1<2>:ud  r57.0<0;1,0>:ud   r99.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r59.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$6.src}
(W)     addc (1|M0)              r60.0<1>:ud   r12.0<0;1,0>:ud   0x1800:ud              {AccWrEn}
(W)     mov (1|M0)               r95.0<2>:f    r58.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r155     r112    null:0  0x0            0x0220D580           {$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r176.0<1>:f   r128.0<1;1,0>:f                  {Compacted,I@3}
(W)     add (1|M0)               r95.1<2>:ud   r59.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r61.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$8.src}
(W)     addc (1|M0)              r62.0<1>:ud   r7.0<0;1,0>:ud    0x1A00:ud              {AccWrEn}
(W)     mov (1|M0)               r129.0<2>:f   r60.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r197     r173    null:0  0x0            0x0220D580           {$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r113.0<1>:f   r95.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r129.1<2>:ud  r61.0<0;1,0>:ud   r99.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r63.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$0.src}
(W)     addc (1|M0)              r64.0<1>:ud   r12.0<0;1,0>:ud   0x1A00:ud              {AccWrEn}
(W)     mov (1|M0)               r96.0<2>:f    r62.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r157     r113    null:0  0x0            0x0220D580           {$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r177.0<1>:f   r129.0<1;1,0>:f                  {Compacted,I@3}
(W)     add (1|M0)               r96.1<2>:ud   r63.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r66.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r67.0<1>:ud   r7.0<0;1,0>:ud    0x1C00:ud              {AccWrEn}
(W)     mov (1|M0)               r130.0<2>:f   r64.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r199     r174    null:0  0x0            0x0220D580           {$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r114.0<1>:f   r96.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r130.1<2>:ud  r66.0<0;1,0>:ud   r99.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r70.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r71.0<1>:ud   r12.0<0;1,0>:ud   0x1C00:ud              {AccWrEn}
(W)     mov (1|M0)               r97.0<2>:f    r67.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r159     r114    null:0  0x0            0x0220D580           {$11} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r178.0<1>:f   r130.0<1;1,0>:f                  {Compacted,I@3}
(W)     add (1|M0)               r97.1<2>:ud   r70.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r74.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r75.0<1>:ud   r7.0<0;1,0>:ud    0x1E00:ud              {AccWrEn}
(W)     mov (1|M0)               r131.0<2>:f   r71.0<0;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          r201     r175    null:0  0x0            0x0220D580           {$3} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r115.0<1>:f   r97.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r131.1<2>:ud  r74.0<0;1,0>:ud   r99.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r79.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r82.0<1>:ud   r12.0<0;1,0>:ud   0x1E00:ud              {AccWrEn}
(W)     mov (1|M0)               r98.0<2>:f    r75.0<0;1,0>:f                   {Compacted,I@4}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r161     r115    null:0  0x0            0x0220D580           {$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r179.0<1>:f   r131.0<1;1,0>:f                  {Compacted,I@3}
(W)     add (1|M0)               r98.1<2>:ud   r79.0<0;1,0>:ud   r78.0<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r100.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r132.0<2>:f   r82.0<0;1,0>:f                   {Compacted,I@3}
(W)     addc (1|M0)              r213.0<1>:ud  r3.0<0;1,0>:ud    r219.4<0;1,0>:ud {AccWrEn}
(W)     send.ugm (1|M0)          r203     r176    null:0  0x0            0x0220D580           {$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r116.0<1>:f   r98.0<1;1,0>:f                   {Compacted,A@3}
(W)     add (1|M0)               r132.1<2>:ud  r100.0<0;1,0>:ud  r99.0<0;1,0>:ud  {Compacted,I@2}
(W)     send.ugm (1|M0)          r205     r177    null:0  0x0            0x0220D580           {$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r207     r178    null:0  0x0            0x0220D580           {$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,F@3}
(W)     send.ugm (1|M0)          r209     r179    null:0  0x0            0x0220D580           {$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r163     r116    null:0  0x0            0x0220D580           {$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r180.0<1>:f   r132.0<1;1,0>:f                  {Compacted,I@1}
(W)     mov (1|M0)               r215.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r216.0<1>:ud  r213.0<0;1,0>:ud  0x200:ud              {AccWrEn}
        mul (16|M0)              r35.0<1>:f    r133.0<1;1,0>:f   r218.5<0;1,0>:f  {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,F@2}
(W)     send.ugm (1|M0)          r211     r180    null:0  0x0            0x0220D580           {$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     add3 (1|M0)              r32.0<1>:ud   r215.0<0;0>:ud    r73.0<0;0>:ud     r219.5<0>:ud     {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r213.0<0;1,0>:ud  0x400:ud              {AccWrEn}
(W)     mov (1|M0)               r67.0<2>:f    r213.0<0;1,0>:f                  {Compacted}
        mul (16|M0)              r37.0<1>:f    r135.0<1;1,0>:f   r218.5<0;1,0>:f  {Compacted,$9.dst}
(W)     mov (1|M0)               r67.1<2>:d    r32.0<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r213.0<0;1,0>:ud  0x600:ud              {AccWrEn}
(W)     mov (1|M0)               r68.0<2>:f    r216.0<0;1,0>:f                  {Compacted}
(W)     add (1|M0)               r68.1<2>:ud   r2.0<0;1,0>:ud    r32.0<0;1,0>:ud  {Compacted,I@5}
        mul (16|M0)              r39.0<1>:f    r137.0<1;1,0>:f   r218.5<0;1,0>:f  {Compacted,$7.dst}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r9.0<1>:ud    r213.0<0;1,0>:ud  0x800:ud              {AccWrEn}
(W)     mov (1|M0)               r69.0<2>:f    r3.0<0;1,0>:f                    {Compacted,I@7}
(W)     add (1|M0)               r69.1<2>:ud   r6.0<0;1,0>:ud    r32.0<0;1,0>:ud  {Compacted,I@5}
        mul (16|M0)              r41.0<1>:f    r139.0<1;1,0>:f   r218.5<0;1,0>:f  {Compacted,$10.dst}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r213.0<0;1,0>:ud  0xA00:ud              {AccWrEn}
(W)     mov (1|M0)               r70.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@7}
(W)     add (1|M0)               r70.1<2>:ud   r8.0<0;1,0>:ud    r32.0<0;1,0>:ud  {Compacted,I@5}
        mul (16|M0)              r43.0<1>:f    r141.0<1;1,0>:f   r218.5<0;1,0>:f  {Compacted,$1.dst}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r213.0<0;1,0>:ud  0xC00:ud              {AccWrEn}
(W)     mov (1|M0)               r71.0<2>:f    r9.0<0;1,0>:f                    {Compacted,I@7}
(W)     add (1|M0)               r71.1<2>:ud   r10.0<0;1,0>:ud   r32.0<0;1,0>:ud  {Compacted,I@5}
        mul (16|M0)              r45.0<1>:f    r143.0<1;1,0>:f   r218.5<0;1,0>:f  {Compacted,$11.dst}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r15.0<1>:ud   r213.0<0;1,0>:ud  0xE00:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (16|M0)              r35.0<1>:f    r35.0<1;1,0>:f    r181.0<1;1,0>:f  {Compacted,F@7}
(W)     mov (2|M0)               r83.0<1>:f    r67.0<1;1,0>:f                   {Compacted,F@7}
(W)     mov (1|M0)               r72.0<2>:f    r11.0<0;1,0>:f                   {Compacted,I@7}
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r17.0<1>:ud   r213.0<0;1,0>:ud  0x1000:ud              {AccWrEn}
(W)     add (1|M0)               r72.1<2>:ud   r12.0<0;1,0>:ud   r32.0<0;1,0>:ud  {Compacted,I@7}
        mul (16|M0)              r47.0<1>:f    r145.0<1;1,0>:f   r218.5<0;1,0>:f  {Compacted,$12.dst}
        mul (16|M0)              r37.0<1>:f    r37.0<1;1,0>:f    r183.0<1;1,0>:f  {Compacted,$5.dst}
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r19.0<1>:ud   r213.0<0;1,0>:ud  0x1200:ud              {AccWrEn}
(W)     mov (2|M0)               r84.0<1>:f    r68.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r73.0<2>:f    r13.0<0;1,0>:f                   {Compacted,I@7}
(W)     add (1|M0)               r73.1<2>:ud   r14.0<0;1,0>:ud   r32.0<0;1,0>:ud  {Compacted,I@7}
        mul (16|M0)              r49.0<1>:f    r147.0<1;1,0>:f   r218.5<0;1,0>:f  {Compacted,$13.dst}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r21.0<1>:ud   r213.0<0;1,0>:ud  0x1400:ud              {AccWrEn}
        mul (16|M0)              r39.0<1>:f    r39.0<1;1,0>:f    r185.0<1;1,0>:f  {Compacted,$3.dst}
(W)     mov (2|M0)               r85.0<1>:f    r69.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r74.0<2>:f    r15.0<0;1,0>:f                   {Compacted,I@7}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r23.0<1>:ud   r213.0<0;1,0>:ud  0x1600:ud              {AccWrEn}
(W)     add (1|M0)               r74.1<2>:ud   r16.0<0;1,0>:ud   r32.0<0;1,0>:ud  {Compacted,I@7}
        mul (16|M0)              r51.0<1>:f    r149.0<1;1,0>:f   r218.5<0;1,0>:f  {Compacted,$8.dst}
        mul (16|M0)              r41.0<1>:f    r41.0<1;1,0>:f    r187.0<1;1,0>:f  {Compacted,$4.dst}
(W)     mov (1|M0)               r24.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r25.0<1>:ud   r213.0<0;1,0>:ud  0x1800:ud              {AccWrEn}
(W)     mov (2|M0)               r86.0<1>:f    r70.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r75.0<2>:f    r17.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r75.1<2>:ud   r18.0<0;1,0>:ud   r32.0<0;1,0>:ud  {Compacted,I@7}
        mul (16|M0)              r53.0<1>:f    r151.0<1;1,0>:f   r218.5<0;1,0>:f  {Compacted,$14.dst}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r27.0<1>:ud   r213.0<0;1,0>:ud  0x1A00:ud              {AccWrEn}
        mul (16|M0)              r43.0<1>:f    r43.0<1;1,0>:f    r189.0<1;1,0>:f  {Compacted,$6.dst}
(W)     mov (2|M0)               r87.0<1>:f    r71.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r76.0<2>:f    r19.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r28.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r29.0<1>:ud   r213.0<0;1,0>:ud  0x1C00:ud              {AccWrEn}
(W)     add (1|M0)               r76.1<2>:ud   r20.0<0;1,0>:ud   r32.0<0;1,0>:ud  {Compacted}
(W)     send.ugm (1|M0)          null     r83     r35:2   0x0            0x0200C784           {$15} // wr:1+2, rd:0; store.ugm.d64x8t.a64
        mul (16|M0)              r55.0<1>:f    r153.0<1;1,0>:f   r218.5<0;1,0>:f  {Compacted,$9.dst}
(W)     mov (1|M0)               r30.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r31.0<1>:ud   r213.0<0;1,0>:ud  0x1E00:ud              {AccWrEn}
        mul (16|M0)              r45.0<1>:f    r45.0<1;1,0>:f    r191.0<1;1,0>:f  {Compacted,$0.dst}
(W)     mov (2|M0)               r88.0<1>:f    r72.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r77.0<2>:f    r21.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r77.1<2>:ud   r22.0<0;1,0>:ud   r32.0<0;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r33.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          null     r84     r37:2   0x0            0x0200C784           {$9} // wr:1+2, rd:0; store.ugm.d64x8t.a64
        mul (16|M0)              r57.0<1>:f    r155.0<1;1,0>:f   r218.5<0;1,0>:f  {Compacted,$10.dst}
        mul (16|M0)              r47.0<1>:f    r47.0<1;1,0>:f    r193.0<1;1,0>:f  {Compacted,$15.dst}
(W)     mov (2|M0)               r89.0<1>:f    r73.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r78.0<2>:f    r23.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r78.1<2>:ud   r24.0<0;1,0>:ud   r32.0<0;1,0>:ud  {Compacted}
(W)     send.ugm (1|M0)          null     r85     r39:2   0x0            0x0200C784           {$7} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(W)     or (1|M0)                r34.0<1>:d    r218.6<0;1,0>:d   1920:w               {Compacted}
        mul (16|M0)              r49.0<1>:f    r49.0<1;1,0>:f    r195.0<1;1,0>:f  {Compacted,$7.dst}
        mul (16|M0)              r59.0<1>:f    r157.0<1;1,0>:f   r218.5<0;1,0>:f  {Compacted,$1.dst}
(W)     mov (2|M0)               r90.0<1>:f    r74.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r79.0<2>:f    r25.0<0;1,0>:f                   {Compacted}
(W)     add (1|M0)               r79.1<2>:ud   r26.0<0;1,0>:ud   r32.0<0;1,0>:ud  {Compacted,I@7}
(W)     send.ugm (1|M0)          null     r86     r41:2   0x0            0x0200C784           {$10} // wr:1+2, rd:0; store.ugm.d64x8t.a64
        mul (16|M0)              r51.0<1>:f    r51.0<1;1,0>:f    r197.0<1;1,0>:f  {Compacted}
        mul (16|M0)              r61.0<1>:f    r159.0<1;1,0>:f   r218.5<0;1,0>:f  {Compacted,$11.dst}
(W)     mov (2|M0)               r91.0<1>:f    r75.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r80.0<2>:f    r27.0<0;1,0>:f                   {Compacted,I@7}
(W)     add (1|M0)               r80.1<2>:ud   r28.0<0;1,0>:ud   r32.0<0;1,0>:ud  {Compacted,I@7}
(W)     send.ugm (1|M0)          null     r87     r43:2   0x0            0x0200C784           {$2} // wr:1+2, rd:0; store.ugm.d64x8t.a64
        mul (16|M0)              r53.0<1>:f    r53.0<1;1,0>:f    r199.0<1;1,0>:f  {Compacted,$5.dst}
        mul (16|M0)              r63.0<1>:f    r161.0<1;1,0>:f   r218.5<0;1,0>:f  {Compacted,$12.dst}
(W)     mov (1|M0)               r81.0<2>:f    r29.0<0;1,0>:f                   {Compacted,I@7}
(W)     mov (2|M0)               r92.0<1>:f    r76.0<1;1,0>:f                   {Compacted,I@7}
(W)     add (1|M0)               r81.1<2>:ud   r30.0<0;1,0>:ud   r32.0<0;1,0>:ud  {Compacted,I@7}
(W)     send.ugm (1|M0)          null     r88     r45:2   0x0            0x0200C784           {$1} // wr:1+2, rd:0; store.ugm.d64x8t.a64
        mul (16|M0)              r55.0<1>:f    r55.0<1;1,0>:f    r201.0<1;1,0>:f  {Compacted,$3.dst}
(W)     mov (1|M0)               r82.0<2>:f    r31.0<0;1,0>:f                   {Compacted,I@7}
        mul (16|M0)              r65.0<1>:f    r163.0<1;1,0>:f   r218.5<0;1,0>:f  {Compacted,$0.dst}
(W)     mov (2|M0)               r93.0<1>:f    r77.0<1;1,0>:f                   {Compacted,I@7}
(W)     add (1|M0)               r82.1<2>:ud   r33.0<0;1,0>:ud   r32.0<0;1,0>:ud  {Compacted,I@6}
(W)     send.ugm (1|M0)          null     r89     r47:2   0x0            0x0200C784           {$5} // wr:1+2, rd:0; store.ugm.d64x8t.a64
        mul (16|M0)              r57.0<1>:f    r57.0<1;1,0>:f    r203.0<1;1,0>:f  {Compacted,$4.dst}
(W)     mov (2|M0)               r94.0<1>:f    r78.0<1;1,0>:f                   {Compacted,I@6}
(W)     send.ugm (1|M0)          null     r90     r49:2   0x0            0x0200C784           {$11} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r34.0<0;1,0>:ud   r4.6<0;1,0>:ud   {I@5}
        mul (16|M0)              r59.0<1>:f    r59.0<1;1,0>:f    r205.0<1;1,0>:f  {Compacted,$13.dst}
(W)     mov (2|M0)               r95.0<1>:f    r79.0<1;1,0>:f                   {Compacted,I@5}
(W)     send.ugm (1|M0)          null     r91     r51:2   0x0            0x0200C784           {$3} // wr:1+2, rd:0; store.ugm.d64x8t.a64
        mul (16|M0)              r61.0<1>:f    r61.0<1;1,0>:f    r207.0<1;1,0>:f  {Compacted,$6.dst}
(W)     mov (2|M0)               r96.0<1>:f    r80.0<1;1,0>:f                   {Compacted,I@4}
(W)     send.ugm (1|M0)          null     r92     r53:2   0x0            0x0200C784           {A@7,$12} // wr:1+2, rd:0; store.ugm.d64x8t.a64
        mul (16|M0)              r63.0<1>:f    r63.0<1;1,0>:f    r209.0<1;1,0>:f  {Compacted,$8.dst}
(W)     mov (2|M0)               r97.0<1>:f    r81.0<1;1,0>:f                   {Compacted,I@3}
(W)     send.ugm (1|M0)          null     r93     r55:2   0x0            0x0200C784           {A@7,$4} // wr:1+2, rd:0; store.ugm.d64x8t.a64
        mul (16|M0)              r65.0<1>:f    r65.0<1;1,0>:f    r211.0<1;1,0>:f  {Compacted,$14.dst}
(W)     mov (2|M0)               r98.0<1>:f    r82.0<1;1,0>:f                   {Compacted,I@2}
(W)     send.ugm (1|M0)          null     r94     r57:2   0x0            0x0200C784           {A@7,$13} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(W)     send.ugm (1|M0)          null     r95     r59:2   0x0            0x0200C784           {A@7,$6} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(W)     send.ugm (1|M0)          null     r96     r61:2   0x0            0x0200C784           {A@5,$8} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(W)     send.ugm (1|M0)          null     r97     r63:2   0x0            0x0200C784           {A@3,$0} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(W)     send.ugm (1|M0)          null     r98     r65:2   0x0            0x0200C784           {A@1,$14} // wr:1+2, rd:0; store.ugm.d64x8t.a64
(f0.1)  goto.b (16|M0)                       L7688                  L3856                
L7688:
        join (16|M0)                         L7704                                
L7704:
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r218.6<0;1,0>:ud  r4.6<0;1,0>:ud   {$10.dst}
(~f0.1) goto (16|M0)                         L8376                  L8376                
L7736:
        mov (16|M0)              r228.0<1>:d   r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r219.6<1>:d   r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r219.7<1>:d   r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r220.1<1>:d   r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r220.2<1>:d   r4.5<0;1,0>:d                   
L7816:
(W)     add (1|M0)               r2.0<1>:d     r218.0<0;1,0>:d   r218.6<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r218.6<1>:d   r218.6<0;1,0>:d   128:w              
        addc (8|M0)              r6.0<1>:ud    r228.0<1;1,0>:ud  r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r218.6<0;1,0>:ud  r4.6<0;1,0>:ud   {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r229.0<1;1,0>:ud  r2.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r10.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted,I@1}
        mov (8|M8)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        shr (16|M0)              r6.0<1>:ud    r6.0<1;1,0>:ud    30:w              
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r219.6<0;1,0>:ud {AccWrEn,Compacted,I@3}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@3}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r219.6<0;1,0>:ud {AccWrEn}
        or (16|M0)               r21.0<1>:d    r8.0<1;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@3}
        mov (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r10.0<1;1,0>:ud   r220.0<0;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M0)              r26.1<2>:ud   r14.0<1;0>:ud     r21.0<1;0>:ud     r219.7<0>:ud     {I@3}
        mov (8|M0)               r26.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r28.1<2>:ud   r15.0<1;0>:ud     r22.0<1;0>:ud     r219.7<0>:ud     {I@4}
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r11.0<1;1,0>:ud   r220.0<0;1,0>:ud {AccWrEn}
        mov (8|M8)               r28.0<2>:d    r13.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$15.src}
        add3 (8|M0)              r34.1<2>:ud   r25.0<1;0>:ud     r21.0<1;0>:ud     r217.6<0>:ud     {I@3}
        mov (8|M8)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r32      r26     null:0  0x0            0x08200580           {A@3,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r34.0<2>:d    r16.0<1;1,0>:d                  
        addc (8|M0)              r40.0<1>:ud   r10.0<1;1,0>:ud   r220.1<0;1,0>:ud {AccWrEn,Compacted,$7.src}
        sync.nop                             null                             {Compacted,$9.src}
        add3 (8|M8)              r36.1<2>:ud   r31.0<1;0>:ud     r22.0<1;0>:ud     r217.6<0>:ud     {I@3}
        mov (8|M8)               r36.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r43.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$2.src}
        addc (8|M8)              r41.0<1>:ud   r11.0<1;1,0>:ud   r220.1<0;1,0>:ud {AccWrEn,$10.src}
        send.ugm (16|M0)         r38      r34     null:0  0x0            0x08200580           {A@3,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.allrd                           ($5,$11)                
        add3 (8|M0)              r48.1<2>:ud   r43.0<1;0>:ud     r21.0<1;0>:ud     r220.2<0>:ud     {I@2}
        mov (8|M8)               r47.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r48.0<2>:d    r40.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$3.src}
        add3 (8|M8)              r50.1<2>:ud   r47.0<1;0>:ud     r22.0<1;0>:ud     r220.2<0>:ud     {I@2}
        mov (8|M8)               r50.0<2>:d    r41.0<1;1,0>:d                  
        mul (16|M0)              acc0.0<1>:f   r32.0<1;1,0>:f    r218.5<0;1,0>:f  {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (16|M0)              r44.0<1>:f    acc0.0<1;1,0>:f   r38.0<1;1,0>:f   {Compacted,$1.src}
        send.ugm (16|M0)         null     r48     r44:2   0x0            0x08000584           {A@1,$15} // wr:4+2, rd:0; store.ugm.d32.a64
(f0.0)  goto.b (16|M0)                       L8376                  L7816                
L8376:
        join (16|M0)                         L8392                                
L8392:
(W)     mov (8|M0)               r255.0<1>:f   r214.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L8416:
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
        illegal                
