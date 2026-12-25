// y[token][row] = W x, Q8_0 weights and INT16 activations, two threads a group with 16 rows each and up to 64 tokens.
// Lane l is row l of eight. Weights: per 16 rows and 32 columns 16 scales, then dword e * 8 + l = columns 4e..4e+3 of row l,
// rows 0-7 before 8-15. Activations: per 8 tokens and 32 columns the high then the low bytes of tokens 0-3, then of tokens 4-7.
// Threads 2n and 2n + 1 share the activations: the even one loads tokens 0-3, the odd one 4-7, and dpasw takes the other four
// from the neighbour. No jump may go different ways in a pair: all depend on m, k and the token block only.
// Grid (p, n / 32, passes) for p token blocks a pass (argument r2.1): token block = z p + x. A group re-reads all activations of its
// token block, so a pass takes only as many blocks as keep theirs in the L2 while every output block goes by.
// r6..37 products, r38..53 weights, r54..55 their scales, r56..63 the tokens' scales, r64..127 activations (8 registers a
// tile of 8 tokens), r128..255 sums (token t: r128+t for rows 0-7, r192+t for rows 8-15).
// $0..7 activations, $8 token scales, $9 weight scales, $10 weights, $11..14 products, $15 prefetch.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {A@1}
        sync.nop                             null                             {$0.dst}
