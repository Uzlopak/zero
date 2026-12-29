L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r92.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop null {$0.dst}
// The path the engine takes is written by hand; the compiled kernel after Lcompiled serves what it leaves out: the gate (swiglu), a
// divisor that is no power of two, k from 16,384 and a capacity from 65,536 rows. Every thread of the kernel goes the same way.
(W)     add (1|M0) r4.2<1>:ud r2.6<0;1,0>:ud -1:w {A@1}
(W)     and (1|M0) r4.2<1>:ud r4.2<0;1,0>:ud r2.6<0;1,0>:ud {A@1}
(W)     shr (1|M0) r4.3<1>:ud r2.4<0;1,0>:ud 14:w
(W)     shr (1|M0) r4.4<1>:ud r2.5<0;1,0>:ud 16:w
(W)     or (1|M0) r4.2<1>:ud r4.2<0;1,0>:ud r4.3<0;1,0>:ud {A@1}
(W)     bfn.0xFE (1|M0) (gt)f0.0 r4.2<1>:ud r4.2<0;0>:ud r4.4<0;0>:ud r2.7<0>:ud {A@1}
        sync.nop null {A@1}
(W&f0.0) jmpi Lcompiled
// r4.0: expert * 4. r4.1: the tile's first entry. A tile past the end of the list ends here.
(W)     mov (1|M0) a0.3<1>:ud r3.3<0;1,0>:ud {A@1}
(W)     shl (1|M0) r4.0<1>:ud r0.1<0;1,0>:ud 2:w
(W)     shl (1|M0) r4.1<1>:ud r0.6<0;1,0>:ud 3:w
(W)     send.ugm (1|M0) r8 r4 null:0 a0.3 0x22108500 {ExBSO,A@1,$1}
(W)     cmp (8|M0) (ge)f0.1 null<1>:ud r4.1<0;1,0>:ud r8.0<0;1,0>:ud {$1.dst}
        sync.nop null {A@1}
(W&f0.1) jmpi Lhand_done
// r5.0: entries in this tile (8 at most). r5.1: the last of them.
(W)     add (1|M0) r5.0<1>:d r8.0<0;1,0>:d -r4.1<0;1,0>:d {A@1}
(W)     sel (1|M0) (lt)f1.0 r5.0<1>:ud r5.0<0;1,0>:ud 0x8:uw {A@1}
(W)     add (1|M0) r5.1<1>:ud r5.0<0;1,0>:ud -1:w {A@1}
(W)     mov (1|M0) a0.0<1>:ud r3.1<0;1,0>:ud
(W)     mov (1|M0) a0.1<1>:ud r3.6<0;1,0>:ud
(W)     mov (1|M0) a0.2<1>:ud r3.4<0;1,0>:ud
(W)     mov (1|M0) a0.4<1>:ud r3.5<0;1,0>:ud
(W)     send.ugm (1|M0) r9 r4 null:0 a0.4 0x22108500 {ExBSO,A@1,$3}
// r12: list[min(lane, last)], the eight entries of the tile.
(W)     mov (8|M0) r10.0<1>:uw 0x76543210:v
(W)     mov (8|M0) r11.0<1>:ud r10.0<1;1,0>:uw {A@1}
(W)     sel (8|M0) (lt)f1.0 r11.0<1>:ud r11.0<1;1,0>:ud r5.1<0;1,0>:ud {A@1}
(W)     mul (1|M0) r5.2<1>:ud r0.1<0;1,0>:ud r2.10<0;1,0>:uw {A@1}
(W)     add (1|M0) r5.2<1>:ud r5.2<0;1,0>:ud r4.1<0;1,0>:ud {A@1}
(W)     shl (1|M0) r5.2<1>:ud r5.2<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) r5.2<1>:ud r5.2<0;1,0>:ud r3.0<0;1,0>:ud {A@1}
(W)     shl (8|M0) r11.0<1>:ud r11.0<1;1,0>:ud 2:w {A@1}
(W)     add (8|M0) r11.0<1>:ud r11.0<1;1,0>:ud r5.2<0;1,0>:ud {A@1}
(W)     send.ugm (8|M0) r12 r11 null:0 a0.2 0x22100500 {ExBSO,A@1,$2}
// r6.0: log2 of the divisor (0 for 0 and 1). r5.4: k * 4. r5.5: k * 2. r38: this thread's slice g and k / 32. r39.0: loop rounds.
(W)     sel (1|M0) (ge)f1.0 r5.3<1>:ud r2.6<0;1,0>:ud 0x1:uw {A@1}
(W)     fbl (1|M0) r6.0<1>:ud r5.3<0;1,0>:ud {A@1}
(W)     shl (1|M0) r5.4<1>:ud r2.4<0;1,0>:ud 2:w
(W)     shl (1|M0) r5.5<1>:ud r2.4<0;1,0>:ud 1:w
(W)     shr (1|M0) r38.1<1>:ud r2.4<0;1,0>:ud 5:w
(W)     mov (1|M0) r38.0<1>:ud r0.8<0;1,0>:ub
(W)     add (1|M0) r39.0<1>:ud r38.1<0;1,0>:ud 15:uw {A@1}
(W)     shr (1|M0) r39.0<1>:ud r39.0<0;1,0>:ud 4:w {A@1}
        sync.nop null {$2.dst}
(W)     shr (8|M0) r13.0<1>:ud r12.0<1;1,0>:ud r6.0<0;1,0>:ud {A@1}
(W)     mul (8|M0) r13.0<1>:ud r13.0<1;1,0>:ud r5.8<0;1,0>:uw {A@1}
(W)     shl (1|M0) r5.6<1>:ud r0.8<0;1,0>:ub 7:w
(W)     add (8|M0) r14.0<1>:ud r13.0<1;1,0>:ud r5.6<0;1,0>:ud {A@1}
// r20..27 and r28..35: the eight row addresses of the two banks, one slice and eight slices ahead.
(W)     mov (1|M0) r20.0<1>:ud r14.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r21.0<1>:ud r14.1<0;1,0>:ud
(W)     mov (1|M0) r22.0<1>:ud r14.2<0;1,0>:ud
(W)     mov (1|M0) r23.0<1>:ud r14.3<0;1,0>:ud
(W)     mov (1|M0) r24.0<1>:ud r14.4<0;1,0>:ud
(W)     mov (1|M0) r25.0<1>:ud r14.5<0;1,0>:ud
(W)     mov (1|M0) r26.0<1>:ud r14.6<0;1,0>:ud
(W)     mov (1|M0) r27.0<1>:ud r14.7<0;1,0>:ud
(W)     add (8|M0) r14.0<1>:ud r14.0<1;1,0>:ud 1024:uw {A@1}
(W)     mov (1|M0) r28.0<1>:ud r14.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r29.0<1>:ud r14.1<0;1,0>:ud
(W)     mov (1|M0) r30.0<1>:ud r14.2<0;1,0>:ud
(W)     mov (1|M0) r31.0<1>:ud r14.3<0;1,0>:ud
(W)     mov (1|M0) r32.0<1>:ud r14.4<0;1,0>:ud
(W)     mov (1|M0) r33.0<1>:ud r14.5<0;1,0>:ud
(W)     mov (1|M0) r34.0<1>:ud r14.6<0;1,0>:ud
(W)     mov (1|M0) r35.0<1>:ud r14.7<0;1,0>:ud
// r36, r37: where this slice's two halves go. (starts + first entry) * 2k bytes, then 512 bytes a slice.
        sync.nop null {$3.dst}
(W)     add (1|M0) r36.0<1>:ud r9.0<0;1,0>:ud r4.1<0;1,0>:ud {A@1}
(W)     mul (1|M0) r36.0<1>:ud r36.0<0;1,0>:ud r5.10<0;1,0>:uw {A@1}
(W)     shl (1|M0) r5.7<1>:ud r0.8<0;1,0>:ub 9:w
(W)     add (1|M0) r36.0<1>:ud r36.0<0;1,0>:ud r5.7<0;1,0>:ud {A@1}
(W)     add (1|M0) r37.0<1>:ud r36.0<0;1,0>:ud 256:uw {A@1}
// Bank A, r40..71: eight rows of 32 FP32 for slice g. Bank B, r72..103: for slice g + 8.
(W)     cmp (8|M0) (lt)f1.1 null<1>:ud r38.0<0;1,0>:ud r38.1<0;1,0>:ud {A@1}
        sync.nop null {A@1}
(W&f1.1) send.ugm (1|M0) r40 r20 null:0 a0.0 0x2240E500 {ExBSO,A@1,$0}
(W&f1.1) send.ugm (1|M0) r44 r21 null:0 a0.0 0x2240E500 {ExBSO,A@1,$1}
(W&f1.1) send.ugm (1|M0) r48 r22 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
(W&f1.1) send.ugm (1|M0) r52 r23 null:0 a0.0 0x2240E500 {ExBSO,A@1,$3}
(W&f1.1) send.ugm (1|M0) r56 r24 null:0 a0.0 0x2240E500 {ExBSO,A@1,$4}
(W&f1.1) send.ugm (1|M0) r60 r25 null:0 a0.0 0x2240E500 {ExBSO,A@1,$5}
(W&f1.1) send.ugm (1|M0) r64 r26 null:0 a0.0 0x2240E500 {ExBSO,A@1,$6}
(W&f1.1) send.ugm (1|M0) r68 r27 null:0 a0.0 0x2240E500 {ExBSO,A@1,$7}
(W)     add (1|M0) r39.1<1>:ud r38.0<0;1,0>:ud 8:uw {A@1}
(W)     cmp (8|M0) (lt)f1.1 null<1>:ud r39.1<0;1,0>:ud r38.1<0;1,0>:ud {A@1}
        sync.nop null {A@1}
(W&f1.1) send.ugm (1|M0) r72 r28 null:0 a0.0 0x2240E500 {ExBSO,A@1,$8}
(W&f1.1) send.ugm (1|M0) r76 r29 null:0 a0.0 0x2240E500 {ExBSO,A@1,$9}
(W&f1.1) send.ugm (1|M0) r80 r30 null:0 a0.0 0x2240E500 {ExBSO,A@1,$10}
(W&f1.1) send.ugm (1|M0) r84 r31 null:0 a0.0 0x2240E500 {ExBSO,A@1,$11}
(W&f1.1) send.ugm (1|M0) r88 r32 null:0 a0.0 0x2240E500 {ExBSO,A@1,$12}
(W&f1.1) send.ugm (1|M0) r92 r33 null:0 a0.0 0x2240E500 {ExBSO,A@1,$13}
(W&f1.1) send.ugm (1|M0) r96 r34 null:0 a0.0 0x2240E500 {ExBSO,A@1,$14}
(W&f1.1) send.ugm (1|M0) r100 r35 null:0 a0.0 0x2240E500 {ExBSO,A@1,$15}
// Output: row i of the slice's first 16 channels in r104+i, of the other 16 in r112+i, as FP16.
Lloop:
        sync.allwr ($0,$1,$2,$3,$4,$5,$6,$7)
        sync.allrd ($8,$9)
