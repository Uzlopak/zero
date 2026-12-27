// a = LayerNorm(h + a * g) * (1 + s), eps 1e-6; h is not written. The DiT's last gated add and its final LayerNorm in one.
// Args: h, a, factors, s, m, k, gate, scale: g = factors[gate..] (tanh of the gate), s = s[scale..] (float offsets), k a
// multiple of 128. The same bits as dit_rows mode 11 into h and then mode 0 from h into a.
// A thread: one token, 128 channels at a time. Grid (m), group 8. Three passes: add, store over a and sum; variance;
// normalize in place. Lane l sums channels 8j + l in order, then (0+4) + (2+6) + ((1+5) + (3+7)), as dit_rows does.
//
// r2.0 r3.0 r4.0 r5.0 addresses; r6.0 rounds left, r6.1 rounds, r6.2 the row's first byte, r6.3 mean, r6.4 factor, r7.4
// 1 / k, r7.5 k; acc the sums; r16..31 h + a g, r32..47 a or s, r48..63 g.
L0:
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {A@1}
(W)     mov (1|M0) a0.0<1>:ud r1.4<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.1<1>:ud r1.5<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.2<1>:ud r1.6<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.3<1>:ud r1.7<0;1,0>:ud {A@1}
(W)     shr (1|M0) r6.1<1>:ud r1.1<0;1,0>:ud 7:w {A@1}
// r6.2:uw is r6.1's low word, the rounds: the row's first byte is token * k * 4.
(W)     mul (1|M0) r6.2<1>:ud r0.1<0;1,0>:ud r6.2<0;1,0>:uw {A@1}
(W)     shl (1|M0) r6.2<1>:ud r6.2<0;1,0>:ud 9:w {A@1}

// Pass 1: h + a g, stored over a, and its sum.
(W)     mov (1|M0) r2.0<1>:ud r6.2<0;1,0>:ud {A@1}
(W)     mov (1|M0) r3.0<1>:ud r6.2<0;1,0>:ud {A@1}
(W)     shl (1|M0) r4.0<1>:ud r1.2<0;1,0>:ud 2:w {A@1}
(W)     mov (1|M0) r5.0<1>:ud r6.2<0;1,0>:ud {A@1}
(W)     mov (1|M0) r6.0<1>:ud r6.1<0;1,0>:ud {A@1}
        mov (8|M0) acc0.0<1>:f 0.0:f {A@1}
LAdd:
(W)     send.ugm (1|M0) r16 r2 null:0 a0.0 0x2300F700 {ExBSO,A@1,$0} // h, d32x128t
(W)     send.ugm (1|M0) r32 r3 null:0 a0.1 0x2300F700 {ExBSO,A@1,$1} // a
(W)     send.ugm (1|M0) r48 r4 null:0 a0.2 0x2300F700 {ExBSO,A@1,$2} // g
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
(W)     send.ugm (1|M0) null r5 r16:16 a0.1 0x2200F704 {ExBSO,A@1,$3} // store over a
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
        mov (8|M0) r8.0<1>:f acc0.0<1;1,0>:f {F@1}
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
(W)     send.ugm (1|M0) r16 r2 null:0 a0.1 0x2300F700 {ExBSO,A@1,$0}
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
        mov (8|M0) r8.0<1>:f acc0.0<1;1,0>:f {F@1}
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

// Pass 3: (x - mean) * factor * (1 + s), written where x was read.
(W)     mov (1|M0) r2.0<1>:ud r6.2<0;1,0>:ud
(W)     mov (1|M0) r5.0<1>:ud r6.2<0;1,0>:ud
(W)     shl (1|M0) r4.0<1>:ud r1.3<0;1,0>:ud 2:w
(W)     mov (1|M0) r6.0<1>:ud r6.1<0;1,0>:ud
        sync.nop null {$4.dst}
