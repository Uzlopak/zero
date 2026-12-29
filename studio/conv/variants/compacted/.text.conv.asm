// Depthwise causal convolution with SiLU over QKV; the first `extra` heads (Q and K) are also L2 normalized.
// One group a head of 128 channels; each of its eight threads takes 16 channels (logical SIMD16) of every token.
// x and y are read and written as whole 64-byte lines through scalar pointers. The next token's input loads as soon as
// the current one has moved into the window. All branches are the same in the whole group.
// Arguments: x r4.0-1, w r4.2-3, y r4.4-5, history r4.6-7, step r5.0-1, heads r5.2, extra r5.3, flags r5.4.
// r58/60/62/64 taps, r66/68/70 the three inputs before, r72 the input, r78 the output. r13 x pointer, r15 y pointer.
L0:
(W)     mov (8|M0) r4.0<1>:ud r1.0<1;1,0>:ud
(W)     mov (8|M0) r127.0<1>:ud 0x0:ud
(W)     and (1|M0) r127.2<1>:ud r0.0<0;1,0>:ud 0xFFFFFFC0:ud {I@1}
(W)     send.dc0 (8|M0) r5 r127 null:0 0x0 0x021842FD {A@1,$2}
(W)     mov (8|M0) r21.0<1>:ud r0.0<1;1,0>:ud
(W)     or (1|M0) cr0.0<1>:ud cr0.0<0;1,0>:ud 0x4C0:uw {A@1}
// The thread's first channel is head * 128 + thread * 16: its bytes in x and y (r10.0), w (r10.1) and history (r10.2).
(W)     and (1|M0) r3.0<1>:ud r21.2<0;1,0>:ud 0xFF:ud {A@1}
(W)     shl (1|M0) r3.1<1>:ud r21.1<0;1,0>:ud 3:w
(W)     mov (8|M0) r6.0<1>:uw 0x76543210:uv
(W)     add (1|M0) r3.1<1>:ud r3.1<0;1,0>:ud r3.0<0;1,0>:ud {I@2}
(W)     add (8|M0) r6.8<1>:uw r6.0<1;1,0>:uw 8:w {I@2}
(W)     shl (1|M0) r10.0<1>:ud r3.1<0;1,0>:ud 6:w {I@2}
(W)     shl (1|M0) r10.1<1>:ud r3.1<0;1,0>:ud 8:w
(W)     mul (1|M0) r10.2<1>:d r3.1<0;1,0>:d 192:w
// 64-bit lane addresses of the taps (16 bytes a channel, r40..43) and the history (12 bytes, r44..47).
(W)     add (1|M0) r11.0<1>:ud r4.2<0;1,0>:ud r10.1<0;1,0>:ud {I@2}
(W)     add (1|M0) r12.0<1>:ud r4.6<0;1,0>:ud r10.2<0;1,0>:ud {I@2}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r11.0<0;1,0>:ud r10.1<0;1,0>:ud {I@2}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r12.0<0;1,0>:ud r10.2<0;1,0>:ud {I@2}
(W)     mov (1|M0) r11.1<1>:ud r4.3<0;1,0>:ud
(W)     mov (1|M0) r12.1<1>:ud r4.7<0;1,0>:ud
(W&f0.0) add (1|M0) r11.1<1>:ud r11.1<0;1,0>:ud 1:w {I@2}
(W&f0.1) add (1|M0) r12.1<1>:ud r12.1<0;1,0>:ud 1:w {I@2}
        shl (16|M0) r22.0<1>:ud r6.0<1;1,0>:uw 4:w
        mul (16|M0) r24.0<1>:ud r6.0<1;1,0>:uw 12:uw
        add (16|M0) r26.0<1>:ud r11.0<0;1,0>:ud r22.0<1;1,0>:ud {I@2,Compacted}
        add (16|M0) r28.0<1>:ud r12.0<0;1,0>:ud r24.0<1;1,0>:ud {I@2,Compacted}
        cmp (16|M0) (lt)f0.0 null<1>:ud r26.0<1;1,0>:ud r22.0<1;1,0>:ud {I@2}
        cmp (16|M0) (lt)f1.0 null<1>:ud r28.0<1;1,0>:ud r24.0<1;1,0>:ud {I@2}
        mov (16|M0) r30.0<1>:ud r11.1<0;1,0>:ud
        mov (16|M0) r32.0<1>:ud r12.1<0;1,0>:ud
