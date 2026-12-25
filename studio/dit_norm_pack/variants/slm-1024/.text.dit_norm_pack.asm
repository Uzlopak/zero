// stream += x * gate; then LayerNorm (eps 1e-6) of the stream times scale, packed as INT16 for the next projection.
// Args: stream, x, factors, words, m, k, gate, scale (float offsets of the two vectors in factors: tanh(p) and 1 + p).
// A thread: one token, 128 channels at a time, k a multiple of 128. Grid (m). Three passes: add, store and sum; variance;
// normalize and pack. Lane l sums channels 8j + l in order, then (0+4) + (2+6) + ((1+5) + (3+7)), as dit_rows does.
// words: see dit_proj_q4k. The token writes 4 + 4 + 32 + 32 bytes per 32 channels.
//
// r2.0 r3.0 r4.0 r5.0 addresses; r6.0 rounds left, r6.1 rounds, r6.2 the row's first byte, r6.3 mean, r6.4 factor, r6.5 the
// row's words, r6.6 place of the high bytes, r6.7 place of the scale; acc0 the sums; r16..31 the stream, r32..47 x or scale,
// r48..63 gate.
L0:
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {A@1}
(W)     mov (1|M0) a0.0<1>:ud r1.4<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.1<1>:ud r1.5<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.2<1>:ud r1.6<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.3<1>:ud r1.7<0;1,0>:ud {A@1}
(W)     shr (1|M0) r6.1<1>:ud r1.1<0;1,0>:ud 7:w {A@1}
(W)     mul (1|M0) r6.2<1>:ud r0.1<0;1,0>:ud r6.2<0;1,0>:uw {A@1}
(W)     shl (1|M0) r6.2<1>:ud r6.2<0;1,0>:ud 9:w {A@1}
// words: (token / 16) * (k / 32) * 1152
(W)     shr (1|M0) r6.5<1>:ud r0.1<0;1,0>:ud 4:w {A@1}
(W)     mul (1|M0) r6.5<1>:ud r6.5<0;1,0>:ud r6.2<0;1,0>:uw {A@1}
(W)     mul (1|M0) r6.5<1>:ud r6.5<0;1,0>:ud 4608:uw {A@1}
(W)     and (1|M0) r7.0<1>:ud r0.1<0;1,0>:ud 15:uw {A@1}
(W)     shl (1|M0) r6.7<1>:ud r7.0<0;1,0>:ud 2:w {A@1}
(W)     and (1|M0) r7.1<1>:ud r7.0<0;1,0>:ud 3:uw {A@1}
(W)     shl (1|M0) r7.1<1>:ud r7.1<0;1,0>:ud 5:w {A@1}
(W)     and (1|M0) r7.2<1>:ud r7.0<0;1,0>:ud 4:uw {A@1}
(W)     shl (1|M0) r7.2<1>:ud r7.2<0;1,0>:ud 7:w {A@1}
(W)     and (1|M0) r7.3<1>:ud r7.0<0;1,0>:ud 8:uw {A@1}
(W)     shl (1|M0) r7.3<1>:ud r7.3<0;1,0>:ud 5:w {A@1}
(W)     add (1|M0) r7.1<1>:ud r7.1<0;1,0>:ud r7.2<0;1,0>:ud {A@1}
(W)     add (1|M0) r7.1<1>:ud r7.1<0;1,0>:ud r7.3<0;1,0>:ud {A@1}
(W)     add (1|M0) r6.6<1>:ud r7.1<0;1,0>:ud 128:uw {A@1}

// Pass 1: the stream, stored back, and its sum.
(W)     mov (1|M0) r2.0<1>:ud r6.2<0;1,0>:ud {A@1}
(W)     mov (1|M0) r3.0<1>:ud r6.2<0;1,0>:ud {A@1}
(W)     shl (1|M0) r4.0<1>:ud r1.2<0;1,0>:ud 2:w {A@1}
(W)     mov (1|M0) r5.0<1>:ud r6.2<0;1,0>:ud {A@1}
(W)     mov (1|M0) r6.0<1>:ud r6.1<0;1,0>:ud {A@1}
        mov (8|M0) acc0.0<1>:f 0.0:f {A@1}
