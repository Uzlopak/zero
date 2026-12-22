// ocloc compile of the shipped gdn_decode.cl with -cl-intel-256-GRF-per-thread (stateful 32-bit addressing as the shipped build), not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r4       r255    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r30.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r4.1<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    4:w                               {$0.dst}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r3.0<0;1,0>:d     0:w               {$2.dst}
(f0.0)  goto (8|M0)                          L4368                  L4368                
L224:
(W)     shl (1|M0)               r31.7<1>:d    r30.6<0;1,0>:d    2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r3.7<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r6.1<1>:d     r30.6<0;1,0>:d    7:w              
(W)     shl (1|M0)               r4.1<1>:d     r30.1<0;1,0>:d    5:w               {Compacted}
(W)     shl (1|M0)               r37.0<1>:d    r30.8<0;1,0>:ub   1:w              
(W)     mov (1|M0)               r2.0<1>:ud    r31.7<0;1,0>:d                   {I@5}
(W)     mov (8|M0)               r31.0<1>:w    0x76543210:v                              
(W)     shl (1|M0)               r4.4<1>:d     r30.6<0;1,0>:d    5:w              
(W)     mov (1|M0)               r3.0<1>:d     480:w                              
(W)     add3 (1|M0)              r31.5<1>:d    r4.1<0;0>:d       r6.1<0;0>:d       r37.0<0>:d       {I@5}
(W)     send.ugm (1|M0)          r5       r2      null:0  a0.0        0x22108500           {ExBSO,A@5,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
        mov (8|M0)               r8.0<1>:d     r31.0<1;1,0>:uw                  {I@5}
(W)     add (1|M0)               r31.4<1>:d    r4.1<0;1,0>:d     r6.1<0;1,0>:d   
(W)     or (1|M0)                r31.6<1>:d    r31.5<0;1,0>:d    1:w               {I@4}
(W)     shl (1|M0)               r4.2<1>:d     r31.5<0;1,0>:d    5:w              
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r4.4<0;0>:ud      r3.0<0;0>:ud      r8.0<1>:ud       {I@4} // s0&s1|s2
(W)     send.ugm (1|M0)          r6       r2      null:0  a0.0        0x22108500           {ExBSO,A@4,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     shl (1|M0)               r4.3<1>:d     r31.6<0;1,0>:d    5:w               {I@3}
        or (8|M0)                acc0.0<1>:d   r4.2<0;1,0>:d     r8.0<1;1,0>:d    {I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r3.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r14.0<1>:d    r9.0<1;1,0>:d     4:w               {Compacted,I@4}
        or (8|M0)                acc2.0<1>:d   r4.3<0;1,0>:d     r8.0<1;1,0>:d    {I@4}
        shl (8|M0)               r34.0<1>:d    acc0.0<1;1,0>:d   4:w              
        add (8|M0)               r10.0<1>:d    acc0.0<1;1,0>:d   8:w              
        add (8|M0)               r11.0<1>:d    acc0.0<1;1,0>:d   16:w              
        add (8|M0)               acc0.0<1>:d   acc0.0<1;1,0>:d   24:w              
        shl (8|M0)               r48.0<1>:d    acc2.0<1;1,0>:d   4:w              
        add (8|M0)               acc4.0<1>:d   acc2.0<1;1,0>:d   8:w              
        add (8|M0)               acc6.0<1>:d   acc2.0<1;1,0>:d   16:w              
        add (8|M0)               acc2.0<1>:d   acc2.0<1;1,0>:d   24:w              
        shl (8|M0)               r35.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted,I@7}
        shl (8|M0)               r46.0<1>:d    r11.0<1;1,0>:d    4:w               {Compacted,I@7}
        shl (8|M0)               r47.0<1>:d    acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r49.0<1>:d    acc4.0<1;1,0>:d   4:w              
        shl (8|M0)               r66.0<1>:d    acc6.0<1;1,0>:d   4:w              
        shl (8|M0)               r67.0<1>:d    acc2.0<1;1,0>:d   4:w              
        send.ugm (8|M0)          r38      r34     null:0  a0.0        0x22403500           {ExBSO,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r58      r48     null:0  a0.0        0x22403500           {ExBSO,A@7,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r42      r35     null:0  a0.0        0x22403500           {ExBSO,A@6,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r50      r46     null:0  a0.0        0x22403500           {ExBSO,A@5,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r54      r47     null:0  a0.0        0x22403500           {ExBSO,A@4,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r62      r49     null:0  a0.0        0x22403500           {ExBSO,A@3,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r70      r66     null:0  a0.0        0x22403500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r74      r67     null:0  a0.0        0x22403500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               r8.0<1>:d     r14.0<1;1,0>:d    128:w               {Compacted}
        add (8|M0)               r15.0<1>:d    r14.0<1;1,0>:d    8320:w              
        add (8|M0)               r16.0<1>:d    r14.0<1;1,0>:d    256:w               {Compacted}
        add (8|M0)               r9.0<1>:d     r14.0<1;1,0>:d    8448:w              
        add (8|M0)               r17.0<1>:d    r14.0<1;1,0>:d    384:w               {Compacted}
        add (8|M0)               r10.0<1>:d    r14.0<1;1,0>:d    8576:w              
        send.ugm (8|M0)          r88      r14     null:0  a0.0        0x22403500           {ExBSO,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r120     r8      null:0  a0.0        0x22403500           {ExBSO,A@6,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r96      r15     null:0  a0.0        0x22403500           {ExBSO,A@5,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r100     r16     null:0  a0.0        0x22403500           {ExBSO,A@4,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r124     r9      null:0  a0.0        0x22403500           {ExBSO,A@3,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r80      r17     null:0  a0.0        0x22403500           {ExBSO,A@2,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r128     r10     null:0  a0.0        0x22403500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.dst}
(W)     add (1|M0)               r37.1<1>:f    r5.0<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,$3.dst}
        add (8|M0)               r5.0<1>:d     r14.0<1;1,0>:d    8192:w               {F@1}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:f     r37.1<0;1,0>:f    20.0:f              
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r92      r5      null:0  a0.0        0x22403500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(f1.0)  goto (8|M0)                          L1280                  L1280                
L1200:
(W)     mul (1|M0)               r2.0<1>:f     r37.1<0;1,0>:f    1.442695e+00:f              
(W)     math.exp (1|M0)          r3.0<1>:f     r2.0<0;1,0>:f                    {@1,$5}
(W)     add (1|M0)               r4.1<1>:f     r3.0<0;1,0>:f     1.0:f               {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$4.src}
(W)     math.log (1|M0)          r5.0<1>:f     r4.1<0;1,0>:f                    {@1,$5}
(W)     mul (1|M0)               r37.1<1>:f    r5.0<0;1,0>:f     6.931472e-01:f               {$5.dst}
L1280:
        join (8|M0)                          L4368                                
L1296:
(W)     mov (1|M0)               a0.0<1>:ud    r4.0<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    r31.7<0;1,0>:d                  
(W)     add3 (1|M0)              r2.1<1>:d     r31.4<0;0>:d      r37.0<0;0>:d      4096:w              
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,$4.src}
(W)     mul (1|M0)               r5.2<1>:f     r37.1<0;1,0>:f    1.442695e+00:f               {F@2}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r31.0<1;1,0>:w    0:w              
(W)     shl (1|M0)               r37.4<1>:d    r2.1<0;1,0>:d     2:w               {I@2}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22108500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$7.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.4<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:f      r44.0<1>:f      
(W)     mov (1|M0)               r6.0<1>:ud    r37.4<0;1,0>:d                   {I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r97.0<1;0>:f      r43.0<1>:f      
        sync.nop                             null                             {Compacted,F@3}
(W)     send.ugm (1|M0)          r5       r2      null:0  a0.0        0x22108500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r96.0<1;0>:f      r42.0<1>:f      
        sync.nop                             null                             {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r95.0<1;0>:f      r41.0<1>:f       {$5.dst}
        sync.nop                             null                             {Compacted,I@2}
(W)     send.ugm (1|M0)          r7       r6      null:0  a0.0        0x22108500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:f      r40.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r93.0<1;0>:f      r39.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r38.0<1>:f      
        sync.nop                             null                             {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r127.0<1;0>:f     r53.0<1>:f       {$8.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r126.0<1;0>:f     r52.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r125.0<1;0>:f     r51.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r124.0<1;0>:f     r50.0<1>:f      
        sync.nop                             null                             {Compacted,$3.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r131.0<1;0>:f     r57.0<1>:f       {$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r130.0<1;0>:f     r56.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r129.0<1;0>:f     r55.0<1>:f      
        mad (8|M0)               r9.0<1>:f     acc0.0<1;0>:f     r128.0<1;0>:f     r54.0<1>:f      
(W)     add (1|M0)               r4.1<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.2<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r9.4<0;1,0>:f     r9.5<0;1,0>:f    {$15.src}
(W)     add (1|M0)               r2.1<1>:f     r9.6<0;1,0>:f     r9.7<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r4.1<0;1,0>:f     r4.2<0;1,0>:f    {F@3}
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r6.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@2}
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r8.0<1>:f     r2.3<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r5.1<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f               {$15.dst}
(W)     math.exp (1|M0)          r4.0<1>:f     r5.1<0;1,0>:f                    {@1,$4}
(W)     mul (1|M0)               r2.2<1>:f     r5.2<0;1,0>:f     r5.0<0;1,0>:f   
(W)     add (1|M0)               r3.0<1>:f     r4.0<0;1,0>:f     1.0:f               {Compacted,$4.dst}
(W)     math.exp (1|M0)          r37.2<1>:f    r2.2<0;1,0>:f                    {@2,$5}
(W)     math.inv (1|M0)          r37.3<1>:f    r3.0<0;1,0>:f                    {@1,$8}
        sync.allwr                           ($5,$8)                
(W)     mad (1|M0)               r10.0<1>:f    r7.0<0;0>:f       r8.0<0;0>:f       -r37.2<0>:f      {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r44.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r43.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r42.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r12.0<1>:f    r10.0<0;1,0>:f    r37.3<0;1,0>:f   {Compacted,F@5}
        mul (8|M0)               acc4.0<1>:f   r41.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    r40.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r22.0<1>:f    r39.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r23.0<1>:f    r38.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r99.0<1;0>:f      r12.0<0>:f       {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r98.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     acc2.0<1;0>:f     r97.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r96.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r95.0<1;0>:f      r12.0<0>:f       {Compacted}
        mul (8|M0)               r18.0<1>:f    acc0.0<1;1,0>:f   r123.0<1;1,0>:f  {Compacted,$14.dst}
        mad (8|M0)               acc6.0<1>:f   r10.0<1;0>:f      r94.0<1;0>:f      r12.0<0>:f       {Compacted,F@7}
        mad (8|M0)               acc7.0<1>:f   r22.0<1;0>:f      r93.0<1;0>:f      r12.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r23.0<1;0>:f      r92.0<1;0>:f      r12.0<0>:f       {Compacted,F@7}
        mul (8|M0)               acc5.0<1>:f   r52.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   r18.0<1;0>:f      acc1.0<1;0>:f     r122.0<1>:f      {Compacted,F@5}
        mul (8|M0)               r18.0<1>:f    r53.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r22.0<1>:f    r57.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r23.0<1>:f    r56.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mad (8|M0)               r24.0<1>:f    acc5.0<1;0>:f     r126.0<1;0>:f     r12.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r4.0<1;0>:f       r121.0<1>:f     
        mad (8|M0)               acc5.0<1>:f   r18.0<1;0>:f      r127.0<1;0>:f     r12.0<0>:f       {Compacted,F@5}
        mad (8|M0)               r29.0<1>:f    r22.0<1;0>:f      r131.0<1;0>:f     r12.0<0>:f       {Compacted,F@5}
        mul (8|M0)               r18.0<1>:f    r55.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mad (8|M0)               r32.0<1>:f    r23.0<1;0>:f      r130.0<1;0>:f     r12.0<0>:f       {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc3.0<1;0>:f     r120.0<1>:f     
        mul (8|M0)               r7.0<1>:f     r51.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r19.0<1>:f    r54.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mad (8|M0)               r33.0<1>:f    r18.0<1;0>:f      r129.0<1;0>:f     r12.0<0>:f       {Compacted,F@5}
        mov (8|M0)               r107.0<1>:f   acc0.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               r14.0<1>:f    acc2.0<1;0>:f     acc4.0<1;0>:f     r91.0<1>:f       {$13.dst}
        mul (8|M0)               r11.0<1>:f    r50.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       r125.0<1;0>:f     r12.0<0>:f       {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   r19.0<1;0>:f      r128.0<1;0>:f     r12.0<0>:f       {Compacted,F@6}
        mov (8|M0)               r106.0<1>:f   acc1.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               r15.0<1>:f    r14.0<1;0>:f      acc6.0<1;0>:f     r90.0<1>:f       {Compacted,F@5}
        mad (8|M0)               acc1.0<1>:f   r11.0<1;0>:f      r124.0<1;0>:f     r12.0<0>:f       {Compacted,F@5}
        mov (8|M0)               r105.0<1>:ud  r4.0<1;1,0>:ud                  
        mov (8|M0)               r104.0<1>:f   acc3.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r87.0<1>:f    acc4.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc3.0<1>:f   r15.0<1;0>:f      acc7.0<1;0>:f     r89.0<1>:f       {Compacted,F@4}
        mov (8|M0)               r86.0<1>:f    acc6.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r85.0<1>:f    acc7.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r84.0<1>:ud   r20.0<1;1,0>:ud                 
        mov (8|M0)               r110.0<1>:ud  r24.0<1;1,0>:ud                 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r88.0<1>:f      
        mov (8|M0)               r111.0<1>:f   acc5.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r115.0<1>:ud  r29.0<1;1,0>:ud                 
        mov (8|M0)               r114.0<1>:ud  r32.0<1;1,0>:ud                 
        mov (8|M0)               r113.0<1>:ud  r33.0<1;1,0>:ud                 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc5.0<1;0>:f     r103.0<1>:f      {$0.dst}
        mov (8|M0)               r109.0<1>:f   acc0.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r112.0<1>:f   acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r108.0<1>:f   acc1.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r24.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r101.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r100.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r29.0<1;0>:f      r83.0<1>:f       {$2.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r81.0<1>:f      
        mad (8|M0)               r11.0<1>:f    acc0.0<1;0>:f     acc2.0<1;0>:f     r80.0<1>:f      
(W)     mov (4|M0)               r68.0<1>:ud   r11.0<1;1,0>:ud                  {F@1}
(W)     mov (4|M0)               r68.4<1>:ud   r11.4<1;1,0>:ud                 
(~f0.1) goto (8|M0)                          L2888                  L2888                
L2736:
(W)     add (1|M0)               r2.0<1>:f     r68.0<0;1,0>:f    r68.1<0;1,0>:f   {Compacted,I@3}
(W)     add (1|M0)               r2.1<1>:f     r68.2<0;1,0>:f    r68.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r68.4<0;1,0>:f    r68.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.3<1>:f     r68.6<0;1,0>:f    r68.7<0;1,0>:f  
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r7.0<1>:ud    r31.5<0;1,0>:d    2:w              
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r4.0<1>:f     r3.1<0;1,0>:f     r3.3<0;1,0>:f    {F@2}
(W)     add (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     0x3DB504F3:f               {F@1}
(W)     send.ugm (1|M0)          null     r7      r6:1    a0.0        0x22008504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L2888:
        join (8|M0)                          L4368                                
L2904:
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r37.4<0;1,0>:d    4:w              
        mul (8|M0)               acc0.0<1>:f   r65.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r19.0<1>:f    r73.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:f      r64.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.ugm (1|M0)          r6       r2      null:0  a0.0        0x22108500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r97.0<1;0>:f      r63.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r96.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r95.0<1;0>:f      r61.0<1>:f       {$6.dst}
        mul (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:f      r60.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r60.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r93.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r127.0<1;0>:f     r73.0<1>:f      
        mul (8|M0)               r14.0<1>:f    r61.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r126.0<1;0>:f     r72.0<1>:f      
        mul (8|M0)               r15.0<1>:f    r64.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r125.0<1;0>:f     r71.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r124.0<1;0>:f     r70.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r131.0<1;0>:f     r77.0<1>:f       {$12.dst}
        mul (8|M0)               acc6.0<1>:f   r65.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r130.0<1;0>:f     r76.0<1>:f      
        mul (8|M0)               acc7.0<1>:f   r58.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r129.0<1;0>:f     r75.0<1>:f      
        mad (8|M0)               r5.0<1>:f     acc0.0<1;0>:f     r128.0<1;0>:f     r74.0<1>:f      
(W)     add (1|M0)               r3.0<1>:f     r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r3.1<1>:f     r5.2<0;1,0>:f     r5.3<0;1,0>:f   
(W)     add (1|M0)               r6.2<1>:f     r5.4<0;1,0>:f     r5.5<0;1,0>:f    {$13.dst}
(W)     add (1|M0)               r6.3<1>:f     r5.6<0;1,0>:f     r5.7<0;1,0>:f   
(W)     add (1|M0)               r6.1<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {F@3}
(W)     add (1|M0)               r7.0<1>:f     r6.2<0;1,0>:f     r6.3<0;1,0>:f    {F@2}
(W)     add (1|M0)               r8.0<1>:f     r6.1<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@1}
        mul (8|M0)               r7.0<1>:f     r63.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
(W)     mad (1|M0)               r9.0<1>:f     r6.0<0;0>:f       r8.0<0;0>:f       -r37.2<0>:f      {Compacted,F@2}
        mul (8|M0)               r6.0<1>:f     r62.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r12.0<1>:f    r9.0<0;1,0>:f     r37.3<0;1,0>:f   {Compacted,F@2}
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r93.0<1;0>:f      r12.0<0>:f       {Compacted,F@1}
        mad (8|M0)               r4.0<1>:f     acc7.0<1;0>:f     r92.0<1;0>:f      r12.0<0>:f       {Compacted}
        mul (8|M0)               acc4.0<1>:f   r70.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r99.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    acc3.0<1;0>:f     r94.0<1;0>:f      r12.0<0>:f       {Compacted}
        mul (8|M0)               r11.0<1>:f    r71.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r15.0<1;0>:f      r98.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    acc4.0<1;0>:f     r124.0<1;0>:f     r12.0<0>:f       {Compacted}
        mul (8|M0)               r10.0<1>:f    acc6.0<1;1,0>:f   r123.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc5.0<1>:f   r14.0<1;0>:f      r95.0<1;0>:f      r12.0<0>:f       {Compacted}
        mul (8|M0)               r14.0<1>:f    r72.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mad (8|M0)               r21.0<1>:f    r11.0<1;0>:f      r125.0<1;0>:f     r12.0<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   r7.0<1;0>:f       r97.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      acc0.0<1;0>:f     r122.0<1>:f      {Compacted,F@5}
        mad (8|M0)               acc4.0<1>:f   r6.0<1;0>:f       r96.0<1;0>:f      r12.0<0>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r14.0<1;0>:f      r126.0<1;0>:f     r12.0<0>:f       {Compacted,F@5}
        mad (8|M0)               r25.0<1>:f    r19.0<1;0>:f      r127.0<1;0>:f     r12.0<0>:f       {Compacted}
        mul (8|M0)               acc2.0<1>:f   r74.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mad (8|M0)               acc7.0<1>:f   acc3.0<1;0>:f     acc1.0<1;0>:f     r121.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r75.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r15.0<1>:f    r76.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r18.0<1>:f    r77.0<1;1,0>:f    r37.2<0;1,0>:f   {Compacted}
        mad (8|M0)               r28.0<1>:f    acc2.0<1;0>:f     r128.0<1;0>:f     r12.0<0>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    acc7.0<1;0>:f     acc4.0<1;0>:f     r120.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r129.0<1;0>:f     r12.0<0>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r15.0<1;0>:f      r130.0<1;0>:f     r12.0<0>:f       {Compacted,F@5}
        mad (8|M0)               acc3.0<1>:f   r18.0<1;0>:f      r131.0<1;0>:f     r12.0<0>:f       {Compacted,F@5}
        mov (8|M0)               r135.0<1>:f   acc6.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc6.0<1>:f   r19.0<1;0>:f      acc5.0<1;0>:f     r91.0<1>:f       {Compacted,F@5}
        mov (8|M0)               r132.0<1>:f   acc4.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r117.0<1>:ud  r13.0<1;1,0>:ud                 
        mov (8|M0)               r116.0<1>:ud  r4.0<1;1,0>:ud                  
        mov (8|M0)               r118.0<1>:ud  r16.0<1;1,0>:ud                 
        mad (8|M0)               acc4.0<1>:f   acc6.0<1;0>:f     r16.0<1;0>:f      r90.0<1>:f      
        mov (8|M0)               r134.0<1>:f   acc0.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r136.0<1>:ud  r20.0<1;1,0>:ud                 
        mov (8|M0)               r119.0<1>:f   acc5.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r137.0<1>:ud  r21.0<1;1,0>:ud                 
        mad (8|M0)               acc0.0<1>:f   acc4.0<1;0>:f     r13.0<1;0>:f      r89.0<1>:f      
        mov (8|M0)               r133.0<1>:f   acc1.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r138.0<1>:ud  r24.0<1;1,0>:ud                 
        mov (8|M0)               r139.0<1>:ud  r25.0<1;1,0>:ud                 
        mov (8|M0)               r140.0<1>:ud  r28.0<1;1,0>:ud                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r4.0<1;0>:f       r88.0<1>:f      
        mov (8|M0)               r141.0<1>:f   acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r142.0<1>:f   acc7.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r143.0<1>:f   acc3.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r25.0<1;0>:f      r103.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r102.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r100.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc3.0<1;0>:f     r83.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc7.0<1;0>:f     r82.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc2.0<1;0>:f     r81.0<1>:f      
        mad (8|M0)               r8.0<1>:f     acc0.0<1;0>:f     r28.0<1;0>:f      r80.0<1>:f      
(W)     mov (4|M0)               r69.0<1>:ud   r8.0<1;1,0>:ud                   {F@1}
(W)     mov (4|M0)               r69.4<1>:ud   r8.4<1;1,0>:ud                  
(~f0.1) goto (8|M0)                          L4208                  L4208                
L4056:
(W)     add (1|M0)               r2.0<1>:f     r69.0<0;1,0>:f    r69.1<0;1,0>:f   {Compacted,I@3}
(W)     add (1|M0)               r2.1<1>:f     r69.2<0;1,0>:f    r69.3<0;1,0>:f  
(W)     add (1|M0)               r3.1<1>:f     r69.4<0;1,0>:f    r69.5<0;1,0>:f   {I@2}
(W)     add (1|M0)               r3.2<1>:f     r69.6<0;1,0>:f    r69.7<0;1,0>:f  
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r7.0<1>:ud    r31.6<0;1,0>:d    2:w              
(W)     add (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     r2.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r4.0<1>:f     r3.1<0;1,0>:f     r3.2<0;1,0>:f    {F@2}
(W)     add (1|M0)               r5.0<1>:f     r3.0<0;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     0x3DB504F3:f               {F@1}
(W)     send.ugm (1|M0)          null     r7      r6:1    a0.0        0x22008504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L4208:
        join (8|M0)                          L4368                                
L4224:
(W)     mov (1|M0)               a0.0<1>:ud    r3.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          null     r34     r84:4   a0.0        0x22003504           {ExBSO,$15} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          null     r35     r104:4  a0.0        0x22003504           {ExBSO,$0} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          null     r46     r108:4  a0.0        0x22003504           {ExBSO,$1} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          null     r47     r112:4  a0.0        0x22003504           {ExBSO,$2} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          null     r48     r116:4  a0.0        0x22003504           {ExBSO,$3} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          null     r49     r132:4  a0.0        0x22003504           {ExBSO,$4} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          null     r66     r136:4  a0.0        0x22003504           {ExBSO,$5} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          null     r67     r140:4  a0.0        0x22003504           {ExBSO,$6} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
L4368:
        join (8|M0)                          L4384                                
L4384:
(W)     mov (8|M0)               r255.0<1>:f   r30.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4408:
(W)     mov (16|M0)              null<1>:ud    0x4F29B67C:ud                             
(W)     mov (16|M0)              null<1>:ud    0x4E411F48:ud                             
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