(f0.0)  add (16|M0) r30.0<1>:ud r30.0<1;1,0>:ud 1:w {I@2}
(f1.0)  add (16|M0) r32.0<1>:ud r32.0<1;1,0>:ud 1:w {I@2}
        mov (8|M0) r40.0<2>:ud r26.0<1;1,0>:ud
        mov (8|M8) r42.0<2>:ud r27.0<1;1,0>:ud
        mov (8|M0) r40.1<2>:ud r30.0<1;1,0>:ud {I@3}
        mov (8|M8) r42.1<2>:ud r31.0<1;1,0>:ud
        mov (8|M0) r44.0<2>:ud r28.0<1;1,0>:ud
        mov (8|M8) r46.0<2>:ud r29.0<1;1,0>:ud
        mov (8|M0) r44.1<2>:ud r32.0<1;1,0>:ud
        mov (8|M8) r46.1<2>:ud r33.0<1;1,0>:ud
        send.ugm (16|M0) r58 r40 null:0 0x0 0x08803580 {A@1,$5}
        send.ugm (16|M0) r66 r44 null:0 0x0 0x08602580 {A@1,$4}
// step.tokens and step.epsilon -> r9.0, r9.1.
(W)     add (1|M0) r8.0<1>:ud r5.0<0;1,0>:ud 4:w {$2.dst}
(W)     mov (1|M0) r8.1<1>:ud r5.1<0;1,0>:ud
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r8.0<0;1,0>:ud 4:w {I@2}
(W&f0.0) add (1|M0) r8.1<1>:ud r8.1<0;1,0>:ud 1:w {I@1}
(W)     send.ugm (1|M0) r9 r8 null:0 0x0 0x02109580 {A@1,$3}
// Pointers into x and y, the stride of a token (r10.3), the barrier's payload (r20), the thread's word in SLM (r3.4).
(W)     add (1|M0) r13.0<1>:ud r4.0<0;1,0>:ud r10.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r15.0<1>:ud r4.4<0;1,0>:ud r10.0<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.0 null<1>:ud r13.0<0;1,0>:ud r10.0<0;1,0>:ud {I@2}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r15.0<0;1,0>:ud r10.0<0;1,0>:ud {I@2}
(W)     mov (1|M0) r13.1<1>:ud r4.1<0;1,0>:ud
(W)     mov (1|M0) r15.1<1>:ud r4.5<0;1,0>:ud
(W&f0.0) add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud 1:w {I@2}
(W&f0.1) add (1|M0) r15.1<1>:ud r15.1<0;1,0>:ud 1:w {I@2}
(W)     shl (1|M0) r10.3<1>:ud r5.2<0;1,0>:ud 9:w
(W)     cmp (1|M0) (lt)f1.1 null<1>:ud r21.1<0;1,0>:ud r5.3<0;1,0>:ud
(W)     mov (8|M0) r20.0<1>:ud 0x0:ud
(W)     mov (2|M0) r20.10<1>:ub r21.11<0;1,0>:ub {I@1}
(W)     shl (1|M0) r3.4<1>:ud r3.0<0;1,0>:ud 2:w
(W)     mov (1|M0) r3.5<1>:ud 0x0:ud
        sync.allwr ($4,$5)
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r9.0<0;1,0>:ud 0:w {$3.dst}
(W&f0.0) jmpi Ldone
(W)     send.ugm (1|M0) r72 r13 null:0 0x0 0x0220D580 {A@1,$9}
Ltoken:
        mul (16|M0) acc0.0<1>:f r72.0<1;1,0>:f r64.0<1;1,0>:f {$9.dst,Compacted}
        mad (16|M0) acc0.0<1>:f acc0.0<1;0>:f r62.0<1;0>:f r70.0<1>:f
        mad (16|M0) acc0.0<1>:f acc0.0<1;0>:f r60.0<1;0>:f r68.0<1>:f
        mad (16|M0) r74.0<1>:f acc0.0<1;0>:f r58.0<1;0>:f r66.0<1>:f
// The window moves on and the next input loads.
(W)     add (1|M0) r9.0<1>:d r9.0<0;1,0>:d -1:w {Compacted}
        mov (16|M0) r66.0<1>:ud r68.0<1;1,0>:ud {F@1}
        mov (16|M0) r68.0<1>:ud r70.0<1;1,0>:ud
        mov (16|M0) r70.0<1>:ud r72.0<1;1,0>:ud
(W)     cmp (1|M0) (ne)f1.0 null<1>:d r9.0<0;1,0>:d 0:w {I@4}
        mul (16|M0) r16.0<1>:f r74.0<1;1,0>:f -1.442695e+00:f {F@1}
        math.exp (16|M0) r18.0<1>:f r16.0<1;1,0>:f {@1,$10}