LAdd:
(W)     send.ugm (1|M0) r16 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r32 r3 null:0 a0.1 0x2300F700 {ExBSO,A@1,$1}
(W)     send.ugm (1|M0) r48 r4 null:0 a0.2 0x2300F700 {ExBSO,A@1,$2}
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 512:uw {$0.src}
(W)     add (1|M0) r3.0<1>:ud r3.0<0;1,0>:ud 512:uw {$1.src}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 512:uw {$2.src}
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud -1:w
        sync.allwr ($0,$1,$2)
        mad (8|M0) r16.0<1>:f r16.0<1;0>:f r32.0<1;0>:f r48.0<1>:f
        mad (8|M0) r17.0<1>:f r17.0<1;0>:f r33.0<1;0>:f r49.0<1>:f
        mad (8|M0) r18.0<1>:f r18.0<1;0>:f r34.0<1;0>:f r50.0<1>:f
        mad (8|M0) r19.0<1>:f r19.0<1;0>:f r35.0<1;0>:f r51.0<1>:f
        mad (8|M0) r20.0<1>:f r20.0<1;0>:f r36.0<1;0>:f r52.0<1>:f
        mad (8|M0) r21.0<1>:f r21.0<1;0>:f r37.0<1;0>:f r53.0<1>:f
        mad (8|M0) r22.0<1>:f r22.0<1;0>:f r38.0<1;0>:f r54.0<1>:f
        mad (8|M0) r23.0<1>:f r23.0<1;0>:f r39.0<1;0>:f r55.0<1>:f
        mad (8|M0) r24.0<1>:f r24.0<1;0>:f r40.0<1;0>:f r56.0<1>:f
        mad (8|M0) r25.0<1>:f r25.0<1;0>:f r41.0<1;0>:f r57.0<1>:f
        mad (8|M0) r26.0<1>:f r26.0<1;0>:f r42.0<1;0>:f r58.0<1>:f
        mad (8|M0) r27.0<1>:f r27.0<1;0>:f r43.0<1;0>:f r59.0<1>:f
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r44.0<1;0>:f r60.0<1>:f
        mad (8|M0) r29.0<1>:f r29.0<1;0>:f r45.0<1;0>:f r61.0<1>:f
        mad (8|M0) r30.0<1>:f r30.0<1;0>:f r46.0<1;0>:f r62.0<1>:f
        mad (8|M0) r31.0<1>:f r31.0<1;0>:f r47.0<1;0>:f r63.0<1>:f
(W)     send.ugm (1|M0) null r5 r16:16 a0.0 0x2200F704 {ExBSO,A@1,$3}
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r16.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r17.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r18.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r19.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r20.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r21.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r22.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r23.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r24.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r25.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r26.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r27.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r28.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r29.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r30.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r31.0<1;1,0>:f
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 512:uw {$3.src}
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r6.0<0;1,0>:d 0:w {A@1}
(W&f0.0) jmpi LAdd
// r6.3 = sum / k: the reciprocal times the sum, 1 if the sum is k; r7.4 the reciprocal, r7.5 k
        mov (8|M0) r8.0<1>:f acc0.0<1;1,0>:f
(W)     mov (1|M0) r7.5<1>:f r1.1<0;1,0>:ud
        sync.nop null {A@1}
(W)     math.inv (1|M0) r7.4<1>:f r7.5<0;1,0>:f {$4}
(W)     mov (4|M0) r9.0<1>:ud r8.4<1;1,0>:ud
(W)     add (4|M0) r8.0<1>:f r8.0<1;1,0>:f r9.0<1;1,0>:f {A@1}
(W)     mov (2|M0) r9.0<1>:ud r8.2<1;1,0>:ud {A@1}
(W)     add (2|M0) r8.0<1>:f r8.0<1;1,0>:f r9.0<1;1,0>:f {A@1}
(W)     mov (1|M0) r9.0<1>:ud r8.1<0;1,0>:ud {A@1}
(W)     add (1|M0) r8.0<1>:f r8.0<0;1,0>:f r9.0<0;1,0>:f {A@1}
        sync.nop null {$4.dst}
