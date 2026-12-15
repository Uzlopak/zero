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
(W)     add (1|M0)               r97.2<1>:d    r2.5<0;1,0>:d     r2.6<0;1,0>:d    {I@1}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r97.2<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(~f1.0) goto (16|M0)                         L11184                  L11184                
L192:
(W)     add (1|M0)               r2.5<1>:d     r2.0<0;1,0>:d     -1:w               {Compacted}
(W)     or (1|M0)                r115.3<1>:d   r97.2<0;1,0>:d    1:w              
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r1.7<0;1,0>:ud    0x80:uw             
(W)     sel (1|M0)    (lt)f0.0   r2.6<1>:ud    r97.2<0;1,0>:ud   r2.5<0;1,0>:ud   {I@3}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r115.3<0;1,0>:ud  r2.5<0;1,0>:ud   {I@3}
(W)     mov (8|M0)               r114.0<1>:w   0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r1.14<0;1,0>:uw  {I@3}
(W)     mach (1|M0)              r116.0<1>:d   r2.6<0;1,0>:d     r1.7<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r1.14<0;1,0>:uw  {Compacted,I@4}
(W)     add (8|M0)               r114.8<1>:w   r114.0<1;1,0>:w   8:w               {I@4}
(W)     mach (1|M0)              r115.0<1>:d   r3.0<0;1,0>:d     r1.7<0;1,0>:d    {Compacted}
(~f0.1) goto (16|M0)                         L584                  L584                
L360:
        mov (16|M0)              r104.0<1>:ud  0x0:ud                             
        mov (16|M0)              r100.0<1>:ud  0x0:ud                             
        mov (16|M0)              r94.0<1>:ud   0x0:ud                             
        mov (16|M0)              r90.0<1>:ud   0x0:ud                             
        mov (16|M0)              r86.0<1>:ud   0x0:ud                             
        mov (16|M0)              r82.0<1>:ud   0x0:ud                             
        mov (16|M0)              r110.0<1>:ud  0x0:ud                             
        mov (16|M0)              r106.0<1>:ud  0x0:ud                             
        mov (16|M0)              r102.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r98.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r92.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r88.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r84.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r80.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r108.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r112.0<1>:f   0.0:f                               {Compacted}
(W)     mov (2|M0)               r97.0<1>:d    0:w                              
        goto (16|M0)                         L584                  L4808                
L584:
        join (16|M0)                         L4808                                
L600:
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r1.6<0;1,0>:d     0:w              
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r1.6<0;1,0>:ud    0x2:uw             
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r1.6<0;1,0>:ud    0x3:uw             
(W)     mov (1|M0)               r97.14<1>:uw  f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r1.6<0;1,0>:ud    0x4:uw             
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r1.6<0;1,0>:ud    0x1:uw             
        mov (16|M0)              r112.0<1>:ud  0x0:ud                              {F@1}
        mov (16|M0)              r110.0<1>:ud  0x0:ud                             
        mov (16|M0)              r108.0<1>:ud  0x0:ud                             
        mov (16|M0)              r106.0<1>:ud  0x0:ud                             
        mov (16|M0)              r104.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r102.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r100.0<1>:f   0.0:f                               {Compacted}
        mov (16|M0)              r98.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r94.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r92.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r90.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r88.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r86.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r84.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r82.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r80.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r115.2<1>:uw  f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               r115.3<1>:uw  f0.0<0;1,0>:uw                  