(W)     add (1|M0) r13.0<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {$9.src,Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r13.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r13.1<1>:ud r13.1<0;1,0>:ud 1:w {I@1}
(W&f1.0) send.ugm (1|M0) r72 r13 null:0 0x0 0x0220D580 {A@1,$9}
        add (16|M0) r18.0<1>:f r18.0<1;1,0>:f 1.0:f {$10.dst,Compacted}
        math.inv (16|M0) r18.0<1>:f r18.0<1;1,0>:f {@1,$11}
        sync.nop null {$8.src,Compacted}
        mul (16|M0) r78.0<1>:f r74.0<1;1,0>:f r18.0<1;1,0>:f {$11.dst,Compacted}
(W&~f1.1) jmpi Lstore
// The 16 squares are summed by pairs. The group's eight sums meet in SLM: tokens use its two halves by turns, so one
// barrier a token is enough. Then epsilon + the eight sums in order.
(W)     mul (16|M0) r22.0<1>:f r78.0<1;1,0>:f r78.0<1;1,0>:f {F@1,Compacted}
(W)     mov (8|M0) r24.0<1>:ud r22.0<2;1,0>:ud {F@1}
(W)     mov (8|M0) r25.0<1>:ud r22.1<2;1,0>:ud
(W)     add (8|M0) r26.0<1>:f r24.0<1;1,0>:f r25.0<1;1,0>:f {I@1,Compacted}
(W)     mov (4|M0) r24.0<1>:ud r26.0<2;1,0>:ud {F@1}
(W)     mov (4|M0) r25.0<1>:ud r26.1<2;1,0>:ud
(W)     add (4|M0) r27.0<1>:f r24.0<1;1,0>:f r25.0<1;1,0>:f {I@1}
(W)     add (1|M0) r28.0<1>:f r27.0<0;1,0>:f r27.1<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r28.1<1>:f r27.2<0;1,0>:f r27.3<0;1,0>:f {F@2}
(W)     add (1|M0) r29.0<1>:f r28.0<0;1,0>:f r28.1<0;1,0>:f {F@1,Compacted}
(W)     or (1|M0) r30.0<1>:ud r3.4<0;1,0>:ud r3.5<0;1,0>:ud
(W)     send.slm (1|M0) null r30 r29:1 0x0 0x02008504 {A@1,$6}
        sync.nop null {$6.src,Compacted}
(W)     send.slm (1|M0) r31 r21 null:0 0x0 0x0210001F {$12}
(W)     mov (8|M0) null<1>:ud r31.0<1;1,0>:ud {$12.dst}
(W)     send.gtwy (1|M0) null r20 null:0 0x0 0x02000004 {A@1,$7}
(W)     sync.bar null
(W)     mov (1|M0) r34.0<1>:ud r3.5<0;1,0>:ud
(W)     send.slm (1|M0) r7 r34 null:0 0x0 0x0210C500 {A@1,$13}
(W)     xor (1|M0) r3.5<1>:ud r3.5<0;1,0>:ud 32:w
(W)     add (1|M0) r35.0<1>:f r9.1<0;1,0>:f r7.0<0;1,0>:f {$13.dst,Compacted}
(W)     add (1|M0) r35.0<1>:f r35.0<0;1,0>:f r7.1<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r35.0<1>:f r35.0<0;1,0>:f r7.2<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r35.0<1>:f r35.0<0;1,0>:f r7.3<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r35.0<1>:f r35.0<0;1,0>:f r7.4<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r35.0<1>:f r35.0<0;1,0>:f r7.5<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r35.0<1>:f r35.0<0;1,0>:f r7.6<0;1,0>:f {F@1,Compacted}
(W)     add (1|M0) r35.0<1>:f r35.0<0;1,0>:f r7.7<0;1,0>:f {F@1,Compacted}
(W)     math.rsqt (1|M0) r36.0<1>:f r35.0<0;1,0>:f {@1,$14}
        mul (16|M0) r78.0<1>:f r78.0<1;1,0>:f r36.0<0;1,0>:f {$14.dst,Compacted}
Lstore:
(W)     send.ugm (1|M0) null r15 r78:2 0x0 0x0200D584 {A@1,$8}
(W)     add (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud r10.3<0;1,0>:ud {$8.src,Compacted}
(W)     cmp (1|M0) (lt)f0.1 null<1>:ud r15.0<0;1,0>:ud r10.3<0;1,0>:ud {I@1}
(W&f0.1) add (1|M0) r15.1<1>:ud r15.1<0;1,0>:ud 1:w {I@1}
(W&f1.0) jmpi Ltoken
// The new history, unless flags bit 1 leaves it to conv_commit.
(W)     and (1|M0) r3.2<1>:ud r5.4<0;1,0>:ud 2:w
(W)     cmp (1|M0) (ne)f0.0 null<1>:ud r3.2<0;1,0>:ud 0:w {I@1}
(W&f0.0) jmpi Ldone
        send.ugm (16|M0) null r44 r66:6 0x0 0x08002584 {A@1,$15}
Ldone:
(W)     mov (8|M0) r127.0<1>:ud r21.0<1;1,0>:ud
(W)     send.gtwy (1|M0) null r127 null:0 0x0 0x02000010 {EOT,A@1}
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
        illegal
        illegal