(W)     mul (1|M0) r9.0<1>:f r7.4<0;1,0>:f r8.0<0;1,0>:f {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:f r8.0<0;1,0>:f r7.5<0;1,0>:f {A@1}
(W&~f0.0) sel (1|M0) r6.3<1>:f r9.0<0;1,0>:f 1.0:f {A@1}

// Pass 2: the sum of the squared differences.
(W)     mov (1|M0) r2.0<1>:ud r6.2<0;1,0>:ud {A@1}
(W)     mov (1|M0) r6.0<1>:ud r6.1<0;1,0>:ud {A@1}
        mov (8|M0) acc0.0<1>:f 0.0:f {A@1}
        sync.nop null {$3.src}
LSquares:
(W)     send.ugm (1|M0) r16 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$0}
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 512:uw {$0.src}
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud -1:w
        sync.nop null {$0.dst}
        add (8|M0) r16.0<1>:f r16.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) r17.0<1>:f r17.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) r18.0<1>:f r18.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) r19.0<1>:f r19.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) r20.0<1>:f r20.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) r21.0<1>:f r21.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) r22.0<1>:f r22.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) r23.0<1>:f r23.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) r24.0<1>:f r24.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) r25.0<1>:f r25.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) r26.0<1>:f r26.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) r27.0<1>:f r27.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) r28.0<1>:f r28.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) r29.0<1>:f r29.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) r30.0<1>:f r30.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) r31.0<1>:f r31.0<1;1,0>:f -r6.3<0;1,0>:f
        sync.nop null {F@1}
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r16.0<1;0>:f r16.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r17.0<1;0>:f r17.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r18.0<1;0>:f r18.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r19.0<1;0>:f r19.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r20.0<1;0>:f r20.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r21.0<1;0>:f r21.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r22.0<1;0>:f r22.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r23.0<1;0>:f r23.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r24.0<1;0>:f r24.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r25.0<1;0>:f r25.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r26.0<1;0>:f r26.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r27.0<1;0>:f r27.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r28.0<1;0>:f r28.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r29.0<1;0>:f r29.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r30.0<1;0>:f r30.0<1>:f
        mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r31.0<1;0>:f r31.0<1>:f
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r6.0<0;1,0>:d 0:w {A@1}
(W&f0.0) jmpi LSquares
// r6.4 = 1 / sqrt(sum / k + 1e-6)
        mov (8|M0) r8.0<1>:f acc0.0<1;1,0>:f
(W)     mov (4|M0) r9.0<1>:ud r8.4<1;1,0>:ud {A@1}
(W)     add (4|M0) r8.0<1>:f r8.0<1;1,0>:f r9.0<1;1,0>:f {A@1}
(W)     mov (2|M0) r9.0<1>:ud r8.2<1;1,0>:ud {A@1}
(W)     add (2|M0) r8.0<1>:f r8.0<1;1,0>:f r9.0<1;1,0>:f {A@1}
(W)     mov (1|M0) r9.0<1>:ud r8.1<0;1,0>:ud {A@1}
(W)     add (1|M0) r8.0<1>:f r8.0<0;1,0>:f r9.0<0;1,0>:f {A@1}
(W)     mul (1|M0) r9.0<1>:f r7.4<0;1,0>:f r8.0<0;1,0>:f {A@1}
(W)     cmp (1|M0) (eq)f0.0 null<1>:f r8.0<0;1,0>:f r7.5<0;1,0>:f {A@1}
(W&~f0.0) sel (1|M0) r9.0<1>:f r9.0<0;1,0>:f 1.0:f {A@1}
(W)     add (1|M0) r9.0<1>:f r9.0<0;1,0>:f 1e-06:f {A@1}
        sync.nop null {A@1}
(W)     math.rsqt (1|M0) r6.4<1>:f r9.0<0;1,0>:f {$4}

// Pass 3: 128 channels, four blocks of 32. r10 the four places of the scales, r11 of the sums, r12..15 of the bytes.
(W)     mov (1|M0) r2.0<1>:ud r6.2<0;1,0>:ud
(W)     shl (1|M0) r4.0<1>:ud r1.3<0;1,0>:ud 2:w
(W)     mov (1|M0) r6.0<1>:ud r6.1<0;1,0>:ud
        sync.nop null {$4.dst}
