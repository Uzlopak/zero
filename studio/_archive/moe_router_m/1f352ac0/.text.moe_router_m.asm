// n bit 31 selects the zero-low-word FP32 layout for whole 128-column tiles.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r96.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     and (1|M0) r2.7<1>:ud r2.0<0;1,0>:ud 0x80000000:ud
(W)     and (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 0x7FFFFFFF:ud {I@1}
(W)     shl (1|M0)               r2.5<1>:d     r96.1<0;1,0>:d    4:w               {A@1}
(W)     shl (1|M0)               r2.6<1>:d     r96.8<0;1,0>:ub   1:w              
(W)     add (1|M0)               r97.3<1>:d    r2.5<0;1,0>:d     r2.6<0;1,0>:d    {I@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r97.3<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(~f1.1) goto (16|M0)                         L6384                  L6384                
L192:
(W)     add (1|M0)               r2.5<1>:d     r2.0<0;1,0>:d     -1:w               {Compacted}
(W)     or (1|M0)                r97.2<1>:d    r97.3<0;1,0>:d    1:w              
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r1.7<0;1,0>:ud    0x80:uw             
(W)     sel (1|M0)    (lt)f0.0   r2.6<1>:ud    r97.3<0;1,0>:ud   r2.5<0;1,0>:ud   {I@3}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r97.2<0;1,0>:ud   r2.5<0;1,0>:ud   {I@3}
(W)     mov (8|M0)               r100.0<1>:w   0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r1.14<0;1,0>:uw  {I@3}
(W)     mach (1|M0)              r99.0<1>:d    r2.6<0;1,0>:d     r1.7<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r1.14<0;1,0>:uw  {Compacted,I@4}
(W)     add (8|M0)               r100.8<1>:w   r100.0<1;1,0>:w   8:w               {I@4}
(W)     mach (1|M0)              r98.0<1>:d    r3.0<0;1,0>:d     r1.7<0;1,0>:d    {Compacted}
(~f1.0) goto (16|M0)                         L488                  L488                
L360:
        mov (16|M0)              r86.0<1>:ud   0x0:ud                             
        mov (16|M0)              r82.0<1>:ud   0x0:ud                             
        mov (16|M0)              r92.0<1>:ud   0x0:ud                             
        mov (16|M0)              r88.0<1>:ud   0x0:ud                             
        mov (16|M0)              r84.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r80.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r90.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r94.0<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r97.0<1>:d    0:w                              
        goto (16|M0)                         L488                  L2816                
L488:
        join (16|M0)                         L2816                                
L504:
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r1.6<0;1,0>:d     0:w               {Compacted}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r1.6<0;1,0>:ud    0x1:uw             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r1.6<0;1,0>:ud    0x2:uw             
        mov (16|M0)              r94.0<1>:ud   0x0:ud                              {F@1}
        mov (16|M0)              r92.0<1>:ud   0x0:ud                             
        mov (16|M0)              r90.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r88.0<1>:f    0.0:f                               {Compacted,I@7}
        mov (16|M0)              r86.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r84.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r82.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r80.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r97.14<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r1.6<0;1,0>:ud    0x3:uw             
(W)     shl (1|M0)               r97.6<1>:d    r1.7<0;1,0>:d     3:w              
(W)     mov (1|M0)               r97.5<1>:d    128:w                              
(W)     mov (1|M0)               r97.0<1>:d    0:w                              
L696:
(W)     cmp (16|M0) (eq)f1.1 null<1>:ud r2.7<0;1,0>:ud 0:uw
(W&f1.1) jmpi Lfull
// One 256-byte block per row. Expand each high word into its original
// FP32 bit pattern in the same lane and column order as the full loads.
(W)     shl (1|M0) r3.0<1>:ud r99.0<0;1,0>:ud 1:w
(W)     shl (1|M0) r4.0<1>:ud r98.0<0;1,0>:ud 1:w
(W)     mov (1|M0) a0.0<1>:ud r2.3<0;1,0>:d {A@1}
(W)     send.ugm (1|M0) r24 r3 null:0 a0.0 0x2280F500 {ExBSO,A@1,$3} // load.ugm.d32x64t.a32.bss[a0.0]
(W)     send.ugm (1|M0) r32 r4 null:0 a0.0 0x2280F500 {ExBSO,A@1,$1} // load.ugm.d32x64t.a32.bss[a0.0]
(W)     shl (16|M0) r64.0<1>:ud r24.0<1;1,0>:uw 16:ud {$3.dst}
(W)     shl (16|M0) r48.0<1>:ud r32.0<1;1,0>:uw 16:ud {$1.dst}
(W)     shl (16|M0) r66.0<1>:ud r25.0<1;1,0>:uw 16:ud
(W)     shl (16|M0) r50.0<1>:ud r33.0<1;1,0>:uw 16:ud
(W)     shl (16|M0) r68.0<1>:ud r26.0<1;1,0>:uw 16:ud
(W)     shl (16|M0) r52.0<1>:ud r34.0<1;1,0>:uw 16:ud
(W)     shl (16|M0) r70.0<1>:ud r27.0<1;1,0>:uw 16:ud
(W)     shl (16|M0) r54.0<1>:ud r35.0<1;1,0>:uw 16:ud
(W)     shl (16|M0) r72.0<1>:ud r28.0<1;1,0>:uw 16:ud
(W)     shl (16|M0) r56.0<1>:ud r36.0<1;1,0>:uw 16:ud
(W)     shl (16|M0) r74.0<1>:ud r29.0<1;1,0>:uw 16:ud
(W)     shl (16|M0) r58.0<1>:ud r37.0<1;1,0>:uw 16:ud
(W)     shl (16|M0) r76.0<1>:ud r30.0<1;1,0>:uw 16:ud
(W)     shl (16|M0) r60.0<1>:ud r38.0<1;1,0>:uw 16:ud
(W)     shl (16|M0) r78.0<1>:ud r31.0<1;1,0>:uw 16:ud
(W)     shl (16|M0) r62.0<1>:ud r39.0<1;1,0>:uw 16:ud
(W)     sync.nop null {I@1}
(W)     jmpi Lweights
Lfull:
(W)     shl (1|M0)               r3.0<1>:d     r99.0<0;1,0>:d    2:w               {Compacted,$3.src}
(W)     shl (1|M0)               r4.0<1>:d     r98.0<0;1,0>:d    2:w               {Compacted,$1.src}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     add (1|M0)               r6.0<1>:ud    r3.0<0;1,0>:ud    0x100:uw              {$5.src}
(W)     add (1|M0)               r7.0<1>:ud    r3.0<0;1,0>:ud    0x180:uw              {$6.src}
        sync.nop                             null                             {Compacted,$8.src}
(W)     add (1|M0)               r8.0<1>:ud    r4.0<0;1,0>:ud    0x80:uw              {I@5}
(W)     add (1|M0)               r9.0<1>:ud    r4.0<0;1,0>:ud    0x100:uw              {$4.src}
(W)     add (1|M0)               r10.0<1>:ud   r4.0<0;1,0>:ud    0x180:uw              {$2.src}
(W)     send.ugm (1|M0)          r64      r3      null:0  a0.0        0x2240E500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r68      r5      null:0  a0.0        0x2240E500           {ExBSO,A@6,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r72      r6      null:0  a0.0        0x2240E500           {ExBSO,A@5,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r48      r4      null:0  a0.0        0x2240E500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r76      r7      null:0  a0.0        0x2240E500           {ExBSO,A@4,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r52      r8      null:0  a0.0        0x2240E500           {ExBSO,A@3,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r56      r9      null:0  a0.0        0x2240E500           {ExBSO,A@2,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r60      r10     null:0  a0.0        0x2240E500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
Lweights:
(W)     mov (1|M0)               f1.1<1>:uw    r97.14<0;1,0>:uw                
(W)     add (1|M0)               r99.0<1>:d    r99.0<0;1,0>:d    128:w               {Compacted}
(W)     add (1|M0)               r98.0<1>:d    r98.0<0;1,0>:d    128:w               {Compacted}
(f1.1)  goto (16|M0)                         L2696                  L2696                
L1016:
(W)     shl (1|M0)               r97.4<1>:d    r97.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (1|M0)               r3.0<1>:ud    r97.4<0;1,0>:ud                  {I@2}
(W)     add (1|M0)               r20.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@1}
        sync.allrd                           ($1,$5,$6,$7)                
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.allrd                           ($2,$4,$8)                
(W)     send.ugm (1|M0)          r8       r20     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r21.0<1>:ud   r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r22.0<1>:ud   r3.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r12      r21     null:0  a0.0        0x2240E500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r22     null:0  a0.0        0x2240E500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.allwr                           ($3,$9)                
        mad (16|M0)              acc0.0<1>:f   r80.0<1;0>:f      r4.0<1;0>:f       r64.0<1>:f       {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r82.0<1;0>:f      r4.0<1;0>:f       r48.0<1>:f       {Compacted,$1.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r66.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r50.0<1>:f      
        sync.nop                             null                             {Compacted,$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r68.0<1>:f       {$7.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r8.0<1;0>:f       r52.0<1>:f       {$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r54.0<1>:f      
        sync.nop                             null                             {Compacted,$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r72.0<1>:f       {$5.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:f      r56.0<1>:f       {$4.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r58.0<1>:f      
        sync.nop                             null                             {Compacted,$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r76.0<1>:f       {$6.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r60.0<1>:f       {$2.dst}
        mad (16|M0)              r80.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r78.0<1>:f      
        mad (16|M0)              r82.0<1>:f    acc2.0<1;0>:f     r18.0<1;0>:f      r62.0<1>:f      
(~f1.0) goto (16|M0)                         L2696                  L2696                
L1504:
(W)     add (1|M0)               r2.5<1>:d     r97.0<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r20.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r8       r20     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r21.0<1>:ud   r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r22.0<1>:ud   r3.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r12      r21     null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r22     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (16|M0)              acc0.0<1>:f   r84.0<1;0>:f      r4.0<1;0>:f       r64.0<1>:f       {Compacted,$13.dst}
        mad (16|M0)              acc2.0<1>:f   r86.0<1;0>:f      r4.0<1;0>:f       r48.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r66.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r50.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r68.0<1>:f       {$14.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r8.0<1;0>:f       r52.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r72.0<1>:f       {$15.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:f      r56.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r76.0<1>:f       {$0.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r60.0<1>:f      
        mad (16|M0)              r84.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r78.0<1>:f      
        mad (16|M0)              r86.0<1>:f    acc2.0<1;0>:f     r18.0<1;0>:f      r62.0<1>:f      
(~f0.1) goto (16|M0)                         L2696                  L2696                
L1912:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.0<1>:d     r97.4<0;1,0>:d    r97.6<0;1,0>:d  
(W)     add (1|M0)               r20.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r8       r20     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r21.0<1>:ud   r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r22.0<1>:ud   r3.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r12      r21     null:0  a0.0        0x2240E500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r22     null:0  a0.0        0x2240E500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (16|M0)              acc0.0<1>:f   r88.0<1;0>:f      r4.0<1;0>:f       r64.0<1>:f       {Compacted,$9.dst}
        mad (16|M0)              acc2.0<1>:f   r90.0<1;0>:f      r4.0<1;0>:f       r48.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r66.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r50.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r68.0<1>:f       {$10.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r8.0<1;0>:f       r52.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r72.0<1>:f       {$11.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:f      r56.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r76.0<1>:f       {$12.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r60.0<1>:f      
        mad (16|M0)              r88.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r78.0<1>:f      
        mad (16|M0)              r90.0<1>:f    acc2.0<1;0>:f     r18.0<1;0>:f      r62.0<1>:f      
(~f0.0) goto (16|M0)                         L2696                  L2696                
L2312:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r97.4<0;0>:d      r1.7<0;0>:d       12:w              
(W)     add (1|M0)               r20.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r8       r20     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r21.0<1>:ud   r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r22.0<1>:ud   r3.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r12      r21     null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r22     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (16|M0)              acc0.0<1>:f   r92.0<1;0>:f      r4.0<1;0>:f       r64.0<1>:f       {Compacted,$13.dst}
        mad (16|M0)              acc2.0<1>:f   r94.0<1;0>:f      r4.0<1;0>:f       r48.0<1>:f       {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r66.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r50.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r68.0<1>:f       {$14.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r8.0<1;0>:f       r52.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r72.0<1>:f       {$15.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:f      r56.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r76.0<1>:f       {$0.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r60.0<1>:f      
        mad (16|M0)              r92.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r78.0<1>:f      
        mad (16|M0)              r94.0<1>:f    acc2.0<1;0>:f     r18.0<1;0>:f      r62.0<1>:f      
L2696:
        join (16|M0)                         L2816                                
L2712:
(W)     add (1|M0)               r2.5<1>:d     r97.5<0;1,0>:d    128:w              
(W)     add (1|M0)               r97.0<1>:d    r97.0<0;1,0>:d    128:w               {Compacted}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r2.5<0;1,0>:ud    r1.7<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r97.1<1>:d    r97.5<0;1,0>:d                  
(f1.1)  goto (16|M0)                         L2816                  L2816                
L2784:
(W)     mov (1|M0)               r97.5<1>:d    r2.5<0;1,0>:d                   
(W)     jmpi                                 L696                                
L2816:
        join (16|M0)                         L6384                                
L2832:
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r97.1<0;1,0>:ud   r1.7<0;1,0>:ud   {I@5}
(~f0.1) goto (16|M0)                         L4328                  L4328                
L2864:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r1.6<0;1,0>:d     0:w              
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r1.6<0;1,0>:ud    0x1:uw             
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r1.6<0;1,0>:ud    0x2:uw             
        sync.nop                             null                             {Compacted,$2.src}
        mov (16|M0)              r10.0<1>:ud   r94.0<1;1,0>:ud                  {F@1}
        sync.nop                             null                             {Compacted,$4.src}
        mov (16|M0)              r8.0<1>:ud    r92.0<1;1,0>:ud                  {$8.src}
        sync.nop                             null                             {Compacted,$6.src}
        mov (16|M0)              r6.0<1>:ud    r90.0<1;1,0>:ud                  {$5.src}
        mov (16|M0)              r126.0<1>:f   r88.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r124.0<1>:f   r86.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r122.0<1>:f   r84.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r120.0<1>:f   r82.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r118.0<1>:f   r80.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r97.12<1>:uw  f0.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r1.6<0;1,0>:ud    0x3:uw             
(W)     shl (1|M0)               r97.5<1>:d    r1.7<0;1,0>:d     3:w              
L3072:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     shl (1|M0)               r3.0<1>:d     r99.0<0;1,0>:d    2:w               {Compacted,$3.src}
        sync.nop                             null                             {Compacted,$10.src}
(W)     shl (1|M0)               r4.0<1>:d     r98.0<0;1,0>:d    2:w               {Compacted,$1.src}
(W)     mov (1|M0)               f0.0<1>:uw    r97.12<0;1,0>:uw                 {I@6}
(W)     send.ugm (1|M0)          r14      r3      null:0  a0.0        0x2220D500           {ExBSO,A@3,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r12      r4      null:0  a0.0        0x2220D500           {ExBSO,A@2,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(~f0.0) goto (16|M0)                         L3296                  L3296                
L3184:
        mov (16|M0)              r116.0<1>:ud  r10.0<1;1,0>:ud                 
        mov (16|M0)              r114.0<1>:ud  r8.0<1;1,0>:ud                  
        mov (16|M0)              r112.0<1>:ud  r6.0<1;1,0>:ud                  
        mov (16|M0)              r110.0<1>:ud  r126.0<1;1,0>:ud                 {F@5}
        mov (16|M0)              r108.0<1>:f   r124.0<1;1,0>:f                  {Compacted,F@4}
        mov (16|M0)              r106.0<1>:f   r122.0<1;1,0>:f                  {Compacted,F@4}
        mov (16|M0)              r104.0<1>:f   r120.0<1;1,0>:f                  {Compacted,F@4}
        mov (16|M0)              r102.0<1>:f   r118.0<1;1,0>:f                  {Compacted,F@4}
        goto (16|M0)                         L3296                  L4144                
L3296:
        join (16|M0)                         L4144                                
L3312:
(W)     shl (1|M0)               r97.4<1>:d    r97.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (1|M0)               r3.0<1>:ud    r97.4<0;1,0>:ud                  {I@2}
        sync.allrd                           ($7,$10)                
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$11.dst}
        mad (16|M0)              r80.0<1>:f    r118.0<1;0>:f     r4.0<1;0>:f       r14.0<1>:f       {Compacted,$9.dst}
        mad (16|M0)              r82.0<1>:f    r120.0<1;0>:f     r4.0<1;0>:f       r12.0<1>:f       {Compacted,$10.dst}
(f1.1)  goto (16|M0)                         L3544                  L3544                
L3432:
        mov (16|M0)              r116.0<1>:ud  r10.0<1;1,0>:ud                 
        mov (16|M0)              r114.0<1>:ud  r8.0<1;1,0>:ud                  
        mov (16|M0)              r112.0<1>:ud  r6.0<1;1,0>:ud                  
        mov (16|M0)              r110.0<1>:ud  r126.0<1;1,0>:ud                
        mov (16|M0)              r108.0<1>:f   r124.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r106.0<1>:f   r122.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r104.0<1>:f   r82.0<1;1,0>:f                   {Compacted,F@3}
        mov (16|M0)              r102.0<1>:f   r80.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L3544                  L4144                
L3544:
        join (16|M0)                         L4144                                
L3560:
(W)     add (1|M0)               r2.5<1>:d     r97.0<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mad (16|M0)              r84.0<1>:f    r122.0<1;0>:f     r4.0<1;0>:f       r14.0<1>:f       {Compacted,$12.dst}
        mad (16|M0)              r86.0<1>:f    r124.0<1;0>:f     r4.0<1;0>:f       r12.0<1>:f       {Compacted}
(f1.0)  goto (16|M0)                         L3760                  L3760                
L3648:
        mov (16|M0)              r116.0<1>:ud  r10.0<1;1,0>:ud                 
        mov (16|M0)              r114.0<1>:ud  r8.0<1;1,0>:ud                  
        mov (16|M0)              r112.0<1>:ud  r6.0<1;1,0>:ud                  
        mov (16|M0)              r110.0<1>:ud  r126.0<1;1,0>:ud                
        mov (16|M0)              r108.0<1>:f   r86.0<1;1,0>:f                   {Compacted,F@1}
        mov (16|M0)              r106.0<1>:f   r84.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r104.0<1>:f   r82.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r102.0<1>:f   r80.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L3760                  L4144                
L3760:
        join (16|M0)                         L4144                                
L3776:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.0<1>:d     r97.4<0;1,0>:d    r97.5<0;1,0>:d  
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mad (16|M0)              r88.0<1>:f    r126.0<1;0>:f     r4.0<1;0>:f       r14.0<1>:f       {Compacted,$13.dst}
        mad (16|M0)              r90.0<1>:f    r6.0<1;0>:f       r4.0<1;0>:f       r12.0<1>:f       {Compacted}
(f0.1)  goto (16|M0)                         L3968                  L3968                
L3856:
        mov (16|M0)              r116.0<1>:ud  r10.0<1;1,0>:ud                 
        mov (16|M0)              r114.0<1>:ud  r8.0<1;1,0>:ud                  
        mov (16|M0)              r112.0<1>:ud  r90.0<1;1,0>:ud                  {F@1}
        mov (16|M0)              r110.0<1>:ud  r88.0<1;1,0>:ud                 
        mov (16|M0)              r108.0<1>:f   r86.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r106.0<1>:f   r84.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r104.0<1>:f   r82.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r102.0<1>:f   r80.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L3968                  L4144                
L3968:
        join (16|M0)                         L4144                                
L3984:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r97.4<0;0>:d      r1.7<0;0>:d       12:w              
        mov (16|M0)              r112.0<1>:ud  r90.0<1;1,0>:ud                 
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@2,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mov (16|M0)              r110.0<1>:ud  r88.0<1;1,0>:ud                 
        mov (16|M0)              r108.0<1>:ud  r86.0<1;1,0>:ud                  {F@4}
        mov (16|M0)              r106.0<1>:ud  r84.0<1;1,0>:ud                  {F@3}
        mov (16|M0)              r104.0<1>:f   r82.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r102.0<1>:f   r80.0<1;1,0>:f                   {Compacted}
        mad (16|M0)              r92.0<1>:f    r8.0<1;0>:f       r4.0<1;0>:f       r14.0<1>:f       {Compacted,$14.dst}
        mad (16|M0)              r94.0<1>:f    r10.0<1;0>:f      r4.0<1;0>:f       r12.0<1>:f       {Compacted}
        mov (16|M0)              r116.0<1>:f   r94.0<1;1,0>:f                   {Compacted,F@1}
        mov (16|M0)              r114.0<1>:f   r92.0<1;1,0>:f                   {Compacted}
L4144:
        join (16|M0)                         L4328                                
L4160:
(W)     add (1|M0)               r97.1<1>:d    r97.1<0;1,0>:d    16:w               {Compacted}
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r97.1<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f0.0) goto (16|M0)                         L4328                  L4328                
L4200:
        mov (16|M0)              r10.0<1>:ud   r116.0<1;1,0>:ud                 {F@2}
        mov (16|M0)              r8.0<1>:ud    r114.0<1;1,0>:ud                 {F@1}
        mov (16|M0)              r6.0<1>:ud    r112.0<1;1,0>:ud                
        mov (16|M0)              r126.0<1>:f   r110.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r124.0<1>:f   r108.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r122.0<1>:f   r106.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r120.0<1>:f   r104.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r118.0<1>:f   r102.0<1;1,0>:f                  {Compacted}
(W)     add (1|M0)               r99.0<1>:d    r99.0<0;1,0>:d    16:w               {Compacted}
(W)     add (1|M0)               r98.0<1>:d    r98.0<0;1,0>:d    16:w               {Compacted}
(W)     add (1|M0)               r97.0<1>:d    r97.0<0;1,0>:d    16:w               {Compacted}
(W)     jmpi                                 L3072                                
L4328:
        join (16|M0)                         L6384                                
L4344:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r1.6<0;1,0>:d     0:w              
(f0.1)  goto (16|M0)                         L6384                  L6384                
L4376:
        sync.allrd                           ($1,$9,$10)                
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$3.src}
        mov (16|M0)              r3.0<1>:ud    r80.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r100.0<1;1,0>:w   0:w              
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     shl (1|M0)               r97.0<1>:d    r97.3<0;1,0>:d    2:w               {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L4624                  L4624                
L4576:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:f     r97.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r4.0<1>:f     r2.2<0;1,0>:f                    {Compacted,F@2}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L4624:
        join (16|M0)                         L6384                                
L4640:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$15.src}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r97.2<0;1,0>:ud   r2.0<0;1,0>:ud  
        cmp (16|M0)   (eq)f0.0   null<1>:w     r100.0<1;1,0>:w   0:w              
        mov (16|M0)              r3.0<1>:f     r82.0<1;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                              {$8.src}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L4920                  L4920                
L4864:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     or (1|M0)                r3.0<1>:ud    r97.0<0;1,0>:d    4:w              
(W)     mov (1|M0)               r4.0<1>:f     r2.2<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L4920:
        join (16|M0)                         L6384                                
L4936:
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r1.6<0;1,0>:d     1:w              
(f1.1)  goto (16|M0)                         L6384                  L6384                
L4968:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$0.src}
        mov (16|M0)              r3.0<1>:f     r84.0<1;1,0>:f                   {Compacted,I@1}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r100.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (1|M0)               r2.5<1>:d     r97.3<0;1,0>:d    r2.1<0;1,0>:d   
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     shl (1|M0)               r97.1<1>:d    r2.5<0;1,0>:d     2:w               {I@1}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L5200                  L5200                
L5144:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r97.1<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L5200:
        join (16|M0)                         L6384                                
L5216:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$11.src}
        mov (16|M0)              r3.0<1>:ud    r86.0<1;1,0>:ud                 
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L5408                  L5408                
L5352:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.0<1>:ud    r97.1<0;1,0>:d    4:w              
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L5408:
        join (16|M0)                         L6384                                
L5424:
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r1.6<0;1,0>:ud    0x2:uw             
(~f0.1) goto (16|M0)                         L6384                  L6384                
L5456:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$12.src}
        mov (16|M0)              r3.0<1>:f     r88.0<1;1,0>:f                   {Compacted,I@1}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r100.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     shl (1|M0)               r2.5<1>:d     r2.1<0;1,0>:d     3:w              
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r97.1<1>:d    r97.0<0;1,0>:d    r2.5<0;1,0>:d    {I@1}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L5688                  L5688                
L5632:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r97.1<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L5688:
        join (16|M0)                         L6384                                
L5704:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$13.src}
        mov (16|M0)              r3.0<1>:ud    r90.0<1;1,0>:ud                 
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L5896                  L5896                
L5840:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     or (1|M0)                r3.0<1>:ud    r97.1<0;1,0>:d    4:w              
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L5896:
        join (16|M0)                         L6384                                
L5912:
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r1.6<0;1,0>:d     3:w              
(f1.0)  goto (16|M0)                         L6384                  L6384                
L5944:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$14.src}
        mov (16|M0)              r3.0<1>:f     r92.0<1;1,0>:f                   {Compacted,I@1}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r100.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     mul (1|M0)               r97.1<1>:ud   r2.1<0;1,0>:ud    0xC:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r97.2<1>:d    r97.0<0;1,0>:d    r97.1<0;1,0>:d   {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L6176                  L6176                
L6120:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r97.2<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L6176:
        join (16|M0)                         L6384                                
L6192:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$15.src}
        mov (16|M0)              r3.0<1>:ud    r94.0<1;1,0>:ud                 
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L6384                  L6384                
L6328:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r3.0<1>:ud    r97.0<0;0>:d      r97.1<0;0>:d      4:w              
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L6384:
        join (16|M0)                         L6400                                
L6400:
(W)     mov (8|M0)               r127.0<1>:f   r96.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6424:
(W)     mov (16|M0)              null<1>:ud    0x4DF8F048:ud                             
(W)     mov (16|M0)              null<1>:ud    0xB4284E6A:ud                             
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
