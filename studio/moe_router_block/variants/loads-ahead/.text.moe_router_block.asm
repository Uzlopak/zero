// moe_router_block(x, w, y, k, n). Bit 31 of n means every FP32 low word
// is zero and w stores just the high words. Each matrix selects its own layout.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r24.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     and (1|M0) r2.4<1>:ud r1.7<0;1,0>:ud 0x80000000:ud
(W)     and (1|M0) r1.7<1>:ud r1.7<0;1,0>:ud 0x7FFFFFFF:ud {I@1}
(W)     shl (1|M0)               r2.3<1>:d     r24.1<0;1,0>:d    4:w               {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r24.8<0;1,0>:ub   1:w              
(W)     add (1|M0)               r25.0<1>:d    r2.3<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@1}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r25.0<0;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f1.1) goto (16|M0)                         L2008                  L2008                
L184:
(W)     add (1|M0)               r2.3<1>:d     r1.7<0;1,0>:d     -1:w              
(W)     or (1|M0)                r25.1<1>:d    r25.0<0;1,0>:d    1:w               {Compacted}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r1.6<0;1,0>:ud    0x80:uw             
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r25.0<0;1,0>:ud   r2.3<0;1,0>:ud   {I@3}
(W)     sel (1|M0)    (lt)f0.0   r4.0<1>:ud    r25.1<0;1,0>:ud   r2.3<0;1,0>:ud   {I@3}
(W)     mov (8|M0)               r42.0<1>:w    0x76543210:v                              
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r1.12<0;1,0>:uw  {Compacted,I@3}
(W)     mach (1|M0)              r43.0<1>:d    r3.0<0;1,0>:d     r1.6<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r1.12<0;1,0>:uw  {Compacted,I@4}
(W)     add (8|M0)               r42.8<1>:w    r42.0<1;1,0>:w    8:w               {I@4}
(W)     mach (1|M0)              r44.0<1>:d    r4.0<0;1,0>:d     r1.6<0;1,0>:d    {Compacted}
(~f1.0) goto (16|M0)                         L392                  L392                
L336:
        mov (16|M0)              r92.0<1>:ud   0x0:ud                             
        mov (16|M0)              r94.0<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r43.4<1>:d    0:w                              
        goto (16|M0)                         L392                  L1264                
L392:
        join (16|M0)                         L1264                                
L408:
        mov (16|M0)              r92.0<1>:ud   0x0:ud                             
        mov (16|M0)              r94.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r25.2<1>:d    128:w                              