(W)     mov (8|M0) r10.0<1>:uw 0x32103210:uv {A@1}
(W)     mul (8|M0) r10.0<1>:ud r10.0<1;1,0>:uw 1152:uw {A@1}
(W)     add3 (8|M0) r10.0<1>:ud r10.0<1;0>:ud r6.5<0;0>:ud r6.7<0>:ud {A@1}
(W)     add (4|M0) r10.4<1>:ud r10.4<1;1,0>:ud 64:uw {A@1}
(W)     add (1|M0) r12.0<1>:ud r6.5<0;1,0>:ud r6.6<0;1,0>:ud {A@1}
(W)     add (1|M0) r13.0<1>:ud r12.0<0;1,0>:ud 128:uw {A@1}
(W)     mov (1|M0) r7.6<1>:ud 0x4F800000:ud {A@1}
LPack:
(W)     send.ugm (1|M0) r16 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r32 r4 null:0 a0.2 0x2300F700 {ExBSO,A@1,$1}
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 512:uw {$0.src}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 512:uw {$1.src}
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud -1:w
        sync.allwr ($0,$1)
        add (8|M0) acc0.0<1>:f r16.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc1.0<1>:f r17.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc2.0<1>:f r18.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc3.0<1>:f r19.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc4.0<1>:f r20.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc5.0<1>:f r21.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc6.0<1>:f r22.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc7.0<1>:f r23.0<1;1,0>:f -r6.3<0;1,0>:f
        mul (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r6.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f acc1.0<1;1,0>:f r6.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f r6.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f acc3.0<1;1,0>:f r6.4<0;1,0>:f
        mul (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f r6.4<0;1,0>:f
        mul (8|M0) acc5.0<1>:f acc5.0<1;1,0>:f r6.4<0;1,0>:f
        mul (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f r6.4<0;1,0>:f
        mul (8|M0) acc7.0<1>:f acc7.0<1;1,0>:f r6.4<0;1,0>:f
        mul (8|M0) r16.0<1>:f acc0.0<1;1,0>:f r32.0<1;1,0>:f
        mul (8|M0) r17.0<1>:f acc1.0<1;1,0>:f r33.0<1;1,0>:f
        mul (8|M0) r18.0<1>:f acc2.0<1;1,0>:f r34.0<1;1,0>:f
        mul (8|M0) r19.0<1>:f acc3.0<1;1,0>:f r35.0<1;1,0>:f
        mul (8|M0) r20.0<1>:f acc4.0<1;1,0>:f r36.0<1;1,0>:f
        mul (8|M0) r21.0<1>:f acc5.0<1;1,0>:f r37.0<1;1,0>:f
        mul (8|M0) r22.0<1>:f acc6.0<1;1,0>:f r38.0<1;1,0>:f
        mul (8|M0) r23.0<1>:f acc7.0<1;1,0>:f r39.0<1;1,0>:f
        add (8|M0) acc0.0<1>:f r24.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc1.0<1>:f r25.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc2.0<1>:f r26.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc3.0<1>:f r27.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc4.0<1>:f r28.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc5.0<1>:f r29.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc6.0<1>:f r30.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc7.0<1>:f r31.0<1;1,0>:f -r6.3<0;1,0>:f
        mul (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r6.4<0;1,0>:f
        mul (8|M0) acc1.0<1>:f acc1.0<1;1,0>:f r6.4<0;1,0>:f
        mul (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f r6.4<0;1,0>:f
        mul (8|M0) acc3.0<1>:f acc3.0<1;1,0>:f r6.4<0;1,0>:f
        mul (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f r6.4<0;1,0>:f
        mul (8|M0) acc5.0<1>:f acc5.0<1;1,0>:f r6.4<0;1,0>:f
        mul (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f r6.4<0;1,0>:f
        mul (8|M0) acc7.0<1>:f acc7.0<1;1,0>:f r6.4<0;1,0>:f
        mul (8|M0) r24.0<1>:f acc0.0<1;1,0>:f r40.0<1;1,0>:f
        mul (8|M0) r25.0<1>:f acc1.0<1;1,0>:f r41.0<1;1,0>:f
        mul (8|M0) r26.0<1>:f acc2.0<1;1,0>:f r42.0<1;1,0>:f
        mul (8|M0) r27.0<1>:f acc3.0<1;1,0>:f r43.0<1;1,0>:f
        mul (8|M0) r28.0<1>:f acc4.0<1;1,0>:f r44.0<1;1,0>:f
        mul (8|M0) r29.0<1>:f acc5.0<1;1,0>:f r45.0<1;1,0>:f
        mul (8|M0) r30.0<1>:f acc6.0<1;1,0>:f r46.0<1;1,0>:f
        mul (8|M0) r31.0<1>:f acc7.0<1;1,0>:f r47.0<1;1,0>:f
// r40.0..3: the largest |value| of each block
        sel (8|M0) (ge)f0.0 r32.0<1>:f (abs)r16.0<1;1,0>:f (abs)r17.0<1;1,0>:f {F@1}
        sel (8|M0) (ge)f0.0 r33.0<1>:f (abs)r18.0<1;1,0>:f (abs)r19.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 r34.0<1>:f (abs)r20.0<1;1,0>:f (abs)r21.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 r35.0<1>:f (abs)r22.0<1;1,0>:f (abs)r23.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 r36.0<1>:f (abs)r24.0<1;1,0>:f (abs)r25.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 r37.0<1>:f (abs)r26.0<1;1,0>:f (abs)r27.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 r38.0<1>:f (abs)r28.0<1;1,0>:f (abs)r29.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 r39.0<1>:f (abs)r30.0<1;1,0>:f (abs)r31.0<1;1,0>:f
        sel (8|M0) (ge)f0.0 r32.0<1>:f r32.0<1;1,0>:f r33.0<1;1,0>:f {F@7}
        sel (8|M0) (ge)f0.0 r34.0<1>:f r34.0<1;1,0>:f r35.0<1;1,0>:f {F@6}
        sel (8|M0) (ge)f0.0 r36.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f {F@5}
        sel (8|M0) (ge)f0.0 r38.0<1>:f r38.0<1;1,0>:f r39.0<1;1,0>:f {F@4}
        sync.nop null {F@1}
(W)     mov (4|M0) r33.0<1>:ud r32.4<1;1,0>:ud
(W)     mov (4|M0) r35.0<1>:ud r34.4<1;1,0>:ud
(W)     mov (4|M0) r37.0<1>:ud r36.4<1;1,0>:ud
(W)     mov (4|M0) r39.0<1>:ud r38.4<1;1,0>:ud
        sync.nop null {I@1}
(W)     sel (4|M0) (ge)f0.0 r32.0<1>:f r32.0<1;1,0>:f r33.0<1;1,0>:f
(W)     sel (4|M0) (ge)f0.0 r34.0<1>:f r34.0<1;1,0>:f r35.0<1;1,0>:f
(W)     sel (4|M0) (ge)f0.0 r36.0<1>:f r36.0<1;1,0>:f r37.0<1;1,0>:f
(W)     sel (4|M0) (ge)f0.0 r38.0<1>:f r38.0<1;1,0>:f r39.0<1;1,0>:f
        sync.nop null {F@1}
// the four quadruples side by side: r41 = [0 1][0 1] of each pair, r42 the others
(W)     mov (2|M0) r41.0<1>:ud r32.0<1;1,0>:ud
(W)     mov (2|M0) r42.0<1>:ud r32.2<1;1,0>:ud
(W)     mov (2|M0) r41.2<1>:ud r34.0<1;1,0>:ud
(W)     mov (2|M0) r42.2<1>:ud r34.2<1;1,0>:ud
(W)     mov (2|M0) r41.4<1>:ud r36.0<1;1,0>:ud
(W)     mov (2|M0) r42.4<1>:ud r36.2<1;1,0>:ud
(W)     mov (2|M0) r41.6<1>:ud r38.0<1;1,0>:ud
(W)     mov (2|M0) r42.6<1>:ud r38.2<1;1,0>:ud
(W)     sel (8|M0) (ge)f0.0 r41.0<1>:f r41.0<1;1,0>:f r42.0<1;1,0>:f {I@1}
(W)     mov (4|M0) r40.0<1>:ud r41.0<2;1,0>:ud {F@1}
(W)     mov (4|M0) r42.0<1>:ud r41.1<2;1,0>:ud
(W)     sel (4|M0) (ge)f0.0 r40.0<1>:f r40.0<1;1,0>:f r42.0<1;1,0>:f {I@1}
// r43: 32767 / r40 as the reciprocal of a scaled r40, 1 for 32767, 0 for 0. r44: the scales, r40 / 32767.
(W)     and (4|M0) r42.0<1>:ud r40.0<1;1,0>:ud 0x7F800000:ud {A@1}
(W)     cmp (4|M0) (eq)f0.0 null<1>:ud r42.0<1;1,0>:ud 0x0:ud {A@1}
(W)     cmp (4|M0) (ge)f0.1 null<1>:ud r42.0<1;1,0>:ud 0x64000000:ud {A@1}
(W&f0.0) sel (4|M0) r42.0<1>:f r7.6<0;1,0>:f 1.0:f {A@1}
(W&~f0.1) sel (4|M0) r42.0<1>:f r42.0<1;1,0>:f 0x2F800000:f {A@1}
(W)     mul (4|M0) r43.0<1>:f r40.0<1;1,0>:f r42.0<1;1,0>:f {A@1}
        sync.nop null {A@1}
(W)     math.inv (4|M0) r43.0<1>:f r43.0<1;1,0>:f {$4}
(W)     mul (4|M0) r43.0<1>:f r43.0<1;1,0>:f 32767.0:f {$4.dst}
(W)     mul (4|M0) r43.0<1>:f r43.0<1;1,0>:f r42.0<1;1,0>:f {A@1}
(W)     cmp (4|M0) (eq)f0.0 null<1>:f r40.0<1;1,0>:f 32767.0:f {A@1}
(W&~f0.0) sel (4|M0) r43.0<1>:f r43.0<1;1,0>:f 1.0:f {A@1}
(W)     cmp (4|M0) (gt)f0.0 null<1>:f r40.0<1;1,0>:f 0.0:f {A@1}
(W&f0.0) sel (4|M0) r43.0<1>:f r43.0<1;1,0>:f 0.0:f {A@1}
(W)     mul (4|M0) r44.0<1>:f r40.0<1;1,0>:f 0x38000100:f {A@1}
        sync.nop null {A@1}
        mul (8|M0) acc0.0<1>:f r16.0<1;1,0>:f r43.0<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r17.0<1;1,0>:f r43.0<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r18.0<1;1,0>:f r43.0<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r19.0<1;1,0>:f r43.0<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r20.0<1;1,0>:f r43.1<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r21.0<1;1,0>:f r43.1<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r22.0<1;1,0>:f r43.1<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r23.0<1;1,0>:f r43.1<0;1,0>:f
        rnde (8|M0) r16.0<1>:f acc0.0<1;1,0>:f
        rnde (8|M0) r17.0<1>:f acc1.0<1;1,0>:f
        rnde (8|M0) r18.0<1>:f acc2.0<1;1,0>:f
        rnde (8|M0) r19.0<1>:f acc3.0<1;1,0>:f
        rnde (8|M0) r20.0<1>:f acc4.0<1;1,0>:f
        rnde (8|M0) r21.0<1>:f acc5.0<1;1,0>:f
        rnde (8|M0) r22.0<1>:f acc6.0<1;1,0>:f
        rnde (8|M0) r23.0<1>:f acc7.0<1;1,0>:f
        mul (8|M0) acc0.0<1>:f r24.0<1;1,0>:f r43.2<0;1,0>:f
        mul (8|M0) acc1.0<1>:f r25.0<1;1,0>:f r43.2<0;1,0>:f
        mul (8|M0) acc2.0<1>:f r26.0<1;1,0>:f r43.2<0;1,0>:f
        mul (8|M0) acc3.0<1>:f r27.0<1;1,0>:f r43.2<0;1,0>:f
        mul (8|M0) acc4.0<1>:f r28.0<1;1,0>:f r43.3<0;1,0>:f
        mul (8|M0) acc5.0<1>:f r29.0<1;1,0>:f r43.3<0;1,0>:f
        mul (8|M0) acc6.0<1>:f r30.0<1;1,0>:f r43.3<0;1,0>:f
        mul (8|M0) acc7.0<1>:f r31.0<1;1,0>:f r43.3<0;1,0>:f
        rnde (8|M0) r24.0<1>:f acc0.0<1;1,0>:f
        rnde (8|M0) r25.0<1>:f acc1.0<1;1,0>:f
        rnde (8|M0) r26.0<1>:f acc2.0<1;1,0>:f
        rnde (8|M0) r27.0<1>:f acc3.0<1;1,0>:f
        rnde (8|M0) r28.0<1>:f acc4.0<1;1,0>:f
        rnde (8|M0) r29.0<1>:f acc5.0<1;1,0>:f
        rnde (8|M0) r30.0<1>:f acc6.0<1;1,0>:f
        rnde (8|M0) r31.0<1>:f acc7.0<1;1,0>:f
        sync.nop null {F@1}
        mov (8|M0) r16.0<1>:d r16.0<1;1,0>:f
        mov (8|M0) r17.0<1>:d r17.0<1;1,0>:f
        mov (8|M0) r18.0<1>:d r18.0<1;1,0>:f
        mov (8|M0) r19.0<1>:d r19.0<1;1,0>:f
        mov (8|M0) r20.0<1>:d r20.0<1;1,0>:f
        mov (8|M0) r21.0<1>:d r21.0<1;1,0>:f
        mov (8|M0) r22.0<1>:d r22.0<1;1,0>:f
        mov (8|M0) r23.0<1>:d r23.0<1;1,0>:f
        mov (8|M0) r24.0<1>:d r24.0<1;1,0>:f
        mov (8|M0) r25.0<1>:d r25.0<1;1,0>:f
        mov (8|M0) r26.0<1>:d r26.0<1;1,0>:f
        mov (8|M0) r27.0<1>:d r27.0<1;1,0>:f
        mov (8|M0) r28.0<1>:d r28.0<1;1,0>:f
        mov (8|M0) r29.0<1>:d r29.0<1;1,0>:f
        mov (8|M0) r30.0<1>:d r30.0<1;1,0>:f
        mov (8|M0) r31.0<1>:d r31.0<1;1,0>:f
        sync.nop null {A@1}
// r44.4..7: the sums of the integers
        add3 (8|M0) r32.0<1>:d r16.0<1;0>:d r17.0<1;0>:d r18.0<1>:d
        add3 (8|M0) r33.0<1>:d r20.0<1;0>:d r21.0<1;0>:d r22.0<1>:d
        add3 (8|M0) r34.0<1>:d r24.0<1;0>:d r25.0<1;0>:d r26.0<1>:d
        add3 (8|M0) r35.0<1>:d r28.0<1;0>:d r29.0<1;0>:d r30.0<1>:d
        add (8|M0) r32.0<1>:d r32.0<1;1,0>:d r19.0<1;1,0>:d {I@4}
        add (8|M0) r33.0<1>:d r33.0<1;1,0>:d r23.0<1;1,0>:d {I@4}
        add (8|M0) r34.0<1>:d r34.0<1;1,0>:d r27.0<1;1,0>:d {I@4}
        add (8|M0) r35.0<1>:d r35.0<1;1,0>:d r31.0<1;1,0>:d {I@4}
(W)     add (4|M0) r32.0<1>:d r32.0<1;1,0>:d r32.4<1;1,0>:d {I@4}
(W)     add (4|M0) r33.0<1>:d r33.0<1;1,0>:d r33.4<1;1,0>:d {I@4}
(W)     add (4|M0) r34.0<1>:d r34.0<1;1,0>:d r34.4<1;1,0>:d {I@4}
(W)     add (4|M0) r35.0<1>:d r35.0<1;1,0>:d r35.4<1;1,0>:d {I@4}
(W)     add (2|M0) r32.0<1>:d r32.0<1;1,0>:d r32.2<1;1,0>:d {I@4}
(W)     add (2|M0) r33.0<1>:d r33.0<1;1,0>:d r33.2<1;1,0>:d {I@4}
(W)     add (2|M0) r34.0<1>:d r34.0<1;1,0>:d r34.2<1;1,0>:d {I@4}
(W)     add (2|M0) r35.0<1>:d r35.0<1;1,0>:d r35.2<1;1,0>:d {I@4}
(W)     add (1|M0) r36.0<1>:d r32.0<0;1,0>:d r32.1<0;1,0>:d {I@4}
(W)     add (1|M0) r36.1<1>:d r33.0<0;1,0>:d r33.1<0;1,0>:d {I@4}
(W)     add (1|M0) r36.2<1>:d r34.0<0;1,0>:d r34.1<0;1,0>:d {I@4}
(W)     add (1|M0) r36.3<1>:d r35.0<0;1,0>:d r35.1<0;1,0>:d {I@4}
(W)     mov (4|M0) r36.0<1>:f r36.0<1;1,0>:d {I@1}
(W)     mov (4|M0) r44.4<1>:ud r36.0<1;1,0>:ud {F@1}
(W)     send.ugm (8|M0) null r10 r44:1 a0.3 0x22000504 {ExBSO,A@1,$2}
// r48 + 2b the high bytes of block b, r49 + 2b the low ones
(W)     mov (16|M0) r48.0<1>:ub r16.1<4;1,0>:ub
(W)     mov (16|M0) r49.0<1>:ub r16.0<4;1,0>:ub
(W)     mov (16|M0) r50.0<1>:ub r20.1<4;1,0>:ub
(W)     mov (16|M0) r51.0<1>:ub r20.0<4;1,0>:ub
(W)     mov (16|M0) r52.0<1>:ub r24.1<4;1,0>:ub
(W)     mov (16|M0) r53.0<1>:ub r24.0<4;1,0>:ub
(W)     mov (16|M0) r54.0<1>:ub r28.1<4;1,0>:ub
(W)     mov (16|M0) r55.0<1>:ub r28.0<4;1,0>:ub
(W)     mov (16|M0) r56.0<1>:ub r18.1<4;1,0>:ub
(W)     mov (16|M0) r57.0<1>:ub r18.0<4;1,0>:ub
(W)     mov (16|M0) r58.0<1>:ub r22.1<4;1,0>:ub
(W)     mov (16|M0) r59.0<1>:ub r22.0<4;1,0>:ub
(W)     mov (16|M0) r60.0<1>:ub r26.1<4;1,0>:ub
(W)     mov (16|M0) r61.0<1>:ub r26.0<4;1,0>:ub
(W)     mov (16|M0) r62.0<1>:ub r30.1<4;1,0>:ub
(W)     mov (16|M0) r63.0<1>:ub r30.0<4;1,0>:ub
        sync.nop null {I@1}
(W)     mov (4|M0) r48.4<1>:ud r56.0<1;1,0>:ud
(W)     mov (4|M0) r49.4<1>:ud r57.0<1;1,0>:ud
(W)     mov (4|M0) r50.4<1>:ud r58.0<1;1,0>:ud
(W)     mov (4|M0) r51.4<1>:ud r59.0<1;1,0>:ud
(W)     mov (4|M0) r52.4<1>:ud r60.0<1;1,0>:ud
(W)     mov (4|M0) r53.4<1>:ud r61.0<1;1,0>:ud
(W)     mov (4|M0) r54.4<1>:ud r62.0<1;1,0>:ud
(W)     mov (4|M0) r55.4<1>:ud r63.0<1;1,0>:ud
(W)     send.ugm (1|M0) null r12 r48:1 a0.3 0x2200B704 {ExBSO,A@1,$5}
(W)     send.ugm (1|M0) null r13 r49:1 a0.3 0x2200B704 {ExBSO,A@1,$6}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 1152:uw {$5.src}
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 1152:uw {$6.src}
(W)     send.ugm (1|M0) null r12 r50:1 a0.3 0x2200B704 {ExBSO,A@1,$7}
(W)     send.ugm (1|M0) null r13 r51:1 a0.3 0x2200B704 {ExBSO,A@1,$8}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 1152:uw {$7.src}
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 1152:uw {$8.src}
(W)     send.ugm (1|M0) null r12 r52:1 a0.3 0x2200B704 {ExBSO,A@1,$9}
(W)     send.ugm (1|M0) null r13 r53:1 a0.3 0x2200B704 {ExBSO,A@1,$10}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 1152:uw {$9.src}
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 1152:uw {$10.src}
(W)     send.ugm (1|M0) null r12 r54:1 a0.3 0x2200B704 {ExBSO,A@1,$11}
(W)     send.ugm (1|M0) null r13 r55:1 a0.3 0x2200B704 {ExBSO,A@1,$12}
(W)     add (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 1152:uw {$11.src}
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud 1152:uw {$12.src}
(W)     add (8|M0) r10.0<1>:ud r10.0<1;1,0>:ud 4608:uw {$2.src}
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r6.0<0;1,0>:d 0:w {A@1}
(W&f0.0) jmpi LPack
LEnd:
        sync.allrd null
(W)     mov (8|M0) r240.0<1>:ud r0.0<1;1,0>:ud {A@1}
(W)     send.gtwy (1|M0)         null     r240    null:0  0x0            0x02000010           {EOT,A@1}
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