// r3: thread, 16-row block, k / 32, first token, m rounded up to 16, live tiles
(W)     mov (1|M0) r5.7<1>:ud r0.0<0;1,0>:ud
(W)     and (1|M0) r3.0<1>:ud r0.2<0;1,0>:ud 0xFF:ud
(W)     shl (1|M0) r3.1<1>:ud r0.6<0;1,0>:ud 1:w
(W)     add (1|M0) r3.1<1>:ud r3.1<0;1,0>:ud r3.0<0;1,0>:ud {A@1}
(W)     shr (1|M0) r3.2<1>:ud r1.7<0;1,0>:ud 5:w
(W)     mul (1|M0) r3.3<1>:ud r0.7<0;1,0>:ud r2.2<0;1,0>:uw
(W)     add (1|M0) r3.3<1>:ud r3.3<0;1,0>:ud r0.1<0;1,0>:ud {A@1}
(W)     shl (1|M0) r3.3<1>:ud r3.3<0;1,0>:ud 6:w {A@1}
// the last pass may have fewer blocks than the grid: nothing to do past the tokens
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r3.3<0;1,0>:ud r1.6<0;1,0>:ud {A@1}
(W&f0.0) jmpi LEnd
(W)     add (1|M0) r3.4<1>:ud r1.6<0;1,0>:ud 15:uw
(W)     and (1|M0) r3.4<1>:ud r3.4<0;1,0>:ud 0xFFFFFFF0:ud {A@1}
(W)     mov (1|M0) a0.0<1>:ud r2.3<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.1<1>:ud r2.4<0;1,0>:ud {A@1}
(W)     mov (1|M0) a0.2<1>:ud r2.5<0;1,0>:ud {A@1}
// r4.1 the first output's offset, r4.2 bytes a token, r4.3 live tokens
(W)     mul (1|M0) r4.1<1>:ud r3.3<0;1,0>:ud r2.0<0;1,0>:uw {A@1}
(W)     shl (1|M0) r4.4<1>:ud r3.1<0;1,0>:ud 4:w {A@1}
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud r4.4<0;1,0>:ud {A@1}
(W)     shl (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) r4.1<1>:ud r4.1<0;1,0>:ud r2.2<0;1,0>:ud {A@1}
(W)     shl (1|M0) r4.2<1>:ud r2.0<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) r4.3<1>:d r1.6<0;1,0>:d -r3.3<0;1,0>:d {A@1}
(W)     sel (1|M0) (lt)f0.0 r4.3<1>:ud r4.3<0;1,0>:ud 64:uw {A@1}
(W)     add (1|M0) r3.5<1>:ud r4.3<0;1,0>:ud 7:uw {A@1}
(W)     shr (1|M0) r3.5<1>:ud r3.5<0;1,0>:ud 3:w {A@1}
// r1.0 token scales, r1.1 bytes from tile to tile, r1.2 activations of tile 0, r1.3 bytes of a step's token scales,
// r1.4 bytes of the live tiles, r1.5 steps left; r5.0 weights
(W)     shl (1|M0) r1.0<1>:ud r3.3<0;1,0>:ud 2:w {A@1}
(W)     shl (1|M0) r1.1<1>:ud r3.2<0;1,0>:ud 9:w {A@1}
(W)     shr (1|M0) r4.4<1>:ud r3.3<0;1,0>:ud 3:w {A@1}
(W)     mul (1|M0) r1.2<1>:ud r1.1<0;1,0>:ud r4.8<0;1,0>:uw {A@1}
(W)     mul (1|M0) r4.5<1>:ud r3.4<0;1,0>:ud r3.4<0;1,0>:uw {A@1}
(W)     shl (1|M0) r4.5<1>:ud r4.5<0;1,0>:ud 3:w {A@1}
(W)     add (1|M0) r1.2<1>:ud r1.2<0;1,0>:ud r4.5<0;1,0>:ud {A@1}
(W)     and (1|M0) r4.6<1>:ud r3.0<0;1,0>:ud 1:uw {A@1}
(W)     shl (1|M0) r4.6<1>:ud r4.6<0;1,0>:ud 8:w {A@1}
(W)     add (1|M0) r1.2<1>:ud r1.2<0;1,0>:ud r4.6<0;1,0>:ud {A@1}
(W)     shl (1|M0) r1.3<1>:ud r3.4<0;1,0>:ud 2:w {A@1}
(W)     mul (1|M0) r1.4<1>:ud r1.1<0;1,0>:ud r3.10<0;1,0>:uw {A@1}
(W)     mov (1|M0) r1.5<1>:ud r3.2<0;1,0>:ud {A@1}
(W)     mul (1|M0) r5.0<1>:ud r3.1<0;1,0>:ud r3.4<0;1,0>:uw {A@1}
(W)     mul (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 576:uw {A@1}
// sums = 0
(W)     mov (1|M0) a0.8<1>:uw 4096:uw {A@1}
LZero:
(W)     mov (16|M0) r[a0.8]<1>:ud 0x0:ud {A@1}
(W)     mov (16|M0) r[a0.8,64]<1>:ud 0x0:ud
(W)     mov (16|M0) r[a0.8,128]<1>:ud 0x0:ud
(W)     mov (16|M0) r[a0.8,192]<1>:ud 0x0:ud
(W)     add (1|M0) a0.8<1>:uw a0.8<0;1,0>:uw 256:uw {A@1}
(W)     cmp (1|M0) (lt)f0.0 null<1>:uw a0.8<0;1,0>:uw 8192:uw {A@1}
(W&f0.0) jmpi LZero
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r1.5<0;1,0>:ud 0:uw {A@1}
(W&f0.0) jmpi LStore
// the weights of steps 1..8, as far as there are any
(W)     add (1|M0) r8.0<1>:ud r1.5<0;1,0>:ud -1:w {A@1}
(W)     sel (1|M0) (lt)f0.0 r8.0<1>:ud r8.0<0;1,0>:ud 8:uw {A@1}
(W)     mov (1|M0) r6.0<1>:ud r5.0<0;1,0>:ud {A@1}
LFirst:
(W)     cmp (1|M0) (eq)f0.0 null<1>:ud r8.0<0;1,0>:ud 0:uw {A@1}
(W&f0.0) jmpi LFirstDone
(W)     add (1|M0) r6.0<1>:ud r6.0<0;1,0>:ud 576:uw {$14.src}
        sync.nop null {$15.src}
(W)     add (1|M0) r7.0<1>:ud r6.0<0;1,0>:ud 64:uw {A@1}
(W)     send.ugm (1|M0) null r6 null:0 a0.1 0x2204D500 {ExBSO,A@1,$14}
(W)     send.ugm (1|M0) null r7 null:0 a0.1 0x2204F700 {ExBSO,A@1,$15}
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud -1:w
(W)     jmpi LFirst
LFirstDone:
// step 0
(W)     add (1|M0) r4.0<1>:ud r5.0<0;1,0>:ud 64:uw {A@1}
(W)     send.ugm (1|M0) r38 r4 null:0 a0.1 0x2300F700 {ExBSO,A@1,$10}
(W)     send.ugm (1|M0) r54 r5 null:0 a0.1 0x2220D500 {ExBSO,A@1,$9}
(W)     send.ugm (1|M0) r56 r1 null:0 a0.0 0x2280F500 {ExBSO,A@1,$8}
(W)     mov (1|M0) r2.0<1>:ud r1.2<0;1,0>:ud {A@1}
(W)     send.ugm (1|M0) r64 r2 null:0 a0.0 0x2280F500 {ExBSO,A@1,$0}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r3.5<0;1,0>:ud 1:uw
(W)     mov (1|M0) r8.0<1>:ud r3.5<0;1,0>:ud
(W)     add (1|M0) r3.0<1>:ud r2.0<0;1,0>:ud r1.1<0;1,0>:ud {A@1}
(W&f0.0) send.ugm (1|M0) r72 r3 null:0 a0.0 0x2280F500 {ExBSO,A@1,$1}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r8.0<0;1,0>:ud 2:uw {A@1}
(W)     add (1|M0) r2.0<1>:ud r3.0<0;1,0>:ud r1.1<0;1,0>:ud {$0.src}
(W&f0.0) send.ugm (1|M0) r80 r2 null:0 a0.0 0x2280F500 {ExBSO,A@1,$2}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r8.0<0;1,0>:ud 3:uw {A@1}
(W)     add (1|M0) r3.0<1>:ud r2.0<0;1,0>:ud r1.1<0;1,0>:ud {$1.src}
(W&f0.0) send.ugm (1|M0) r88 r3 null:0 a0.0 0x2280F500 {ExBSO,A@1,$3}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r8.0<0;1,0>:ud 4:uw {A@1}
(W)     add (1|M0) r2.0<1>:ud r3.0<0;1,0>:ud r1.1<0;1,0>:ud {$2.src}
(W&f0.0) send.ugm (1|M0) r96 r2 null:0 a0.0 0x2280F500 {ExBSO,A@1,$4}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r8.0<0;1,0>:ud 5:uw {A@1}
(W)     add (1|M0) r3.0<1>:ud r2.0<0;1,0>:ud r1.1<0;1,0>:ud {$3.src}
(W&f0.0) send.ugm (1|M0) r104 r3 null:0 a0.0 0x2280F500 {ExBSO,A@1,$5}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r8.0<0;1,0>:ud 6:uw {A@1}
(W)     add (1|M0) r2.0<1>:ud r3.0<0;1,0>:ud r1.1<0;1,0>:ud {$4.src}
(W&f0.0) send.ugm (1|M0) r112 r2 null:0 a0.0 0x2280F500 {ExBSO,A@1,$6}
(W)     cmp (1|M0) (gt)f0.0 null<1>:ud r8.0<0;1,0>:ud 7:uw {A@1}
(W)     add (1|M0) r3.0<1>:ud r2.0<0;1,0>:ud r1.1<0;1,0>:ud {$5.src}
(W&f0.0) send.ugm (1|M0) r120 r3 null:0 a0.0 0x2280F500 {ExBSO,A@1,$7}
        sync.allrd null
// f0.0, f0.1, f1.0: bits 2, 1, 0 of the last live tile's number
(W)     add (1|M0) r8.0<1>:ud r8.0<0;1,0>:ud -1:w {A@1}
(W)     and (1|M0) (ne)f0.0 null<1>:ud r8.0<0;1,0>:ud 4:ud {A@1}
(W)     and (1|M0) (ne)f0.1 null<1>:ud r8.0<0;1,0>:ud 2:ud {A@1}
(W)     and (1|M0) (ne)f1.0 null<1>:ud r8.0<0;1,0>:ud 1:ud {A@1}
// the addresses of step 1
(W)     add (1|M0) r1.0<1>:ud r1.0<0;1,0>:ud r1.3<0;1,0>:ud {A@1}
(W)     add (1|M0) r1.2<1>:ud r1.2<0;1,0>:ud 512:uw {A@1}
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 576:uw {A@1}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 576:uw {A@1}

// A step: 32 columns. The live tiles from the last to tile 0; each asks for its next activations once the products that read
// the old ones are there. f1.1: there is a next step, whose addresses r1, r2, r4 and r5 hold.
LStep:
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.5<0;1,0>:ud 1:uw {A@1}
(W)     add (1|M0) r2.0<1>:ud r1.2<0;1,0>:ud r1.4<0;1,0>:ud {$0.src}
(W)     add (1|M0) r3.0<1>:ud r1.2<0;1,0>:ud r1.4<0;1,0>:ud {$1.src}
(W&~f0.0) jmpi LUpTo3
(W&~f0.1) jmpi LUpTo5
(W&~f1.0) jmpi LStart6
        sync.nop null {$7.dst}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r6:d null:d r38:b r120.0:b {$11}
        dpasw.8x8 (8|M0) r14:d null:d r38:b r124.0:ub {$12}
        dpasw.8x8 (8|M0) r22:d null:d r46:b r120.0:b {$13}
        dpasw.8x8 (8|M0) r30:d null:d r46:b r124.0:ub {$14}
        sync.nop null {$9.dst}
LTile7:
        sync.nop null {$11.dst}
        mad (8|M0) r14.0<1>:d r14.0<1;0>:d r6.0<1;0>:d 256:w {$12.dst}
        mad (8|M0) r15.0<1>:d r15.0<1;0>:d r7.0<1;0>:d 256:w
        mad (8|M0) r16.0<1>:d r16.0<1;0>:d r8.0<1;0>:d 256:w
        mad (8|M0) r17.0<1>:d r17.0<1;0>:d r9.0<1;0>:d 256:w
        mad (8|M0) r18.0<1>:d r18.0<1;0>:d r10.0<1;0>:d 256:w
        mad (8|M0) r19.0<1>:d r19.0<1;0>:d r11.0<1;0>:d 256:w
        mad (8|M0) r20.0<1>:d r20.0<1;0>:d r12.0<1;0>:d 256:w
        mad (8|M0) r21.0<1>:d r21.0<1;0>:d r13.0<1;0>:d 256:w
        mov (8|M0) r14.0<1>:f r14.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r15.0<1>:f r15.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r16.0<1>:f r16.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r17.0<1>:f r17.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r18.0<1>:f r18.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r19.0<1>:f r19.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r20.0<1>:f r20.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r21.0<1>:f r21.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r54.0<1;1,0>:f r14.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc1.0<1>:f r54.0<1;1,0>:f r15.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc2.0<1>:f r54.0<1;1,0>:f r16.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc3.0<1>:f r54.0<1;1,0>:f r17.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc4.0<1>:f r54.0<1;1,0>:f r18.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc5.0<1>:f r54.0<1;1,0>:f r19.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc6.0<1>:f r54.0<1;1,0>:f r20.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc7.0<1>:f r54.0<1;1,0>:f r21.0<1;1,0>:f {Compacted,F@7}
        mad (8|M0) r184.0<1>:f r184.0<1;0>:f acc0.0<1;0>:f r63.0<0>:f {Compacted,$8.dst}
        mad (8|M0) r185.0<1>:f r185.0<1;0>:f acc1.0<1;0>:f r63.1<0>:f {Compacted}
        mad (8|M0) r186.0<1>:f r186.0<1;0>:f acc2.0<1;0>:f r63.2<0>:f {Compacted}
        mad (8|M0) r187.0<1>:f r187.0<1;0>:f acc3.0<1;0>:f r63.3<0>:f {Compacted}
        mad (8|M0) r188.0<1>:f r188.0<1;0>:f acc4.0<1;0>:f r63.4<0>:f {Compacted}
        mad (8|M0) r189.0<1>:f r189.0<1;0>:f acc5.0<1;0>:f r63.5<0>:f {Compacted}
        mad (8|M0) r190.0<1>:f r190.0<1;0>:f acc6.0<1;0>:f r63.6<0>:f {Compacted}
        mad (8|M0) r191.0<1>:f r191.0<1;0>:f acc7.0<1;0>:f r63.7<0>:f {Compacted}
        sync.nop null {$6.dst}
        dpasw.8x8 (8|M0) r6:d null:d r38:b r112.0:b {$11}
        dpasw.8x8 (8|M0) r14:d null:d r38:b r116.0:ub {$12}
(W)     add (1|M0) r3.0<1>:d r2.0<0;1,0>:d -r1.1<0;1,0>:d
        sync.nop null {$13.dst}
        sync.nop null {$14.dst}
(W&f1.1) send.ugm (1|M0) r120 r3 null:0 a0.0 0x2280F500 {ExBSO,A@1,$7}
        mad (8|M0) r30.0<1>:d r30.0<1;0>:d r22.0<1;0>:d 256:w
        mad (8|M0) r31.0<1>:d r31.0<1;0>:d r23.0<1;0>:d 256:w
        mad (8|M0) r32.0<1>:d r32.0<1;0>:d r24.0<1;0>:d 256:w
        mad (8|M0) r33.0<1>:d r33.0<1;0>:d r25.0<1;0>:d 256:w
        mad (8|M0) r34.0<1>:d r34.0<1;0>:d r26.0<1;0>:d 256:w
        mad (8|M0) r35.0<1>:d r35.0<1;0>:d r27.0<1;0>:d 256:w
        mad (8|M0) r36.0<1>:d r36.0<1;0>:d r28.0<1;0>:d 256:w
        mad (8|M0) r37.0<1>:d r37.0<1;0>:d r29.0<1;0>:d 256:w
        mov (8|M0) r30.0<1>:f r30.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r31.0<1>:f r31.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r32.0<1>:f r32.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r33.0<1>:f r33.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r34.0<1>:f r34.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r35.0<1>:f r35.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r36.0<1>:f r36.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r37.0<1>:f r37.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r55.0<1;1,0>:f r30.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r31.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r32.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r33.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc4.0<1>:f r55.0<1;1,0>:f r34.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc5.0<1>:f r55.0<1;1,0>:f r35.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc6.0<1>:f r55.0<1;1,0>:f r36.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc7.0<1>:f r55.0<1;1,0>:f r37.0<1;1,0>:f {Compacted,F@7}
        mad (8|M0) r248.0<1>:f r248.0<1;0>:f acc0.0<1;0>:f r63.0<0>:f {Compacted}
        mad (8|M0) r249.0<1>:f r249.0<1;0>:f acc1.0<1;0>:f r63.1<0>:f {Compacted}
        mad (8|M0) r250.0<1>:f r250.0<1;0>:f acc2.0<1;0>:f r63.2<0>:f {Compacted}
        mad (8|M0) r251.0<1>:f r251.0<1;0>:f acc3.0<1;0>:f r63.3<0>:f {Compacted}
        mad (8|M0) r252.0<1>:f r252.0<1;0>:f acc4.0<1;0>:f r63.4<0>:f {Compacted}
        mad (8|M0) r253.0<1>:f r253.0<1;0>:f acc5.0<1;0>:f r63.5<0>:f {Compacted}
        mad (8|M0) r254.0<1>:f r254.0<1;0>:f acc6.0<1;0>:f r63.6<0>:f {Compacted}
        mad (8|M0) r255.0<1>:f r255.0<1;0>:f acc7.0<1;0>:f r63.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r22:d null:d r46:b r112.0:b {$13}
        dpasw.8x8 (8|M0) r30:d null:d r46:b r116.0:ub {$14}
LTile6:
        sync.nop null {$11.dst}
        mad (8|M0) r14.0<1>:d r14.0<1;0>:d r6.0<1;0>:d 256:w {$12.dst}
        mad (8|M0) r15.0<1>:d r15.0<1;0>:d r7.0<1;0>:d 256:w
        mad (8|M0) r16.0<1>:d r16.0<1;0>:d r8.0<1;0>:d 256:w
        mad (8|M0) r17.0<1>:d r17.0<1;0>:d r9.0<1;0>:d 256:w
        mad (8|M0) r18.0<1>:d r18.0<1;0>:d r10.0<1;0>:d 256:w
        mad (8|M0) r19.0<1>:d r19.0<1;0>:d r11.0<1;0>:d 256:w
        mad (8|M0) r20.0<1>:d r20.0<1;0>:d r12.0<1;0>:d 256:w
        mad (8|M0) r21.0<1>:d r21.0<1;0>:d r13.0<1;0>:d 256:w
        mov (8|M0) r14.0<1>:f r14.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r15.0<1>:f r15.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r16.0<1>:f r16.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r17.0<1>:f r17.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r18.0<1>:f r18.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r19.0<1>:f r19.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r20.0<1>:f r20.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r21.0<1>:f r21.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r54.0<1;1,0>:f r14.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc1.0<1>:f r54.0<1;1,0>:f r15.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc2.0<1>:f r54.0<1;1,0>:f r16.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc3.0<1>:f r54.0<1;1,0>:f r17.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc4.0<1>:f r54.0<1;1,0>:f r18.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc5.0<1>:f r54.0<1;1,0>:f r19.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc6.0<1>:f r54.0<1;1,0>:f r20.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc7.0<1>:f r54.0<1;1,0>:f r21.0<1;1,0>:f {Compacted,F@7}
        mad (8|M0) r176.0<1>:f r176.0<1;0>:f acc0.0<1;0>:f r62.0<0>:f {Compacted,$8.dst}
        mad (8|M0) r177.0<1>:f r177.0<1;0>:f acc1.0<1;0>:f r62.1<0>:f {Compacted}
        mad (8|M0) r178.0<1>:f r178.0<1;0>:f acc2.0<1;0>:f r62.2<0>:f {Compacted}
        mad (8|M0) r179.0<1>:f r179.0<1;0>:f acc3.0<1;0>:f r62.3<0>:f {Compacted}
        mad (8|M0) r180.0<1>:f r180.0<1;0>:f acc4.0<1;0>:f r62.4<0>:f {Compacted}
        mad (8|M0) r181.0<1>:f r181.0<1;0>:f acc5.0<1;0>:f r62.5<0>:f {Compacted}
        mad (8|M0) r182.0<1>:f r182.0<1;0>:f acc6.0<1;0>:f r62.6<0>:f {Compacted}
        mad (8|M0) r183.0<1>:f r183.0<1;0>:f acc7.0<1;0>:f r62.7<0>:f {Compacted}
        sync.nop null {$5.dst}
        dpasw.8x8 (8|M0) r6:d null:d r38:b r104.0:b {$11}
        dpasw.8x8 (8|M0) r14:d null:d r38:b r108.0:ub {$12}
(W)     add (1|M0) r2.0<1>:d r3.0<0;1,0>:d -r1.1<0;1,0>:d
        sync.nop null {$13.dst}
        sync.nop null {$14.dst}
(W&f1.1) send.ugm (1|M0) r112 r2 null:0 a0.0 0x2280F500 {ExBSO,A@1,$6}
        mad (8|M0) r30.0<1>:d r30.0<1;0>:d r22.0<1;0>:d 256:w
        mad (8|M0) r31.0<1>:d r31.0<1;0>:d r23.0<1;0>:d 256:w
        mad (8|M0) r32.0<1>:d r32.0<1;0>:d r24.0<1;0>:d 256:w
        mad (8|M0) r33.0<1>:d r33.0<1;0>:d r25.0<1;0>:d 256:w
        mad (8|M0) r34.0<1>:d r34.0<1;0>:d r26.0<1;0>:d 256:w
        mad (8|M0) r35.0<1>:d r35.0<1;0>:d r27.0<1;0>:d 256:w
        mad (8|M0) r36.0<1>:d r36.0<1;0>:d r28.0<1;0>:d 256:w
        mad (8|M0) r37.0<1>:d r37.0<1;0>:d r29.0<1;0>:d 256:w
        mov (8|M0) r30.0<1>:f r30.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r31.0<1>:f r31.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r32.0<1>:f r32.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r33.0<1>:f r33.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r34.0<1>:f r34.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r35.0<1>:f r35.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r36.0<1>:f r36.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r37.0<1>:f r37.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r55.0<1;1,0>:f r30.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r31.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r32.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r33.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc4.0<1>:f r55.0<1;1,0>:f r34.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc5.0<1>:f r55.0<1;1,0>:f r35.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc6.0<1>:f r55.0<1;1,0>:f r36.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc7.0<1>:f r55.0<1;1,0>:f r37.0<1;1,0>:f {Compacted,F@7}
        mad (8|M0) r240.0<1>:f r240.0<1;0>:f acc0.0<1;0>:f r62.0<0>:f {Compacted}
        mad (8|M0) r241.0<1>:f r241.0<1;0>:f acc1.0<1;0>:f r62.1<0>:f {Compacted}
        mad (8|M0) r242.0<1>:f r242.0<1;0>:f acc2.0<1;0>:f r62.2<0>:f {Compacted}
        mad (8|M0) r243.0<1>:f r243.0<1;0>:f acc3.0<1;0>:f r62.3<0>:f {Compacted}
        mad (8|M0) r244.0<1>:f r244.0<1;0>:f acc4.0<1;0>:f r62.4<0>:f {Compacted}
        mad (8|M0) r245.0<1>:f r245.0<1;0>:f acc5.0<1;0>:f r62.5<0>:f {Compacted}
        mad (8|M0) r246.0<1>:f r246.0<1;0>:f acc6.0<1;0>:f r62.6<0>:f {Compacted}
        mad (8|M0) r247.0<1>:f r247.0<1;0>:f acc7.0<1;0>:f r62.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r22:d null:d r46:b r104.0:b {$13}
        dpasw.8x8 (8|M0) r30:d null:d r46:b r108.0:ub {$14}
LTile5:
        sync.nop null {$11.dst}
        mad (8|M0) r14.0<1>:d r14.0<1;0>:d r6.0<1;0>:d 256:w {$12.dst}
        mad (8|M0) r15.0<1>:d r15.0<1;0>:d r7.0<1;0>:d 256:w
        mad (8|M0) r16.0<1>:d r16.0<1;0>:d r8.0<1;0>:d 256:w
        mad (8|M0) r17.0<1>:d r17.0<1;0>:d r9.0<1;0>:d 256:w
        mad (8|M0) r18.0<1>:d r18.0<1;0>:d r10.0<1;0>:d 256:w
        mad (8|M0) r19.0<1>:d r19.0<1;0>:d r11.0<1;0>:d 256:w
        mad (8|M0) r20.0<1>:d r20.0<1;0>:d r12.0<1;0>:d 256:w
        mad (8|M0) r21.0<1>:d r21.0<1;0>:d r13.0<1;0>:d 256:w
        mov (8|M0) r14.0<1>:f r14.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r15.0<1>:f r15.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r16.0<1>:f r16.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r17.0<1>:f r17.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r18.0<1>:f r18.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r19.0<1>:f r19.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r20.0<1>:f r20.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r21.0<1>:f r21.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r54.0<1;1,0>:f r14.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc1.0<1>:f r54.0<1;1,0>:f r15.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc2.0<1>:f r54.0<1;1,0>:f r16.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc3.0<1>:f r54.0<1;1,0>:f r17.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc4.0<1>:f r54.0<1;1,0>:f r18.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc5.0<1>:f r54.0<1;1,0>:f r19.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc6.0<1>:f r54.0<1;1,0>:f r20.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc7.0<1>:f r54.0<1;1,0>:f r21.0<1;1,0>:f {Compacted,F@7}
        mad (8|M0) r168.0<1>:f r168.0<1;0>:f acc0.0<1;0>:f r61.0<0>:f {Compacted,$8.dst}
        mad (8|M0) r169.0<1>:f r169.0<1;0>:f acc1.0<1;0>:f r61.1<0>:f {Compacted}
        mad (8|M0) r170.0<1>:f r170.0<1;0>:f acc2.0<1;0>:f r61.2<0>:f {Compacted}
        mad (8|M0) r171.0<1>:f r171.0<1;0>:f acc3.0<1;0>:f r61.3<0>:f {Compacted}
        mad (8|M0) r172.0<1>:f r172.0<1;0>:f acc4.0<1;0>:f r61.4<0>:f {Compacted}
        mad (8|M0) r173.0<1>:f r173.0<1;0>:f acc5.0<1;0>:f r61.5<0>:f {Compacted}
        mad (8|M0) r174.0<1>:f r174.0<1;0>:f acc6.0<1;0>:f r61.6<0>:f {Compacted}
        mad (8|M0) r175.0<1>:f r175.0<1;0>:f acc7.0<1;0>:f r61.7<0>:f {Compacted}
        sync.nop null {$4.dst}
        dpasw.8x8 (8|M0) r6:d null:d r38:b r96.0:b {$11}
        dpasw.8x8 (8|M0) r14:d null:d r38:b r100.0:ub {$12}
(W)     add (1|M0) r3.0<1>:d r2.0<0;1,0>:d -r1.1<0;1,0>:d {$7.src}
        sync.nop null {$13.dst}
        sync.nop null {$14.dst}
(W&f1.1) send.ugm (1|M0) r104 r3 null:0 a0.0 0x2280F500 {ExBSO,A@1,$5}
        mad (8|M0) r30.0<1>:d r30.0<1;0>:d r22.0<1;0>:d 256:w
        mad (8|M0) r31.0<1>:d r31.0<1;0>:d r23.0<1;0>:d 256:w
        mad (8|M0) r32.0<1>:d r32.0<1;0>:d r24.0<1;0>:d 256:w
        mad (8|M0) r33.0<1>:d r33.0<1;0>:d r25.0<1;0>:d 256:w
        mad (8|M0) r34.0<1>:d r34.0<1;0>:d r26.0<1;0>:d 256:w
        mad (8|M0) r35.0<1>:d r35.0<1;0>:d r27.0<1;0>:d 256:w
        mad (8|M0) r36.0<1>:d r36.0<1;0>:d r28.0<1;0>:d 256:w
        mad (8|M0) r37.0<1>:d r37.0<1;0>:d r29.0<1;0>:d 256:w
        mov (8|M0) r30.0<1>:f r30.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r31.0<1>:f r31.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r32.0<1>:f r32.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r33.0<1>:f r33.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r34.0<1>:f r34.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r35.0<1>:f r35.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r36.0<1>:f r36.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r37.0<1>:f r37.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r55.0<1;1,0>:f r30.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r31.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r32.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r33.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc4.0<1>:f r55.0<1;1,0>:f r34.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc5.0<1>:f r55.0<1;1,0>:f r35.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc6.0<1>:f r55.0<1;1,0>:f r36.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc7.0<1>:f r55.0<1;1,0>:f r37.0<1;1,0>:f {Compacted,F@7}
        mad (8|M0) r232.0<1>:f r232.0<1;0>:f acc0.0<1;0>:f r61.0<0>:f {Compacted}
        mad (8|M0) r233.0<1>:f r233.0<1;0>:f acc1.0<1;0>:f r61.1<0>:f {Compacted}
        mad (8|M0) r234.0<1>:f r234.0<1;0>:f acc2.0<1;0>:f r61.2<0>:f {Compacted}
        mad (8|M0) r235.0<1>:f r235.0<1;0>:f acc3.0<1;0>:f r61.3<0>:f {Compacted}
        mad (8|M0) r236.0<1>:f r236.0<1;0>:f acc4.0<1;0>:f r61.4<0>:f {Compacted}
        mad (8|M0) r237.0<1>:f r237.0<1;0>:f acc5.0<1;0>:f r61.5<0>:f {Compacted}
        mad (8|M0) r238.0<1>:f r238.0<1;0>:f acc6.0<1;0>:f r61.6<0>:f {Compacted}
        mad (8|M0) r239.0<1>:f r239.0<1;0>:f acc7.0<1;0>:f r61.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r22:d null:d r46:b r96.0:b {$13}
        dpasw.8x8 (8|M0) r30:d null:d r46:b r100.0:ub {$14}
LTile4:
        sync.nop null {$11.dst}
        mad (8|M0) r14.0<1>:d r14.0<1;0>:d r6.0<1;0>:d 256:w {$12.dst}
        mad (8|M0) r15.0<1>:d r15.0<1;0>:d r7.0<1;0>:d 256:w
        mad (8|M0) r16.0<1>:d r16.0<1;0>:d r8.0<1;0>:d 256:w
        mad (8|M0) r17.0<1>:d r17.0<1;0>:d r9.0<1;0>:d 256:w
        mad (8|M0) r18.0<1>:d r18.0<1;0>:d r10.0<1;0>:d 256:w
        mad (8|M0) r19.0<1>:d r19.0<1;0>:d r11.0<1;0>:d 256:w
        mad (8|M0) r20.0<1>:d r20.0<1;0>:d r12.0<1;0>:d 256:w
        mad (8|M0) r21.0<1>:d r21.0<1;0>:d r13.0<1;0>:d 256:w
        mov (8|M0) r14.0<1>:f r14.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r15.0<1>:f r15.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r16.0<1>:f r16.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r17.0<1>:f r17.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r18.0<1>:f r18.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r19.0<1>:f r19.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r20.0<1>:f r20.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r21.0<1>:f r21.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r54.0<1;1,0>:f r14.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc1.0<1>:f r54.0<1;1,0>:f r15.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc2.0<1>:f r54.0<1;1,0>:f r16.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc3.0<1>:f r54.0<1;1,0>:f r17.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc4.0<1>:f r54.0<1;1,0>:f r18.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc5.0<1>:f r54.0<1;1,0>:f r19.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc6.0<1>:f r54.0<1;1,0>:f r20.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc7.0<1>:f r54.0<1;1,0>:f r21.0<1;1,0>:f {Compacted,F@7}
        mad (8|M0) r160.0<1>:f r160.0<1;0>:f acc0.0<1;0>:f r60.0<0>:f {Compacted,$8.dst}
        mad (8|M0) r161.0<1>:f r161.0<1;0>:f acc1.0<1;0>:f r60.1<0>:f {Compacted}
        mad (8|M0) r162.0<1>:f r162.0<1;0>:f acc2.0<1;0>:f r60.2<0>:f {Compacted}
        mad (8|M0) r163.0<1>:f r163.0<1;0>:f acc3.0<1;0>:f r60.3<0>:f {Compacted}
        mad (8|M0) r164.0<1>:f r164.0<1;0>:f acc4.0<1;0>:f r60.4<0>:f {Compacted}
        mad (8|M0) r165.0<1>:f r165.0<1;0>:f acc5.0<1;0>:f r60.5<0>:f {Compacted}
        mad (8|M0) r166.0<1>:f r166.0<1;0>:f acc6.0<1;0>:f r60.6<0>:f {Compacted}
        mad (8|M0) r167.0<1>:f r167.0<1;0>:f acc7.0<1;0>:f r60.7<0>:f {Compacted}
        sync.nop null {$3.dst}
        dpasw.8x8 (8|M0) r6:d null:d r38:b r88.0:b {$11}
        dpasw.8x8 (8|M0) r14:d null:d r38:b r92.0:ub {$12}
(W)     add (1|M0) r2.0<1>:d r3.0<0;1,0>:d -r1.1<0;1,0>:d {$6.src}
        sync.nop null {$13.dst}
        sync.nop null {$14.dst}
(W&f1.1) send.ugm (1|M0) r96 r2 null:0 a0.0 0x2280F500 {ExBSO,A@1,$4}
        mad (8|M0) r30.0<1>:d r30.0<1;0>:d r22.0<1;0>:d 256:w
        mad (8|M0) r31.0<1>:d r31.0<1;0>:d r23.0<1;0>:d 256:w
        mad (8|M0) r32.0<1>:d r32.0<1;0>:d r24.0<1;0>:d 256:w
        mad (8|M0) r33.0<1>:d r33.0<1;0>:d r25.0<1;0>:d 256:w
        mad (8|M0) r34.0<1>:d r34.0<1;0>:d r26.0<1;0>:d 256:w
        mad (8|M0) r35.0<1>:d r35.0<1;0>:d r27.0<1;0>:d 256:w
        mad (8|M0) r36.0<1>:d r36.0<1;0>:d r28.0<1;0>:d 256:w
        mad (8|M0) r37.0<1>:d r37.0<1;0>:d r29.0<1;0>:d 256:w
        mov (8|M0) r30.0<1>:f r30.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r31.0<1>:f r31.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r32.0<1>:f r32.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r33.0<1>:f r33.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r34.0<1>:f r34.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r35.0<1>:f r35.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r36.0<1>:f r36.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r37.0<1>:f r37.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r55.0<1;1,0>:f r30.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r31.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r32.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r33.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc4.0<1>:f r55.0<1;1,0>:f r34.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc5.0<1>:f r55.0<1;1,0>:f r35.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc6.0<1>:f r55.0<1;1,0>:f r36.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc7.0<1>:f r55.0<1;1,0>:f r37.0<1;1,0>:f {Compacted,F@7}
        mad (8|M0) r224.0<1>:f r224.0<1;0>:f acc0.0<1;0>:f r60.0<0>:f {Compacted}
        mad (8|M0) r225.0<1>:f r225.0<1;0>:f acc1.0<1;0>:f r60.1<0>:f {Compacted}
        mad (8|M0) r226.0<1>:f r226.0<1;0>:f acc2.0<1;0>:f r60.2<0>:f {Compacted}
        mad (8|M0) r227.0<1>:f r227.0<1;0>:f acc3.0<1;0>:f r60.3<0>:f {Compacted}
        mad (8|M0) r228.0<1>:f r228.0<1;0>:f acc4.0<1;0>:f r60.4<0>:f {Compacted}
        mad (8|M0) r229.0<1>:f r229.0<1;0>:f acc5.0<1;0>:f r60.5<0>:f {Compacted}
        mad (8|M0) r230.0<1>:f r230.0<1;0>:f acc6.0<1;0>:f r60.6<0>:f {Compacted}
        mad (8|M0) r231.0<1>:f r231.0<1;0>:f acc7.0<1;0>:f r60.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r22:d null:d r46:b r88.0:b {$13}
        dpasw.8x8 (8|M0) r30:d null:d r46:b r92.0:ub {$14}
LTile3:
        sync.nop null {$11.dst}
        mad (8|M0) r14.0<1>:d r14.0<1;0>:d r6.0<1;0>:d 256:w {$12.dst}
        mad (8|M0) r15.0<1>:d r15.0<1;0>:d r7.0<1;0>:d 256:w
        mad (8|M0) r16.0<1>:d r16.0<1;0>:d r8.0<1;0>:d 256:w
        mad (8|M0) r17.0<1>:d r17.0<1;0>:d r9.0<1;0>:d 256:w
        mad (8|M0) r18.0<1>:d r18.0<1;0>:d r10.0<1;0>:d 256:w
        mad (8|M0) r19.0<1>:d r19.0<1;0>:d r11.0<1;0>:d 256:w
        mad (8|M0) r20.0<1>:d r20.0<1;0>:d r12.0<1;0>:d 256:w
        mad (8|M0) r21.0<1>:d r21.0<1;0>:d r13.0<1;0>:d 256:w
        mov (8|M0) r14.0<1>:f r14.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r15.0<1>:f r15.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r16.0<1>:f r16.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r17.0<1>:f r17.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r18.0<1>:f r18.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r19.0<1>:f r19.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r20.0<1>:f r20.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r21.0<1>:f r21.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r54.0<1;1,0>:f r14.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc1.0<1>:f r54.0<1;1,0>:f r15.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc2.0<1>:f r54.0<1;1,0>:f r16.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc3.0<1>:f r54.0<1;1,0>:f r17.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc4.0<1>:f r54.0<1;1,0>:f r18.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc5.0<1>:f r54.0<1;1,0>:f r19.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc6.0<1>:f r54.0<1;1,0>:f r20.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc7.0<1>:f r54.0<1;1,0>:f r21.0<1;1,0>:f {Compacted,F@7}
        mad (8|M0) r152.0<1>:f r152.0<1;0>:f acc0.0<1;0>:f r59.0<0>:f {Compacted,$8.dst}
        mad (8|M0) r153.0<1>:f r153.0<1;0>:f acc1.0<1;0>:f r59.1<0>:f {Compacted}
        mad (8|M0) r154.0<1>:f r154.0<1;0>:f acc2.0<1;0>:f r59.2<0>:f {Compacted}
        mad (8|M0) r155.0<1>:f r155.0<1;0>:f acc3.0<1;0>:f r59.3<0>:f {Compacted}
        mad (8|M0) r156.0<1>:f r156.0<1;0>:f acc4.0<1;0>:f r59.4<0>:f {Compacted}
        mad (8|M0) r157.0<1>:f r157.0<1;0>:f acc5.0<1;0>:f r59.5<0>:f {Compacted}
        mad (8|M0) r158.0<1>:f r158.0<1;0>:f acc6.0<1;0>:f r59.6<0>:f {Compacted}
        mad (8|M0) r159.0<1>:f r159.0<1;0>:f acc7.0<1;0>:f r59.7<0>:f {Compacted}
        sync.nop null {$2.dst}
        dpasw.8x8 (8|M0) r6:d null:d r38:b r80.0:b {$11}
        dpasw.8x8 (8|M0) r14:d null:d r38:b r84.0:ub {$12}
(W)     add (1|M0) r3.0<1>:d r2.0<0;1,0>:d -r1.1<0;1,0>:d {$5.src}
        sync.nop null {$13.dst}
        sync.nop null {$14.dst}
(W&f1.1) send.ugm (1|M0) r88 r3 null:0 a0.0 0x2280F500 {ExBSO,A@1,$3}
        mad (8|M0) r30.0<1>:d r30.0<1;0>:d r22.0<1;0>:d 256:w
        mad (8|M0) r31.0<1>:d r31.0<1;0>:d r23.0<1;0>:d 256:w
        mad (8|M0) r32.0<1>:d r32.0<1;0>:d r24.0<1;0>:d 256:w
        mad (8|M0) r33.0<1>:d r33.0<1;0>:d r25.0<1;0>:d 256:w
        mad (8|M0) r34.0<1>:d r34.0<1;0>:d r26.0<1;0>:d 256:w
        mad (8|M0) r35.0<1>:d r35.0<1;0>:d r27.0<1;0>:d 256:w
        mad (8|M0) r36.0<1>:d r36.0<1;0>:d r28.0<1;0>:d 256:w
        mad (8|M0) r37.0<1>:d r37.0<1;0>:d r29.0<1;0>:d 256:w
        mov (8|M0) r30.0<1>:f r30.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r31.0<1>:f r31.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r32.0<1>:f r32.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r33.0<1>:f r33.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r34.0<1>:f r34.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r35.0<1>:f r35.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r36.0<1>:f r36.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r37.0<1>:f r37.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r55.0<1;1,0>:f r30.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r31.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r32.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r33.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc4.0<1>:f r55.0<1;1,0>:f r34.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc5.0<1>:f r55.0<1;1,0>:f r35.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc6.0<1>:f r55.0<1;1,0>:f r36.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc7.0<1>:f r55.0<1;1,0>:f r37.0<1;1,0>:f {Compacted,F@7}
        mad (8|M0) r216.0<1>:f r216.0<1;0>:f acc0.0<1;0>:f r59.0<0>:f {Compacted}
        mad (8|M0) r217.0<1>:f r217.0<1;0>:f acc1.0<1;0>:f r59.1<0>:f {Compacted}
        mad (8|M0) r218.0<1>:f r218.0<1;0>:f acc2.0<1;0>:f r59.2<0>:f {Compacted}
        mad (8|M0) r219.0<1>:f r219.0<1;0>:f acc3.0<1;0>:f r59.3<0>:f {Compacted}
        mad (8|M0) r220.0<1>:f r220.0<1;0>:f acc4.0<1;0>:f r59.4<0>:f {Compacted}
        mad (8|M0) r221.0<1>:f r221.0<1;0>:f acc5.0<1;0>:f r59.5<0>:f {Compacted}
        mad (8|M0) r222.0<1>:f r222.0<1;0>:f acc6.0<1;0>:f r59.6<0>:f {Compacted}
        mad (8|M0) r223.0<1>:f r223.0<1;0>:f acc7.0<1;0>:f r59.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r22:d null:d r46:b r80.0:b {$13}
        dpasw.8x8 (8|M0) r30:d null:d r46:b r84.0:ub {$14}
LTile2:
        sync.nop null {$11.dst}
        mad (8|M0) r14.0<1>:d r14.0<1;0>:d r6.0<1;0>:d 256:w {$12.dst}
        mad (8|M0) r15.0<1>:d r15.0<1;0>:d r7.0<1;0>:d 256:w
        mad (8|M0) r16.0<1>:d r16.0<1;0>:d r8.0<1;0>:d 256:w
        mad (8|M0) r17.0<1>:d r17.0<1;0>:d r9.0<1;0>:d 256:w
        mad (8|M0) r18.0<1>:d r18.0<1;0>:d r10.0<1;0>:d 256:w
        mad (8|M0) r19.0<1>:d r19.0<1;0>:d r11.0<1;0>:d 256:w
        mad (8|M0) r20.0<1>:d r20.0<1;0>:d r12.0<1;0>:d 256:w
        mad (8|M0) r21.0<1>:d r21.0<1;0>:d r13.0<1;0>:d 256:w
        mov (8|M0) r14.0<1>:f r14.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r15.0<1>:f r15.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r16.0<1>:f r16.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r17.0<1>:f r17.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r18.0<1>:f r18.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r19.0<1>:f r19.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r20.0<1>:f r20.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r21.0<1>:f r21.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r54.0<1;1,0>:f r14.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc1.0<1>:f r54.0<1;1,0>:f r15.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc2.0<1>:f r54.0<1;1,0>:f r16.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc3.0<1>:f r54.0<1;1,0>:f r17.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc4.0<1>:f r54.0<1;1,0>:f r18.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc5.0<1>:f r54.0<1;1,0>:f r19.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc6.0<1>:f r54.0<1;1,0>:f r20.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc7.0<1>:f r54.0<1;1,0>:f r21.0<1;1,0>:f {Compacted,F@7}
        mad (8|M0) r144.0<1>:f r144.0<1;0>:f acc0.0<1;0>:f r58.0<0>:f {Compacted,$8.dst}
        mad (8|M0) r145.0<1>:f r145.0<1;0>:f acc1.0<1;0>:f r58.1<0>:f {Compacted}
        mad (8|M0) r146.0<1>:f r146.0<1;0>:f acc2.0<1;0>:f r58.2<0>:f {Compacted}
        mad (8|M0) r147.0<1>:f r147.0<1;0>:f acc3.0<1;0>:f r58.3<0>:f {Compacted}
        mad (8|M0) r148.0<1>:f r148.0<1;0>:f acc4.0<1;0>:f r58.4<0>:f {Compacted}
        mad (8|M0) r149.0<1>:f r149.0<1;0>:f acc5.0<1;0>:f r58.5<0>:f {Compacted}
        mad (8|M0) r150.0<1>:f r150.0<1;0>:f acc6.0<1;0>:f r58.6<0>:f {Compacted}
        mad (8|M0) r151.0<1>:f r151.0<1;0>:f acc7.0<1;0>:f r58.7<0>:f {Compacted}
        sync.nop null {$1.dst}
        dpasw.8x8 (8|M0) r6:d null:d r38:b r72.0:b {$11}
        dpasw.8x8 (8|M0) r14:d null:d r38:b r76.0:ub {$12}
(W)     add (1|M0) r2.0<1>:d r3.0<0;1,0>:d -r1.1<0;1,0>:d {$4.src}
        sync.nop null {$13.dst}
        sync.nop null {$14.dst}
(W&f1.1) send.ugm (1|M0) r80 r2 null:0 a0.0 0x2280F500 {ExBSO,A@1,$2}
        mad (8|M0) r30.0<1>:d r30.0<1;0>:d r22.0<1;0>:d 256:w
        mad (8|M0) r31.0<1>:d r31.0<1;0>:d r23.0<1;0>:d 256:w
        mad (8|M0) r32.0<1>:d r32.0<1;0>:d r24.0<1;0>:d 256:w
        mad (8|M0) r33.0<1>:d r33.0<1;0>:d r25.0<1;0>:d 256:w
        mad (8|M0) r34.0<1>:d r34.0<1;0>:d r26.0<1;0>:d 256:w
        mad (8|M0) r35.0<1>:d r35.0<1;0>:d r27.0<1;0>:d 256:w
        mad (8|M0) r36.0<1>:d r36.0<1;0>:d r28.0<1;0>:d 256:w
        mad (8|M0) r37.0<1>:d r37.0<1;0>:d r29.0<1;0>:d 256:w
        mov (8|M0) r30.0<1>:f r30.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r31.0<1>:f r31.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r32.0<1>:f r32.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r33.0<1>:f r33.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r34.0<1>:f r34.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r35.0<1>:f r35.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r36.0<1>:f r36.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r37.0<1>:f r37.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r55.0<1;1,0>:f r30.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r31.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r32.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r33.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc4.0<1>:f r55.0<1;1,0>:f r34.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc5.0<1>:f r55.0<1;1,0>:f r35.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc6.0<1>:f r55.0<1;1,0>:f r36.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc7.0<1>:f r55.0<1;1,0>:f r37.0<1;1,0>:f {Compacted,F@7}
        mad (8|M0) r208.0<1>:f r208.0<1;0>:f acc0.0<1;0>:f r58.0<0>:f {Compacted}
        mad (8|M0) r209.0<1>:f r209.0<1;0>:f acc1.0<1;0>:f r58.1<0>:f {Compacted}
        mad (8|M0) r210.0<1>:f r210.0<1;0>:f acc2.0<1;0>:f r58.2<0>:f {Compacted}
        mad (8|M0) r211.0<1>:f r211.0<1;0>:f acc3.0<1;0>:f r58.3<0>:f {Compacted}
        mad (8|M0) r212.0<1>:f r212.0<1;0>:f acc4.0<1;0>:f r58.4<0>:f {Compacted}
        mad (8|M0) r213.0<1>:f r213.0<1;0>:f acc5.0<1;0>:f r58.5<0>:f {Compacted}
        mad (8|M0) r214.0<1>:f r214.0<1;0>:f acc6.0<1;0>:f r58.6<0>:f {Compacted}
        mad (8|M0) r215.0<1>:f r215.0<1;0>:f acc7.0<1;0>:f r58.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r22:d null:d r46:b r72.0:b {$13}
        dpasw.8x8 (8|M0) r30:d null:d r46:b r76.0:ub {$14}
LTile1:
        sync.nop null {$11.dst}
        mad (8|M0) r14.0<1>:d r14.0<1;0>:d r6.0<1;0>:d 256:w {$12.dst}
        mad (8|M0) r15.0<1>:d r15.0<1;0>:d r7.0<1;0>:d 256:w
        mad (8|M0) r16.0<1>:d r16.0<1;0>:d r8.0<1;0>:d 256:w
        mad (8|M0) r17.0<1>:d r17.0<1;0>:d r9.0<1;0>:d 256:w
        mad (8|M0) r18.0<1>:d r18.0<1;0>:d r10.0<1;0>:d 256:w
        mad (8|M0) r19.0<1>:d r19.0<1;0>:d r11.0<1;0>:d 256:w
        mad (8|M0) r20.0<1>:d r20.0<1;0>:d r12.0<1;0>:d 256:w
        mad (8|M0) r21.0<1>:d r21.0<1;0>:d r13.0<1;0>:d 256:w
        mov (8|M0) r14.0<1>:f r14.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r15.0<1>:f r15.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r16.0<1>:f r16.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r17.0<1>:f r17.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r18.0<1>:f r18.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r19.0<1>:f r19.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r20.0<1>:f r20.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r21.0<1>:f r21.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r54.0<1;1,0>:f r14.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc1.0<1>:f r54.0<1;1,0>:f r15.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc2.0<1>:f r54.0<1;1,0>:f r16.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc3.0<1>:f r54.0<1;1,0>:f r17.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc4.0<1>:f r54.0<1;1,0>:f r18.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc5.0<1>:f r54.0<1;1,0>:f r19.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc6.0<1>:f r54.0<1;1,0>:f r20.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc7.0<1>:f r54.0<1;1,0>:f r21.0<1;1,0>:f {Compacted,F@7}
        mad (8|M0) r136.0<1>:f r136.0<1;0>:f acc0.0<1;0>:f r57.0<0>:f {Compacted,$8.dst}
        mad (8|M0) r137.0<1>:f r137.0<1;0>:f acc1.0<1;0>:f r57.1<0>:f {Compacted}
        mad (8|M0) r138.0<1>:f r138.0<1;0>:f acc2.0<1;0>:f r57.2<0>:f {Compacted}
        mad (8|M0) r139.0<1>:f r139.0<1;0>:f acc3.0<1;0>:f r57.3<0>:f {Compacted}
        mad (8|M0) r140.0<1>:f r140.0<1;0>:f acc4.0<1;0>:f r57.4<0>:f {Compacted}
        mad (8|M0) r141.0<1>:f r141.0<1;0>:f acc5.0<1;0>:f r57.5<0>:f {Compacted}
        mad (8|M0) r142.0<1>:f r142.0<1;0>:f acc6.0<1;0>:f r57.6<0>:f {Compacted}
        mad (8|M0) r143.0<1>:f r143.0<1;0>:f acc7.0<1;0>:f r57.7<0>:f {Compacted}
        sync.nop null {$0.dst}
        dpasw.8x8 (8|M0) r6:d null:d r38:b r64.0:b {$11}
        dpasw.8x8 (8|M0) r14:d null:d r38:b r68.0:ub {$12}
(W)     add (1|M0) r3.0<1>:d r2.0<0;1,0>:d -r1.1<0;1,0>:d {$3.src}
        sync.nop null {$13.dst}
        sync.nop null {$14.dst}
(W&f1.1) send.ugm (1|M0) r72 r3 null:0 a0.0 0x2280F500 {ExBSO,A@1,$1}
        mad (8|M0) r30.0<1>:d r30.0<1;0>:d r22.0<1;0>:d 256:w
        mad (8|M0) r31.0<1>:d r31.0<1;0>:d r23.0<1;0>:d 256:w
        mad (8|M0) r32.0<1>:d r32.0<1;0>:d r24.0<1;0>:d 256:w
        mad (8|M0) r33.0<1>:d r33.0<1;0>:d r25.0<1;0>:d 256:w
        mad (8|M0) r34.0<1>:d r34.0<1;0>:d r26.0<1;0>:d 256:w
        mad (8|M0) r35.0<1>:d r35.0<1;0>:d r27.0<1;0>:d 256:w
        mad (8|M0) r36.0<1>:d r36.0<1;0>:d r28.0<1;0>:d 256:w
        mad (8|M0) r37.0<1>:d r37.0<1;0>:d r29.0<1;0>:d 256:w
        mov (8|M0) r30.0<1>:f r30.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r31.0<1>:f r31.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r32.0<1>:f r32.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r33.0<1>:f r33.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r34.0<1>:f r34.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r35.0<1>:f r35.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r36.0<1>:f r36.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r37.0<1>:f r37.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r55.0<1;1,0>:f r30.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r31.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r32.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r33.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc4.0<1>:f r55.0<1;1,0>:f r34.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc5.0<1>:f r55.0<1;1,0>:f r35.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc6.0<1>:f r55.0<1;1,0>:f r36.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc7.0<1>:f r55.0<1;1,0>:f r37.0<1;1,0>:f {Compacted,F@7}
        mad (8|M0) r200.0<1>:f r200.0<1;0>:f acc0.0<1;0>:f r57.0<0>:f {Compacted}
        mad (8|M0) r201.0<1>:f r201.0<1;0>:f acc1.0<1;0>:f r57.1<0>:f {Compacted}
        mad (8|M0) r202.0<1>:f r202.0<1;0>:f acc2.0<1;0>:f r57.2<0>:f {Compacted}
        mad (8|M0) r203.0<1>:f r203.0<1;0>:f acc3.0<1;0>:f r57.3<0>:f {Compacted}
        mad (8|M0) r204.0<1>:f r204.0<1;0>:f acc4.0<1;0>:f r57.4<0>:f {Compacted}
        mad (8|M0) r205.0<1>:f r205.0<1;0>:f acc5.0<1;0>:f r57.5<0>:f {Compacted}
        mad (8|M0) r206.0<1>:f r206.0<1;0>:f acc6.0<1;0>:f r57.6<0>:f {Compacted}
        mad (8|M0) r207.0<1>:f r207.0<1;0>:f acc7.0<1;0>:f r57.7<0>:f {Compacted}
        dpasw.8x8 (8|M0) r22:d null:d r46:b r64.0:b {$13}
        dpasw.8x8 (8|M0) r30:d null:d r46:b r68.0:ub {$14}
// Tile 0 is the last one to read this step's weights: the next step's are asked for before its sums.
LTile0:
(W)     add (1|M0) r2.0<1>:d r3.0<0;1,0>:d -r1.1<0;1,0>:d {$2.src}
        sync.allwr ($11,$12,$13,$14)
(W&f1.1) send.ugm (1|M0) r38 r4 null:0 a0.1 0x2300F700 {ExBSO,$10}
(W&f1.1) send.ugm (1|M0) r64 r2 null:0 a0.0 0x2280F500 {ExBSO,A@1,$0}
        mad (8|M0) r14.0<1>:d r14.0<1;0>:d r6.0<1;0>:d 256:w
        mad (8|M0) r15.0<1>:d r15.0<1;0>:d r7.0<1;0>:d 256:w
        mad (8|M0) r16.0<1>:d r16.0<1;0>:d r8.0<1;0>:d 256:w
        mad (8|M0) r17.0<1>:d r17.0<1;0>:d r9.0<1;0>:d 256:w
        mad (8|M0) r18.0<1>:d r18.0<1;0>:d r10.0<1;0>:d 256:w
        mad (8|M0) r19.0<1>:d r19.0<1;0>:d r11.0<1;0>:d 256:w
        mad (8|M0) r20.0<1>:d r20.0<1;0>:d r12.0<1;0>:d 256:w
        mad (8|M0) r21.0<1>:d r21.0<1;0>:d r13.0<1;0>:d 256:w
        mov (8|M0) r14.0<1>:f r14.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r15.0<1>:f r15.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r16.0<1>:f r16.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r17.0<1>:f r17.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r18.0<1>:f r18.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r19.0<1>:f r19.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r20.0<1>:f r20.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r21.0<1>:f r21.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r54.0<1;1,0>:f r14.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc1.0<1>:f r54.0<1;1,0>:f r15.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc2.0<1>:f r54.0<1;1,0>:f r16.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc3.0<1>:f r54.0<1;1,0>:f r17.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc4.0<1>:f r54.0<1;1,0>:f r18.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc5.0<1>:f r54.0<1;1,0>:f r19.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc6.0<1>:f r54.0<1;1,0>:f r20.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc7.0<1>:f r54.0<1;1,0>:f r21.0<1;1,0>:f {Compacted,F@7}
        mad (8|M0) r128.0<1>:f r128.0<1;0>:f acc0.0<1;0>:f r56.0<0>:f {Compacted,$8.dst}
        mad (8|M0) r129.0<1>:f r129.0<1;0>:f acc1.0<1;0>:f r56.1<0>:f {Compacted}
        mad (8|M0) r130.0<1>:f r130.0<1;0>:f acc2.0<1;0>:f r56.2<0>:f {Compacted}
        mad (8|M0) r131.0<1>:f r131.0<1;0>:f acc3.0<1;0>:f r56.3<0>:f {Compacted}
        mad (8|M0) r132.0<1>:f r132.0<1;0>:f acc4.0<1;0>:f r56.4<0>:f {Compacted}
        mad (8|M0) r133.0<1>:f r133.0<1;0>:f acc5.0<1;0>:f r56.5<0>:f {Compacted}
        mad (8|M0) r134.0<1>:f r134.0<1;0>:f acc6.0<1;0>:f r56.6<0>:f {Compacted}
        mad (8|M0) r135.0<1>:f r135.0<1;0>:f acc7.0<1;0>:f r56.7<0>:f {Compacted}
        mad (8|M0) r30.0<1>:d r30.0<1;0>:d r22.0<1;0>:d 256:w
        mad (8|M0) r31.0<1>:d r31.0<1;0>:d r23.0<1;0>:d 256:w
        mad (8|M0) r32.0<1>:d r32.0<1;0>:d r24.0<1;0>:d 256:w
        mad (8|M0) r33.0<1>:d r33.0<1;0>:d r25.0<1;0>:d 256:w
        mad (8|M0) r34.0<1>:d r34.0<1;0>:d r26.0<1;0>:d 256:w
        mad (8|M0) r35.0<1>:d r35.0<1;0>:d r27.0<1;0>:d 256:w
        mad (8|M0) r36.0<1>:d r36.0<1;0>:d r28.0<1;0>:d 256:w
        mad (8|M0) r37.0<1>:d r37.0<1;0>:d r29.0<1;0>:d 256:w
        mov (8|M0) r30.0<1>:f r30.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r31.0<1>:f r31.0<1;1,0>:d {Compacted,I@7}
        mov (8|M0) r32.0<1>:f r32.0<1;1,0>:d {Compacted,I@6}
        mov (8|M0) r33.0<1>:f r33.0<1;1,0>:d {Compacted,I@5}
        mov (8|M0) r34.0<1>:f r34.0<1;1,0>:d {Compacted,I@4}
        mov (8|M0) r35.0<1>:f r35.0<1;1,0>:d {Compacted,I@3}
        mov (8|M0) r36.0<1>:f r36.0<1;1,0>:d {Compacted,I@2}
        mov (8|M0) r37.0<1>:f r37.0<1;1,0>:d {Compacted,I@1}
        mul (8|M0) acc0.0<1>:f r55.0<1;1,0>:f r30.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc1.0<1>:f r55.0<1;1,0>:f r31.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc2.0<1>:f r55.0<1;1,0>:f r32.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc3.0<1>:f r55.0<1;1,0>:f r33.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc4.0<1>:f r55.0<1;1,0>:f r34.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc5.0<1>:f r55.0<1;1,0>:f r35.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc6.0<1>:f r55.0<1;1,0>:f r36.0<1;1,0>:f {Compacted,F@7}
        mul (8|M0) acc7.0<1>:f r55.0<1;1,0>:f r37.0<1;1,0>:f {Compacted,F@7}
        mad (8|M0) r192.0<1>:f r192.0<1;0>:f acc0.0<1;0>:f r56.0<0>:f {Compacted}
        mad (8|M0) r193.0<1>:f r193.0<1;0>:f acc1.0<1;0>:f r56.1<0>:f {Compacted}
        mad (8|M0) r194.0<1>:f r194.0<1;0>:f acc2.0<1;0>:f r56.2<0>:f {Compacted}
        mad (8|M0) r195.0<1>:f r195.0<1;0>:f acc3.0<1;0>:f r56.3<0>:f {Compacted}
        mad (8|M0) r196.0<1>:f r196.0<1;0>:f acc4.0<1;0>:f r56.4<0>:f {Compacted}
        mad (8|M0) r197.0<1>:f r197.0<1;0>:f acc5.0<1;0>:f r56.5<0>:f {Compacted}
        mad (8|M0) r198.0<1>:f r198.0<1;0>:f acc6.0<1;0>:f r56.6<0>:f {Compacted}
        mad (8|M0) r199.0<1>:f r199.0<1;0>:f acc7.0<1;0>:f r56.7<0>:f {Compacted}
(W&~f1.1) jmpi LStore
(W)     send.ugm (1|M0) r54 r5 null:0 a0.1 0x2220D500 {ExBSO,A@1,$9}
(W)     send.ugm (1|M0) r56 r1 null:0 a0.0 0x2280F500 {ExBSO,A@1,$8}
(W)     add (1|M0) r1.5<1>:ud r1.5<0;1,0>:ud -1:w {$8.src}
(W)     add (1|M0) r1.2<1>:ud r1.2<0;1,0>:ud 512:uw
(W)     add (1|M0) r1.0<1>:ud r1.0<0;1,0>:ud r1.3<0;1,0>:ud
(W)     add (1|M0) r4.0<1>:ud r4.0<0;1,0>:ud 576:uw {$10.src}
(W)     add (1|M0) r5.0<1>:ud r5.0<0;1,0>:ud 576:uw {$9.src}
// the weights eight steps after the coming one
(W)     cmp (1|M0) (gt)f1.1 null<1>:ud r1.5<0;1,0>:ud 8:uw {I@5}
        sync.nop null {$15.src}
(W)     add (1|M0) r0.0<1>:ud r5.0<0;1,0>:ud 4032:uw {I@2}
(W&f1.1) send.ugm (1|M0) null r0 null:0 a0.1 0x2204D500 {ExBSO,A@1,$15}
(W)     add (1|M0) r0.0<1>:ud r0.0<0;1,0>:ud 64:uw {$15.src}
(W&f1.1) send.ugm (1|M0) null r0 null:0 a0.1 0x2204F700 {ExBSO,A@1,$15}
(W)     jmpi LStep

// Steps with fewer than eight live tiles start here with the products of their last tile.
LUpTo5:
(W&~f1.0) jmpi LStart4
        sync.nop null {$5.dst}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r6:d null:d r38:b r104.0:b {$11}
        dpasw.8x8 (8|M0) r14:d null:d r38:b r108.0:ub {$12}
        dpasw.8x8 (8|M0) r22:d null:d r46:b r104.0:b {$13}
        dpasw.8x8 (8|M0) r30:d null:d r46:b r108.0:ub {$14}
        sync.nop null {$9.dst}
(W)     jmpi LTile5
LStart6:
        sync.nop null {$6.dst}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r6:d null:d r38:b r112.0:b {$11}
        dpasw.8x8 (8|M0) r14:d null:d r38:b r116.0:ub {$12}
        dpasw.8x8 (8|M0) r22:d null:d r46:b r112.0:b {$13}
        dpasw.8x8 (8|M0) r30:d null:d r46:b r116.0:ub {$14}
        sync.nop null {$9.dst}
(W)     jmpi LTile6
LStart4:
        sync.nop null {$4.dst}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r6:d null:d r38:b r96.0:b {$11}
        dpasw.8x8 (8|M0) r14:d null:d r38:b r100.0:ub {$12}
        dpasw.8x8 (8|M0) r22:d null:d r46:b r96.0:b {$13}
        dpasw.8x8 (8|M0) r30:d null:d r46:b r100.0:ub {$14}
        sync.nop null {$9.dst}
(W)     jmpi LTile4
LUpTo3:
(W&~f0.1) jmpi LUpTo1
(W&~f1.0) jmpi LStart2
        sync.nop null {$3.dst}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r6:d null:d r38:b r88.0:b {$11}
        dpasw.8x8 (8|M0) r14:d null:d r38:b r92.0:ub {$12}
        dpasw.8x8 (8|M0) r22:d null:d r46:b r88.0:b {$13}
        dpasw.8x8 (8|M0) r30:d null:d r46:b r92.0:ub {$14}
        sync.nop null {$9.dst}
(W)     jmpi LTile3
LStart2:
        sync.nop null {$2.dst}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r6:d null:d r38:b r80.0:b {$11}
        dpasw.8x8 (8|M0) r14:d null:d r38:b r84.0:ub {$12}
        dpasw.8x8 (8|M0) r22:d null:d r46:b r80.0:b {$13}
        dpasw.8x8 (8|M0) r30:d null:d r46:b r84.0:ub {$14}
        sync.nop null {$9.dst}
(W)     jmpi LTile2
LUpTo1:
(W&~f1.0) jmpi LStart0
        sync.nop null {$1.dst}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r6:d null:d r38:b r72.0:b {$11}
        dpasw.8x8 (8|M0) r14:d null:d r38:b r76.0:ub {$12}
        dpasw.8x8 (8|M0) r22:d null:d r46:b r72.0:b {$13}
        dpasw.8x8 (8|M0) r30:d null:d r46:b r76.0:ub {$14}
        sync.nop null {$9.dst}
(W)     jmpi LTile1
LStart0:
        sync.nop null {$0.dst}
        sync.nop null {$10.dst}
        dpasw.8x8 (8|M0) r6:d null:d r38:b r64.0:b {$11}
        dpasw.8x8 (8|M0) r14:d null:d r38:b r68.0:ub {$12}
        dpasw.8x8 (8|M0) r22:d null:d r46:b r64.0:b {$13}
        dpasw.8x8 (8|M0) r30:d null:d r46:b r68.0:ub {$14}
        sync.nop null {$9.dst}
(W)     jmpi LTile0

// y: 16 rows a token, four tokens a round. a0.8 and a0.9 point at the token's sums.
LStore:
        sync.allwr null
        sync.allrd null
(W)     mov (1|M0) a0.8<1>:uw 4096:uw {A@1}
(W)     mov (1|M0) a0.9<1>:uw 6144:uw {A@1}
(W)     mov (1|M0) r20.0<1>:ud r4.1<0;1,0>:ud {A@1}
LToken:
        mov (8|M0) r6.0<1>:ud r[a0.8]<1;1,0>:ud {A@1}
        mov (8|M0) r7.0<1>:ud r[a0.9]<1;1,0>:ud
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r4.3<0;1,0>:d 1:w
(W)     send.ugm (1|M0) null r20 r6:2 a0.2 0x2200D504 {ExBSO,A@1,$0}
(W&~f0.0) jmpi LEnd
        mov (8|M0) r8.0<1>:ud r[a0.8,32]<1;1,0>:ud
        mov (8|M0) r9.0<1>:ud r[a0.9,32]<1;1,0>:ud
(W)     add (1|M0) r21.0<1>:ud r20.0<0;1,0>:ud r4.2<0;1,0>:ud
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r4.3<0;1,0>:d 2:w
(W)     send.ugm (1|M0) null r21 r8:2 a0.2 0x2200D504 {ExBSO,A@1,$1}
(W&~f0.0) jmpi LEnd
        mov (8|M0) r10.0<1>:ud r[a0.8,64]<1;1,0>:ud
        mov (8|M0) r11.0<1>:ud r[a0.9,64]<1;1,0>:ud
(W)     add (1|M0) r22.0<1>:ud r21.0<0;1,0>:ud r4.2<0;1,0>:ud
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r4.3<0;1,0>:d 3:w
(W)     send.ugm (1|M0) null r22 r10:2 a0.2 0x2200D504 {ExBSO,A@1,$2}
(W&~f0.0) jmpi LEnd
        mov (8|M0) r12.0<1>:ud r[a0.8,96]<1;1,0>:ud
        mov (8|M0) r13.0<1>:ud r[a0.9,96]<1;1,0>:ud
(W)     add (1|M0) r23.0<1>:ud r22.0<0;1,0>:ud r4.2<0;1,0>:ud
(W)     add (1|M0) r4.3<1>:d r4.3<0;1,0>:d -4:w
(W)     send.ugm (1|M0) null r23 r12:2 a0.2 0x2200D504 {ExBSO,A@1,$3}
(W)     cmp (1|M0) (gt)f0.0 null<1>:d r4.3<0;1,0>:d 0:w {A@1}
        sync.allrd null
(W)     add (1|M0) a0.8<1>:uw a0.8<0;1,0>:uw 128:uw {A@1}
(W)     add (1|M0) a0.9<1>:uw a0.9<0;1,0>:uw 128:uw {A@1}
(W)     add (1|M0) r20.0<1>:ud r23.0<0;1,0>:ud r4.2<0;1,0>:ud {A@1}
(W&f0.0) jmpi LToken
LEnd:
        sync.allrd null
(W)     mov (8|M0) r240.0<1>:ud r0.0<1;1,0>:ud {A@1}
(W)     mov (1|M0) r240.0<1>:ud r5.7<0;1,0>:ud {A@1}
(W)     send.gtwy (1|M0)         null     r240    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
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
