// moe_combine_decode(shared, gate, experts, routes, block, inject, residual, stride): moe_sum and hc_combine in one
// launch, grid {16, tokens}, group 128. Fixed to width 2048, 8 experts a token and 4 streams.
//   block[t][i] = shared[t][i] * sigmoid(gate[16 t]) + sum over slots s of routes[16 t + 8 + s] * experts[8 t + s][i]
//   residual[t][k][i] += block[t][i] * 2 sigmoid(inject[t * stride + k])
// Both sigmoids and both additions are those two kernels' instructions, so every bit is theirs. A SIMD8 thread
// owns channels i0..i0+7 (i0 = 128 group + 8 subgroup), lane l is channel i0 + l, and every access is one block
// load or store of 8 dwords. r1 (inline): shared, gate, experts, routes; r2: block, inject, residual, stride.
// Each load is sent as soon as its address is known; what needs only r1 goes out before r2 has arrived.
L0:
(W)     mov (8|M0)               r3.0<1>:ud   0x0:ud
(W)     and (1|M0)               r3.2<1>:ud   r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r3.2<1>:ud   r3.2<0;1,0>:ud    0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r3     null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r127.0<1>:ud   r0.0<1;1,0>:ud
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// r10: i0. r11: t * 2048.
(W)     shl (1|M0) r10.0<1>:ud r0.1<0;1,0>:ud 7:w
(W)     shl (1|M0) r10.1<1>:ud r0.8<0;1,0>:ub 3:w
(W)     add (1|M0) r10.0<1>:ud r10.0<0;1,0>:ud r10.1<0;1,0>:ud {A@1}
(W)     shl (1|M0) r11.0<1>:ud r0.6<0;1,0>:ud 11:w
// Byte offsets: r12 shared and block (t * 2048 + i0), r14 experts (8 t * 2048 + i0), r15 residual (4 t * 2048 + i0),
// r16 gate (64 t), r17 weights (16 t + 8), r18 inject (t * stride).
(W)     shl (1|M0) r16.0<1>:ud r0.6<0;1,0>:ud 6:w
(W)     add (1|M0) r24.0<1>:ud r1.2<0;1,0>:ud r16.0<0;1,0>:ud {A@1}
(W)     cmp (1|M0) (lt)f0.0 r13.0<1>:ud r24.0<0;1,0>:ud r16.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r24.1<1>:d r1.3<0;1,0>:d -r13.0<0;1,0>:d {A@1}
(W)     send.ugm (1|M0) r31 r24 null:0 0x0 0x02108580 {A@1,$2}
(W)     add (1|M0) r17.0<1>:ud r16.0<0;1,0>:ud 32:uw
(W)     add (1|M0) r12.0<1>:ud r11.0<0;1,0>:ud r10.0<0;1,0>:ud {Compacted}
(W)     add (1|M0) r25.0<1>:ud r1.6<0;1,0>:ud r17.0<0;1,0>:ud {A@1,Compacted}
(W)     cmp (1|M0) (lt)f0.0 r13.0<1>:ud r25.0<0;1,0>:ud r17.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r25.1<1>:d r1.7<0;1,0>:d -r13.0<0;1,0>:d {A@1}
(W)     send.ugm (1|M0) r45 r25 null:0 0x0 0x0210C580 {A@1,$4}
(W)     shl (1|M0) r12.0<1>:ud r12.0<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) r20.0<1>:ud r1.0<0;1,0>:ud r12.0<0;1,0>:ud {A@1,Compacted}
(W)     cmp (1|M0) (lt)f0.0 r13.0<1>:ud r20.0<0;1,0>:ud r12.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r20.1<1>:d r1.1<0;1,0>:d -r13.0<0;1,0>:d {A@1,Compacted}
(W)     send.ugm (1|M0) r30 r20 null:0 0x0 0x0210C580 {A@1,$1}
(W)     shl (1|M0) r14.0<1>:ud r11.0<0;1,0>:ud 3:w
(W)     add (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud r10.0<0;1,0>:ud {A@1,Compacted}
(W)     shl (1|M0) r14.0<1>:ud r14.0<0;1,0>:ud 2:w {A@1}
// r56..r63: experts, one row of 8192 bytes a slot. Lane k of r74 (low), r75 (high) is slot k's address.
(W)     mov (8|M0) r72.0<1>:uw 0x76543210:v
(W)     shl (8|M0) r73.0<1>:ud r72.0<1;1,0>:uw 13:w {A@1}
(W)     add (8|M0) r73.0<1>:ud r73.0<1;1,0>:ud r14.0<0;1,0>:ud {A@1,Compacted}
(W)     addc (8|M0) r74.0<1>:ud r73.0<1;1,0>:ud r1.4<0;1,0>:ud {AccWrEn,A@1}
(W)     add (8|M0) r75.0<1>:ud acc0.0<1;1,0>:ud r1.5<0;1,0>:ud {A@1}
(W)     mov (1|M0) r56.0<1>:ud r74.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r56.1<1>:ud r75.0<0;1,0>:ud
(W)     send.ugm (1|M0) r64 r56 null:0 0x0 0x0210C580 {A@1,$5}
(W)     mov (1|M0) r57.0<1>:ud r74.1<0;1,0>:ud
(W)     mov (1|M0) r57.1<1>:ud r75.1<0;1,0>:ud
(W)     send.ugm (1|M0) r65 r57 null:0 0x0 0x0210C580 {A@1,$6}
(W)     mov (1|M0) r58.0<1>:ud r74.2<0;1,0>:ud
(W)     mov (1|M0) r58.1<1>:ud r75.2<0;1,0>:ud
(W)     send.ugm (1|M0) r66 r58 null:0 0x0 0x0210C580 {A@1,$7}
(W)     mov (1|M0) r59.0<1>:ud r74.3<0;1,0>:ud
(W)     mov (1|M0) r59.1<1>:ud r75.3<0;1,0>:ud
(W)     send.ugm (1|M0) r67 r59 null:0 0x0 0x0210C580 {A@1,$8}
(W)     mov (1|M0) r60.0<1>:ud r74.4<0;1,0>:ud
(W)     mov (1|M0) r60.1<1>:ud r75.4<0;1,0>:ud
(W)     send.ugm (1|M0) r68 r60 null:0 0x0 0x0210C580 {A@1,$9}
(W)     mov (1|M0) r61.0<1>:ud r74.5<0;1,0>:ud
(W)     mov (1|M0) r61.1<1>:ud r75.5<0;1,0>:ud
(W)     send.ugm (1|M0) r69 r61 null:0 0x0 0x0210C580 {A@1,$10}
(W)     mov (1|M0) r62.0<1>:ud r74.6<0;1,0>:ud
(W)     mov (1|M0) r62.1<1>:ud r75.6<0;1,0>:ud
(W)     send.ugm (1|M0) r70 r62 null:0 0x0 0x0210C580 {A@1,$11}
(W)     mov (1|M0) r63.0<1>:ud r74.7<0;1,0>:ud
(W)     mov (1|M0) r63.1<1>:ud r75.7<0;1,0>:ud
(W)     send.ugm (1|M0) r71 r63 null:0 0x0 0x0210C580 {A@1,$12}
// r50..r53: residual, one row of 8192 bytes a stream, as the experts' rows.
(W)     shl (1|M0) r15.0<1>:ud r11.0<0;1,0>:ud 2:w
(W)     add (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud r10.0<0;1,0>:ud {A@1,Compacted}
(W)     shl (1|M0) r15.0<1>:ud r15.0<0;1,0>:ud 2:w {A@1}
(W)     shl (4|M0) r76.0<1>:ud r72.0<1;1,0>:uw 13:w
        sync.nop null {$0.dst,Compacted}
(W)     add (4|M0) r76.0<1>:ud r76.0<1;1,0>:ud r15.0<0;1,0>:ud {A@1}
(W)     addc (4|M0) r77.0<1>:ud r76.0<1;1,0>:ud r2.4<0;1,0>:ud {AccWrEn,A@1}
(W)     add (4|M0) r78.0<1>:ud acc0.0<1;1,0>:ud r2.5<0;1,0>:ud {A@1}
(W)     mov (1|M0) r50.0<1>:ud r77.0<0;1,0>:ud {A@1}
(W)     mov (1|M0) r50.1<1>:ud r78.0<0;1,0>:ud
(W)     send.ugm (1|M0) r40 r50 null:0 0x0 0x0210C580 {A@1,$13}
(W)     mov (1|M0) r51.0<1>:ud r77.1<0;1,0>:ud
(W)     mov (1|M0) r51.1<1>:ud r78.1<0;1,0>:ud
(W)     send.ugm (1|M0) r41 r51 null:0 0x0 0x0210C580 {A@1,$14}
(W)     mov (1|M0) r52.0<1>:ud r77.2<0;1,0>:ud
(W)     mov (1|M0) r52.1<1>:ud r78.2<0;1,0>:ud
(W)     send.ugm (1|M0) r42 r52 null:0 0x0 0x0210C580 {A@1,$15}
(W)     mov (1|M0) r53.0<1>:ud r77.3<0;1,0>:ud
(W)     mov (1|M0) r53.1<1>:ud r78.3<0;1,0>:ud
(W)     send.ugm (1|M0) r43 r53 null:0 0x0 0x0210C580 {A@1,$0}
(W)     mul (1|M0) r18.0<1>:ud r0.6<0;1,0>:ud r2.12<0;1,0>:uw
(W)     shl (1|M0) r18.0<1>:ud r18.0<0;1,0>:ud 2:w {A@1}
(W)     add (1|M0) r26.0<1>:ud r2.2<0;1,0>:ud r18.0<0;1,0>:ud {A@1,Compacted}
(W)     cmp (1|M0) (lt)f0.0 r13.0<1>:ud r26.0<0;1,0>:ud r18.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r26.1<1>:d r2.3<0;1,0>:d -r13.0<0;1,0>:d {A@1}
(W)     send.ugm (1|M0) r34 r26 null:0 0x0 0x0210B580 {A@1,$3}
(W)     add (1|M0) r21.0<1>:ud r2.0<0;1,0>:ud r12.0<0;1,0>:ud {Compacted}
(W)     cmp (1|M0) (lt)f0.0 r13.0<1>:ud r21.0<0;1,0>:ud r12.0<0;1,0>:ud {A@1}
(W)     add (1|M0) r21.1<1>:d r2.1<0;1,0>:d -r13.0<0;1,0>:d {A@1,Compacted}
// Every load now: shared r30, gate r31, inject r34, weights r45, experts r64..r71, residual r40..r43.
// r54: -ln 2 in two parts (negated), 2^32, 2.0.
(W)     mov (1|M0) r54.0<1>:ud 0xBF317200:ud
(W)     mov (1|M0) r54.1<1>:ud 0xB5BFBE8E:ud
(W)     mov (1|M0) r54.2<1>:ud 0x4F800000:ud
(W)     mov (1|M0) r54.3<1>:f 2.0:f {Compacted}
// moe_sum's shared[i] / (1 + exp(-gate)) into r28.
(W)     mul (1|M0) r81.0<1>:f r31.0<0;1,0>:f -1.442695e+00:f {$2.dst}
(W)     cmp (1|M0) (gt)f1.1 null<1>:f r31.0<0;1,0>:f 105.0:f
(W)     rndz (1|M0) r81.1<1>:f r81.0<0;1,0>:f {A@1,Compacted}
(W)     cmp (1|M0) (lt)f1.0 null<1>:f r31.0<0;1,0>:f -105.0:f
(W)     mad (1|M0) r81.2<1>:f -r31.0<0;0>:f r54.0<0;0>:f r81.1<0>:f {A@1}
(W)     math.exp (1|M0) r82.0<1>:f r81.1<0;1,0>:f {@1,$2}
(W)     mad (1|M0) r81.3<1>:f r81.2<0;0>:f r54.1<0;0>:f r81.1<0>:f {A@1}
(W)     mul (1|M0) r81.4<1>:f r81.3<0;1,0>:f 1.442695e+00:f {A@1}
        sync.nop null {$1.dst,Compacted}
(W)     math.exp (1|M0) r82.1<1>:f r81.4<0;1,0>:f {@1,$1}
        sync.nop null {$2.dst,Compacted}
        sync.nop null {$1.dst,Compacted}
(W)     mul (1|M0) r81.5<1>:f r82.0<0;1,0>:f r82.1<0;1,0>:f
(W)     add (1|M0) r81.6<1>:f r81.5<0;1,0>:f 1.0:f {A@1}
(W&~f1.1) sel (1|M0) r81.7<1>:f r81.6<0;1,0>:f 1.0:f {A@1}
(W&~f1.0) sel (1|M0) r83.1<1>:f r81.7<0;1,0>:f inf:f {A@1}
(W)     and (1|M0) (eq)f0.1 r83.2<1>:d r83.1<0;1,0>:d 2139095040:d {A@1}
(W)     and (1|M0) r83.7<1>:d r83.1<0;1,0>:d 8388607:d
(W)     cmp (8|M0) (eq)f1.1 null<1>:d r83.7<0;1,0>:d 0:w {A@1}
(W)     cmp (1|M0) (ge)f0.0 null<1>:ud r83.2<0;1,0>:ud 0x64000000:ud
(W&f0.1) sel (1|M0) r83.3<1>:f r54.2<0;1,0>:f 1.0:f {A@1}
(W&~f1.1) cmp (8|M0) (eq)f1.1 null<1>:d r83.2<0;1,0>:d 0:w {A@1}
(W&~f0.0) sel (1|M0) r83.4<1>:f r83.3<0;1,0>:f 0x2F800000:f {A@1}
(W)     mul (1|M0) r83.5<1>:f r83.1<0;1,0>:f r83.4<0;1,0>:f {A@1}
(W)     not (1|M0) f1.0<1>:uw f1.1<0;1,0>:uw {A@1,Compacted}
(W)     math.inv (1|M0) r83.6<1>:f r83.5<0;1,0>:f {@1,$2}
        sync.nop null {$2.dst,Compacted}
(f1.0)  cmp (8|M0) (eq)f1.0 null<1>:f r30.0<1;1,0>:f r83.1<0;1,0>:f {A@1}
        mul (8|M0) acc0.0<1>:f r83.6<0;1,0>:f r30.0<1;1,0>:f {A@1,Compacted}
        mul (8|M0) acc0.0<1>:f acc0.0<1;1,0>:f r83.4<0;1,0>:f {A@1,Compacted}
(~f1.0) sel (8|M0) r28.0<1>:f acc0.0<1;1,0>:f 1.0:f {A@1}
// The eight experts in slot order.
        sync.allwr ($4,$5)
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r64.0<1;0>:f r45.0<0>:f {A@1,Compacted}
        sync.nop null {$6.dst,Compacted}
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r65.0<1;0>:f r45.1<0>:f {A@1,Compacted}
        sync.nop null {$7.dst,Compacted}
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r66.0<1;0>:f r45.2<0>:f {A@1,Compacted}
        sync.nop null {$8.dst,Compacted}
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r67.0<1;0>:f r45.3<0>:f {A@1,Compacted}
        sync.nop null {$9.dst,Compacted}
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r68.0<1;0>:f r45.4<0>:f {A@1,Compacted}
        sync.nop null {$10.dst,Compacted}
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r69.0<1;0>:f r45.5<0>:f {A@1,Compacted}
        sync.nop null {$11.dst,Compacted}
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r70.0<1;0>:f r45.6<0>:f {A@1,Compacted}
        sync.nop null {$12.dst,Compacted}
        mad (8|M0) r28.0<1>:f r28.0<1;0>:f r71.0<1;0>:f r45.7<0>:f {A@1,Compacted}
(W)     send.ugm (1|M0) null r21 r28:1 0x0 0x0200C584 {A@1,$2}
// hc_combine's 2 / (1 + exp(-inject)) for the four streams, a channel each, into r101.
        sync.nop null {$3.dst,Compacted}
(W)     mul (4|M0) r84.0<1>:f r34.0<1;1,0>:f -1.442695e+00:f
(W)     rndz (4|M0) r103.0<1>:f r84.0<1;1,0>:f {A@1}
(W)     mad (4|M0) r84.0<1>:f -r34.0<1;0>:f r54.0<0;0>:f r103.0<1>:f {A@1}
(W)     math.exp (4|M0) r86.0<1>:f r103.0<1;1,0>:f {@1,$4}
(W)     mad (4|M0) r84.0<1>:f r84.0<1;0>:f r54.1<0;0>:f r103.0<1>:f {A@1}
(W)     mul (4|M0) r87.0<1>:f r84.0<1;1,0>:f 1.442695e+00:f {A@1}
(W)     math.exp (4|M0) r88.0<1>:f r87.0<1;1,0>:f {@1,$5}
        sync.nop null {$4.dst,Compacted}
        sync.nop null {$5.dst,Compacted}
(W)     mul (4|M0) r84.0<1>:f r86.0<1;1,0>:f r88.0<1;1,0>:f
(W)     add (4|M0) r91.0<1>:f r84.0<1;1,0>:f 1.0:f {A@1}
(W)     and (4|M0) (eq)f0.0 r92.0<1>:d r91.0<1;1,0>:d 2139095040:d {A@1}
(W)     and (4|M0) (eq)f1.0 null<1>:d r91.0<1;1,0>:d 8388607:d
(W)     cmp (4|M0) (ge)f1.1 null<1>:ud r92.0<1;1,0>:ud 0x64000000:ud {A@1}
(W&f0.0) sel (4|M0) r93.0<1>:f r54.2<0;1,0>:f 1.0:f {A@1}
(W&~f1.0) cmp (4|M0) (eq)f1.0 null<1>:d r92.0<1;1,0>:d 0:w {A@1}
(W&~f1.1) sel (4|M0) r94.0<1>:f r93.0<1;1,0>:f 0x2F800000:f {A@1}
(W)     cmp (4|M0) (lt)f1.1 null<1>:f r34.0<1;1,0>:f -105.0:f {A@1}
(W)     mul (4|M0) r95.0<1>:f r91.0<1;1,0>:f r94.0<1;1,0>:f {A@1}
(W)     not (1|M0) f0.1<1>:uw f1.0<0;1,0>:uw {A@1,Compacted}
(W)     math.inv (4|M0) r96.0<1>:f r95.0<1;1,0>:f {@1,$4}
(W&f0.1) cmp (4|M0) (eq)f0.1 null<1>:f r54.3<0;1,0>:f r91.0<1;1,0>:f {A@1}
        sync.nop null {$4.dst,Compacted}
(W)     mul (4|M0) r97.0<1>:f r96.0<1;1,0>:f 2.0:f
(W)     cmp (4|M0) (gt)f1.0 null<1>:f r34.0<1;1,0>:f 105.0:f
(W)     mul (4|M0) r98.0<1>:f r97.0<1;1,0>:f r94.0<1;1,0>:f {A@1}
(W&~f0.1) sel (4|M0) r99.0<1>:f r98.0<1;1,0>:f 1.0:f {A@1}
(W&~f1.0) sel (4|M0) r100.0<1>:f r99.0<1;1,0>:f 2.0:f {A@1}
(W&~f1.1) sel (4|M0) r101.0<1>:f r100.0<1;1,0>:f 0.0:f {A@1}
// residual += block * g, a stream at a time.
        sync.nop null {$13.dst,Compacted}
        mad (8|M0) r40.0<1>:f r40.0<1;0>:f r28.0<1;0>:f r101.0<0>:f {A@1,Compacted}
(W)     send.ugm (1|M0) null r50 r40:1 0x0 0x0200C584 {A@1,$7}
        sync.nop null {$14.dst,Compacted}
        mad (8|M0) r41.0<1>:f r41.0<1;0>:f r28.0<1;0>:f r101.1<0>:f {A@1,Compacted}
(W)     send.ugm (1|M0) null r51 r41:1 0x0 0x0200C584 {A@1,$8}
        sync.nop null {$15.dst,Compacted}
        mad (8|M0) r42.0<1>:f r42.0<1;0>:f r28.0<1;0>:f r101.2<0>:f {A@1,Compacted}
(W)     send.ugm (1|M0) null r52 r42:1 0x0 0x0200C584 {A@1,$9}
        sync.nop null {$0.dst,Compacted}
        mad (8|M0) r43.0<1>:f r43.0<1;0>:f r28.0<1;0>:f r101.3<0>:f {A@1,Compacted}
(W)     send.ugm (1|M0) null r53 r43:1 0x0 0x0200C584 {A@1,$10}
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