LOut:
(W)     send.ugm (1|M0) r16 r2 null:0 a0.1 0x2300F700 {ExBSO,A@1,$0}
(W)     send.ugm (1|M0) r32 r4 null:0 a0.3 0x2300F700 {ExBSO,A@1,$1} // s
(W)     add (1|M0) r2.0<1>:ud r2.0<0;1,0>:ud 512:uw {$0.src}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 512:uw {$1.src}
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud -1:w
        sync.allwr ($0,$1)
        add (8|M0) r32.0<1>:f r32.0<1;1,0>:f 1.0:f
        add (8|M0) r33.0<1>:f r33.0<1;1,0>:f 1.0:f
        add (8|M0) r34.0<1>:f r34.0<1;1,0>:f 1.0:f
        add (8|M0) r35.0<1>:f r35.0<1;1,0>:f 1.0:f
        add (8|M0) r36.0<1>:f r36.0<1;1,0>:f 1.0:f
        add (8|M0) r37.0<1>:f r37.0<1;1,0>:f 1.0:f
        add (8|M0) r38.0<1>:f r38.0<1;1,0>:f 1.0:f
        add (8|M0) r39.0<1>:f r39.0<1;1,0>:f 1.0:f
        add (8|M0) r40.0<1>:f r40.0<1;1,0>:f 1.0:f
        add (8|M0) r41.0<1>:f r41.0<1;1,0>:f 1.0:f
        add (8|M0) r42.0<1>:f r42.0<1;1,0>:f 1.0:f
        add (8|M0) r43.0<1>:f r43.0<1;1,0>:f 1.0:f
        add (8|M0) r44.0<1>:f r44.0<1;1,0>:f 1.0:f
        add (8|M0) r45.0<1>:f r45.0<1;1,0>:f 1.0:f
        add (8|M0) r46.0<1>:f r46.0<1;1,0>:f 1.0:f
        add (8|M0) r47.0<1>:f r47.0<1;1,0>:f 1.0:f
        add (8|M0) acc0.0<1>:f r16.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc1.0<1>:f r17.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc2.0<1>:f r18.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc3.0<1>:f r19.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc4.0<1>:f r20.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc5.0<1>:f r21.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc6.0<1>:f r22.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc7.0<1>:f r23.0<1;1,0>:f -r6.3<0;1,0>:f
        mul (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r6.4<0;1,0>:f {F@7}
        mul (8|M0) acc1.0<1>:f acc1.0<1;1,0>:f r6.4<0;1,0>:f {F@7}
        mul (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f r6.4<0;1,0>:f {F@7}
        mul (8|M0) acc3.0<1>:f acc3.0<1;1,0>:f r6.4<0;1,0>:f {F@7}
        mul (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f r6.4<0;1,0>:f {F@7}
        mul (8|M0) acc5.0<1>:f acc5.0<1;1,0>:f r6.4<0;1,0>:f {F@7}
        mul (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f r6.4<0;1,0>:f {F@7}
        mul (8|M0) acc7.0<1>:f acc7.0<1;1,0>:f r6.4<0;1,0>:f {F@7}
        mul (8|M0) r16.0<1>:f acc0.0<1;1,0>:f r32.0<1;1,0>:f {F@7}
        mul (8|M0) r17.0<1>:f acc1.0<1;1,0>:f r33.0<1;1,0>:f {F@7}
        mul (8|M0) r18.0<1>:f acc2.0<1;1,0>:f r34.0<1;1,0>:f {F@7}
        mul (8|M0) r19.0<1>:f acc3.0<1;1,0>:f r35.0<1;1,0>:f {F@7}
        mul (8|M0) r20.0<1>:f acc4.0<1;1,0>:f r36.0<1;1,0>:f {F@7}
        mul (8|M0) r21.0<1>:f acc5.0<1;1,0>:f r37.0<1;1,0>:f {F@7}
        mul (8|M0) r22.0<1>:f acc6.0<1;1,0>:f r38.0<1;1,0>:f {F@7}
        mul (8|M0) r23.0<1>:f acc7.0<1;1,0>:f r39.0<1;1,0>:f {F@7}
        add (8|M0) acc0.0<1>:f r24.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc1.0<1>:f r25.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc2.0<1>:f r26.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc3.0<1>:f r27.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc4.0<1>:f r28.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc5.0<1>:f r29.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc6.0<1>:f r30.0<1;1,0>:f -r6.3<0;1,0>:f
        add (8|M0) acc7.0<1>:f r31.0<1;1,0>:f -r6.3<0;1,0>:f
        mul (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r6.4<0;1,0>:f {F@7}
        mul (8|M0) acc1.0<1>:f acc1.0<1;1,0>:f r6.4<0;1,0>:f {F@7}
        mul (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f r6.4<0;1,0>:f {F@7}
        mul (8|M0) acc3.0<1>:f acc3.0<1;1,0>:f r6.4<0;1,0>:f {F@7}
        mul (8|M0) acc4.0<1>:f acc4.0<1;1,0>:f r6.4<0;1,0>:f {F@7}
        mul (8|M0) acc5.0<1>:f acc5.0<1;1,0>:f r6.4<0;1,0>:f {F@7}
        mul (8|M0) acc6.0<1>:f acc6.0<1;1,0>:f r6.4<0;1,0>:f {F@7}
        mul (8|M0) acc7.0<1>:f acc7.0<1;1,0>:f r6.4<0;1,0>:f {F@7}
        mul (8|M0) r24.0<1>:f acc0.0<1;1,0>:f r40.0<1;1,0>:f {F@7}
        mul (8|M0) r25.0<1>:f acc1.0<1;1,0>:f r41.0<1;1,0>:f {F@7}
        mul (8|M0) r26.0<1>:f acc2.0<1;1,0>:f r42.0<1;1,0>:f {F@7}
        mul (8|M0) r27.0<1>:f acc3.0<1;1,0>:f r43.0<1;1,0>:f {F@7}
        mul (8|M0) r28.0<1>:f acc4.0<1;1,0>:f r44.0<1;1,0>:f {F@7}
        mul (8|M0) r29.0<1>:f acc5.0<1;1,0>:f r45.0<1;1,0>:f {F@7}
        mul (8|M0) r30.0<1>:f acc6.0<1;1,0>:f r46.0<1;1,0>:f {F@7}
        mul (8|M0) r31.0<1>:f acc7.0<1;1,0>:f r47.0<1;1,0>:f {F@7}
(W)     send.ugm (1|M0) null r5 r16:16 a0.1 0x2200F704 {ExBSO,A@1,$2}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 512:uw {$2.src}
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r6.0<0;1,0>:d 0:w {A@1}
(W&f0.0) jmpi LOut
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