(W)     cmp (8|M0) (lt)f1.0 null<1>:ud r38.0<0;1,0>:ud r38.1<0;1,0>:ud {A@1}
(W)     mov (8|M0) r104.0<1>:hf r40.0<1;1,0>:f
(W)     mov (8|M0) r104.8<1>:hf r41.0<1;1,0>:f
(W)     mov (8|M0) r112.0<1>:hf r42.0<1;1,0>:f
(W)     mov (8|M0) r112.8<1>:hf r43.0<1;1,0>:f
(W)     mov (8|M0) r105.0<1>:hf r44.0<1;1,0>:f
(W)     mov (8|M0) r105.8<1>:hf r45.0<1;1,0>:f
(W)     mov (8|M0) r113.0<1>:hf r46.0<1;1,0>:f
(W)     mov (8|M0) r113.8<1>:hf r47.0<1;1,0>:f
(W)     mov (8|M0) r106.0<1>:hf r48.0<1;1,0>:f
(W)     mov (8|M0) r106.8<1>:hf r49.0<1;1,0>:f
(W)     mov (8|M0) r114.0<1>:hf r50.0<1;1,0>:f
(W)     mov (8|M0) r114.8<1>:hf r51.0<1;1,0>:f
(W)     mov (8|M0) r107.0<1>:hf r52.0<1;1,0>:f
(W)     mov (8|M0) r107.8<1>:hf r53.0<1;1,0>:f
(W)     mov (8|M0) r115.0<1>:hf r54.0<1;1,0>:f
(W)     mov (8|M0) r115.8<1>:hf r55.0<1;1,0>:f
(W)     mov (8|M0) r108.0<1>:hf r56.0<1;1,0>:f
(W)     mov (8|M0) r108.8<1>:hf r57.0<1;1,0>:f
(W)     mov (8|M0) r116.0<1>:hf r58.0<1;1,0>:f
(W)     mov (8|M0) r116.8<1>:hf r59.0<1;1,0>:f
(W)     mov (8|M0) r109.0<1>:hf r60.0<1;1,0>:f
(W)     mov (8|M0) r109.8<1>:hf r61.0<1;1,0>:f
(W)     mov (8|M0) r117.0<1>:hf r62.0<1;1,0>:f
(W)     mov (8|M0) r117.8<1>:hf r63.0<1;1,0>:f
(W)     mov (8|M0) r110.0<1>:hf r64.0<1;1,0>:f
(W)     mov (8|M0) r110.8<1>:hf r65.0<1;1,0>:f
(W)     mov (8|M0) r118.0<1>:hf r66.0<1;1,0>:f
(W)     mov (8|M0) r118.8<1>:hf r67.0<1;1,0>:f
(W)     mov (8|M0) r111.0<1>:hf r68.0<1;1,0>:f
(W)     mov (8|M0) r111.8<1>:hf r69.0<1;1,0>:f
(W)     mov (8|M0) r119.0<1>:hf r70.0<1;1,0>:f
(W)     mov (8|M0) r119.8<1>:hf r71.0<1;1,0>:f
(W&f1.0) send.ugm (1|M0) null r36 r104:8 a0.1 0x220CF504 {ExBSO,A@1,$0}
(W&f1.0) send.ugm (1|M0) null r37 r112:8 a0.1 0x220CF504 {ExBSO,A@1,$1}
(W)     add (1|M0) r39.1<1>:ud r38.0<0;1,0>:ud 16:uw {A@1}
(W)     cmp (8|M0) (lt)f1.1 null<1>:ud r39.1<0;1,0>:ud r38.1<0;1,0>:ud {A@1}
(W)     add (1|M0) r20.0<1>:ud r20.0<0;1,0>:ud 2048:uw {A@1}
(W)     add (1|M0) r21.0<1>:ud r21.0<0;1,0>:ud 2048:uw
(W)     add (1|M0) r22.0<1>:ud r22.0<0;1,0>:ud 2048:uw
(W)     add (1|M0) r23.0<1>:ud r23.0<0;1,0>:ud 2048:uw
(W)     add (1|M0) r24.0<1>:ud r24.0<0;1,0>:ud 2048:uw
(W)     add (1|M0) r25.0<1>:ud r25.0<0;1,0>:ud 2048:uw
(W)     add (1|M0) r26.0<1>:ud r26.0<0;1,0>:ud 2048:uw
(W)     add (1|M0) r27.0<1>:ud r27.0<0;1,0>:ud 2048:uw
        sync.nop null {A@1}
(W&f1.1) send.ugm (1|M0) r40 r20 null:0 a0.0 0x2240E500 {ExBSO,A@1,$0}
(W&f1.1) send.ugm (1|M0) r44 r21 null:0 a0.0 0x2240E500 {ExBSO,A@1,$1}
(W&f1.1) send.ugm (1|M0) r48 r22 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
(W&f1.1) send.ugm (1|M0) r52 r23 null:0 a0.0 0x2240E500 {ExBSO,A@1,$3}
(W&f1.1) send.ugm (1|M0) r56 r24 null:0 a0.0 0x2240E500 {ExBSO,A@1,$4}
(W&f1.1) send.ugm (1|M0) r60 r25 null:0 a0.0 0x2240E500 {ExBSO,A@1,$5}
(W&f1.1) send.ugm (1|M0) r64 r26 null:0 a0.0 0x2240E500 {ExBSO,A@1,$6}
(W&f1.1) send.ugm (1|M0) r68 r27 null:0 a0.0 0x2240E500 {ExBSO,A@1,$7}
        sync.allrd ($0,$1)
(W)     add (1|M0) r36.0<1>:ud r36.0<0;1,0>:ud 4096:uw {A@1}
(W)     add (1|M0) r37.0<1>:ud r37.0<0;1,0>:ud 4096:uw
(W)     add (1|M0) r38.0<1>:ud r38.0<0;1,0>:ud 8:uw
        sync.allwr ($8,$9,$10,$11,$12,$13,$14,$15)
(W)     cmp (8|M0) (lt)f1.0 null<1>:ud r38.0<0;1,0>:ud r38.1<0;1,0>:ud {A@1}
(W)     mov (8|M0) r104.0<1>:hf r72.0<1;1,0>:f
(W)     mov (8|M0) r104.8<1>:hf r73.0<1;1,0>:f
(W)     mov (8|M0) r112.0<1>:hf r74.0<1;1,0>:f
(W)     mov (8|M0) r112.8<1>:hf r75.0<1;1,0>:f
(W)     mov (8|M0) r105.0<1>:hf r76.0<1;1,0>:f
(W)     mov (8|M0) r105.8<1>:hf r77.0<1;1,0>:f
(W)     mov (8|M0) r113.0<1>:hf r78.0<1;1,0>:f
(W)     mov (8|M0) r113.8<1>:hf r79.0<1;1,0>:f
(W)     mov (8|M0) r106.0<1>:hf r80.0<1;1,0>:f
(W)     mov (8|M0) r106.8<1>:hf r81.0<1;1,0>:f
(W)     mov (8|M0) r114.0<1>:hf r82.0<1;1,0>:f
(W)     mov (8|M0) r114.8<1>:hf r83.0<1;1,0>:f
(W)     mov (8|M0) r107.0<1>:hf r84.0<1;1,0>:f
(W)     mov (8|M0) r107.8<1>:hf r85.0<1;1,0>:f
(W)     mov (8|M0) r115.0<1>:hf r86.0<1;1,0>:f
(W)     mov (8|M0) r115.8<1>:hf r87.0<1;1,0>:f
(W)     mov (8|M0) r108.0<1>:hf r88.0<1;1,0>:f
(W)     mov (8|M0) r108.8<1>:hf r89.0<1;1,0>:f
(W)     mov (8|M0) r116.0<1>:hf r90.0<1;1,0>:f
(W)     mov (8|M0) r116.8<1>:hf r91.0<1;1,0>:f
(W)     mov (8|M0) r109.0<1>:hf r92.0<1;1,0>:f
(W)     mov (8|M0) r109.8<1>:hf r93.0<1;1,0>:f
(W)     mov (8|M0) r117.0<1>:hf r94.0<1;1,0>:f
(W)     mov (8|M0) r117.8<1>:hf r95.0<1;1,0>:f
(W)     mov (8|M0) r110.0<1>:hf r96.0<1;1,0>:f
(W)     mov (8|M0) r110.8<1>:hf r97.0<1;1,0>:f
(W)     mov (8|M0) r118.0<1>:hf r98.0<1;1,0>:f
(W)     mov (8|M0) r118.8<1>:hf r99.0<1;1,0>:f
(W)     mov (8|M0) r111.0<1>:hf r100.0<1;1,0>:f
(W)     mov (8|M0) r111.8<1>:hf r101.0<1;1,0>:f
(W)     mov (8|M0) r119.0<1>:hf r102.0<1;1,0>:f
(W)     mov (8|M0) r119.8<1>:hf r103.0<1;1,0>:f
(W&f1.0) send.ugm (1|M0) null r36 r104:8 a0.1 0x220CF504 {ExBSO,A@1,$8}
(W&f1.0) send.ugm (1|M0) null r37 r112:8 a0.1 0x220CF504 {ExBSO,A@1,$9}
(W)     add (1|M0) r39.1<1>:ud r38.0<0;1,0>:ud 16:uw {A@1}
(W)     cmp (8|M0) (lt)f1.1 null<1>:ud r39.1<0;1,0>:ud r38.1<0;1,0>:ud {A@1}
(W)     add (1|M0) r28.0<1>:ud r28.0<0;1,0>:ud 2048:uw {A@1}
(W)     add (1|M0) r29.0<1>:ud r29.0<0;1,0>:ud 2048:uw
(W)     add (1|M0) r30.0<1>:ud r30.0<0;1,0>:ud 2048:uw
(W)     add (1|M0) r31.0<1>:ud r31.0<0;1,0>:ud 2048:uw
(W)     add (1|M0) r32.0<1>:ud r32.0<0;1,0>:ud 2048:uw
(W)     add (1|M0) r33.0<1>:ud r33.0<0;1,0>:ud 2048:uw
(W)     add (1|M0) r34.0<1>:ud r34.0<0;1,0>:ud 2048:uw
(W)     add (1|M0) r35.0<1>:ud r35.0<0;1,0>:ud 2048:uw
        sync.nop null {A@1}
(W&f1.1) send.ugm (1|M0) r72 r28 null:0 a0.0 0x2240E500 {ExBSO,A@1,$8}
(W&f1.1) send.ugm (1|M0) r76 r29 null:0 a0.0 0x2240E500 {ExBSO,A@1,$9}
(W&f1.1) send.ugm (1|M0) r80 r30 null:0 a0.0 0x2240E500 {ExBSO,A@1,$10}
(W&f1.1) send.ugm (1|M0) r84 r31 null:0 a0.0 0x2240E500 {ExBSO,A@1,$11}
(W&f1.1) send.ugm (1|M0) r88 r32 null:0 a0.0 0x2240E500 {ExBSO,A@1,$12}
(W&f1.1) send.ugm (1|M0) r92 r33 null:0 a0.0 0x2240E500 {ExBSO,A@1,$13}
(W&f1.1) send.ugm (1|M0) r96 r34 null:0 a0.0 0x2240E500 {ExBSO,A@1,$14}
(W&f1.1) send.ugm (1|M0) r100 r35 null:0 a0.0 0x2240E500 {ExBSO,A@1,$15}
        sync.allrd ($8,$9)