(W)     mov (1|M0)               r115.4<1>:uw  f1.1<0;1,0>:uw                  
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r1.6<0;1,0>:ud    0x5:uw             
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r1.6<0;1,0>:ud    0x6:uw             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r1.6<0;1,0>:ud    0x7:uw             
(W)     shl (1|M0)               r97.6<1>:d    r1.7<0;1,0>:d     3:w              
(W)     shl (1|M0)               r97.5<1>:d    r1.7<0;1,0>:d     4:w              
(W)     mov (1|M0)               r97.4<1>:d    128:w                              
(W)     mov (1|M0)               r97.0<1>:d    0:w                              
(W)     mov (1|M0)               r97.15<1>:uw  f1.0<0;1,0>:uw                  
L1024:
(W)     cmp (16|M0) (eq)f1.0 null<1>:ud r2.7<0;1,0>:ud 0:uw
(W&f1.0) jmpi Lfull
// One 256-byte block per row. Expand each high word into its original
// FP32 bit pattern in the same lane and column order as the full loads.
(W)     shl (1|M0) r3.0<1>:ud r116.0<0;1,0>:ud 1:w
(W)     shl (1|M0) r4.0<1>:ud r115.0<0;1,0>:ud 1:w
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
(W)     shl (1|M0)               r3.0<1>:d     r116.0<0;1,0>:d   2:w               {Compacted,$6.src}
(W)     shl (1|M0)               r4.0<1>:d     r115.0<0;1,0>:d   2:w               {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     add (1|M0)               r6.0<1>:ud    r3.0<0;1,0>:ud    0x100:uw              {$2.src}
(W)     add (1|M0)               r7.0<1>:ud    r3.0<0;1,0>:ud    0x180:uw              {$5.src}
        sync.nop                             null                             {Compacted,$8.src}
(W)     add (1|M0)               r8.0<1>:ud    r4.0<0;1,0>:ud    0x80:uw              {I@5}
(W)     add (1|M0)               r9.0<1>:ud    r4.0<0;1,0>:ud    0x100:uw              {$4.src}
(W)     add (1|M0)               r10.0<1>:ud   r4.0<0;1,0>:ud    0x180:uw              {$1.src}
(W)     send.ugm (1|M0)          r64      r3      null:0  a0.0        0x2240E500           {ExBSO,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r68      r5      null:0  a0.0        0x2240E500           {ExBSO,A@6,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r72      r6      null:0  a0.0        0x2240E500           {ExBSO,A@5,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r48      r4      null:0  a0.0        0x2240E500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r76      r7      null:0  a0.0        0x2240E500           {ExBSO,A@4,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r52      r8      null:0  a0.0        0x2240E500           {ExBSO,A@3,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r56      r9      null:0  a0.0        0x2240E500           {ExBSO,A@2,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r60      r10     null:0  a0.0        0x2240E500           {ExBSO,A@1,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
Lweights:
(W)     mov (1|M0)               f1.0<1>:uw    r97.14<0;1,0>:uw                
(W)     add (1|M0)               r116.0<1>:d   r116.0<0;1,0>:d   128:w               {Compacted}
(W)     add (1|M0)               r115.0<1>:d   r115.0<0;1,0>:d   128:w               {Compacted}
(f1.0)  goto (16|M0)                         L4688                  L4688                
L1344:
(W)     shl (1|M0)               r97.3<1>:d    r97.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (1|M0)               r3.0<1>:ud    r97.3<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               f1.0<1>:uw    r97.15<0;1,0>:uw                
(W)     add (1|M0)               r20.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@2}
        sync.allrd                           ($2,$3,$5,$7)                
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.allrd                           ($1,$4,$8)                
(W)     send.ugm (1|M0)          r8       r20     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r21.0<1>:ud   r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r22.0<1>:ud   r3.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r12      r21     null:0  a0.0        0x2240E500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r22     null:0  a0.0        0x2240E500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        sync.allwr                           ($6,$9)                
        mad (16|M0)              acc0.0<1>:f   r80.0<1;0>:f      r4.0<1;0>:f       r64.0<1>:f       {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r82.0<1;0>:f      r4.0<1;0>:f       r48.0<1>:f       {Compacted,$3.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r66.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r50.0<1>:f      
        sync.nop                             null                             {Compacted,$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r68.0<1>:f       {$7.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r8.0<1;0>:f       r52.0<1>:f       {$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r54.0<1>:f      
        sync.nop                             null                             {Compacted,$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r72.0<1>:f       {$2.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:f      r56.0<1>:f       {$4.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r58.0<1>:f      
        sync.nop                             null                             {Compacted,$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r76.0<1>:f       {$5.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r60.0<1>:f       {$1.dst}
        mad (16|M0)              r80.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r78.0<1>:f      
        mad (16|M0)              r82.0<1>:f    acc2.0<1;0>:f     r18.0<1;0>:f      r62.0<1>:f      
(~f1.0) goto (16|M0)                         L4688                  L4688                
L1848:
(W)     add (1|M0)               r2.5<1>:d     r97.0<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               f1.0<1>:uw    r115.2<0;1,0>:uw                
(W)     add (1|M0)               r20.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@2}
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
(~f1.0) goto (16|M0)                         L4688                  L4688                
L2272:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.0<1>:d     r97.3<0;1,0>:d    r97.6<0;1,0>:d  
(W)     mov (1|M0)               f1.0<1>:uw    r115.3<0;1,0>:uw                
(W)     add (1|M0)               r20.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@2}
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
(~f1.0) goto (16|M0)                         L4688                  L4688                
L2688:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r97.3<0;0>:d      r1.7<0;0>:d       12:w              
(W)     mov (1|M0)               f1.0<1>:uw    r115.4<0;1,0>:uw                
(W)     add (1|M0)               r20.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@2}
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
(~f1.0) goto (16|M0)                         L4688                  L4688                
L3104:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.0<1>:d     r97.3<0;1,0>:d    r97.5<0;1,0>:d  
(W)     add (1|M0)               r20.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r8       r20     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r21.0<1>:ud   r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r22.0<1>:ud   r3.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r12      r21     null:0  a0.0        0x2240E500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r22     null:0  a0.0        0x2240E500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (16|M0)              acc0.0<1>:f   r98.0<1;0>:f      r4.0<1;0>:f       r64.0<1>:f       {Compacted,$9.dst}
        mad (16|M0)              acc2.0<1>:f   r100.0<1;0>:f     r4.0<1;0>:f       r48.0<1>:f       {Compacted}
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
        mad (16|M0)              r98.0<1>:f    acc0.0<1;0>:f     r18.0<1;0>:f      r78.0<1>:f      
        mad (16|M0)              r100.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r62.0<1>:f      
(~f0.1) goto (16|M0)                         L4688                  L4688                
L3504:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r97.3<0;0>:d      r1.7<0;0>:d       20:w              
(W)     add (1|M0)               r20.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r8       r20     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r21.0<1>:ud   r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r22.0<1>:ud   r3.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r12      r21     null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r22     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (16|M0)              acc0.0<1>:f   r102.0<1;0>:f     r4.0<1;0>:f       r64.0<1>:f       {Compacted,$13.dst}
        mad (16|M0)              acc2.0<1>:f   r104.0<1;0>:f     r4.0<1;0>:f       r48.0<1>:f       {Compacted}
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
        mad (16|M0)              r102.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r78.0<1>:f      
        mad (16|M0)              r104.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r62.0<1>:f      
(~f0.0) goto (16|M0)                         L4688                  L4688                
L3904:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r97.3<0;0>:d      r1.7<0;0>:d       24:w              
(W)     add (1|M0)               r20.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r8       r20     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r21.0<1>:ud   r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r22.0<1>:ud   r3.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r12      r21     null:0  a0.0        0x2240E500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r22     null:0  a0.0        0x2240E500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (16|M0)              acc0.0<1>:f   r106.0<1;0>:f     r4.0<1;0>:f       r64.0<1>:f       {Compacted,$9.dst}
        mad (16|M0)              acc2.0<1>:f   r108.0<1;0>:f     r4.0<1;0>:f       r48.0<1>:f       {Compacted}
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
        mad (16|M0)              r106.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r78.0<1>:f      
        mad (16|M0)              r108.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r62.0<1>:f      
(~f1.1) goto (16|M0)                         L4688                  L4688                
L4304:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r97.3<0;0>:d      r1.7<0;0>:d       28:w              
(W)     add (1|M0)               r20.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@1}
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2240E500           {ExBSO,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r8       r20     null:0  a0.0        0x2240E500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r21.0<1>:ud   r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r22.0<1>:ud   r3.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r12      r21     null:0  a0.0        0x2240E500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r22     null:0  a0.0        0x2240E500           {ExBSO,A@1,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        mad (16|M0)              acc0.0<1>:f   r110.0<1;0>:f     r4.0<1;0>:f       r64.0<1>:f       {Compacted,$13.dst}
        mad (16|M0)              acc2.0<1>:f   r112.0<1;0>:f     r4.0<1;0>:f       r48.0<1>:f       {Compacted}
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
        mad (16|M0)              r110.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r78.0<1>:f      
        mad (16|M0)              r112.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r62.0<1>:f      
L4688:
        join (16|M0)                         L4808                                
L4704:
(W)     add (1|M0)               r2.5<1>:d     r97.4<0;1,0>:d    128:w              
(W)     add (1|M0)               r97.0<1>:d    r97.0<0;1,0>:d    128:w               {Compacted}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r2.5<0;1,0>:ud    r1.7<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r97.1<1>:d    r97.4<0;1,0>:d                  
(f1.0)  goto (16|M0)                         L4808                  L4808                
L4776:
(W)     mov (1|M0)               r97.4<1>:d    r2.5<0;1,0>:d                   
(W)     jmpi                                 L1024                                
L4808:
        join (16|M0)                         L11184                                
L4824:
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r97.1<0;1,0>:ud   r1.7<0;1,0>:ud   {I@5}
(~f0.0) goto (16|M0)                         L7184                  L7184                
L4856:
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r1.6<0;1,0>:d     0:w               {Compacted}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r1.6<0;1,0>:ud    0x2:uw             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r1.6<0;1,0>:ud    0x3:uw             
(W)     mov (1|M0)               r97.12<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r1.6<0;1,0>:ud    0x4:uw             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r1.6<0;1,0>:ud    0x1:uw             
        mov (16|M0)              r36.0<1>:ud   r112.0<1;1,0>:ud                 {F@1}
        mov (16|M0)              r34.0<1>:ud   r110.0<1;1,0>:ud                
        mov (16|M0)              r32.0<1>:ud   r108.0<1;1,0>:ud                
        mov (16|M0)              r30.0<1>:ud   r106.0<1;1,0>:ud                
        mov (16|M0)              r28.0<1>:f    r104.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r26.0<1>:f    r102.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r22.0<1>:f    r100.0<1;1,0>:f                  {Compacted}
        mov (16|M0)              r24.0<1>:f    r98.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r20.0<1>:f    r94.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r18.0<1>:f    r92.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r16.0<1>:f    r90.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r14.0<1>:f    r88.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r12.0<1>:f    r86.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r10.0<1>:f    r84.0<1;1,0>:f                   {Compacted,$1.src}
        sync.nop                             null                             {Compacted,$4.src}
        mov (16|M0)              r8.0<1>:f     r82.0<1;1,0>:f                   {Compacted,$8.src}
        sync.nop                             null                             {Compacted,$5.src}
        mov (16|M0)              r6.0<1>:f     r80.0<1;1,0>:f                   {Compacted,$2.src}
(W)     mov (1|M0)               r97.14<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r97.15<1>:uw  f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               r115.2<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r1.6<0;1,0>:ud    0x5:uw             
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r1.6<0;1,0>:ud    0x6:uw             
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r1.6<0;1,0>:ud    0x7:uw             
(W)     shl (1|M0)               r97.5<1>:d    r1.7<0;1,0>:d     3:w              
(W)     shl (1|M0)               r97.4<1>:d    r1.7<0;1,0>:d     4:w              
(W)     mov (1|M0)               r97.13<1>:uw  f1.1<0;1,0>:uw                  
L5240:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     shl (1|M0)               r3.0<1>:d     r116.0<0;1,0>:d   2:w               {Compacted,$6.src}
        sync.nop                             null                             {Compacted,$10.src}
(W)     shl (1|M0)               r4.0<1>:d     r115.0<0;1,0>:d   2:w               {Compacted,$3.src}
(W)     mov (1|M0)               f1.1<1>:uw    r97.12<0;1,0>:uw                
(W)     send.ugm (1|M0)          r40      r3      null:0  a0.0        0x2220D500           {ExBSO,A@3,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r38      r4      null:0  a0.0        0x2220D500           {ExBSO,A@2,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(~f1.1) goto (16|M0)                         L5368                  L5368                
L5352:
        goto (16|M0)                         L5368                  L7088                
L5368:
        join (16|M0)                         L7088                                
L5384:
(W)     shl (1|M0)               r97.3<1>:d    r97.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (1|M0)               r3.0<1>:ud    r97.3<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               f1.1<1>:uw    r97.13<0;1,0>:uw                
        sync.allrd                           ($7,$10)                
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@2,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        sync.allwr                           ($9,$11)                
        mad (16|M0)              r80.0<1>:f    r6.0<1;0>:f       r4.0<1;0>:f       r40.0<1>:f       {Compacted,F@1}
        mad (16|M0)              r82.0<1>:f    r8.0<1;0>:f       r4.0<1;0>:f       r38.0<1>:f       {Compacted,$10.dst}
(f1.1)  goto (16|M0)                         L5560                  L5560                
L5528:
        mov (16|M0)              r8.0<1>:f     r82.0<1;1,0>:f                   {Compacted,F@1}
        mov (16|M0)              r6.0<1>:f     r80.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L5560                  L7088                
L5560:
        join (16|M0)                         L7088                                
L5576:
(W)     add (1|M0)               r2.5<1>:d     r97.0<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r2.5<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               f1.1<1>:uw    r97.14<0;1,0>:uw                
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@2,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mad (16|M0)              r84.0<1>:f    r10.0<1;0>:f      r4.0<1;0>:f       r40.0<1>:f       {Compacted,$12.dst}
        mad (16|M0)              r86.0<1>:f    r12.0<1;0>:f      r4.0<1;0>:f       r38.0<1>:f       {Compacted}
(f1.1)  goto (16|M0)                         L5728                  L5728                
L5680:
        mov (16|M0)              r12.0<1>:f    r86.0<1;1,0>:f                   {Compacted,F@1}
        mov (16|M0)              r10.0<1>:f    r84.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r8.0<1>:f     r82.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r6.0<1>:f     r80.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L5728                  L7088                
L5728:
        join (16|M0)                         L7088                                
L5744:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.0<1>:d     r97.3<0;1,0>:d    r97.5<0;1,0>:d  
(W)     mov (1|M0)               f1.1<1>:uw    r97.15<0;1,0>:uw                
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@2,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mad (16|M0)              r88.0<1>:f    r14.0<1;0>:f      r4.0<1;0>:f       r40.0<1>:f       {Compacted,$13.dst}
        mad (16|M0)              r90.0<1>:f    r16.0<1;0>:f      r4.0<1;0>:f       r38.0<1>:f       {Compacted}
(f1.1)  goto (16|M0)                         L5904                  L5904                
L5840:
        mov (16|M0)              r16.0<1>:f    r90.0<1;1,0>:f                   {Compacted,F@1}
        mov (16|M0)              r14.0<1>:f    r88.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r12.0<1>:f    r86.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r10.0<1>:f    r84.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r8.0<1>:f     r82.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r6.0<1>:f     r80.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L5904                  L7088                
L5904:
        join (16|M0)                         L7088                                
L5920:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r97.3<0;0>:d      r1.7<0;0>:d       12:w              
(W)     mov (1|M0)               f1.1<1>:uw    r115.2<0;1,0>:uw                
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@2,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mad (16|M0)              r92.0<1>:f    r18.0<1;0>:f      r4.0<1;0>:f       r40.0<1>:f       {Compacted,$14.dst}
        mad (16|M0)              r94.0<1>:f    r20.0<1;0>:f      r4.0<1;0>:f       r38.0<1>:f       {Compacted}
(f1.1)  goto (16|M0)                         L6096                  L6096                
L6016:
        mov (16|M0)              r20.0<1>:f    r94.0<1;1,0>:f                   {Compacted,F@1}
        mov (16|M0)              r18.0<1>:f    r92.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r16.0<1>:f    r90.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r14.0<1>:f    r88.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r12.0<1>:f    r86.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r10.0<1>:f    r84.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r8.0<1>:f     r82.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r6.0<1>:f     r80.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L6096                  L7088                
L6096:
        join (16|M0)                         L7088                                
L6112:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.0<1>:d     r97.3<0;1,0>:d    r97.4<0;1,0>:d  
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mad (16|M0)              r98.0<1>:f    r24.0<1;0>:f      r4.0<1;0>:f       r40.0<1>:f       {Compacted,$15.dst}
        mad (16|M0)              r100.0<1>:f   r22.0<1;0>:f      r4.0<1;0>:f       r38.0<1>:f       {Compacted}
(f1.0)  goto (16|M0)                         L6304                  L6304                
L6192:
        mov (16|M0)              r22.0<1>:ud   r100.0<1;1,0>:ud                 {F@1}
        mov (16|M0)              r24.0<1>:ud   r98.0<1;1,0>:ud                 
        mov (16|M0)              r20.0<1>:f    r94.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r18.0<1>:f    r92.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r16.0<1>:f    r90.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r14.0<1>:f    r88.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r12.0<1>:f    r86.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r10.0<1>:f    r84.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r8.0<1>:f     r82.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r6.0<1>:f     r80.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L6304                  L7088                
L6304:
        join (16|M0)                         L7088                                
L6320:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r97.3<0;0>:d      r1.7<0;0>:d       20:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mad (16|M0)              r102.0<1>:f   r26.0<1;0>:f      r4.0<1;0>:f       r40.0<1>:f       {Compacted,$0.dst}
        mad (16|M0)              r104.0<1>:f   r28.0<1;0>:f      r4.0<1;0>:f       r38.0<1>:f       {Compacted}
(f0.1)  goto (16|M0)                         L6544                  L6544                
L6400:
        mov (16|M0)              r28.0<1>:ud   r104.0<1;1,0>:ud                 {F@1}
        mov (16|M0)              r26.0<1>:ud   r102.0<1;1,0>:ud                
        mov (16|M0)              r22.0<1>:ud   r100.0<1;1,0>:ud                
        mov (16|M0)              r24.0<1>:ud   r98.0<1;1,0>:ud                 
        mov (16|M0)              r20.0<1>:f    r94.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r18.0<1>:f    r92.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r16.0<1>:f    r90.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r14.0<1>:f    r88.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r12.0<1>:f    r86.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r10.0<1>:f    r84.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r8.0<1>:f     r82.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r6.0<1>:f     r80.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L6544                  L7088                
L6544:
        join (16|M0)                         L7088                                
L6560:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r97.3<0;0>:d      r1.7<0;0>:d       24:w              
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@1,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mad (16|M0)              r106.0<1>:f   r30.0<1;0>:f      r4.0<1;0>:f       r40.0<1>:f       {Compacted,$11.dst}
        mad (16|M0)              r108.0<1>:f   r32.0<1;0>:f      r4.0<1;0>:f       r38.0<1>:f       {Compacted}
(f0.0)  goto (16|M0)                         L6816                  L6816                
L6640:
        mov (16|M0)              r32.0<1>:ud   r108.0<1;1,0>:ud                 {F@1}
        mov (16|M0)              r30.0<1>:ud   r106.0<1;1,0>:ud                
        mov (16|M0)              r28.0<1>:ud   r104.0<1;1,0>:ud                
        mov (16|M0)              r26.0<1>:ud   r102.0<1;1,0>:ud                
        mov (16|M0)              r22.0<1>:ud   r100.0<1;1,0>:ud                
        mov (16|M0)              r24.0<1>:ud   r98.0<1;1,0>:ud                 
        mov (16|M0)              r20.0<1>:f    r94.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r18.0<1>:f    r92.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r16.0<1>:f    r90.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r14.0<1>:f    r88.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r12.0<1>:f    r86.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r10.0<1>:f    r84.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r8.0<1>:f     r82.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r6.0<1>:f     r80.0<1;1,0>:f                   {Compacted}
        goto (16|M0)                         L6816                  L7088                
L6816:
        join (16|M0)                         L7088                                
L6832:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     mad (1|M0)               r3.0<1>:d     r97.3<0;0>:d      r1.7<0;0>:d       28:w              
        mov (16|M0)              r32.0<1>:ud   r108.0<1;1,0>:ud                
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2220D500           {ExBSO,A@2,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        mov (16|M0)              r30.0<1>:ud   r106.0<1;1,0>:ud                
        mov (16|M0)              r28.0<1>:ud   r104.0<1;1,0>:ud                
        mov (16|M0)              r26.0<1>:ud   r102.0<1;1,0>:ud                
        mov (16|M0)              r22.0<1>:ud   r100.0<1;1,0>:ud                
        mov (16|M0)              r24.0<1>:ud   r98.0<1;1,0>:ud                 
        mov (16|M0)              r20.0<1>:ud   r94.0<1;1,0>:ud                  {F@7}
        mov (16|M0)              r18.0<1>:ud   r92.0<1;1,0>:ud                  {F@7}
        mov (16|M0)              r16.0<1>:f    r90.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r14.0<1>:f    r88.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r12.0<1>:f    r86.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r10.0<1>:f    r84.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r8.0<1>:f     r82.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r6.0<1>:f     r80.0<1;1,0>:f                   {Compacted}
        mad (16|M0)              r110.0<1>:f   r34.0<1;0>:f      r4.0<1;0>:f       r40.0<1>:f       {Compacted,$12.dst}
        mad (16|M0)              r112.0<1>:f   r36.0<1;0>:f      r4.0<1;0>:f       r38.0<1>:f       {Compacted}
        mov (16|M0)              r36.0<1>:f    r112.0<1;1,0>:f                  {Compacted,F@1}
        mov (16|M0)              r34.0<1>:f    r110.0<1;1,0>:f                  {Compacted}
L7088:
        join (16|M0)                         L7184                                
L7104:
(W)     add (1|M0)               r97.1<1>:d    r97.1<0;1,0>:d    16:w               {Compacted}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r97.1<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f1.1) goto (16|M0)                         L7184                  L7184                
L7144:
(W)     add (1|M0)               r116.0<1>:d   r116.0<0;1,0>:d   16:w               {Compacted}
(W)     add (1|M0)               r115.0<1>:d   r115.0<0;1,0>:d   16:w               {Compacted}
(W)     add (1|M0)               r97.0<1>:d    r97.0<0;1,0>:d    16:w               {Compacted}
(W)     jmpi                                 L5240                                
L7184:
        join (16|M0)                         L11184                                
L7200:
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r1.6<0;1,0>:d     0:w              
(f1.1)  goto (16|M0)                         L11184                  L11184                
L7232:
        sync.allrd                           ($3,$9,$10)                
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$6.src}
        mov (16|M0)              r3.0<1>:ud    r80.0<1;1,0>:ud                 
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r114.0<1;1,0>:w   0:w              
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     shl (1|M0)               r97.0<1>:d    r97.2<0;1,0>:d    2:w               {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L7480                  L7480                
L7432:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:f     r97.0<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r4.0<1>:f     r2.2<0;1,0>:f                    {Compacted,F@2}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L7480:
        join (16|M0)                         L11184                                
L7496:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$13.src}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r115.3<0;1,0>:ud  r2.0<0;1,0>:ud  
        cmp (16|M0)   (eq)f1.0   null<1>:w     r114.0<1;1,0>:w   0:w              
        mov (16|M0)              r3.0<1>:f     r82.0<1;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                              {$8.src}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.0   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.2<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L7776                  L7776                
L7720:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     or (1|M0)                r3.0<1>:ud    r97.0<0;1,0>:d    4:w              
(W)     mov (1|M0)               r4.0<1>:f     r2.2<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L7776:
        join (16|M0)                         L11184                                
L7792:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r1.6<0;1,0>:d     1:w              
(f0.1)  goto (16|M0)                         L11184                  L11184                
L7824:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$14.src}
        mov (16|M0)              r3.0<1>:f     r84.0<1;1,0>:f                   {Compacted,I@1}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r114.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (1|M0)               r2.5<1>:d     r97.2<0;1,0>:d    r2.1<0;1,0>:d   
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     shl (1|M0)               r97.1<1>:d    r2.5<0;1,0>:d     2:w               {I@1}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L8056                  L8056                
L8000:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r97.1<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L8056:
        join (16|M0)                         L11184                                
L8072:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$15.src}
        mov (16|M0)              r3.0<1>:ud    r86.0<1;1,0>:ud                 
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L8264                  L8264                
L8208:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r3.0<1>:ud    r97.1<0;1,0>:d    4:w              
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L8264:
        join (16|M0)                         L11184                                
L8280:
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r1.6<0;1,0>:ud    0x2:uw             
(~f1.1) goto (16|M0)                         L11184                  L11184                
L8312:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$0.src}
        mov (16|M0)              r3.0<1>:f     r88.0<1;1,0>:f                   {Compacted,I@1}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r114.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     shl (1|M0)               r2.5<1>:d     r2.1<0;1,0>:d     3:w              
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r97.1<1>:d    r97.0<0;1,0>:d    r2.5<0;1,0>:d    {I@1}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L8544                  L8544                
L8488:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r97.1<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L8544:
        join (16|M0)                         L11184                                
L8560:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$11.src}
        mov (16|M0)              r3.0<1>:ud    r90.0<1;1,0>:ud                 
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L8752                  L8752                
L8696:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     or (1|M0)                r3.0<1>:ud    r97.1<0;1,0>:d    4:w              
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L8752:
        join (16|M0)                         L11184                                
L8768:
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r1.6<0;1,0>:d     3:w               {Compacted}
(f0.0)  goto (16|M0)                         L11184                  L11184                
L8792:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$12.src}
        mov (16|M0)              r3.0<1>:f     r92.0<1;1,0>:f                   {Compacted,I@1}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r114.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     mul (1|M0)               r97.1<1>:ud   r2.1<0;1,0>:ud    0xC:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r97.2<1>:d    r97.0<0;1,0>:d    r97.1<0;1,0>:d   {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L9024                  L9024                
L8968:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r97.2<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L9024:
        join (16|M0)                         L11184                                
L9040:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$13.src}
        mov (16|M0)              r3.0<1>:ud    r94.0<1;1,0>:ud                 
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L9232                  L9232                
L9176:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r3.0<1>:ud    r97.0<0;0>:d      r97.1<0;0>:d      4:w              
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L9232:
        join (16|M0)                         L11184                                
L9248:
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r1.6<0;1,0>:ud    0x4:uw             
(~f0.1) goto (16|M0)                         L11184                  L11184                
L9280:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$14.src}
        mov (16|M0)              r3.0<1>:f     r98.0<1;1,0>:f                   {Compacted,I@1}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r114.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     shl (1|M0)               r2.5<1>:d     r2.1<0;1,0>:d     4:w              
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r97.1<1>:d    r97.0<0;1,0>:d    r2.5<0;1,0>:d    {I@1}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L9512                  L9512                
L9456:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r97.1<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L9512:
        join (16|M0)                         L11184                                
L9528:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$15.src}
        mov (16|M0)              r3.0<1>:ud    r100.0<1;1,0>:ud                
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L9720                  L9720                
L9664:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     or (1|M0)                r3.0<1>:ud    r97.1<0;1,0>:d    4:w              
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L9720:
        join (16|M0)                         L11184                                
L9736:
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r1.6<0;1,0>:d     5:w              
(f1.1)  goto (16|M0)                         L11184                  L11184                
L9768:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$0.src}
        mov (16|M0)              r3.0<1>:f     r102.0<1;1,0>:f                  {Compacted,I@1}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r114.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     mul (1|M0)               r97.1<1>:ud   r2.1<0;1,0>:ud    0x14:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r97.2<1>:d    r97.0<0;1,0>:d    r97.1<0;1,0>:d   {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L10000                  L10000                
L9944:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r97.2<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L10000:
        join (16|M0)                         L11184                                
L10016:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$11.src}
        mov (16|M0)              r3.0<1>:ud    r104.0<1;1,0>:ud                
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L10208                  L10208                
L10152:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r3.0<1>:ud    r97.0<0;0>:d      r97.1<0;0>:d      4:w              
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L10208:
        join (16|M0)                         L11184                                
L10224:
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r1.6<0;1,0>:ud    0x6:uw             
(~f0.0) goto (16|M0)                         L11184                  L11184                
L10256:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$12.src}
        mov (16|M0)              r3.0<1>:f     r106.0<1;1,0>:f                  {Compacted,I@1}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r114.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     mul (1|M0)               r2.5<1>:ud    r2.1<0;1,0>:ud    0x18:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r97.1<1>:d    r97.0<0;1,0>:d    r2.5<0;1,0>:d    {I@1}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L10488                  L10488                
L10432:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r97.1<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L10488:
        join (16|M0)                         L11184                                
L10504:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$13.src}
        mov (16|M0)              r3.0<1>:ud    r108.0<1;1,0>:ud                
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L10696                  L10696                
L10640:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     or (1|M0)                r3.0<1>:ud    r97.1<0;1,0>:d    4:w              
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L10696:
        join (16|M0)                         L11184                                
L10712:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r1.6<0;1,0>:d     7:w              
(f0.1)  goto (16|M0)                         L11184                  L11184                
L10744:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$14.src}
        mov (16|M0)              r3.0<1>:f     r110.0<1;1,0>:f                  {Compacted,I@1}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r114.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     mul (1|M0)               r97.1<1>:ud   r2.1<0;1,0>:ud    0x1C:uw             
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r97.2<1>:d    r97.0<0;1,0>:d    r97.1<0;1,0>:d   {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L10976                  L10976                
L10920:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r97.2<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L10976:
        join (16|M0)                         L11184                                
L10992:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$15.src}
        mov (16|M0)              r3.0<1>:ud    r112.0<1;1,0>:ud                
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.5<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.6<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.6<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L11184                  L11184                
L11128:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r3.0<1>:ud    r97.0<0;0>:d      r97.1<0;0>:d      4:w              
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L11184:
        join (16|M0)                         L11200                                
L11200:
(W)     mov (8|M0)               r127.0<1>:f   r96.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L11224:
(W)     mov (16|M0)              null<1>:ud    0x5B7964CC:ud                             
(W)     mov (16|M0)              null<1>:ud    0xDEA4EC0D:ud                             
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