(W)     mov (1|M0)               r43.4<1>:d    0:w                              
(W)     cmp (16|M0) (eq)f0.0 null<1>:ud r2.4<0;1,0>:ud 0:uw
(W&f0.0) jmpi L464
// High words only. Each logical subgroup of 16 owns two rows. Lane l
// sums columns l + 16*j in order. This path always has whole 128-column tiles.
(W)     mov (1|M0) a0.2<1>:ud r2.0<0;1,0>:d {A@1}
(W)     mov (1|M0) a0.0<1>:ud r2.1<0;1,0>:d {A@1}
(W)     mov (1|M0) r3.0<1>:ud 0:ud
(W)     mov (1|M0) r6.0<1>:ud 256:ud
(W)     shl (1|M0) r4.0<1>:ud r43.0<0;1,0>:ud 1:w
(W)     shl (1|M0) r5.0<1>:ud r44.0<0;1,0>:ud 1:w
// Sums in acc0-acc3 (row0 lanes 0-7, 8-15, row1 likewise), BF16 weights read by the mad, and the next tile's
// loads in flight while a tile is summed: tile A is x r8-23 and w r64-71, r96-103; tile B x r26-41, w r48-63.
(W)     mov (8|M0) acc0.0<1>:f 0.0:f {A@1}
(W)     mov (8|M0) acc1.0<1>:f 0.0:f
(W)     mov (8|M0) acc2.0<1>:f 0.0:f
(W)     mov (8|M0) acc3.0<1>:f 0.0:f
(W)     send.ugm (1|M0) r8 r3 null:0 a0.2 0x2280F500 {ExBSO,A@1,$1} // load.ugm.d32x64t.a32.bss[a0.2]
(W)     send.ugm (1|M0) r16 r6 null:0 a0.2 0x2280F500 {ExBSO,A@1,$2} // load.ugm.d32x64t.a32.bss[a0.2]
(W)     send.ugm (1|M0) r64 r4 null:0 a0.0 0x2280F500 {ExBSO,A@1,$3} // load.ugm.d32x64t.a32.bss[a0.0]
(W)     send.ugm (1|M0) r96 r5 null:0 a0.0 0x2280F500 {ExBSO,A@1,$4} // load.ugm.d32x64t.a32.bss[a0.0]
(W)     add (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud 512:uw {$1.src}
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 512:uw {$2.src}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 256:uw {$3.src}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 256:uw {$4.src}
// r25.2 counts the columns whose loads are issued. Issue B if a tile follows A, then sum A.
Lhigh:
(W)     cmp (16|M0) (lt)f0.0 null<1>:ud r25.2<0;1,0>:ud r1.6<0;1,0>:ud {I@1}
(W&f0.0) send.ugm (1|M0) r26 r3 null:0 a0.2 0x2280F500 {ExBSO,A@1,$5} // load.ugm.d32x64t.a32.bss[a0.2]
(W&f0.0) send.ugm (1|M0) r34 r6 null:0 a0.2 0x2280F500 {ExBSO,A@1,$6} // load.ugm.d32x64t.a32.bss[a0.2]
(W&f0.0) send.ugm (1|M0) r48 r4 null:0 a0.0 0x2280F500 {ExBSO,A@1,$7} // load.ugm.d32x64t.a32.bss[a0.0]
(W&f0.0) send.ugm (1|M0) r56 r5 null:0 a0.0 0x2280F500 {ExBSO,A@1,$8} // load.ugm.d32x64t.a32.bss[a0.0]
(W)     add (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud 512:uw {$5.src}
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 512:uw {$6.src}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 256:uw {$7.src}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 256:uw {$8.src}
        sync.allwr ($1,$2,$3,$4)
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r64.0<1;0>:bf r8.0<1>:f {F@1}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r64.8<1;0>:bf r9.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r96.0<1;0>:bf r8.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r96.8<1;0>:bf r9.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r65.0<1;0>:bf r10.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r65.8<1;0>:bf r11.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r97.0<1;0>:bf r10.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r97.8<1;0>:bf r11.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:bf r12.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r66.8<1;0>:bf r13.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r98.0<1;0>:bf r12.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r98.8<1;0>:bf r13.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r67.0<1;0>:bf r14.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r67.8<1;0>:bf r15.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r99.0<1;0>:bf r14.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r99.8<1;0>:bf r15.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:bf r16.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r68.8<1;0>:bf r17.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r100.0<1;0>:bf r16.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r100.8<1;0>:bf r17.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r69.0<1;0>:bf r18.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r69.8<1;0>:bf r19.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r101.0<1;0>:bf r18.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r101.8<1;0>:bf r19.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r70.0<1;0>:bf r20.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r70.8<1;0>:bf r21.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r102.0<1;0>:bf r20.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r102.8<1;0>:bf r21.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r71.0<1;0>:bf r22.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r71.8<1;0>:bf r23.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r103.0<1;0>:bf r22.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r103.8<1;0>:bf r23.0<1>:f
(W&~f0.0) jmpi Lsums
// B holds the next tile. Issue A's loads if a tile follows B, then sum B.
(W)     add (1|M0) r25.2<1>:ud r25.2<0;1,0>:ud 128:uw
(W)     cmp (16|M0) (lt)f0.0 null<1>:ud r25.2<0;1,0>:ud r1.6<0;1,0>:ud {I@1}
(W&f0.0) send.ugm (1|M0) r8 r3 null:0 a0.2 0x2280F500 {ExBSO,A@1,$1} // load.ugm.d32x64t.a32.bss[a0.2]
(W&f0.0) send.ugm (1|M0) r16 r6 null:0 a0.2 0x2280F500 {ExBSO,A@1,$2} // load.ugm.d32x64t.a32.bss[a0.2]
(W&f0.0) send.ugm (1|M0) r64 r4 null:0 a0.0 0x2280F500 {ExBSO,A@1,$3} // load.ugm.d32x64t.a32.bss[a0.0]
(W&f0.0) send.ugm (1|M0) r96 r5 null:0 a0.0 0x2280F500 {ExBSO,A@1,$4} // load.ugm.d32x64t.a32.bss[a0.0]
(W)     add (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud 512:uw {$1.src}
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 512:uw {$2.src}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 256:uw {$3.src}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 256:uw {$4.src}
        sync.allwr ($5,$6,$7,$8)
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r48.0<1;0>:bf r26.0<1>:f {F@1}
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r48.8<1;0>:bf r27.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r56.0<1;0>:bf r26.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r56.8<1;0>:bf r27.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r49.0<1;0>:bf r28.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r49.8<1;0>:bf r29.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r57.0<1;0>:bf r28.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r57.8<1;0>:bf r29.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r50.0<1;0>:bf r30.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r50.8<1;0>:bf r31.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r58.0<1;0>:bf r30.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r58.8<1;0>:bf r31.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r51.0<1;0>:bf r32.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r51.8<1;0>:bf r33.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r59.0<1;0>:bf r32.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r59.8<1;0>:bf r33.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r52.0<1;0>:bf r34.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r52.8<1;0>:bf r35.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r60.0<1;0>:bf r34.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r60.8<1;0>:bf r35.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r53.0<1;0>:bf r36.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r53.8<1;0>:bf r37.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r61.0<1;0>:bf r36.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r61.8<1;0>:bf r37.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r54.0<1;0>:bf r38.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r54.8<1;0>:bf r39.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r62.0<1;0>:bf r38.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r62.8<1;0>:bf r39.0<1>:f
(W)     mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r55.0<1;0>:bf r40.0<1>:f
(W)     mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r55.8<1;0>:bf r41.0<1>:f
(W)     mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r63.0<1;0>:bf r40.0<1>:f
(W)     mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r63.8<1;0>:bf r41.0<1>:f
(W&~f0.0) jmpi Lsums
(W)     add (1|M0) r25.2<1>:ud r25.2<0;1,0>:ud 128:uw
(W)     jmpi Lhigh
Lsums:
(W)     mov (8|M0) r94.0<1>:f acc0.0<1;1,0>:f {F@1}
(W)     mov (8|M0) r95.0<1>:f acc1.0<1;1,0>:f
(W)     mov (8|M0) r92.0<1>:f acc2.0<1;1,0>:f
(W)     mov (8|M0) r93.0<1>:f acc3.0<1;1,0>:f
(W)     jmpi L1576
L464:
(W)     mov (1|M0)               a0.2<1>:ud    r2.0<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r43.4<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r4.0<1>:d     r43.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r44.0<0;1,0>:d    2:w               {Compacted}
(W)     send.ugm (1|M0)          r8       r3      null:0  a0.2        0x2240E500           {ExBSO,A@3,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r26      r4      null:0  a0.0        0x2240E500           {ExBSO,A@2,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r46      r5      null:0  a0.0        0x2240E500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r62.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw             
(W)     add (1|M0)               r63.0<1>:ud   r4.0<0;1,0>:ud    0x80:uw             
(W)     add (1|M0)               r64.0<1>:ud   r5.0<0;1,0>:ud    0x80:uw             
(W)     send.ugm (1|M0)          r12      r62     null:0  a0.2        0x2240E500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r30      r63     null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r50      r64     null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r65.0<1>:ud   r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r66.0<1>:ud   r4.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r67.0<1>:ud   r5.0<0;1,0>:ud    0x100:uw             
(W)     send.ugm (1|M0)          r16      r65     null:0  a0.2        0x2240E500           {ExBSO,A@3,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r34      r66     null:0  a0.0        0x2240E500           {ExBSO,A@2,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r54      r67     null:0  a0.0        0x2240E500           {ExBSO,A@1,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r68.0<1>:ud   r3.0<0;1,0>:ud    0x180:uw             
(W)     add (1|M0)               r69.0<1>:ud   r4.0<0;1,0>:ud    0x180:uw             
(W)     add (1|M0)               r70.0<1>:ud   r5.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r20      r68     null:0  a0.2        0x2240E500           {ExBSO,A@3,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r38      r69     null:0  a0.0        0x2240E500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r58      r70     null:0  a0.0        0x2240E500           {ExBSO,A@1,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r25.3<1>:d    r25.2<0;1,0>:d    128:w              
(W)     mov (1|M0)               r43.5<1>:d    r25.2<0;1,0>:d                  
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r25.3<0;1,0>:ud   r1.6<0;1,0>:ud   {I@2}
(W)     add (1|M0)               r43.4<1>:d    r43.4<0;1,0>:d    128:w              
(W)     add (1|M0)               r43.0<1>:d    r43.0<0;1,0>:d    128:w               {Compacted}
(W)     add (1|M0)               r44.0<1>:d    r44.0<0;1,0>:d    128:w               {Compacted}
        sync.allwr                           ($1,$2)                
        mad (16|M0)              acc0.0<1>:f   r94.0<1;0>:f      r8.0<1;0>:f       r26.0<1>:f       {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r92.0<1;0>:f      r8.0<1;0>:f       r46.0<1>:f       {Compacted,$3.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r28.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r10.0<1;0>:f      r48.0<1>:f      
        sync.nop                             null                             {Compacted,$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r30.0<1>:f       {$4.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:f      r50.0<1>:f       {$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r32.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r52.0<1>:f      
        sync.nop                             null                             {Compacted,$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r34.0<1>:f       {$7.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r54.0<1>:f       {$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r36.0<1>:f      
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r56.0<1>:f      
        sync.nop                             null                             {Compacted,$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r38.0<1>:f       {$10.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r58.0<1>:f       {$12.dst}
        mad (16|M0)              r94.0<1>:f    acc0.0<1;0>:f     r22.0<1;0>:f      r40.0<1>:f      
        mad (16|M0)              r92.0<1>:f    acc2.0<1;0>:f     r22.0<1;0>:f      r60.0<1>:f      
(f0.1)  goto (16|M0)                         L1264                  L1264                
L1232:
(W)     mov (1|M0)               r25.2<1>:d    r25.3<0;1,0>:d                  
(W)     jmpi                                 L464                                
L1264:
        join (16|M0)                         L2008                                
L1280:
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r43.5<0;1,0>:ud   r1.6<0;1,0>:ud   {I@7}
(~f0.1) goto (16|M0)                         L1560                  L1560                
L1312:
(W)     mov (1|M0)               a0.0<1>:ud    r2.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:d     r43.4<0;1,0>:d    2:w               {Compacted,I@7}
(W)     shl (1|M0)               r4.0<1>:d     r43.0<0;1,0>:d    2:w               {Compacted,I@7}
(W)     shl (1|M0)               r5.0<1>:d     r44.0<0;1,0>:d    2:w               {Compacted,I@7}
(W)     send.ugm (1|M0)          r6       r3      null:0  a0.0        0x2220D500           {ExBSO,A@3,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r43.5<1>:d    r43.5<0;1,0>:d    16:w              
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r43.5<0;1,0>:ud   r1.6<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r8       r4      null:0  a0.0        0x2220D500           {ExBSO,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,F@7}
(W)     send.ugm (1|M0)          r12      r5      null:0  a0.0        0x2220D500           {ExBSO,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        sync.allwr                           ($13,$14)                
        mad (16|M0)              r94.0<1>:f    r94.0<1;0>:f      r6.0<1;0>:f       r8.0<1>:f        {Compacted,F@2}
        sync.nop                             null                             {Compacted,$15.dst}
        mad (16|M0)              r92.0<1>:f    r92.0<1;0>:f      r6.0<1;0>:f       r12.0<1>:f       {Compacted,F@2}
(~f0.0) goto (16|M0)                         L1560                  L1560                
L1512:
(W)     add (1|M0)               r43.0<1>:d    r43.0<0;1,0>:d    16:w               {Compacted}
(W)     add (1|M0)               r44.0<1>:d    r44.0<0;1,0>:d    16:w               {Compacted}
(W)     add (1|M0)               r43.4<1>:d    r43.4<0;1,0>:d    16:w              
(W)     jmpi                                 L1312                                
L1560:
        join (16|M0)                         L2008                                
L1576:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                             
        mov (16|M0)              r3.0<1>:ud    r94.0<1;1,0>:ud                  {F@2}
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r42.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r8.1<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r25.4<1>:f    r8.0<0;1,0>:f     r8.1<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L1776                  L1776                
L1720:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r25.0<0;1,0>:d    2:w              
(W)     mov (1|M0)               r4.0<1>:f     r25.4<0;1,0>:f                   {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L1776:
        join (16|M0)                         L2008                                
L1792:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$0.src}
        mov (16|M0)              r3.0<1>:ud    r92.0<1;1,0>:ud                 
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r25.1<0;1,0>:ud   r1.7<0;1,0>:ud  
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r42.0<1;1,0>:w    0:w              
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r8.1<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r25.5<1>:f    r8.0<0;1,0>:f     r8.1<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L2008                  L2008                
L1952:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r25.1<0;1,0>:d    2:w              
(W)     mov (1|M0)               r4.0<1>:f     r25.5<0;1,0>:f                   {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L2008:
        join (16|M0)                         L2024                                
L2024:
(W)     mov (8|M0)               r127.0<1>:f   r24.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2048:
(W)     mov (16|M0)              null<1>:ud    0x928FB4E0:ud                             
(W)     mov (16|M0)              null<1>:ud    0x53392854:ud                             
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