(W)     add (1|M0) r36.0<1>:ud r36.0<0;1,0>:ud 4096:uw {A@1}
(W)     add (1|M0) r37.0<1>:ud r37.0<0;1,0>:ud 4096:uw
(W)     add (1|M0) r38.0<1>:ud r38.0<0;1,0>:ud 8:uw
(W)     add (1|M0) r39.0<1>:d r39.0<0;1,0>:d -1:w
(W)     cmp (8|M0) (gt)f0.1 null<1>:d r39.0<0;1,0>:d 0:w {A@1}
        sync.nop null {A@1}
(W&f0.1) jmpi Lloop
Lhand_done:
        // The loads of a tile past the last one are predicated off; wait for whatever the last rounds still asked for.
        sync.allwr null
(W)     mov (8|M0) r127.0<1>:f r0.0<1;1,0>:f {A@1}
(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1}
Lcompiled:
(W)     mov (1|M0)               r93.0<1>:d    r92.1<0;1,0>:d                   {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r93.2<1>:d    r93.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               r93.1<1>:d    r92.6<0;1,0>:d                  
(W)     mov (1|M0)               r2.0<1>:ud    r93.2<0;1,0>:d                   {I@2}
(W)     shl (1|M0)               r93.4<1>:d    r93.1<0;1,0>:d    3:w               {I@2}
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r93.3<1>:d    r4.0<0;1,0>:d                    {$1.dst}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r93.4<0;1,0>:ud   r93.3<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L10168                  L10168                
L256:
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r9.0<1>:ud    r93.2<0;1,0>:d                  
(W)     mul (1|M0)               acc0.0<1>:ud  r93.0<0;1,0>:ud   r2.10<0;1,0>:uw 
(W)     shr (1|M0)               r12.0<1>:ud   r2.4<0;1,0>:ud    1:w              
(W)     send.ugm (1|M0)          r10      r9      null:0  a0.0        0x22108500           {ExBSO,A@3,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r2.6<0;1,0>:ud    0x1:uw             
(W)     mach (1|M0)              r4.0<1>:ud    r93.0<0;1,0>:ud   r2.5<0;1,0>:ud   {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r93.3<0;1,0>:d    -r93.4<0;1,0>:d 
(W)     shl (1|M0)               r8.0<1>:d     r93.1<0;1,0>:d    5:w               {Compacted}
(W)     shl (1|M0)               r6.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     sel (1|M0)    (lt)f0.0   r93.5<1>:ud   r2.0<0;1,0>:ud    0x8:uw              {I@3}
(W)     add3 (1|M0)              r93.6<1>:d    r3.0<0;0>:d       r6.0<0;0>:d       r8.0<0>:d        {I@2}
(W)     add (1|M0)               r11.0<1>:d    r10.0<0;1,0>:d    r93.4<0;1,0>:d   {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   r12.0<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   r12.0<0;1,0>:ud  {Compacted}
(W)     shl (1|M0)               r93.7<1>:d    r13.0<0;1,0>:d    2:w               {Compacted,I@1}
(f1.1)  goto (8|M0)                          L512                  L512                
L480:
(W)     mov (1|M0)               r94.0<1>:d    0:w                              
        goto (8|M0)                          L512                  L888                
L512:
        join (8|M0)                          L888                                
L528:
(W)     mov (1|M0)               f1.0<1>:uw    0x0:uw                             
(f1.0)  goto (8|M0)                          L888                  L888                
L560:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r2.0<1>:f     r2.6<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r8.0<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r6.0<1>:f     r2.0<0;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r5.0<1>:f     0xFFFFFFFF:ud                             
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r9.0<1>:f     r6.0<0;0>:f       r8.0<0;0>:f       r6.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r3.7<1>:ud    r2.0<0;1,0>:f                   
(W)     mov (1|M0)               r11.0<1>:ud   r5.0<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r10.0<1>:f    r5.0<0;1,0>:f     r9.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r4.0<1>:d     r2.6<0;1,0>:d     -r3.7<0;1,0>:d   {I@2}
(W)     not (1|M0)               r4.1<1>:d     r11.0<0;1,0>:d                   {I@2}
(W)     mov (1|M0)               r12.0<1>:ud   r10.0<0;1,0>:f                   {F@1}
(W)     mov (1|M0)               r13.0<1>:f    r4.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r13.1<1>:f    r4.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r15.0<1>:f    r12.0<0;1,0>:ud                  {Compacted,I@1}
(W)     mad (1|M0)               r16.0<1>:f    r5.0<0;0>:f       r15.0<0;0>:f      -r2.0<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r17.0<1>:f    r13.1<0;0>:f      r15.0<0;0>:f      -r13.0<0>:f      {Compacted}
(W)     add (1|M0)               r18.0<1>:f    r16.0<0;1,0>:f    r17.0<0;1,0>:f   {Compacted,F@1}
(W)     mul (1|M0)               r19.0<1>:f    r9.0<0;1,0>:f     r18.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r20.0<1>:ud   r19.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r21.0<1>:d    r20.0<0;1,0>:d    r12.0<0;1,0>:d   {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r21.0<0;1,0>:d    r2.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r22.0<1>:d    r21.0<0;1,0>:d    r2.6<0;1,0>:d    {Compacted}
(W)     not (1|M0)               r23.0<1>:d    r22.0<0;1,0>:d                   {I@1}
(W)     cmp (1|M0)    (le)f1.0   r25.0<1>:ud   r2.6<0;1,0>:ud    r23.0<0;1,0>:ud  {I@1}
(W)     add3 (1|M0)              r94.0<1>:d    r21.0<0;0>:d      -r25.0<0;0>:d     1:w               {I@1}
L888:
        join (8|M0)                          L10168                                
L904:
(W)     mov (1|M0)               a0.0<1>:ud    r3.4<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    r93.6<0;1,0>:d                  
(W)     add (1|M0)    (eq)f0.1   r3.7<1>:d     r93.5<0;1,0>:d    -1:w              
(W)     mov (1|M0)               r5.0<1>:hf    0.0:hf                             
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.7<0;1,0>:d     0:w              
(W&f0.1) sel (1|M0)              r6.0<2>:b     r5.0<0;1,0>:w     4:w               {F@1}
(W)     sel (1|M0)    (lt)f0.0   r9.0<1>:ud    r3.7<0;1,0>:ud    0x2:uw              {I@3}
(W)     add (1|M0)               r7.0<1>:ud    r6.0<0;1,0>:ub    r93.6<0;1,0>:d   {I@2}
(W)     shl (1|M0)               r10.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          r8       r7      null:0  a0.0        0x22108500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r11.0<1>:ud   r93.6<0;1,0>:d    r10.0<0;1,0>:d   {I@1}
(W)     sel (1|M0)    (lt)f0.0   r13.0<1>:ud   r3.7<0;1,0>:ud    0x3:uw             
(W)     send.ugm (1|M0)          r12      r11     null:0  a0.0        0x22108500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     shl (1|M0)               r14.0<1>:d    r13.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     sel (1|M0)    (lt)f0.0   r17.0<1>:ud   r3.7<0;1,0>:ud    0x4:uw             
(W)     add (1|M0)               r15.0<1>:ud   r93.6<0;1,0>:d    r14.0<0;1,0>:d   {I@2}
(W)     shl (1|M0)               r18.0<1>:d    r17.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          r16      r15     null:0  a0.0        0x22108500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r19.0<1>:ud   r93.6<0;1,0>:d    r18.0<0;1,0>:d   {I@1}
(W)     sel (1|M0)    (lt)f0.0   r21.0<1>:ud   r3.7<0;1,0>:ud    0x5:uw             
(W)     send.ugm (1|M0)          r20      r19     null:0  a0.0        0x22108500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     shl (1|M0)               r22.0<1>:d    r21.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     sel (1|M0)    (lt)f0.0   r25.0<1>:ud   r3.7<0;1,0>:ud    0x6:uw             
(W)     add (1|M0)               r23.0<1>:ud   r93.6<0;1,0>:d    r22.0<0;1,0>:d   {I@2}
(W)     shl (1|M0)               r26.0<1>:d    r25.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          r24      r23     null:0  a0.0        0x22108500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r27.0<1>:ud   r93.6<0;1,0>:d    r26.0<0;1,0>:d   {I@1}
(W)     sel (1|M0)    (lt)f0.0   r29.0<1>:ud   r3.7<0;1,0>:ud    0x7:uw             
(W)     send.ugm (1|M0)          r28      r27     null:0  a0.0        0x22108500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     shl (1|M0)               r30.0<1>:d    r29.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     mov (1|M0)               r94.1<1>:d    r92.8<0;1,0>:ub                 
(W)     add (1|M0)               r31.0<1>:ud   r93.6<0;1,0>:d    r30.0<0;1,0>:d   {I@2}
(W)     send.ugm (1|M0)          r33      r31     null:0  a0.0        0x22108500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r96.4<1>:d    r4.0<0;1,0>:d                    {$4.dst}
(W)     mul (1|M0)               acc0.0<1>:ud  r94.0<0;1,0>:ud   r96.8<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r32.0<1>:d    r94.0<0;1,0>:ud   r96.4<0;1,0>:ud  {AccWrEn}
(W&f1.1) sel (1|M0)              r34.0<1>:d    r32.0<0;1,0>:d    r96.4<0;1,0>:d   {I@1}
(W)     mov (1|M0)               r96.5<1>:d    r8.0<0;1,0>:d                    {$5.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r34.0<0;1,0>:d    r2.8<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r102.0<1>:d   r34.0<0;1,0>:d    r2.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r94.0<0;1,0>:ud   r96.10<0;1,0>:uw {I@3}
(W)     mach (1|M0)              r35.0<1>:d    r94.0<0;1,0>:ud   r96.5<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r96.6<1>:d    r12.0<0;1,0>:d                   {$6.dst}
(W&f1.1) sel (1|M0)              r36.0<1>:d    r35.0<0;1,0>:d    r96.5<0;1,0>:d   {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r36.0<0;1,0>:d    r2.8<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r37.0<1>:d    r36.0<0;1,0>:d    r2.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r94.0<0;1,0>:ud   r96.12<0;1,0>:uw
(W)     mach (1|M0)              r38.0<1>:d    r94.0<0;1,0>:ud   r96.6<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r96.7<1>:d    r16.0<0;1,0>:d                   {$7.dst}
(W&f1.1) sel (1|M0)              r39.0<1>:d    r38.0<0;1,0>:d    r96.6<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r101.0<1>:f   r20.0<0;1,0>:f                   {Compacted,$8.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r39.0<0;1,0>:d    r2.8<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r40.0<1>:d    r39.0<0;1,0>:d    r2.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r94.0<0;1,0>:ud   r96.14<0;1,0>:uw
(W)     mach (1|M0)              r41.0<1>:d    r94.0<0;1,0>:ud   r96.7<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r101.1<1>:d   r24.0<0;1,0>:d                   {$9.dst}
(W&f1.1) sel (1|M0)              r42.0<1>:d    r41.0<0;1,0>:d    r96.7<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r101.2<1>:d   r28.0<0;1,0>:d                   {$10.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r42.0<0;1,0>:d    r2.8<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r43.0<1>:d    r42.0<0;1,0>:d    r2.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r94.0<0;1,0>:ud   r101.0<0;1,0>:uw {F@1}
(W)     mach (1|M0)              r44.0<1>:d    r94.0<0;1,0>:ud   r101.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r101.3<1>:d   r33.0<0;1,0>:d                   {$11.dst}
(W&f1.1) sel (1|M0)              r45.0<1>:d    r44.0<0;1,0>:d    r101.0<0;1,0>:d  {I@2}
(W)     mov (1|M0)               r102.1<1>:d   r37.0<0;1,0>:d                  
(W)     mul (1|M0)               acc0.0<1>:d   r45.0<0;1,0>:d    r2.8<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r103.0<1>:d   r45.0<0;1,0>:d    r2.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r94.0<0;1,0>:ud   r101.2<0;1,0>:uw
(W)     mach (1|M0)              r46.0<1>:d    r94.0<0;1,0>:ud   r101.1<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r102.2<1>:d   r40.0<0;1,0>:d                  
(W&f1.1) sel (1|M0)              r47.0<1>:d    r46.0<0;1,0>:d    r101.1<0;1,0>:d  {I@2}
(W)     mov (1|M0)               r102.3<1>:d   r43.0<0;1,0>:d                  
(W)     mul (1|M0)               acc0.0<1>:d   r47.0<0;1,0>:d    r2.8<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r48.0<1>:d    r47.0<0;1,0>:d    r2.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r94.0<0;1,0>:ud   r101.4<0;1,0>:uw
(W)     mach (1|M0)              r49.0<1>:d    r94.0<0;1,0>:ud   r101.2<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r103.1<1>:d   r48.0<0;1,0>:d                   {I@3}
(W&f1.1) sel (1|M0)              r50.0<1>:d    r49.0<0;1,0>:d    r101.2<0;1,0>:d  {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r50.0<0;1,0>:d    r2.8<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r51.0<1>:d    r50.0<0;1,0>:d    r2.4<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r94.0<0;1,0>:ud   r101.6<0;1,0>:uw
(W)     mach (1|M0)              r52.0<1>:d    r94.0<0;1,0>:ud   r101.3<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r103.2<1>:d   r51.0<0;1,0>:d                   {I@3}
(W&f1.1) sel (1|M0)              r53.0<1>:d    r52.0<0;1,0>:d    r101.3<0;1,0>:d  {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r53.0<0;1,0>:d    r2.8<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r54.0<1>:d    r53.0<0;1,0>:d    r2.4<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r103.3<1>:d   r54.0<0;1,0>:d                   {I@1}
(f0.0)  goto (8|M0)                          L8056                  L8056                
L2144:
(W)     shr (1|M0)               r94.2<1>:ud   r2.4<0;1,0>:ud    5:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r94.2<0;1,0>:ud   r94.1<0;1,0>:ud  {I@1}
(~f0.1) goto (8|M0)                          L8056                  L10168                
L2192:
(W)     mul (4|M0)               acc0.0<1>:d   r96.4<1;1,0>:d    r2.8<0;1,0>:uw  
(W)     mach (4|M0)              r2.0<1>:d     r96.4<1;1,0>:d    r2.4<0;1,0>:d   
(W)     mul (4|M0)               acc0.0<1>:d   r101.0<1;1,0>:d   r2.8<0;1,0>:uw  
(W)     mach (4|M0)              r4.0<1>:d     r101.0<1;1,0>:d   r2.4<0;1,0>:d   
(W)     shl (1|M0)               r94.3<1>:d    r102.0<0;1,0>:d   2:w               {Compacted}
(W)     shl (1|M0)               r94.5<1>:d    r102.1<0;1,0>:d   2:w              
(W)     shl (1|M0)               r94.7<1>:d    r102.2<0;1,0>:d   2:w              
(W)     shl (1|M0)               r95.1<1>:d    r102.3<0;1,0>:d   2:w              
(W)     shl (1|M0)               r95.3<1>:d    r103.0<0;1,0>:d   2:w               {Compacted}
(W)     shl (1|M0)               r95.5<1>:d    r103.1<0;1,0>:d   2:w              
(W)     shl (1|M0)               r95.7<1>:d    r103.2<0;1,0>:d   2:w              
(W)     shl (1|M0)               r96.1<1>:d    r103.3<0;1,0>:d   2:w              
(W)     shl (1|M0)               r94.4<1>:d    r2.0<0;1,0>:d     2:w               {Compacted,I@7}
(W)     shl (1|M0)               r94.6<1>:d    r2.1<0;1,0>:d     2:w              
(W)     shl (1|M0)               r95.0<1>:d    r2.2<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r95.2<1>:d    r2.3<0;1,0>:d     2:w              
(W)     shl (1|M0)               r95.4<1>:d    r4.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r95.6<1>:d    r4.1<0;1,0>:d     2:w              
(W)     shl (1|M0)               r96.0<1>:d    r4.2<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r96.2<1>:d    r4.3<0;1,0>:d     2:w              
L2464:
(W)     shl (1|M0)               r2.0<1>:d     r94.1<0;1,0>:d    7:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     r94.3<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r8.0<1>:d     r2.0<0;1,0>:d     r94.7<0;1,0>:d   {Compacted}
(W)     add3 (1|M0)              r7.0<1>:d     r2.0<0;0>:d       r94.5<0;0>:d      64:w              
(W)     send.ugm (1|M0)          r20      r4      null:0  a0.0        0x2220C700           {ExBSO,A@3,$14} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     add (1|M0)               r10.0<1>:d    r2.0<0;1,0>:d     r95.1<0;1,0>:d   {Compacted}
(W)     send.ugm (1|M0)          r28      r8      null:0  a0.0        0x2220C700           {ExBSO,A@3,$15} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     add (1|M0)               r6.0<1>:d     r2.0<0;1,0>:d     r94.5<0;1,0>:d   {Compacted}
(W)     send.ugm (1|M0)          r26      r7      null:0  a0.0        0x2220C700           {ExBSO,A@3,$0} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r32      r10     null:0  a0.0        0x2220C700           {ExBSO,A@2,$1} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     add3 (1|M0)              r9.0<1>:d     r2.0<0;0>:d       r94.7<0;0>:d      64:w              
(W)     add3 (1|M0)              r11.0<1>:d    r2.0<0;0>:d       r95.1<0;0>:d      64:w              
(W)     add (1|M0)               r14.0<1>:d    r2.0<0;1,0>:d     r95.5<0;1,0>:d   {Compacted,$13.src}
(W)     add3 (1|M0)              r15.0<1>:d    r2.0<0;0>:d       r95.5<0;0>:d      64:w              
(W)     add (1|M0)               r16.0<1>:d    r2.0<0;1,0>:d     r95.7<0;1,0>:d   {Compacted}
(W)     add3 (1|M0)              r19.0<1>:d    r2.0<0;0>:d       r96.1<0;0>:d      64:w              
(W)     send.ugm (1|M0)          r24      r6      null:0  a0.0        0x2220C700           {ExBSO,A@7,$2} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r30      r9      null:0  a0.0        0x2220C700           {ExBSO,A@6,$3} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r11     null:0  a0.0        0x2220C700           {ExBSO,A@5,$4} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r40      r14     null:0  a0.0        0x2220C700           {ExBSO,A@4,$5} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r42      r15     null:0  a0.0        0x2220C700           {ExBSO,A@3,$6} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r44      r16     null:0  a0.0        0x2220C700           {ExBSO,A@2,$7} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r50      r19     null:0  a0.0        0x2220C700           {ExBSO,A@1,$8} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     add3 (1|M0)              r5.0<1>:d     r2.0<0;0>:d       r94.3<0;0>:d      64:w              
(W)     add (1|M0)               r18.0<1>:d    r2.0<0;1,0>:d     r96.1<0;1,0>:d   {Compacted}
(W)     send.ugm (1|M0)          r22      r5      null:0  a0.0        0x2220C700           {ExBSO,A@2,$9} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r48      r18     null:0  a0.0        0x2220C700           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     add (1|M0)               r12.0<1>:d    r2.0<0;1,0>:d     r95.3<0;1,0>:d   {Compacted}
(W)     add3 (1|M0)              r13.0<1>:d    r2.0<0;0>:d       r95.3<0;0>:d      64:w               {$12.src}
(W)     add3 (1|M0)              r17.0<1>:d    r2.0<0;0>:d       r95.7<0;0>:d      64:w              
(W)     send.ugm (1|M0)          r36      r12     null:0  a0.0        0x2220C700           {ExBSO,A@3,$11} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r38      r13     null:0  a0.0        0x2220C700           {ExBSO,A@2,$12} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r46      r17     null:0  a0.0        0x2220C700           {ExBSO,A@1,$13} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r55.0<1>:d    r2.0<0;0>:d       r94.6<0;0>:d      64:w              
(W)     add (1|M0)               r58.0<1>:d    r2.0<0;1,0>:d     r95.2<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r52.0<1>:d    r2.0<0;1,0>:d     r94.4<0;1,0>:d   {Compacted}
(W)     send.ugm (1|M0)          r74      r55     null:0  a0.0        0x2220C700           {ExBSO,A@3,$14} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r80      r58     null:0  a0.0        0x2220C700           {ExBSO,A@2,$15} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     add3 (1|M0)              r57.0<1>:d    r2.0<0;0>:d       r95.0<0;0>:d      64:w              
(W)     add (1|M0)               r62.0<1>:d    r2.0<0;1,0>:d     r95.6<0;1,0>:d   {Compacted}
(W)     add3 (1|M0)              r63.0<1>:d    r2.0<0;0>:d       r95.6<0;0>:d      64:w              
(W)     send.ugm (1|M0)          r68      r52     null:0  a0.0        0x2220C700           {ExBSO,A@4,$0} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r78      r57     null:0  a0.0        0x2220C700           {ExBSO,A@3,$1} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r88      r62     null:0  a0.0        0x2220C700           {ExBSO,A@2,$2} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r90      r63     null:0  a0.0        0x2220C700           {ExBSO,A@1,$3} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     add3 (1|M0)              r59.0<1>:d    r2.0<0;0>:d       r95.2<0;0>:d      64:w              
(W)     add3 (1|M0)              r53.0<1>:d    r2.0<0;0>:d       r94.4<0;0>:d      64:w              
(W)     send.ugm (1|M0)          r82      r59     null:0  a0.0        0x2220C700           {ExBSO,A@2,$4} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     add (1|M0)               r54.0<1>:d    r2.0<0;1,0>:d     r94.6<0;1,0>:d   {Compacted}
(W)     add3 (1|M0)              r65.0<1>:d    r2.0<0;0>:d       r96.0<0;0>:d      64:w              
(W)     send.ugm (1|M0)          r70      r53     null:0  a0.0        0x2220C700           {ExBSO,A@3,$5} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r72      r54     null:0  a0.0        0x2220C700           {ExBSO,A@2,$6} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r97      r65     null:0  a0.0        0x2220C700           {ExBSO,A@1,$7} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r10.0<1>:ud   r20.1<2;1,0>:ud                  {$14.dst}
        mov (8|M0)               r58.0<1>:ud   r20.0<2;1,0>:ud                  {$15.src}
        sync.nop                             null                             {Compacted,$5.src}
        mov (8|M0)               r14.0<1>:ud   r28.1<2;1,0>:ud                  {$15.dst}
        sync.nop                             null                             {Compacted,$4.src}
        mul (8|M0)               r59.0<1>:f    r10.0<1;1,0>:f    -1.442695e+00:f               {I@3}
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r13.0<1>:ud   r26.1<2;1,0>:ud                  {$0.dst}
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r16.0<1>:ud   r32.1<2;1,0>:ud                  {$1.dst}
        mul (8|M0)               r20.0<1>:f    r14.0<1;1,0>:f    -1.442695e+00:f               {I@3}
(W)     add (1|M0)               r60.0<1>:d    r2.0<0;1,0>:d     r95.4<0;1,0>:d   {Compacted}
        mul (8|M0)               r65.0<1>:f    r13.0<1;1,0>:f    -1.442695e+00:f               {I@3}
(W)     add (1|M0)               r56.0<1>:d    r2.0<0;1,0>:d     r95.0<0;1,0>:d   {Compacted}
(W)     send.ugm (1|M0)          r84      r60     null:0  a0.0        0x2220C700           {ExBSO,A@2,$8} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r76      r56     null:0  a0.0        0x2220C700           {ExBSO,A@1,$9} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r12.0<1>:ud   r24.1<2;1,0>:ud                  {$2.dst}
        mov (8|M0)               r62.0<1>:ud   r24.0<2;1,0>:ud                  {$2.src}
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r15.0<1>:ud   r30.1<2;1,0>:ud                  {$3.dst}
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r17.0<1>:ud   r34.1<2;1,0>:ud                  {$4.dst}
        mul (8|M0)               r24.0<1>:f    r16.0<1;1,0>:f    -1.442695e+00:f               {A@3}
        mov (8|M0)               r25.0<1>:ud   r34.0<2;1,0>:ud                 
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M0)               r52.0<1>:ud   r40.1<2;1,0>:ud                  {$5.dst}
        mov (8|M0)               r53.0<1>:ud   r42.1<2;1,0>:ud                  {$6.dst}
        mov (8|M0)               r54.0<1>:ud   r44.1<2;1,0>:ud                  {$7.dst}
        mov (8|M0)               r57.0<1>:ud   r50.1<2;1,0>:ud                  {$8.dst}
        mov (8|M0)               r35.0<1>:ud   r44.0<2;1,0>:ud                 
        sync.nop                             null                             {Compacted,A@1}
        math.exp (8|M0)          r44.0<1>:f    r59.0<1;1,0>:f                   {$10}
        mul (8|M0)               r63.0<1>:f    r12.0<1;1,0>:f    -1.442695e+00:f               {$3.src}
        sync.nop                             null                             {Compacted,F@4}
        math.exp (8|M0)          r59.0<1>:f    r20.0<1;1,0>:f                   {$11}
        mov (8|M0)               r106.0<1>:ud  r50.0<2;1,0>:ud                 
        mov (8|M0)               r11.0<1>:ud   r22.1<2;1,0>:ud                  {$9.dst}
        mov (8|M0)               r60.0<1>:ud   r22.0<2;1,0>:ud                  {$8.src}
        mul (8|M0)               r34.0<1>:f    r53.0<1;1,0>:f    -1.442695e+00:f              
        sync.nop                             null                             {Compacted,F@3}
        math.exp (8|M0)          r20.0<1>:f    r24.0<1;1,0>:f                   {$12}
        mul (8|M0)               r22.0<1>:f    r15.0<1;1,0>:f    -1.442695e+00:f               {A@1}
        math.exp (8|M0)          r50.0<1>:f    r65.0<1;1,0>:f                   {$13}
        mov (8|M0)               r23.0<1>:ud   r32.0<2;1,0>:ud                 
        mul (8|M0)               r32.0<1>:f    r52.0<1;1,0>:f    -1.442695e+00:f               {I@1}
        mov (8|M0)               r33.0<1>:ud   r42.0<2;1,0>:ud                 
        mul (8|M0)               r42.0<1>:f    r57.0<1;1,0>:f    -1.442695e+00:f               {I@1}
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r56.0<1>:ud   r48.1<2;1,0>:ud                  {$10.dst}
        mov (8|M0)               r105.0<1>:ud  r48.0<2;1,0>:ud                 
        sync.nop                             null                             {Compacted,A@1}
        math.exp (8|M0)          r48.0<1>:f    r63.0<1;1,0>:f                   {$14}
        sync.nop                             null                             {Compacted,F@4}
        math.exp (8|M0)          r34.0<1>:f    r34.0<1;1,0>:f                   {$15}
        sync.nop                             null                             {Compacted,F@2}
        math.exp (8|M0)          r9.0<1>:f     r32.0<1;1,0>:f                   {$0}
        add (8|M0)               r20.0<1>:f    r20.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,F@2}
        math.exp (8|M0)          r42.0<1>:f    r42.0<1;1,0>:f                   {$1}
        add (8|M0)               r50.0<1>:f    r50.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        math.exp (8|M0)          r63.0<1>:f    r22.0<1;1,0>:f                   {$2}
        add (8|M0)               r44.0<1>:f    r44.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        add (8|M0)               r34.0<1>:f    r34.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     1.0:f               {Compacted,$0.dst}
        math.inv (8|M0)          r20.0<1>:f    r20.0<1;1,0>:f                   {@5,$10}
        add (8|M0)               r42.0<1>:f    r42.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        math.inv (8|M0)          r50.0<1>:f    r50.0<1;1,0>:f                   {@5,$3}
        add (8|M0)               r63.0<1>:f    r63.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
(W)     add3 (1|M0)              r61.0<1>:d    r2.0<0;0>:d       r95.4<0;0>:d      64:w              
        math.inv (8|M0)          r44.0<1>:f    r44.0<1;1,0>:f                   {@5,$4}
        math.inv (8|M0)          r34.0<1>:f    r34.0<1;1,0>:f                   {@4,$5}
        math.inv (8|M0)          r9.0<1>:f     r9.0<1;1,0>:f                    {@3,$6}
(W)     send.ugm (1|M0)          r86      r61     null:0  a0.0        0x2220C700           {ExBSO,A@1,$7} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
        math.inv (8|M0)          r42.0<1>:f    r42.0<1;1,0>:f                   {@2,$11}
(W)     add (1|M0)               r64.0<1>:d    r2.0<0;1,0>:d     r96.0<0;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r63.0<1>:f    r63.0<1;1,0>:f                   {$12}
(W)     add (1|M0)               r66.0<1>:d    r2.0<0;1,0>:d     r96.2<0;1,0>:d   {Compacted}
(W)     add3 (1|M0)              r67.0<1>:d    r2.0<0;0>:d       r96.2<0;0>:d      64:w              
        mul (8|M0)               acc0.0<1>:f   r20.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc1.0<1>:f   r50.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$15.dst}
        mov (8|M0)               r20.0<1>:ud   r80.1<2;1,0>:ud                  {F@2}
        sync.nop                             null                             {Compacted,$14.dst}
        mov (8|M0)               r50.0<1>:ud   r74.1<2;1,0>:ud                  {F@1}
(W)     send.ugm (1|M0)          r4       r64     null:0  a0.0        0x2220C700           {ExBSO,A@5,$10} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r99      r66     null:0  a0.0        0x2220C700           {ExBSO,A@4,$15} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
        mul (8|M0)               r44.0<1>:f    r44.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r34.0<1>:f    r34.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r52.0<1>:f    r9.0<1;1,0>:f     r52.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r57.0<1>:f    r42.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r15.0<1>:f    r63.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$0.dst}
        mov (8|M0)               r10.0<1>:ud   r68.1<2;1,0>:ud                  {F@5}
        sync.nop                             null                             {Compacted,$3.dst}
        mov (8|M0)               r53.0<1>:ud   r90.1<2;1,0>:ud                  {F@4}
        sync.nop                             null                             {Compacted,$2.dst}
        mov (8|M0)               r9.0<1>:ud    r88.1<2;1,0>:ud                  {F@3}
        mov (8|M0)               r42.0<1>:ud   r68.0<2;1,0>:ud                  {F@2}
        sync.nop                             null                             {Compacted,$1.dst}
        mov (8|M0)               r63.0<1>:ud   r78.1<2;1,0>:ud                  {F@1}
        mov (8|M0)               r68.0<1>:ud   r74.0<2;1,0>:ud                 
        mul (8|M0)               r69.0<1>:f    acc1.0<1;1,0>:f   r50.0<1;1,0>:f   {Compacted,A@3}
        mov (8|M0)               r74.0<1>:ud   r78.0<2;1,0>:ud                 
        mov (8|M0)               r13.0<1>:ud   r88.0<2;1,0>:ud                 
        mul (8|M0)               r78.0<1>:f    acc0.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,A@2}
        mov (8|M0)               r16.0<1>:ud   r90.0<2;1,0>:ud                 
(W)     send.ugm (1|M0)          r89      r67     null:0  a0.0        0x2220C700           {ExBSO,A@1,$0} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
        mov (8|M0)               r19.0<1>:ud   r38.1<2;1,0>:ud                  {$12.dst}
        mov (8|M0)               r55.0<1>:ud   r46.1<2;1,0>:ud                  {$13.dst}
        mov (8|M0)               r21.0<1>:ud   r30.0<2;1,0>:ud                 
        mov (8|M0)               r18.0<1>:ud   r36.1<2;1,0>:ud                  {$11.dst}
        mul (8|M0)               r61.0<1>:f    r11.0<1;1,0>:f    -1.442695e+00:f               {$7.src}
        mul (8|M0)               r30.0<1>:f    r19.0<1;1,0>:f    -1.442695e+00:f               {A@2}
        mov (8|M0)               r64.0<1>:ud   r26.0<2;1,0>:ud                  {$10.src}
        mov (8|M0)               r66.0<1>:ud   r28.0<2;1,0>:ud                  {$15.src}
        mul (8|M0)               r26.0<1>:f    r17.0<1;1,0>:f    -1.442695e+00:f               {I@2}
        mov (8|M0)               r29.0<1>:ud   r38.0<2;1,0>:ud                 
        mul (8|M0)               r38.0<1>:f    r55.0<1;1,0>:f    -1.442695e+00:f               {I@1}
        mov (8|M0)               r104.0<1>:ud  r46.0<2;1,0>:ud                 
        mov (8|M0)               r31.0<1>:ud   r40.0<2;1,0>:ud                 
        mov (8|M0)               r27.0<1>:ud   r36.0<2;1,0>:ud                 
        sync.nop                             null                             {Compacted,F@3}
        math.exp (8|M0)          r30.0<1>:f    r30.0<1;1,0>:f                   {$1}
        mul (8|M0)               r28.0<1>:f    r18.0<1;1,0>:f    -1.442695e+00:f              
        sync.nop                             null                             {Compacted,I@3}
        math.exp (8|M0)          r46.0<1>:f    r61.0<1;1,0>:f                   {$2}
        mul (8|M0)               r40.0<1>:f    r56.0<1;1,0>:f    -1.442695e+00:f               {I@2}
        mul (8|M0)               r36.0<1>:f    r54.0<1;1,0>:f    -1.442695e+00:f               {I@1}
        math.exp (8|M0)          r24.0<1>:f    r26.0<1;1,0>:f                   {@5,$3}
        mul (8|M0)               r45.0<1>:f    r60.0<1;1,0>:f    -1.442695e+00:f              
        math.exp (8|M0)          r7.0<1>:f     r38.0<1;1,0>:f                   {@5,$8}
        mul (8|M0)               r65.0<1>:f    r23.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r43.0<1>:f    r58.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r32.0<1>:f    r33.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r22.0<1>:f    r25.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r49.0<1>:f    r64.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r51.0<1>:f    r66.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r39.0<1>:f    r35.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r47.0<1>:f    r62.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r41.0<1>:f    r29.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r6.0<1>:f     r104.0<1;1,0>:f   -1.442695e+00:f              
        mul (8|M0)               r8.0<1>:f     r31.0<1;1,0>:f    -1.442695e+00:f              
        mul (8|M0)               r37.0<1>:f    r106.0<1;1,0>:f   -1.442695e+00:f              
        math.exp (8|M0)          r28.0<1>:f    r28.0<1;1,0>:f                   {$9}
        mul (8|M0)               r61.0<1>:f    r21.0<1;1,0>:f    -1.442695e+00:f               {$2.src}
        math.exp (8|M0)          r40.0<1>:f    r40.0<1;1,0>:f                   {$13}
        mul (8|M0)               r26.0<1>:f    r27.0<1;1,0>:f    -1.442695e+00:f               {$3.src}
        math.exp (8|M0)          r36.0<1>:f    r36.0<1;1,0>:f                   {$14}
        mul (8|M0)               r38.0<1>:f    r105.0<1;1,0>:f   -1.442695e+00:f               {$8.src}
        add (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        add (8|M0)               r46.0<1>:f    r46.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        math.exp (8|M0)          r45.0<1>:f    r45.0<1;1,0>:f                   {$1}
        math.exp (8|M0)          r65.0<1>:f    r65.0<1;1,0>:f                   {$2}
        math.exp (8|M0)          r43.0<1>:f    r43.0<1;1,0>:f                   {$4}
        math.exp (8|M0)          r32.0<1>:f    r32.0<1;1,0>:f                   {$5}
        math.exp (8|M0)          r22.0<1>:f    r22.0<1;1,0>:f                   {$6}
        math.exp (8|M0)          r49.0<1>:f    r49.0<1;1,0>:f                   {$7}
        math.exp (8|M0)          r51.0<1>:f    r51.0<1;1,0>:f                   {$11}
        math.exp (8|M0)          r39.0<1>:f    r39.0<1;1,0>:f                   {@7,$12}
        math.exp (8|M0)          r47.0<1>:f    r47.0<1;1,0>:f                   {@7,$10}
        math.exp (8|M0)          r41.0<1>:f    r41.0<1;1,0>:f                   {@7,$15}
        math.exp (8|M0)          r6.0<1>:f     r6.0<1;1,0>:f                    {@7,$0}
        math.exp (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@7,$3}
        math.exp (8|M0)          r37.0<1>:f    r37.0<1;1,0>:f                   {@6,$8}
        math.exp (8|M0)          r61.0<1>:f    r61.0<1;1,0>:f                   {@5,$9}
        add (8|M0)               r59.0<1>:f    r59.0<1;1,0>:f    1.0:f               {Compacted,$11.dst}
        math.exp (8|M0)          r26.0<1>:f    r26.0<1;1,0>:f                   {@5,$13}
        add (8|M0)               r48.0<1>:f    r48.0<1;1,0>:f    1.0:f               {Compacted,$14.dst}
        math.exp (8|M0)          r38.0<1>:f    r38.0<1;1,0>:f                   {@5,$14}
        add (8|M0)               r24.0<1>:f    r24.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        add (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.0:f               {Compacted,$8.dst}
        add (8|M0)               r28.0<1>:f    r28.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        add (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        add (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    1.0:f               {Compacted,$14.dst}
        math.inv (8|M0)          r30.0<1>:f    r30.0<1;1,0>:f                   {@7,$1}
        add (8|M0)               r45.0<1>:f    r45.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        math.inv (8|M0)          r46.0<1>:f    r46.0<1;1,0>:f                   {@7,$2}
        add (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    1.0:f               {Compacted,$2.dst}
        add (8|M0)               r43.0<1>:f    r43.0<1;1,0>:f    1.0:f               {Compacted,$4.dst}
        add (8|M0)               r32.0<1>:f    r32.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        add (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        add (8|M0)               r49.0<1>:f    r49.0<1;1,0>:f    1.0:f               {Compacted,$7.dst}
        add (8|M0)               r51.0<1>:f    r51.0<1;1,0>:f    1.0:f               {Compacted,$11.dst}
        add (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    1.0:f               {Compacted,$12.dst}
        add (8|M0)               r47.0<1>:f    r47.0<1;1,0>:f    1.0:f               {Compacted,$10.dst}
        add (8|M0)               r41.0<1>:f    r41.0<1;1,0>:f    1.0:f               {Compacted,$15.dst}
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     1.0:f               {Compacted,$0.dst}
        add (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     1.0:f               {Compacted,$3.dst}
        add (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    1.0:f               {Compacted,$8.dst}
        add (8|M0)               r61.0<1>:f    r61.0<1;1,0>:f    1.0:f               {Compacted,$9.dst}
        math.inv (8|M0)          r59.0<1>:f    r59.0<1;1,0>:f                   {$11}
        add (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        math.inv (8|M0)          r48.0<1>:f    r48.0<1;1,0>:f                   {$3}
        add (8|M0)               r38.0<1>:f    r38.0<1;1,0>:f    1.0:f               {Compacted,$14.dst}
        math.inv (8|M0)          r24.0<1>:f    r24.0<1;1,0>:f                   {$14}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$4}
        math.inv (8|M0)          r28.0<1>:f    r28.0<1;1,0>:f                   {$5}
        mul (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$1.dst}
        math.inv (8|M0)          r40.0<1>:f    r40.0<1;1,0>:f                   {$1}
        mul (8|M0)               acc1.0<1>:f   r46.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,$2.dst}
        math.inv (8|M0)          r36.0<1>:f    r36.0<1;1,0>:f                   {$2}
        math.inv (8|M0)          r45.0<1>:f    r45.0<1;1,0>:f                   {$6}
        math.inv (8|M0)          r65.0<1>:f    r65.0<1;1,0>:f                   {$7}
        math.inv (8|M0)          r43.0<1>:f    r43.0<1;1,0>:f                   {$12}
        math.inv (8|M0)          r32.0<1>:f    r32.0<1;1,0>:f                   {$10}
        math.inv (8|M0)          r22.0<1>:f    r22.0<1;1,0>:f                   {$15}
        math.inv (8|M0)          r49.0<1>:f    r49.0<1;1,0>:f                   {$0}
        math.inv (8|M0)          r51.0<1>:f    r51.0<1;1,0>:f                   {$8}
        math.inv (8|M0)          r39.0<1>:f    r39.0<1;1,0>:f                   {@7,$9}
        math.inv (8|M0)          r47.0<1>:f    r47.0<1;1,0>:f                   {@7,$13}
        math.inv (8|M0)          r41.0<1>:f    r41.0<1;1,0>:f                   {@7,$11}
        math.inv (8|M0)          r6.0<1>:f     r6.0<1;1,0>:f                    {@7,$3}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@7,$14}
        math.inv (8|M0)          r37.0<1>:f    r37.0<1;1,0>:f                   {@6,$4}
        math.inv (8|M0)          r61.0<1>:f    r61.0<1;1,0>:f                   {@5,$5}
        sync.nop                             null                             {Compacted,$7.dst}
        mov (8|M0)               r19.0<1>:ud   r86.1<2;1,0>:ud                  {F@2}
        math.inv (8|M0)          r26.0<1>:f    r26.0<1;1,0>:f                   {$1}
        sync.nop                             null                             {Compacted,$5.dst}
        mov (8|M0)               r46.0<1>:ud   r70.1<2;1,0>:ud                  {F@1}
        math.inv (8|M0)          r38.0<1>:f    r38.0<1;1,0>:f                   {$2}
        mul (8|M0)               r59.0<1>:f    r59.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               acc3.0<1>:f   r48.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r24.0<1>:f    r24.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r55.0<1>:f    r7.0<1;1,0>:f     r55.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r18.0<1>:f    r28.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               acc0.0<1>:f   r36.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r46.0<1>:f    acc1.0<1;1,0>:f   r46.0<1;1,0>:f   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$9.dst}
        mov (8|M0)               r14.0<1>:ud   r76.1<2;1,0>:ud                  {F@7}
        sync.nop                             null                             {Compacted,$6.dst}
        mov (8|M0)               r12.0<1>:ud   r72.1<2;1,0>:ud                  {F@7}
        sync.nop                             null                             {Compacted,$4.dst}
        mov (8|M0)               r17.0<1>:ud   r82.1<2;1,0>:ud                  {F@6}
        mov (8|M0)               r7.0<1>:ud    r97.1<2;1,0>:ud                  {F@5}
        sync.nop                             null                             {Compacted,$8.dst}
        mov (8|M0)               r28.0<1>:ud   r84.1<2;1,0>:ud                  {F@4}
        sync.nop                             null                             {Compacted,$15.dst}
        mov (8|M0)               r56.0<1>:ud   r99.1<2;1,0>:ud                  {F@3}
        sync.nop                             null                             {Compacted,$10.dst}
        mov (8|M0)               r36.0<1>:ud   r4.1<2;1,0>:ud                   {F@2}
        mul (8|M0)               r11.0<1>:f    r30.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r19.0<1>:ud   r4.0<2;1,0>:ud                   {F@1}
        mov (8|M0)               r4.0<1>:ud    r89.1<2;1,0>:ud                  {$0.dst}
        mul (8|M0)               r75.0<1>:f    r15.0<1;1,0>:f    r63.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r58.0<1>:f    r43.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r79.0<1>:f    r22.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r64.0<1>:f    r49.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r47.0<1>:f    r47.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r20.0<1>:f    acc0.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted,I@3}
        mov (8|M0)               r5.0<1>:ud    r89.0<2;1,0>:ud                 
        mul (8|M0)               r15.0<1>:f    r32.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r43.0<1>:f    r44.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r22.0<1>:ud   r97.0<2;1,0>:ud                  {F@6}
        mov (8|M0)               r25.0<1>:ud   r99.0<2;1,0>:ud                 
        mul (8|M0)               r62.0<1>:f    acc3.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r44.0<1>:f    r45.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r10.0<1>:ud   r86.0<2;1,0>:ud                  {F@3}
        mul (8|M0)               r12.0<1>:f    r8.0<1;1,0>:f     r31.0<1;1,0>:f   {Compacted,$14.dst}
        mov (8|M0)               r45.0<1>:ud   r70.0<2;1,0>:ud                  {F@2}
        mov (8|M0)               r60.0<1>:ud   r72.0<2;1,0>:ud                 
        mul (8|M0)               r70.0<1>:f    r51.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted,I@2}
        mov (8|M0)               r71.0<1>:ud   r76.0<2;1,0>:ud                 
        mul (8|M0)               r72.0<1>:f    r59.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,I@2}
        mul (8|M0)               r73.0<1>:f    r61.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r76.0<1>:f    r65.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,I@1}
        mov (8|M0)               r77.0<1>:ud   r80.0<2;1,0>:ud                 
        mul (8|M0)               r14.0<1>:f    r52.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     r104.0<1;1,0>:f  {Compacted,$3.dst}
        mul (8|M0)               r23.0<1>:f    r55.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r80.0<1>:ud   r82.0<2;1,0>:ud                 
        mul (8|M0)               r81.0<1>:f    r24.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,I@2}
        mul (8|M0)               r6.0<1>:f     r57.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               r82.0<1>:f    r26.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,I@1}
        mov (8|M0)               r83.0<1>:ud   r84.0<2;1,0>:ud                 
        mul (8|M0)               r17.0<1>:f    r34.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r38.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$2.dst}
        mul (8|M0)               r26.0<1>:f    r40.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r37.0<1;1,0>:f    r106.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r84.0<1>:f    r18.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted,I@1}
        mul (8|M0)               r85.0<1>:f    r41.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               acc2.0<1>:f   r39.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r54.0<2>:hf   r20.0<1;1,0>:f                  
        mul (8|M0)               r33.0<1>:f    r64.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r49.0<1>:f    r15.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r30.0<2>:hf   r43.0<1;1,0>:f                  
        mov (8|M0)               r31.0<2>:hf   r46.0<1;1,0>:f                  
        mul (8|M0)               r48.0<1>:f    r12.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r32.0<1>:f    r47.0<1;1,0>:f    r60.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r36.0<1>:f    r70.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r50.0<2>:hf   r14.0<1;1,0>:f                  
        mov (8|M0)               r55.0<2>:hf   r23.0<1;1,0>:f                  
        mov (8|M0)               r9.0<2>:hf    r6.0<1;1,0>:f                   
        mov (8|M0)               r34.0<2>:hf   r62.0<1;1,0>:f                  
        mul (8|M0)               r53.0<1>:f    acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r38.0<2>:hf   r72.0<1;1,0>:f                  
        mov (8|M0)               r51.0<2>:hf   r17.0<1;1,0>:f                  
        mul (8|M0)               r40.0<1>:f    r76.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r56.0<1>:f    acc1.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r37.0<1>:f    r73.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r8.0<2>:hf    r26.0<1;1,0>:f                  
        mul (8|M0)               r28.0<1>:f    r58.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r7.0<1>:f     acc3.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted}
        mul (8|M0)               r29.0<1>:f    r44.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r41.0<1>:f    r79.0<1;1,0>:f    r80.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r35.0<2>:hf   r69.0<1;1,0>:f                  
        mov (8|M0)               r39.0<2>:hf   r75.0<1;1,0>:f                  
        mul (8|M0)               r52.0<1>:f    acc2.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r43.0<2>:hf   r81.0<1;1,0>:f                  
        mov (8|M0)               r46.0<2>:hf   r84.0<1;1,0>:f                  
        mov (8|M0)               r47.0<2>:hf   r11.0<1;1,0>:f                  
        mov (8|M0)               r42.0<2>:hf   r78.0<1;1,0>:f                  
        mul (8|M0)               r44.0<1>:f    r82.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r45.0<1>:f    r85.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
(W)     shl (1|M0)               r10.0<1>:d    r94.1<0;1,0>:d    9:w               {Compacted,F@1}
(W)     add (1|M0)               r94.1<1>:d    r94.1<0;1,0>:d    8:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.6<0;1,0>:d                    {A@1}
        mov (8|M0)               r61.0<2>:hf   r33.0<1;1,0>:f                  
        mov (8|M0)               r60.0<2>:hf   r32.0<1;1,0>:f                  
        mov (8|M0)               r70.0<2>:hf   r49.0<1;1,0>:f                  
        mov (8|M0)               r62.0<2>:hf   r36.0<1;1,0>:f                  
        mov (8|M0)               r72.0<2>:hf   r53.0<1;1,0>:f                  
        mov (8|M0)               r64.0<2>:hf   r40.0<1;1,0>:f                  
        mov (8|M0)               r63.0<2>:hf   r37.0<1;1,0>:f                  
        mov (8|M0)               r58.0<2>:hf   r28.0<1;1,0>:f                  
        mov (8|M0)               r12.0<2>:hf   r7.0<1;1,0>:f                   
        mov (8|M0)               r59.0<2>:hf   r29.0<1;1,0>:f                  
        mov (8|M0)               r65.0<2>:hf   r41.0<1;1,0>:f                  
        mov (8|M0)               r69.0<2>:hf   r48.0<1;1,0>:f                  
        mov (8|M0)               r71.0<2>:hf   r52.0<1;1,0>:f                  
        mov (8|M0)               r11.0<2>:hf   r56.0<1;1,0>:f                  
        mov (8|M0)               r66.0<2>:hf   r44.0<1;1,0>:f                  
        mov (8|M0)               r68.0<2>:hf   r45.0<1;1,0>:f                  
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r94.1<0;1,0>:ud   r94.2<0;1,0>:ud  {I@2}
        mov (8|M0)               r61.1<2>:uw   r35.0<2;1,0>:uw                 
        mov (8|M0)               r60.1<2>:uw   r34.0<2;1,0>:uw                 
        mov (8|M0)               r70.1<2>:uw   r51.0<2;1,0>:uw                 
        mov (8|M0)               r62.1<2>:uw   r38.0<2;1,0>:uw                 
        mov (8|M0)               r72.1<2>:uw   r55.0<2;1,0>:uw                 
        mov (8|M0)               r64.1<2>:uw   r42.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r63.1<2>:uw   r39.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r58.1<2>:uw   r30.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r12.1<2>:uw   r9.0<2;1,0>:uw                   {F@7}
        mov (8|M0)               r59.1<2>:uw   r31.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r65.1<2>:uw   r43.0<2;1,0>:uw                  {F@6}
        mov (8|M0)               r69.1<2>:uw   r50.0<2;1,0>:uw                  {F@5}
        mov (8|M0)               r71.1<2>:uw   r54.0<2;1,0>:uw                  {F@4}
        mov (8|M0)               r11.1<2>:uw   r8.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r66.1<2>:uw   r46.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r68.1<2>:uw   r47.0<2;1,0>:uw                  {F@1}
(W)     add (1|M0)               r13.0<1>:d    r93.7<0;1,0>:d    r10.0<0;1,0>:d   {Compacted}
(W)     add3 (1|M0)              r14.0<1>:d    r93.7<0;0>:d      r10.0<0;0>:d      256:w              
        mov (8|M0)               r82.0<1>:f    r61.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r74.0<1>:f    r60.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r86.0<1>:f    r70.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r75.0<1>:f    r62.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r87.0<1>:f    r72.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r76.0<1>:f    r64.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r83.0<1>:f    r63.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r73.0<1>:f    r58.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r88.0<1>:f    r12.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r81.0<1>:f    r59.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r84.0<1>:f    r65.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r78.0<1>:f    r69.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r79.0<1>:f    r71.0<1;1,0>:f                   {Compacted,I@6}
        mov (8|M0)               r80.0<1>:f    r11.0<1;1,0>:f                   {Compacted,I@5}
        mov (8|M0)               r77.0<1>:f    r66.0<1;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r85.0<1>:f    r68.0<1;1,0>:f                   {Compacted,I@3}
(W)     send.ugm (1|M0)          null     r13     r73:8   a0.0        0x2200E704           {ExBSO,A@2,$12} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r14     r81:8   a0.0        0x2200E704           {ExBSO,A@1,$13} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
(f0.1)  goto.b (8|M0)                        L8024                  L2464                
L8024:
        join (8|M0)                          L8056                                
L8040:
        goto (8|M0)                          L8056                  L10168                
L8056:
        join (8|M0)                          L10168                                
L8072:
(W)     shr (1|M0)               r96.3<1>:ud   r2.4<0;1,0>:ud    5:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r96.3<0;1,0>:ud   r94.1<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L10168                  L10168                
L8120:
(W)     shl (4|M0)               r101.4<1>:d   r102.0<1;1,0>:d   2:w              
(W)     shl (4|M0)               r102.4<1>:d   r103.0<1;1,0>:d   2:w              
L8152:
(W)     shl (1|M0)               r2.0<1>:d     r94.1<0;1,0>:d    7:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     r101.4<0;1,0>:d  {Compacted,I@2}
(W)     add3 (1|M0)              r5.0<1>:d     r2.0<0;0>:d       r101.4<0;0>:d     64:w              
(W)     add (1|M0)               r6.0<1>:d     r2.0<0;1,0>:d     r101.5<0;1,0>:d  {Compacted}
(W)     add3 (1|M0)              r7.0<1>:d     r2.0<0;0>:d       r101.5<0;0>:d     64:w              
(W)     add (1|M0)               r8.0<1>:d     r2.0<0;1,0>:d     r101.6<0;1,0>:d  {Compacted}
(W)     add3 (1|M0)              r9.0<1>:d     r2.0<0;0>:d       r101.6<0;0>:d     64:w              
(W)     add (1|M0)               r10.0<1>:d    r2.0<0;1,0>:d     r101.7<0;1,0>:d  {Compacted}
(W)     add3 (1|M0)              r11.0<1>:d    r2.0<0;0>:d       r101.7<0;0>:d     64:w              
(W)     add (1|M0)               r12.0<1>:d    r2.0<0;1,0>:d     r102.4<0;1,0>:d  {Compacted}
(W)     add3 (1|M0)              r13.0<1>:d    r2.0<0;0>:d       r102.4<0;0>:d     64:w               {$12.src}
(W)     add (1|M0)               r14.0<1>:d    r2.0<0;1,0>:d     r102.5<0;1,0>:d  {Compacted,$13.src}
(W)     add3 (1|M0)              r15.0<1>:d    r2.0<0;0>:d       r102.5<0;0>:d     64:w              
(W)     add (1|M0)               r16.0<1>:d    r2.0<0;1,0>:d     r102.6<0;1,0>:d  {Compacted}
(W)     add3 (1|M0)              r17.0<1>:d    r2.0<0;0>:d       r102.6<0;0>:d     64:w              
(W)     add (1|M0)               r18.0<1>:d    r2.0<0;1,0>:d     r102.7<0;1,0>:d  {Compacted}
(W)     add3 (1|M0)              r19.0<1>:d    r2.0<0;0>:d       r102.7<0;0>:d     64:w              
(W)     send.ugm (1|M0)          r20      r4      null:0  a0.0        0x2220C700           {ExBSO,$1} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r22      r5      null:0  a0.0        0x2220C700           {ExBSO,$2} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r24      r6      null:0  a0.0        0x2220C700           {ExBSO,$3} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r26      r7      null:0  a0.0        0x2220C700           {ExBSO,$4} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r28      r8      null:0  a0.0        0x2220C700           {ExBSO,$5} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$0.src}
(W)     send.ugm (1|M0)          r30      r9      null:0  a0.0        0x2220C700           {ExBSO,A@7,$6} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r32      r10     null:0  a0.0        0x2220C700           {ExBSO,A@7,$7} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r34      r11     null:0  a0.0        0x2220C700           {ExBSO,A@7,$8} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r36      r12     null:0  a0.0        0x2220C700           {ExBSO,A@7,$9} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.ugm (1|M0)          r38      r13     null:0  a0.0        0x2220C700           {ExBSO,A@7,$10} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r40      r14     null:0  a0.0        0x2220C700           {ExBSO,A@6,$11} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r42      r15     null:0  a0.0        0x2220C700           {ExBSO,A@5,$12} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r44      r16     null:0  a0.0        0x2220C700           {ExBSO,A@4,$13} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r46      r17     null:0  a0.0        0x2220C700           {ExBSO,A@3,$14} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r48      r18     null:0  a0.0        0x2220C700           {ExBSO,A@2,$0} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r50      r19     null:0  a0.0        0x2220C700           {ExBSO,A@1,$15} // wr:1+0, rd:2; load.ugm.d64x8t.a32.bss[a0.0]
(W)     shl (1|M0)               r13.0<1>:d    r94.1<0;1,0>:d    9:w               {Compacted,$10.src}
(W)     add (1|M0)               r94.1<1>:d    r94.1<0;1,0>:d    8:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.6<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r94.1<0;1,0>:ud   r96.3<0;1,0>:ud  {I@2}
        mov (8|M0)               r52.0<1>:ud   r20.1<2;1,0>:ud                  {$1.dst}
        mov (8|M0)               r53.0<1>:ud   r22.1<2;1,0>:ud                  {$2.dst}
        mov (8|M0)               r54.0<1>:ud   r24.1<2;1,0>:ud                  {$3.dst}
        mov (8|M0)               r55.0<1>:ud   r26.1<2;1,0>:ud                  {$4.dst}
        mov (8|M0)               r56.0<1>:ud   r28.1<2;1,0>:ud                  {$5.dst}
        mov (8|M0)               r57.0<1>:ud   r30.1<2;1,0>:ud                  {$6.dst}
        mov (8|M0)               r58.0<1>:ud   r32.1<2;1,0>:ud                  {$7.dst}
        mov (8|M0)               r59.0<1>:ud   r34.1<2;1,0>:ud                  {$8.dst}
        mov (8|M0)               r60.0<1>:ud   r36.1<2;1,0>:ud                  {$9.dst}
        mov (8|M0)               r61.0<1>:ud   r38.1<2;1,0>:ud                  {$10.dst}
        mov (8|M0)               r62.0<1>:ud   r40.1<2;1,0>:ud                  {$11.dst}
        mov (8|M0)               r63.0<1>:ud   r42.1<2;1,0>:ud                  {$12.dst}
        mov (8|M0)               r64.0<1>:ud   r44.1<2;1,0>:ud                  {$13.dst}
        mov (8|M0)               r65.0<1>:ud   r46.1<2;1,0>:ud                  {$14.dst}
        mov (8|M0)               r66.0<1>:ud   r48.1<2;1,0>:ud                  {$0.dst}
        mov (8|M0)               r67.0<1>:ud   r50.1<2;1,0>:ud                  {$15.dst}
        mov (8|M0)               r68.0<1>:ud   r20.0<2;1,0>:ud                 
        mov (8|M0)               r70.0<1>:ud   r22.0<2;1,0>:ud                 
        mov (8|M0)               r69.0<2>:hf   r52.0<1;1,0>:f                  
        mov (8|M0)               r72.0<1>:ud   r24.0<2;1,0>:ud                 
        mov (8|M0)               r71.0<2>:hf   r53.0<1;1,0>:f                  
        mov (8|M0)               r74.0<1>:ud   r26.0<2;1,0>:ud                 
        mov (8|M0)               r73.0<2>:hf   r54.0<1;1,0>:f                  
        mov (8|M0)               r76.0<1>:ud   r28.0<2;1,0>:ud                 
        mov (8|M0)               r75.0<2>:hf   r55.0<1;1,0>:f                  
        mov (8|M0)               r78.0<1>:ud   r30.0<2;1,0>:ud                 
        mov (8|M0)               r77.0<2>:hf   r56.0<1;1,0>:f                  
        mov (8|M0)               r80.0<1>:ud   r32.0<2;1,0>:ud                 
        mov (8|M0)               r79.0<2>:hf   r57.0<1;1,0>:f                  
        mov (8|M0)               r82.0<1>:ud   r34.0<2;1,0>:ud                 
        mov (8|M0)               r81.0<2>:hf   r58.0<1;1,0>:f                  
        mov (8|M0)               r84.0<1>:ud   r36.0<2;1,0>:ud                 
        mov (8|M0)               r83.0<2>:hf   r59.0<1;1,0>:f                  
        mov (8|M0)               r86.0<1>:ud   r38.0<2;1,0>:ud                 
        mov (8|M0)               r85.0<2>:hf   r60.0<1;1,0>:f                  
        mov (8|M0)               r88.0<1>:ud   r40.0<2;1,0>:ud                 
        mov (8|M0)               r87.0<2>:hf   r61.0<1;1,0>:f                  
        mov (8|M0)               r90.0<1>:ud   r42.0<2;1,0>:ud                 
        mov (8|M0)               r89.0<2>:hf   r62.0<1;1,0>:f                  
        mov (8|M0)               r5.0<1>:ud    r44.0<2;1,0>:ud                 
        mov (8|M0)               r4.0<2>:hf    r63.0<1;1,0>:f                  
        mov (8|M0)               r7.0<1>:ud    r46.0<2;1,0>:ud                 
        mov (8|M0)               r6.0<2>:hf    r64.0<1;1,0>:f                  
        mov (8|M0)               r9.0<1>:ud    r48.0<2;1,0>:ud                 
        mov (8|M0)               r8.0<2>:hf    r65.0<1;1,0>:f                  
        mov (8|M0)               r11.0<1>:ud   r50.0<2;1,0>:ud                 
        mov (8|M0)               r10.0<2>:hf   r66.0<1;1,0>:f                  
        mov (8|M0)               r12.0<2>:hf   r67.0<1;1,0>:f                  
        mov (8|M0)               r14.0<2>:hf   r68.0<1;1,0>:f                  
        mov (8|M0)               r15.0<2>:hf   r70.0<1;1,0>:f                  
        mov (8|M0)               r16.0<2>:hf   r72.0<1;1,0>:f                  
        mov (8|M0)               r17.0<2>:hf   r74.0<1;1,0>:f                  
        mov (8|M0)               r18.0<2>:hf   r76.0<1;1,0>:f                  
        mov (8|M0)               r19.0<2>:hf   r78.0<1;1,0>:f                   {I@7}
        mov (8|M0)               r20.0<2>:hf   r80.0<1;1,0>:f                   {I@7}
        mov (8|M0)               r21.0<2>:hf   r82.0<1;1,0>:f                   {I@7}
        mov (8|M0)               r22.0<2>:hf   r84.0<1;1,0>:f                   {I@7}
        mov (8|M0)               r23.0<2>:hf   r86.0<1;1,0>:f                   {I@7}
        mov (8|M0)               r24.0<2>:hf   r88.0<1;1,0>:f                   {I@6}
        mov (8|M0)               r25.0<2>:hf   r90.0<1;1,0>:f                   {I@5}
        mov (8|M0)               r26.0<2>:hf   r5.0<1;1,0>:f                    {I@4}
        mov (8|M0)               r27.0<2>:hf   r7.0<1;1,0>:f                    {I@3}
        mov (8|M0)               r28.0<2>:hf   r9.0<1;1,0>:f                    {I@2}
        mov (8|M0)               r29.0<2>:hf   r11.0<1;1,0>:f                   {I@1}
        mov (8|M0)               r14.1<2>:uw   r69.0<2;1,0>:uw                 
        mov (8|M0)               r15.1<2>:uw   r71.0<2;1,0>:uw                 
        mov (8|M0)               r16.1<2>:uw   r73.0<2;1,0>:uw                 
        mov (8|M0)               r17.1<2>:uw   r75.0<2;1,0>:uw                 
        mov (8|M0)               r18.1<2>:uw   r77.0<2;1,0>:uw                 
        mov (8|M0)               r19.1<2>:uw   r79.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r20.1<2>:uw   r81.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r21.1<2>:uw   r83.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r22.1<2>:uw   r85.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r23.1<2>:uw   r87.0<2;1,0>:uw                  {F@7}
        mov (8|M0)               r24.1<2>:uw   r89.0<2;1,0>:uw                  {F@6}
        mov (8|M0)               r25.1<2>:uw   r4.0<2;1,0>:uw                   {F@5}
        mov (8|M0)               r26.1<2>:uw   r6.0<2;1,0>:uw                   {F@4}
        mov (8|M0)               r27.1<2>:uw   r8.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r28.1<2>:uw   r10.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r29.1<2>:uw   r12.0<2;1,0>:uw                  {F@1}
(W)     add (1|M0)               r46.0<1>:d    r93.7<0;1,0>:d    r13.0<0;1,0>:d   {Compacted}
(W)     add3 (1|M0)              r47.0<1>:d    r93.7<0;0>:d      r13.0<0;0>:d      256:w              
        mov (8|M0)               r30.0<1>:f    r14.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r38.0<1>:f    r15.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r31.0<1>:f    r16.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r39.0<1>:f    r17.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r32.0<1>:f    r18.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r40.0<1>:f    r19.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r33.0<1>:f    r20.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r41.0<1>:f    r21.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r34.0<1>:f    r22.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r42.0<1>:f    r23.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r35.0<1>:f    r24.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r43.0<1>:f    r25.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r36.0<1>:f    r26.0<1;1,0>:f                   {Compacted,I@6}
        mov (8|M0)               r44.0<1>:f    r27.0<1;1,0>:f                   {Compacted,I@5}
        mov (8|M0)               r37.0<1>:f    r28.0<1;1,0>:f                   {Compacted,I@4}
        mov (8|M0)               r45.0<1>:f    r29.0<1;1,0>:f                   {Compacted,I@3}
(W)     send.ugm (1|M0)          null     r46     r30:8   a0.0        0x2200E704           {ExBSO,A@2,$0} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r47     r38:8   a0.0        0x2200E704           {ExBSO,A@1,$15} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
(f0.0)  goto.b (8|M0)                        L10168                  L8152                
L10168:
        join (8|M0)                          L10184                                
L10184:
(W)     mov (8|M0)               r127.0<1>:f   r92.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L10208:
(W)     mov (16|M0)              null<1>:ud    0x2B826FD4:ud                             
(W)     mov (16|M0)              null<1>:ud    0x1873C9BB:ud                             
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
